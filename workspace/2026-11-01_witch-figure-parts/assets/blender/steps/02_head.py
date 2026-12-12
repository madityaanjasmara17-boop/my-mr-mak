# Detailed anime head, sculpted facial features, sculpted ears, and layered eye/face patches
# matching witch-head-closeup-3views.png across Front, Right Side Profile, and Back views.
import numpy as np

headc = clear_coll("HEAD")
skin = pbr("Skin_Face", "#F4DAD0", rough=0.48, coat=0.04, sss=0.18)

# Soft airbrushed cheek blush + nose tip blush on Skin_Face
_nt = skin.node_tree
_tc = _nt.nodes.new("ShaderNodeTexCoord")
_ramp = _nt.nodes.new("ShaderNodeValToRGB")
_ramp.color_ramp.interpolation = "EASE"
_ramp.color_ramp.elements[0].position = .28
_ramp.color_ramp.elements[0].color = (*srgb("#F2BCB4"), 1)
_ramp.color_ramp.elements[1].position = 1.0
_ramp.color_ramp.elements[1].color = (*srgb("#F4DAD0"), 1)
_map = _nt.nodes.new("ShaderNodeVectorMath")
_map.operation = "ABSOLUTE"
_nt.links.new(_tc.outputs["Object"], _map.inputs[0])
_sub = _nt.nodes.new("ShaderNodeVectorMath")
_sub.operation = "SUBTRACT"
_nt.links.new(_map.outputs[0], _sub.inputs[0])
_sub.inputs[1].default_value = (.044, .070, 1.342)
_sc = _nt.nodes.new("ShaderNodeVectorMath")
_sc.operation = "MULTIPLY"
_nt.links.new(_sub.outputs[0], _sc.inputs[0])
_sc.inputs[1].default_value = (1 / .028, 0, 1 / .015)
_len = _nt.nodes.new("ShaderNodeVectorMath")
_len.operation = "LENGTH"
_nt.links.new(_sc.outputs[0], _len.inputs[0])
_nt.links.new(_len.outputs["Value"], _ramp.inputs[0])
_nt.links.new(_ramp.outputs[0], _nt.nodes["BSDF"].inputs["Base Color"])


def head_ring(z, hw, cy, df, db, power, v_taper=0.0, n=64):
    """Smooth anime head ring with optional front V-jawline taper toward the chin."""
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        ca, sa = math.cos(a), math.sin(a)
        x = hw * math.copysign(abs(ca) ** (2 / power), ca)
        d = df if sa < 0 else db
        y = d * math.copysign(abs(sa) ** (2 / power), sa)
        if sa < 0 and v_taper > 0.0:
            y *= (1.0 + v_taper * ((1.0 - abs(ca)) ** 1.6))
        pts.append(Vector((x, cy + y, z)))
    return pts


keys = [
    (1.290, .009, -.055, .006, .009, 2.0, 0.25),  # chin bottom tip
    (1.296, .021, -.051, .012, .016, 2.0, 0.22),  # lower chin V-point
    (1.312, .048, -.037, .025, .031, 2.0, 0.16),  # jawline / mouth level
    (1.335, .066, -.022, .043, .051, 2.05, 0.08), # soft full lower cheeks
    (1.360, .073, -.012, .058, .070, 2.1, 0.02),  # cheekbone / mid-eye
    (1.390, .079, -.006, .068, .084, 2.1, 0.00),  # upper eye / brow
    (1.420, .083,  .000, .073, .092, 2.1, 0.00),  # forehead
    (1.460, .083,  .005, .072, .096, 2.05, 0.00), # upper dome
    (1.490, .071,  .008, .058, .085, 2.0, 0.00),
    (1.510, .049,  .010, .038, .060, 2.0, 0.00),
    (1.520, .018,  .010, .014, .022, 2.0, 0.00),
]
rings = [head_ring(*k) for k in dense(keys, 56)]
head_core = mesh_from_rings("Head_Core", rings, coll=headc)

