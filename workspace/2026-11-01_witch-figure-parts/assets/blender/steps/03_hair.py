# Dynamic wind-blown anime hair matching the figure photo 100%:
# silver-lilac crown grading to soft rose-pink tips with 3D lock-groove shading,
# sweeping continuous bangs, exposed ears in side profile, tied left lock with gold clasp,
# and billowing wind-blown locks sweeping dramatically to the character's left (+X).
import random
import numpy as np
from mathutils import Vector

hairc = clear_coll("HAIR")
random.seed(11)
hmat = bpy.data.materials.get("Hair") or pbr("Hair", "#DFD8E8", rough=.45, coat=.04, sheen=.10)


def clump(pts, w, th=.36, parts=None, count=22, tip=1.75, min_f=.026):
    """Smooth ribbon-like anime hair lock that stays broad through mid-length
    and tapers into a soft pointed tip."""
    rows = dense(pts, count)
    path, rad, ups = [], [], []
    for i, p in enumerate(rows):
        t = i / (count - 1)
        root_swell = .62 + .38 * math.sin(math.pi / 2 * min(t / .22, 1.0))
        tip_taper = max(0.0, 1.0 - (t ** tip)) ** 0.68
        f = max(root_swell * tip_taper, min_f)
        path.append(p)
        rad.append((w * f, w * th * f))
        u = Vector((p[0], p[1] - .004, max(p[2] - 1.42, 0) * 1.4))
        ups.append(tuple(u.normalized() if u.length > 1e-4 else Vector((0, 0, 1))))
    ob = loft_path("Clump", path, rad, n=12, up=ups, power=1.75, coll=hairc)
    if parts is not None:
        parts.append(ob)
    return ob


parts = []

# --- 1. Continuous layered forehead bangs (matching figure) ---
BANG_SPECS = [
    (-.074, 1.365, .016,  .007, .006),
    (-.061, 1.385, .017,  .009, .007),
    (-.048, 1.380, .017,  .010, .008),
    (-.035, 1.370, .017,  .010, .008),
    (-.021, 1.382, .016,  .008, .007),
    (-.009, 1.352, .016,  .006, .008),  # long central-right V-lock
    ( .002, 1.358, .015, -.003, .008),  # central V-lock between eyes
    ( .013, 1.350, .016, -.007, .008),  # long central-left V-lock
    ( .025, 1.382, .016, -.008, .007),
    ( .038, 1.370, .017, -.009, .008),
    ( .051, 1.382, .017, -.008, .008),
    ( .063, 1.386, .017, -.007, .007),
    ( .075, 1.365, .016, -.006, .006),
]
for x, tz, w, sway, extra_y in BANG_SPECS:
    rootx = x * .32
    pts = [
        (rootx, .004, 1.531),
        (x * .62, -.038, 1.518 - abs(x) * .12),
        (x * .86, -.070 - extra_y * .4, 1.482 - abs(x) * .10),
        (x * .97 + sway * .35, -.083 - extra_y + abs(x) * .20, 1.438),
        (x + sway * .75, -.087 - extra_y + abs(x) * .20, 1.398),
        (x + sway, -.085 - extra_y + abs(x) * .18, tz),
    ]
    clump(pts, w, th=.34, parts=parts, count=22, tip=1.75)

# Outer soft volume bangs
for x, tz, w, sway in (
    (-.055, 1.392, .015,  .010),
    (-.028, 1.386, .015,  .009),
    ( .000, 1.366, .014, -.004),
    ( .030, 1.384, .015, -.009),
    ( .056, 1.392, .015, -.010),
):
    pts = [
        (x * .28, .006, 1.533),
        (x * .60, -.040, 1.520 - abs(x) * .10),
        (x * .88, -.074, 1.484 - abs(x) * .08),
        (x + sway * .5, -.088 + abs(x) * .19, 1.438),
        (x + sway, -.090 + abs(x) * .18, tz),
    ]
    clump(pts, w, th=.32, parts=parts, count=20, tip=1.70)

