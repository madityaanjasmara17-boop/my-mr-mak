"""Phase 2 (v2): Base body (Body_Base) as one smooth signed-distance field.

v1 (02_body_v1_loft.py) lofted rings with linear profiles, pushed the bust and
glutes out as bumps and voxel-fused separate tubes: the user saw a stick neck,
arms stuck into the torso without shoulders, pasted-on chest and flat glutes,
and horizontal creases from the linear profiles.

v2 builds every form as an SDF in numpy and blends them with smooth-min, so
neck -> trapezius -> deltoid -> arm, torso -> bust, torso -> glutes and
pelvis -> thighs flow into each other. Profiles use cubic Hermite interpolation
(no creases). The field is written to an OpenVDB grid and meshed with
convertToQuads. Units: metres, -Y = front, +X = character's left; the body is
symmetric, so everything is evaluated at |x|.

Re-running replaces the mesh of the existing Body_Base (keeps parent, outline
modifier and material slot) or creates it.
"""
import bpy, bmesh, math, time
import numpy as np
import openvdb

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

VS = 0.002          # voxel size (m)
BAND = 3 * VS       # narrow band kept in the grid
F = np.float32

# ---------------------------------------------------------------- SDF helpers
def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
    return b * (1.0 - h) + a * h - k * h * (1.0 - h)

def smax(a, b, k):
    return -smin(-a, -b, k)

def hermite(keys_u, vals, u):
    """C1 cubic Hermite through (keys_u, vals) evaluated at array u."""
    ku = np.asarray(keys_u, F); kv = np.asarray(vals, F)
    n = len(ku)
    m = np.empty(n, F)
    m[1:-1] = (kv[2:] - kv[:-2]) / (ku[2:] - ku[:-2])
    m[0] = (kv[1] - kv[0]) / (ku[1] - ku[0])
    m[-1] = (kv[-1] - kv[-2]) / (ku[-1] - ku[-2])
    i = np.clip(np.searchsorted(ku, u) - 1, 0, n - 2)
    u0, u1 = ku[i], ku[i + 1]
    h = u1 - u0
    t = np.clip((u - u0) / h, 0.0, 1.0)
    t2, t3 = t * t, t * t * t
    out = ((2 * t3 - 3 * t2 + 1) * kv[i] + (t3 - 2 * t2 + t) * h * m[i]
           + (-2 * t3 + 3 * t2) * kv[i + 1] + (t3 - t2) * h * m[i + 1])
    return np.where(u < ku[0], kv[0], np.where(u > ku[-1], kv[-1], out))

def profile(u, A, B, keys, cap=0.012):
    """Superellipse cross-sections along an axis.
    u: axis coordinate, A/B: the two cross coordinates (broadcastable).
    keys rows: (u, cA, cB, rA, rB_neg, rB_pos, power)."""
    K = np.asarray(keys, F)
    cA, cB, rA, rBn, rBp, pw = (hermite(K[:, 0], K[:, j], u) for j in range(1, 7))
    a = A - cA
    b = B - cB
    rB = np.where(b < 0, rBn, rBp)
    r = np.sqrt(a * a + b * b) + 1e-9
    ca = np.abs(a) / r
    sb = np.abs(b) / r
    R = 1.0 / ((ca / rA) ** pw + (sb / rB) ** pw + 1e-12) ** (1.0 / pw)
    # slope correction so the field stays close to a true distance
    du = 0.003
    rm = lambda uu: (hermite(K[:, 0], K[:, 4], uu) + hermite(K[:, 0], K[:, 5], uu)
                     + 2 * hermite(K[:, 0], K[:, 3], uu)) * 0.25
    slope = (rm(u + du) - rm(u - du)) / (2 * du)
    d = (r - R) / np.sqrt(1.0 + slope * slope)
    d = smax(d, u - K[-1, 0], cap)
    d = smax(d, K[0, 0] - u, cap)
    return d

