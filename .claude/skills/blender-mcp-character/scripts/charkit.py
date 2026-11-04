"""charkit: helpers for building a character in Blender through the Blender MCP.

Load inside Blender (execute_blender_code):

    exec(open(r"<repo>/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

Then call the functions below. Every function works on explicit objects and
returns plain data, so it can be called from short MCP snippets.

Coordinate contract (the same for every project):
- Blender metres, Z up, the character faces -Y (Blender's Front view looks at it).
- The character's LEFT side is +X.
- `Ref` maps reference-image pixels to world metres:
  world_x = (px_x - center_px) * m_per_px, world_z = (floor_px - px_y) * m_per_px.
- The review cameras use the same mapping, so a render can be laid over the
  reference pixel for pixel.
"""
import bpy, bmesh, math
import numpy as np
from mathutils import Vector, Matrix


# ---------------------------------------------------------------- scene setup

def collection(name, parent=None):
    """Get or create a collection (nested under parent or the scene)."""
    c = bpy.data.collections.get(name)
    if c is None:
        c = bpy.data.collections.new(name)
        (parent or bpy.context.scene.collection).children.link(c)
    return c


def link(obj, coll):
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    coll.objects.link(obj)
    return obj


class Ref:
    """Pixel <-> metre mapping measured from the reference sheet."""

    def __init__(self, width_px, height_px, center_px, floor_px, top_px, height_m):
        self.w, self.h = width_px, height_px
        self.cx, self.floor = center_px, floor_px
        self.s = height_m / (floor_px - top_px)

    def x(self, px):
        return (px - self.cx) * self.s

    def z(self, py):
        return (self.floor - py) * self.s

    def m(self, px_len):
        return px_len * self.s


def add_reference(path, name, ref, side="FRONT", alpha=0.6, coll=None, distance=1.0):
    """Put a reference image BEHIND the model, visible only in the matching
    orthographic view (Front = numpad 1, Back = ctrl+numpad 1, Right = numpad 3,
    Left = ctrl+numpad 3). Scale and position follow `ref` exactly."""
    img = bpy.data.images.load(path, check_existing=True)
    e = bpy.data.objects.new(name, None)
    e.empty_display_type = "IMAGE"
    e.data = img
    e.empty_display_size = max(ref.w, ref.h) * ref.s  # the longer image side in metres
    e.empty_image_offset = (-0.5, -0.5)
    e.empty_image_depth = "BACK"                      # always drawn behind geometry
    e.empty_image_side = "FRONT"                      # only from its facing side
    e.show_empty_image_perspective = False            # clean perspective views
    e.show_empty_image_orthographic = True
    e.use_empty_image_alpha = True
    e.color[3] = alpha
    zc = ref.z(ref.h / 2)
    rot = {"FRONT": (math.pi / 2, 0, 0), "BACK": (math.pi / 2, 0, math.pi),
           "RIGHT": (math.pi / 2, 0, math.pi / 2), "LEFT": (math.pi / 2, 0, -math.pi / 2)}[side]
    loc = {"FRONT": (0, distance, zc), "BACK": (0, -distance, zc),
           "RIGHT": (-distance, 0, zc), "LEFT": (distance, 0, zc)}[side]
    e.rotation_euler = rot
    e.location = loc
    (coll or bpy.context.scene.collection).objects.link(e)
    e.hide_select = True
    e.hide_render = True
    return e


# ------------------------------------------------------------ mesh building

def ring(center, rx, ry, n=16, xaxis=(1, 0, 0), yaxis=(0, 1, 0), power=2.0,
         front_flat=0.0, offset=None):
    """Points of a superellipse cross-section.
    power 2 = ellipse, >2 boxier, <2 pointier. front_flat squashes the -Y side
    (a face or a shin is flatter at the front than the back).
    offset(angle) -> extra radius, for pleats, muscles, folds."""
    c, xa, ya = Vector(center), Vector(xaxis).normalized(), Vector(yaxis).normalized()
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        ca, sa = math.cos(a), math.sin(a)
        x = rx * math.copysign(abs(ca) ** (2 / power), ca)
        y = ry * math.copysign(abs(sa) ** (2 / power), sa)
        if y < 0 and front_flat:
            y *= 1 - front_flat
        if offset:
            d = offset(a)
            k = Vector((x, y))
            if k.length > 1e-9:
                k = k.normalized() * d
                x, y = x + k.x, y + k.y
        pts.append(c + xa * x + ya * y)
    return pts


