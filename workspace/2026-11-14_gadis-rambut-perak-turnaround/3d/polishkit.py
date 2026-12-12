"""Helpers for polishing the silver-haired girl base model (Blender 5.1).

Units: metres. Character faces -Y, +X is her left, feet on z = 0.
Load with:  exec(compile(open(path).read(), path, "exec"), globals())
"""
import bpy, bmesh, math, os
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

TAU = 2 * math.pi


# ------------------------------------------------------------------ basics
def obj(name):
    return bpy.data.objects[name]


def co_of(ob):
    me = ob.data
    n = len(me.vertices)
    a = np.empty(n * 3, dtype=np.float64)
    me.vertices.foreach_get("co", a)
    return a.reshape(n, 3)


def set_co(ob, co):
    ob.data.vertices.foreach_set("co", np.asarray(co, dtype=np.float64).ravel())
    ob.data.update()


def edges_of(ob):
    me = ob.data
    m = len(me.edges)
    a = np.empty(m * 2, dtype=np.int64)
    me.edges.foreach_get("vertices", a)
    return a.reshape(m, 2)


def neighbours(n, ed):
    nb = [[] for _ in range(n)]
    for a, b in ed:
        nb[a].append(b)
        nb[b].append(a)
    return nb


def smooth_np(co, nb, mask, iters=1, factor=0.5):
    """Laplacian smooth of the masked vertices (mask: float array 0..1)."""
    for _ in range(iters):
        avg = np.zeros_like(co)
        cnt = np.zeros(len(co))
        for i in range(len(co)):
            if mask[i] <= 0.0:
                continue
            js = nb[i]
            if not js:
                continue
            avg[i] = co[js].mean(0)
            cnt[i] = 1.0
        m = cnt > 0
        co[m] += (avg[m] - co[m]) * (factor * mask[m])[:, None]
    return co


def vgroup(ob, name, weights):
    """weights: dict index -> value"""
    g = ob.vertex_groups.get(name) or ob.vertex_groups.new(name=name)
    for i, w in weights.items():
        g.add([int(i)], float(w), 'REPLACE')
    return g


def make_mat(name, color, rough=0.55, spec=0.35):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1.0)
    b.inputs["Roughness"].default_value = rough
    if "Specular IOR Level" in b.inputs:
        b.inputs["Specular IOR Level"].default_value = spec
    m.diffuse_color = (*color, 1.0)
    return m


# --------------------------------------------------------------- foot build
def _ring(cx, y, z0, w, h, n=72, flat=1.7):
    """Closed ring in the XZ plane at y: flattened-bottom ellipse."""
    t = np.linspace(0, TAU, n, endpoint=False)
    u = np.cos(t)
    v = (0.5 * (1 + np.sin(t))) ** flat      # 0 at the bottom, 1 at the top
    x = cx + w * u * (0.86 + 0.14 * v)       # slightly narrower at the sole
    z = z0 + h * v
    return np.stack([x, np.full(n, y), z], 1)


def _tube(path, radii, n=28, cap0=False, cap1=True, squash=None):
    """Tube along a polyline path (k,3) with per-point radii."""
    path = np.asarray(path, float)
    k = len(path)
    rings = []
    for i in range(k):
        if i == 0:
            d = path[1] - path[0]
        elif i == k - 1:
            d = path[-1] - path[-2]
        else:
            d = path[i + 1] - path[i - 1]
        d = d / np.linalg.norm(d)
        up = np.array([0.0, 0.0, 1.0])
        if abs(d @ up) > 0.95:
            up = np.array([0.0, 1.0, 0.0])
        sx = np.cross(up, d); sx /= np.linalg.norm(sx)
        sy = np.cross(d, sx)
        t = np.linspace(0, TAU, n, endpoint=False)
        r = radii[i]
        ring = path[i] + np.outer(np.cos(t) * r, sx) + np.outer(np.sin(t) * r, sy)
        if squash is not None:
            ring[:, 2] = path[i][2] + (ring[:, 2] - path[i][2]) * squash
        rings.append(ring)
    return rings


def _loft_obj(name, rings, close_ends=True, mat=None):
    """Quad loft of rings (list of (n,3) arrays), caps both ends."""
    n = len(rings[0])
    verts = []
    for r in rings:
        verts.extend(r.tolist())
    faces = []
    for i in range(len(rings) - 1):
        a = i * n
        b = (i + 1) * n
        for j in range(n):
            j2 = (j + 1) % n
            faces.append((a + j, a + j2, b + j2, b + j))
    if close_ends:
        c0 = len(verts)
        verts.append(np.mean(rings[0], 0).tolist())
        for j in range(n):
            faces.append((c0, (j + 1) % n, j))
        c1 = len(verts)
        verts.append(np.mean(rings[-1], 0).tolist())
        base = (len(rings) - 1) * n
        for j in range(n):
            faces.append((c1, base + j, base + (j + 1) % n))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.validate()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if mat:
        me.materials.append(mat)
    return ob