def ellipsoid(X, Y, Z, c, r, yaw=0.0, pitch=0.0):
    px, py, pz = X - c[0], Y - c[1], Z - c[2]
    if yaw:
        cy, sy = math.cos(yaw), math.sin(yaw)
        px, py = cy * px + sy * py, -sy * px + cy * py
    if pitch:
        cp, sp = math.cos(pitch), math.sin(pitch)
        py, pz = cp * py + sp * pz, -sp * py + cp * pz
    k0 = np.sqrt((px / r[0]) ** 2 + (py / r[1]) ** 2 + (pz / r[2]) ** 2)
    k1 = np.sqrt((px / r[0] ** 2) ** 2 + (py / r[1] ** 2) ** 2 + (pz / r[2] ** 2) ** 2)
    return k0 * (k0 - 1.0) / (k1 + 1e-9)

def capsule(X, Y, Z, a, b, ra, rb):
    """Tapered capsule from a (radius ra) to b (radius rb)."""
    bax, bay, baz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    l2 = bax * bax + bay * bay + baz * baz
    pax, pay, paz = X - a[0], Y - a[1], Z - a[2]
    t = np.clip((pax * bax + pay * bay + paz * baz) / l2, 0.0, 1.0)
    dx, dy, dz = pax - bax * t, pay - bay * t, paz - baz * t
    return np.sqrt(dx * dx + dy * dy + dz * dz) - (ra + (rb - ra) * t)

def chain(X, Y, Z, pts, radii):
    d = None
    for i in range(len(pts) - 1):
        s = capsule(X, Y, Z, pts[i], pts[i + 1], radii[i], radii[i + 1])
        d = s if d is None else np.minimum(d, s)
    return d

def round_box(X, Y, Z, c, b, r):
    qx = np.abs(X - c[0]) - b[0] + r
    qy = np.abs(Y - c[1]) - b[1] + r
    qz = np.abs(Z - c[2]) - b[2] + r
    out = np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qy, 0) ** 2 + np.maximum(qz, 0) ** 2)
    return out + np.minimum(np.maximum(qx, np.maximum(qy, qz)), 0) - r

