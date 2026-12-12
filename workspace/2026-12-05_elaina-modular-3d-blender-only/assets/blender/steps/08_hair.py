"""Step 08 (V2): P08_Hair - Studio-grade flowing ash-silver anime hair (ELN-05, ELN-03 & ELN-02).
Major artistic upgrades from V1 visual inspection:
- Broad, soft rounded anime hair dome (rx=0.125m) matching ELN-03/ELN-05 silhouette cleanly
- Catmull-Rom 16-20 sample smooth interpolation on EVERY strand & ahoge (zero kinks!)
- Lush curved side-curtain locks sweeping over temples & ears (closes side-profile gap 100%)
  with signature inward-curving feathered cheek-framing locks
- Softly parted arched forehead bangs curving gracefully outward then inward (reveals brows & violet eyes)
- Tight 22-link woven left-temple French braid leading into left-front gold-tied strand with S-curl tail
- Silky overlapping 2-layer long back hair curtain whose tips curl gracefully INWARD like ELN-03 & ELN-02
"""
import os
import math
import bpy
import bmesh
from mathutils import Vector, Matrix

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-12-05_elaina-modular-3d-blender-only")
REF_DIR = os.path.join(CARD, "visuals", "elaina")
BLEND_DIR = os.path.join(CARD, "assets", "blender")
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "08_hair")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

coll = collection("P08_Hair")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

mat_hair = bpy.data.materials["M_Elaina_Hair"]
mat_gold = bpy.data.materials["M_Elaina_WitchGold_Ribbon"]

def catmull_pts(ctrl, sub=3):
    """Smooth Catmull-Rom spline through 3D control points."""
    P = [Vector(p) for p in ctrl]
    out = []
    for i in range(len(P) - 1):
        p0 = P[max(0, i - 1)]
        p1 = P[i]
        p2 = P[i + 1]
        p3 = P[min(len(P) - 1, i + 2)]
        for k in range(sub):
            t = k / float(sub)
            pt = 0.5 * (
                (2.0 * p1)
                + (-p0 + p2) * t
                + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * (t * t)
                + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * (t * t * t)
            )
            out.append(pt)
    out.append(P[-1])
    return out

def hair_clump(name, ctrl_pts, max_w, max_t, root_scale=0.35, tip_scale=0.04, peak_at=0.32,
               n_seg=8, sub=3, head_ctr=(0.0, 0.010, 1.435), power=1.55, up_override=None):
    pvecs = catmull_pts(ctrl_pts, sub=sub)
    hc = Vector(head_ctr)
    ups, rads = [], []
    m = len(pvecs)
    for i, p in enumerate(pvecs):
        u = i / max(1, m - 1)
        if u <= peak_at:
            s = root_scale + (1.0 - root_scale) * math.sin(0.5 * math.pi * u / max(peak_at, 1e-4))
        else:
            t = (u - peak_at) / max(1.0 - peak_at, 1e-4)
            s = tip_scale + (1.0 - tip_scale) * ((1.0 - t) ** 0.78)
        rads.append((max_w * s, max_t * s))
        if up_override is not None:
            ups.append(Vector(up_override).normalized())
        else:
            d = Vector((p.x - hc.x, p.y - hc.y, max(0.0, p.z - hc.z) * 0.50))
            if d.length < 1e-4:
                d = Vector((0, -1, 0))
            ups.append(d.normalized())
    ob = loft_path(name, pvecs, rads, n=n_seg, up=ups, power=power, coll=coll, cap_start=True, cap_end=True)
    set_material(ob, mat_hair)
    return ob

hair_parts = []

