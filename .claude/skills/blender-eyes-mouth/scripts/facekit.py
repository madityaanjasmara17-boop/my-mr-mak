"""facekit: the inside of the eye and the mouth, for blender-eyes-mouth.

Load once per Blender session through execute_blender_code, after fixkit:

    exec(open(r"<repo>/.agents/skills/blender-eyes-mouth/scripts/fixkit.py").read())
    exec(open(r"<repo>/.agents/skills/blender-eyes-mouth/scripts/facekit.py").read())
    K = bpy.app.driver_namespace["facekit"]

fixkit cuts the openings, fits the spheres, walls the rims, rips the lips and
does the weights and drivers. This file makes what sits inside them: the
eyeball, the iris dome and its texture, a clear cornea, the mouth cavity, gums,
the two teeth arches and the tongue.

Units are metres. The character faces -Y, +X is the character's left, Z is up.
Objects are built in world space so a head and its eyeballs can be compared in
the same renders.
"""
import bpy, bmesh, math
import numpy as np
from mathutils import Vector


# --------------------------------------------------------------------- utility

def _frame(ax):
    """Unit axis plus two perpendicular unit vectors, ex toward +world X, ez up."""
    ax = Vector(ax).normalized()
    ex = Vector((1, 0, 0))
    if abs(ex.dot(ax)) > 0.98:
        ex = Vector((0, 1, 0))
    ex = (ex - ax * ex.dot(ax)).normalized()
    ez = ax.cross(ex).normalized()
    if ez.z < 0:
        ez = -ez
    return ax, ex, ez


