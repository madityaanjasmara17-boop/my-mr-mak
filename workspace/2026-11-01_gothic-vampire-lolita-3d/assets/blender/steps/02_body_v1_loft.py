"""Phase 2: Seamless Sculpted Anime Female Base Body (Body_Base).
Combines a dense 60x80 anatomical Torso+Neck+Pelvis mesh (with smooth teardrop breasts, cleavage,
underbust, collarbones, hourglass waist, navel, curvy hips, rounded glutes, and V-tapered groin)
with anatomical Legs+Feet and Arms+Hands, fused via OpenVDB Voxel Remesh + Laplacian Smoothing.
"""
import bpy, bmesh, math
from mathutils import Vector

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

body_coll = collection("BODY")
for o in list(body_coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

parts = []

# 1. DENSE ANATOMICAL TORSO + NECK + PELVIS LOFT (z = 0.742..1.315 m, 56 Z-rings x 80 angular segments)
# Smooth C1/C2 key slices: (z, yc, rx, ry_front, ry_back, power)
torso_keys = [
    (0.742,  0.008, 0.010, 0.026, 0.032, 1.85),  # Rounded V-tip of groin / perineum
    (0.762,  0.007, 0.032, 0.050, 0.064, 1.95),  # Pubic arch / lower glute fold
    (0.790,  0.006, 0.088, 0.064, 0.080, 2.08),  # Lower pelvis
    (0.822,  0.006, 0.108, 0.070, 0.084, 2.14),  # Mid pelvis / glute fullness
    (0.855,  0.005, 0.114, 0.072, 0.080, 2.16),  # Fullest feminine hip curve
    (0.890,  0.004, 0.108, 0.069, 0.072, 2.15),  # Iliac crest / lower belly
    (0.930,  0.004, 0.092, 0.063, 0.064, 2.12),  # Navel level
    (0.962,  0.004, 0.080, 0.057, 0.059, 2.10),  # Mid-abdomen taper
    (0.992,  0.004, 0.074, 0.054, 0.056, 2.08),  # Cinched hourglass waist
    (1.028,  0.003, 0.081, 0.058, 0.060, 2.12),  # Lower ribcage expansion
    (1.065,  0.002, 0.091, 0.063, 0.065, 2.15),  # Underbust thorax
    (1.105,  0.002, 0.098, 0.066, 0.068, 2.18),  # Mid-chest thorax
    (1.148,  0.002, 0.105, 0.063, 0.065, 2.18),  # Upper chest / axilla
    (1.178,  0.003, 0.112, 0.052, 0.055, 2.12),  # Shoulder / clavicle deck
    (1.196,  0.004, 0.082, 0.043, 0.045, 2.05),  # Smooth trapezius slope
    (1.214,  0.005, 0.044, 0.036, 0.037, 2.02),  # Neck base
    (1.245,  0.005, 0.032, 0.031, 0.032, 2.00),  # Lower neck
    (1.280,  0.004, 0.030, 0.030, 0.030, 2.00),  # Upper neck
    (1.315,  0.004, 0.030, 0.030, 0.030, 2.00),  # Neck top
]

def interp_torso(z):
    for i in range(len(torso_keys) - 1):
        z0, yc0, rx0, rf0, rb0, pw0 = torso_keys[i]
        z1, yc1, rx1, rf1, rb1, pw1 = torso_keys[i + 1]
        if z0 <= z <= z1:
            t = (z - z0) / (z1 - z0)
            return (
                yc0 + (yc1 - yc0) * t,
                rx0 + (rx1 - rx0) * t,
                rf0 + (rf1 - rf0) * t,
                rb0 + (rb1 - rb0) * t,
                pw0 + (pw1 - pw0) * t,
            )
    return torso_keys[-1][1:]

N_tz = 56
N_ta = 80
tz_vals = [0.742 + (1.315 - 0.742) * (i / (N_tz - 1)) for i in range(N_tz)]
t_rings = []
for z in tz_vals:
    yc, rx, ry_f, ry_b, pw = interp_torso(z)
    pts = []
    for i in range(N_ta):
        a = 2 * math.pi * i / N_ta
        ca, sa = math.cos(a), math.sin(a)
        ry = ry_f if sa < 0 else ry_b
        x = rx * math.copysign(abs(ca) ** (2.0 / pw), ca)
        y = yc + ry * math.copysign(abs(sa) ** (2.0 / pw), sa)

        # --- ORGANIC TEARDROP ANIME BREAST SCULPTING ON TORSO (sa < 0, z = 1.050..1.175 m) ---
        if sa < 0 and 1.045 <= z <= 1.180:
            # Smooth vertical teardrop envelope: gentle upper slope (1.102..1.175), rounded lower cup (1.052..1.102)
            if z >= 1.096:
                uz = max(0.0, min(1.0, (1.175 - z) / (1.175 - 1.096)))
                wz = math.sin(uz * (math.pi / 2.0)) ** 1.75
            else:
                uz = max(0.0, min(1.0, (z - 1.052) / (1.096 - 1.052)))
                wz = math.sin(uz * (math.pi / 2.0)) ** 1.15

            # Left & Right breast domes centered at x = ±0.044 m, separated by a natural cleavage valley at x = 0
            for bs in (-1.0, 1.0):
                ux = max(0.0, 1.0 - abs(x - bs * 0.044) / 0.052)
                wx = math.sin(ux * (math.pi / 2.0)) ** 1.65
                dome = wx * wz * (-sa)
                y -= 0.038 * dome
                x += bs * 0.007 * dome
                # Slight natural teardrop gravity hang near apex
                z -= 0.005 * dome

        # --- ORGANIC ROUNDED GLUTES (BUTTOCKS) SCULPTING ON TORSO (sa > 0, z = 0.748..0.875 m) ---
        if sa > 0 and 0.748 <= z <= 0.875:
            uz_g = max(0.0, min(1.0, (z - 0.748) / (0.875 - 0.748)))
            wz_g = math.sin(uz_g * math.pi) ** 1.25
            for bs in (-1.0, 1.0):
                ux_g = max(0.0, 1.0 - abs(x - bs * 0.050) / 0.056)
                wx_g = math.sin(ux_g * (math.pi / 2.0)) ** 1.5
                gdome = wx_g * wz_g * sa
                y += 0.022 * gdome
                x += bs * 0.004 * gdome

        pts.append(Vector((x, y, z)))
    t_rings.append(pts)

torso = mesh_from_rings("_torso", t_rings, cap_start=True, cap_end=True, coll=body_coll)
parts.append(torso)

# 2. LEFT & RIGHT LEGS + FEET LOFTS (z = 0.064..0.835 m)
leg_profile = [
    # (z, xc, yc, rx, ry_front, ry_back, power)
    (0.835, 0.056,  0.006, 0.052, 0.058, 0.064, 2.05),
    (0.795, 0.060,  0.005, 0.056, 0.062, 0.068, 2.08),
    (0.750, 0.063,  0.004, 0.058, 0.063, 0.066, 2.08),
    (0.685, 0.069,  0.002, 0.056, 0.060, 0.061, 2.06),
    (0.615, 0.075,  0.001, 0.052, 0.055, 0.055, 2.05),
    (0.550, 0.078,  0.000, 0.045, 0.047, 0.046, 2.08),
    (0.502, 0.079, -0.002, 0.042, 0.045, 0.042, 2.15),
    (0.460, 0.085,  0.002, 0.042, 0.042, 0.043, 2.08),
    (0.410, 0.094,  0.006, 0.047, 0.044, 0.050, 2.06),
    (0.355, 0.099,  0.008, 0.046, 0.043, 0.050, 2.06),
    (0.290, 0.100,  0.007, 0.041, 0.039, 0.043, 2.05),
    (0.225, 0.098,  0.006, 0.035, 0.035, 0.037, 2.05),
    (0.145, 0.096,  0.006, 0.031, 0.032, 0.034, 2.10),
    (0.095, 0.096, -0.010, 0.033, 0.048, 0.042, 2.15),
    (0.066, 0.096, -0.036, 0.036, 0.068, 0.068, 2.25),
]

for side, s in (("L", 1.0), ("R", -1.0)):
    l_rings = []
    N_l = 40
    for z, xc, yc, rx, ry_f, ry_b, pw in leg_profile:
        pts = []
        for i in range(N_l):
            a = 2 * math.pi * i / N_l
            ca, sa = math.cos(a), math.sin(a)
            ry = ry_f if sa < 0 else ry_b
            x = s * xc + rx * math.copysign(abs(ca) ** (2.0 / pw), ca)
            y = yc + ry * math.copysign(abs(sa) ** (2.0 / pw), sa)
            pts.append(Vector((x, y, z)))
        l_rings.append(pts)
    leg = mesh_from_rings(f"_leg_{side}", l_rings, cap_start=True, cap_end=True, coll=body_coll)
    parts.append(leg)

# 3. LEFT & RIGHT SHOULDERS, ARMS, FOREARMS, WRISTS, PALMS & 5 FINGERS
# Smoothly tapered at x = ±0.075..0.110 so the trapezius-to-shoulder line has zero step!
arm_profile = [
    # (ax, yc, zc, ry, rz, power)
    (0.075, 0.003, 1.168, 0.030, 0.028, 2.02),  # Tucked cleanly inside upper torso below trapezius slope
    (0.105, 0.004, 1.170, 0.035, 0.035, 2.04),  # Acromion / outer clavicle
    (0.140, 0.005, 1.168, 0.035, 0.036, 2.05),  # Rounded deltoid shoulder cap
    (0.190, 0.007, 1.158, 0.032, 0.032, 2.04),  # Deltoid insertion
    (0.255, 0.009, 1.151, 0.030, 0.031, 2.04),  # Mid bicep / tricep
    (0.325, 0.012, 1.145, 0.028, 0.028, 2.06),  # Distal upper arm
    (0.377, 0.013, 1.142, 0.027, 0.026, 2.10),  # Elbow joint
    (0.435, 0.011, 1.139, 0.028, 0.027, 2.06),  # Forearm muscles
    (0.515, 0.009, 1.136, 0.025, 0.023, 2.06),  # Mid forearm
    (0.585, 0.007, 1.133, 0.022, 0.018, 2.10),  # Distal forearm
    (0.628, 0.006, 1.132, 0.021, 0.015, 2.15),  # Wrist
    (0.665, 0.004, 1.131, 0.028, 0.014, 2.35),  # Mid palm
    (0.702, 0.004, 1.130, 0.029, 0.012, 2.40),  # Knuckle bridge
]

for side, s in (("L", 1.0), ("R", -1.0)):
    a_rings = []
    for ax, yc, zc, ry, rz, pw in arm_profile:
        pts = ring((s * ax, yc, zc), ry, rz, n=32, xaxis=(0, 1, 0), yaxis=(0, 0, 1), power=pw)
        a_rings.append(pts if s > 0 else pts[::-1])
    arm_ob = mesh_from_rings(f"_arm_{side}", a_rings, cap_start=True, cap_end=True, coll=body_coll)
    parts.append(arm_ob)

    finger_specs = [
        ("thumb",  [(s*0.648, -0.010, 1.126), (s*0.668, -0.020, 1.118), (s*0.690, -0.029, 1.108), (s*0.708, -0.035, 1.100)],
                   [(0.012, 0.011), (0.010, 0.009), (0.0085, 0.008), (0.0065, 0.006)]),
        ("index",  [(s*0.696, -0.017, 1.131), (s*0.722, -0.017, 1.130), (s*0.744, -0.017, 1.128), (s*0.762, -0.017, 1.127)],
                   [(0.0085, 0.008), (0.0075, 0.007), (0.0068, 0.0065), (0.0055, 0.005)]),
        ("middle", [(s*0.698, -0.004, 1.132), (s*0.726, -0.004, 1.130), (s*0.750, -0.004, 1.128), (s*0.770, -0.004, 1.127)],
                   [(0.0088, 0.008), (0.0078, 0.007), (0.0070, 0.0065), (0.0055, 0.005)]),
        ("ring",   [(s*0.696,  0.008, 1.131), (s*0.722,  0.009, 1.129), (s*0.744,  0.009, 1.127), (s*0.762,  0.009, 1.126)],
                   [(0.0082, 0.0075), (0.0074, 0.0068), (0.0065, 0.006), (0.0052, 0.005)]),
        ("pinky",  [(s*0.692,  0.019, 1.129), (s*0.714,  0.020, 1.128), (s*0.732,  0.021, 1.126), (s*0.748,  0.021, 1.125)],
                   [(0.0075, 0.007), (0.0068, 0.0062), (0.0060, 0.0055), (0.0048, 0.0045)]),
    ]
    for fname, fpts, frads in finger_specs:
        f_ob = loft_path(f"_finger_{fname}_{side}", fpts, frads, n=14, up=(0, 0, 1), power=2.0, coll=body_coll)
        parts.append(f_ob)

# 4. JOIN ALL ANATOMICAL VOLUMES & FUSE VIA OPENVDB VOXEL REMESH
body = join(parts, "Body_Base")
rem = add_mod(body, "REMESH", "VoxelFuse", mode="VOXEL", voxel_size=0.0038, use_smooth_shade=True)
apply_all(body)

# 5. VOLUME-PRESERVING LAPLACIAN SMOOTH TO MELT ALL JOINT TRANSITIONS INTO SILKY ANIME SKIN
me = body.data
bm = bmesh.new()
bm.from_mesh(me)
for _ in range(5):
    bmesh.ops.smooth_laplacian_vert(bm, verts=bm.verts, lambda_factor=0.45,
                                    lambda_border=0.0, use_x=True, use_y=True,
                                    use_z=True, preserve_volume=True)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(me)
bm.free()

# 6. FINE ANATOMICAL DETAIL SCULPTING PASS (Collarbones, Neck Pit, Cleavage, Underbust, Navel, Spine, Kneecaps)
for v in me.vertices:
    p = v.co.copy()
    x, y, z = p.x, p.y, p.z
    ax = abs(x)

    # A. Collarbones (Clavicles) & Suprasternal Notch (Pit of Neck)
    if 1.170 <= z <= 1.215 and y < -0.010 and ax < 0.110:
        d_notch = math.sqrt((x / 0.014) ** 2 + ((z - 1.196) / 0.012) ** 2)
        if d_notch < 2.0:
            p.y += 0.006 * math.exp(-d_notch * d_notch)
        if 0.014 <= ax <= 0.100:
            z_clav = 1.192 - 0.006 * ((ax - 0.014) / 0.086)
            dz_c = z - z_clav
            w_clav = math.exp(-(dz_c / 0.0065) ** 2) * math.sin(math.pi * (ax - 0.014) / 0.086)
            p.y -= 0.0055 * w_clav

    # B. Abdomen Linea Alba & Navel (Belly Button) Indentation
    if 0.870 <= z <= 1.050 and y < -0.020 and ax < 0.065:
        if z > 0.945:
            w_la = math.exp(-(ax / 0.009) ** 2) * math.exp(-((z - 0.998) / 0.042) ** 2)
            p.y += 0.0030 * w_la
        d_navel = math.sqrt((x / 0.0060) ** 2 + ((z - 0.935) / 0.0085) ** 2)
        if d_navel < 2.2:
            p.y += 0.0075 * math.exp(-d_navel * d_navel * 1.2)

    # C. Back Spine Groove & Gluteal Cleft
    if 0.750 <= z <= 1.170 and y > 0.020 and ax < 0.050:
        if z > 0.855:
            w_sp = math.exp(-(ax / 0.013) ** 2) * math.exp(-((z - 1.020) / 0.115) ** 2)
            p.y -= 0.0055 * w_sp
        else:
            w_gc = math.exp(-(ax / 0.010) ** 2) * math.exp(-((z - 0.800) / 0.040) ** 2)
            p.y -= 0.010 * w_gc

    # D. Patella Kneecap Contour & Popliteal Hollow
    if 0.468 <= z <= 0.535 and ax < 0.135:
        d_kn = math.sqrt(((ax - 0.079) / 0.020) ** 2 + ((z - 0.502) / 0.022) ** 2)
        if d_kn < 2.0:
            if y < 0:
                p.y -= 0.0050 * math.exp(-d_kn * d_kn)
            else:
                p.y -= 0.0045 * math.exp(-d_kn * d_kn)

    v.co = p

me.shade_smooth()

skin_mat = bpy.data.materials.get("Mat_Skin") or toon_material("Mat_Skin", base=(0.992, 0.902, 0.886), shadow=(0.88, 0.72, 0.74), steps=(0.45,))
set_material(body, skin_mat)

bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {"status": "Phase 2 Teardrop-Sculpted Body_Base complete", "stats": stats([body])}