def ramp(v, v0, v1, k0, k1):
    t = np.clip((v - v0) / (v1 - v0), 0.0, 1.0)
    t = t * t * (3 - 2 * t)
    return k0 + (k1 - k0) * t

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
    (1.190, 0.0, 0.006, 0.098, 0.049, 0.054, 2.4),
    (1.212, 0.0, 0.007, 0.068, 0.042, 0.047, 2.2),
    (1.232, 0.0, 0.008, 0.044, 0.037, 0.041, 2.0),   # neck root
]
# Left leg (z axis), mirrored by |x|
LEG = [
    (0.095, 0.097, 0.010, 0.026, 0.030, 0.030, 2.1),
    (0.130, 0.097, 0.008, 0.027, 0.029, 0.030, 2.1),
    (0.170, 0.097, 0.007, 0.026, 0.028, 0.029, 2.1),  # ankle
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

def overlaps(lo, hi, bmin, bmax, pad=0.04):
    return all(lo[i] - pad <= bmax[i] and hi[i] + pad >= bmin[i] for i in range(3))

def body_sdf(X, Y, Z, lo, hi):
    """X is already |x|. lo/hi: chunk bounds (|x| min/max, y, z) for culling."""
    big = np.full(np.broadcast_shapes(X.shape, Y.shape, Z.shape), 1.0, F)
    d = big
    # torso + neck + shoulder girdle
    if overlaps(lo, hi, (0, -0.13, 0.74), (0.24, 0.12, 1.34)):
        d = profile(Z, X, Y, TORSO, cap=0.02)
        d = smin(d, capsule(X, Y * 0.94, Z, (0, 0.010 * 0.94, 1.200), (0, 0.006 * 0.94, 1.318), 0.040, 0.032), 0.03)
        d = smin(d, capsule(X, Y, Z, (0.030, 0.016, 1.244), (0.112, 0.012, 1.188), 0.022, 0.020), 0.034)  # trapezius
        d = smin(d, ellipsoid(X, Y, Z, (0.058, 0.036, 1.130), (0.045, 0.024, 0.052)), 0.03)           # scapula
        kb = ramp(Z, 1.062, 1.120, 0.024, 0.050)
        d = smin(d, ellipsoid(X, Y, Z, (0.051, -0.054, 1.090), (0.045, 0.034, 0.041), yaw=0.24, pitch=-0.25), kb)  # bust
        kg = ramp(Z, 0.775, 0.835, 0.008, 0.035)
        d = smin(d, ellipsoid(X, Y, Z, (0.050, 0.044, 0.805), (0.060, 0.050, 0.062), yaw=-0.17), kg)  # glutes
    # legs + feet
    if overlaps(lo, hi, (0.0, -0.13, 0.05), (0.17, 0.10, 0.86)):
        leg = profile(Z, X, Y, LEG, cap=0.015)
        leg = smin(leg, ellipsoid(X, Y, Z, (0.079, -0.033, 0.508), (0.015, 0.008, 0.017)), 0.02)     # kneecap
        FX = 0.097 + (X - 0.097) / 1.15   # feet a little wider than tall
        foot = capsule(FX, Y, Z, (0.097, 0.014, 0.094), (0.097, -0.062, 0.084), 0.025, 0.020)
        foot = smin(foot, ellipsoid(FX, Y, Z, (0.097, -0.078, 0.080), (0.022, 0.026, 0.013)), 0.02)  # toes
        foot = smax(foot, 0.066 - Z, 0.004)
        leg = smin(leg, foot, 0.02)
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
        d = smin(d, chain(X, Y, Z, [(0.022, -0.036, 1.208), (0.048, -0.036, 1.204), (0.070, -0.027, 1.202), (0.088, -0.016, 1.200)],
                          [0.0030, 0.0045, 0.0040, 0.0025]), 0.02)                                  # clavicle
        d = smin(d, capsule(X, Y, Z, (0.028, 0.010, 1.296), (0.016, -0.025, 1.224), 0.0075, 0.0065), 0.016)  # SCM
        d = smax(d, -ellipsoid(X, Y, Z, (0.0, -0.051, 1.217), (0.013, 0.009, 0.012)), 0.018)         # neck pit
        d = smax(d, -ellipsoid(X, Y, Z, (0.0, -0.054, 0.945), (0.005, 0.006, 0.008)), 0.004)         # navel
        d = smax(d, -chain(X, Y, Z, [(0, 0.071, 0.89), (0, 0.065, 0.97), (0, 0.072, 1.06), (0, 0.082, 1.13)],
                           [0.004, 0.008, 0.007, 0.002]), 0.018)                                   # lower-back groove
        d = smax(d, -capsule(X, Y, Z, (0, 0.098, 0.770), (0, 0.090, 0.850), 0.012, 0.010), 0.008)    # cleft
    return d

# ---------------------------------------------------------------- evaluate into a grid
t0 = time.time()
grid = openvdb.FloatGrid()
grid.background = BAND
grid.transform = openvdb.createLinearTransform(voxelSize=VS)
grid.gridClass = openvdb.GridClass.LEVEL_SET
grid.name = "body"

def fill(x0, x1, y0, y1, z0, z1, chunk=24):
    i0, i1 = int(math.floor(x0 / VS)), int(math.ceil(x1 / VS))
    j0, j1 = int(math.floor(y0 / VS)), int(math.ceil(y1 / VS))
    k0, k1 = int(math.floor(z0 / VS)), int(math.ceil(z1 / VS))
    xs = (np.arange(i0, i1 + 1, dtype=F) * VS)
    ys = (np.arange(j0, j1 + 1, dtype=F) * VS)
    X = np.sqrt(xs * xs + F(0.005 ** 2))[:, None, None]   # smooth |x|: no crease on the midline
    Y = ys[None, :, None]
    for kk in range(k0, k1 + 1, chunk):
        ke = min(kk + chunk, k1 + 1)
        zs = np.arange(kk, ke, dtype=F) * VS
        Z = zs[None, None, :]
        lo = (float(np.abs(xs).min()), float(ys[0]), float(zs[0]))
        hi = (float(np.abs(xs).max()), float(ys[-1]), float(zs[-1]))
        d = body_sdf(X, Y, Z, lo, hi)
        d = np.broadcast_to(d, (len(xs), len(ys), len(zs)))
        arr = np.ascontiguousarray(np.clip(d, -BAND, BAND), dtype=F)
        grid.copyFromArray(arr, ijk=(i0, j0, kk), tolerance=0.0)

fill(-0.24, 0.24, -0.13, 0.12, 0.056, 1.336)   # torso, legs, neck
fill(0.20, 0.80, -0.075, 0.07, 1.075, 1.232)   # left arm
fill(-0.80, -0.20, -0.075, 0.07, 1.075, 1.232) # right arm
t_eval = time.time() - t0

pts, quads = grid.convertToQuads(isovalue=0.0)
pts = np.asarray(pts, dtype=F)
quads = np.asarray(quads, dtype=np.int32)

# ---------------------------------------------------------------- mesh
me = bpy.data.meshes.new("Body_Base_v2")
me.vertices.add(len(pts))
me.vertices.foreach_set("co", pts.ravel())
me.loops.add(quads.size)
me.loops.foreach_set("vertex_index", quads.ravel())
me.polygons.add(len(quads))
me.polygons.foreach_set("loop_start", np.arange(0, quads.size, 4, dtype=np.int32))
me.update(calc_edges=True)
me.validate()

bm = bmesh.new()
bm.from_mesh(me)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=VS * 0.05)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(me)
bm.free()

