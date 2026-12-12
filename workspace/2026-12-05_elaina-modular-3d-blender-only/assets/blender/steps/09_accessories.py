"""Step 09: P09_Accessories - Elaina's iconic wide-brimmed notched Witch Hat
(Accessory_WitchHat), hanging gold tip chain & medallion charm (Accessory_HatCharm),
and ornate metallic gold scroll-crescent Witch Brooch (Accessory_Brooch) (ELN-10 & ELN-02).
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
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "09_accessories")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

coll = collection("P09_Accessories")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

def stylized_pbr_material(name, base_srgb, shadow_srgb=None, roughness=0.58, metallic=0.0, toon_mix=0.20):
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

    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(hook.outputs[0], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.25 if metallic < 0.3 else 0.65

    if toon_mix > 0.0:
        diff = nt.nodes.new("ShaderNodeBsdfDiffuse")
        s2r = nt.nodes.new("ShaderNodeShaderToRGB"); nt.links.new(diff.outputs[0], s2r.inputs[0])
        bw = nt.nodes.new("ShaderNodeRGBToBW"); nt.links.new(s2r.outputs[0], bw.inputs[0])
        ramp = nt.nodes.new("ShaderNodeValToRGB"); ramp.color_ramp.interpolation = "EASE"
        ramp.color_ramp.elements[0].position = 0.24; ramp.color_ramp.elements[0].color = (0, 0, 0, 1)
        ramp.color_ramp.elements[1].position = 0.44; ramp.color_ramp.elements[1].color = (1, 1, 1, 1)
        nt.links.new(bw.outputs[0], ramp.inputs[0])
        cel = nt.nodes.new("ShaderNodeMix"); cel.data_type = "RGBA"
        nt.links.new(ramp.outputs[0], cel.inputs[0])
        cel.inputs[6].default_value = sh_lin
        nt.links.new(hook.outputs[0], cel.inputs[7])
        em = nt.nodes.new("ShaderNodeEmission"); em.inputs["Strength"].default_value = 0.94
        nt.links.new(cel.outputs[2], em.inputs["Color"])
        ms = nt.nodes.new("ShaderNodeMixShader"); ms.inputs[0].default_value = toon_mix
        nt.links.new(bsdf.outputs[0], ms.inputs[1]); nt.links.new(em.outputs[0], ms.inputs[2])
        nt.links.new(ms.outputs[0], out.inputs["Surface"])
    else:
        nt.links.new(bsdf.outputs[0], out.inputs["Surface"])

    mat.diffuse_color = (*base_srgb, 1.0)
    return mat

mat_charcoal  = bpy.data.materials["M_Elaina_Charcoal"]
mat_hat_under = stylized_pbr_material(
    "M_Elaina_HatUnderside",
    base_srgb=(0.665, 0.475, 0.618),    # soft pink-lavender hat underside (ELN-10 & ELN-02!)
    shadow_srgb=(0.455, 0.305, 0.435),
    roughness=0.62,
    toon_mix=0.22,
)
mat_hat_band  = stylized_pbr_material(
    "M_Elaina_HatBand",
    base_srgb=(0.862, 0.725, 0.835),    # pale pastel pink-lavender double crown ribbon (ELN-10!)
    shadow_srgb=(0.640, 0.505, 0.645),
    roughness=0.52,
    toon_mix=0.24,
)
mat_gold_met  = stylized_pbr_material(
    "M_Elaina_GoldMetal",
    base_srgb=(0.875, 0.725, 0.345),    # gleaming metallic Witch Gold for brooch & charm (#C4A052 brightened for PBR!)
    shadow_srgb=(0.560, 0.420, 0.160),
    roughness=0.24,
    metallic=0.86,
    toon_mix=0.08,
)

# ---------------------------------------------------------------------------
# 1. WIDE-BRIMMED NOTCHED WITCH HAT + DOUBLE CROWN BAND (V3: exact ELN-02/ELN-10!)
#    - Backward X-pitch (-15.5 deg) so the big pink-lavender underside & V-notch show clearly in front view!
#    - Crown base & pivot cleanly clear silver hair dome (ZERO hair poke-through!)
#    - Double pink crown ribbons ray-projected directly onto _HatCrown (ZERO dark cone poke-through!)
# ---------------------------------------------------------------------------
HAT_PIVOT = Vector((0.008, 0.018, 1.534))
HAT_ROT   = Euler((math.radians(-15.0), math.radians(11.5), math.radians(-3.0)), "XYZ").to_matrix().to_4x4()
HAT_XFORM = Matrix.Translation(HAT_PIVOT) @ HAT_ROT

def build_witch_hat():
    hat_parts = []

    N_BR = 64
    brim_rings = []
    r_fracs = [0.00, 0.20, 0.44, 0.68, 0.88, 1.00]
    r_in = 0.130
    r_out = 0.352

    for rf in r_fracs:
        pts = []
        for i in range(N_BR):
            a = 2.0 * math.pi * i / N_BR  # 0 = +X (viewer right), pi = -X (viewer left / notched!)
            ca, sa = math.cos(a), math.sin(a)
            rx_scale = 1.10 if ca < 0 else 1.04
            ry_scale = 0.88
            r_cur = r_in + (r_out - r_in) * rf

            # Crisp V-NOTCH cutout on front-viewer-left matching ELN-02 & ELN-10!
            notch_ang = math.radians(194.0)
            da = abs((a - notch_ang + math.pi) % (2.0 * math.pi) - math.pi)
            notch_w = math.radians(12.5)
            if da < notch_w and rf > 0.40:
                v_bite = (1.0 - da / notch_w) ** 1.0
                r_cur -= 0.102 * v_bite * ((rf - 0.40) / 0.60)

            px = r_cur * rx_scale * ca
            py = r_cur * ry_scale * sa

            # Graceful witch brim: gentle mid-arch curving softly down toward outer rim
            # With HAT_ROT rx = -15.5 deg, front view sees the big pink-lavender underside & crisp charcoal rim!
            pz = 0.014 * math.sin(math.pi * rf) - 0.068 * (rf ** 1.60)
            # Floppy upward arch on viewer-left (-X) so pink underside frames the face generously like ELN-02!
            pz += 0.036 * (rf ** 1.25) * max(0.0, -ca) * (0.45 + 0.55 * max(0.0, -sa))
            pz += 0.010 * (rf ** 1.4) * math.sin(2.0 * a + 0.25)
            pts.append(Vector((px, py, pz)))
        brim_rings.append(pts)

    brim = mesh_from_rings("_HatBrim", brim_rings, False, False, closed=True, coll=coll)
    # GUARANTEE normals point UPWARD (+Z) BEFORE Solidify so Slot 0 = Charcoal TOP & RIM, Slot 1 = Pink-Lavender UNDERSIDE!
    bm_chk = bmesh.new()
    bm_chk.from_mesh(brim.data)
    avg_nz = sum(f.normal.z for f in bm_chk.faces)
    if avg_nz < 0:
        bmesh.ops.reverse_faces(bm_chk, faces=bm_chk.faces)
        bm_chk.to_mesh(brim.data)
    bm_chk.free()

    brim.data.materials.clear()
    brim.data.materials.append(mat_charcoal)
    brim.data.materials.append(mat_hat_under)

    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    brim.select_set(True)
    bpy.context.view_layer.objects.active = brim
    sol = brim.modifiers.new("Sol", "SOLIDIFY")
    sol.thickness = 0.0065
    sol.offset = -1.0            # thickens downward (-Z): top faces keep Slot 0 (Charcoal), bottom gets Slot 1 (Pink-Lavender)!
    sol.use_rim = True
    sol.material_offset = 1      # underside = M_Elaina_HatUnderside!
    sol.material_offset_rim = 0  # crisp dark charcoal brim border just like ELN-10 & ELN-02!
    apply_all(brim)
    hat_parts.append(brim)

    # B) CROOKED POINTED WITCH CROWN (ELN-10 & ELN-02!)
    crown_spec = [
        ( 0.000,  0.000,  0.002, 0.136, 0.130),  # flush with brim top (0.002m): watertight & zero dark cylinder peeking underneath!
        ( 0.004,  0.002,  0.032, 0.128, 0.122),
        ( 0.012,  0.004,  0.068, 0.114, 0.108),
        ( 0.026,  0.006,  0.118, 0.092, 0.087),
        ( 0.048,  0.008,  0.172, 0.068, 0.064),
        ( 0.080,  0.010,  0.214, 0.048, 0.046),
        ( 0.122,  0.008,  0.222, 0.032, 0.030),
        ( 0.162,  0.004,  0.204, 0.020, 0.019),
        ( 0.200,  0.000,  0.218, 0.011, 0.011),
        ( 0.222, -0.002,  0.236, 0.003, 0.003),
    ]
    c_pts = [Vector((x, y, z)) for (x, y, z, _, _) in crown_spec]
    c_rings = []
    N_CR = 28
    for i, (x, y, z, rx, ry) in enumerate(crown_spec):
        t = (c_pts[min(len(c_pts) - 1, i + 1)] - c_pts[max(0, i - 1)]).normalized()
        ref_u = Vector((0, 1, 0))
        xa = ref_u.cross(t).normalized()
        ya = t.cross(xa).normalized()
        fold = (lambda a, ii=i: 0.0030 * math.sin(4.0 * a) if 3 <= ii <= 7 else 0.0)
        c_rings.append(ring(c_pts[i], rx, ry, n=N_CR, xaxis=xa, yaxis=ya, power=2.05, offset=fold))

    crown = mesh_from_rings("_HatCrown", c_rings, cap_start=True, cap_end=True, closed=True, coll=coll)
    set_material(crown, mat_charcoal)
    bpy.context.view_layer.update()
    hat_parts.append(crown)

    # C) DOUBLE-WRAPPED PALE PINK-LAVENDER CROWN RIBBON BAND
    #    Ray-cast directly onto _HatCrown so both bands hug the EXACT 3D cone surface with ZERO dark cone poke-through!
    def crown_center_at_z(z_q):
        for k in range(len(crown_spec) - 1):
            z0, z1 = crown_spec[k][2], crown_spec[k + 1][2]
            if z0 <= z_q <= z1 or k == len(crown_spec) - 2:
                f = max(0.0, min(1.0, (z_q - z0) / max(1e-5, z1 - z0)))
                cx = crown_spec[k][0] * (1.0 - f) + crown_spec[k + 1][0] * f
                cy = crown_spec[k][1] * (1.0 - f) + crown_spec[k + 1][1] * f
                rx = crown_spec[k][3] * (1.0 - f) + crown_spec[k + 1][3] * f
                ry = crown_spec[k][4] * (1.0 - f) + crown_spec[k + 1][4] * f
                return cx, cy, rx, ry
        return 0.0, 0.0, 0.12, 0.12

    band_specs = [
        ("_HatBand_Lower", 0.020, 0.032, -0.006, 0.016),
        ("_HatBand_Upper", 0.090, 0.064, -0.026, 0.015),
    ]
    for bname, zf, zb, ztilt, hh in band_specs:
        N_B = 40
        b_rings = []
        for s_h in (-hh, 0.0, hh):
            r_pts = []
            for i in range(N_B):
                a = 2.0 * math.pi * i / N_B
                ca, sa = math.cos(a), math.sin(a)
                z_c = 0.5 * (zf + zb) + 0.5 * (zb - zf) * sa + ztilt * ca + s_h
                cx, cy, rx_est, ry_est = crown_center_at_z(z_c)
                bulge = 0.0024 if abs(s_h) < 1e-4 else 0.0
                # Cast ray radially inward from outside cone toward exact crown axis at z_c!
                orig = Vector((cx + 0.35 * ca, cy + 0.35 * sa, z_c))
                rdir = Vector((-ca, -sa, 0.0))
                hit = ray_on(crown, orig, rdir)
                if hit:
                    hloc, hnor, _ = hit
                    out_dir = Vector((ca, sa, 0.0))
                    # Combine radial + surface normal offset so even steep cone slopes have >= 5mm proud clearance!
                    pt = hloc + out_dir * (0.0055 + bulge) + hnor.normalized() * 0.0015
                else:
                    pt = Vector((cx + (rx_est + 0.012 + bulge) * ca, cy + (ry_est + 0.012 + bulge) * sa, z_c))
                r_pts.append(pt)
            b_rings.append(r_pts)
        bob = mesh_from_rings(bname, b_rings, False, False, closed=True, coll=coll)
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        bob.select_set(True)
        bpy.context.view_layer.objects.active = bob
        sol = bob.modifiers.new("Sol", "SOLIDIFY")
        sol.thickness = 0.0045
        sol.offset = 1.0
        sol.use_rim = True
        apply_all(bob)
        set_material(bob, mat_hat_band)
        hat_parts.append(bob)

    hat = join(hat_parts, "Accessory_WitchHat")
    # Transform hat mesh directly into world tilted position on Elaina's head (clean applied transform = 1,1,1!)
    hat.data.transform(HAT_XFORM)

    bm = bmesh.new()
    bm.from_mesh(hat.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(hat.data)
    bm.free()
    hat.data.shade_smooth()

    # Return world position of the sharp hat tip for hanging the gold charm straight down along gravity (-Z)!
    tip_world = HAT_XFORM @ c_pts[-1]
    return hat, tip_world

# ---------------------------------------------------------------------------
# 2. HANGING GOLD CHAIN & OVAL MEDALLION CHARM (separate object Accessory_HatCharm -> Pendulum Bone!)
# ---------------------------------------------------------------------------
def build_hat_charm(tip_world):
    c_parts = []
    # Thin vertical gold cord/chain hanging straight down under gravity from hat tip (6.8cm long, ELN-10 & ELN-02!)
    chain_len = 0.066
    chain_pts = [
        tip_world + Vector((0, 0,  0.002)),
        tip_world + Vector((0, 0, -chain_len * 0.5)),
        tip_world + Vector((0, 0, -chain_len)),
    ]
    chain_ob = loft_path("_CharmChain", chain_pts, [(0.0014, 0.0014)] * 3, n=8, up=(0, 1, 0), coll=coll)
    c_parts.append(chain_ob)

    # Small gold bail ring connecting chain to medallion
    bail_c = tip_world + Vector((0, 0, -chain_len - 0.003))
    bm_r = bmesh.new()
    bmesh.ops.create_uvsphere(bm_r, u_segments=10, v_segments=6, radius=0.0032)
    for v in bm_r.verts:
        v.co += bail_c
    me_r = bpy.data.meshes.new("_CharmBail")
    bm_r.to_mesh(me_r); bm_r.free()
    ob_r = bpy.data.objects.new("_CharmBail", me_r); coll.objects.link(ob_r)
    c_parts.append(ob_r)

    # Sculpted gleaming gold oval medallion charm (3.4cm tall x 1.8cm wide matching ELN-02 & ELN-10!)
    med_c = tip_world + Vector((0, 0, -chain_len - 0.020))
    bm_m = bmesh.new()
    bmesh.ops.create_uvsphere(bm_m, u_segments=16, v_segments=10, radius=1.0)
    for v in bm_m.verts:
        w_sc = 0.0095 * (1.0 - 0.14 * v.co.z)
        v.co = Vector((v.co.x * w_sc, v.co.y * 0.0046, v.co.z * 0.0185)) + med_c
    me_m = bpy.data.meshes.new("_CharmMedallion")
    bm_m.to_mesh(me_m); bm_m.free()
    ob_m = bpy.data.objects.new("_CharmMedallion", me_m); coll.objects.link(ob_m)
    c_parts.append(ob_m)

    charm = join(c_parts, "Accessory_HatCharm")
    set_material(charm, mat_gold_met)
    charm.data.shade_smooth()
    return charm

# ---------------------------------------------------------------------------
# 3. ORNATE GOLD SCROLL-CRESCENT WITCH BROOCH (ELN-10 & ELN-02, pinned on Left Robe Chest!)
# ---------------------------------------------------------------------------
def build_witch_brooch():
    # Exact pin position on Elaina's left chest robe lapel (+X side, sitting clearly beside the gold-tied lock!)
    robe = bpy.data.objects.get("Robe_Witch")
    bx, bz = 0.078, 1.156
    hit = ray_on(robe, (bx, -0.45, bz), (0, 1, 0)) if robe else None
    if hit:
        loc, nor, _ = hit
        brooch_c = loc + nor * 0.0068
        # Align local brooch normal to robe chest surface normal!
        n_fwd = (-nor).normalized()
    else:
        brooch_c = Vector((bx, -0.120, bz))
        n_fwd = Vector((-0.25, 0.96, 0.08)).normalized()

    # Build local orthonormal frame on chest: ex = right-across chest, ez = up along chest, ey = into chest
    ez = Vector((0, 0, 1))
    ex = n_fwd.cross(ez).normalized()  # wait: (-Y) x (+Z) = (-X), so flip to point toward +X!
    if ex.x < 0:
        ex = -ex
    ez = ex.cross(n_fwd).normalized()
    if ez.z < 0:
        ez = -ez
    out_v = -n_fwd  # points OUTWARD toward viewer (-Y)!

    def Bpt(lx, lz, ly_out=0.0):
        return brooch_c + ex * lx + ez * lz + out_v * ly_out

    br_parts = []

    # A) Main ornate C-shaped Golden Crescent Scroll (open toward +X just like ELN-10 & ELN-02!)
    c_pts, c_rads = [], []
    N_CR = 22
    for i in range(N_CR):
        t = i / (N_CR - 1)
        # Sweep from upper-right tip (42 deg) CCW around top/left/bottom to lower-right tip (318 deg)!
        ang = math.radians(42.0 + 276.0 * t)
        rx = 0.0195
        rz = 0.0215
        lx = rx * math.cos(ang)
        lz = rz * math.sin(ang)
        c_pts.append(Bpt(lx, lz, 0.0022 * math.sin(math.pi * t)))
        # Thick gleaming center back of crescent (4.6mm) tapering to sharp stylized crescent horns (1.6mm)!
        r_th = 0.0018 + 0.0030 * (math.sin(math.pi * t) ** 0.7)
        c_rads.append((r_th, r_th * 0.74))
    br_parts.append(loft_path("_BroochCrescent", c_pts, c_rads, n=10, up=out_v, power=2.2, coll=coll))

    # B) Inner Curled Spiral Volute Scroll inside the C-crescent (ELN-10 signature center swirl!)
    sp_pts, sp_rads = [], []
    for i in range(14):
        t = i / 13.0
        ang = math.radians(145.0 - 255.0 * t)
        r = 0.0138 * (1.0 - 0.58 * t)
        lx = -0.002 + r * math.cos(ang)
        lz =  0.001 + r * math.sin(ang)
        sp_pts.append(Bpt(lx, lz, 0.0025))
        r_th = 0.0026 * (1.0 - 0.45 * t)
        sp_rads.append((r_th, r_th * 0.75))
    br_parts.append(loft_path("_BroochVolute", sp_pts, sp_rads, n=8, up=out_v, power=2.2, coll=coll))

    # C) Sculpted Ornamental Top & Bottom Pointed Finial Crests (ELN-10 fleur-de-lis tips!)
    for sign_z, tag in ((1.0, "Top"), (-1.0, "Bot")):
        fin_pts = [
            Bpt(-0.003, sign_z * 0.019, 0.0018),
            Bpt( 0.001, sign_z * 0.025, 0.0022),
            Bpt( 0.003, sign_z * 0.032, 0.0014),
        ]
        fin_rads = [(0.0038, 0.0024), (0.0026, 0.0018), (0.0007, 0.0006)]
        br_parts.append(loft_path(f"_BroochFinial_{tag}", fin_pts, fin_rads, n=8, up=out_v, power=2.0, coll=coll))

    brooch = join(br_parts, "Accessory_Brooch")
    bm = bmesh.new()
    bm.from_mesh(brooch.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(brooch.data)
    bm.free()
    brooch.data.shade_smooth()
    set_material(brooch, mat_gold_met)
    return brooch

hat, tip_world = build_witch_hat()
charm = build_hat_charm(tip_world)
brooch = build_witch_brooch()

# Hide Hair_Ahoge cleanly when full Witch Hat is worn (ELN-02 mode!) — still kept toggleable for ELN-03/05 no-hat mode!
ahoge = bpy.data.objects.get("Hair_Ahoge")
if ahoge:
    ahoge.hide_viewport = True
    ahoge.hide_render = True

for aob in (hat, charm, brooch):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    aob.select_set(True)
    bpy.context.view_layer.objects.active = aob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_mainfile()
result = {
    "stats": stats([hat, charm, brooch]),
    "hat_tip_world": [round(v, 4) for v in tip_world],
}