def mesh_from_rings(name, rings, cap_start=True, cap_end=True, closed=True, coll=None,
                    smooth=True):
    """Quad mesh through rings of equal length (a loft). Caps are fans that
    subdivision rounds off. Returns the object (not yet subdivided)."""
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rings]
    n = len(rings[0])
    seg = n if closed else n - 1
    for a, b in zip(vs, vs[1:]):
        for i in range(seg):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j], b[i]))
    for cap, rv, flip in ((cap_start, vs[0], True), (cap_end, vs[-1], False)):
        if cap and closed:
            ctr = bm.verts.new(sum((v.co for v in rv), Vector()) / n)
            for i in range(n):
                tri = (rv[i], rv[(i + 1) % n], ctr)
                bm.faces.new(tri[::-1] if not flip else tri)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # UVs: u around the ring (0..1, seam at index 0), v along the loft (0..1).
    # Real UVs from the start: plaid, stripes and later texture bakes use them.
    uvl = bm.loops.layers.uv.new("UVMap")
    ring_of = {v: (ri, i) for ri, r in enumerate(vs) for i, v in enumerate(r)}
    R = max(1, len(rings) - 1)
    for f in bm.faces:
        idx = [ring_of.get(lp.vert) for lp in f.loops]
        if None in idx:          # cap fan: planar UVs in a corner
            for lp in f.loops:
                lp[uvl].uv = (0.5 + lp.vert.co.x * 2, 0.5 + lp.vert.co.y * 2)
            continue
        wrap = closed and max(i for _, i in idx) == n - 1 and min(i for _, i in idx) == 0
        for lp, (ri, i) in zip(f.loops, idx):
            u = (n if (wrap and i == 0) else i) / (n if closed else n - 1)
            lp[uvl].uv = (u, ri / R)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    if smooth:
        me.shade_smooth()
    ob = bpy.data.objects.new(name, me)
    (coll or bpy.context.scene.collection).objects.link(ob)
    return ob


def section(ob, z, side=0, band=0.006):
    """Measure an evaluated mesh at height z: centre and half sizes of the
    vertices in a thin band (side=+1 only x>0, -1 only x<0). Use it to fit
    clothing (socks, sleeves, cuffs) to the body you already built."""
    dg = bpy.context.evaluated_depsgraph_get()
    e = ob.evaluated_get(dg)
    me = e.to_mesh()
    mw = ob.matrix_world
    pts = [mw @ v.co for v in me.vertices]
    e.to_mesh_clear()
    sel = [p for p in pts if abs(p.z - z) < band and (side == 0 or p.x * side > 0.005)]
    if not sel:
        return None
    xs, ys = [p.x for p in sel], [p.y for p in sel]
    return {"cx": (min(xs) + max(xs)) / 2, "cy": (min(ys) + max(ys)) / 2,
            "rx": (max(xs) - min(xs)) / 2, "ry": (max(ys) - min(ys)) / 2}


def ray_on(ob, origin, direction):
    """Ray-cast against ONE object (evaluated, with modifiers). Use this rather
    than a scene ray when other parts (legs, hair) may be in the way."""
    dg = bpy.context.evaluated_depsgraph_get()
    e = ob.evaluated_get(dg)
    inv = ob.matrix_world.inverted()
    o = inv @ Vector(origin)
    d = (inv.to_3x3() @ Vector(direction)).normalized()
    ok, loc, nor, _ = e.ray_cast(o, d)
    if not ok:
        return None
    return ob.matrix_world @ loc, (ob.matrix_world.to_3x3() @ nor).normalized(), ob.name


def surface_point(origin, direction, objs=None):
    """Ray-cast into the scene (e.g. from the front) to place an accessory ON a
    surface. Returns (location, normal, object name) or None."""
    dg = bpy.context.evaluated_depsgraph_get()
    hit, loc, nor, _, ob, _ = bpy.context.scene.ray_cast(dg, Vector(origin), Vector(direction).normalized())
    if not hit or (objs and ob.name not in objs):
        return None
    return loc, nor, ob.name


