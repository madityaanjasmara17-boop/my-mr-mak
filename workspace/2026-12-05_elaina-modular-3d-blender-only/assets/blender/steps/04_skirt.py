"""Step 04: P04_Skirt - Modular dark charcoal-navy pleated mini skirt with
purple waist piping accents and scalloped white lace hem (ELN-07 & ELN-02).
Clip-free fit: waistband tucks cleanly under Blouse_Shirt lower hem while pleats
flare smoothly clear of Underwear_Spats down to Z = 0.658 m.
"""
import os
import math
import bpy
import bmesh
from mathutils import Vector

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-12-05_elaina-modular-3d-blender-only")
REF_DIR = os.path.join(CARD, "visuals", "elaina")
BLEND_DIR = os.path.join(CARD, "assets", "blender")
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "04_skirt")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

coll = collection("P04_Skirt")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

def stylized_pbr_material(name, base_srgb, shadow_srgb=None, roughness=0.62, metallic=0.0, toon_mix=0.22):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    s2l = lambda c: tuple(v ** 2.2 for v in c)
    base_lin = (*s2l(base_srgb), 1.0)
    sh_srgb = shadow_srgb or tuple(max(0.0, c * 0.72) for c in base_srgb)
    sh_lin = (*s2l(sh_srgb), 1.0)

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    rgb = nt.nodes.new("ShaderNodeRGB")
    rgb.outputs[0].default_value = base_lin
    hook = nt.nodes.new("NodeReroute")
    hook.name = hook.label = "BaseColor"
    nt.links.new(rgb.outputs[0], hook.inputs[0])

    ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao.samples = 8
    ao.inputs["Distance"].default_value = 0.05
    nt.links.new(hook.outputs[0], ao.inputs["Color"])
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.clamp = True
    mr.inputs["From Min"].default_value = 0.25
    mr.inputs["From Max"].default_value = 1.0
    mr.inputs["To Min"].default_value = 0.55
    mr.inputs["To Max"].default_value = 1.0
    nt.links.new(ao.outputs["AO"], mr.inputs["Value"])

    mix_ao = nt.nodes.new("ShaderNodeMix")
    mix_ao.data_type = "RGBA"
    nt.links.new(mr.outputs["Result"], mix_ao.inputs[0])
    mix_ao.inputs[6].default_value = sh_lin
    nt.links.new(hook.outputs[0], mix_ao.inputs[7])

    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(mix_ao.outputs[2], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.24

    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    s2r = nt.nodes.new("ShaderNodeShaderToRGB")
    nt.links.new(diff.outputs[0], s2r.inputs[0])
    bw = nt.nodes.new("ShaderNodeRGBToBW")
    nt.links.new(s2r.outputs[0], bw.inputs[0])
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "EASE"
    ramp.color_ramp.elements[0].position = 0.25
    ramp.color_ramp.elements[0].color = (0, 0, 0, 1)
    ramp.color_ramp.elements[1].position = 0.45
    ramp.color_ramp.elements[1].color = (1, 1, 1, 1)
    nt.links.new(bw.outputs[0], ramp.inputs[0])

    cel_mix = nt.nodes.new("ShaderNodeMix")
    cel_mix.data_type = "RGBA"
    nt.links.new(ramp.outputs[0], cel_mix.inputs[0])
    cel_mix.inputs[6].default_value = sh_lin
    nt.links.new(mix_ao.outputs[2], cel_mix.inputs[7])

    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Strength"].default_value = 0.94
    nt.links.new(cel_mix.outputs[2], em.inputs["Color"])

    ms = nt.nodes.new("ShaderNodeMixShader")
    ms.inputs[0].default_value = toon_mix
    nt.links.new(bsdf.outputs[0], ms.inputs[1])
    nt.links.new(em.outputs[0], ms.inputs[2])
    nt.links.new(ms.outputs[0], out.inputs["Surface"])

    mat.diffuse_color = (*base_srgb, 1.0)
    return mat

mat_charcoal = stylized_pbr_material(
    "M_Elaina_Charcoal",
    base_srgb=(0.176, 0.173, 0.220),     # #2D2C38 Charcoal Robe / Skirt (PDF palette!)
    shadow_srgb=(0.105, 0.102, 0.138),   # deep midnight charcoal shadow
    roughness=0.64,
    toon_mix=0.22,
)
mat_lavender = stylized_pbr_material(
    "M_Elaina_LavenderTrim",
    base_srgb=(0.612, 0.478, 0.620),     # #9C7A9E Lavender Trim (PDF palette!)
    shadow_srgb=(0.430, 0.320, 0.455),
    roughness=0.58,
    toon_mix=0.22,
)
mat_lace = stylized_pbr_material(
    "M_Elaina_WhiteLace",
    base_srgb=(0.955, 0.952, 0.960),     # crisp scalloped white petticoat lace
    shadow_srgb=(0.765, 0.760, 0.805),
    roughness=0.70,
    toon_mix=0.24,
)

# ---------------------------------------------------------------------------
# 1. CHARCOAL PLEATED MINI SKIRT (ELN-07: smooth waistband + 16 crisp knife pleats!)
# ---------------------------------------------------------------------------
N_PLEATS = 16
V_PER_PLEAT = 4  # valley_in, steep_rise_edge, flat_outer_panel_start, flat_outer_panel_end
N_ANG = N_PLEATS * V_PER_PLEAT  # 64 radial points -> razor-crisp knife pleats!

# Z stations: top waistband (0.916..0.870, tucked neatly under blouse hem 0.863) -> pleated flare (0.862..0.676)
# Each station: (z, cy, rx, ry, pleat_amp)
skirt_spec = [
    (0.896, 0.008, 0.146, 0.105, 0.0000),  # waistband top (clears camisole cleanly, tucks under blouse flare!)
    (0.878, 0.009, 0.150, 0.108, 0.0000),  # waistband mid
    (0.860, 0.010, 0.156, 0.112, 0.0014),  # waistband bottom seam (pleats begin cleanly below!)
    (0.838, 0.010, 0.162, 0.117, 0.0055),  # upper pleats clearing hip/spats cleanly!
    (0.800, 0.010, 0.175, 0.131, 0.0105),
    (0.758, 0.009, 0.190, 0.146, 0.0155),
    (0.716, 0.008, 0.204, 0.162, 0.0195),
    (0.676, 0.007, 0.216, 0.176, 0.0225),  # crisp flared bottom hem (ELN-02 & ELN-07 exact width!)
]

def pleat_profile(sub_idx):
    """Knife/box pleat radial profile in [-0.55 .. +0.55]:
    0 = inner tucked crease valley, 1 = fold step, 2 & 3 = crisp flat outer pleat face!"""
    return (-0.65, -0.10, 0.50, 0.45)[sub_idx]

def pleat_angle_shift(sub_idx, d_pleat):
    """Slight angular tuck on the valley vertex so each knife pleat folds authentically!"""
    return (0.00, 0.16, 0.30, 0.86)[sub_idx] * d_pleat

d_pleat = 2.0 * math.pi / N_PLEATS
sk_rings = []
for (z, cy, rx, ry, amp) in skirt_spec:
    r_pts = []
    for p in range(N_PLEATS):
        base_a = p * d_pleat - math.pi / 2.0 - d_pleat * 0.5  # center a crisp panel cleanly at front -Y!
        for sub in range(V_PER_PLEAT):
            a = base_a + pleat_angle_shift(sub, d_pleat)
            ca, sa = math.cos(a), math.sin(a)
            off = amp * pleat_profile(sub)
            # Elliptical base + radial pleat displacement
            bx = rx * ca
            by = ry * sa
            n_dir = Vector((bx / max(rx, 1e-4), by / max(ry, 1e-4))).normalized()
            px = bx + n_dir.x * off
            py = cy + by + n_dir.y * off
            r_pts.append(Vector((px, py, z)))
    sk_rings.append(r_pts)

skirt_main = mesh_from_rings("_SkirtMain", sk_rings, cap_start=False, cap_end=False, closed=True, coll=coll)
# Mark sharp crease edges along pleat ridges/valleys via Edge Split / Flat-weighted smooth look
for o in bpy.context.view_layer.objects:
    o.select_set(False)
skirt_main.select_set(True)
bpy.context.view_layer.objects.active = skirt_main
sol = skirt_main.modifiers.new("Sol", "SOLIDIFY")
sol.thickness = 0.0024
sol.offset = 1.0
sol.use_rim = True
apply_all(skirt_main)
set_material(skirt_main, mat_charcoal)

# ---------------------------------------------------------------------------
# 2. THIN PURPLE WAIST & SIDE ACCENT PIPING (ELN-07 iconic violet trim!)
# ---------------------------------------------------------------------------
piping_objs = []
for sgn, side in ((1, "L"), (-1, "R")):
    # Vertical piping down waistband front-side seam + curving gently along upper hip (matches ELN-07!)
    # Front-side accent strip (around angle ±36° from side ±X toward front -Y)
    p_pts = []
    # Vertical down waistband (z=0.916 -> 0.866) then curving smoothly outward toward side hip (z=0.822)
    stations = [
        (0.888, 0.008, 0.148, 0.106, 42.0),
        (0.872, 0.009, 0.153, 0.110, 38.0),
        (0.856, 0.010, 0.158, 0.114, 32.0),
        (0.838, 0.010, 0.165, 0.120, 20.0),
        (0.820, 0.010, 0.172, 0.127, 10.0),
        (0.804, 0.010, 0.179, 0.133,  2.0),
    ]
    for z, cy, rx, ry, deg_from_x in stations:
        rad = math.radians(deg_from_x)
        ca = sgn * math.cos(rad)
        sa = -math.sin(rad)
        off_p = 0.0048
        p_pts.append(Vector(((rx + off_p) * ca, cy + (ry + off_p) * sa, z)))
    rads = [(0.0028, 0.0024)] * len(p_pts)
    pob = loft_path(f"_SkirtPiping_{side}", p_pts, rads, n=8, up=(0, 0, 1), power=2.2, coll=coll)
    set_material(pob, mat_lavender)
    piping_objs.append(pob)

# ---------------------------------------------------------------------------
# 3. SCALLOPED WHITE LACE HEM (ELN-07 & ELN-02: peeking 18mm beneath dark pleats!)
# ---------------------------------------------------------------------------
# 32 scalloped lace arches around the bottom edge, tucked cleanly 6mm inside dark skirt pleats!
N_SCALLOPS = 32
N_LACE = N_SCALLOPS * 3  # 96 points around ring -> crisp rounded scallop arches!
lace_rings = []
for row_i, (z_base, rx, ry, amp_r, amp_z) in enumerate((
    (0.694, 0.194, 0.155, 0.004, 0.0000),  # tucked cleanly inside skirt pleats above dark hem!
    (0.674, 0.200, 0.161, 0.006, 0.0015),  # peeks just below dark skirt hem (0.676)!
    (0.660, 0.206, 0.167, 0.008, 0.0072),  # scalloped wavy lace bottom tips (down to z=0.656!)
)):
    pts = []
    for i in range(N_LACE):
        a = 2.0 * math.pi * i / N_LACE
        ca, sa = math.cos(a), math.sin(a)
        # Scallop arch shape: 0 at notch between arches, 1 at arch peak
        phase = (i % 3) / 3.0  # 0 = notch, 1/3 & 2/3 = rounded scallop arch!
        arch = 0.0 if (i % 3 == 0) else 1.0
        ruffle = amp_r * math.sin(N_PLEATS * a)
        px = (rx + ruffle) * ca
        py = 0.007 + (ry + ruffle) * sa
        pz = z_base - amp_z * arch
        pts.append(Vector((px, py, pz)))
    lace_rings.append(pts)

lace_ob = mesh_from_rings("_SkirtLace", lace_rings, cap_start=False, cap_end=False, closed=True, coll=coll)
for o in bpy.context.view_layer.objects:
    o.select_set(False)
lace_ob.select_set(True)
bpy.context.view_layer.objects.active = lace_ob
sol = lace_ob.modifiers.new("Sol", "SOLIDIFY")
sol.thickness = 0.0016
sol.offset = 0.0
sol.use_rim = True
apply_all(lace_ob)
set_material(lace_ob, mat_lace)

# Join all skirt components into ONE multi-material modular object Skirt_Pleated
skirt = join([skirt_main] + piping_objs + [lace_ob], "Skirt_Pleated")
bm = bmesh.new()
bm.from_mesh(skirt.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
ngons = [f for f in bm.faces if len(f.verts) > 4]
if ngons:
    bmesh.ops.triangulate(bm, faces=ngons)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(skirt.data)
bm.free()

# Crisp shading: smooth normals with sharp angle feel by keeping smooth shading
skirt.data.shade_smooth()

# Clean UV unwrap
for o in bpy.context.view_layer.objects:
    o.select_set(False)
skirt.select_set(True)
bpy.context.view_layer.objects.active = skirt
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_mainfile()
result = {"stats": stats([skirt])}