# --- 2. Temple locks & wisps ---
for side in (1, -1):
    for y0, tz, w, in_x in (
        (-.052, 1.290, .017, .014),
        (-.036, 1.275, .019, .012),
        (-.022, 1.302, .015, .008),
    ):
        pts = [
            (side * .030, .002, 1.530),
            (side * .076, y0 * .78, 1.478),
            (side * .089, y0 - .002, 1.402),
            (side * .086, y0 - .005, 1.338),
            (side * (.076 - in_x), y0 - .008, tz),
        ]
        clump(pts, w, th=.35, parts=parts, count=18, tip=1.65)

    # Temple lock arching over ear
    pts_over_ear = [
        (side * .034, .004, 1.530),
        (side * .080, -.004, 1.478),
        (side * .092,  .008, 1.412),
        (side * .094,  .025, 1.360),
        (side * .093,  .030, 1.265),
    ]
    clump(pts_over_ear, .024, th=.38, parts=parts, count=16, tip=1.7)

    # Outer flyaway wisp
    pts_wisp = [
        (side * .058, -.030, 1.492),
        (side * .090, -.036, 1.445),
        (side * .103, -.034, 1.395),
        (side * .096, -.030, 1.352),
    ]
    clump(pts_wisp, .0075, th=.32, parts=parts, count=14, tip=1.6, min_f=.018)

# --- 3. Right chest lock (-X side) ---
for dx, dy, tz, w, curl in (
    ( .000,  .000, 1.045, .019,  .014),
    (-.012,  .008, 1.075, .017,  .010),
    ( .012,  .005, 1.025, .016, -.008),
    (-.005, -.006, 1.115, .014,  .012),
):
    pts = [
        (-.035, -.018, 1.528),
        (-.082 + dx * .3, -.044, 1.468),
        (-.091 + dx * .5, -.048, 1.385),
        (-.088 + dx * .8, -.054 + dy * .3, 1.310),
        (-.084 + dx, -.084 + dy * .2, 1.225),
        (-.088 + dx - curl * .5, -.096 + dy * .2, 1.130),
        (-.078 + dx + curl, -.092 + dy * .2, tz),
    ]
    clump(pts, w, th=.36, parts=parts, count=18, tip=1.65)

# --- 4. Left tied lock with Gold Clasp (+X side) ---
CLASP = (.076, -.078, 1.238)
for dx, dy, w in (
    ( .000,  .000, .018),
    ( .010,  .008, .016),
    (-.009,  .006, .016),
    ( .005, -.006, .014),
):
    pts = [
        (.035, -.018, 1.528),
        (.082 + dx * .4, -.044 + dy * .3, 1.468),
        (.091 + dx * .4, -.050 + dy * .3, 1.385),
        (.086 + dx * .3, -.060 + dy * .2, 1.310),
        (CLASP[0] + dx * .22, CLASP[1] + dy * .10, CLASP[2]),
    ]
    clump(pts, w, parts=parts, count=16, tip=6.0)

for dx, dy, tz, w, curl_x in (
    ( .000,  .000, 1.015, .018, -.012),
    ( .011,  .004, 1.045, .015,  .014),
    (-.010,  .003, 1.035, .015, -.015),
    ( .004, -.005, 1.080, .012,  .010),
):
    pts = [
        (CLASP[0], CLASP[1], CLASP[2] + .005),
        (CLASP[0] + dx * .5, CLASP[1] - .008 + dy, 1.202),
        (CLASP[0] + dx * 1.1, -.096 + dy, 1.145),
        (CLASP[0] + dx * 1.2 - curl_x * .4, -.098 + dy, 1.080),
        (CLASP[0] + dx * .8 + curl_x, -.092 + dy, tz),
    ]
    clump(pts, w, th=.42, parts=parts, count=18, tip=1.6)