# Sculpted anime ears at z = 1.336 .. 1.396, y = -0.006 .. +0.024 (clearly visible in Side Profile!)
ear_parts = [head_core]
for side in (1, -1):
    ear_rows = [
        (1.336, .070, .0035, .0060, -.002),  # soft earlobe tip
        (1.346, .075, .0055, .0115,  .001),  # lower ear / antitragus
        (1.360, .080, .0068, .0160,  .005),  # mid ear / concha bowl
        (1.376, .083, .0072, .0170,  .009),  # upper concha / antihelix
        (1.389, .081, .0058, .0130,  .011),  # upper helix arch
        (1.396, .076, .0032, .0065,  .010),  # helix top tip
    ]
    e_rings = [ring((side * x, cy, z), rx, ry, 24, power=2.0) for z, x, rx, ry, cy in dense(ear_rows, 22)]
    ear_parts.append(mesh_from_rings(f"Ear_{side}", e_rings, coll=headc))

head = join(ear_parts, "Head")
subsurf(head, 2, 2)
apply_all(head)

# Vectorized anime facial & ear sculpting on Head
me = head.data
n_v = len(me.vertices)
co = np.empty(n_v * 3, dtype=np.float64)
me.vertices.foreach_get("co", co)
vx, vy, vz = co[::3].copy(), co[1::3].copy(), co[2::3].copy()
ax = np.abs(vx)


def _g(v, c, s):
    return np.exp(-.5 * ((v - c) / s) ** 2)


front_face = np.clip(-vy / .045, 0.0, 1.0) * (vy < -.010)
eye_sock = _g(ax, .0375, .019) * _g(vz, 1.365, .015) * front_face
upper_lid_rim = _g(ax, .0375, .020) * _g(vz, 1.380, .006) * front_face
brow_ridge = _g(ax, .0360, .022) * _g(vz, 1.398, .009) * front_face
cheek_puff = _g(ax, .0450, .020) * _g(vz, 1.340, .016) * front_face

nasion_dip = -.0016 * _g(ax, 0.0, .009) * _g(vz, 1.375, .010) * front_face
nose_bridge = .0030 * _g(ax, 0.0, .0050) * _g(vz, 1.355, .012) * front_face
nose_tip = .0065 * _g(ax, 0.0, .0056) * _g(vz, 1.343, .0065) * front_face
nostril_wing = .0015 * _g(ax, .0056, .0028) * _g(vz, 1.340, .0036) * front_face
under_nose = -.0018 * _g(ax, 0.0, .0065) * _g(vz, 1.334, .0038) * front_face

philtrum = -.0009 * _g(ax, 0.0, .0032) * _g(vz, 1.328, .0045) * front_face
upper_lip = .0026 * _g(ax, 0.0, .0095) * _g(vz, 1.321, .0032) * front_face
mouth_line = -.0014 * _g(ax, 0.0, .0085) * _g(vz, 1.3175, .0014) * front_face
mouth_corner = -.0012 * _g(ax, .0085, .0025) * _g(vz, 1.318, .0022) * front_face
lower_lip = .0024 * _g(ax, 0.0, .0085) * _g(vz, 1.313, .0032) * front_face
chin_sulcus = -.0016 * _g(ax, 0.0, .0100) * _g(vz, 1.305, .0040) * front_face
chin_tip = .0026 * _g(ax, 0.0, .0110) * _g(vz, 1.295, .0055) * front_face

vy -= (
    -.0020 * eye_sock + .0010 * upper_lid_rim + .0010 * brow_ridge + .0016 * cheek_puff
    + nasion_dip + nose_bridge + nose_tip + nostril_wing + under_nose
    + philtrum + upper_lip + mouth_line + mouth_corner + lower_lip + chin_sulcus + chin_tip
)