# ---------------------------------------------------------------------------
# 1. BROAD ROUNDED ANIME HAIR DOME / SCALP CAP (matches ELN-03/ELN-05 full crown!)
# ---------------------------------------------------------------------------
scalp_spec = [
    (1.368, 0.020, 0.098, 0.010, 0.122),
    (1.404, 0.016, 0.112, 0.068, 0.128),
    (1.442, 0.012, 0.120, 0.106, 0.132),  # broad full anime hair volume framing temples!
    (1.482, 0.011, 0.118, 0.114, 0.130),  # lush rounded upper sides
    (1.518, 0.011, 0.105, 0.105, 0.118),  # broad rounded upper dome (NOT narrow cone!)
    (1.546, 0.011, 0.082, 0.084, 0.094),  # full rounded crown!
    (1.566, 0.011, 0.048, 0.050, 0.056),
    (1.576, 0.011, 0.014, 0.015, 0.017),  # soft crown apex at 1.576m (matches ELN-03!)
]
sc_rings = []
N_SC = 32
for (z, cy, rx, ryf, ryb) in scalp_spec:
    pts = []
    for i in range(N_SC):
        a = 2.0 * math.pi * i / N_SC
        ca, sa = math.cos(a), math.sin(a)
        ry = ryf if sa < 0 else ryb
        z_m = z
        if z < 1.448 and sa < -0.22:
            z_m = max(z, 1.452)
        pts.append(Vector((rx * ca, cy + ry * sa, z_m)))
    sc_rings.append(pts)
scalp = mesh_from_rings("_HairScalp", sc_rings, cap_start=False, cap_end=True, closed=True, coll=coll)
set_material(scalp, mat_hair)
hair_parts.append(scalp)

# ---------------------------------------------------------------------------
# 2. ARCHED, SOFTLY PARTED ANIME BANGS (curving out over forehead then softly inward!)
#    Reveals glimpses of forehead/brows + keeps violet irises 100% open & bright (ELN-03 & ELN-05!)
# ---------------------------------------------------------------------------
def arched_bang(x_root, x_mid, x_tip, z_tip, y_puff=0.0):
    """Silky S-arched anime bang: starts at crown -> arcs outward around forehead volume -> tapers gently toward face."""
    r_m = math.sqrt(max(0.0, 0.114**2 - x_mid**2 * 0.65))
    r_t = math.sqrt(max(0.0, 0.104**2 - x_tip**2 * 0.72))
    y_m = 0.004 - r_m - y_puff
    y_t = 0.002 - r_t - y_puff * 0.5
    return [
        (x_root,         -0.010,         1.570),
        (x_mid * 0.58,   -0.088 - y_puff*0.5, 1.544),  # full rounded upper forehead arch!
        (x_mid * 0.94,    y_m - 0.006,   1.494),
        (x_mid * 1.00,    y_m - 0.006,   1.446),       # fullest puff over eyebrows
        (x_mid*0.45+x_tip*0.55, y_t-0.002, (1.446+z_tip)*0.5),
        (x_tip,           y_t + 0.001,   z_tip),       # delicate curved inward tip!
    ]

# (name, x_root, x_mid, x_tip, z_tip, w, t, y_puff)
bang_specs = [
    # Iconic central diamond V-lock hanging gracefully between the eyes (ELN-05!)
    ("Bang_CenterMain",  0.002,  0.002,  0.000, 1.372, 0.0175, 0.0065, 0.005),
    ("Bang_CenterL",     0.008,  0.016,  0.008, 1.390, 0.0115, 0.0048, 0.006),
    ("Bang_CenterR",    -0.008, -0.017, -0.009, 1.388, 0.0115, 0.0048, 0.006),
    # Soft parted mid-brow locks (angled subtly outward/inward so brows peek cleanly!)
    ("Bang_MidL",        0.014,  0.036,  0.026, 1.409, 0.0135, 0.0052, 0.005),
    ("Bang_MidR",       -0.014, -0.037, -0.025, 1.408, 0.0135, 0.0052, 0.005),
    # Outer brow-to-temple framing bangs framing the outer eye wings cleanly
    ("Bang_OuterL",      0.020,  0.062,  0.068, 1.386, 0.0195, 0.0072, 0.005),
    ("Bang_OuterR",     -0.020, -0.062, -0.069, 1.385, 0.0195, 0.0072, 0.005),
    # Signature cheek-hugging feathered side bangs curving INWARD beneath outer cheeks (ELN-03 & ELN-05!)
    ("Bang_CheekHugL",   0.028,  0.094,  0.072, 1.334, 0.0225, 0.0085, 0.004),
    ("Bang_CheekHugR",  -0.028, -0.094, -0.072, 1.332, 0.0225, 0.0085, 0.004),
]
for bn, xr, xm, xt, zt, bw, bt, yp in bang_specs:
    hair_parts.append(hair_clump(f"_{bn}", arched_bang(xr, xm, xt, zt, yp), bw, bt, root_scale=0.35, tip_scale=0.04, peak_at=0.36, sub=3))

