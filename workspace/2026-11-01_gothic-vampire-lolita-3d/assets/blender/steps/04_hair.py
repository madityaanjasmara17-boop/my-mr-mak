"""Phase 4: Hair scalp cap, outer temple dome, arched bangs, cheek side-locks (with red inner strands), nape wisps, and separated wavy two-tone twintails."""
import bpy, bmesh, math
from mathutils import Vector

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

hair_coll = collection("HAIR")
for o in list(hair_coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

# 1. Hair Materials
def hair_main_pattern(N):
    x, y, z = N.coords("Object")
    black_col = (0.13, 0.10, 0.14, 1.0)
    crimson_col = (0.86, 0.06, 0.15, 1.0)
    bright_tip = (0.98, 0.14, 0.23, 1.0)
    ombre_fac = N.inside(z, edge=1.00, soft=0.15)
    tip_fac   = N.inside(z, edge=0.85, soft=0.10)
    red_grad  = N.mix(tip_fac, crimson_col, bright_tip)
    base_mix  = N.mix(ombre_fac, black_col, red_grad)
    dz = N.math("ABSOLUTE", N.math("SUBTRACT", z, 1.460))
    angel = N.inside(dz, edge=0.016, soft=0.012)
    return N.mix(N.math("MULTIPLY", angel, 0.26), base_mix, (0.50, 0.30, 0.40, 1.0))

mat_hair_main = toon_material("Mat_Hair_Main", base=(0.13, 0.10, 0.14), shadow=(0.07, 0.05, 0.08),
                              pattern=hair_main_pattern, steps=(0.35,))
mat_hair_red = toon_material("Mat_Hair_RedStreak", base=(0.88, 0.06, 0.16), shadow=(0.60, 0.03, 0.10),
                             steps=(0.32,))

def disable_hair_shadow(ob):
    if hasattr(ob, "visible_shadow"):
        ob.visible_shadow = False

def hair_clump(name, pts, w_max, thick_max, taper_profile=None, mat=mat_hair_main, n=12, up_vec=None):
    radii = []
    ups = []
    K = len(pts)
    for i, p in enumerate(pts):
        t = i / max(1, K - 1)
        if taper_profile:
            scale = taper_profile(t)
        else:
            if t < 0.30:
                scale = 0.50 + 0.50 * math.sin((t / 0.30) * (math.pi / 2))
            else:
                scale = max(0.04, math.cos(((t - 0.30) / 0.70) * (math.pi / 2)) ** 0.85)
        radii.append((w_max * scale, thick_max * scale))
        if up_vec is not None:
            ups.append(Vector(up_vec).normalized())
        else:
            center_ref = Vector((0.0, 0.015, p[2]))
            out_v = Vector((p[0] - center_ref.x, p[1] - center_ref.y, 0.0))
            if out_v.length < 1e-4:
                out_v = Vector((0, -1, 0))
            ups.append(out_v.normalized())
    ob = loft_path(name, pts, radii, n=n, up=ups, power=1.65, coll=hair_coll)
    subsurf(ob, levels=1, render=1)
    set_material(ob, mat)
    disable_hair_shadow(ob)
    return ob

# 2. Scalp Cap (Hair_Scalp) reaching crown z=1.552 m and wrapping smoothly behind the ears without a side ledge
scalp_slices = [
    (1.300,  0.042, 0.064, 0.052, 2.0, 0.0),
    (1.345,  0.032, 0.083, 0.068, 2.0, 0.0),
    (1.390,  0.020, 0.095, 0.086, 2.1, 0.05),
    (1.435,  0.012, 0.102, 0.104, 2.1, 0.08),
    (1.480,  0.014, 0.095, 0.100, 2.1, 0.05),
    (1.525,  0.015, 0.072, 0.078, 2.0, 0.03),
    (1.552,  0.016, 0.028, 0.032, 2.0, 0.00),
]
scalp_rings = [ring((0.0, yc, z), rx, ry, n=36, power=pw, front_flat=ff)
               for (z, yc, rx, ry, pw, ff) in scalp_slices]
scalp = mesh_from_rings("Hair_Scalp", scalp_rings, cap_start=True, cap_end=True, coll=hair_coll)
for v in scalp.data.vertices:
    # Smoothly recess front of scalp behind the forehead/face below z=1.435 so it never creates a blocky ledge
    if v.co.z < 1.435 and v.co.y < 0.010:
        t_z = max(0.0, min(1.0, (1.435 - v.co.z) / 0.135))
        min_y = -0.065 * (1.0 - t_z) + 0.018 * t_z
        if v.co.y < min_y:
            v.co.y = min_y
            v.co.x *= (1.0 - 0.12 * t_z)
    if v.co.z > 1.50 and abs(v.co.x) < 0.016:
        v.co.z -= 0.005 * (1.0 - abs(v.co.x) / 0.016)
subsurf(scalp, levels=2, render=2)
set_material(scalp, mat_hair_main)
disable_hair_shadow(scalp)

# 3. Front Bangs: Arched over the eyes (higher over eye centers z=1.368 so crimson eyes & brows show cleanly,
# longer V-lock between the eyes z=1.336, and sweeping down along the temples)
bang_specs = [
    ("Hair_Bang_Center",    0.000,  0.000,  0.000, 1.335, -0.089, -0.084, 0.016, 0.006),
    ("Hair_Bang_Inner_L",   0.007,  0.014,  0.011, 1.346, -0.088, -0.083, 0.017, 0.006),
    ("Hair_Bang_Inner_R",  -0.007, -0.014, -0.011, 1.346, -0.088, -0.083, 0.017, 0.006),
    ("Hair_Bang_Eye_L",     0.018,  0.034,  0.032, 1.368, -0.086, -0.082, 0.019, 0.006),
    ("Hair_Bang_Eye_R",    -0.018, -0.034, -0.032, 1.368, -0.086, -0.082, 0.019, 0.006),
    ("Hair_Bang_Mid_L",     0.028,  0.054,  0.052, 1.364, -0.081, -0.077, 0.020, 0.007),
    ("Hair_Bang_Mid_R",    -0.028, -0.054, -0.052, 1.364, -0.081, -0.077, 0.020, 0.007),
    ("Hair_Bang_Outer_L",   0.040,  0.074,  0.072, 1.338, -0.069, -0.064, 0.022, 0.007),
    ("Hair_Bang_Outer_R",  -0.040, -0.074, -0.072, 1.338, -0.069, -0.064, 0.022, 0.007),
    ("Hair_Bang_Temple_L",  0.052,  0.092,  0.088, 1.312, -0.048, -0.044, 0.022, 0.007),
    ("Hair_Bang_Temple_R", -0.052, -0.092, -0.088, 1.312, -0.048, -0.044, 0.022, 0.007),
]
for bname, xr, xm, xt, zt, ym, yt, bw, bt in bang_specs:
    pts = [
        (xr * 0.4,  0.005, 1.545),
        (xr,       -0.055, 1.505),
        (xm * 0.9,  ym + 0.006, 1.448),
        (xm,        ym,    (1.448 + zt) * 0.5),
        (xt,        yt,    zt),
    ]
    hair_clump(bname, pts, bw, bt)

# 4. Cheek-Framing Side Locks (Outer black + Inner crimson highlight locks)
for side, s in (("L", 1.0), ("R", -1.0)):
    pts_outer = [
        (s * 0.068, -0.018, 1.480),
        (s * 0.095, -0.032, 1.405),
        (s * 0.096, -0.036, 1.340),
        (s * 0.084, -0.035, 1.280),
        (s * 0.070, -0.032, 1.225),
    ]
    hair_clump(f"Hair_SideLock_Outer_{side}", pts_outer, 0.023, 0.008, mat=mat_hair_main)

    pts_red = [
        (s * 0.064, -0.025, 1.450),
        (s * 0.085, -0.040, 1.385),
        (s * 0.081, -0.042, 1.325),
        (s * 0.067, -0.040, 1.270),
        (s * 0.055, -0.036, 1.230),
    ]
    hair_clump(f"Hair_SideLock_Red_{side}", pts_red, 0.015, 0.006, mat=mat_hair_red)

    pts_ear = [
        (s * 0.078,  0.005, 1.460),
        (s * 0.104,  0.002, 1.385),
        (s * 0.102,  0.000, 1.315),
        (s * 0.088, -0.005, 1.250),
    ]
    hair_clump(f"Hair_SideWisp_{side}", pts_ear, 0.018, 0.007, mat=mat_hair_main)

# 5. Back Nape Wisps
for side, s in (("L", 1.0), ("R", -1.0)):
    pts_nape = [
        (s * 0.045, 0.078, 1.365),
        (s * 0.058, 0.072, 1.310),
        (s * 0.052, 0.062, 1.260),
        (s * 0.042, 0.055, 1.225),
    ]
    hair_clump(f"Hair_Nape_Red_{side}", pts_nape, 0.014, 0.006, mat=mat_hair_red)

# 6. Voluminous Wavy Twintails (Left +X and Right -X)
# Fitted to both Front/Back X-silhouette AND Side Y-profile (sweeping back to y = +0.16..+0.24 m!)
# Slender upper strands so upper twintails don't bulge out in blue, and separated S-curl lower tips!
for side, s in (("L", 1.0), ("R", -1.0)):
    # Each tuple: (idx, x_top, x_145, x_133, x_118, x_098, x_085, x_tip, y_mid, y_low, z_tip, wc, tc, is_red)
    strand_configs = [
        # Core twintail strands (sweeping back in +Y to match ref_side!)
        ( 1, 0.105, 0.130, 0.155, 0.190, 0.225, 0.235, 0.195, 0.115, 0.175, 0.735, 0.028, 0.014, False),
        ( 2, 0.114, 0.145, 0.172, 0.215, 0.265, 0.280, 0.235, 0.135, 0.210, 0.748, 0.028, 0.014, False),
        ( 3, 0.098, 0.118, 0.138, 0.165, 0.188, 0.195, 0.165, 0.100, 0.150, 0.740, 0.026, 0.013, False),
        # Outer strand (tucked at top x=0.158, flaring into wide S-curl at bottom x=0.325)
        ( 4, 0.120, 0.155, 0.184, 0.235, 0.298, 0.318, 0.270, 0.125, 0.195, 0.775, 0.024, 0.012, False),
        ( 5, 0.116, 0.148, 0.176, 0.225, 0.312, 0.335, 0.298, 0.145, 0.225, 0.825, 0.022, 0.011, False),
        # Inner strand near torso/waist
        ( 6, 0.094, 0.110, 0.124, 0.142, 0.158, 0.165, 0.145, 0.090, 0.135, 0.760, 0.024, 0.012, False),
        # Deep back-sweeping strands (gives the lush side-view volume y = +0.18..+0.25 m in ref_side!)
        ( 7, 0.108, 0.136, 0.162, 0.202, 0.245, 0.258, 0.215, 0.165, 0.245, 0.765, 0.028, 0.016, False),
        ( 8, 0.102, 0.126, 0.148, 0.180, 0.212, 0.225, 0.185, 0.150, 0.225, 0.810, 0.025, 0.014, False),
        # Crimson-red highlight streaks woven through the twintail
        ( 9, 0.110, 0.138, 0.165, 0.205, 0.248, 0.262, 0.220, 0.110, 0.170, 0.742, 0.018, 0.010, True),
        (10, 0.100, 0.122, 0.144, 0.175, 0.205, 0.215, 0.180, 0.130, 0.195, 0.730, 0.017, 0.010, True),
        (11, 0.118, 0.150, 0.178, 0.228, 0.285, 0.308, 0.285, 0.140, 0.215, 0.855, 0.018, 0.010, True),
        # Outer S-wave flared curls (matching wide lower curls in ref_front x=±0.35m and ref_side y=+0.28m!)
        (12, 0.118, 0.152, 0.182, 0.245, 0.338, 0.355, 0.315, 0.165, 0.265, 0.790, 0.024, 0.012, False),
        (13, 0.115, 0.146, 0.175, 0.235, 0.325, 0.348, 0.335, 0.180, 0.295, 0.840, 0.022, 0.011, True),
        (14, 0.106, 0.132, 0.158, 0.205, 0.268, 0.285, 0.245, 0.195, 0.310, 0.755, 0.026, 0.013, False),
    ]

    for idx, x0, x1, x2, x3, x4, x5, x6, ym, yl, zt, wc, tc, is_red in strand_configs:
        pts = [
            (s * (x0 - 0.016), 0.035,        1.504),
            (s * x0,           0.055,        1.480),
            (s * x1,           0.078,        1.440),
            (s * x2,           ym - 0.020,   1.330),
            (s * x3,           ym,           1.190),
            (s * x4,           yl - 0.015,   0.980),
            (s * x5,           yl,           0.845),
            (s * x6,           yl - 0.025,   zt),
        ]
        def twintail_taper(t):
            if t < 0.15:
                return 0.42 + 0.48 * math.sin((t / 0.15) * (math.pi / 2))
            elif t < 0.72:
                return 0.90 + 0.18 * math.sin((t - 0.15) / 0.57 * math.pi)
            else:
                u = (t - 0.72) / 0.28
                return max(0.05, (1.0 - u) ** 0.80)

        m_use = mat_hair_red if is_red else mat_hair_main
        hair_clump(f"Hair_Twintail_{side}_{idx}", pts, wc, tc, taper_profile=twintail_taper,
                   mat=m_use, n=12, up_vec=(0, -1, 0))

    # Feathery S-curved crimson lower curls flaring outward around the waist/skirt (matching ref_front & ref_back!)
    for cidx, (x_start, x_peak, x_tip, z_start, z_peak, z_tip, y_c, cw) in enumerate([
        (0.240, 0.365, 0.335, 1.040, 0.900, 0.790, 0.165, 0.022),
        (0.225, 0.355, 0.310, 0.980, 0.840, 0.735, 0.185, 0.022),
        (0.205, 0.325, 0.275, 0.940, 0.800, 0.705, 0.200, 0.020),
        (0.250, 0.378, 0.350, 1.060, 0.935, 0.845, 0.150, 0.018),
    ], start=1):
        c_pts = [
            (s * x_start,              y_c - 0.015, z_start),
            (s * (x_start + x_peak)*0.5, y_c,       (z_start + z_peak)*0.5),
            (s * x_peak,               y_c + 0.010, z_peak),
            (s * (x_peak + x_tip)*0.52, y_c,        (z_peak + z_tip)*0.5),
            (s * x_tip,                y_c - 0.010, z_tip),
        ]
        hair_clump(f"Hair_Twintail_Curl_{side}_{cidx}", c_pts, cw, 0.009, mat=mat_hair_red, n=10, up_vec=(0, -1, 0))

bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {"status": "Phase 4 Hair calibrated", "objects": len(hair_coll.objects)}