ear_m = (ax > .073) & (vz > 1.334) & (vz < 1.400) & (vy > -.010) & (vy < .028)
concha = _g(vz, 1.365, .012) * _g(vy, .005, .0065) * ear_m
helix_rim = _g(vz, 1.375, .018) * _g(vy, .016, .0045) * ear_m
tragus = _g(vz, 1.360, .0045) * _g(vy, -.002, .0030) * ear_m
vx += np.sign(vx) * (-.0036 * concha + .0018 * helix_rim + .0015 * tragus)

co[::3], co[1::3], co[2::3] = vx, vy, vz
me.vertices.foreach_set("co", co)
me.update()
set_mats(head, skin)
bpy.context.view_layer.update()


def face_patch(name, outline, mat, off=0.0008, rings_in=4):
    """Filled outline [(x, z), ...] projected along +Y onto the head, with UVs
    that span its bounding box."""
    cx = sum(p[0] for p in outline) / len(outline)
    cz = sum(p[1] for p in outline) / len(outline)
    n = len(outline)
    x0, x1 = min(p[0] for p in outline), max(p[0] for p in outline)
    z0, z1 = min(p[1] for p in outline), max(p[1] for p in outline)
    bm = bmesh.new()
    uvl = bm.loops.layers.uv.new("UVMap")
    rows = []
    for r in range(rings_in):
        k = 1 - r / rings_in
        row = []
        for (x, z) in outline:
            px, pz = cx + (x - cx) * k, cz + (z - cz) * k
            hit = ray_on(head, (px, -1, pz), (0, 1, 0))
            y = (hit[0].y if hit else -.08) - off
            row.append(bm.verts.new((px, y, pz)))
        rows.append(row)
    hit = ray_on(head, (cx, -1, cz), (0, 1, 0))
    ctr = bm.verts.new((cx, (hit[0].y if hit else -.08) - off, cz))
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    for i in range(n):
        bm.faces.new((rows[-1][i], rows[-1][(i + 1) % n], ctr))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        if f.normal.y > 0:
            bmesh.ops.reverse_faces(bm, faces=[f])
        for lp in f.loops:
            lp[uvl].uv = ((lp.vert.co.x - x0) / max(x1 - x0, 1e-6), (lp.vert.co.z - z0) / max(z1 - z0, 1e-6))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.shade_smooth()
    ob = bpy.data.objects.new(name, me)
    headc.objects.link(ob)
    set_mats(ob, mat)
    return ob


def iris_material():
    """Soft, dreamy multi-layered amethyst/violet anime iris matching witch-head-closeup-3views.png."""
    mat = bpy.data.materials.get("Iris") or bpy.data.materials.new("Iris")
    N = Nodes(mat)
    u, v = N.uv()
    d = N.ellipse(u, v, .5, .5, .5, .5)
    grad = N.new("ShaderNodeValToRGB")
    cr = grad.color_ramp
    cr.interpolation = "EASE"
    while len(cr.elements) < 5:
        cr.elements.new(.5)
    stops = (
        (0.00, "#EED8FA"),
        (0.26, "#C4ABE4"),
        (0.54, "#8672B8"),
        (0.78, "#4E4178"),
        (1.00, "#2C2446"),
    )
    for el, (p, c) in zip(cr.elements, stops):
        el.position = p
        el.color = (*srgb(c), 1)
    flip = N.math("SUBTRACT", 1.0, v)
    N.nt.links.new(flip, grad.inputs[0])
    col = grad.outputs[0]
    col = N.mix(N.inside(d, 1.0, .14), (*srgb("#332A4E"), 1), col)
    p_halo = N.ellipse(u, v, .5, .50, .23, .27)
    col = N.mix(N.inside(p_halo, 1.0, .22), col, (*srgb("#B59CDC"), 1))
    pupil = N.ellipse(u, v, .5, .50, .15, .19)
    col = N.mix(N.inside(pupil, 1.0, .22), col, (*srgb("#221B3A"), 1))
    for cu, cv, ru, rv in ((.32, .70, .15, .13), (.68, .28, .08, .08), (.50, .14, .21, .045)):
        h = N.ellipse(u, v, cu, cv, ru, rv)
        col = N.mix(N.inside(h, 1.0, .16), col, (1, 1, 1, 1))
    em = N.new("ShaderNodeEmission", Strength=0.88)
    N.set(em.inputs["Color"], col)
    out = N.new("ShaderNodeOutputMaterial")
    N.nt.links.new(em.outputs[0], out.inputs["Surface"])
    mat.diffuse_color = (*srgb("#6C69A8"), 1)
    return mat