def loft_path(name, points, radii, n=12, up=(0, 0, 1), power=2.0, coll=None,
              cap_start=True, cap_end=True, twist=0.0):
    """Tube along a polyline (arm, leg, strap, cable). radii: list of (rx, ry)
    per point; rx is measured along the axis perpendicular to `up`."""
    rings = []
    pts = [Vector(p) for p in points]
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        # `up` may be one vector or one per point (e.g. "away from the head"
        # for hair clumps, so the flat side of every clump lies on the head)
        u = Vector(up[i]) if isinstance(up, (list, tuple)) and len(up) == len(pts) \
            and hasattr(up[0], "__len__") else Vector(up)
        if abs(t.dot(u)) > 0.95:
            u = Vector((0, 1, 0)) if abs(t.z) > 0.95 else Vector((0, 0, 1))
        xa = t.cross(u).normalized()
        ya = xa.cross(t).normalized()
        if twist:
            q = Matrix.Rotation(twist * i / max(1, len(pts) - 1), 3, t)
            xa, ya = q @ xa, q @ ya
        rx, ry = radii[i]
        rings.append(ring(p, rx, ry, n, xa, ya, power))
    return mesh_from_rings(name, rings, cap_start, cap_end, coll=coll)


def add_mod(ob, kind, name=None, **props):
    m = ob.modifiers.new(name or kind.title(), kind)
    for k, v in props.items():
        setattr(m, k, v)
    return m


def subsurf(ob, levels=2, render=None):
    return add_mod(ob, "SUBSURF", "Subdivision", levels=levels,
                   render_levels=render if render is not None else levels)


def apply_all(ob):
    with bpy.context.temp_override(object=ob, active_object=ob, selected_objects=[ob]):
        for m in list(ob.modifiers):
            bpy.ops.object.modifier_apply(modifier=m.name)


def mirror_x(ob, clip=True):
    return add_mod(ob, "MIRROR", "Mirror", use_axis=(True, False, False), use_clip=clip)


def strand(name, points, width, thickness, taper=(1.0, 0.0), coll=None, resolution=8,
           tilt=0.0, twist=0.0, flat=True):
    """Hair clump / ribbon / cord as a bevelled curve with a taper. The cross
    section is a flattened ellipse (flat=True) so clumps read like anime hair.
    Converted to mesh later with to_mesh()."""
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    cu.resolution_u = resolution
    cu.twist_mode = "MINIMUM"
    cu.use_fill_caps = True
    sp = cu.splines.new("BEZIER")
    sp.bezier_points.add(len(points) - 1)
    for i, p in enumerate(points):
        bp = sp.bezier_points[i]
        bp.co = p
        bp.handle_left_type = bp.handle_right_type = "AUTO"
        t = i / max(1, len(points) - 1)
        bp.radius = taper[0] + (taper[1] - taper[0]) * t
        bp.tilt = tilt + twist * t
    ob = bpy.data.objects.new(name, cu)
    (coll or bpy.context.scene.collection).objects.link(ob)
    # Cross-section: a flattened ellipse (or round when flat=False), width and
    # thickness in metres; bp.radius tapers it along the strand.
    cu.bevel_mode = "OBJECT"
    cu.bevel_object = _ellipse_profile(width, thickness if flat else width)
    return ob


def _ellipse_profile(rx, ry, n=10):
    key = f"_prof_{rx:.4f}_{ry:.4f}"
    ob = bpy.data.objects.get(key)
    if ob:
        return ob
    cu = bpy.data.curves.new(key, "CURVE")
    sp = cu.splines.new("POLY")
    sp.points.add(n - 1)
    for i in range(n):
        a = 2 * math.pi * i / n
        sp.points[i].co = (rx * math.cos(a), ry * math.sin(a), 0, 1)
    sp.use_cyclic_u = True
    ob = bpy.data.objects.new(key, cu)
    c = collection("_helpers")
    c.objects.link(ob)
    c.hide_render = True
    ob.hide_viewport = True
    return ob


def to_mesh(ob):
    """Convert a curve/text object into a mesh object in place (keeps name)."""
    with bpy.context.temp_override(object=ob, active_object=ob, selected_objects=[ob],
                                   selected_editable_objects=[ob]):
        bpy.ops.object.convert(target="MESH")
    return bpy.data.objects[ob.name]


def join(objs, name):
    objs = [o for o in objs if o]
    with bpy.context.temp_override(object=objs[0], active_object=objs[0],
                                   selected_objects=objs, selected_editable_objects=objs):
        bpy.ops.object.join()
    objs[0].name = name
    objs[0].data.name = name
    return objs[0]


