"""Phase 2 (v2): Base body (Body_Base) as one smooth signed-distance field.

v1 (02_body_v1_loft.py) lofted rings with linear profiles, pushed the bust and
glutes out as bumps and voxel-fused separate tubes: the user saw a stick neck,
arms stuck into the torso without shoulders, pasted-on chest and flat glutes,
and horizontal creases from the linear profiles.

v2 builds every form as an SDF (sdfkit.py) and blends them with smooth-min, so
neck -> trapezius -> deltoid -> arm, torso -> bust, torso -> glutes and
pelvis -> thighs flow into each other. v2b (second user review): slimmer neck
and lower trapezius, and feet modelled as a profile along the foot (heel, arch,
instep, ball, toes with a big-toe split, ankle bones) instead of capsule blobs.

Re-running replaces the mesh of the existing Body_Base (keeps parent, outline
modifier and material slot) or creates it. DRY=True builds Body_Base_test.
"""
import bpy, math, time

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())
exec(open(f"{CARD}/assets/blender/steps/sdfkit.py").read())

VS = 0.002   # voxel size (m)

# ---------------------------------------------------------------- anatomy
# Torso (z axis): (z, xc, yc, rx, ry_front, ry_back, power)
TORSO = [
    (0.762, 0.0, 0.008, 0.060, 0.050, 0.050, 2.2),   # crotch
    (0.790, 0.0, 0.006, 0.104, 0.062, 0.064, 2.3),   # lower pelvis
    (0.825, 0.0, 0.005, 0.124, 0.065, 0.070, 2.4),   # hip (trochanter)
    (0.860, 0.0, 0.005, 0.124, 0.064, 0.068, 2.4),   # widest hip
    (0.900, 0.0, 0.004, 0.110, 0.059, 0.060, 2.25),  # iliac crest
    (0.940, 0.0, 0.004, 0.094, 0.055, 0.056, 2.15),  # navel
    (0.980, 0.0, 0.004, 0.083, 0.052, 0.054, 2.1),   # waist
    (1.015, 0.0, 0.003, 0.085, 0.055, 0.057, 2.1),   # lower ribs
    (1.055, 0.0, 0.002, 0.093, 0.060, 0.063, 2.15),  # underbust
    (1.095, 0.0, 0.002, 0.100, 0.063, 0.066, 2.2),   # mid chest
    (1.135, 0.0, 0.003, 0.106, 0.062, 0.066, 2.3),   # upper chest
    (1.165, 0.0, 0.004, 0.110, 0.057, 0.061, 2.4),   # shoulder deck
    (1.190, 0.0, 0.006, 0.096, 0.049, 0.054, 2.4),
    (1.210, 0.0, 0.007, 0.062, 0.041, 0.046, 2.2),
    (1.228, 0.0, 0.008, 0.040, 0.036, 0.040, 2.0),   # neck root
]
# Left leg (z axis), mirrored by |x|
LEG = [
    (0.100, 0.098, 0.014, 0.024, 0.026, 0.028, 2.1),
    (0.130, 0.098, 0.011, 0.025, 0.027, 0.029, 2.1),
    (0.170, 0.097, 0.008, 0.025, 0.027, 0.029, 2.1),  # ankle
    (0.240, 0.098, 0.006, 0.032, 0.033, 0.034, 2.05),
    (0.310, 0.097, 0.006, 0.039, 0.037, 0.042, 2.05),
    (0.370, 0.094, 0.006, 0.043, 0.040, 0.048, 2.05), # calf
    (0.420, 0.089, 0.004, 0.042, 0.040, 0.047, 2.05),
    (0.465, 0.083, 0.001, 0.040, 0.040, 0.041, 2.1),
    (0.505, 0.078, -0.002, 0.041, 0.043, 0.040, 2.15),# knee
    (0.555, 0.077, -0.001, 0.044, 0.046, 0.045, 2.1),
    (0.615, 0.077, 0.000, 0.050, 0.052, 0.051, 2.05), # mid thigh
    (0.680, 0.072, 0.002, 0.056, 0.056, 0.057, 2.05),
    (0.740, 0.067, 0.004, 0.060, 0.057, 0.062, 2.1),
    (0.790, 0.064, 0.006, 0.063, 0.054, 0.064, 2.1),  # thigh root
    (0.840, 0.058, 0.008, 0.055, 0.046, 0.058, 2.1),
]
# Left foot along u = -y (heel -> toe): (u, xc, zc, rx, r_down, r_up, power)
FOOT = [
    (-0.036, 0.098, 0.094, 0.018, 0.026, 0.024, 2.1),  # back of heel
    (-0.022, 0.098, 0.094, 0.024, 0.028, 0.032, 2.3),  # heel
    (0.000, 0.098, 0.096, 0.026, 0.030, 0.036, 2.4),   # under the ankle
    (0.025, 0.099, 0.092, 0.027, 0.026, 0.032, 2.5),   # instep
    (0.050, 0.099, 0.086, 0.029, 0.020, 0.024, 2.5),   # arch / mid foot
    (0.072, 0.098, 0.082, 0.031, 0.016, 0.016, 2.5),   # ball of foot (widest)
    (0.090, 0.097, 0.079, 0.030, 0.013, 0.011, 2.4),   # toes
    (0.104, 0.095, 0.077, 0.024, 0.011, 0.008, 2.2),   # toe tips
]
# Left arm (|x| axis): (ax, zc, yc, rz, ry_front, ry_back, power)
ARM = [
    (0.090, 1.168, 0.004, 0.034, 0.034, 0.034, 2.0),
    (0.130, 1.166, 0.006, 0.036, 0.036, 0.036, 2.0),
    (0.180, 1.160, 0.008, 0.032, 0.033, 0.033, 2.0),
    (0.250, 1.152, 0.010, 0.029, 0.030, 0.030, 2.0),  # biceps
    (0.320, 1.146, 0.012, 0.026, 0.027, 0.027, 2.0),
    (0.372, 1.142, 0.013, 0.024, 0.025, 0.026, 2.05), # elbow
    (0.420, 1.140, 0.012, 0.025, 0.028, 0.027, 2.0),  # forearm bulge
    (0.500, 1.137, 0.010, 0.021, 0.025, 0.025, 2.05),
    (0.580, 1.134, 0.008, 0.016, 0.021, 0.021, 2.15),
    (0.632, 1.132, 0.006, 0.0135, 0.020, 0.020, 2.3), # wrist
]
FINGERS = [  # knuckle -> tip, radii
    ([(0.694, -0.016, 1.131), (0.722, -0.020, 1.129), (0.742, -0.023, 1.126), (0.758, -0.025, 1.123)],
     [0.0064, 0.0058, 0.0053, 0.0046]),
    ([(0.697, -0.005, 1.132), (0.727, -0.006, 1.130), (0.749, -0.007, 1.127), (0.768, -0.008, 1.124)],
     [0.0067, 0.0060, 0.0055, 0.0048]),
    ([(0.694, 0.006, 1.131), (0.722, 0.008, 1.129), (0.743, 0.010, 1.126), (0.759, 0.011, 1.123)],
     [0.0062, 0.0056, 0.0051, 0.0045]),
    ([(0.689, 0.017, 1.129), (0.711, 0.021, 1.127), (0.727, 0.024, 1.125), (0.741, 0.026, 1.122)],
     [0.0055, 0.0049, 0.0045, 0.0040]),
]
THUMB = ([(0.640, -0.016, 1.125), (0.662, -0.031, 1.116), (0.683, -0.041, 1.109), (0.699, -0.047, 1.104)],
         [0.0092, 0.0074, 0.0064, 0.0052])

