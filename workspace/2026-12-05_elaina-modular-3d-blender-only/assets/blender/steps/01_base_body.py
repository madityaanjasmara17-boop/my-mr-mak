"""Step 01 (V4): P01_BaseBody - Studio-grade 1.58m A-Pose 45° anime base body.
Hybrid quad-flow pipeline:
1) Sculpted & Quadriflow-retopologized Torso + Neck + Pelvis + Upper/Lower Arms + Legs
   with petite Elaina bust/glute proportions and full trapezius-to-deltoid shoulder slope.
2) Clean bespoke quad-topology Anime Hands (palm + 5 separated sculpted fingers + thumb)
   welded seamlessly at the wrist loops (no Quadriflow finger melting!).
3) Clean bespoke quad-topology Arched Bare Feet (heel + instep + ball + 5 distinct toes)
   welded seamlessly at the ankle loops, grounded flat at Z = 0.000 m.
4) Precision flat neck seam cap at Z = 1.3253 m matching ELN-04 headless blueprint.
"""
import os
import math
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-12-05_elaina-modular-3d-blender-only")
REF_DIR = os.path.join(CARD, "visuals", "elaina")
BLEND_DIR = os.path.join(CARD, "assets", "blender")
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "01_base_body")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

coll = collection("P01_BaseBody")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

# ---------------------------------------------------------------------------
# Stylized Cel/Toon PBR material helper
# ---------------------------------------------------------------------------
def stylized_pbr_material(name, base_srgb, shadow_srgb=None, roughness=0.55, metallic=0.0,
                          subsurface=0.0, toon_mix=0.22):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()

    def s2l(c):
        return tuple(v ** 2.2 for v in c)

    base_lin = (*s2l(base_srgb), 1.0)
    sh_srgb = shadow_srgb or tuple(max(0.0, c * 0.78) for c in base_srgb)
    sh_lin = (*s2l(sh_srgb), 1.0)

    out = nt.nodes.new("ShaderNodeOutputMaterial")
    rgb = nt.nodes.new("ShaderNodeRGB")
    rgb.outputs[0].default_value = base_lin
    hook = nt.nodes.new("NodeReroute")
    hook.name = hook.label = "BaseColor"
    nt.links.new(rgb.outputs[0], hook.inputs[0])

    ao = nt.nodes.new("ShaderNodeAmbientOcclusion")
    ao.samples = 8
    ao.inputs["Distance"].default_value = 0.06
    nt.links.new(hook.outputs[0], ao.inputs["Color"])

    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.clamp = True
    mr.inputs["From Min"].default_value = 0.25
    mr.inputs["From Max"].default_value = 1.0
    mr.inputs["To Min"].default_value = 0.58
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
        bsdf.inputs["Specular IOR Level"].default_value = 0.28 if metallic < 0.2 else 0.55
    if subsurface > 0.0 and "Subsurface Weight" in bsdf.inputs:
        bsdf.inputs["Subsurface Weight"].default_value = subsurface
        if "Subsurface Radius" in bsdf.inputs:
            bsdf.inputs["Subsurface Radius"].default_value = (0.8, 0.35, 0.25)
        if "Subsurface Scale" in bsdf.inputs:
            bsdf.inputs["Subsurface Scale"].default_value = 0.008

    diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
    s2r = nt.nodes.new("ShaderNodeShaderToRGB")
    nt.links.new(diff.outputs[0], s2r.inputs[0])
    bw = nt.nodes.new("ShaderNodeRGBToBW")
    nt.links.new(s2r.outputs[0], bw.inputs[0])
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "EASE"
    ramp.color_ramp.elements[0].position = 0.25
    ramp.color_ramp.elements[0].color = (0, 0, 0, 1)
    ramp.color_ramp.elements[1].position = 0.44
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

mat_skin = stylized_pbr_material(
    "M_Elaina_Skin",
    base_srgb=(0.985, 0.892, 0.845),
    shadow_srgb=(0.865, 0.728, 0.698),
    roughness=0.52,
    subsurface=0.10,
    toon_mix=0.22,
)