# --- 5. DYNAMIC WIND-BLOWN BACK & SIDE LOCKS (MATCHING THE FIGURE PHOTO 100%!) ---
wind_locks = [
    # Tier 1: High sweeping crest locks
    [
        (0.02, 0.04, 1.515), (0.08, 0.06, 1.485), (0.16, 0.08, 1.435),
        (0.23, 0.09, 1.375), (0.28, 0.08, 1.325), (0.31, 0.06, 1.290)
    ],
    [
        (0.00, 0.06, 1.505), (0.06, 0.08, 1.470), (0.14, 0.11, 1.410),
        (0.22, 0.12, 1.340), (0.27, 0.11, 1.275), (0.30, 0.09, 1.230)
    ],
    [
        (-0.03, 0.07, 1.495), (0.03, 0.10, 1.450), (0.11, 0.13, 1.385),
        (0.19, 0.14, 1.315), (0.25, 0.13, 1.250), (0.28, 0.11, 1.190)
    ],
    [
        (0.04, 0.02, 1.525), (0.11, 0.04, 1.490), (0.19, 0.05, 1.430),
        (0.26, 0.06, 1.370), (0.30, 0.05, 1.330), (0.33, 0.03, 1.305)
    ],
    # Tier 2: Mid sweeping voluminous billowing locks
    [
        (0.05, 0.05, 1.465), (0.11, 0.07, 1.420), (0.19, 0.09, 1.350),
        (0.25, 0.10, 1.280), (0.29, 0.09, 1.215), (0.31, 0.07, 1.160)
    ],
    [
        (0.02, 0.08, 1.455), (0.08, 0.11, 1.400), (0.17, 0.13, 1.325),
        (0.23, 0.14, 1.250), (0.27, 0.13, 1.180), (0.29, 0.11, 1.120)
    ],
    [
        (-0.02, 0.09, 1.445), (0.05, 0.12, 1.385), (0.13, 0.15, 1.305),
        (0.20, 0.15, 1.220), (0.24, 0.14, 1.145), (0.26, 0.12, 1.080)
    ],
    [
        (-0.05, 0.08, 1.445), (0.01, 0.11, 1.385), (0.09, 0.14, 1.310),
        (0.16, 0.15, 1.230), (0.21, 0.14, 1.155), (0.24, 0.12, 1.095)
    ],
    [
        (-0.07, 0.06, 1.455), (-0.02, 0.09, 1.400), (0.06, 0.13, 1.330),
        (0.13, 0.14, 1.255), (0.18, 0.14, 1.185), (0.22, 0.12, 1.130)
    ],
    [
        (0.07, 0.04, 1.435), (0.14, 0.06, 1.380), (0.21, 0.07, 1.310),
        (0.26, 0.07, 1.240), (0.29, 0.06, 1.180), (0.30, 0.04, 1.130)
    ],
    # Tier 3: Lower cascading locks
    [
        (0.06, 0.06, 1.370), (0.12, 0.08, 1.310), (0.18, 0.10, 1.240),
        (0.22, 0.11, 1.170), (0.24, 0.10, 1.105), (0.25, 0.08, 1.045)
    ],
    [
        (0.01, 0.08, 1.360), (0.07, 0.11, 1.295), (0.14, 0.13, 1.225),
        (0.19, 0.13, 1.155), (0.21, 0.12, 1.090), (0.22, 0.10, 1.030)
    ],
    [
        (-0.03, 0.08, 1.355), (0.03, 0.11, 1.290), (0.10, 0.13, 1.220),
        (0.15, 0.14, 1.150), (0.18, 0.13, 1.080), (0.19, 0.11, 1.020)
    ],
    [
        (-0.06, 0.06, 1.365), (-0.01, 0.09, 1.300), (0.06, 0.12, 1.230),
        (0.11, 0.13, 1.160), (0.14, 0.13, 1.095), (0.16, 0.11, 1.040)
    ],
    # Tier 4: Right nape & back sweeps
    [
        (-0.08, 0.03, 1.400), (-0.04, 0.06, 1.340), (0.02, 0.09, 1.270),
        (0.07, 0.11, 1.200), (0.11, 0.11, 1.135), (0.13, 0.09, 1.080)
    ],
    [
        (-0.07, 0.04, 1.320), (-0.03, 0.07, 1.260), (0.02, 0.09, 1.200),
        (0.06, 0.10, 1.140), (0.09, 0.10, 1.080), (0.11, 0.08, 1.030)
    ],
    # Tier 5: Floating wind wisps & flicked tips
    [
        (0.03, 0.05, 1.470), (0.10, 0.07, 1.430), (0.19, 0.08, 1.370),
        (0.26, 0.08, 1.310), (0.31, 0.07, 1.270), (0.34, 0.05, 1.250)
    ],
    [
        (0.06, 0.07, 1.410), (0.14, 0.09, 1.350), (0.22, 0.11, 1.270),
        (0.27, 0.10, 1.200), (0.30, 0.08, 1.150), (0.32, 0.06, 1.110)
    ]
]

for l_pts in wind_locks:
    w = random.uniform(0.022, 0.034)
    clump(l_pts, w, th=0.35, parts=parts, count=22, tip=1.65)

# --- 6. Inner back curtain ---
curtain_rows = [
    (1.522, .035, .042, .022, .0008),
    (1.495, .070, .084, .024, .0014),
    (1.445, .084, .100, .026, .0022),
    (1.380, .088, .102, .028, .0026),
    (1.310, .094, .098, .028, .0030),
    (1.230, .102, .094, .030, .0035),
    (1.140, .110, .092, .032, .0040),
    (1.055, .108, .088, .034, .0042),
    (0.995, .092, .076, .036, .0030),
    (0.960, .052, .052, .038, .0012),
]
c_rings = []
N_CURT = 64
for z, rx, ry, y_min, amp in dense(curtain_rows, 36):
    row = []
    wind_x = 0.045 * max(0.0, (1.45 - z) / 0.45) ** 1.3
    for i in range(N_CURT):
        a = 2 * math.pi * i / N_CURT
        ca, sa = math.cos(a), math.sin(a)
        flute = amp * math.sin(13 * a) * max(sa, 0.0)
        px = wind_x + (rx + flute) * ca
        if sa >= 0:
            py = y_min + (ry - y_min + flute) * sa
        else:
            py = y_min - .005 * (-sa)
        row.append(Vector((px, py, z)))
    c_rings.append(row)