def body_sdf(X, Y, Z, lo, hi):
    """X is already |x|. lo/hi: chunk bounds (|x| min/max, y, z) for culling."""
    big = np.full(np.broadcast_shapes(X.shape, Y.shape, Z.shape), 1.0, F)
    d = big
    # torso + neck + shoulder girdle
    if overlaps(lo, hi, (0, -0.13, 0.74), (0.24, 0.12, 1.34)):
        d = profile(Z, X, Y, TORSO, cap=0.02)
        d = smin(d, capsule(X, Y * 0.95, Z, (0, 0.010 * 0.95, 1.200), (0, 0.006 * 0.95, 1.318), 0.035, 0.031), 0.028)  # neck
        d = smin(d, capsule(X, Y, Z, (0.034, 0.018, 1.230), (0.112, 0.012, 1.186), 0.016, 0.019), 0.032)  # trapezius
        d = smin(d, ellipsoid(X, Y, Z, (0.058, 0.036, 1.130), (0.045, 0.024, 0.052)), 0.03)           # scapula
        kb = ramp(Z, 1.062, 1.120, 0.024, 0.050)
        d = smin(d, ellipsoid(X, Y, Z, (0.051, -0.054, 1.090), (0.045, 0.034, 0.041), yaw=0.24, pitch=-0.25), kb)  # bust
        kg = ramp(Z, 0.775, 0.835, 0.008, 0.035)
        d = smin(d, ellipsoid(X, Y, Z, (0.050, 0.044, 0.805), (0.060, 0.050, 0.062), yaw=-0.17), kg)  # glutes
    # legs + feet
    if overlaps(lo, hi, (0.0, -0.13, 0.05), (0.17, 0.10, 0.86)):
        leg = profile(Z, X, Y, LEG, cap=0.015)
        leg = smin(leg, ellipsoid(X, Y, Z, (0.079, -0.033, 0.508), (0.015, 0.008, 0.017)), 0.02)     # kneecap
        if lo[2] < 0.2:
            foot = profile(-Y, X, Z, FOOT, cap=0.010)
            foot = smax(foot, (X - 0.098) * 0.41 + (-Y - 0.100) * 0.91, 0.008)    # toes shorten toward the little toe
            foot = smin(foot, ellipsoid(X, Y, Z, (0.081, 0.010, 0.126), (0.007, 0.009, 0.009)), 0.008)  # inner ankle bone
            foot = smin(foot, ellipsoid(X, Y, Z, (0.115, 0.013, 0.120), (0.007, 0.009, 0.009)), 0.008)  # outer ankle bone
            foot = smin(foot, capsule(X, Y, Z, (0.098, 0.032, 0.100), (0.098, 0.026, 0.160), 0.009, 0.008), 0.012)  # Achilles
            leg = smin(leg, foot, 0.018)
            leg = smax(leg, 0.066 - Z, 0.003)                                                        # flat sole
        d = smin(d, leg, 0.025) if d is not big else leg
    # arms + hands
    if overlaps(lo, hi, (0.08, -0.07, 1.08), (0.80, 0.07, 1.23)):
        arm = profile(X, Z, Y, ARM, cap=0.012)
        arm = smin(arm, ellipsoid(X, Y, Z, (0.150, 0.006, 1.172), (0.050, 0.039, 0.037)), 0.03)       # deltoid
        if hi[0] > 0.58:
            hand = 0.5 * (round_box(X, Y, Z, (0.662, 0.002, 1.131), (0.034, 0.025, 0.0115), 0.0105)
                          + ellipsoid(X, Y, Z, (0.660, 0.002, 1.131), (0.040, 0.029, 0.0125)))
            hand = smin(hand, ellipsoid(X, Y, Z, (0.650, -0.016, 1.124), (0.022, 0.014, 0.010)), 0.008)  # thenar
            for pts, rad in FINGERS:   # start each finger inside the palm so the knuckles stay smooth
                base = (0.674, pts[0][1] * 0.85, pts[0][2])
                hand = smin(hand, chain(X, Y, Z, [base] + pts, [rad[0]] + rad), 0.005)
            hand = smin(hand, chain(X, Y, Z, *THUMB), 0.006)
            arm = smin(arm, hand, 0.012)
        d = smin(d, arm, 0.022) if d is not big else arm
    # surface details on the torso
    if overlaps(lo, hi, (0, -0.06, 0.74), (0.13, 0.11, 1.33)):
        d = smin(d, chain(X, Y, Z, [(0.030, -0.036, 1.207), (0.050, -0.036, 1.204), (0.070, -0.027, 1.202), (0.088, -0.016, 1.200)],
                          [0.0025, 0.0036, 0.0032, 0.0020]), 0.024)                                 # clavicle
        d = smin(d, capsule(X, Y, Z, (0.026, 0.008, 1.292), (0.016, -0.024, 1.224), 0.0050, 0.0045), 0.014)  # SCM
        d = smax(d, -ellipsoid(X, Y, Z, (0.0, -0.054, 0.945), (0.005, 0.006, 0.008)), 0.004)         # navel
        d = smax(d, -chain(X, Y, Z, [(0, 0.071, 0.89), (0, 0.065, 0.97), (0, 0.072, 1.06), (0, 0.082, 1.13)],
                           [0.004, 0.008, 0.007, 0.002]), 0.018)                                   # lower-back groove
        d = smax(d, -capsule(X, Y, Z, (0, 0.098, 0.770), (0, 0.090, 0.850), 0.012, 0.010), 0.008)    # cleft
    return d

t0 = time.time()
me = build_sdf_mesh("Body_Base", body_sdf, [
    (-0.24, 0.24, -0.13, 0.12, 0.056, 1.336),   # torso, legs, neck
    (0.20, 0.80, -0.075, 0.07, 1.075, 1.232),   # left arm
    (-0.80, -0.20, -0.075, 0.07, 1.075, 1.232), # right arm
], VS, ratio=0.30)   # ~630k triangles out of the mesher -> about 190k

DRY = globals().get("DRY", False)
body = put_mesh("Body_Base_test" if DRY else "Body_Base", me, collection("BODY"))
skin_mat = bpy.data.materials.get("Mat_Skin") or toon_material("Mat_Skin", base=(0.992, 0.902, 0.886), shadow=(0.88, 0.72, 0.74), steps=(0.45,))
old_outline = body.modifiers.get("Outline")
set_material(body, skin_mat)
add_outline(body, thickness=old_outline.thickness if old_outline else 0.0014)   # re-adds the outline slot

if not DRY:
    bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {"status": "Phase 2 v2 SDF " + body.name, "verts": len(me.vertices), "faces": len(me.polygons),
          "total_s": round(time.time() - t0, 1)}