def shrink_offset(ob, target, offset, vgroup=""):
    """Fit clothing to the body: shrinkwrap onto `target` then push out."""
    return add_mod(ob, "SHRINKWRAP", "FitToBody", target=target, wrap_method="NEAREST_SURFACEPOINT",
                   wrap_mode="OUTSIDE_SURFACE", offset=offset, vertex_group=vgroup)


def stats(objs=None):
    """Triangle count and dimensions, for budgets and the report."""
    dg = bpy.context.evaluated_depsgraph_get()
    out = {}
    for o in objs or [o for o in bpy.data.objects if o.type == "MESH" and not o.hide_get()]:
        e = o.evaluated_get(dg)
        me = e.to_mesh()
        tris = sum(len(p.vertices) - 2 for p in me.polygons)
        out[o.name] = {"tris": tris, "dims": [round(d, 3) for d in o.dimensions]}
        e.to_mesh_clear()
    out["_total_tris"] = sum(v["tris"] for v in out.values())
    return out


# ------------------------------------------------------- skin-skeleton bodies

def skin_body(name, joints, coll=None, root="pelvis"):
    """One connected quad base mesh from a joint list
    [(name, (x, y, z), (rA, rB), parent_name), ...] with a Skin modifier.
    The skin radius is only a start; fit_to_skeleton() sets the real shape."""
    old = bpy.data.objects.get(name)
    if old:
        bpy.data.objects.remove(old)
    bm = bmesh.new()
    vid = {}
    for jn, loc, r, par in joints:
        vid[jn] = bm.verts.new(loc)
    for jn, loc, r, par in joints:
        if par:
            bm.edges.new((vid[par], vid[jn]))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    (coll or bpy.context.scene.collection).objects.link(ob)
    sk = ob.modifiers.new("Skin", "SKIN")
    sk.branch_smoothing = 0.5
    for i, (jn, loc, r, par) in enumerate(joints):
        sv = me.skin_vertices[0].data[i]
        m = max(r)
        sv.radius = (m, m)
        sv.use_root = jn == root
    return ob


def _seg_axes(u):
    """Cross-section axes for a bone direction: (A, B).
    Vertical bones: A = X (width), B = Y (depth).
    Bones along X (arms, fingers): A = Y (hand width), B = Z (thickness).
    Bones along Y (feet): A = X, B = Z."""
    X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))
    if abs(u.z) >= max(abs(u.x), abs(u.y)):
        a, b = X, Y
    elif abs(u.x) >= abs(u.y):
        a, b = Y, Z
    else:
        a, b = X, Z
    a = (a - u * a.dot(u)).normalized()
    b = u.cross(a).normalized() if u.cross(a).dot(b) > 0 else -u.cross(a).normalized()
    return a, b