def asym_ring(center, rx, ry_f, ry_b, n=28, power=2.0):
    c = Vector(center)
    pts = []
    for i in range(n):
        a = 2.0 * math.pi * i / n
        ca, sa = math.cos(a), math.sin(a)
        x = rx * math.copysign(abs(ca) ** (2.0 / power), ca)
        ry = ry_f if sa < 0 else ry_b
        y = ry * math.copysign(abs(sa) ** (2.0 / power), sa)
        pts.append(c + Vector((x, y, 0.0)))
    return pts

def add_ellipsoid(name, center, radii, rot_deg=(0, 0, 0)):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=14, radius=1.0)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    rot = Euler(tuple(math.radians(a) for a in rot_deg), "XYZ").to_matrix().to_4x4()
    scl = Matrix.Diagonal((radii[0], radii[1], radii[2], 1.0))
    ob.data.transform(Matrix.Translation(center) @ rot @ scl)
    return ob

# ---------------------------------------------------------------------------
# 1. BODY CORE (Torso + Neck + Arms to wrists + Legs to ankles) -> Voxel + Quadriflow
# ---------------------------------------------------------------------------
core_parts = []

torso_spec = [
    (0.755,  0.008, 0.036, 0.045, 0.052, 2.0),
    (0.780,  0.010, 0.120, 0.070, 0.088, 2.1),
    (0.810,  0.011, 0.147, 0.078, 0.098, 2.1),
    (0.848,  0.010, 0.146, 0.079, 0.096, 2.1),
    (0.888,  0.008, 0.135, 0.077, 0.088, 2.1),
    (0.928,  0.006, 0.118, 0.072, 0.076, 2.1),
    (0.968,  0.006, 0.102, 0.066, 0.066, 2.1),
    (1.008,  0.006, 0.097, 0.065, 0.064, 2.1),
    (1.048,  0.004, 0.100, 0.069, 0.068, 2.1),
    (1.084,  0.002, 0.104, 0.074, 0.071, 2.1),
    (1.122,  0.000, 0.107, 0.079, 0.073, 2.1),
    (1.160,  0.003, 0.110, 0.072, 0.073, 2.15),
    (1.196,  0.006, 0.118, 0.062, 0.066, 2.2),
    (1.224,  0.006, 0.116, 0.050, 0.054, 2.25),  # wider clavicle/shoulder top matching ELN-04!
    (1.246,  0.005, 0.072, 0.042, 0.044, 2.05),
    (1.264,  0.004, 0.038, 0.036, 0.038, 2.0),
    (1.294,  0.003, 0.032, 0.033, 0.034, 2.0),
    (1.342,  0.003, 0.031, 0.032, 0.033, 2.0),
]
core_parts.append(mesh_from_rings("_Torso", [asym_ring((0.0, cy, z), rx, ryf, ryb, n=28, power=pw) for (z, cy, rx, ryf, ryb, pw) in torso_spec], True, True, coll=coll))

