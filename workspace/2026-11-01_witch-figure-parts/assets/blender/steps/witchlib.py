"""Shared helpers for the witch character steps. Load after charkit.py.

Scale from the reference photo: 1 px = 1 mm, sole at py 1805 (z = 0), crown at
py 285 (z = 1.52). The character faces -Y, its left is +X, and it stands in a
T-pose with the arm axis at z = ARM_Z.
"""
import bpy, bmesh, math
from mathutils import Vector, Matrix

ROOT = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\workspace\2026-11-01_witch-figure-parts"
REVIEW = ROOT + r"\assets\blender\review"
ARM_Z = 1.200


def clear_coll(name):
    """Empty one of this build's collections so a step can be re-run."""
    c = collection(name)
    for o in list(c.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    return c


def srgb(h):
    """'#RRGGBB' to linear RGB."""
    h = h.lstrip("#")
    out = []
    for i in (0, 2, 4):
        v = int(h[i:i + 2], 16) / 255
        out.append(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4)
    return tuple(out)


def pbr(name, color, rough=0.5, metal=0.0, sheen=0.0, coat=0.0, sss=0.0):
    """Painted-figure material. Replaces any earlier node tree of the same name."""
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    b = nt.nodes.new("ShaderNodeBsdfPrincipled")
    b.name = "BSDF"
    nt.links.new(b.outputs[0], out.inputs["Surface"])
    b.inputs["Base Color"].default_value = (*srgb(color), 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Sheen Weight"].default_value = sheen
    b.inputs["Coat Weight"].default_value = coat
    b.inputs["Subsurface Weight"].default_value = sss
    mat.diffuse_color = (*srgb(color), 1)
    return mat


def ramp_input(mat, source, stops, soft=True):
    """Drive Base Color from a 0..1 socket through a colour ramp of (pos, '#hex')."""
    nt = mat.node_tree
    r = nt.nodes.new("ShaderNodeValToRGB")
    cr = r.color_ramp
    cr.interpolation = "EASE" if soft else "CONSTANT"
    while len(cr.elements) < len(stops):
        cr.elements.new(0.5)
    for el, (pos, col) in zip(cr.elements, stops):
        el.position = pos
        el.color = (*srgb(col), 1)
    nt.links.new(source, r.inputs[0])
    nt.links.new(r.outputs[0], nt.nodes["BSDF"].inputs["Base Color"])
    return r


def coord(mat, kind="Object", axis="Z", lo=0.0, hi=1.0):
    """A coordinate channel remapped so lo..hi becomes 0..1."""
    nt = mat.node_tree
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs[kind], sep.inputs[0])
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.clamp = True
    nt.links.new(sep.outputs[axis], mr.inputs["Value"])
    mr.inputs["From Min"].default_value = lo
    mr.inputs["From Max"].default_value = hi
    return mr.outputs[0]


def dense(keys, count):
    """Catmull-Rom through tuples of numbers, `count` samples, passes every key."""
    keys = [tuple(k) for k in keys]
    n = len(keys) - 1
    out = []
    for s in range(count):
        t = s / (count - 1) * n
        i = min(int(t), n - 1)
        f = t - i
        p0, p1, p2, p3 = keys[max(i - 1, 0)], keys[i], keys[i + 1], keys[min(i + 2, n)]
        row = []
        for a, b, c, d in zip(p0, p1, p2, p3):
            row.append(0.5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f
                              + (3 * b - a - 3 * c + d) * f ** 3))
        out.append(tuple(row))
    return out


def sculpt(ob, ops):
    """Push a dense mesh along its normals. ops: (a, b, (sx, sy, sz), amount), a
    soft capsule from a to b with falloff sigmas per axis; amount in metres."""
    me = ob.data
    n = len(me.vertices)
    co, nr = np.empty(n * 3), np.empty(n * 3)
    me.vertices.foreach_get("co", co)
    me.vertex_normals.foreach_get("vector", nr)
    co, nr = co.reshape(-1, 3), nr.reshape(-1, 3)
    move = np.zeros_like(co)
    for a, b, sig, amount in ops:
        a, b = np.array(a), np.array(b)
        ab = b - a
        ll = max(ab.dot(ab), 1e-12)
        t = np.clip(((co - a) * ab).sum(axis=1) / ll, 0, 1)[:, None]
        d = (co - (a + t * ab)) / np.array(sig)
        move += nr * (amount * np.exp(-.5 * (d * d).sum(axis=1)))[:, None]
    me.vertices.foreach_set("co", (co + move).ravel())
    me.update()