parts.append(mesh_from_rings("Hair_Curtain", c_rings, coll=hairc))

hair = join(parts, "Hair")
set_mats(hair, hmat)
subsurf(hair, 1, 1)
apply_all(hair)

# Scalp cap
head = bpy.data.objects["Head"]
cap_me = head.data.copy()
cap_me.name = "Hair_Scalp"
bm = bmesh.new()
bm.from_mesh(cap_me)
bmesh.ops.delete(
    bm,
    geom=[f for f in bm.faces if f.calc_center_median().z < 1.40
          or (f.calc_center_median().y < .018 and f.calc_center_median().z < 1.455)
          or abs(f.calc_center_median().x) > .074],
    context="FACES"
)
for v in bm.verts:
    v.co = Vector((v.co.x * 1.015, .002 + v.co.y * 1.015, 1.42 + (v.co.z - 1.42) * 1.015))
bm.to_mesh(cap_me)
bm.free()
cap = bpy.data.objects.new("Hair_Scalp", cap_me)
hairc.objects.link(cap)
set_mats(cap, hmat)
subsurf(cap, 1, 1)
apply_all(cap)


def bake_hair_vcol(ob):
    me = ob.data
    n = len(me.vertices)
    co = np.empty(n * 3, dtype=np.float64)
    nr = np.empty(n * 3, dtype=np.float64)
    me.vertices.foreach_get("co", co)
    me.vertex_normals.foreach_get("vector", nr)
    vx, vy, vz = co[::3], co[1::3], co[2::3]
    nx, ny, nz = nr[::3], nr[1::3], nr[2::3]

    tz = np.clip((vz - .92) / (1.53 - .92), 0.0, 1.0)
    rx, ry = vx, vy - .005
    rl = np.sqrt(rx * rx + ry * ry + 1e-8)
    out_dot = (nx * (rx / rl) + ny * (ry / rl))
    groove_ao = np.clip(0.55 - 0.55 * out_dot, 0.0, 0.28)
    part_ao = 0.16 * np.exp(-.5 * (vx / .012) ** 2) * np.clip((vz - 1.48) / .04, 0.0, 1.0)
    ao = np.clip(groove_ao + part_ao, 0.0, 0.32)

    w_pink = (1.0 - tz) ** 1.45
    w_crown = tz ** 1.25
    w_mid = np.maximum(0.0, 1.0 - w_pink - w_crown)
    norm_w = w_pink + w_mid + w_crown + 1e-8
    w_pink, w_mid, w_crown = w_pink / norm_w, w_mid / norm_w, w_crown / norm_w

    r = 0.806 * w_pink + 0.617 * w_mid + 0.715 * w_crown
    g = 0.380 * w_pink + 0.480 * w_mid + 0.658 * w_crown
    b = 0.515 * w_pink + 0.658 * w_mid + 0.791 * w_crown

    vcol = me.color_attributes.get("HairCol") or me.color_attributes.new(
        name="HairCol", type="FLOAT_COLOR", domain="POINT"
    )
    rgba = np.ones((n, 4), dtype=np.float32)
    rgba[:, 0] = np.clip(r * (1.0 - 0.80 * ao), 0.0, 1.0)
    rgba[:, 1] = np.clip(g * (1.0 - 1.05 * ao), 0.0, 1.0)
    rgba[:, 2] = np.clip(b * (1.0 - 0.85 * ao), 0.0, 1.0)
    vcol.data.foreach_set("color", rgba.ravel())
    me.update()


for ob in (hair, cap):
    bake_hair_vcol(ob)

if hmat and hmat.use_nodes:
    nt = hmat.node_tree
    bsdf = next((nd for nd in nt.nodes if nd.type == "BSDF_PRINCIPLED"), None)
    if bsdf:
        for nd in list(nt.nodes):
            if nd != bsdf and nd.type != "OUTPUT_MATERIAL":
                nt.nodes.remove(nd)
        attr = nt.nodes.new("ShaderNodeVertexColor")
        attr.layer_name = "HairCol"
        nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])

result = {"tris": stats([hair, cap])}