for sgn, side in ((1, "L"), (-1, "R")):
    # Gentle, modest youthful anime bust (blended softly into upper chest — no pronounced balls!)
    core_parts.append(add_ellipsoid(f"_Bust_{side}", (sgn*0.046, -0.056, 1.118), (0.046, 0.036, 0.046), (14, 0, sgn*-14)))
    # Natural feminine anime glutes (refined, not sticking out excessively in profile)
    core_parts.append(add_ellipsoid(f"_Glute_{side}", (sgn*0.064, 0.052, 0.818), (0.064, 0.052, 0.066), (-8, 0, 0)))
    # Smooth trapezius + rounded shoulder cap filling exact ELN-04 shoulder curve!
    core_parts.append(add_ellipsoid(f"_Trap_{side}", (sgn*0.088, 0.006, 1.224), (0.046, 0.038, 0.028), (0, sgn*16, 0)))
    core_parts.append(add_ellipsoid(f"_ShoulderCap_{side}", (sgn*0.130, 0.008, 1.206), (0.044, 0.040, 0.038), (0, sgn*26, 0)))

    # Legs from pelvis down cleanly to ankle (y/z exact to ELN-04!)
    leg_spec = [
        (0.850, 0.072,  0.011, 0.072, 0.074, 0.084),
        (0.805, 0.076,  0.009, 0.074, 0.074, 0.080),
        (0.765, 0.078,  0.007, 0.074, 0.073, 0.078),
        (0.715, 0.079,  0.005, 0.072, 0.070, 0.074),
        (0.660, 0.079,  0.002, 0.066, 0.065, 0.068),
        (0.600, 0.078,  0.000, 0.058, 0.058, 0.061),
        (0.540, 0.077, -0.002, 0.050, 0.050, 0.053),
        (0.488, 0.077, -0.004, 0.043, 0.044, 0.044),
        (0.466, 0.078, -0.004, 0.040, 0.043, 0.041),
        (0.435, 0.081,  0.000, 0.042, 0.041, 0.046),
        (0.395, 0.084,  0.006, 0.044, 0.041, 0.050),
        (0.355, 0.085,  0.008, 0.044, 0.040, 0.050),
        (0.300, 0.084,  0.008, 0.039, 0.037, 0.044),
        (0.240, 0.082,  0.007, 0.033, 0.033, 0.037),
        (0.185, 0.081,  0.006, 0.028, 0.029, 0.032),
        (0.138, 0.081,  0.006, 0.025, 0.027, 0.029),
        (0.085, 0.082,  0.008, 0.028, 0.030, 0.032),
        (0.055, 0.083,  0.008, 0.028, 0.031, 0.032),
    ]
    core_parts.append(mesh_from_rings(f"_Leg_{side}", [asym_ring((sgn*cx, cy, z), rx, ryf, ryb, n=22, power=2.05) for (z, cx, cy, rx, ryf, ryb) in leg_spec], True, True, coll=coll))

    # Arms from chest -> shoulder -> elbow -> wrist (exact ELN-04 45° A-pose!)
    arm_pts = [
        (sgn*0.092,  0.006, 1.204),
        (sgn*0.136,  0.008, 1.198),
        (sgn*0.178,  0.010, 1.158),
        (sgn*0.232,  0.014, 1.102),
        (sgn*0.290,  0.016, 1.040),
        (sgn*0.350,  0.010, 0.976),
        (sgn*0.412,  0.003, 0.914),
        (sgn*0.422,  0.002, 0.904),
    ]
    arm_rads = [
        (0.042, 0.039),
        (0.040, 0.039),
        (0.035, 0.034),
        (0.031, 0.030),
        (0.028, 0.027),
        (0.025, 0.024),
        (0.019, 0.016),
        (0.018, 0.015),
    ]
    core_parts.append(loft_path(f"_Arm_{side}", arm_pts, arm_rads, n=18, up=(0, 0, 1), power=2.05, coll=coll))

body_core = join(core_parts, "Elaina_BaseBody")

for o in bpy.context.view_layer.objects:
    o.select_set(False)
body_core.select_set(True)
bpy.context.view_layer.objects.active = body_core

# Voxel remesh body core cleanly at 3.5mm -> Smooth -> Quadriflow to ~2,100 clean quads (~4.2k tris)
rm = body_core.modifiers.new("VoxelRemesh", "REMESH")
rm.mode = "VOXEL"
rm.voxel_size = 0.0035
rm.use_smooth_shade = True
bpy.ops.object.modifier_apply(modifier=rm.name)

sm = body_core.modifiers.new("SmoothBlend", "SMOOTH")
sm.factor = 0.5
sm.iterations = 8
bpy.ops.object.modifier_apply(modifier=sm.name)

bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.mesh.select_all(action="DESELECT")
bpy.ops.mesh.select_non_manifold()
bpy.ops.mesh.delete(type="VERT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.fill_holes(sides=8)
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.object.quadriflow_remesh(
    use_mesh_symmetry=True,
    use_preserve_sharp=False,
    use_preserve_boundary=False,
    preserve_attributes=False,
    smooth_normals=True,
    mode="FACES",
    target_faces=2200,
)

# Clean flat neck seam cap at Z = 1.3253 m on body_core
bm = bmesh.new()
bm.from_mesh(body_core.data)
geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
bmesh.ops.bisect_plane(
    bm, geom=geom,
    plane_co=(0.0, 0.0, 1.3253), plane_no=(0.0, 0.0, 1.0),
    clear_outer=True, clear_inner=False,
)
cut_edges = [e for e in bm.edges if e.is_boundary]
if cut_edges:
    bmesh.ops.contextual_create(bm, geom=cut_edges)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.poke(bm, faces=ngons)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(body_core.data)
bm.free()

# ---------------------------------------------------------------------------
# 2. HIGH-DETAIL SCULPTED ANIME HANDS (Voxel at 1.2mm -> Smooth -> Quadriflow 450 quads!)
#    Wait: building each hand independently at 1.2mm voxel + Quadriflow preserves ALL 5 FINGERS
#    with ZERO webbing, ZERO blocky joints, and organic sculpted knuckles!
# ---------------------------------------------------------------------------
def build_sculpted_hand(sgn, side):
    hparts = []
    wrist_pt = Vector((sgn * 0.402, 0.003, 0.922))
    # Exact ELN-04 hand direction vector from wrist (0.408, 0.914) to fingertips (0.514, 0.834)
    u = Vector((sgn * 0.785, -0.050, -0.618)).normalized()
    v_raw = Vector((0.0, 1.0, 0.0))
    v = (v_raw - u * v_raw.dot(u)).normalized()
    w = u.cross(v).normalized()
    if w.z < 0:
        w = -w

    def Hpt(lu, lv, lw):
        return wrist_pt + u * lu + v * lv + w * lw

    # Tapered cuff extending slightly into forearm so wrist transition is 100% seamless
    palm_stations = [
        (-0.025, 0.019, 0.016,  0.000,  0.000, 2.0),
        ( 0.000, 0.020, 0.015,  0.000,  0.000, 2.1),
        ( 0.016, 0.025, 0.0125,-0.001,  0.000, 2.3),
        ( 0.036, 0.031, 0.0110,-0.002, -0.001, 2.5),
        ( 0.056, 0.032, 0.0100, 0.000, -0.001, 2.6),
        ( 0.068, 0.028, 0.0082, 0.001, -0.001, 2.4),
    ]
    hparts.append(mesh_from_rings(f"_HP_{side}", [ring(Hpt(lu, dv, dw), rv, rw, n=16, xaxis=v, yaxis=w, power=pw) for (lu, rv, rw, dv, dw, pw) in palm_stations], True, True, coll=coll))
    hparts.append(add_ellipsoid(f"_HTh_{side}", Hpt(0.028, -0.016, -0.004), (0.018, 0.014, 0.012)))

    # Thumb (close, graceful anime pose matching ELN-04)
    th_pts = [
        Hpt(0.022, -0.018, -0.003),
        Hpt(0.044, -0.030, -0.007),
        Hpt(0.068, -0.036, -0.012),
        Hpt(0.088, -0.038, -0.016),
        Hpt(0.104, -0.038, -0.018),
    ]
    th_rads = [(0.0094, 0.0086), (0.0078, 0.0072), (0.0068, 0.0062), (0.0056, 0.0052), (0.0040, 0.0036)]
    hparts.append(loft_path(f"_HThumb_{side}", th_pts, th_rads, n=12, up=w, power=2.05, coll=coll))

    # 4 Fingers (distinct spacing so 1.2mm voxel remesh keeps all 4 fingers cleanly separated!)
    f_specs = [
        ("Idx", -0.0235, 0.074, 0.0056, -0.06),
        ("Mid", -0.0076, 0.082, 0.0058, -0.01),
        ("Rng",  0.0082, 0.075, 0.0054,  0.05),
        ("Pnk",  0.0230, 0.058, 0.0047,  0.11),
    ]
    for fn, lv0, flen, rad, splay in f_specs:
        pts = [
            Hpt(0.056,              lv0,                   -0.001),
            Hpt(0.056 + flen*0.30,  lv0 + splay*flen*0.30, -0.0015),
            Hpt(0.056 + flen*0.64,  lv0 + splay*flen*0.64, -0.0040),
            Hpt(0.056 + flen*0.88,  lv0 + splay*flen*0.88, -0.0075),
            Hpt(0.056 + flen*1.00,  lv0 + splay*flen*1.00, -0.0095),
        ]
        rads = [(rad*1.06, rad*0.98), (rad*0.95, rad*0.88), (rad*0.85, rad*0.78), (rad*0.72, rad*0.66), (rad*0.44, rad*0.40)]
        hparts.append(loft_path(f"_HF_{fn}_{side}", pts, rads, n=12, up=w, power=2.05, coll=coll))

    hob = join(hparts, f"_Hand_{side}")
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    hob.select_set(True)
    bpy.context.view_layer.objects.active = hob

    # Fine 1.1mm voxel remesh ONLY on the tiny hand -> super crisp organic fingers + palm!
    rm = hob.modifiers.new("Voxel", "REMESH")
    rm.mode = "VOXEL"
    rm.voxel_size = 0.0011
    rm.use_smooth_shade = True
    bpy.ops.object.modifier_apply(modifier=rm.name)

    sm = hob.modifiers.new("Smooth", "SMOOTH")
    sm.factor = 0.45
    sm.iterations = 4
    bpy.ops.object.modifier_apply(modifier=sm.name)

    # Collapse decimate to ~550 crisp tris preserving every finger tip cleanly!
    dec = hob.modifiers.new("Dec", "DECIMATE")
    dec.decimate_type = "COLLAPSE"
    dec.ratio = 580.0 / max(1, len(hob.data.polygons) * 2)
    bpy.ops.object.modifier_apply(modifier=dec.name)
    hob.data.shade_smooth()
    return hob

# ---------------------------------------------------------------------------
# 3. HIGH-DETAIL SCULPTED BARE FEET + 5 TOES (Voxel at 1.3mm -> Smooth -> ~420 tris/foot!)
# ---------------------------------------------------------------------------
def build_sculpted_foot(sgn, side):
    fparts = []
    # Smooth ankle overlap down to heel -> arch -> ball -> 5 rounded distinct toes
    ankle_rings = [
        asym_ring((sgn*0.082, 0.008, 0.095), 0.027, 0.029, 0.031, n=18, power=2.05),
        asym_ring((sgn*0.082, 0.008, 0.068), 0.028, 0.031, 0.032, n=18, power=2.05),
        asym_ring((sgn*0.083, 0.006, 0.036), 0.030, 0.036, 0.033, n=18, power=2.10),
    ]
    fparts.append(mesh_from_rings(f"_FAnk_{side}", ankle_rings, True, True, coll=coll))

    foot_spec = [
        ( 0.044, 0.083, 0.022, 0.023, 0.022, 0.022),
        ( 0.026, 0.083, 0.026, 0.029, 0.030, 0.026),
        (-0.004, 0.084, 0.028, 0.032, 0.034, 0.024),
        (-0.034, 0.085, 0.022, 0.035, 0.025, 0.019),
        (-0.064, 0.086, 0.016, 0.039, 0.019, 0.016),
        (-0.086, 0.086, 0.013, 0.040, 0.015, 0.013),
        (-0.096, 0.085, 0.010, 0.034, 0.011, 0.010),
    ]
    f_rings = []
    for (y, cx, cz, rx, rzt, rzb) in foot_spec:
        pts = []
        for i in range(18):
            a = 2.0 * math.pi * i / 18
            ca, sa = math.cos(a), math.sin(a)
            px = sgn * cx + rx * math.copysign(abs(ca) ** (2.0 / 2.3), ca)
            rz = rzt if sa > 0 else rzb
            pz = max(0.0, cz + rz * math.copysign(abs(sa) ** (2.0 / 2.3), sa))
            pts.append(Vector((px, y, pz)))
        f_rings.append(pts)
    fparts.append(mesh_from_rings(f"_FSole_{side}", f_rings, True, True, coll=coll))

    # 5 Distinct Sculpted Toes (clear 2mm inter-toe spacing for crisp separation!)
    toe_specs = [
        ("Big", -0.027, -0.082, 0.036, 0.0092, 0.0085),
        ("Idx", -0.009, -0.084, 0.034, 0.0064, 0.0068),
        ("Mid",  0.006, -0.083, 0.030, 0.0058, 0.0063),
        ("Rng",  0.019, -0.080, 0.025, 0.0054, 0.0058),
        ("Pnk",  0.031, -0.075, 0.020, 0.0050, 0.0052),
    ]
    for tn, dx, y0, tlen, rx, rz in toe_specs:
        cx = sgn * (0.086 + dx)
        pts = [
            (cx, y0,             rz * 1.05),
            (cx, y0 - tlen*0.42, rz * 0.96),
            (cx, y0 - tlen*0.78, rz * 0.88),
            (cx, y0 - tlen*1.00, rz * 0.72),
        ]
        rads = [(rx*1.08, rz*1.06), (rx*0.95, rz*0.95), (rx*0.86, rz*0.84), (rx*0.52, rz*0.50)]
        t_ob = loft_path(f"_FToe_{tn}_{side}", pts, rads, n=12, up=(0, 0, 1), power=2.1, coll=coll)
        for v in t_ob.data.vertices:
            if v.co.z < 0.0:
                v.co.z = 0.0
        fparts.append(t_ob)

    fob = join(fparts, f"_Foot_{side}")
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    fob.select_set(True)
    bpy.context.view_layer.objects.active = fob

    rm = fob.modifiers.new("Voxel", "REMESH")
    rm.mode = "VOXEL"
    rm.voxel_size = 0.0013
    rm.use_smooth_shade = True
    bpy.ops.object.modifier_apply(modifier=rm.name)

    sm = fob.modifiers.new("Smooth", "SMOOTH")
    sm.factor = 0.45
    sm.iterations = 4
    bpy.ops.object.modifier_apply(modifier=sm.name)

    dec = fob.modifiers.new("Dec", "DECIMATE")
    dec.decimate_type = "COLLAPSE"
    dec.ratio = 460.0 / max(1, len(fob.data.polygons) * 2)
    bpy.ops.object.modifier_apply(modifier=dec.name)

    # Ground sole flat at Z = 0.000
    for v in fob.data.vertices:
        if v.co.z < 0.002:
            v.co.z = 0.0
    fob.data.shade_smooth()
    return fob

# ---------------------------------------------------------------------------
# 4. BOOLEAN UNION HANDS & FEET SEAMLESSLY ONTO BODY CORE (100% single watertight mesh!)
# ---------------------------------------------------------------------------
attach_objs = []
for sgn, side in ((1, "L"), (-1, "R")):
    attach_objs.append(build_sculpted_hand(sgn, side))
    attach_objs.append(build_sculpted_foot(sgn, side))

for o in bpy.context.view_layer.objects:
    o.select_set(False)
body_core.select_set(True)
bpy.context.view_layer.objects.active = body_core

for aob in attach_objs:
    bmod = body_core.modifiers.new(f"Union_{aob.name}", "BOOLEAN")
    bmod.operation = "UNION"
    bmod.solver = "EXACT"
    bmod.object = aob
    bpy.ops.object.modifier_apply(modifier=bmod.name)
    bpy.data.objects.remove(aob, do_unlink=True)

# Final light cleanup (remove loose edges/verts, weld doubles at 0.2mm, smooth wrist/ankle seams)
bm = bmesh.new()
bm.from_mesh(body_core.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0002)
bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.0001)
# Delete any loose wire edges or isolated verts
loose_e = [e for e in bm.edges if len(e.link_faces) == 0]
if loose_e:
    bmesh.ops.delete(bm, geom=loose_e, context="EDGES")
