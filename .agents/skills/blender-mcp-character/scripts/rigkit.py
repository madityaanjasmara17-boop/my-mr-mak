"""rigkit: rigging helpers for characters built with charkit (Blender MCP).

    exec(open(r"<repo>/.agents/skills/blender-mcp-character/scripts/rigkit.py").read())

Bone names follow Mixamo ("mixamorig:Hips" ...). Clips are keyed by hand on this
rig; the names also let stock clips play on it if the user asks for them.
"""
import bpy, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree

P = "mixamorig:"


def build_armature(name, bones, coll=None):
    """bones: [(name, head, tail, parent, connect, roll_axis)] in metres.
    roll_axis: a world vector the bone's Z axis should point to (bend plane):
    arms/fingers (0, 0, 1)... legs/spine (0, -1, 0)."""
    old = bpy.data.objects.get(name)
    if old:
        bpy.data.objects.remove(old)
    arm = bpy.data.armatures.new(name)
    ob = bpy.data.objects.new(name, arm)
    (coll or bpy.context.scene.collection).objects.link(ob)
    ob.show_in_front = True
    arm.display_type = "STICK"
    # edit mode needs the REAL active object (a context override is not enough)
    if bpy.context.object and bpy.context.object.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.edit_bones
    for bn, h, t, par, con, axis in bones:
        b = eb.new(bn)
        b.head, b.tail = Vector(h), Vector(t)
        if axis:
            b.align_roll(Vector(axis))
    for bn, h, t, par, con, axis in bones:
        if par:
            eb[bn].parent = eb[par]
            eb[bn].use_connect = con and (eb[par].tail - eb[bn].head).length < 1e-4
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob


def bind_auto(mesh, arm):
    """Automatic (bone heat) weights. Works on ONE connected, closed body mesh;
    it fails on many loose pieces, so use it for the body only."""
    for g in list(mesh.vertex_groups):     # stale groups from an earlier bind
        mesh.vertex_groups.remove(g)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    mesh.select_set(True)
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    _armature_first(mesh)
    return {g.name for g in mesh.vertex_groups}


def _armature_first(ob):
    mods = [m for m in ob.modifiers if m.type == "ARMATURE"]
    for m in mods:
        while ob.modifiers.find(m.name) > 0:
            with bpy.context.temp_override(object=ob, active_object=ob):
                bpy.ops.object.modifier_move_up(modifier=m.name)


def add_armature_mod(ob, arm):
    m = next((m for m in ob.modifiers if m.type == "ARMATURE"), None) or ob.modifiers.new("Armature", "ARMATURE")
    m.object = arm
    ob.parent = arm
    ob.matrix_parent_inverse = arm.matrix_world.inverted()
    _armature_first(ob)
    return m


def rigid(ob, arm, bone):
    """Accessories, face parts, buttons: 100 % on one bone."""
    for g in list(ob.vertex_groups):
        ob.vertex_groups.remove(g)
    g = ob.vertex_groups.new(name=bone)
    g.add(range(len(ob.data.vertices)), 1.0, "REPLACE")
    add_armature_mod(ob, arm)


def transfer_weights(src, dst, arm, max_dist=0.25, blend=None, limit=4):
    """Clothing weights copied from the body (nearest surface point,
    barycentric mix of that face's vertex weights). This is why the body is
    modelled first: clothes inherit clean deformation from it.
    blend: {bone: amount} mixed in afterwards (e.g. skirts lean on Hips so the
    legs don't split the cloth)."""
    sme = src.data
    bvh = BVHTree.FromPolygons([v.co for v in sme.vertices], [p.vertices[:] for p in sme.polygons])
    names = [g.name for g in src.vertex_groups]
    vw = [{} for _ in sme.vertices]
    for v in sme.vertices:
        for ge in v.groups:
            vw[v.index][names[ge.group]] = ge.weight
    to_src = src.matrix_world.inverted() @ dst.matrix_world
    for g in list(dst.vertex_groups):
        dst.vertex_groups.remove(g)
    groups = {}
    for v in dst.data.vertices:
        co = to_src @ v.co
        loc, nor, fi, dist = bvh.find_nearest(co, max_dist)
        if fi is None:
            continue
        poly = sme.polygons[fi]
        acc = {}
        ws = []
        for vi in poly.vertices:
            d = (sme.vertices[vi].co - loc).length
            ws.append((vi, 1.0 / (d + 1e-5)))
        tot = sum(w for _, w in ws)
        for vi, w in ws:
            for bn, bw in vw[vi].items():
                acc[bn] = acc.get(bn, 0) + bw * w / tot
        if blend:
            k = sum(blend.values())
            acc = {b: w * (1 - k) for b, w in acc.items()}
            for b, w in blend.items():
                acc[b] = acc.get(b, 0) + w
        top = sorted(acc.items(), key=lambda kv: -kv[1])[:limit]
        s = sum(w for _, w in top) or 1
        for bn, w in top:
            if w / s < 0.01:
                continue
            if bn not in groups:
                groups[bn] = dst.vertex_groups.new(name=bn)
            groups[bn].add([v.index], w / s, "REPLACE")
    add_armature_mod(dst, arm)