def fit_to_skeleton(ob, joints, subdivide=1, smooth=4, power=None, bumps=()):
    """Apply Skin (+ `subdivide` Catmull-Clark levels), then move every vertex
    onto the elliptic cross-section given by the joint radii (rA, rB),
    interpolated along its nearest bone. Proportions now come from YOUR numbers
    (measured on the reference), not from the Skin modifier's guesses.
    power: {joint: superellipse power} for boxier/pointier sections.
    bumps: [(center, radius, offset_vector)] gaussian pushes (bust, glutes,
    knee caps, calf muscle, shoulder blades)."""
    if subdivide:
        subsurf(ob, subdivide)
    apply_all(ob)
    J = {jn: (Vector(loc), r) for jn, loc, r, par in joints}
    segs = [(par, jn) for jn, loc, r, par in joints if par]
    me = ob.data
    co = [v.co.copy() for v in me.vertices]
    info = []
    for v in co:
        best = None
        for p, c in segs:
            a, b = J[p][0], J[c][0]
            ab = b - a
            t = max(0.0, min(1.0, (v - a).dot(ab) / ab.length_squared))
            d = (v - (a + ab * t)).length
            if best is None or d < best[0]:
                best = (d, p, c, t)
        info.append(best)
    # normalise by the outermost vertex of each segment slice (k = 1 on the sides)
    bins = {}
    for v, (d, p, c, t) in zip(co, info):
        key = (p, c, min(9, int(t * 10)))
        bins[key] = max(bins.get(key, 0), d)
    power = power or {}
    for i, (v, (d, p, c, t)) in enumerate(zip(co, info)):
        a, b = J[p][0], J[c][0]
        u = (b - a).normalized()
        ctr = a + (b - a) * t
        along = v - ctr
        perp = along - u * along.dot(u)
        k = perp.length / max(bins[(p, c, min(9, int(t * 10)))], 1e-9)
        A, B = _seg_axes(u)
        th = math.atan2(perp.dot(B), perp.dot(A))
        rA = J[p][1][0] + (J[c][1][0] - J[p][1][0]) * t
        rB = J[p][1][1] + (J[c][1][1] - J[p][1][1]) * t
        pw = power.get(p, 2.0) + (power.get(c, 2.0) - power.get(p, 2.0)) * t
        ca, sa = math.cos(th), math.sin(th)
        r = 1.0 / ((abs(ca) / rA) ** pw + (abs(sa) / rB) ** pw) ** (1 / pw)
        new = ctr + u * along.dot(u) + (A * ca + B * sa) * r * k
        for bc, br, off in bumps:
            w = math.exp(-((new - Vector(bc)).length / br) ** 2)
            new += Vector(off) * w
        me.vertices[i].co = new
    if smooth:
        bm = bmesh.new()
        bm.from_mesh(me)
        for _ in range(smooth):   # volume-preserving, so the measured sizes stay
            bmesh.ops.smooth_laplacian_vert(bm, verts=bm.verts, lambda_factor=0.4,
                                            lambda_border=0.0, use_x=True, use_y=True,
                                            use_z=True, preserve_volume=True)
        bm.to_mesh(me)
        bm.free()
    me.shade_smooth()
    return ob


# ---------------------------------------------------- procedural toon shading

class Nodes:
    """Tiny node-graph helper so procedural textures stay readable in code."""

    def __init__(self, mat):
        mat.use_nodes = True
        self.nt = mat.node_tree
        self.nt.nodes.clear()
        self.x = -1200

    def new(self, kind, **inputs):
        n = self.nt.nodes.new(kind)
        n.location = (self.x, len(self.nt.nodes) * -40)
        self.x += 60
        for k, v in inputs.items():
            if k.startswith("_"):
                setattr(n, k[1:], v)
            else:
                self.set(n.inputs[k], v)
        return n

    def set(self, sock, v):
        if hasattr(v, "is_output") or hasattr(v, "links"):   # a socket
            self.nt.links.new(v, sock)
        else:
            sock.default_value = v

    def math(self, op, a, b=0.0, clamp=False):
        n = self.new("ShaderNodeMath", _operation=op, _use_clamp=clamp)
        self.set(n.inputs[0], a)
        self.set(n.inputs[1], b)
        return n.outputs[0]

    def mix(self, fac, a, b, blend="MIX"):
        n = self.new("ShaderNodeMix", _data_type="RGBA", _blend_type=blend)
        self.set(n.inputs[0], fac)
        self.set(n.inputs[6], a)
        self.set(n.inputs[7], b)
        return n.outputs[2]

    def uv(self):
        n = self.new("ShaderNodeSeparateXYZ")
        self.set(n.inputs[0], self.new("ShaderNodeTexCoord").outputs["UV"])
        return n.outputs[0], n.outputs[1]

    def coords(self, kind="Object"):
        n = self.new("ShaderNodeSeparateXYZ")
        self.set(n.inputs[0], self.new("ShaderNodeTexCoord").outputs[kind])
        return n.outputs[0], n.outputs[1], n.outputs[2]

    def ellipse(self, u, v, cu, cv, ru, rv):
        """0 at the centre, 1 on the ellipse edge."""
        du = self.math("DIVIDE", self.math("SUBTRACT", u, cu), ru)
        dv = self.math("DIVIDE", self.math("SUBTRACT", v, cv), rv)
        return self.math("SQRT", self.math("ADD", self.math("MULTIPLY", du, du),
                                           self.math("MULTIPLY", dv, dv)))

    def inside(self, d, edge=1.0, soft=0.02):
        """1 inside (d < edge), 0 outside, with a small anti-aliased edge."""
        n = self.new("ShaderNodeMapRange", _clamp=True)
        self.set(n.inputs["Value"], d)
        n.inputs["From Min"].default_value = edge
        n.inputs["From Max"].default_value = edge - soft
        return n.outputs[0]

    def stripes(self, coord, count, width, offset=0.0):
        """1 on stripes: fract(coord*count + offset) < width."""
        f = self.math("FRACT", self.math("ADD", self.math("MULTIPLY", coord, count), offset))
        return self.math("LESS_THAN", f, width)