def solid(ob, t=0.002, offset=-1.0, inner=0, rim=0):
    m = add_mod(ob, "SOLIDIFY", "Thickness", thickness=t, offset=offset)
    m.material_offset = inner
    m.material_offset_rim = rim
    m.use_quality_normals = True
    return m


def set_mats(ob, *mats):
    ob.data.materials.clear()
    for m in mats:
        ob.data.materials.append(m)


def mirrored(ob, name, coll):
    """A copy mirrored across X with the mesh data rebuilt (no negative scale)."""
    me = ob.data.copy()
    me.name = name
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.scale(bm, vec=(-1, 1, 1), verts=bm.verts)
    bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    new = bpy.data.objects.new(name, me)
    coll.objects.link(new)
    for m in ob.modifiers:
        n = new.modifiers.new(m.name, m.type)
        for p in m.bl_rna.properties:
            if not p.is_readonly and p.identifier not in ("name",):
                try:
                    setattr(n, p.identifier, getattr(m, p.identifier))
                except Exception:
                    pass
    return new


def ribbon(name, pts, widths, thick=0.0012, up=(0, 1, 0), n=10, coll=None, count=None):
    """Flat cloth strip along a path. widths are half widths per point."""
    keys = [(*p, w) for p, w in zip(pts, widths)]
    rows = dense(keys, count or max(12, len(pts) * 5))
    path = [r[:3] for r in rows]
    rad = [(max(r[3], 0.0004), thick) for r in rows]
    return loft_path(name, path, rad, n=n, up=up, power=3.5, coll=coll)


def make_bow(name, size, mat, coll, tail=1.0, thick=None):
    """A real ribbon bow: two loops, a knot and two tails, centred at the origin,
    width along X, facing -Y. `size` is the full width in metres."""
    s = size / 2
    th = thick or size * 0.016
    parts = []
    for side in (1, -1):
        path = [(side * 0.06 * s, -0.10 * s, 0.0),
                (side * 0.45 * s, -0.20 * s, 0.10 * s),
                (side * 0.95 * s, -0.12 * s, 0.14 * s),
                (side * 1.00 * s, 0.05 * s, 0.04 * s),
                (side * 0.50 * s, 0.17 * s, 0.00),
                (side * 0.06 * s, 0.08 * s, -0.02 * s)]
        wid = [0.10 * s, 0.34 * s, 0.50 * s, 0.50 * s, 0.30 * s, 0.09 * s]
        keys = [(*p, w) for p, w in zip(path, wid)]
        rows = dense(keys, 26)
        parts.append(loft_path(f"{name}_loop", [r[:3] for r in rows],
                               [(th, r[3]) for r in rows], n=10, up=(0, 0, 1), power=3.5,
                               coll=coll, cap_start=True, cap_end=True))
        if tail:
            tail_pts = [(side * 0.05 * s, -0.12 * s, -0.03 * s),
                        (side * 0.22 * s, -0.17 * s, -0.42 * s * tail),
                        (side * 0.36 * s, -0.13 * s, -0.85 * s * tail),
                        (side * 0.44 * s, -0.16 * s, -1.25 * s * tail)]
            parts.append(ribbon(f"{name}_tail", tail_pts, [0.09 * s, 0.17 * s, 0.22 * s, 0.26 * s],
                                thick=th, up=(0, 1, 0), coll=coll, count=18))
    knot_rows = dense([(-0.10 * s, 0.04 * s, 0.13 * s), (-0.06 * s, 0.075 * s, 0.17 * s),
                       (0.06 * s, 0.075 * s, 0.17 * s), (0.10 * s, 0.04 * s, 0.13 * s)], 9)
    rings = [ring((x, -0.10 * s, 0), ry, rz, 14, (0, 1, 0), (0, 0, 1), 2.6)
             for x, ry, rz in knot_rows]
    parts.append(mesh_from_rings(f"{name}_knot", rings, coll=coll))
    bow = join(parts, name)
    set_mats(bow, mat)
    subsurf(bow, 1, 2)
    return bow