def weights_by_chains(ob, arm, chains, root_bone, root_above_z, falloff=0.06, limit=3):
    """Hair, tails, cloth strips: weight each vertex to the nearest bones of
    the given chains (inverse-distance blend), and to root_bone above a height.
    chains: list of bone-name lists."""
    pose_free = {b.name: (arm.matrix_world @ b.head_local, arm.matrix_world @ b.tail_local)
                 for b in arm.data.bones}
    for g in list(ob.vertex_groups):
        ob.vertex_groups.remove(g)
    groups = {}
    mw = ob.matrix_world
    allb = [b for c in chains for b in c]
    for v in ob.data.vertices:
        p = mw @ v.co
        acc = {}
        if p.z > root_above_z:
            acc[root_bone] = 1.0
        else:
            ds = []
            for bn in allb:
                h, t = pose_free[bn]
                ab = t - h
                tt = max(0.0, min(1.0, (p - h).dot(ab) / ab.length_squared))
                ds.append((bn, (p - (h + ab * tt)).length))
            ds.sort(key=lambda x: x[1])
            near = ds[:limit]
            ws = [(bn, 1.0 / (d + falloff) ** 2) for bn, d in near]
            blend_root = max(0.0, min(1.0, (p.z - (root_above_z - 0.06)) / 0.06))
            tot = sum(w for _, w in ws)
            for bn, w in ws:
                acc[bn] = (1 - blend_root) * w / tot
            if blend_root:
                acc[root_bone] = acc.get(root_bone, 0) + blend_root
        for bn, w in acc.items():
            if w < 0.01:
                continue
            if bn not in groups:
                groups[bn] = ob.vertex_groups.new(name=bn)
            groups[bn].add([v.index], w, "REPLACE")
    add_armature_mod(ob, arm)


def skirt_weights(ob, arm, hips, left_leg, right_leg, waist_z, hem_z, max_leg=0.45, blend_x=0.07):
    """Skirts and dresses: mostly Hips, with a share of the leg on the same
    side that grows toward the hem. Near the centre line both legs share it
    smoothly, so a lifted leg stretches the cloth instead of tearing a slit
    (transferred body weights split the skirt between the legs)."""
    for g in list(ob.vertex_groups):
        ob.vertex_groups.remove(g)
    gh, gl, gr = (ob.vertex_groups.new(name=n) for n in (hips, left_leg, right_leg))
    mw = ob.matrix_world
    for v in ob.data.vertices:
        p = mw @ v.co
        down = max(0.0, min(1.0, (waist_z - p.z) / (waist_z - hem_z)))
        leg = max_leg * down ** 1.3
        side = max(0.0, min(1.0, 0.5 + 0.5 * p.x / blend_x))   # 1 = fully left
        gh.add([v.index], 1 - leg, "REPLACE")
        if leg * side > 0.005:
            gl.add([v.index], leg * side, "REPLACE")
        if leg * (1 - side) > 0.005:
            gr.add([v.index], leg * (1 - side), "REPLACE")
    add_armature_mod(ob, arm)


def pose_test(arm, poses):
    """poses: {bone: (rx, ry, rz) degrees}. Use to check deformation at the
    extremes before animating. Call pose_reset(arm) afterwards."""
    for bn, r in poses.items():
        pb = arm.pose.bones[bn]
        pb.rotation_mode = "XYZ"
        pb.rotation_euler = [math.radians(a) for a in r]


def pose_reset(arm):
    for pb in arm.pose.bones:
        pb.rotation_mode = "XYZ"
        pb.rotation_euler = (0, 0, 0)
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