def toon_material(name, base, shadow=None, pattern=None, steps=(0.42,), outline=False,
                  emission=1.0, alpha=None):
    """Cel-shaded material (Eevee): light -> Shader to RGB -> constant ramp ->
    lit/shadow colour. base: RGB tuple, or pattern(Nodes) -> colour socket for
    procedural textures (plaid, stripes, iris, blush). shadow: multiplier tint."""
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    N = Nodes(mat)
    col = pattern(N) if pattern else None
    if col is None:
        col = N.new("ShaderNodeRGB").outputs[0]
        col.default_value = (*base, 1)
    # named hook: bake_base_color() bakes exactly this (the unlit pattern)
    hook = N.new("NodeReroute")
    hook.name = hook.label = "BaseColor"
    N.nt.links.new(col, hook.inputs[0])
    col = hook.outputs[0]
    tint = shadow or (0.78, 0.72, 0.82)
    dark = N.mix(1.0, col, (*tint, 1), "MULTIPLY")
    diff = N.new("ShaderNodeBsdfDiffuse")
    s2r = N.new("ShaderNodeShaderToRGB")
    N.nt.links.new(diff.outputs[0], s2r.inputs[0])
    ramp = N.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    ramp.color_ramp.elements[0].color = (0, 0, 0, 1)
    ramp.color_ramp.elements[1].position = steps[0]
    ramp.color_ramp.elements[1].color = (1, 1, 1, 1)
    bw = N.new("ShaderNodeRGBToBW")
    N.nt.links.new(s2r.outputs[0], bw.inputs[0])
    N.nt.links.new(bw.outputs[0], ramp.inputs[0])
    lit = N.mix(ramp.outputs[0], dark, col)
    # Colours are typed as sRGB values picked from the sketch; Blender works in
    # linear light, so convert once here (otherwise everything looks washed out).
    gam = N.new("ShaderNodeGamma", Gamma=2.2)
    N.set(gam.inputs["Color"], lit)
    lit = gam.outputs[0]
    em = N.new("ShaderNodeEmission", Strength=emission)
    N.set(em.inputs["Color"], lit)
    out = N.new("ShaderNodeOutputMaterial")
    if alpha is not None:
        tr = N.new("ShaderNodeBsdfTransparent")
        mx = N.new("ShaderNodeMixShader")
        N.set(mx.inputs[0], alpha)
        N.nt.links.new(tr.outputs[0], mx.inputs[1])
        N.nt.links.new(em.outputs[0], mx.inputs[2])
        N.nt.links.new(mx.outputs[0], out.inputs["Surface"])
    else:
        N.nt.links.new(em.outputs[0], out.inputs["Surface"])
    mat.diffuse_color = (*(base or (0.5, 0.5, 0.5)), 1)   # solid-view colour
    return mat


def outline_material():
    mat = bpy.data.materials.get("Outline") or bpy.data.materials.new("Outline")
    N = Nodes(mat)
    em = N.new("ShaderNodeEmission", Color=(0.08, 0.07, 0.10, 1), Strength=1.0)
    out = N.new("ShaderNodeOutputMaterial")
    N.nt.links.new(em.outputs[0], out.inputs["Surface"])
    mat.use_backface_culling = True
    mat.diffuse_color = (0.08, 0.07, 0.1, 1)
    return mat


def add_outline(ob, thickness=0.0018):
    """Inverted-hull outline (game standard for anime): a Solidify with flipped
    normals and an outline material that culls back faces."""
    mat = outline_material()
    if mat.name not in ob.data.materials:
        ob.data.materials.append(mat)
    m = ob.modifiers.get("Outline") or ob.modifiers.new("Outline", "SOLIDIFY")
    m.thickness = thickness
    m.offset = 1.0
    m.use_flip_normals = True
    m.use_rim = False
    m.material_offset = len(ob.data.materials) - 1
    return m