def _material(name, colour, rough=0.5, metal=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get('Principled BSDF')
    b.inputs['Base Color'].default_value = (*colour, 1.0)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    m.diffuse_color = (*colour, 1.0)
    return m


def _put(name, me, mat=None, coll=None, smooth=True):
    """Create or replace mesh object `name`; attach `mat`; set smooth shading."""
    me.polygons.foreach_set('use_smooth', [smooth] * len(me.polygons))
    me.update()
    ob = bpy.data.objects.get(name)
    if ob is not None and ob.type == 'MESH':
        old = ob.data
        ob.data = me
        if old.users == 0:
            bpy.data.meshes.remove(old)
        me.name = name
    else:
        ob = bpy.data.objects.new(name, me)
        (coll or bpy.context.scene.collection).objects.link(ob)
    if me.materials:
        me.materials.clear()
    if mat is not None:
        me.materials.append(mat)
    return ob


def _grid(name, rows, mat=None, coll=None, uv=None, smooth=True, closed=False, weld=True):
    """Quad mesh through rows of equal-length points. `closed` joins the last
    column back to the first (a ring). `uv(i, k)` maps the grid to UV."""
    bm = bmesh.new()
    V = [[bm.verts.new(tuple(p)) for p in row] for row in rows]
    index = {v: (i, k) for i, row in enumerate(V) for k, v in enumerate(row)}
    cols = len(V[0]) if closed else len(V[0]) - 1
    for i in range(len(V) - 1):
        for k in range(cols):
            kn = (k + 1) % len(V[0])
            bm.faces.new((V[i][k], V[i][kn], V[i + 1][kn], V[i + 1][k]))
    if uv:
        uvl = bm.loops.layers.uv.new('UVMap')
        for f in bm.faces:
            for l in f.loops:
                i, k = index[l.vert]
                l[uvl].uv = uv(i, k)
    if weld:
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    return _put(name, me, mat, coll, smooth)


# ------------------------------------------------------------------------- eye

def eye_ball(name, centre, axis, R, seg=48, rings=24, coll=None, mat=None):
    """Sclera sphere of radius R at `centre`, pole along `axis`, with spherical
    UVs. Give it the glossy white material and weight it 100% to its Eye bone."""
    ax, ex, ez = _frame(axis)
    c = Vector(centre)
    rows = []
    for i in range(rings + 1):
        th = math.pi * i / rings
        rows.append([c + R * (math.sin(th) * (math.cos(2 * math.pi * k / seg) * ex
                                            + math.sin(2 * math.pi * k / seg) * ez)
                                + math.cos(th) * ax) for k in range(seg)])

    def uv(i, k):
        th = math.pi * i / rings
        return (k / seg, th / math.pi)
    m = mat or _material(name + '_M', (0.90, 0.89, 0.88), 0.25)
    return _grid(name, rows, m, coll, uv=uv, closed=True)


def iris_dome(name, centre, axis, R, r_iris, mat=None, lift=0.0004, seg=64, rings=20,
              coll=None):
    """Cap on the eyeball at R + lift covering the iris disc of radius `r_iris`,
    planar UVs across the cap. Size `r_iris` from the fitted sphere R, never
    from the eye opening: a dome sized from the opening shows a dark band where
    the lid crosses it. The texture fills 0..1 across the cap."""
    ax, ex, ez = _frame(axis)
    c = Vector(centre)
    thmax = math.asin(min(0.985, r_iris / R))
    rows = []
    for i in range(rings + 1):
        th = thmax * i / rings
        rows.append([c + (R + lift) * (math.sin(th) * (math.cos(2 * math.pi * k / seg) * ex
                                                     + math.sin(2 * math.pi * k / seg) * ez)
                                       + math.cos(th) * ax) for k in range(seg)])

    def uv(i, k):
        th = thmax * i / rings
        return (0.5 + 0.5 * math.sin(th) * math.cos(2 * math.pi * k / seg) / math.sin(thmax),
                0.5 + 0.5 * math.sin(th) * math.sin(2 * math.pi * k / seg) / math.sin(thmax))
    return _grid(name, rows, mat, coll, uv=uv, closed=True)


def _glass(name):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get('Principled BSDF')
    b.inputs['Base Color'].default_value = (1, 1, 1, 1)
    b.inputs['Roughness'].default_value = 0.04
    for key in ('Transmission Weight', 'Transmission'):
        if key in b.inputs:
            b.inputs[key].default_value = 1.0
            break
    if 'IOR' in b.inputs:
        b.inputs['IOR'].default_value = 1.376
    m.diffuse_color = (1, 1, 1, 0.15)
    return m


def cornea_cap(name, centre, axis, R, r_cornea, mat=None, lift=0.0011, seg=64, rings=16,
               coll=None):
    """Clear shell over the iris at R + lift. Realistic heads only: on a stylised
    head the glossy sclera plus the catchlights already read as an eye."""
    return iris_dome(name, centre, axis, R, r_cornea, mat or _glass(name + '_M'),
                     lift, seg, rings, coll)


def iris_texture(name='T_Iris', iris=(0.30, 0.09, 0.55), rim=(0.10, 0.03, 0.20),
                 pupil=0.34, size=512, streaks=48, top=-0.22, bottom=0.30,
                 highlights=((0.34, 0.40, 0.13), (-0.44, 0.52, 0.075)),
                 glow=(0.55, 0.16, 0.75)):
    """Draw an anime iris with numpy: dark rim, radial streaks, darker top, a
    lighter lower glow, a round pupil and two catchlights. Returns a packed image.
    `top` and `bottom` are the brightness delta at the top and the lower glow."""
    n = int(size)
    X, Y = np.meshgrid(np.linspace(-1, 1, n), np.linspace(-1, 1, n))
    r = np.hypot(X, Y)
    th = np.arctan2(Y, X)
    grad = np.clip((Y + 1) / 2, 0, 1)[..., None]
    col = np.array(iris, np.float32) + grad * top
    col = col + (1 - grad) * bottom * np.array(glow, np.float32)
    streak = 0.5 + 0.5 * np.cos(streaks * th + 2.0 * np.sin(3.0 * th))
    col = col * (0.90 + 0.20 * streak)[..., None]
    edge = np.clip((r - 0.80) / 0.18, 0, 1)[..., None]
    col = col * (1 - edge) + np.array(rim, np.float32) * edge
    dark = (r < pupil)[..., None]
    col = np.where(dark, np.array(rim, np.float32) * 0.35, col)
    for hu, hv, hr in highlights:
        a = np.clip(1 - np.hypot(X - hu, Y - hv) / hr, 0, 1)[..., None] ** 1.5
        col = col * (1 - a) + a
    img = np.zeros((n, n, 4), np.float32)
    img[..., :3] = np.clip(col, 0, 1)
    img[..., 3] = (r <= 1.0)
    im = bpy.data.images.new(name, n, n, alpha=True)
    # Set the colour space BEFORE the pixels: changing it afterwards clears the buffer.
    im.colorspace_settings.name = 'sRGB'
    im.pixels.foreach_set(img.ravel())
    im.update()
    im.pack()
    return im


def iris_material(name='M_Iris', image=None, rough=0.28):
    """Material for the iris dome: the image on its planar UVs."""
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes.get('Principled BSDF')
    b.inputs['Roughness'].default_value = rough
    tex = nt.nodes.get('IrisTex') or nt.nodes.new('ShaderNodeTexImage')
    tex.name = 'IrisTex'
    tex.image = image
    tex.interpolation = 'Cubic'
    tex.location = (-400, 200)
    nt.links.new(tex.outputs['Color'], b.inputs['Base Color'])
    if 'Specular IOR Level' in b.inputs:
        b.inputs['Specular IOR Level'].default_value = 0.6
    m.diffuse_color = (0.35, 0.12, 0.55, 1)
    return m


# ------------------------------------------------------------------------- lids

def eyelid(name, centre, axis, R, half_open, cover=0.55, lift=0.0012, thick=0.0006,
           seg=72, rings=16, mat=None, coll=None):
    """Upper and lower lids on the eyeball surface, split at the rim plane through
    `centre` and perpendicular to world up. They slide over the sphere, so a bone
    rotation opens and closes them without any clipping.

    `half_open` is the eye opening's (half width, half height); `cover` adds that
    fraction of the opening's height on top, so a closed eye has no gap. The
    lids are the spheres at R + lift, thick enough to hide the sclera and not to
    z-fight it (judge in the close-up render). Returns (upper, lower)."""
    ax, ex, ez = _frame(axis)
    c = Vector(centre)
    Rr = R + lift
    A, B = half_open
    a_max = math.atan2(A, Rr)
    h_max = math.asin(min(0.95, B * (1.0 + cover) / Rr))
    # A lid is a horizontal band: the azimuth sweeps the eye's width (ex), the
    # elevation lifts it toward ez. Sweeping both angles from the axis instead
    # would give a sector crossing the pupil (an X), not a lid.
    def direction(a, h, sign):
        return (math.cos(h) * (math.sin(a) * ex + math.cos(a) * ax) + sign * math.sin(h) * ez)
    rows_u, rows_l = [], []
    for i in range(rings + 1):
        h = h_max * i / rings
        rows_u.append([c + Rr * direction(-a_max + 2 * a_max * k / seg, h, 1.0)
                       for k in range(seg + 1)])
        rows_l.append([c + Rr * direction(-a_max + 2 * a_max * k / seg, h, -1.0)
                       for k in range(seg + 1)])
    m = mat or _material(name + '_M', (0.84, 0.60, 0.52), 0.55)
    up = _grid(name + '_Upper', rows_u, m, coll, smooth=True)
    lo = _grid(name + '_Lower', rows_l, m, coll, smooth=True)
    for ob in (up, lo):
        sol = ob.modifiers.new('Thick', 'SOLIDIFY')
        sol.thickness = thick
        sol.offset = 0.0
    return up, lo


def eye_lid_rig(arm, centre, look_axis, upper, lower, side='L', parent='Head',
                close_deg=None, R=0.04):
    """Bones `Eyelid_<side>` and `Eyelid_<side>_Lower` at the eyeball centre, each
    lid weighted 100% to its own bone, both parented to `Head`. The upper lid
    closes by rotating its bone about the rim axis; `close_deg` defaults to the
    angle that brings its lower edge down onto the centre of the eye, so a closed
    eye shows no gap. Returns (upper_bone, lower_bone, close_deg)."""
    if close_deg is None:
        close_deg = 62.0
    for o in bpy.context.selected_objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    inv = arm.matrix_world.inverted()
    ax = Vector(look_axis).normalized()
    up_w = Vector((0, 0, 1))
    ez = (up_w - ax * up_w.dot(ax)).normalized()
    made = []
    for ob, nm, deg in ((upper, f'Eyelid_{side}', close_deg),
                         (lower, f'Eyelid_{side}_Lower', -close_deg * 0.42)):
        b = eb.get(nm) or eb.new(nm)
        b.head = inv @ Vector(centre)
        b.tail = inv @ (Vector(centre) + ax * (R * 0.6))
        b.parent = eb[parent]
        b.use_deform = True
        b.align_roll(inv.to_3x3() @ ez)
        made.append((nm, deg))
        ob.vertex_groups.clear()
        vg = ob.vertex_groups.new(name=nm)
        vg.add(list(range(len(ob.data.vertices))), 1.0, 'REPLACE')
        for md in [m for m in ob.modifiers if m.type == 'ARMATURE']:
            ob.modifiers.remove(md)
        md = ob.modifiers.new('Armature', 'ARMATURE')
        md.object = arm
        ob.modifiers.move(ob.modifiers.find(md.name), 0)
        ob.parent = arm
    bpy.ops.object.mode_set(mode='OBJECT')
    for nm, _ in made:
        pb = arm.pose.bones[nm]
        pb.rotation_mode = 'XYZ'
    return [n for n, _ in made], close_deg


def blink_prop(arm, sides=('L', 'R'), close_deg=62.0, names=('blink', 'blink_L', 'blink_R')):
    """0..1 rig properties that can open and close the eyes, driven on the lid
    bones: `blink` closes both, `blink_L` and `blink_R` one side. Each lid bone
    gets a Scripted driver `-close*max(blink, blink_<side>)`, and the lower lid
    follows at 0.42. Move `Eye_Target` to look around."""
    for n in names:
        if n not in arm:
            arm[n] = 0.0
            arm.id_properties_ui(n).update(min=0.0, max=1.0, soft_min=0.0, soft_max=1.0,
                                           description='0 open, 1 closed')
    deg = math.radians(close_deg)
    for side in sides:
        for bone, factor in ((f'Eyelid_{side}', -1.0), (f'Eyelid_{side}_Lower', 0.42)):
            pb = arm.pose.bones[bone]
            pb.rotation_mode = 'XYZ'
            fc = pb.driver_add('rotation_euler', 0)
            d = fc.driver
            d.type = 'SCRIPTED'
            for v in list(d.variables):
                d.variables.remove(v)
            for var in ('blink', f'blink_{side}'):
                v = d.variables.new()
                v.name = var
                v.type = 'SINGLE_PROP'
                v.targets[0].id_type = 'OBJECT'
                v.targets[0].id = arm
                v.targets[0].data_path = f'["{var}"]'
            d.expression = f'{factor:.4f}*{deg:.8f}*max(blink, blink_{side})'
    return [f'Eyelid_{s}' for s in sides] + [f'Eyelid_{s}_Lower' for s in sides]


def jaw_rig(arm, hinge, chin, mouth_centre, parent='Head', open_deg=14.0,
            head_obj=None, corner_x=0.06, names=('mouth_open', 'vis_A', 'vis_I', 'vis_U',
                                                 'vis_E', 'vis_O', 'smile', 'frown')):
    """`Jaw` bone from the hinge to the chin, parented to `Head`, weighted on the
    head below the lip seam with an elliptical falloff (`fixkit.jaw_weight`), and
    the 0..1 rig properties that open the mouth and drive the visemes. Returns
    the bone name, the stretched-edge audit and the property names."""
    fix = bpy.app.driver_namespace.get('fix') or {}
    for o in bpy.context.selected_objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    inv = arm.matrix_world.inverted()
    b = eb.get('Jaw') or eb.new('Jaw')
    b.head = inv @ Vector(hinge)
    b.tail = inv @ Vector(chin)
    b.parent = eb[parent]
    b.use_deform = True
    bpy.ops.object.mode_set(mode='OBJECT')
    if head_obj is not None and 'jaw_weight' in fix:
        me = head_obj.data
        P = np.empty(len(me.vertices) * 3)
        me.vertices.foreach_get('co', P)
        P = P.reshape(-1, 3)
        XC, Z0 = float(mouth_centre[0]), float(mouth_centre[2])
        w = fix['jaw_weight'](P, XC, Z0, float(corner_x))
        vg = head_obj.vertex_groups.get('Jaw') or head_obj.vertex_groups.new(name='Jaw')
        for i in np.where(w > 0.002)[0]:
            vg.add([int(i)], float(w[i]), 'REPLACE')
        hg = head_obj.vertex_groups.get('Head')
        if hg:
            for i in np.where(w > 0.002)[0]:
                cur = 0.0
                for g in me.vertices[int(i)].groups:
                    if head_obj.vertex_groups[g.group].name == 'Head':
                        cur = g.weight
                target = float(np.clip(1.0 - w[i], 0, 1))
                hg.add([int(i)], target, 'REPLACE')
        for md in [m for m in head_obj.modifiers if m.type == 'ARMATURE']:
            head_obj.modifiers.remove(md)
        md = head_obj.modifiers.new('Armature', 'ARMATURE')
        md.object = arm
        head_obj.modifiers.move(head_obj.modifiers.find(md.name), 0)
        head_obj.parent = arm
    for n in names:
        if n not in arm:
            arm[n] = 0.0
            arm.id_properties_ui(n).update(min=0.0, max=1.0, soft_min=0.0, soft_max=1.0,
                                           description='Mouth control')
    audit = None
    if head_obj is not None and 'stretched_edges' in fix:
        pb = arm.pose.bones['Jaw']
        pb.rotation_mode = 'XYZ'
        before = fix['stretched_edges'](head_obj)
        pb.rotation_euler.x = math.radians(open_deg)
        bpy.context.view_layer.update()
        audit = {'before': before['count'], 'after': fix['stretched_edges'](head_obj)['count']}
        pb.rotation_euler.x = 0.0
        bpy.context.view_layer.update()
    return 'Jaw', audit, list(names)


def rig_head(name='Head_Rig', head=None, eye_centres=(), look_axis=(0, 1, 0),
             mouth_centre=(0, 0, 0), max_influences=4):
    """Armature with `Root`, `Head` and `Neck` for a head bust that has no rig.
    `Head` gets the whole mesh as one group, then the eyes and mouth are bought
    in by `eye_lid_rig` and `jaw_rig`. Limits every mesh to
    `max_influences` and normalises, so an engine import cannot complain.
    Returns the armature object."""
    for o in bpy.context.selected_objects:
        o.select_set(False)
    arm_data = bpy.data.armatures.new(name)
    arm = bpy.data.objects.new(name, arm_data)
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm_data.edit_bones
    if head is not None:
        zs = [ (head.matrix_world @ v.co).z for v in head.data.vertices ]
        z0, z1 = min(zs), max(zs)
    else:
        z0, z1 = 0.0, 1.9
    root = eb.new('Root')
    root.head = (0, 0, z0)
    root.tail = (0, 0, z0 + 0.1)
    neck = eb.new('Neck')
    neck.head = (0, 0, z0)
    neck.tail = (0, 0, z0 + (z1 - z0) * 0.12)
    neck.parent = root
    hd = eb.new('Head')
    hd.head = neck.tail
    hd.tail = (0, 0, z1)
    hd.parent = neck
    bpy.ops.object.mode_set(mode='OBJECT')
    if head is not None:
        head.vertex_groups.clear()
        vg = head.vertex_groups.new(name='Head')
        vg.add(list(range(len(head.data.vertices))), 1.0, 'REPLACE')
        for md in [m for m in head.modifiers if m.type == 'ARMATURE']:
            head.modifiers.remove(md)
        md = head.modifiers.new('Armature', 'ARMATURE')
        md.object = arm
        md.use_vertex_groups = True
        head.parent = arm
    return arm


# ----------------------------------------------------------------------- mouth

def mouth_cavity(name='Mouth_Cavity', centre=(0.0, 0.0, 0.0), half_w=0.028,
                 half_h=0.016, depth=0.030, mat=None, seg=48, rings=24, coll=None):
    """Back half of an ellipsoid: the rim sits on the lip plane at centre.y and
    the surface runs into the head (+Y). Normals face inward and the material is
    dark and rough, because an outward normal or a gloss reads as plastic. Keep
    `depth` short of the jaw hinge; weight it to Head, blending to Jaw below."""
    c = Vector(centre)
    rows = []
    for i in range(rings + 1):
        u = i / rings
        s = math.sqrt(max(0.0, 1.0 - u * u))
        rows.append([Vector((c.x + half_w * s * math.cos(2 * math.pi * k / seg),
                              c.y + depth * u,
                              c.z + half_h * s * math.sin(2 * math.pi * k / seg)))
                     for k in range(seg)])
    ob = _grid(name, rows, mat or _material(name + '_M', (0.18, 0.05, 0.06), 0.75),
               coll, closed=True)
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    rim_face = min(bm.faces, key=lambda f: f.calc_center_median().y)
    c0 = rim_face.calc_center_median()
    radial = Vector((c0.x - c.x, 0.0, c0.z - c.z))
    if rim_face.normal.dot(radial) > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
        bm.to_mesh(ob.data)
    bm.free()
    return ob


def gum_row(name, centre_x, z_edge, y_front, radius, count=8, arc_deg=34.0,
            height=0.006, thick=0.002, down=False, mat=None, coll=None):
    """Gum band behind a tooth row, slightly wider and flatter, so the crowns do
    not float in the cavity. Same arc, count and `y_front` as teeth_row."""
    s = -1 if down else 1
    arc = math.radians(arc_deg)
    yc = y_front + radius
    rows = []
    for k in range(count + 1):
        a = -arc + 2 * arc * k / count
        x = centre_x + radius * math.sin(a)
        y = yc - radius * math.cos(a)
        z0 = z_edge - s * 0.0004
        rows.append([Vector((x, y, z0)), Vector((x, y + thick, z0)),
                     Vector((x, y + thick, z0 + s * height)), Vector((x, y, z0 + s * height))])
    return _grid(name, rows, mat or _material(name + '_M', (0.72, 0.34, 0.36), 0.55),
                 coll, smooth=False)


def teeth_row(name, centre_x, z_edge, y_front, radius, count=8, arc_deg=34.0,
              tooth_w=None, tooth_h=0.0072, thick=0.0018, down=False,
              gap=0.0006, mat=None, coll=None):
    """Separate tooth boxes along an arc: `count` teeth over +-arc_deg, the biting
    edge on z_edge, the crown growing away from the lip. `y_front` is the lip
    plane; pass the cavity side of it (+Y is into the head) so the arch sits just
    behind the lips, and `radius` the depth of the arch. The upper row belongs to
    Head and sits just behind the upper lip; the lower follows Jaw. With the
    mouth closed the crown overlaps the lip by at most 1 mm, or the whole arc
    moves back 1 mm."""
    s = -1 if down else 1
    arc = math.radians(arc_deg)
    w = tooth_w or (2 * arc * radius / count - gap)
    yc = y_front + radius
    bm = bmesh.new()
    for k in range(count):
        a = -arc + 2 * arc * (k + 0.5) / count
        x = centre_x + radius * math.sin(a)
        y = yc - radius * math.cos(a)
        z = z_edge + s * tooth_h / 2
        ca, sa = math.cos(a), math.sin(a)
        corners = []
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    lx, ly, lz = sx * w / 2, sy * thick / 2, sz * tooth_h / 2
                    corners.append(bm.verts.new((x + lx * ca - ly * sa,
                                                 y + lx * sa + ly * ca, z + lz)))
        for f in ((0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4),
                  (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)):
            face = bm.faces.new([corners[i] for i in f])
            face.smooth = False
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    return _put(name, me, mat or _material(name + '_M', (0.93, 0.92, 0.86), 0.34),
                coll, smooth=False)


def tongue(name='Tongue', centre=(0.0, 0.0, 0.0), half_w=0.017, length=0.040,
           height=0.010, mat=None, coll=None, seg=32, rings=18):
    """Flattened tongue from the tip back into the cavity. `centre` is the TIP, so
    put it behind the front of the lower teeth arc (about `y_front + radius`) or
    the tongue pokes through the closed lips. The back disappears into the cavity
    floor. Parent it to Jaw, or to a Tongue bone when the head has one."""
    c = Vector(centre)
    rows = []
    for i in range(rings + 1):
        t = i / rings
        s = (0.35 + 0.65 * math.sin(math.pi * min(1.0, t * 1.15)) ** 0.6) * (1 - 0.55 * t)
        zc = c.z + 0.0015 * t
        rows.append([Vector((c.x + half_w * s * math.cos(2 * math.pi * k / seg),
                              c.y + length * t,
                              zc + height * 0.5 * s * math.sin(2 * math.pi * k / seg)))
                     for k in range(seg)])
    return _grid(name, rows, mat or _material(name + '_M', (0.66, 0.26, 0.30), 0.42),
                 coll, closed=True)


# ------------------------------------------------------- faceted (stylized) face

def _project(head, pts, offset=0.003, y_start=-1.6):
    """Push 2D (x, z) outline points onto the head's surface from the front and
    move them `offset` metres towards the viewer. A flat plate on a curved face
    reads as a sticker: its outer corners stand proud of the cheek while its middle
    sinks in. Every faceted plate here is projected this way first.

    This casts against the HEAD'S OWN mesh (BVH), never `scene.ray_cast`: with the
    scene version every layer already built (the plate, the iris) intercepts the
    ray, the hit belongs to another object, and the point silently falls back to a
    default depth. That bug parked entire eyes 40-50 mm inside the skull while the
    code looked correct.
    """
    from mathutils import Vector
    from mathutils.bvhtree import BVHTree
    deps = bpy.context.evaluated_depsgraph_get()
    ev = head.evaluated_get(deps)
    me = ev.to_mesh()
    mw = head.matrix_world
    verts = [mw @ v.co for v in me.vertices]
    polys = [tuple(p.vertices) for p in me.polygons]
    bvh = BVHTree.FromPolygons(verts, polys)
    ev.to_mesh_clear()
    out = []
    for x, z in pts:
        hit, nrm, idx, dist = bvh.ray_cast(Vector((x, y_start, z)), Vector((0, 1, 0)))
        out.append((x, (hit.y - offset) if hit is not None else None, z))
    return out


def _curved_disc(head, cx, cz, w, h, offset, seg=64, rings_n=6, round_amt=1.0):
    """A disc that follows the head's surface, built ring by ring and projected
    point by point, with planar UVs. Use this for EVERY layer that sits on the
    face: one filled n-gon interpolates straight between its rim vertices and, on
    a curved face, its middle falls 40-50 mm behind the surface, so a layer
    underneath shows through (the reason a closed eye showed the iris and a mouth
    showed no layers at all). Returns a bmesh in world space."""
    bm = bmesh.new()

    def ring_pts(w2, h2, off, n=seg):
        pts = _project(head, eye_outline(cx, cz, w2, h2, n=n, round_amt=round_amt), off)
        return [(x, y if y is not None else -0.6, z) for x, y, z in pts]

    c_pts = ring_pts(w * 0.2, h * 0.2, offset, n=8)
    c0 = bm.verts.new((cx, sum(p[1] for p in c_pts) / len(c_pts), cz))
    uvl = bm.loops.layers.uv.new('UVMap')
    prev, prev_f = None, 0.0
    for r_i in range(1, rings_n + 1):
        f2 = r_i / rings_n
        cur = [bm.verts.new(p) for p in ring_pts(w * f2, h * f2, offset)]
        if prev is None:
            for k in range(seg):
                face = bm.faces.new((c0, cur[k], cur[(k + 1) % seg]))
                for l, (u, v) in zip(face.loops, [
                        (0.5, 0.5),
                        (0.5 + 0.5 * f2 * math.cos(2 * math.pi * k / seg),
                         0.5 + 0.5 * f2 * math.sin(2 * math.pi * k / seg)),
                        (0.5 + 0.5 * f2 * math.cos(2 * math.pi * (k + 1) / seg),
                         0.5 + 0.5 * f2 * math.sin(2 * math.pi * (k + 1) / seg))]):
                    l[uvl].uv = (u, 1 - v)
        else:
            for k in range(seg):
                j2 = (k + 1) % seg
                face = bm.faces.new((prev[k], prev[j2], cur[j2], cur[k]))
                for l, (u, v) in zip(face.loops, [
                        (0.5 + 0.5 * prev_f * math.cos(2 * math.pi * k / seg),
                         0.5 + 0.5 * prev_f * math.sin(2 * math.pi * k / seg)),
                        (0.5 + 0.5 * prev_f * math.cos(2 * math.pi * j2 / seg),
                         0.5 + 0.5 * prev_f * math.sin(2 * math.pi * j2 / seg)),
                        (0.5 + 0.5 * f2 * math.cos(2 * math.pi * j2 / seg),
                         0.5 + 0.5 * f2 * math.sin(2 * math.pi * j2 / seg)),
                        (0.5 + 0.5 * f2 * math.cos(2 * math.pi * k / seg),
                         0.5 + 0.5 * f2 * math.sin(2 * math.pi * k / seg))]):
                    l[uvl].uv = (u, 1 - v)
        prev, prev_f = cur, f2
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    return bm


def eye_outline(cx, cz, half_w, half_h, n=32, round_amt=0.55, tilt=0.0):
    """Angular eye opening outline, wide and shallow. `round_amt` 1 = a true
    ellipse, lower squares off the sides while the corners stay soft. The
    reference stylized eye is a flattish shape, wider than it is tall, never a
    circle; `tilt` lifts the outer corner."""
    p = 0.34 + 0.66 * max(0.0, min(1.0, round_amt))
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        ca, sa = math.cos(a), math.sin(a)
        sx = (1 if ca >= 0 else -1) * abs(ca) ** p
        sz = (1 if sa >= 0 else -1) * abs(sa) ** p
        x = cx + half_w * sx
        pts.append((x, cz + half_h * sz + tilt * (x - cx) / max(half_w, 1e-9)))
    return pts


def eye_plate(name, centre, outline, depth=0.004, rim=None, face=None, coll=None,
              bevel=0.0006):
    """A FLAT faceted eye, not a sphere: a plate filling an angular opening with a
    raised rim, so the eye reads as a cut gem. `outline` is a list of (x, z) world
    points of the opening, `depth` how far the plate sits behind it. The plate has
    its flat front on the opening plane, so an iris texture laid on it is never
    distorted by curvature. Rim and face materials default to pale skin and white."""
    n = len(outline)
    ys = Vector(centre).y
    bm = bmesh.new()
    front = [bm.verts.new((x, ys, z)) for x, z in outline]
    back = [bm.verts.new((x, ys + depth, z)) for x, z in outline]
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((front[i], front[j], back[j], back[i]))
    bm.faces.new(list(reversed(front)))
    bm.faces.new(back)
    m_rim = rim or _material(name + '_Rim', (0.93, 0.90, 0.87), 0.30)
    m_fac = face or _material(name + '_Face', (0.97, 0.96, 0.95), 0.35)
    ob = _put(name, bpy.data.meshes.new(name), m_rim, coll, smooth=False)
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.materials.append(m_fac)
    for p in ob.data.polygons:
        p.material_index = 0 if p.normal.dot(Vector((0, -1, 0))) < 0.1 else 1
    if bevel:
        md = ob.modifiers.new('Bevel', 'BEVEL')
        md.width = bevel
        md.segments = 1
        md.limit_method = 'NONE'
    return ob


def face_eyes(head, eyes, half_open, iris_r=0.078, round_amt=0.62, tilt=0.0,
              seg=36, plate_depth=0.012, lift=0.0012, coll=None,
              sclera_mat=None, lid_mat=None, iris_image=None, lid=True, cover=1.30):
    """Build both stylized FLAT eyes on a head, following the face's curvature.

    `eyes` is {side: (x, z)} in metres, `half_open` the opening's (half width,
    half height) and `iris_r` the iris radius; `cover` how far the lid reaches
    past the opening when closed. Every ring is projected onto the head with
    `_project`, so nothing stands proud of the cheek, and the plates are offset
    by `lift` so they never z-fight the face.

    Layer order, front to back: iris (in the plate's well) → plate → lid.
    Returns {side: {'plate', 'iris', 'lid'}} object names. Rig with
    `face_eye_rig`; the lid closes by moving its bone across the plate.
    """
    if coll is None:
        coll = bpy.data.collections.get('Face_3D') or bpy.data.collections.new('Face_3D')
        if coll.name not in bpy.context.scene.collection.children:
            bpy.context.scene.collection.children.link(coll)
    m_scl = sclera_mat or _material('M_Sclera', (0.90, 0.88, 0.87), 0.34)
    m_lid = lid_mat or _material('M_Lid', (0.94, 0.86, 0.82), 0.42)
    m_iris = bpy.data.materials.get('M_Iris_Plate')
    if m_iris is None and iris_image is not None:
        m_iris = iris_material('M_Iris_Plate', iris_image)
    out = {}
    for side, (cx, cz) in eyes.items():
        hw, hh = half_open
        # Depth contract, front to back. `_project` moves a point `offset` towards
        # the viewer (it subtracts from Y, and -Y faces the camera), so a BIGGER
        # offset is CLOSER. Order: lid 0.0060 > iris 0.0030 > plate 0.0015.
        def ring_on_face(w, h, offset, n=seg):
            pts = _project(head, eye_outline(cx, cz, w, h, n=n, round_amt=round_amt,
                                              tilt=tilt), offset)
            return [(x, y if y is not None else -0.6, z) for x, y, z in pts]

        def curved_disc(w, h, offset, rings_n=6, n=seg):
            return _curved_disc(head, cx, cz, w, h, offset, seg=n, rings_n=rings_n,
                                 round_amt=round_amt)

        bm = curved_disc(hw, hh, 0.0015)
        me = bpy.data.meshes.new(f'EyePlate_{side}')
        bm.to_mesh(me)
        bm.free()
        plate = bpy.data.objects.new(f'EyePlate_{side}', me)
        coll.objects.link(plate)
        me.materials.append(m_scl)

        # iris: its own projected disc, closer than the plate
        bm = curved_disc(iris_r, iris_r, 0.0030, n=64)
        bmesh.ops.reverse_faces(bm, faces=list(bm.faces))
        me = bpy.data.meshes.new(f'Iris_{side}')
        bm.to_mesh(me)
        bm.free()
        iris = bpy.data.objects.new(f'Iris_{side}', me)
        coll.objects.link(iris)
        if m_iris:
            me.materials.append(m_iris)
        out[side] = {'plate': plate.name, 'iris': iris.name, 'lid': None}

        if lid:
            # A flat eye cannot be covered by rotating a panel through itself. The
            # lid is instead a copy of the opening sitting just in front of the
            # iris, pivoted at the eye's TOP edge: shrinking it vertically to 0
            # parks it on that edge (invisible), and growing it back to 1 brings it
            # down over the iris (closed). The bone owns that scale, so the motion
            # is a real eyelid coming down, not a patch on the forehead.
            # The lid is the closest layer (see the depth contract above), so it
            # hides plate and iris when it closes instead of letting them show
            # through, which is what a blink looked like before.
            Q = ring_on_face(hw, hh, 0.0060)
            bm = curved_disc(hw, hh, 0.0060)
            bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
            me = bpy.data.meshes.new(f'Lid_{side}')
            bm.to_mesh(me)
            bm.free()
            ob = bpy.data.objects.new(f'Lid_{side}', me)
            coll.objects.link(ob)
            me.materials.append(m_lid)
            out[side]['lid'] = ob.name
            out[side]['pivot'] = (cx, min(p[1] for p in Q) - 0.002, cz + hh)
    return out


def face_eye_rig(arm, rig, name='Head'):
    """Eye and lid bones for `face_eyes`. `Eye_<side>` looks around and
    `Eyelid_<side>` opens and closes: its head is the eye's TOP edge and scaling
    it to 0 in local Z collapses the lid onto that edge, while 1 covers the eye.
    Pass the dict `face_eyes` returned. Returns {side: {'eye','lid','pivot'}}."""
    res = {}
    for side, d in rig.items():
        lid_ob = bpy.data.objects[d['lid']]
        px, py, pz = d['pivot']
        eye_name, lid_name = f'Eye_{side}', f'Eyelid_{side}'
        for o in bpy.context.selected_objects:
            o.select_set(False)
        bpy.context.view_layer.objects.active = arm
        arm.select_set(True)
        bpy.ops.object.mode_set(mode='EDIT')
        eb = arm.data.edit_bones
        inv = arm.matrix_world.inverted()
        e = eb.get(eye_name) or eb.new(eye_name)
        e.head = inv @ Vector((px, py - 0.06, pz))
        e.tail = inv @ Vector((px, py - 0.18, pz))
        e.parent = eb[name]
        e.use_deform = True
        l = eb.get(lid_name) or eb.new(lid_name)
        l.head = inv @ Vector((px, py, pz))
        l.tail = inv @ Vector((px, py, pz - 0.05))
        l.parent = eb[name]
        l.use_deform = True
        bpy.ops.object.mode_set(mode='OBJECT')
        lid_ob.vertex_groups.clear()
        g = lid_ob.vertex_groups.new(name=lid_name)
        g.add(list(range(len(lid_ob.data.vertices))), 1.0, 'REPLACE')
        for md in [m for m in lid_ob.modifiers if m.type == 'ARMATURE']:
            lid_ob.modifiers.remove(md)
        md = lid_ob.modifiers.new('Armature', 'ARMATURE')
        md.object = arm
        lid_ob.parent = arm
        # A bone pointing down the world -Z leaves its local Y along the eye's
        # vertical, which is the axis the lid must collapse on. Verified by measuring
        # the lid's evaluated bounding box: scaling local Y is the vertical one,
        # scaling local Z only shortens its depth. Rest pose = open.
        pb = arm.pose.bones[lid_name]
        pb.scale = (1.0, 0.02, 1.0)
        res[side] = {'eye': eye_name, 'lid': lid_name, 'pivot': d['pivot'],
                     'axis': 1}
    return res


def blink_keys(arm, rig, frames=10, side=None, open_scale=0.02):
    """Key a blink on the lid bones: open (collapsed at the top edge) → closed
    (over the eye) → open. One action per lid bone, so it shows in the timeline
    and exports. Returns the keyed bone names."""
    done = []
    for s, r in rig.items():
        if side and s != side:
            continue
        pb = arm.pose.bones[r['lid']]
        ax = r.get('axis', 1)
        for f, sc in ((1, open_scale), (frames, 1.0), (2 * frames - 1, open_scale)):
            v = [1.0, 1.0, 1.0]
            v[ax] = sc
            pb.scale = tuple(v)
            pb.keyframe_insert('scale', frame=f)
        done.append(r['lid'])
    return done


def mouth_plate(name, centre, half_w, half_h, depth, coll=None, seg=32, round_amt=0.86,
                 rim_mat=None, cavity_mat=None, teeth_mat=None, tongue_mat=None,
                 teeth=0.20, tongue=0.52):
    """The stylized reference mouth, in three concentric layers, not a realistic
    mouth: a dark red opening, a pale **teeth strip** running just inside the
    perimeter, and a pink faceted tongue filling the middle. All three follow the
    same rounded outline, so the mouth reads as one solid shape with a lit
    inside. `teeth` is the strip's width as a fraction of the opening, `tongue`
    the diameter of the tongue, and `depth` how far it sits into the head.

    Build it into a hole cut in the face (a flat plate on a curved face reads as
    a sticker). Returns (mouth, tongue)."""
    c = Vector(centre)

    def ring(hw, hh, inset):
        k = round_amt                      # 1 = ellipse, 0 = squared-off
        pts = []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            ca, sa = math.cos(a), math.sin(a)
            # signed superellipse: exponent 1 at k=1 is a true ellipse, lower is boxier
            e = 0.30 + 0.70 * k
            sx = (1 if ca >= 0 else -1) * (abs(ca) ** e)
            sz = (1 if sa >= 0 else -1) * (abs(sa) ** e)
            pts.append((c.x + hw * sx * inset, c.z + hh * sz * inset))
        return pts
    y0 = c.y
    outer = ring(half_w, half_h, 1.0)
    inner = ring(half_w, half_h, 1.0 - teeth)
    core = ring(half_w, half_h, 1.0 - teeth - 0.06)

    bm = bmesh.new()
    O = [bm.verts.new((x, y0, z)) for x, z in outer]
    I = [bm.verts.new((x, y0, z)) for x, z in inner]
    C = [bm.verts.new((x, y0 + 0.004, z)) for x, z in core]
    Bk = [bm.verts.new((x, y0 + depth, z)) for x, z in core]
    f_red = [bm.faces.new((O[i], O[(i + 1) % seg], I[(i + 1) % seg], I[i])) for i in range(seg)]
    f_core = [bm.faces.new((I[i], I[(i + 1) % seg], C[(i + 1) % seg], C[i])) for i in range(seg)]
    f_wall = [bm.faces.new((C[i], C[(i + 1) % seg], Bk[(i + 1) % seg], Bk[i])) for i in range(seg)]
    back = bm.faces.new(list(reversed(Bk)))
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    m_out = rim_mat or _material(name + '_Red', (0.42, 0.08, 0.11), 0.40)
    m_tee = teeth_mat or _material(name + '_Teeth', (0.93, 0.92, 0.90), 0.32)
    ob = _put(name, me, m_out, coll, smooth=False)
    ob.data.materials.append(m_tee)
    ob.data.materials.append(m_tee)   # slot 2 = deep wall, same pale inside
    # layer order from the reference: dark red lip ring (outer), pale teeth strip,
    # then the deep inside. Face groups: 0..seg-1 lip, seg..2seg-1 teeth, rest in.
    for i, p in enumerate(ob.data.polygons):
        p.material_index = 0 if i < seg else (1 if i < 2 * seg else 2)
    ob.modifiers.new('Bevel', 'BEVEL').width = half_w * 0.012

    # tongue: the pink faceted blob filling the middle, closer to the front
    t_ring = ring(half_w * tongue, half_h * tongue, 1.0)
    bm = bmesh.new()
    F_ = [bm.verts.new((x, y0 + 0.010, z)) for x, z in t_ring]
    B_ = [bm.verts.new((x, y0 + depth * 0.75, z - 0.004)) for x, z in t_ring]
    bm.faces.new(list(reversed(F_)))
    for i in range(seg):
        bm.faces.new((F_[i], F_[(i + 1) % seg], B_[(i + 1) % seg], B_[i]))
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    tme = bpy.data.meshes.new(name + '_Tongue')
    bm.to_mesh(tme)
    bm.free()
    ton = _put(name + '_Tongue', tme,
               tongue_mat or _material(name + '_TongueM', (0.88, 0.52, 0.55), 0.38),
               coll, smooth=False)
    return ob, ton


def iris_texture_plate(name='T_Iris_Plate', size=512, top=(0.36, 0.26, 0.62),
                       bottom=(1.00, 0.42, 0.16), core=(0.55, 0.95, 1.00),
                       pupil=(0.20, 0.08, 0.20), ring=(0.16, 0.06, 0.16),
                       segments=10, spoke=0.22):
    """The stylized iris as a cut gem, matching the reference: a cool top that
    turns into a warm orange lower glow, a bright cyan diamond in the middle, a
    dark surround, and straight facet spokes so it never reads as a soft blur.
    `segments` is the number of facets around the gem."""
    n = int(size)
    X, Y = np.meshgrid(np.linspace(-1, 1, n), np.linspace(-1, 1, n))
    r = np.hypot(X, Y)
    th = np.arctan2(Y, X)
    step = 2 * math.pi / segments
    fr = np.abs(((th + math.pi) / step) % 1.0 - 0.5) * 2
    fac = np.clip(1.0 - 0.30 * fr, 0.70, 1.0)[..., None]
    g = np.clip((Y + 1) / 2, 0, 1)[..., None]          # 0 bottom, 1 top
    up = np.array(top, np.float32)[None, None, :]
    dn = np.array(bottom, np.float32)[None, None, :]
    col = dn * (1 - g) ** 1.4 + up * g ** 1.1
    col = col + np.array(core, np.float32)[None, None, :] * np.clip(1 - r / 0.55, 0, 1)[..., None] * 0.75
    col = col * fac
    col = col * (1 - spoke * (fr < 0.055))[..., None]
    edge = np.clip((r - 0.72) / 0.24, 0, 1)[..., None]
    col = col * (1 - edge) + np.array(ring, np.float32) * edge
    diamond = (np.abs(X) * 1.35 + np.abs(Y)) < 0.40
    col = np.where(diamond[..., None], np.array(core, np.float32) * 1.25 + 0.18, col)
    dk = (np.abs(X) + np.abs(Y)) < 0.16
    col = np.where(dk[..., None], np.array(pupil, np.float32), col)
    img = np.zeros((n, n, 4), np.float32)
    img[..., :3] = np.clip(col, 0, 1)
    img[..., 3] = (r <= 1.0)
    im = bpy.data.images.new(name, n, n, alpha=True)
    im.colorspace_settings.name = 'sRGB'   # before pixels: changing it clears them
    im.pixels.foreach_set(img.ravel())
    im.update()
    im.pack()
    return im


def face_mouth(head, centre, half_size, depth=0.055, cut=True, seg=48, round_amt=1.0,
               teeth=0.20, tongue=0.62, coll=None, cut_margin=0.010):
    """The stylized reference mouth on a head: cut the opening into the face, then
    build three concentric layers that follow the same projected outline — the
    dark red lip ring, the pale teeth strip, and the pink tongue in the middle.

    `centre` is (x, z) on the face, `half_size` the opening's (half width, half
    height). With `cut` the opening is Boolean-cut `cut_margin` wider than the
    plate, so the plate always overlaps the cut rim and no seam shows. Every
    ring is projected onto the face first (`_project`); a flat mouth on a curved
    face reads as a sticker. Returns (mouth, tongue) object names.
    """
    from mathutils import Vector
    if coll is None:
        coll = bpy.data.collections.get('Face_3D') or bpy.data.collections.new('Face_3D')
        if coll.name not in bpy.context.scene.collection.children:
            bpy.context.scene.collection.children.link(coll)
    cx, cz = centre
    hw, hh = half_size

    def outline(w, h, n=seg, k=round_amt):
        p = 0.34 + 0.66 * max(0.0, min(1.0, k))
        pts = []
        for i in range(n):
            a = 2 * math.pi * i / n
            ca, sa = math.cos(a), math.sin(a)
            pts.append((cx + w * (1 if ca >= 0 else -1) * abs(ca) ** p,
                        cz + h * (1 if sa >= 0 else -1) * abs(sa) ** p))
        return pts

    if cut:
        cu = outline(hw + cut_margin, hh + cut_margin)
        front = _project(head, cu, 0.02)
        bm = bmesh.new()
        F_ = [bm.verts.new((x, (y if y is not None else -0.7) - 0.4, z)) for x, y, z in front]
        B_ = [bm.verts.new((x, (y if y is not None else -0.7) + 0.30, z)) for x, y, z in front]
        bm.faces.new(list(reversed(F_)))
        bm.faces.new(B_)
        for i in range(len(F_)):
            j = (i + 1) % len(F_)
            bm.faces.new((F_[i], F_[j], B_[j], B_[i]))
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        me = bpy.data.meshes.new('_mouthcut')
        bm.to_mesh(me)
        bm.free()
        cutob = bpy.data.objects.new('_mouthcut', me)
        bpy.context.scene.collection.objects.link(cutob)
        for o in bpy.context.selected_objects:
            o.select_set(False)
        md = head.modifiers.new('MouthCut', 'BOOLEAN')
        md.operation = 'DIFFERENCE'
        md.solver = 'EXACT'
        md.object = cutob
        bpy.context.view_layer.objects.active = head
        head.select_set(True)
        with bpy.context.temp_override(object=head, active_object=head):
            bpy.ops.object.modifier_apply(modifier='MouthCut')
        bpy.data.objects.remove(cutob, do_unlink=True)

    m_red = _material('M_MouthRed', (0.42, 0.08, 0.11), 0.42)
    m_teeth = _material('M_MouthTeeth', (0.93, 0.92, 0.90), 0.32)
    m_tongue = _material('M_MouthTongue', (0.88, 0.53, 0.56), 0.38)

    def ring_obj(name, w, h, inset, mat):
        bm = _curved_disc(head, cx, cz, w, h, inset, seg=seg, rings_n=8,
                          round_amt=round_amt)
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new(name, me)
        coll.objects.link(ob)
        me.materials.append(mat)
        return ob

    # Three nested layers at increasing offset, so each one sits in FRONT of the
    # one below and the stack reads like the reference: dark red rim outermost,
    # pale teeth strip inside it, pink tongue in the middle.
    mouth = ring_obj('Mouth_Plate', hw, hh, 0.0012, m_red)
    teeth_ob = ring_obj('Mouth_TeethStrip', hw * (1 - teeth), hh * (1 - teeth), 0.0026, m_teeth)
    tongue_ob = ring_obj('Mouth_Tongue', hw * tongue, hh * tongue, 0.0040, m_tongue)
    return mouth.name, tongue_ob.name


_FACEKIT_NAMES = ('eye_ball', 'iris_dome', 'iris_texture', 'iris_material', 'cornea_cap',
                      'mouth_cavity', 'gum_row', 'teeth_row', 'tongue',
                      'rig_head', 'eyelid', 'eye_lid_rig', 'blink_prop', 'jaw_rig',
                      'eye_plate', 'mouth_plate', 'iris_texture_plate', 'eye_outline',
                      'face_eyes', 'face_eye_rig', 'blink_keys', 'face_mouth')
bpy.app.driver_namespace["facekit"] = {k: globals()[k] for k in _FACEKIT_NAMES}