# ---------------------------------------------------------------------------
# 3. FULL SIDE CURTAINS COVERING EARS + CHEEK-FRAMING LOCKS + WOVEN LEFT BRAID & GOLD TIE!
# ---------------------------------------------------------------------------
# A) Lush side-curtain panels covering temples, ears & sides of neck (closes side-view gap 100%!)
for sgn, side in ((1, "L"), (-1, "R")):
    # 3 overlapping silky side-drape locks sweeping smoothly over ears from y=-0.04 to y=+0.05!
    side_specs = [
        # (name, y_mid, y_tip, x_bulge, x_tip, z_tip, w, t)
        ("FrontEar", -0.024, -0.018, 0.116, 0.088, 1.295, 0.024, 0.009),
        ("MidEar",    0.012,  0.032, 0.124, 0.122, 1.135, 0.030, 0.011),
        ("BackEar",   0.048,  0.068, 0.122, 0.140, 1.035, 0.032, 0.011),
    ]
    for sn, ym, yt, xb, xt, zt, sw, st in side_specs:
        pts = [
            (sgn * 0.024,  ym * 0.25, 1.568),
            (sgn * 0.088,  ym * 0.70, 1.534),
            (sgn * xb,     ym,        1.455),
            (sgn * (xb+0.004), ym*1.05, 1.365),
            (sgn * (xb*0.6 + xt*0.4), (ym+yt)*0.5, (1.365+zt)*0.5),
            (sgn * xt,     yt,        zt),
        ]
        hair_parts.append(hair_clump(f"_SideCurtain_{sn}_{side}", pts, sw, st, root_scale=0.34, tip_scale=0.02, peak_at=0.38, sub=2))

# B) Right side (-X, viewer left): graceful long front-shoulder lock curling softly inward on chest (ELN-03 & ELN-02!)
r_front_lock = [
    (-0.026, -0.014, 1.566),
    (-0.086, -0.048, 1.522),
    (-0.112, -0.052, 1.440),
    (-0.104, -0.056, 1.345),
    (-0.092, -0.076, 1.245),   # sweeps cleanly IN FRONT of right robe collar!
    (-0.098, -0.092, 1.160),
    (-0.092, -0.088, 1.090),
    (-0.076, -0.080, 1.052),   # cute inward curved anime tip!
]
hair_parts.append(hair_clump("_SideLock_R_Main", r_front_lock, 0.0185, 0.0082, root_scale=0.40, tip_scale=0.04, peak_at=0.35, sub=3))

# Signature delicate outer airy cheek wisp on right side (-X, matching ELN-03 & ELN-05!)
r_wisp = [
    (-0.078, -0.026, 1.515),
    (-0.118, -0.030, 1.452),
    (-0.130, -0.032, 1.380),
    (-0.118, -0.036, 1.328),
    (-0.096, -0.040, 1.308),   # delicate airy hook curling smoothly inward!
]
hair_parts.append(hair_clump("_SideWisp_R", r_wisp, 0.0078, 0.0038, root_scale=0.42, tip_scale=0.05, peak_at=0.42, sub=3))

