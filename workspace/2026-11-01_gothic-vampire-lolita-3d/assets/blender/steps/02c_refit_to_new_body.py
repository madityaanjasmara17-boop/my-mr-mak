"""Phase 2c: refit clothes, accessories and hair after the v2 body (02_body.py)
and v2 head (03_head_and_face.py) replaced v1.

For each (target, collections) pair the parts are first reset to their v1
shape (vertex positions copied from V1_BLEND), so re-running never stacks
pushes. Then only vertices that were outside the v1 target and are now inside
(or closer than their old clearance to) the v2 target are moved: each is pushed
along the v2 surface normal back to the clearance it had over v1 (1.5..4 mm).
Parts that were buried in v1 on purpose (tucked collar edges, bow backs) stay
as they are. Small islands (studs, buckles, bow knots) move rigidly; cloth and
hair get the push smoothed over neighbouring vertices so no dents appear.
"""
import bpy, bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
V1_BLEND = globals().get("V1_BLEND", f"{CARD}/assets/blender/gothic_vampire_lolita_v1_body.blend")
TARGETS = [("Body_Base", ("CLOTHES", "ACCESSORIES")), ("Head_Base", ("HAIR",))]
MIN_CLEAR, MAX_CLEAR = 0.0015, 0.004

def tree_of(me, mw):
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.transform(mw)
    t = BVHTree.FromBMesh(bm)
    bm.free()
    return t

def signed(tree, p, reach=0.08):
    loc, nor, _, _ = tree.find_nearest(p, reach)
    if loc is None:
        return None, None
    return (p - loc).dot(nor), nor

# ---- v1 data: targets (evaluated without the outline hull) and every part's v1 vertex positions
names = [t for t, _ in TARGETS]
parts = [o.name for _, colls in TARGETS for c in colls for o in bpy.data.collections[c].all_objects if o.type == "MESH"]
with bpy.data.libraries.load(V1_BLEND, link=False) as (src, dst):
    req = [n for n in names + parts if n in src.objects]
    dst.objects = list(req)   # Blender fills this list with the objects in place
v1 = dict(zip(req, dst.objects))   # imported copies get ".001" names; map them by request order

tmp_coll = bpy.data.collections.new("_v1_tmp")
bpy.context.scene.collection.children.link(tmp_coll)
old_trees = {}
for n in names:
    o = v1[n]
    for m in o.modifiers:
        if m.type == "SOLIDIFY":
            m.show_viewport = False
    o.parent = None
    tmp_coll.objects.link(o)
bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get()
for n in names:
    o = v1[n]
    me_eval = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    old_trees[n] = tree_of(me_eval, o.matrix_world)
    bpy.data.meshes.remove(me_eval)

report = {}
for target_name, colls in TARGETS:
    target = bpy.data.objects[target_name]
    t_new = tree_of(target.data, target.matrix_world)
    t_old = old_trees[target_name]
    for cname in colls:
        for ob in bpy.data.collections[cname].all_objects:
            if ob.type != "MESH":
                continue
            me = ob.data
            src_ob = v1.get(ob.name)
            if src_ob is not None and len(src_ob.data.vertices) == len(me.vertices):
                for v, sv in zip(me.vertices, src_ob.data.vertices):
                    v.co = sv.co
            mw, mwi = ob.matrix_world, ob.matrix_world.inverted()
            n = len(me.vertices)
            push = [Vector() for _ in range(n)]
            hard = [False] * n
            for v in me.vertices:
                p = mw @ v.co
                s_new, nor = signed(t_new, p)
                if s_new is None:
                    continue
                s_old, _ = signed(t_old, p)
                if s_old is not None and s_old < 0.0:
                    continue                      # was buried in v1 on purpose
                target_clear = min(max(s_old if s_old is not None else MAX_CLEAR, MIN_CLEAR), MAX_CLEAR)
                if s_new < target_clear:
                    push[v.index] = nor * (target_clear - s_new)
                    hard[v.index] = True
            if any(hard):
                bm = bmesh.new()
                bm.from_mesh(me)
                bm.verts.ensure_lookup_table()
                island = [-1] * n
                islands = []
                for v0 in bm.verts:
                    if island[v0.index] >= 0:
                        continue
                    stack, members = [v0], []
                    island[v0.index] = len(islands)
                    while stack:
                        v = stack.pop()
                        members.append(v.index)
                        for e in v.link_edges:
                            o2 = e.other_vert(v)
                            if island[o2.index] < 0:
                                island[o2.index] = len(islands)
                                stack.append(o2)
                    islands.append(members)
                for members in islands:
                    hits = [i for i in members if hard[i]]
                    if not hits:
                        continue
                    pts = [mw @ bm.verts[i].co for i in members]
                    ext = max((max(p[k] for p in pts) - min(p[k] for p in pts)) for k in range(3))
                    if ext < 0.03:   # rigid: move the whole island by its largest push
                        big = max((push[i] for i in hits), key=lambda w: w.length)
                        for i in members:
                            push[i] = big.copy()
                    else:            # cloth/hair: spread the push, never below the hard minimum
                        for _ in range(6):
                            nxt = {}
                            for i in members:
                                nb = [e.other_vert(bm.verts[i]).index for e in bm.verts[i].link_edges]
                                if not nb:
                                    continue
                                avg = sum((push[j] for j in nb), Vector()) / len(nb)
                                cand = push[i] * 0.5 + avg * 0.5
                                if hard[i] and cand.length < push[i].length:
                                    cand = push[i]
                                nxt[i] = cand
                            for i, w in nxt.items():
                                push[i] = w
                rot = mwi.to_3x3()
                for v in bm.verts:
                    w = push[v.index]
                    if w.length_squared > 0:
                        v.co += rot @ w
                bm.to_mesh(me)
                bm.free()
                report[ob.name] = {"hard": sum(hard), "verts": n,
                                   "max_mm": round(max(w.length for w in push) * 1000, 1)}
            me.update()

for o in list(dst.objects):
    if o is None:
        continue
    d = o.data
    bpy.data.objects.remove(o, do_unlink=True)
    if d is not None and d.users == 0:
        bpy.data.meshes.remove(d)
bpy.data.collections.remove(tmp_coll)
result = {"refit": report}