def build_foot_ref(name, side=1, toes=True):
    """Clean reference foot (left = side +1), ankle top at z = 0.185."""
    cx0 = 0.0687 * side
    rings = []
    # ankle tube (rings along z), reaching deep into the foot body
    for z, w, d, cy in [(0.190, 0.0240, 0.0350, -0.0120), (0.175, 0.0238, 0.0352, -0.0122),
                        (0.160, 0.0243, 0.0356, -0.0126), (0.145, 0.0250, 0.0362, -0.0130),
                        (0.125, 0.0268, 0.0374, -0.0140), (0.105, 0.0292, 0.0392, -0.0152),
                        (0.085, 0.0315, 0.0412, -0.0168), (0.065, 0.0335, 0.0430, -0.0185),
                        (0.045, 0.0350, 0.0445, -0.0200)]:
        t = np.linspace(0, TAU, 72, endpoint=False)
        rings.append(np.stack([cx0 + w * np.cos(t),
                               cy + d * np.sin(t),
                               np.full(72, z)], 1))
    ank = _loft_obj(name + "_ankle", rings)
    ank.data.materials.append(None)

    # foot body: rings along -Y from the heel to the ball
    prof = [  # (y, cx offset, z0, half width, height)
        (0.0240, 0.000, 0.010, 0.010, 0.030),
        (0.0180, 0.000, 0.003, 0.022, 0.054),
        (0.0080, 0.000, 0.000, 0.028, 0.070),
        (-0.0060, 0.001, 0.000, 0.030, 0.078),
        (-0.0200, 0.001, 0.000, 0.031, 0.079),
        (-0.0350, 0.002, 0.001, 0.033, 0.074),
        (-0.0500, 0.003, 0.006, 0.035, 0.064),
        (-0.0700, 0.004, 0.005, 0.037, 0.052),
        (-0.0900, 0.005, 0.002, 0.039, 0.042),
        (-0.1050, 0.006, 0.001, 0.040, 0.035),
        (-0.1180, 0.006, 0.000, 0.040, 0.030),
        (-0.1270, 0.006, 0.000, 0.038, 0.025),
    ]
    frings = [_ring(cx0 + dx * side, y, z0, w, h) for (y, dx, z0, w, h) in prof]
    # ankle ellipse -> foot: connect the ankle bottom ring to the top of the foot
    body = _loft_obj(name + "_body", frings)
    body.data.materials.append(None)

    parts = [ank, body]
    if toes:
        # toe paths: (x offset from cx0, tip y, radius base, radius tip, z centre)
        toes = [
            (-0.029, -0.2010, 0.0118, 0.0106, 0.0135),
            (-0.013, -0.1965, 0.0096, 0.0088, 0.0128),
            (0.002, -0.1895, 0.0090, 0.0082, 0.0122),
            (0.016, -0.1800, 0.0083, 0.0075, 0.0116),
            (0.029, -0.1680, 0.0076, 0.0068, 0.0110),
        ]
        for i, (dx, tipy, r0, r1, zc) in enumerate(toes):
            x = cx0 + dx * side
            base = np.array([x, -0.088, zc + 0.010])
            mid = np.array([x, -0.145, zc + 0.001])
            tip = np.array([x, tipy, zc - 0.0020])
            path = np.stack([base, (base + mid) / 2, mid, (mid + tip) / 2, tip])
            radii = np.array([r0, r0 * 1.02, r1 * 1.04, r1 * 0.98, r1 * 0.72])
            rs = _tube(path, radii, n=24, squash=0.90)
            parts.append(_loft_obj(name + "_toe%d" % i, rs))

    # join
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = name
    ob.data.materials.clear()

    # voxel remesh + smooth -> one clean watertight foot
    rm = ob.modifiers.new("rm", 'REMESH')
    rm.mode = 'VOXEL'
    rm.voxel_size = 0.0015
    rm.use_smooth_shade = True
    bpy.ops.object.modifier_apply(modifier=rm.name)
    sm = ob.modifiers.new("sm", 'SMOOTH')
    sm.factor = 0.5
    sm.iterations = 3
    bpy.ops.object.modifier_apply(modifier=sm.name)
    cs = ob.modifiers.new("cs", 'CORRECTIVE_SMOOTH')
    cs.factor = 0.4
    cs.iterations = 3
    bpy.ops.object.modifier_apply(modifier=cs.name)
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob


# --------------------------------------------------------------- toes
def _frame(d):
    d = d / np.linalg.norm(d)
    up = np.array([0.0, 0.0, 1.0])
    if abs(d @ up) > 0.95:
        up = np.array([0.0, 1.0, 0.0])
    ex = np.cross(up, d); ex /= np.linalg.norm(ex)
    ey = np.cross(d, ex)
    return ex, ey


def capsule_rings(a, b, r0, r1, n=36, seg=26):
    a = np.asarray(a, float); b = np.asarray(b, float)
    d = b - a; L = np.linalg.norm(d); d = d / L
    ex, ey = _frame(d)
    th = np.linspace(0, TAU, n, endpoint=False)
    rad = np.outer(np.cos(th), ex) + np.outer(np.sin(th), ey)
    rings = []
    # cap at a
    for k in range(1, seg // 2 + 1):
        phi = (math.pi / 2) * (1 - k / (seg // 2 + 1))
        rings.append(a - d * (r0 * math.cos(phi)) * 0.92 + rad * (r0 * math.sin(phi)))
    # body
    steps = 8
    for k in range(steps + 1):
        t = L * k / steps
        r = r0 + (r1 - r0) * (k / steps)
        rings.append(a + d * t + rad * r)
    # cap at b
    for k in range(1, seg // 2 + 1):
        psi = (math.pi / 2) * (k / (seg // 2 + 1))
        rings.append(b + d * (r1 * math.sin(psi)) * 0.92 + rad * (r1 * math.cos(psi)))
    return rings


def uv_project_from(src_obj, dst_obj):
    """Give dst a UVMap by nearest-surface lookup on src (same UV space)."""
    sme = src_obj.data
    sbm = __import__("bmesh").new(); sbm.from_mesh(sme)
    suv = sbm.loops.layers.uv.active
    bvh = BVHTree.FromBMesh(sbm)
    # store per-face uv per loop
    fuv = []
    for f in sbm.faces:
        fuv.append([(l.vert.co.copy(), l[suv].uv.copy()) for l in f.loops])
    dme = dst_obj.data
    if not dme.uv_layers:
        dme.uv_layers.new(name="UVMap")
    uvl = dme.uv_layers.active
    for poly in dme.polygons:
        for li in poly.loop_indices:
            v = dme.vertices[dme.loops[li].vertex_index].co
            loc, nor, idx, dist = bvh.find_nearest(v)
            uv = (0.5, 0.5)
            if idx is not None:
                tri = fuv[idx]
                # closest point on the triangle via barycentric of the nearest hit
                best = None
                for i in range(len(tri)):
                    for j in range(i + 1, len(tri)):
                        pass
                # cheap: pick the vertex of the source face nearest to v
                dd = [((p0 - v).length, uv0) for (p0, uv0) in tri]
                dd.sort(key=lambda t: t[0])
                uv = dd[0][1]
            uvl.data[li].uv = uv
    sbm.free()


def box_obj(name, mn, mx):
    mn = np.asarray(mn, float); mx = np.asarray(mx, float)
    verts = [(mn[0], mn[1], mn[2]), (mx[0], mn[1], mn[2]), (mx[0], mx[1], mn[2]), (mn[0], mx[1], mn[2]),
             (mn[0], mn[1], mx[2]), (mx[0], mn[1], mx[2]), (mx[0], mx[1], mx[2]), (mn[0], mx[1], mx[2])]
    faces = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.update()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    return ob


def boolean_apply(obj, tool, op="UNION", self_intersect=False):
    for o in bpy.context.selected_objects:
        o.select_set(False)
    mod = obj.modifiers.new("bool", 'BOOLEAN')
    mod.operation = op
    mod.solver = 'EXACT'
    mod.object = tool
    if hasattr(mod, "use_self"):
        mod.use_self = self_intersect
    if hasattr(mod, "use_hole_tolerant"):
        mod.use_hole_tolerant = True
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.modifier_apply(modifier=mod.name)


# ------------------------------------------------------------ feet rebuild
TOES = [(0.0390, -0.1960, 0.0120, 0.0092, 0.0215),
        (0.0530, -0.1920, 0.0105, 0.0084, 0.0205),
        (0.0670, -0.1875, 0.0098, 0.0079, 0.0195),
        (0.0810, -0.1800, 0.0090, 0.0072, 0.0185),
        (0.0950, -0.1700, 0.0082, 0.0064, 0.0175)]


def build_toes(name="TOES"):
    objs = []
    for s in (1, -1):
        for i, (x, tipy, r0, r1, zc) in enumerate(TOES):
            a = (x * s, -0.078, zc + 0.0035)
            b = (x * s, tipy, zc - 0.0025)
            rings = capsule_rings(a, b, r0, r1)
            objs.append(_loft_obj(name + "_%d%d" % (s, i), rings))
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    to = objs[0]
    to.name = name
    return to


def nails_for(name="Nails", mat=None):
    objs = []
    for s in (1, -1):
        for i, (x, tipy, r0, r1, zc) in enumerate(TOES):
            a = np.array([x * s, -0.078, zc + 0.0035])
            b = np.array([x * s, tipy, zc - 0.0025])
            d = b - a; L = np.linalg.norm(d); d /= L
            ex, ey = _frame(d)
            # local frame: n = up-ish normal of the toe top
            up = np.array([0.0, 0.0, 1.0])
            n = up - d * (up @ d); n /= np.linalg.norm(n)
            side = np.cross(d, n)
            c = b - d * (r1 * 0.45) + n * (r1 * 0.80)
            nu, nv = 30, 14
            verts = []
            for j in range(nv + 1):
                th = math.pi * j / nv
                for k in range(nu):
                    ph = 2 * math.pi * k / nu
                    # top half of a squashed dome
                    lx = math.sin(th) * math.cos(ph) * r1 * 1.05
                    ly = math.sin(th) * math.sin(ph) * r1 * 0.62
                    lz = math.cos(th) * r1 * 0.55
                    p = c + side * lx + d * ly - n * 0.0 + n * lz
                    verts.append(p.tolist())
            faces = []
            for j in range(nv):
                for k in range(nu):
                    k2 = (k + 1) % nu
                    faces.append((j * nu + k, j * nu + k2, (j + 1) * nu + k2, (j + 1) * nu + k))
            me = bpy.data.meshes.new("nail")
            me.from_pydata(verts, [], faces)
            me.validate()
            ob = bpy.data.objects.new("nail", me)
            bpy.context.scene.collection.objects.link(ob)
            objs.append(ob)
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    nb = objs[0]
    nb.name = name
    if mat:
        nb.data.materials.append(mat)
    for pgn in nb.data.polygons:
        pgn.use_smooth = True
    return nb


def feet_fix(body, y_cut=-0.115):
    body.hide_viewport = False
    cut = box_obj("CUTBOX", (0.010, -0.40, -0.10), (0.140, y_cut, 0.12))
    boolean_apply(body, cut, "DIFFERENCE")
    bpy.data.objects.remove(cut, do_unlink=True)
    to = build_toes()
    uv_project_from(bpy.data.objects["root.3_backup"], to)
    if not to.data.uv_layers:
        to.data.uv_layers.new(name="UVMap")
    boolean_apply(body, to, "UNION", self_intersect=True)
    m = to.data
    bpy.data.objects.remove(to, do_unlink=True)
    if m.users == 0:
        bpy.data.meshes.remove(m)
    # soften the toe junctions
    co = co_of(body)
    w = np.zeros(len(co))
    toe = (co[:, 1] < -0.095) & (co[:, 2] < 0.055)
    w[toe] = 1.0
    fade = np.clip((co[:, 2] - 0.030) / 0.025, 0, 1)
    w *= (1.0 - 0.55 * fade)
    g = vgroup(body, "toe_blend", {i: float(w[i]) for i in range(len(w)) if w[i] > 0.001})
    sm = body.modifiers.new("ts", 'SMOOTH')
    sm.factor = 0.55
    sm.iterations = 4
    sm.vertex_group = "toe_blend"
    for o in bpy.context.selected_objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = body
    body.select_set(True)
    bpy.ops.object.modifier_apply(modifier=sm.name)
    body.vertex_groups.remove(body.vertex_groups["toe_blend"])
    for pgn in body.data.polygons:
        pgn.use_smooth = True
    return body


def feet_fix_split(body, z_split=0.155, y_cut=-0.115):
    """Cut the feet off, rebuild the toes on the small piece, weld back."""
    import bmesh
    for o in bpy.context.selected_objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = body
    body.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bm = bmesh.from_edit_mesh(body.data)
    geom = list(bm.verts) + list(bm.edges) + list(bm.faces)
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, z_split), plane_no=(0, 0, 1), dist=1e-5)
    for f in bm.faces:
        f.select = all(v.co.z < z_split for v in f.verts)
    for v in bm.verts:
        v.select = v.co.z < z_split
    for e in bm.edges:
        e.select = all(v.co.z < z_split for v in e.verts)
    bmesh.update_edit_mesh(body.data)
    bpy.ops.mesh.separate(type='SELECTED')
    bpy.ops.object.mode_set(mode='OBJECT')
    piece = [o for o in bpy.context.selected_objects if o != body][0]
    piece.name = "FOOTPIECE"
    # rebuild toes on the piece
    cut = box_obj("CUTBOX", (0.010, -0.40, -0.10), (0.140, y_cut, 0.12))
    boolean_apply(piece, cut, "DIFFERENCE")
    bpy.data.objects.remove(cut, do_unlink=True)
    to = build_toes()
    uv_project_from(bpy.data.objects["root.3_backup"], to)
    boolean_apply(piece, to, "UNION", self_intersect=True)
    m = to.data
    bpy.data.objects.remove(to, do_unlink=True)
    if m.users == 0:
        bpy.data.meshes.remove(m)
    # soften junctions
    co = co_of(piece)
    w = np.zeros(len(co))
    w[(co[:, 1] < -0.095) & (co[:, 2] < 0.055)] = 1.0
    fade = np.clip((co[:, 2] - 0.030) / 0.025, 0, 1)
    w *= (1.0 - 0.55 * fade)
    vgroup(piece, "toe_blend", {i: float(w[i]) for i in range(len(w)) if w[i] > 0.001})
    sm = piece.modifiers.new("ts", 'SMOOTH')
    sm.factor = 0.55
    sm.iterations = 4
    sm.vertex_group = "toe_blend"
    for o in bpy.context.selected_objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = piece
    piece.select_set(True)
    bpy.ops.object.modifier_apply(modifier=sm.name)
    piece.vertex_groups.remove(piece.vertex_groups["toe_blend"])
    # join back
    for o in bpy.context.selected_objects:
        o.select_set(False)
    piece.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.join()
    # weld the seam
    bm = bmesh.new()
    bm.from_mesh(body.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.00002)
    bm.to_mesh(body.data)
    bm.free()
    for pgn in body.data.polygons:
        pgn.use_smooth = True
    return body


def smooth_mod(obj, group, iters, factor):
    sm = obj.modifiers.new("sm", 'SMOOTH')
    sm.factor = factor
    sm.iterations = iters
    sm.vertex_group = group
    for o in bpy.context.selected_objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.modifier_apply(modifier=sm.name)


def feet_fix_v2(body, y0=-0.115, k=0.55):
    """Pull the AI toes back into a stub, smooth, then union clean toe capsules."""
    co = co_of(body)
    m = co[:, 1] < y0
    blend = np.clip((y0 - co[:, 1]) / 0.010, 0, 1)
    co[m, 1] = y0 + (co[m, 1] - y0) * (1 - (1 - k) * blend[m])
    # keep the tips from rising above the capsule: no z change
    set_co(body, co)
    # smooth the stub hard so the old grooves vanish
    c2 = co_of(body)
    w = np.zeros(len(c2))
    sel = (c2[:, 1] < y0 + 0.002) & (c2[:, 2] < 0.060)
    w[sel] = 1.0
    vgroup(body, "stub", {i: float(w[i]) for i in range(len(w)) if w[i] > 0.001})
    smooth_mod(body, "stub", 8, 1.0)
    body.vertex_groups.remove(body.vertex_groups["stub"])
    # union toes
    to = build_toes()
    uv_project_from(bpy.data.objects["root.3_backup"], to)
    boolean_apply(body, to, "UNION", self_intersect=True)
    m2 = to.data
    bpy.data.objects.remove(to, do_unlink=True)
    if m2.users == 0:
        bpy.data.meshes.remove(m2)
    # soften the junctions only
    c3 = co_of(body)
    w = np.zeros(len(c3))
    w[(c3[:, 1] < -0.100) & (c3[:, 2] < 0.050)] = 1.0
    fade = np.clip((c3[:, 2] - 0.028) / 0.020, 0, 1)
    w *= (1.0 - 0.5 * fade)
    vgroup(body, "toe_blend", {i: float(w[i]) for i in range(len(w)) if w[i] > 0.001})
    smooth_mod(body, "toe_blend", 3, 0.5)
    body.vertex_groups.remove(body.vertex_groups["toe_blend"])
    for pgn in body.data.polygons:
        pgn.use_smooth = True
    return body