def ell(cx, cz, rx, rz, n=32, rot=0.0, power=2.0):
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        x = rx * math.copysign(abs(math.cos(a)) ** (2 / power), math.cos(a))
        z = rz * math.copysign(abs(math.sin(a)) ** (2 / power), math.sin(a))
        pts.append((cx + x * math.cos(rot) - z * math.sin(rot), cz + x * math.sin(rot) + z * math.cos(rot)))
    return pts


white = pbr("Eye_White", "#F8F3F7", rough=.34)
iris = iris_material()
lash = pbr("Eye_Lash", "#3D2E46", rough=.46)
crease_mat = pbr("Eye_Crease", "#967682", rough=.55)
brow = pbr("Brow", "#9E8AA4", rough=.58)
lip = pbr("Mouth", "#DD928C", rough=.46)

EX, EZ = .0375, 1.365
for side, nm in ((1, "L"), (-1, "R")):
    # Soft, gently lidded horizontal anime eye opening matching Image 1
    outline = [(side * (EX + dx), EZ + dz) for dx, dz in
               ((-.021, -.003), (-.018, .007), (-.009, .0145), (.003, .0168), (.015, .0142), (.023, .0065),
                (.023, -.004), (.016, -.014), (.005, -.0185), (-.006, -.0175), (-.015, -.0115))]
    face_patch(f"Eye_White_{nm}", outline, white, off=.0006)
    face_patch(f"Eye_Iris_{nm}", ell(side * (EX + .0005), EZ - .0015, .0165, .0178, 32), iris, off=.0012)

    # Gentle, wide horizontal upper eyelash arch (not a steep caret!) matching Image 1's calm expression
    up_top = []
    up_bot = []
    N_LASH = 20
    for i in range(N_LASH):
        u = i / (N_LASH - 1)
        dx = -.0215 + .0495 * u
        # Flatter, gentle upper lid arch peaking softly at u = 0.50
        arch = .0162 * (math.sin(math.pi * u) ** 0.72) - .0025 * (1 - u) + .0015 * u
        thick = .0038 * (math.sin(math.pi * u) ** 0.68) * (0.65 + 0.50 * u)
        up_top.append((dx, arch + thick))
        up_bot.append((dx * 0.96, arch - .0006))
    up = up_top + list(reversed(up_bot[1:-1]))
    face_patch(f"Eye_LashUpper_{nm}", [(side * (EX + dx), EZ + dz) for dx, dz in up], lash, off=.0018, rings_in=2)

    # Double-eyelid supratarsal crease line arching softly above the upper lash
    cr_pts = [
        (-.017, .0125), (-.007, .0210), (.004, .0232), (.015, .0205), (.024, .0135),
        (.015, .0192), (.004, .0218), (-.007, .0198),
    ]
    face_patch(f"Eye_Crease_{nm}", [(side * (EX + dx), EZ + dz) for dx, dz in cr_pts], crease_mat, off=.0011, rings_in=2)

    # Delicate lower eyelash rim
    lo = [(.022, -.005), (.016, -.0148), (.005, -.0198), (-.006, -.0188), (-.008, -.0172), (.005, -.0178), (.015, -.0132)]
    face_patch(f"Eye_LashLower_{nm}", [(side * (EX + dx), EZ + dz) for dx, dz in lo], lash, off=.0016, rings_in=2)

    # Soft, gently arched anime eyebrow
    bz = EZ + .035
    br = [(-.018, -.001), (-.004, .0045), (.011, .0052), (.024, .0002), (.011, .0035), (-.004, .0028)]
    face_patch(f"Brow_{nm}", [(side * (EX + dx), bz + dz) for dx, dz in br], brow, off=.0009, rings_in=2)