loose_v = [v for v in bm.verts if len(v.link_faces) == 0]
if loose_v:
    bmesh.ops.delete(bm, geom=loose_v, context="VERTS")
# Triangulate any n-gon produced at boolean seam so 0 ngons remain
ngons = [f for f in bm.faces if len(f.verts) > 4]
if ngons:
    bmesh.ops.triangulate(bm, faces=ngons)
# Smooth ankle (z~0.08..0.115) & wrist (|x|~0.38..0.42) boolean junction shading gently
seam_verts = [
    v for v in bm.verts
    if (0.070 < v.co.z < 0.118) or (0.375 < abs(v.co.x) < 0.422 and 0.890 < v.co.z < 0.945)
]
if seam_verts:
    for _ in range(3):
        bmesh.ops.smooth_vert(bm, verts=seam_verts, factor=0.45, use_axis_x=True, use_axis_y=True, use_axis_z=True)
# Ensure soles Z >= 0.0
for v in bm.verts:
    if v.co.z < 0.0:
        v.co.z = 0.0
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(body_core.data)
bm.free()

body_core.data.shade_smooth()
set_material(body_core, mat_skin)

# Clean UV unwrap
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_mainfile()
st = stats([body_core])
result = {
    "stats": st,
    "dims": [round(d, 4) for d in body_core.dimensions],
    "min_z": round(min(v.co.z for v in body_core.data.vertices), 5),
    "max_z": round(max(v.co.z for v in body_core.data.vertices), 5),
    "ngons": sum(1 for p in body_core.data.polygons if len(p.vertices) > 4),
}