def bake_base_color(ob, path, size=1024, margin=8):
    """Bake the procedural base colour (the 'BaseColor' hook, no lighting) of
    every material on `ob` into ONE image on its active UV map. This is how a
    procedural look reaches FBX/GLB/Roblox: game engines cannot run Blender
    nodes, but they can use this texture with their own toon shader.
    Needs real, non-overlapping UVs (check them first)."""
    sc = bpy.context.scene
    img = bpy.data.images.new(f"{ob.name}_BaseColor", size, size, alpha=False)
    saved = []
    for mat in {s.material for s in ob.material_slots if s.material}:
        nt = mat.node_tree
        hook = nt.nodes.get("BaseColor")
        out = next((n for n in nt.nodes if n.type == "OUTPUT_MATERIAL"), None)
        if not hook or not out:
            continue
        old = [l.from_socket for l in out.inputs["Surface"].links]
        gam = nt.nodes.new("ShaderNodeGamma")
        gam.inputs["Gamma"].default_value = 2.2
        em = nt.nodes.new("ShaderNodeEmission")
        nt.links.new(hook.outputs[0], gam.inputs["Color"])
        nt.links.new(gam.outputs[0], em.inputs["Color"])
        nt.links.new(em.outputs[0], out.inputs["Surface"])
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = img
        nt.nodes.active = tex
        saved.append((nt, out, old, (gam, em, tex)))
    old_engine = sc.render.engine
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 1
    sc.render.bake.margin = margin
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    disabled = [m for m in ob.modifiers if m.type == "SOLIDIFY" and m.name == "Outline" and m.show_render]
    for m in disabled:
        m.show_render = False
    bpy.ops.object.bake(type="EMIT")
    for m in disabled:
        m.show_render = True
    sc.render.engine = old_engine
    for nt, out, old, tmp in saved:
        for n in tmp:
            nt.nodes.remove(n)
        if old:
            nt.links.new(old[0], out.inputs["Surface"])
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    return path


def set_material(ob, mat):
    ob.data.materials.clear()
    ob.data.materials.append(mat)


# --------------------------------------------------------------- review views

def review_cameras(ref, name="Review"):
    """Front and back orthographic cameras framing EXACTLY like the reference
    images, so renders overlay the references pixel for pixel."""
    sc = bpy.context.scene
    coll = collection("REVIEW")
    cams = {}
    for side, y, rz in (("front", -6.0, 0.0), ("back", 6.0, math.pi),
                        ("right", None, None), ("left", None, None)):
        cname = f"{name}_{side}"
        cam = bpy.data.objects.get(cname)
        if cam is None:
            cam = bpy.data.objects.new(cname, bpy.data.cameras.new(cname))
            coll.objects.link(cam)
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = max(ref.w, ref.h) * ref.s
        cam.data.clip_end = 20
        zc = ref.z(ref.h / 2)
        if side == "front":
            cam.location, cam.rotation_euler = (0, -6, zc), (math.pi / 2, 0, 0)
        elif side == "back":
            cam.location, cam.rotation_euler = (0, 6, zc), (math.pi / 2, 0, math.pi)
        elif side == "right":   # looks at the character's right side
            cam.location, cam.rotation_euler = (-6, 0, zc), (math.pi / 2, 0, -math.pi / 2)
        else:
            cam.location, cam.rotation_euler = (6, 0, zc), (math.pi / 2, 0, math.pi / 2)
        cams[side] = cam
    sc.render.resolution_x, sc.render.resolution_y = ref.w, ref.h
    sc.render.resolution_percentage = 100
    return cams


def shot(path, target, direction=(-1, -1, 0.3), distance=2.5, lens=50, size=(900, 900),
         engine="BLENDER_WORKBENCH"):
    """Perspective close-up for checking a detail (hand, face, shoe) from any
    angle. direction points from the target toward the camera."""
    sc = bpy.context.scene
    cam = bpy.data.objects.get("Review_shot")
    if cam is None:
        cam = bpy.data.objects.new("Review_shot", bpy.data.cameras.new("Review_shot"))
        collection("REVIEW").objects.link(cam)
    d = Vector(direction).normalized()
    cam.location = Vector(target) + d * distance
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    cam.data.type, cam.data.lens, cam.data.clip_start = "PERSP", lens, 0.01
    old = (sc.render.resolution_x, sc.render.resolution_y)
    sc.render.resolution_x, sc.render.resolution_y = size
    render_view(cam, path, engine)
    sc.render.resolution_x, sc.render.resolution_y = old
    return path