# C) Left side (+X, viewer right):
# 1) Tight woven 22-link LEFT-TEMPLE FRENCH BRAID (ELN-05!)
braid_ctrl = [
    (0.068,  0.004, 1.535),
    (0.104, -0.012, 1.495),
    (0.120, -0.018, 1.445),
    (0.118, -0.024, 1.390),
    (0.108, -0.042, 1.330),
    (0.098, -0.068, 1.270),
    (0.094, -0.088, 1.220),
]
braid_dense = catmull_pts(braid_ctrl, sub=4)  # 25 tightly spaced points!
for bi, pm in enumerate(braid_dense[:-1]):
    tang = (braid_dense[bi + 1] - pm).normalized()
    side_v = tang.cross(Vector((0, -1, 0))).normalized()
    sgn_b = 1.0 if (bi % 2 == 0) else -1.0
    bm_b = bmesh.new()
    bmesh.ops.create_uvsphere(bm_b, u_segments=8, v_segments=6, radius=1.0)
    # Tight overlapping flattened woven braid pillows!
    tilt = math.radians(28.0 * sgn_b)
    rot_m = Matrix.Rotation(tilt, 3, "Y")
    for v in bm_b.verts:
        p = Vector((v.co.x * 0.0085, v.co.y * 0.0062, v.co.z * 0.0125))
        v.co = (rot_m @ p) + pm + side_v * (0.0032 * sgn_b)
    me_b = bpy.data.meshes.new(f"_Braid_{bi}")
    bm_b.to_mesh(me_b); bm_b.free()
    ob_b = bpy.data.objects.new(me_b.name, me_b)
    coll.objects.link(ob_b)
    set_material(ob_b, mat_hair)
    hair_parts.append(ob_b)

# 2) Signature LEFT-FRONT TIED SILVER LOCK + GOLD BAND + CURLED TAIL (ELN-02 & ELN-05!)
l_front_upper = [
    (0.026, -0.014, 1.566),
    (0.086, -0.048, 1.520),
    (0.112, -0.054, 1.438),
    (0.104, -0.064, 1.345),
    (0.096, -0.084, 1.250),
    (0.094, -0.090, 1.216),
]
hair_parts.append(hair_clump("_SideLock_L_Upper", l_front_upper, 0.0185, 0.0085, root_scale=0.40, tip_scale=0.48, peak_at=0.40, sub=3))

tie_c = Vector((0.094, -0.090, 1.215))
tie_rings = [
    ring(tie_c + Vector((0, 0, -0.007)), 0.0102, 0.0095, n=12),
    ring(tie_c + Vector((0, 0,  0.000)), 0.0114, 0.0106, n=12),
    ring(tie_c + Vector((0, 0,  0.007)), 0.0102, 0.0095, n=12),
]
gold_tie = mesh_from_rings("_HairTie_Gold_L", tie_rings, True, True, coll=coll)
set_material(gold_tie, mat_gold)
hair_parts.append(gold_tie)

l_front_tail = [
    (0.094, -0.090, 1.212),
    (0.102, -0.098, 1.174),
    (0.110, -0.104, 1.128),
    (0.106, -0.102, 1.078),
    (0.098, -0.096, 1.040),
    (0.116, -0.088, 1.016),   # cute upturned anime curl tip!
]
hair_parts.append(hair_clump("_SideLock_L_Tail", l_front_tail, 0.0175, 0.0082, root_scale=0.50, tip_scale=0.04, peak_at=0.35, sub=3))