# Soft tinted anime mouth line
face_patch(
    "Mouth",
    [(-.0078, 1.3182), (-.0032, 1.3195), (0.0, 1.3190), (.0032, 1.3195), (.0078, 1.3182),
     (.0032, 1.3170), (0.0, 1.3168), (-.0032, 1.3170)],
    lip, off=.0007, rings_in=2
)

# Dedicated EYES and MOUTH collections for clean animation pipeline
scene_coll = bpy.context.scene.collection
eyes_coll = bpy.data.collections.get("EYES") or bpy.data.collections.new("EYES")
if eyes_coll.name not in scene_coll.children:
    scene_coll.children.link(eyes_coll)

mouth_coll = bpy.data.collections.get("MOUTH") or bpy.data.collections.new("MOUTH")
if mouth_coll.name not in scene_coll.children:
    scene_coll.children.link(mouth_coll)

eye_names = [
    "Eye_White_L", "Eye_White_R",
    "Eye_Iris_L", "Eye_Iris_R",
    "Eye_LashUpper_L", "Eye_LashUpper_R",
    "Eye_LashLower_L", "Eye_LashLower_R",
    "Eye_Crease_L", "Eye_Crease_R",
    "Brow_L", "Brow_R"
]
for nm in eye_names:
    ob = bpy.data.objects.get(nm)
    if ob:
        if ob.name in headc.objects:
            headc.objects.unlink(ob)
        if ob.name not in eyes_coll.objects:
            eyes_coll.objects.link(ob)

m_ob = bpy.data.objects.get("Mouth")
if m_ob:
    if m_ob.name in headc.objects:
        headc.objects.unlink(m_ob)
    if m_ob.name not in mouth_coll.objects:
        mouth_coll.objects.link(m_ob)

# Build Animatable Shape Keys on Eyes and Mouth
def _add_sk(ob, name):
    if not ob.data.shape_keys:
        ob.shape_key_add(name="Basis")
    sk = ob.data.shape_keys.key_blocks.get(name) or ob.shape_key_add(name=name)
    return sk