def render_view(cam, path, engine=None, transparent=False):
    sc = bpy.context.scene
    old = (sc.camera, sc.render.engine, sc.render.film_transparent)
    sc.camera = cam
    if engine:
        sc.render.engine = engine
    sc.render.film_transparent = transparent
    sc.render.filepath = path
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    bpy.ops.render.render(write_still=True)
    sc.camera, sc.render.engine, sc.render.film_transparent = old
    return path


def _pixels(path):
    img = bpy.data.images.load(path, check_existing=False)
    w, h = img.size
    a = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1]
    bpy.data.images.remove(img)
    return a


def reference_mask(path, light=0.90, floor_cut=None):
    """Silhouette of a line-art reference on a white background: flood-fill the
    background from the border through light pixels; everything not reached is
    the figure (so white skin/shirt inside the outline still counts)."""
    a = _pixels(path)
    lum = a[:, :, :3].mean(axis=2)
    sat = a[:, :, :3].max(axis=2) - a[:, :, :3].min(axis=2)
    open_ = (lum > light) | ((lum > 0.6) & (sat < 0.12) & (np.arange(a.shape[0])[:, None] > (floor_cut or 10**9)))
    bg = np.zeros_like(open_)
    bg[0, :] = bg[-1, :] = bg[:, 0] = bg[:, -1] = True
    bg &= open_
    for _ in range(2000):
        g = bg.copy()
        g[1:, :] |= bg[:-1, :]; g[:-1, :] |= bg[1:, :]
        g[:, 1:] |= bg[:, :-1]; g[:, :-1] |= bg[:, 1:]
        g &= open_
        if (g == bg).all():
            break
        bg = g
    return ~bg


def render_mask(path):
    a = _pixels(path)
    return a[:, :, 3] > 0.5


def compare(ref_path, render_path, out_path, bands=None, floor_cut=None):
    """Overlay reference vs render silhouettes and score them.
    Writes out_path: grey = both, RED = only in the reference (model is missing
    something there), BLUE = only in the model (model sticks out).
    bands: {"head": (y0, y1), ...} pixel rows to score separately."""
    r = reference_mask(ref_path, floor_cut=floor_cut)
    m = render_mask(render_path)
    h, w = r.shape
    img = np.ones((h, w, 4), dtype=np.float32)
    img[r & m, :3] = 0.55
    img[r & ~m, :3] = (0.95, 0.15, 0.15)
    img[~r & m, :3] = (0.15, 0.35, 0.95)
    out = bpy.data.images.new("compare_tmp", w, h)
    out.pixels[:] = img[::-1].ravel()
    out.filepath_raw = out_path
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)

    def iou(sl):
        rr, mm = r[sl], m[sl]
        u = (rr | mm).sum()
        return round(float((rr & mm).sum() / u), 3) if u else None

    res = {"iou_total": iou(slice(None))}
    for k, (y0, y1) in (bands or {}).items():
        res[f"iou_{k}"] = iou(slice(y0, y1))
        rr, mm = r[y0:y1], m[y0:y1]
        res[f"missing_px_{k}"] = int((rr & ~mm).sum())
        res[f"extra_px_{k}"] = int((~rr & mm).sum())
    return res


def side_by_side(paths, out_path, alpha_bg=(1, 1, 1)):
    """Put images of equal height next to each other (reference | render)."""
    arrs = []
    for p in paths:
        a = _pixels(p)
        al = a[:, :, 3:4]
        a[:, :, :3] = a[:, :, :3] * al + np.array(alpha_bg) * (1 - al)
        a[:, :, 3] = 1
        arrs.append(a)
    h = min(a.shape[0] for a in arrs)
    img = np.concatenate([a[:h] for a in arrs], axis=1)
    out = bpy.data.images.new("sbs_tmp", img.shape[1], h)
    out.pixels[:] = img[::-1].ravel()
    out.filepath_raw = out_path
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)
    return out_path


def crop_image(path, box, out_path, scale=2):
    """Zoom into a region (x0, y0, x1, y1 in pixels, top-left origin) to check details."""
    a = _pixels(path)
    x0, y0, x1, y1 = box
    c = a[y0:y1, x0:x1].repeat(scale, 0).repeat(scale, 1)
    out = bpy.data.images.new("crop_tmp", c.shape[1], c.shape[0])
    out.pixels[:] = c[::-1].ravel()
    out.filepath_raw = out_path
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)
    return out_path