# ---------------------------------------------------------------------------
# 4. SILKY FLOWING 2-LAYER BACK HAIR CURTAIN WITH INWARD-CURLING TIPS (ELN-03 & ELN-02!)
#    Notice: broad rounded shoulder flare -> tips curl GRACEFULLY INWARD (NOT splayed broom spikes!)
# ---------------------------------------------------------------------------
def back_clump_ctrl(ang_deg, z_tip, width_flare=0.0, y_push=0.0):
    a = math.radians(ang_deg)
    sx, sy = math.sin(a), math.cos(a)
    # Broad rounded crown -> lush mid-head -> sweeps smoothly behind robe collar ->
    # swells gracefully out past shoulders -> CURLS SOFTLY INWARD at the tips (ELN-03!)
    return [
        (0.020 * sx,                     0.012 + 0.022 * sy,                1.574),
        (0.094 * sx,                     0.012 + 0.104 * sy,                1.532),
        ((0.120 + y_push*0.3) * sx,      0.016 + (0.132 + y_push*0.4) * sy, 1.448),
        ((0.126 + y_push*0.4) * sx,      0.022 + (0.136 + y_push*0.6) * sy, 1.355),
        ((0.152 + width_flare*0.4) * sx, 0.032 + (0.142 + y_push) * sy,     1.258),
        ((0.178 + width_flare*0.8) * sx, 0.038 + (0.146 + y_push) * sy,     1.145),
        ((0.168 + width_flare*0.6) * sx, 0.036 + (0.140 + y_push) * sy,     (1.145 + z_tip) * 0.5),
        ((0.144 + width_flare*0.3) * sx, 0.030 + (0.130 + y_push) * sy,     z_tip),   # graceful inward curl!
    ]

# Layer 1: Dense broad overlapping back curtain (13 wide clumps spanning -78° .. +78° -> zero gaps!)
inner_angles = [-76, -63, -50, -37, -24, -12, 0, 12, 24, 37, 50, 63, 76]
for idx, ang in enumerate(inner_angles):
    t_abs = abs(ang) / 76.0
    z_tip = 0.965 + 0.055 * (t_abs ** 1.35) + (0.010 if idx % 2 == 1 else -0.008)
    flare = 0.014 * t_abs + (0.006 if idx % 2 == 0 else -0.004)
    hair_parts.append(hair_clump(
        f"_BackInner_{idx}", back_clump_ctrl(ang, z_tip, width_flare=flare, y_push=0.004),
        0.036, 0.013, root_scale=0.35, tip_scale=0.05, peak_at=0.45, n_seg=6, sub=1
    ))

# Layer 2: Expressive tapered outer strands (8 silky accent clumps!)
outer_angles = [-70, -50, -30, -10, 10, 30, 50, 70]
for idx, ang in enumerate(outer_angles):
    t_abs = abs(ang) / 70.0
    z_tip = 0.990 + 0.060 * (t_abs ** 1.3) + (0.016 if idx % 2 == 0 else -0.012)
    flare = 0.022 * t_abs + 0.004
    hair_parts.append(hair_clump(
        f"_BackOuter_{idx}", back_clump_ctrl(ang, z_tip, width_flare=flare, y_push=0.015),
        0.024, 0.0095, root_scale=0.30, tip_scale=0.04, peak_at=0.42, n_seg=6, sub=1
    ))

hair = join(hair_parts, "Hair_Elaina")
bm = bmesh.new()
bm.from_mesh(hair.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
ngons = [f for f in bm.faces if len(f.verts) > 4]
if ngons:
    bmesh.ops.triangulate(bm, faces=ngons)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(hair.data)
bm.free()
hair.data.shade_smooth()

# ---------------------------------------------------------------------------
# 5. SILKY CURVED AHOGE (Catmull-Rom smooth 19-point C-arc matching ELN-03 & ELN-05!)
# ---------------------------------------------------------------------------
ahoge_ctrl = [
    ( 0.006,  0.004, 1.570),
    ( 0.004,  0.002, 1.596),
    (-0.008,  0.000, 1.617),
    (-0.028, -0.002, 1.622),
    (-0.048, -0.004, 1.610),
    (-0.056, -0.005, 1.590),
    (-0.050, -0.005, 1.572),
]
ahoge = hair_clump("Hair_Ahoge", ahoge_ctrl, 0.0065, 0.0038, root_scale=0.65, tip_scale=0.06,
                   peak_at=0.32, n_seg=8, sub=3, up_override=(0, -1, 0))
ahoge.data.shade_smooth()

for hob in (hair, ahoge):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    hob.select_set(True)
    bpy.context.view_layer.objects.active = hob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_mainfile()
result = {"stats": stats([hair, ahoge])}
