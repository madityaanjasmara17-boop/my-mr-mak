"""Step 07 (V2): P07_Head_Eyes_Mouth - Cute anime head + ears matched to ELN-03 & ELN-05,
Boolean almond eye sockets, rim walls, fitted 3D eyeballs + large luminous violet-indigo iris domes
with twin catchlights, wide-open 3D curved eyelids (correct right-hand rotation sign!), continuous
winged anime upper eyelashes + eyelid crease + brows, clean ripped lip seam + inner cuffs,
and recessed interior mouth (cavity, gums, 8+8 teeth, tongue — zero chin poke-through!).
"""
import os
import math
import json
import bpy
import bmesh
import numpy as np
from mathutils import Vector, Matrix, Euler
from mathutils.bvhtree import BVHTree

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-12-05_elaina-modular-3d-blender-only")
REF_DIR = os.path.join(CARD, "visuals", "elaina")
BLEND_DIR = os.path.join(CARD, "assets", "blender")
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "07_head_eyes_mouth")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-eyes-mouth", "scripts", "fixkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-eyes-mouth", "scripts", "facekit.py")).read())
F = bpy.app.driver_namespace["fix"]
K = bpy.app.driver_namespace["facekit"]

coll = collection("P07_Head_Eyes_Mouth")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

# ---------------------------------------------------------------------------
# MATERIALS (reuse/update clean Stylized PBR + Iris)
# ---------------------------------------------------------------------------
def build_face_skin_material():
    mat = bpy.data.materials.get("M_Elaina_FaceSkin") or bpy.data.materials.new("M_Elaina_FaceSkin")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    s2l = lambda c: tuple(v ** 2.2 for v in c)

    skin_lin  = (*s2l((0.990, 0.902, 0.858)), 1.0)
    blush_lin = (*s2l((0.968, 0.720, 0.710)), 1.0)
    sh_lin    = (*s2l((0.890, 0.755, 0.728)), 1.0)

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Object"], sep.inputs[0])

    abs_x = nt.nodes.new("ShaderNodeMath"); abs_x.operation = "ABSOLUTE"
    nt.links.new(sep.outputs["X"], abs_x.inputs[0])
    dx = nt.nodes.new("ShaderNodeMath"); dx.operation = "SUBTRACT"
    nt.links.new(abs_x.outputs[0], dx.inputs[0]); dx.inputs[1].default_value = 0.048
    dxn = nt.nodes.new("ShaderNodeMath"); dxn.operation = "DIVIDE"
    nt.links.new(dx.outputs[0], dxn.inputs[0]); dxn.inputs[1].default_value = 0.022
    dx2 = nt.nodes.new("ShaderNodeMath"); dx2.operation = "MULTIPLY"
    nt.links.new(dxn.outputs[0], dx2.inputs[0]); nt.links.new(dxn.outputs[0], dx2.inputs[1])

    dz = nt.nodes.new("ShaderNodeMath"); dz.operation = "SUBTRACT"
    nt.links.new(sep.outputs["Z"], dz.inputs[0]); dz.inputs[1].default_value = 1.364
    dzn = nt.nodes.new("ShaderNodeMath"); dzn.operation = "DIVIDE"
    nt.links.new(dz.outputs[0], dzn.inputs[0]); dzn.inputs[1].default_value = 0.015
    dz2 = nt.nodes.new("ShaderNodeMath"); dz2.operation = "MULTIPLY"
    nt.links.new(dzn.outputs[0], dz2.inputs[0]); nt.links.new(dzn.outputs[0], dz2.inputs[1])

    dist2 = nt.nodes.new("ShaderNodeMath"); dist2.operation = "ADD"
    nt.links.new(dx2.outputs[0], dist2.inputs[0]); nt.links.new(dz2.outputs[0], dist2.inputs[1])

    fmask = nt.nodes.new("ShaderNodeMath"); fmask.operation = "LESS_THAN"
    nt.links.new(sep.outputs["Y"], fmask.inputs[0]); fmask.inputs[1].default_value = -0.055

    mr = nt.nodes.new("ShaderNodeMapRange"); mr.clamp = True
    mr.inputs["From Min"].default_value = 0.0
    mr.inputs["From Max"].default_value = 1.25
    mr.inputs["To Min"].default_value = 0.42
    mr.inputs["To Max"].default_value = 0.0
    nt.links.new(dist2.outputs[0], mr.inputs["Value"])

    bfac = nt.nodes.new("ShaderNodeMath"); bfac.operation = "MULTIPLY"
    nt.links.new(mr.outputs["Result"], bfac.inputs[0]); nt.links.new(fmask.outputs[0], bfac.inputs[1])

    mix_b = nt.nodes.new("ShaderNodeMix"); mix_b.data_type = "RGBA"
    nt.links.new(bfac.outputs[0], mix_b.inputs[0])
    mix_b.inputs[6].default_value = skin_lin
    mix_b.inputs[7].default_value = blush_lin

    hook = nt.nodes.new("NodeReroute"); hook.name = hook.label = "BaseColor"
    nt.links.new(mix_b.outputs[2], hook.inputs[0])

    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(hook.outputs[0], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.50
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.20

    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    s2r = nt.nodes.new("ShaderNodeShaderToRGB"); nt.links.new(diff.outputs[0], s2r.inputs[0])
    bw = nt.nodes.new("ShaderNodeRGBToBW"); nt.links.new(s2r.outputs[0], bw.inputs[0])
    ramp = nt.nodes.new("ShaderNodeValToRGB"); ramp.color_ramp.interpolation = "EASE"
    ramp.color_ramp.elements[0].position = 0.12; ramp.color_ramp.elements[0].color = (0, 0, 0, 1)
    ramp.color_ramp.elements[1].position = 0.28; ramp.color_ramp.elements[1].color = (1, 1, 1, 1)
    nt.links.new(bw.outputs[0], ramp.inputs[0])

    cel_mix = nt.nodes.new("ShaderNodeMix"); cel_mix.data_type = "RGBA"
    nt.links.new(ramp.outputs[0], cel_mix.inputs[0])
    cel_mix.inputs[6].default_value = sh_lin
    nt.links.new(hook.outputs[0], cel_mix.inputs[7])

    em = nt.nodes.new("ShaderNodeEmission"); em.inputs["Strength"].default_value = 0.96
    nt.links.new(cel_mix.outputs[2], em.inputs["Color"])

    ms = nt.nodes.new("ShaderNodeMixShader"); ms.inputs[0].default_value = 0.38
    nt.links.new(bsdf.outputs[0], ms.inputs[1]); nt.links.new(em.outputs[0], ms.inputs[2])
    nt.links.new(ms.outputs[0], out.inputs["Surface"])
    mat.diffuse_color = (0.990, 0.902, 0.858, 1.0)
    return mat

def simple_pbr(name, srgb, rough=0.45, metal=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    lin = tuple(v ** 2.2 for v in srgb)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    b = nt.nodes.new("ShaderNodeBsdfPrincipled")
    b.inputs["Base Color"].default_value = (*lin, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    nt.links.new(b.outputs[0], out.inputs["Surface"])
    m.diffuse_color = (*srgb, 1.0)
    return m

mat_face     = build_face_skin_material()
mat_lash     = simple_pbr("M_Elaina_Lash",     (0.155, 0.135, 0.210), rough=0.42)
mat_rim_skin = simple_pbr("M_Elaina_RimSkin",  (0.955, 0.835, 0.785), rough=0.52)
mat_top_skin = simple_pbr("M_Elaina_LidShade", (0.875, 0.735, 0.690), rough=0.55)
mat_brow     = simple_pbr("M_Elaina_Brow",     (0.560, 0.575, 0.655), rough=0.55)
mat_sclera   = simple_pbr("M_Elaina_Sclera",   (0.985, 0.985, 0.992), rough=0.18)
mat_lip_in   = simple_pbr("M_Elaina_MouthIn",  (0.450, 0.145, 0.175), rough=0.72)
mat_cavity   = simple_pbr("M_Elaina_Cavity",   (0.195, 0.055, 0.068), rough=0.82)
mat_gums     = simple_pbr("M_Elaina_Gums",     (0.760, 0.365, 0.405), rough=0.56)
mat_teeth    = simple_pbr("M_Elaina_Teeth",    (0.960, 0.950, 0.925), rough=0.32)
mat_tongue   = simple_pbr("M_Elaina_Tongue",   (0.780, 0.345, 0.390), rough=0.46)
mat_smile    = simple_pbr("M_Elaina_LipLine",  (0.660, 0.430, 0.415), rough=0.55)

# Luminous Violet-Blue Elaina Anime Iris texture (soft velvety indigo pupil + bright lavender lower glow!)
old_img = bpy.data.images.get("T_Elaina_Iris")
if old_img:
    bpy.data.images.remove(old_img)
iris_img = K["iris_texture"](
    name="T_Elaina_Iris",
    iris=(0.44, 0.34, 0.78),          # rich Elaina violet-periwinkle iris (#7C66B8)
    rim=(0.18, 0.14, 0.38),           # deep velvety indigo outer ring & pupil
    pupil=0.28,
    size=512,
    streaks=36,
    top=-0.30,                        # deeper indigo upper half (classic anime lid shadow!)
    bottom=0.52,                      # bright luminous pastel lavender-white lower glow (ELN-05!)
    highlights=((0.34, 0.38, 0.24), (-0.36, -0.34, 0.15), (-0.42, 0.44, 0.10)),
    glow=(0.90, 0.85, 1.00),
)
# Make iris shader slightly self-luminous (stylized anime eye glow so it never renders muddy/dark!)
mat_iris = bpy.data.materials.get("M_Elaina_Iris") or bpy.data.materials.new("M_Elaina_Iris")
mat_iris.use_nodes = True
nt = mat_iris.node_tree
nt.nodes.clear()
out = nt.nodes.new("ShaderNodeOutputMaterial")
tex = nt.nodes.new("ShaderNodeTexImage"); tex.name = "IrisTex"; tex.image = iris_img; tex.interpolation = "Cubic"
bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
bsdf.inputs["Roughness"].default_value = 0.16
if "Specular IOR Level" in bsdf.inputs:
    bsdf.inputs["Specular IOR Level"].default_value = 0.65
em = nt.nodes.new("ShaderNodeEmission"); em.inputs["Strength"].default_value = 1.05
nt.links.new(tex.outputs["Color"], em.inputs["Color"])
ms = nt.nodes.new("ShaderNodeMixShader"); ms.inputs[0].default_value = 0.48
nt.links.new(bsdf.outputs[0], ms.inputs[1]); nt.links.new(em.outputs[0], ms.inputs[2])
nt.links.new(ms.outputs[0], out.inputs["Surface"])
mat_iris.diffuse_color = (0.48, 0.37, 0.78, 1.0)

# ---------------------------------------------------------------------------
# 1. CUTE ANIME HEAD WITH SOFT-V CHIN & ROUNDED CRANIUM (matched to ELN-03 & ELN-05!)
# ---------------------------------------------------------------------------
def build_anime_head():
    # Classic youthful anime oval: delicate soft-V chin (z=1.298), cute rounded cheeks (z=1.355),
    # wide temples (rx=0.086), natural rounded cranium ending at z=1.536 (hair adds 4.4cm up to 1.580!)
    # Station: (z, cy, rx, ry_front, ry_back, power_front, power_back)
    head_spec = [
        (1.298, -0.024, 0.011, 0.048, 0.008, 1.65, 2.0),  # delicate pointed soft-V anime chin tip (y_f = -0.072!)
        (1.307, -0.012, 0.032, 0.068, 0.022, 1.75, 2.0),  # cute tapering chin-to-jaw slope
        (1.320, -0.004, 0.052, 0.080, 0.042, 1.90, 2.0),  # graceful jawline curve
        (1.336,  0.000, 0.066, 0.088, 0.060, 2.10, 2.0),  # lower cheek (mouth at Z0=1.331, y_f=-0.086!)
        (1.356,  0.003, 0.075, 0.092, 0.076, 2.25, 2.0),  # soft plump anime cheek!
        (1.376,  0.005, 0.079, 0.094, 0.088, 2.35, 2.0),  # under-eye cheek plane
        (1.396,  0.007, 0.082, 0.095, 0.098, 2.40, 2.0),  # eye line (Z_eye = 1.394)
        (1.418,  0.008, 0.084, 0.095, 0.104, 2.35, 2.0),  # brow / upper temple
        (1.444,  0.010, 0.086, 0.095, 0.108, 2.25, 2.0),  # broad natural anime cranium (NOT narrow pill!)
        (1.472,  0.012, 0.085, 0.091, 0.108, 2.15, 2.0),  # upper forehead / dome
        (1.498,  0.013, 0.078, 0.082, 0.100, 2.05, 2.0),  # upper parietal curve
        (1.520,  0.014, 0.061, 0.064, 0.078, 2.00, 2.0),  # crown curve
        (1.534,  0.014, 0.032, 0.034, 0.042, 2.00, 2.0),  # crown cap
        (1.540,  0.014, 0.010, 0.011, 0.013, 2.00, 2.0),  # skull apex (hair sits cleanly on top at 1.580m!)
    ]
    N_H = 44
    h_rings = []
    for (z, cy, rx, ryf, ryb, pf, pb) in head_spec:
        pts = []
        for i in range(N_H):
            a = 2.0 * math.pi * i / N_H
            ca, sa = math.cos(a), math.sin(a)
            pw = pf if sa < 0 else pb
            ry = ryf if sa < 0 else ryb
            x = rx * math.copysign(abs(ca) ** (2.0 / pw), ca)
            y = cy + ry * math.copysign(abs(sa) ** (2.0 / pw), sa)
            pts.append(Vector((x, y, z)))
        h_rings.append(pts)

    head = mesh_from_rings("Head_Anime", h_rings, cap_start=True, cap_end=True, closed=True, coll=coll)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    head.select_set(True)
    bpy.context.view_layer.objects.active = head
    subsurf(head, 1)
    apply_all(head)

    # Subtle refined anime facial contours (delicate petite nose, gentle lip curve, soft cheek fullness)
    bm = bmesh.new()
    bm.from_mesh(head.data)
    for v in bm.verts:
        x, y, z = v.co.x, v.co.y, v.co.z
        if y < -0.045:
            # Petite cute anime nose (7.8mm projection, clean delicate tip at z=1.358!)
            wn_x = math.exp(-((x / 0.0075) ** 2))
            wn_z = math.exp(-(((z - 1.358) / (0.010 if z >= 1.358 else 0.0048)) ** 2))
            v.co.y -= 0.0078 * wn_x * wn_z
            wb_x = math.exp(-((x / 0.0055) ** 2))
            wb_z = math.exp(-(((z - 1.375) / 0.014) ** 2))
            v.co.y -= 0.0028 * wb_x * wb_z

            # Very gentle anime lip pillow (NOT exaggerated protruding lips!)
            wl_x = math.exp(-((x / 0.015) ** 2))
            wl_u = math.exp(-(((z - 1.334) / 0.0040) ** 2))
            wl_l = math.exp(-(((z - 1.328) / 0.0042) ** 2))
            v.co.y -= (0.0018 * wl_u + 0.0014 * wl_l) * wl_x

            # Soft orbital eye socket contour around (±0.0415, 1.394)
            for sx in (1, -1):
                we = math.exp(-(((x - sx * 0.0415) / 0.023) ** 2 + ((z - 1.394) / 0.015) ** 2))
                v.co.y += 0.0024 * we
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(head.data)
    bm.free()

    # Seamless neck socket mating cleanly with BaseBody flat neck seam Z = 1.3253m!
    neck_rings = [
        ring((0.0, 0.003, 1.323), 0.0312, 0.0322, n=20),
        ring((0.0, 0.003, 1.342), 0.0330, 0.0340, n=20),
        ring((0.0, 0.005, 1.372), 0.0440, 0.0460, n=20),
    ]
    neck_stub = mesh_from_rings("_HeadNeckStub", neck_rings, True, True, coll=coll)

    # Petite delicate anime ears tucked gently behind cheek line (x = ±0.080, y = +0.014, z = 1.376)
    ear_objs = []
    for sgn, side in ((1, "L"), (-1, "R")):
        e_rings = []
        for dx, dy, rx_t, rz_h, z_off in (
            (0.000, 0.002, 0.007, 0.016, 0.000),
            (0.006, 0.005, 0.006, 0.020, 0.002),
            (0.011, 0.009, 0.004, 0.018, 0.003),
            (0.013, 0.011, 0.0025, 0.012, 0.002),
        ):
            pts = [
                Vector((sgn * (0.077 + dx + 0.002 * math.sin(2*math.pi*i/12)),
                        0.016 + dy + rx_t * math.cos(2*math.pi*i/12),
                        1.376 + z_off + rz_h * math.sin(2*math.pi*i/12)))
                for i in range(12)
            ]
            if sgn < 0:
                pts.reverse()
            e_rings.append(pts)
        ear_objs.append(mesh_from_rings(f"_Ear_{side}", e_rings, True, True, coll=coll))

    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    head.select_set(True)
    bpy.context.view_layer.objects.active = head
    for sub in [neck_stub] + ear_objs:
        bm_mod = head.modifiers.new(f"Union_{sub.name}", "BOOLEAN")
        bm_mod.operation = "UNION"
        bm_mod.solver = "EXACT"
        bm_mod.object = sub
        bpy.ops.object.modifier_apply(modifier=bm_mod.name)
        bpy.data.objects.remove(sub, do_unlink=True)

    bm = bmesh.new()
    bm.from_mesh(head.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(head.data)
    bm.free()
    head.data.shade_smooth()

    head.data.materials.clear()
    for m in (mat_face, mat_lash, mat_rim_skin, mat_top_skin, mat_lip_in):
        head.data.materials.append(m)

    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")
    return head

head = build_anime_head()

def measure_face_y(ob, x, z):
    hit = ray_on(ob, (x, -0.5, z), (0, 1, 0))
    return hit[0].y if hit else -0.088

# Measured Elaina anime eye proportions matching ELN-03 & ELN-05!
EYE_X  = 0.0410
EYE_Z  = 1.3945
EYE_A  = 0.0235    # 47mm wide anime almond opening
EYE_BT = 0.0165    # tall expressive upper arch
EYE_BB = 0.0132    # soft curved lower lid

EYES = {"L": (EYE_X, EYE_Z), "R": (-EYE_X, EYE_Z)}
y_eye_surf = measure_face_y(head, EYE_X, EYE_Z)
y_mouth_surf = measure_face_y(head, 0.0, 1.331)

# IMPORTANT: Project continuous Eyelashes, Eyelid Creases & Eyebrows BEFORE cutting the eye holes
# so rays NEVER fall into the cut socket opening (eliminates the middle gap bug from V1!)
eye_objs = []
for side, (cx, cz) in EYES.items():
    sgn = 1 if side == "L" else -1
    # Bold curved winged upper anime eyelash arch (matches ELN-05 exact dark sweeping lash!)
    lash_pts, lash_rads = [], []
    N_L = 19
    for i in range(N_L):
        u = -1.0 + 2.0 * (i / (N_L - 1))
        u_out = u * sgn  # +1 = outer corner wing!
        px = cx + EYE_A * 1.03 * u
        pz = cz + EYE_BT * (max(0.0, 1.0 - (u * 0.96) ** 2) ** 0.54) * (1.0 - 0.08 * u_out)
        if u_out > 0.72:
            wt = (u_out - 0.72) / 0.28
            px += sgn * 0.0052 * wt
            pz -= 0.0018 * wt
        hit = ray_on(head, (px, -0.4, pz), (0, 1, 0))
        py = (hit[0].y if hit else y_eye_surf) - 0.0018
        lash_pts.append(Vector((px, py, pz)))
        # Thick sleek arch (3.2mm peak, bold outer wing, delicate inner taper!)
        th = 0.0014 + 0.0022 * (math.sin(math.pi * (i / (N_L - 1))) ** 0.65)
        if u_out > 0.60:
            th *= 1.18
        lash_rads.append((0.0015, th))
    lash_ob = loft_path(f"Eyelash_{side}", lash_pts, lash_rads, n=8, up=(0, 0, 1), power=2.4, coll=coll)
    set_material(lash_ob, mat_lash)
    eye_objs.append(lash_ob)

    # Subtle outer lower lash corner accent (matching ELN-05's delicate lower outer lash!)
    ll_pts, ll_rads = [], []
    for i in range(9):
        t = i / 8.0
        u_out = 0.15 + 0.85 * t
        u = u_out * sgn
        px = cx + EYE_A * 0.98 * u
        pz = cz - EYE_BB * (max(0.0, 1.0 - (u * 0.96) ** 2) ** 0.78)
        hit = ray_on(head, (px, -0.4, pz), (0, 1, 0))
        py = (hit[0].y if hit else y_eye_surf) - 0.0014
        ll_pts.append(Vector((px, py, pz)))
        r = 0.0006 + 0.0006 * math.sin(math.pi * t)
        ll_rads.append((0.0008, r))
    ll_ob = loft_path(f"LowerLash_{side}", ll_pts, ll_rads, n=6, up=(0, 0, 1), power=2.2, coll=coll)
    set_material(ll_ob, mat_lash)
    eye_objs.append(ll_ob)

    # Delicate anime double-eyelid crease line 4.5mm above upper lash arch (ELN-05!)
    cr_pts = []
    for i in range(11):
        u = -0.78 + 1.56 * (i / 10.0)
        px = cx + EYE_A * u
        pz = cz + EYE_BT * (max(0.0, 1.0 - (u * 0.92) ** 2) ** 0.55) + 0.0048
        hit = ray_on(head, (px, -0.4, pz), (0, 1, 0))
        py = (hit[0].y if hit else y_eye_surf) - 0.0008
        cr_pts.append(Vector((px, py, pz)))
    cr_ob = loft_path(f"EyelidCrease_{side}", cr_pts, [(0.0005, 0.00045)] * len(cr_pts), n=6, up=(0, 0, 1), coll=coll)
    set_material(cr_ob, mat_brow)
    eye_objs.append(cr_ob)

    # Slender ash-silver anime Eyebrow arch (ELN-05!)
    brow_pts, brow_rads = [], []
    for i in range(11):
        t = i / 10.0
        px = cx + sgn * (-0.018 + 0.038 * t)
        pz = 1.425 + 0.0042 * math.sin(math.pi * (t ** 0.85)) - 0.0022 * t
        hit = ray_on(head, (px, -0.4, pz), (0, 1, 0))
        py = (hit[0].y if hit else y_eye_surf) - 0.0014
        brow_pts.append(Vector((px, py, pz)))
        r = 0.0012 * (0.42 + 0.58 * (math.sin(math.pi * t) ** 0.6))
        brow_rads.append((0.0009, r))
    brow_ob = loft_path(f"Eyebrow_{side}", brow_pts, brow_rads, n=8, up=(0, 0, 1), power=2.2, coll=coll)
    set_material(brow_ob, mat_brow)
    eye_objs.append(brow_ob)

# ---------------------------------------------------------------------------
# 2. CUT ALMOND EYE SOCKETS -> MEASURE RIMS -> FIT SPHERES -> RIM WALLS -> 3D EYES & LIDS!
# ---------------------------------------------------------------------------
F["cut_eyes"](head, EYES, y_front=y_eye_surf - 0.03, y_back=y_eye_surf + 0.038,
              A=EYE_A, BT=EYE_BT, BB=EYE_BB, n=64)
for p in head.data.polygons:
    if p.material_index >= len(head.data.materials) or head.data.materials[p.material_index] is None:
        p.material_index = 0
for idx in range(len(head.data.materials) - 1, -1, -1):
    if head.data.materials[idx] is None:
        head.data.materials.pop(index=idx)

frames, fits = {}, {}
for side, (cx, cz) in EYES.items():
    rim = F["rim_depths"](head, cx, cz, step_deg=10, A=EYE_A, BT=EYE_BT, BB=EYE_BB)
    fit = F["fit_eye_sphere"](rim, clearance=0.0014, radii=(0.024, 0.050, 0.0015))
    fits[side] = fit
    frames[side] = F["eye_frame"](fit)

# Extrude 2-step clean rim walls (dark lash lip on top half, warm skin on bottom half)
def build_eye_rim_walls(head_ob, eyes_dict, frames_dict):
    me = head_ob.data
    names = [m.name for m in me.materials]
    sL, sR, sT = names.index("M_Elaina_Lash"), names.index("M_Elaina_RimSkin"), names.index("M_Elaina_LidShade")
    bm = bmesh.new()
    bm.from_mesh(me)
    for k, (cx, cz) in eyes_dict.items():
        c, ax, ex, ez, R = frames_dict[k]
        bv = {v for v in bm.verts if v.is_boundary and v.co.y < (y_eye_surf + 0.048)
              and ((v.co.x - cx) / (EYE_A + 0.006)) ** 2 + ((v.co.z - cz) / (EYE_BT + 0.006)) ** 2 < 1.0}
        be = [e for e in bm.edges if e.is_boundary and all(v in bv for v in e.verts)]
        if not be:
            continue
        r1 = bmesh.ops.extrude_edge_only(bm, edges=be)
        nv1 = [g for g in r1["geom"] if isinstance(g, bmesh.types.BMVert)]
        for v in nv1:
            v.co += (c - v.co).normalized() * 0.0009
        for g in r1["geom"]:
            if isinstance(g, bmesh.types.BMFace):
                g.material_index = sL if g.calc_center_median().z > (cz + 0.002) else sR
                g.smooth = True
        ne1 = [g for g in r1["geom"] if isinstance(g, bmesh.types.BMEdge) and all(v in nv1 for v in g.verts)]
        r2 = bmesh.ops.extrude_edge_only(bm, edges=ne1)
        tgt = R + 0.0018
        for g in r2["geom"]:
            if isinstance(g, bmesh.types.BMVert):
                d = g.co - c
                g.co = c + d.normalized() * tgt if d.length > tgt else g.co + (c - g.co).normalized() * 0.0004
            elif isinstance(g, bmesh.types.BMFace):
                g.material_index = sT if g.calc_center_median().z > (cz + 0.002) else sR
                g.smooth = True
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()

build_eye_rim_walls(head, EYES, frames)

# Build Eyeballs, Large Luminous Violet Iris Domes & Wide-Open 3D Eyelids!
for side, (cx, cz) in EYES.items():
    sgn = 1 if side == "L" else -1
    c, ax, ex, ez, R = frames[side]
    # Center iris slightly forward & inward cleanly inside almond opening (matches ELN-05 direct gaze!)
    gaze_pt = Vector((cx - sgn * 0.0020, y_eye_surf - 0.001, cz + 0.0012))
    fwd_ax = (gaze_pt - c).normalized()

    eb = K["eye_ball"](f"Eye_{side}", c, fwd_ax, R, seg=24, rings=12, coll=coll, mat=mat_sclera)
    # Large expressive anime violet iris touching upper lash line (r_iris = 15.2mm!)
    r_iris = min(R * 0.66, 0.0152)
    idome = K["iris_dome"](f"Iris_{side}", c, fwd_ax, R, r_iris=r_iris, mat=mat_iris, lift=0.0005, seg=28, rings=10, coll=coll)

    # Curved 3D Upper & Lower Eyelids sliding on sphere at R + 1.2mm (lean game-ready segments!)
    lid_u, lid_l = K["eyelid"](
        f"Eyelid_{side}", c, fwd_ax, R,
        half_open=(EYE_A * 1.15, EYE_BT * 1.12),
        cover=0.55, lift=0.0012, thick=0.0007, seg=20, rings=5,
        mat=mat_top_skin, coll=coll,
    )
    # CRITICAL RIGHT-HAND RULE CHECK (caught in V1!):
    # Rotating around +ex (+X) by NEGATIVE angle rotates -Y UP (+Z)!
    # Rotating around +ex (+X) by POSITIVE angle rotates -Y DOWN (-Z)!
    # So to OPEN the eyes cleanly at rest: upper lid -> -48 deg (UP behind upper rim!), lower lid -> +42 deg (DOWN behind lower rim!)
    for lob, open_deg in ((lid_u, -48.0), (lid_l, +42.0)):
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        lob.select_set(True)
        bpy.context.view_layer.objects.active = lob
        apply_all(lob)
        rot_m = Matrix.Rotation(math.radians(open_deg), 3, ex)
        for v in lob.data.vertices:
            v.co = c + rot_m @ (v.co - c)
        lob.data.update()
        eye_objs.append(lob)
    eye_objs.extend([eb, idome])

# ---------------------------------------------------------------------------
# 3. MANDATORY 3D MOUTH & INTERIOR (clean recessed cavity, zero chin poke-through!)
# ---------------------------------------------------------------------------
MOUTH_X = 0.000
MOUTH_Z = 1.3315
MOUTH_HW = 0.0135

def rip_lip_and_cuff(head_ob, xc, z0, hw, y_front_limit):
    me = head_ob.data
    sIn = [m.name for m in me.materials].index("M_Elaina_MouthIn")
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.00005)

    def region(w, h):
        return [f for f in bm.faces
                if (lambda c: abs(c.x - xc) < w and abs(c.z - z0) < h and c.y < y_front_limit)(f.calc_center_median())]

    for _ in range(2):
        es = list({e for f in region(0.022, 0.009) for e in f.edges})
        if es:
            bmesh.ops.subdivide_edges(bm, edges=es, cuts=1, use_grid_fill=True)
    bmesh.ops.triangulate(bm, faces=region(0.022, 0.009))
    fs = region(0.019, 0.007)
    geom = list({v for f in fs for v in f.verts}) + list({e for f in fs for e in f.edges}) + fs
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, z0), plane_no=(0, 0, 1), dist=3e-5)

    cut = [v for v in bm.verts if abs(v.co.z - z0) < 8e-5 and abs(v.co.x - xc) < hw and v.co.y < y_front_limit]
    for v in cut:
        u = (v.co.x - xc) / max(hw, 1e-5)
        v.co.z = z0 + 0.0014 * (u * u)

    dup, lower = {}, set()
    for v in cut:
        below = [f for f in v.link_faces if f.calc_center_median().z < v.co.z - 1e-6]
        if below:
            dup[v] = bm.verts.new(v.co)
            lower.update(below)

    uvl = bm.loops.layers.uv.active
    for f in list(lower):
        vs = [dup.get(l.vert, l.vert) for l in f.loops]
        uvs = [l[uvl].uv.copy() for l in f.loops] if uvl else None
        mat_i, sm = f.material_index, f.smooth
        bm.faces.remove(f)
        nf = bm.faces.new(vs)
        nf.material_index = mat_i
        nf.smooth = sm
        if uvl and uvs:
            for l, uv in zip(nf.loops, uvs):
                l[uvl].uv = uv

    bm.verts.index_update()
    lip_upper_set = set(dup.keys())
    lip_lower_set = set(dup.values())
    for side_set, dz_bias in ((lip_upper_set, 0.0005), (lip_lower_set, -0.0005)):
        b_edges = [e for e in bm.edges if e.is_boundary and any(v in side_set for v in e.verts)]
        if not b_edges:
            continue
        ext = bmesh.ops.extrude_edge_only(bm, edges=b_edges)
        for g in ext["geom"]:
            if isinstance(g, bmesh.types.BMVert):
                u = min(1.0, abs(g.co.x - xc) / max(hw, 1e-5))
                g.co.y += 0.0095 * (1.0 - 0.70 * u * u)
                g.co.z += dz_bias * (1.0 - u * u)
            elif isinstance(g, bmesh.types.BMFace):
                g.material_index = sIn
                g.smooth = True

    bm.verts.index_update()
    head_ob["lip_upper"] = [v.index for v in lip_upper_set if v.is_valid]
    head_ob["lip_lower"] = [v.index for v in lip_lower_set if v.is_valid]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    return len(dup)

lip_count = rip_lip_and_cuff(head, MOUTH_X, MOUTH_Z, MOUTH_HW, y_front_limit=y_mouth_surf + 0.024)

# Recessed interior mouth cavity (safely inside head & chin — ZERO chin poke-through!)
y_cavity = y_mouth_surf + 0.0095
y_teeth  = y_mouth_surf + 0.0115
arch_r   = 0.0165

cav = K["mouth_cavity"](
    "Mouth_Cavity",
    centre=(MOUTH_X, y_cavity, MOUTH_Z + 0.001),
    half_w=0.0155, half_h=0.0095, depth=0.026,
    mat=mat_cavity, seg=24, rings=10, coll=coll,
)
gum_u = K["gum_row"](
    "Gums_Upper", MOUTH_X, MOUTH_Z + 0.0036, y_teeth, radius=arch_r,
    count=8, arc_deg=34.0, height=0.0040, thick=0.0016, down=False, mat=mat_gums, coll=coll,
)
gum_l = K["gum_row"](
    "Gums_Lower", MOUTH_X, MOUTH_Z - 0.0036, y_teeth + 0.0010, radius=arch_r - 0.001,
    count=8, arc_deg=32.0, height=0.0040, thick=0.0016, down=True, mat=mat_gums, coll=coll,
)
teeth_u = K["teeth_row"](
    "Teeth_Upper", MOUTH_X, MOUTH_Z + 0.0003, y_teeth, radius=arch_r,
    count=8, arc_deg=34.0, tooth_h=0.0040, thick=0.0014, down=False, gap=0.0004, mat=mat_teeth, coll=coll,
)
teeth_l = K["teeth_row"](
    "Teeth_Lower", MOUTH_X, MOUTH_Z - 0.0005, y_teeth + 0.0010, radius=arch_r - 0.001,
    count=8, arc_deg=32.0, tooth_h=0.0038, thick=0.0013, down=True, gap=0.0004, mat=mat_teeth, coll=coll,
)
tng = K["tongue"](
    "Tongue",
    centre=(MOUTH_X, y_teeth + 0.0065, MOUTH_Z - 0.0035),
    half_w=0.0098, length=0.020, height=0.0055,
    mat=mat_tongue, seg=18, rings=8, coll=coll,
)

# Delicate curved anime mouth line right on the rest lip seam so rest smile reads clearly like ELN-05!
smile_pts = []
for i in range(9):
    u = -1.0 + 2.0 * (i / 8.0)
    px = MOUTH_X + MOUTH_HW * 0.78 * u
    pz = MOUTH_Z + 0.0014 * (u * u)
    hit = ray_on(head, (px, -0.4, pz), (0, 1, 0))
    py = (hit[0].y if hit else y_mouth_surf) - 0.0005
    smile_pts.append(Vector((px, py, pz)))
smile_line = loft_path("Mouth_SmileLine", smile_pts, [(0.00055, 0.00045)] * len(smile_pts), n=6, up=(0, 0, 1), coll=coll)
set_material(smile_line, mat_smile)
eye_objs.append(smile_line)

landmarks = {
    "eye_centers": EYES,
    "eye_y_surf": round(y_eye_surf, 5),
    "eye_fits": fits,
    "mouth_center": [MOUTH_X, round(y_mouth_surf, 5), MOUTH_Z],
    "mouth_hw": MOUTH_HW,
    "jaw_hinge": [0.0, 0.012, 1.356],
    "jaw_chin": [0.0, -0.072, 1.298],
}
with open(os.path.join(BLEND_DIR, "face_landmarks.json"), "w") as fp:
    json.dump(landmarks, fp, indent=2)

for fob in [cav, gum_u, gum_l, teeth_u, teeth_l, tng] + eye_objs:
    if not fob.data.uv_layers:
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        fob.select_set(True)
        bpy.context.view_layer.objects.active = fob
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
        bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_mainfile()
all_face = [head, cav, gum_u, gum_l, teeth_u, teeth_l, tng] + eye_objs
result = {
    "stats": stats(all_face),
    "lip_cut_verts": lip_count,
    "eye_fits": {k: {"R": round(v["R"], 4), "mean_gap": round(v["mean_gap"], 5)} for k, v in fits.items()},
}