for side, nm in ((1, "L"), (-1, "R")):
    ob = bpy.data.objects.get(f"Eye_LashUpper_{nm}")
    if ob:
        basis = ob.data.shape_keys.key_blocks["Basis"] if ob.data.shape_keys else ob.shape_key_add(name="Basis")
        sk_b = _add_sk(ob, "Blink")
        sk_s = _add_sk(ob, "Smile")
        sk_w = _add_sk(ob, "Wide")
        sk_q = _add_sk(ob, "Squint")
        mid_x = side * 0.0407
        for i, pt in enumerate(basis.data):
            orig = pt.co
            sk_b.data[i].co = Vector((orig.x, orig.y + (1.352 - orig.z) * 0.28, 1.352 + (orig.z - 1.3625) * 0.08))
            rel_x = (orig.x - mid_x) / 0.024
            arch = 0.007 * max(0.0, 1.0 - rel_x**2)
            sk_s.data[i].co = Vector((orig.x, orig.y + 0.001, 1.356 + arch))
            sk_w.data[i].co = Vector((orig.x, orig.y - 0.0008, orig.z + 0.0048))
            sk_q.data[i].co = Vector((orig.x, orig.y + 0.0005, orig.z - 0.0055))

    ob_cr = bpy.data.objects.get(f"Eye_Crease_{nm}")
    if ob_cr:
        basis = ob_cr.data.shape_keys.key_blocks["Basis"] if ob_cr.data.shape_keys else ob_cr.shape_key_add(name="Basis")
        sk_b = _add_sk(ob_cr, "Blink")
        sk_w = _add_sk(ob_cr, "Wide")
        sk_s = _add_sk(ob_cr, "Smile")
        for i, pt in enumerate(basis.data):
            orig = pt.co
            sk_b.data[i].co = Vector((orig.x, orig.y + 0.002, orig.z - 0.014))
            sk_w.data[i].co = Vector((orig.x, orig.y - 0.001, orig.z + 0.0045))
            sk_s.data[i].co = Vector((orig.x, orig.y + 0.001, orig.z - 0.008))

    ob_ir = bpy.data.objects.get(f"Eye_Iris_{nm}")
    if ob_ir:
        basis = ob_ir.data.shape_keys.key_blocks["Basis"] if ob_ir.data.shape_keys else ob_ir.shape_key_add(name="Basis")
        sk_b = _add_sk(ob_ir, "Blink")
        sk_l = _add_sk(ob_ir, "Look_Left")
        sk_r = _add_sk(ob_ir, "Look_Right")
        sk_u = _add_sk(ob_ir, "Look_Up")
        sk_d = _add_sk(ob_ir, "Look_Down")
        sk_s = _add_sk(ob_ir, "Smile")
        for i, pt in enumerate(basis.data):
            orig = pt.co
            sk_b.data[i].co = Vector((orig.x, orig.y - 0.005, 1.352 + (orig.z - 1.3635) * 0.05))
            sk_l.data[i].co = Vector((orig.x + 0.0065, orig.y, orig.z))
            sk_r.data[i].co = Vector((orig.x - 0.0065, orig.y, orig.z))
            sk_u.data[i].co = Vector((orig.x, orig.y, orig.z + 0.0055))
            sk_d.data[i].co = Vector((orig.x, orig.y, orig.z - 0.0055))
            sk_s.data[i].co = Vector((orig.x, orig.y - 0.003, max(orig.z, 1.362)))

    ob_wh = bpy.data.objects.get(f"Eye_White_{nm}")
    if ob_wh:
        basis = ob_wh.data.shape_keys.key_blocks["Basis"] if ob_wh.data.shape_keys else ob_wh.shape_key_add(name="Basis")
        sk_b = _add_sk(ob_wh, "Blink")
        sk_s = _add_sk(ob_wh, "Smile")
        for i, pt in enumerate(basis.data):
            orig = pt.co
            sk_b.data[i].co = Vector((orig.x, orig.y - 0.005, 1.352 + (orig.z - 1.364) * 0.05))
            sk_s.data[i].co = Vector((orig.x, orig.y - 0.002, max(orig.z, 1.358)))

    ob_lw = bpy.data.objects.get(f"Eye_LashLower_{nm}")
    if ob_lw:
        basis = ob_lw.data.shape_keys.key_blocks["Basis"] if ob_lw.data.shape_keys else ob_lw.shape_key_add(name="Basis")
        sk_q = _add_sk(ob_lw, "Squint")
        sk_s = _add_sk(ob_lw, "Smile")
        for i, pt in enumerate(basis.data):
            orig = pt.co
            sk_q.data[i].co = Vector((orig.x, orig.y, orig.z + 0.0035))
            sk_s.data[i].co = Vector((orig.x, orig.y, orig.z + 0.0025))

    ob_br = bpy.data.objects.get(f"Brow_{nm}")
    if ob_br:
        basis = ob_br.data.shape_keys.key_blocks["Basis"] if ob_br.data.shape_keys else ob_br.shape_key_add(name="Basis")
        sk_u = _add_sk(ob_br, "Brow_Up")
        sk_d = _add_sk(ob_br, "Brow_Down")
        sk_sd = _add_sk(ob_br, "Brow_Sad")
        sk_an = _add_sk(ob_br, "Brow_Angry")
        for i, pt in enumerate(basis.data):
            orig = pt.co
            inner_weight = max(0.0, 1.0 - (abs(orig.x) - 0.020) / 0.038)
            outer_weight = 1.0 - inner_weight
            sk_u.data[i].co = Vector((orig.x, orig.y, orig.z + 0.0075))
            sk_d.data[i].co = Vector((orig.x, orig.y, orig.z - 0.0055))
            sk_sd.data[i].co = Vector((orig.x, orig.y, orig.z + inner_weight * 0.0070 - outer_weight * 0.0030))
            sk_an.data[i].co = Vector((orig.x, orig.y, orig.z - inner_weight * 0.0065 + outer_weight * 0.0040))