def place(ob, loc, rot=(0, 0, 0)):
    ob.location = loc
    ob.rotation_euler = rot
    return ob


def chain_links(name, path, coll, link_r=0.0032, wire=0.00062, per_link=0.0048):
    """A real chain: alternating torus links spaced along a polyline."""
    pts = [Vector(p) for p in path]
    lens = [(b - a).length for a, b in zip(pts, pts[1:])]
    total = sum(lens)
    count = max(2, int(total / per_link))
    bm = bmesh.new()
    for i in range(count):
        d = (i + 0.5) * total / count
        j = 0
        while j < len(lens) - 1 and d > lens[j]:
            d -= lens[j]
            j += 1
        t = (pts[j + 1] - pts[j]).normalized()
        c = pts[j] + t * d
        side = t.cross(Vector((1, 0, 0)) if abs(t.x) < 0.9 else Vector((0, 1, 0))).normalized()
        q = Matrix.Rotation(math.pi / 2 * (i % 2), 3, t)
        side = q @ side
        other = t.cross(side).normalized()
        segs, wr = 10, 5
        rows = []
        for a in range(segs):
            th = 2 * math.pi * a / segs
            ctr = t * (math.cos(th) * link_r * 1.25) + side * (math.sin(th) * link_r * 0.8)
            rad = (t * math.cos(th) + side * math.sin(th)).normalized()
            rows.append([bm.verts.new(c + ctr + rad * math.cos(2 * math.pi * b / wr) * wire
                                      + other * math.sin(2 * math.pi * b / wr) * wire)
                         for b in range(wr)])
        for a in range(segs):
            for b in range(wr):
                bm.faces.new((rows[a][b], rows[(a + 1) % segs][b],
                              rows[(a + 1) % segs][(b + 1) % wr], rows[a][(b + 1) % wr]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.shade_smooth()
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    return ob


def setup_review(ortho=2.0, zc=0.8):
    """Studio lights plus orthographic front, right and back review cameras."""
    sc = bpy.context.scene
    c = collection("REVIEW")
    cams = {}
    for side, loc, rot in (("front", (0, -6, zc), (math.pi / 2, 0, 0)),
                           ("right", (-6, 0, zc), (math.pi / 2, 0, -math.pi / 2)),
                           ("back", (0, 6, zc), (math.pi / 2, 0, math.pi))):
        nm = f"Review_{side}"
        cam = bpy.data.objects.get(nm)
        if cam is None:
            cam = bpy.data.objects.new(nm, bpy.data.cameras.new(nm))
            c.objects.link(cam)
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = ortho
        cam.data.clip_end = 20
        cam.location, cam.rotation_euler = loc, rot
        cams[side] = cam
    for nm, loc, energy, size in (("Key", (-2.2, -3.0, 2.8), 95, 2.5),
                                  ("Fill", (2.8, -2.2, 1.2), 40, 3.0),
                                  ("Back", (0.8, 3.2, 2.6), 70, 2.5),
                                  ("BackFill", (-2.0, 3.0, 0.8), 30, 3.0)):
        lname = f"Review_{nm}"
        l = bpy.data.objects.get(lname)
        if l is None:
            l = bpy.data.objects.new(lname, bpy.data.lights.new(lname, "AREA"))
            c.objects.link(l)
        l.location = loc
        l.rotation_euler = (Vector((0, 0, 0.9)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        l.data.energy = energy
        l.data.size = size
    w = sc.world or bpy.data.worlds.new("World")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.62, 0.62, 0.62, 1)
        bg.inputs[1].default_value = 0.7
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    return cams


def isolate(names):
    """Show only these objects in renders; returns what was changed."""
    saved = {}
    for o in bpy.data.objects:
        if o.type in ("MESH", "CURVE"):
            saved[o.name] = o.hide_render
            o.hide_render = o.name not in names
    return saved


def restore(saved):
    for k, v in saved.items():
        o = bpy.data.objects.get(k)
        if o:
            o.hide_render = v