# ~630k triangles out of the mesher -> about 190k, close to v1's density
tmp = bpy.data.objects.new("_body_decimate", me)
bpy.context.scene.collection.objects.link(tmp)
add_mod(tmp, "DECIMATE", "Decimate", decimate_type="COLLAPSE", ratio=0.30)
dg = bpy.context.evaluated_depsgraph_get()
me_dec = bpy.data.meshes.new_from_object(tmp.evaluated_get(dg))
bpy.data.objects.remove(tmp, do_unlink=True)
bpy.data.meshes.remove(me)
me = me_dec
me.shade_smooth()

body_coll = collection("BODY")
DRY = globals().get("DRY", False)   # DRY=True: build "Body_Base_test" only, no save
body = bpy.data.objects.get("Body_Base_test" if DRY else "Body_Base")
if DRY and body is None:
    body = bpy.data.objects.new("Body_Base_test", me)
    body_coll.objects.link(body)
elif body is None:
    body = bpy.data.objects.new("Body_Base", me)
    body_coll.objects.link(body)
else:
    old = body.data
    body.data = me
    if old.users == 0:
        bpy.data.meshes.remove(old)
me.name = body.name

skin_mat = bpy.data.materials.get("Mat_Skin") or toon_material("Mat_Skin", base=(0.992, 0.902, 0.886), shadow=(0.88, 0.72, 0.74), steps=(0.45,))
set_material(body, skin_mat)
if not any(m.type == "SOLIDIFY" for m in body.modifiers):
    add_outline(body)

if not DRY:
    bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {"status": "Phase 2 v2 SDF " + body.name, "eval_s": round(t_eval, 1),
          "verts": len(me.vertices), "quads": len(me.polygons),
          "bbox_min": [round(float(v), 3) for v in pts.min(0)], "bbox_max": [round(float(v), 3) for v in pts.max(0)],
          "total_s": round(time.time() - t0, 1)}