if m_ob:
    basis = m_ob.data.shape_keys.key_blocks["Basis"] if m_ob.data.shape_keys else m_ob.shape_key_add(name="Basis")
    sk_open = _add_sk(m_ob, "Mouth_Open")
    sk_smile = _add_sk(m_ob, "Mouth_Smile")
    sk_o = _add_sk(m_ob, "Mouth_O")
    sk_pout = _add_sk(m_ob, "Mouth_Pout")
    sk_frown = _add_sk(m_ob, "Mouth_Frown")
    sk_cat = _add_sk(m_ob, "Mouth_Cat")
    sk_grin = _add_sk(m_ob, "Mouth_Grin")
    sk_speech = _add_sk(m_ob, "Mouth_Speech")
    for i, pt in enumerate(basis.data):
        ox, oy, oz = pt.co.x, pt.co.y, pt.co.z
        is_top = i in [0, 1, 2, 3, 4, 8, 9, 10, 11, 12]
        is_bot = i in [5, 6, 7, 13, 14, 15]
        is_corner = i in [0, 4]
        is_inner = i in [8, 9, 10, 11, 12, 13, 14, 15, 16]
        if is_top:
            oz_open = oz + (0.0032 if not is_corner else 0.0005)
            ox_open = ox * 1.15
            oy_open = oy - (0.0015 if is_inner else 0.0)
        elif is_bot:
            oz_open = oz - (0.0088 if not is_corner else 0.0010)
            ox_open = ox * 1.12
            oy_open = oy - (0.0025 if is_inner else 0.0)
        else:
            oz_open = oz - 0.0035
            ox_open = ox
            oy_open = oy - 0.0035
        sk_open.data[i].co = Vector((ox_open, oy_open, oz_open))

        corner_w = min(1.0, (abs(ox) / 0.0078) ** 1.5)
        center_w = 1.0 - corner_w
        oz_smile = oz + corner_w * 0.0045 - center_w * 0.0008
        ox_smile = ox * (1.0 + 0.28 * corner_w)
        oy_smile = oy + 0.0005 * corner_w
        sk_smile.data[i].co = Vector((ox_smile, oy_smile, oz_smile))

        ox_o = ox * 0.55
        oz_o = oz + (0.0040 if is_top else -0.0065 if is_bot else -0.0015)
        oy_o = oy - (0.0020 if is_inner else 0.0005)
        sk_o.data[i].co = Vector((ox_o, oy_o, oz_o))

        ox_pout = ox * 0.65
        oz_pout = oz + (0.0015 if is_top else -0.0015)
        oy_pout = oy - 0.0022
        sk_pout.data[i].co = Vector((ox_pout, oy_pout, oz_pout))

        oz_frown = oz - corner_w * 0.0040 + center_w * 0.0010
        sk_frown.data[i].co = Vector((ox, oy, oz_frown))

        oz_cat = oz + corner_w * 0.0032 - (1.0 if i in [2, 10, 16] else 0.0) * 0.0020
        sk_cat.data[i].co = Vector((ox * 1.1, oy, oz_cat))

        oz_grin = oz_smile + (0.0020 if is_top else -0.0065)
        ox_grin = ox * 1.35
        oy_grin = oy - (0.0025 if is_inner else 0.0)
        sk_grin.data[i].co = Vector((ox_grin, oy_grin, oz_grin))

        oz_speech = oz + (0.0015 if is_top else -0.0038)
        ox_speech = ox * 1.08
        oy_speech = oy - (0.0012 if is_inner else 0.0)
        sk_speech.data[i].co = Vector((ox_speech, oy_speech, oz_speech))

result = {"parts": len(headc.objects)}
