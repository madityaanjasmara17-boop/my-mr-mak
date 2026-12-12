# One-piece base mannequin in seamless anime skin colour (#F4DAD0):
# head, ears, neck, arms, detailed hands (fingernails + curved Bezier palm lines),
# silky-smooth curvy torso/waist/pelvis/glutes (zero hip seam), shapely legs,
# and detailed feet with 5 plump, closely-nestled anime toes & toenails.
import numpy as np

for nm in ("Mannequin_Core", "Mannequin_Post_L", "Mannequin_Post_R"):
    o = bpy.data.objects.get(nm)
    if o:
        bpy.data.objects.remove(o, do_unlink=True)
old = bpy.data.materials.get("Mannequin_Wood")
if old:
    bpy.data.materials.remove(old)

basec = clear_coll("BASE")
mat = pbr("Base_Plain", "#F4DAD0", rough=.48, coat=.04, sss=.18)
skin_mat = bpy.data.materials.get("Skin") or pbr("Skin", "#F4DAD0", rough=0.48, coat=0.04, sss=0.18)
dg = bpy.context.evaluated_depsgraph_get()
parts = []
for nm in ("Head", "Body_Neck_Shoulders", "Body_Arm_L", "Body_Arm_R", "Body_Leg_L", "Body_Leg_R"):
    src = bpy.data.objects[nm]
    me = bpy.data.meshes.new_from_object(src.evaluated_get(dg))
    ob = bpy.data.objects.new("Base_part", me)
    basec.objects.link(ob)
    parts.append(ob)


def _gauss(v, c, s):
    return math.exp(-.5 * ((v - c) / s) ** 2)


def _asym_gauss(v, c, s_neg, s_pos):
    s = s_pos if v >= c else s_neg
    return math.exp(-.5 * ((v - c) / s) ** 2)


# 1. Continuous C2-smooth anatomical torso + waist + pelvis + glutes (z = 1.210 .. 0.716)
# Pure elliptical cross-sections (power = 2.0) in the waist/abdomen/pelvis so there is ZERO boxiness!
torso_keys = [
    (1.210, .1150, .0540, .0550,  .0010),  # shoulder yoke join
    (1.186, .1060, .0570, .0600,  .0010),  # upper chest / armpit fold
    (1.155, .1010, .0600, .0660,  .0020),  # upper bust ribcage
    (1.115, .0995, .0610, .0675,  .0020),  # mid bust ribcage
    (1.068, .0865, .0575, .0595,  .0010),  # underbust ribcage
    (1.036, .0760, .0555, .0495, -.0005),  # lower ribs tapering smoothly inward
    (1.006, .0705, .0545, .0415, -.0020),  # narrowest hourglass waist + lumbar arch
    (0.972, .0795, .0575, .0460, -.0020),  # upper waist flare
    (0.932, .0955, .0615, .0535, -.0010),  # navel / high hip transition
    (0.885, .1125, .0635, .0625,  .0010),  # iliac crest swell
    (0.835, .1240, .0640, .0700,  .0020),  # upper pelvis / glute fullness
    (0.790, .1280, .0630, .0725,  .0025),  # widest hip curve
    (0.750, .1245, .0610, .0650,  .0028),  # lower pelvis blending smoothly into upper thighs
    (0.728, .0820, .0490, .0510,  .0030),  # lower pubic / subgluteal curve
    (0.716, .0150, .0310, .0330,  .0030),  # narrow rounded perineal arch between inner thighs
]
N_TORSO = 144
torso_rings = []
for z, rx, yf, yb, cy in dense(torso_keys, 128):
    pts = []
    for i in range(N_TORSO):
        a = 2 * math.pi * i / N_TORSO
        ca, sa = math.cos(a), math.sin(a)
        px = rx * ca
        ry = yf if sa < 0 else yb
        py = cy + ry * sa
        ax = abs(px)

        if sa < 0:
            front_w = (-sa) ** 1.20
            bx = _asym_gauss(ax, .044, .032, .040)
            bz = _asym_gauss(z, 1.112, .027, .048)
            bridge = .0095 * _gauss(ax, 0.0, .020) * _asym_gauss(z, 1.112, .025, .042) * front_w
            bust = .0305 * bx * bz * front_w + bridge
            z_fold = 1.063 + .014 * min(1.5, ((ax - .044) / .040) ** 2)
            underbust = -.0032 * _gauss(z, z_fold, .0095) * _asym_gauss(ax, .044, .028, .036) * front_w
            px += math.copysign(.0048 * _gauss(ax, .082, .020) * _asym_gauss(z, 1.114, .026, .036) * (-sa), px)

            belly = .0045 * _gauss(ax, 0.0, .048) * _asym_gauss(z, .890, .078, .056) * front_w
            linea = -.0010 * _gauss(ax, 0.0, .0075) * _gauss(z, 1.002, .042) * front_w
            navel_pit = -.0028 * _gauss(ax, 0.0, .0042) * _asym_gauss(z, .942, .0058, .0072) * front_w
            navel_hood = .0007 * _gauss(ax, 0.0, .0055) * _gauss(z, .951, .0045) * front_w
            oblique = -.0010 * _gauss(ax, .046, .014) * _gauss(z, .985, .045) * front_w

            py -= (bust + underbust + belly + linea + navel_pit + navel_hood + oblique)
        else:
            back_w = (sa) ** 1.25
            spine = -.0034 * _gauss(ax, 0.0, .0085) * _gauss(z, 1.045, .120) * back_w
            erector = .0020 * _gauss(ax, .022, .012) * _gauss(z, 1.020, .095) * back_w
            gx = _asym_gauss(ax, .050, .034, .046)
            gz = _asym_gauss(z, .806, .038, .054)
            glute = .0300 * gx * gz * back_w
            cleft_z = 1.0 / (1.0 + math.exp((z - .878) / .012)) * (1.0 / (1.0 + math.exp((.730 - z) / .010)))
            cleft = -.0185 * _gauss(ax, 0.0, .0115) * cleft_z * back_w

            py += (spine + erector + glute + cleft)

        pts.append(Vector((px, py, z)))
    torso_rings.append(pts)

parts.append(mesh_from_rings("Base_part", torso_rings, coll=basec))

# 2. Full, shapely thighs (z = 0.825 .. 0.475) whose upper front surface (z > 0.62)
# blends into the EXACT torso_keys front ellipse (rx(z), yf(z), cy(z)) so there is
# ZERO two-cylinder cap bulge at z = 0.75 AND ZERO horizontal line at z = 0.825!
def _pelvis_exact_front_y(ax, z):
    """Exact front pelvis ellipse matching torso_keys at height z."""
    if z >= .835:
        rx_p, yf_p, cy_p = .1240, .0640, .0020
    elif z >= .790:
        t = (z - .790) / (.835 - .790)
        rx_p = .1280 + t * (.1240 - .1280)
        yf_p = .0630 + t * (.0640 - .0630)
        cy_p = .0025 + t * (.0020 - .0025)
    else:
        t = max(0.0, (z - .730) / (.790 - .730))
        rx_p = .1255 + t * (.1280 - .1255)
        yf_p = .0615 + t * (.0630 - .0615)
        cy_p = .0025
    ratio = min(0.998, ax / max(rx_p, 1e-4))
    return cy_p - yf_p * math.sqrt(max(0.0, 1.0 - ratio * ratio))


thigh_keys = [
    (.825, .0585, .0610, .0565, .0022),  # inside pelvis (1.5 mm inside torso_rings at z=0.825)
    (.785, .0630, .0642, .0615, .0025),  # upper hip/thigh blend
    (.735, .0650, .0638, .0615, .0028),  # full upper thigh
    (.685, .0648, .0610, .0598, .0022),  # upper-mid thigh staying full
    (.625, .0638, .0550, .0555, .0022),  # mid thigh
    (.555, .0622, .0465, .0490, .0055),  # lower-mid thigh tapering toward knee
    (.508, .0610, .0398, .0425, .0095),  # above knee
    (.475, .0605, .0365, .0395, .0130),  # tapered knee matching Body_Leg_L/R
]
N_THIGH = 64
LEG_X = 0.062
for side in (1, -1):
    t_rings = []
    for z, cx, rx, ry, cy in dense(thigh_keys, 72):
        pts = []
        # Taper top cap slightly inward above z = 0.80 so the cap edge at z = 0.825 sits 1.5 mm inside torso_rings!
        top_inset = .0018 * max(0.0, (z - .795) / .030) ** 2
        for i in range(N_THIGH):
            a = 2 * math.pi * i / N_THIGH
            ca, sa = math.cos(a), math.sin(a)
            px = side * cx + (rx - top_inset) * ca
            py = cy + (ry - top_inset) * sa
            inward = (side * ca) < 0
            if inward and .56 < z < .735:
                adductor = .0028 * _gauss(z, .675, .048) * (abs(ca) ** 1.3)
                px -= side * adductor
                if side * px < .0025:
                    px = side * .0025
            if inward and z > .725 and sa > 0:
                min_x = .018 * min(1.0, (z - .725) / .042)
                if side * px < min_x:
                    px = side * min_x
            # Unify front of thigh (sa < 0, z > 0.62) with exact pelvis front surface -> ZERO thigh cap bulge!
            if sa < 0 and z > .620:
                ax = abs(px)
                u = min(1.0, max(0.0, (z - .620) / (.745 - .620)))
                w_p = u * u * (3.0 - 2.0 * u) * ((-sa) ** 0.68)
                y_pf = _pelvis_exact_front_y(ax, z) + top_inset
                py = py * (1.0 - w_p) + y_pf * w_p
            pts.append(Vector((px, py, z)))
        t_rings.append(pts)
    parts.append(mesh_from_rings("Base_part", t_rings, coll=basec))

base = join(parts, "Base_Mannequin")
base.data.materials.clear()
add_mod(base, "REMESH", "Fuse", mode="VOXEL", voxel_size=.0014)
apply_all(base)

# 3. Silky-smooth component joins & waist/hip/pelvis surface
n = len(base.data.vertices)
co = np.empty(n * 3, dtype=np.float64)
base.data.vertices.foreach_get("co", co)
x, y, z = np.abs(co[::3]), co[1::3], co[2::3]


def bell(v, c, s):
    return np.exp(-.5 * ((v - c) / s) ** 2)


w = bell(x, .120, .030) * bell(z, 1.195, .042)  # shoulder into arm
w = np.maximum(w, .72 * bell(z, 1.192, .016) * (x < .108))  # yoke into upper chest
w = np.maximum(w, .85 * bell(z, 1.300, .022) * (x < .058) * (y > -.038))  # neck into skull/jaw
# Broad, silky-smooth waist + hip + pelvis + thigh-top smoothing (z = 0.66 .. 1.04)
cleft_protect = 1.0 - .90 * bell(x, 0.0, .015) * (y > .02)
crotch_protect = 1.0 - .82 * bell(x, 0.0, .009) * (z < .720)
navel_protect = 1.0 - .78 * bell(x, 0.0, .008) * bell(z, .942, .010) * (y < -.03)
waist_hip_smooth = .96 * (bell(z, .755, .095) + .55 * bell(z, .920, .085)) * (x < .142) * cleft_protect * crotch_protect * navel_protect
w = np.maximum(w, np.clip(waist_hip_smooth, 0.0, 0.96))
w = np.maximum(w, .82 * bell(z, .485, .028) * (x < .12))  # thigh into lower leg at knee
# Smooth anterior ankle into instep (z = 0.038 .. 0.095, y > -0.055), protecting the 5 toes at y < -0.058!
w = np.maximum(w, .75 * bell(z, .062, .024) * (y > -.052) * (x < .10))
# Smooth palm-to-finger web & thumb-web transition (x = 0.545 .. 0.614), stopping before finger shafts (x > 0.618)
w = np.maximum(w, .45 * bell(x, .588, .022) * (x < .616) * (z > 1.15) * (z < 1.25))
# Strictly zero smoothing on finger shafts/tips (x > 0.618), toes (y < -0.056, z < 0.042), and face
w = np.where((x > .618) | ((z < .042) & (y < -.056)) | ((z > 1.315) & (y < -.025)), 0.0, w)

soft = base.vertex_groups.new(name="Soft")
for i, v in enumerate(w):
    if v > .01:
        soft.add([i], float(v), "REPLACE")
add_mod(base, "SMOOTH", "Soften", factor=.82, iterations=45, vertex_group="Soft")
apply_all(base)
base.vertex_groups.clear()

# 4. Crisp post-remesh anatomical details across torso, hands (fingernails + curved Bezier palm lines),
# feet (5 toes + toenails), and head/ears!
base.data.vertices.foreach_get("co", co)
vx, vy, vz = co[::3].copy(), co[1::3].copy(), co[2::3].copy()
ax = np.abs(vx)

# 4A. Torso & Pelvis: soft underbust, cleavage, sculpted navel, subtle curved iliac hint, glute cleft & fold
front_m = np.clip(-vy / .055, 0.0, 1.2) * (vy < -.015) * (ax < .115)
z_fold = 1.063 + .014 * np.minimum(1.5, ((ax - .044) / .040) ** 2)
underbust_w = bell(vz, z_fold, .0085) * bell(ax, .044, .030) * front_m
cleavage_w = bell(ax, 0.0, .014) * bell(vz, 1.110, .032) * front_m
vy += .0024 * underbust_w
vy += .0015 * cleavage_w

# Vertical-oval navel with soft upper hood + ultra-subtle curved iliac contour (NO harsh V-trench!)
navel_w = bell(ax, 0.0, .0042) * bell(vz, .942, .0062) * front_m
navel_hood_w = bell(ax, 0.0, .0055) * bell(vz, .950, .0045) * front_m
vy += .0024 * navel_w - .0007 * navel_hood_w
z_iliac = .732 + 0.90 * ax + 4.5 * (ax ** 2)
inguinal_w = bell(vz, z_iliac, .022) * bell(ax, .058, .020) * (ax > .028) * (ax < .092) * front_m
vy += .00028 * inguinal_w

# Back intergluteal cleft & curved subgluteal fold
back_m = np.clip(vy / .055, 0.0, 1.2) * (vy > .015) * (ax < .12)
cleft_band = (1.0 / (1.0 + np.exp((vz - .878) / .010))) * (1.0 / (1.0 + np.exp((.732 - vz) / .009)))
cleft_w = bell(ax, 0.0, .0095) * cleft_band * back_m
vy -= .0088 * cleft_w
z_sub = .740 + .012 * np.minimum(1.5, ((ax - .048) / .046) ** 2)
subglute_w = bell(vz, z_sub, .0090) * bell(ax, .048, .034) * back_m
vy -= .0054 * subglute_w


def _bezier_d2(px, py, p0, p1, p2, steps=18):
    d2_min = np.full_like(px, 1e9)
    ts = np.linspace(0.0, 1.0, steps)
    bx = (1 - ts) ** 2 * p0[0] + 2 * (1 - ts) * ts * p1[0] + ts ** 2 * p2[0]
    by = (1 - ts) ** 2 * p0[1] + 2 * (1 - ts) * ts * p1[1] + ts ** 2 * p2[1]
    for i in range(steps - 1):
        x0, y0, x1, y1 = bx[i], by[i], bx[i + 1], by[i + 1]
        dx, dy = x1 - x0, y1 - y0
        l2 = max(dx * dx + dy * dy, 1e-12)
        t = np.clip(((px - x0) * dx + (py - y0) * dy) / l2, 0.0, 1.0)
        d2 = (px - (x0 + t * dx)) ** 2 + (py - (y0 + t * dy)) ** 2
        d2_min = np.minimum(d2_min, d2)
    return d2_min


# 4B. Post-remesh Hand Sculpt on Base_Mannequin (fingernails, knuckles, tendons, curved Bezier palm lines)
nail_tint_mask = np.zeros(n, dtype=np.float32)
hand_crease_mask = np.zeros(n, dtype=np.float32)

hm = ax > .510
if np.any(hm):
    hx = ax[hm]
    hy = vy[hm]
    hz = vz[hm]
    hdz = hz - ARM_Z
    hdorsal = np.clip(hdz / .006, 0.0, 1.0)
    hpalmar = np.clip(-hdz / .006, 0.0, 1.0)
    h_nail = np.zeros_like(hx)
    h_crease = np.zeros_like(hx)

    def _seg_d2(px, py, x0, y0, x1, y1):
        dx, dy = x1 - x0, y1 - y0
        l2 = max(dx * dx + dy * dy, 1e-12)
        t = np.clip(((px - x0) * dx + (py - y0) * dy) / l2, 0.0, 1.0)
        return (px - (x0 + t * dx)) ** 2 + (py - (y0 + t * dy)) ** 2, t

    hz += .0014 * bell(hx, .534, .009) * bell(hy, .016, .007) * hdorsal
    for y0, dy_t, ln, ry0, _, _ in (
        (-.0252, -.0095, .0640, .0068, .88,  .0004),
        (-.0084, -.0018, .0710, .0072, .88,  .0012),
        ( .0084,  .0052, .0655, .0068, .88,  .0007),
        ( .0244,  .0115, .0520, .0059, .88, -.0005),
    ):
        d2, t_seg = _seg_d2(hx, hy, .548, y0 * .52, .610, y0)
        hz += .00065 * np.exp(-.5 * d2 / (.0026 ** 2)) * hdorsal * (0.35 + 0.65 * t_seg)
        hz += .0012 * bell(hx, .610, .0065) * bell(hy, y0, .0055) * hdorsal

        fx0, fy0 = .612, y0
        fx1, fy1 = .612 + ln, y0 + dy_t
        fdx, fdy = fx1 - fx0, fy1 - fy0
        fl = math.hypot(fdx, fdy)
        ux, uy = fdx / fl, fdy / fl
        nx, ny = -uy, ux
        ft = ((hx - fx0) * ux + (hy - fy0) * uy) / fl
        flat = (hx - fx0) * nx + (hy - fy0) * ny
        in_f = (ft > -.02) & (ft < 1.02) & (np.abs(flat) < ry0 * 1.15)

        pip_d = (bell(ft, .372, .015) + bell(ft, .392, .015)) * bell(flat, 0.0, ry0 * .65) * hdorsal * in_f
        dip_d = bell(ft, .680, .015) * bell(flat, 0.0, ry0 * .60) * hdorsal * in_f
        hz -= .00042 * (pip_d + 0.8 * dip_d)
        h_crease += 0.25 * (pip_d + 0.8 * dip_d)

        mcp_p = bell(ft, .035, .016) * bell(flat, 0.0, ry0 * .75) * hpalmar * in_f
        pip_p = bell(ft, .380, .015) * bell(flat, 0.0, ry0 * .70) * hpalmar * in_f
        dip_p = bell(ft, .680, .015) * bell(flat, 0.0, ry0 * .65) * hpalmar * in_f
        hz += .00055 * (mcp_p + pip_p + dip_p)
        h_crease += 0.38 * (mcp_p + pip_p + dip_p)

        # Fingernail plate & cuticle groove
        nu = (ft - 0.885) / 0.095
        nv = flat / max(ry0 * 0.56, 1e-5)
        rn = np.sqrt(nu * nu + nv * nv + 1e-8)
        n_plate = (1.0 / (1.0 + np.exp((rn - 0.92) / 0.07))) * hdorsal * (ft > 0.76) * in_f
        n_groove = bell(rn, 0.95, 0.08) * (nu < 0.74) * hdorsal * (ft > 0.75) * in_f
        hz += (.00068 * n_plate - .00052 * n_groove)
        h_nail = np.maximum(h_nail, n_plate)
        h_crease += 0.55 * n_groove

    # Thumb nail & crease
    th_x0, th_y0, th_x1, th_y1 = .586, -.037, .613, -.054
    tdx, tdy = th_x1 - th_x0, th_y1 - th_y0
    tfl = math.hypot(tdx, tdy)
    tux, tuy = tdx / tfl, tdy / tfl
    tnx, tny = -tuy, tux
    t_ft = ((hx - th_x0) * tux + (hy - th_y0) * tuy) / tfl
    t_flat = (hx - th_x0) * tnx + (hy - th_y0) * tny
    th_d = np.clip((hz - (ARM_Z - .0055)) / .0045, 0.0, 1.0) * (hy < -.032)
    th_nu = (t_ft - 0.74) / 0.21
    th_nv = t_flat / 0.0046
    th_rn = np.sqrt(th_nu * th_nu + th_nv * th_nv + 1e-8)
    th_plate = (1.0 / (1.0 + np.exp((th_rn - 0.92) / 0.08))) * th_d * (t_ft > 0.46)
    th_groove = bell(th_rn, 0.95, 0.09) * (th_nu < 0.72) * th_d * (t_ft > 0.44)
    hz += (.00065 * th_plate - .00048 * th_groove)
    h_nail = np.maximum(h_nail, th_plate)
    h_crease += 0.55 * th_groove

    # 3 Curved Bezier Palmar Lines (Life Line, Head Line, Heart Line) + Wrist Flexion Creases
    d2_life = _bezier_d2(hx, hy, (.604, -.022), (.586, -.002), (.556, -.005))
    d2_head = _bezier_d2(hx, hy, (.603, -.020), (.594, -.001), (.582,  .018))
    d2_heart = _bezier_d2(hx, hy, (.592,  .028), (.602,  .008), (.608, -.010))
    life_l = np.exp(-.5 * d2_life / (.00080 ** 2)) * hpalmar
    head_l = np.exp(-.5 * d2_head / (.00080 ** 2)) * hpalmar
    heart_l = np.exp(-.5 * d2_heart / (.00080 ** 2)) * hpalmar
    wrist_l = (bell(hx, .545, .0012) + 0.65 * bell(hx, .539, .0012)) * bell(hy, 0.0, .015) * hpalmar
    palm_lines = np.clip(life_l + head_l + heart_l + 0.65 * wrist_l, 0.0, 1.15)
    hz += .00048 * palm_lines
    h_crease += 0.48 * palm_lines

    vz[hm] = hz
    nail_tint_mask[hm] = np.clip(h_nail, 0.0, 1.0)
    hand_crease_mask[hm] = np.clip(h_crease, 0.0, 1.1)

# 4C. Post-remesh Foot & 5 Plump Anime Toes Sculpt on Base_Mannequin (toenails + PIP toe joint creases)
fm = (vz < .042) & (vy < -.056)
if np.any(fm):
    fx = ax[fm]
    fy = vy[fm]
    fz = vz[fm]
    f_dorsal = np.clip((fz - .019) / .004, 0.0, 1.0)
    f_nail = np.zeros_like(fx)
    f_crease = np.zeros_like(fx)

    for dx0, dx1, y0, ln, trx, trz, z0 in (
        (-.0215, -.0222, -.074, .0215, .0068, .0060, .0220),
        (-.0078, -.0080, -.073, .0195, .0049, .0048, .0218),
        ( .0030,  .0032, -.070, .0175, .0046, .0045, .0214),
        ( .0128,  .0132, -.066, .0150, .0044, .0042, .0208),
        ( .0216,  .0222, -.061, .0120, .0041, .0039, .0200),
    ):
        tx0, ty0 = LEG_X + dx0, y0
        tx1, ty1 = LEG_X + dx1, y0 - ln
        tdx, tdy = tx1 - tx0, ty1 - ty0
        tfl = math.hypot(tdx, tdy)
        tux, tuy = tdx / tfl, tdy / tfl
        tnx, tny = -tuy, tux
        tft = ((fx - tx0) * tux + (fy - ty0) * tuy) / tfl
        tflat = (fx - tx0) * tnx + (fy - ty0) * tny
        in_t = (tft > -.02) & (tft < 1.02) & (np.abs(tflat) < trx * 1.15)

        t_pip = bell(tft, .46, .04) * bell(tflat, 0.0, trx * .65) * f_dorsal * in_t
        fz -= .00032 * t_pip
        f_crease += 0.28 * t_pip

        tnu = (tft - 0.82) / 0.14
        tnv = tflat / max(trx * 0.58, 1e-5)
        trn = np.sqrt(tnu * tnu + tnv * tnv + 1e-8)
        tn_plate = (1.0 / (1.0 + np.exp((trn - 0.90) / 0.09))) * f_dorsal * (tft > 0.65) * in_t
        tn_groove = bell(trn, 0.95, 0.10) * (tnu < 0.72) * f_dorsal * (tft > 0.63) * in_t
        fz += (.00050 * tn_plate - .00038 * tn_groove)
        f_nail = np.maximum(f_nail, tn_plate)
        f_crease += 0.48 * tn_groove

    vz[fm] = fz
    nail_tint_mask[fm] = np.maximum(nail_tint_mask[fm], np.clip(f_nail, 0.0, 1.0))
    hand_crease_mask[fm] = np.maximum(hand_crease_mask[fm], np.clip(f_crease, 0.0, 1.1))

co[::3], co[1::3], co[2::3] = vx, vy, vz
base.data.vertices.foreach_set("co", co)
base.data.update()

# 5. Sculpt landmarks: spine, shoulder blades, dimples of Venus, knees
ops = [
    ((0, .066, 1.185), (0, .042, .910), (.007, .028, .020), -.0024),  # spine groove
]
for s in (1, -1):
    ops += [
        ((s * .046, .066, 1.165), (s * .062, .062, 1.105), (.018, .020, .018), .0038),  # shoulder blade
        ((s * .028, .054, .895), (s * .028, .054, .895), (.008, .010, .008), -.0020),  # sacral dimple of Venus
        ((s * .0605, -.027, .492), (s * .0605, -.027, .492), (.016, .012, .016), .0038),  # kneecap (patella)
        ((s * .0605, -.029, .465), (s * .0605, -.029, .465), (.014, .010, .008), -.0016),  # under kneecap
        ((s * .0605, .050, .488), (s * .0605, .050, .488), (.017, .012, .016), -.0036),  # popliteal hollow (back of knee)
    ]
sculpt(base, ops)

# 6. Targeted clearance inset ONLY under the tight blouse/sleeves & 0.5 mm under Head/BODY
# so hands (|x| > 0.44), ears (|x| > 0.072, z = 1.33..1.40), and feet/toes stay at full volume!
base.data.vertices.foreach_get("co", co)
vx, vy, vz = co[::3], co[1::3], co[2::3]
ax = np.abs(vx)
blouse_zone = (1.0 / (1.0 + np.exp(-(vz - 1.03) / .012))) * (1.0 / (1.0 + np.exp((vz - 1.24) / .012))) * (1.0 / (1.0 + np.exp((ax - .40) / .015)))
blouse_front = .55 * bell(vz, 1.200, .015) * (vy < -.02) * (ax < .085)
ear_protect = 1.0 - .95 * (ax > .070) * (vz > 1.33) * (vz < 1.405)
skin_overlap = 0.22 * (
    (1.0 / (1.0 + np.exp(-(vz - 1.185) / .008))) * ear_protect
    + (1.0 / (1.0 + np.exp((vz - .488) / .015)))
)
w_inset = np.maximum(blouse_zone + blouse_front, skin_overlap)

ins_vg = base.vertex_groups.new(name="InsetVG")
for i, v in enumerate(np.clip(w_inset, 0.0, 1.8)):
    if v > .005:
        ins_vg.add([i], float(v / 1.8), "REPLACE")
add_mod(base, "DISPLACE", "Inset", strength=-.0025, mid_level=0.0, direction="NORMAL", vertex_group="InsetVG")
apply_all(base)
base.vertex_groups.clear()

# 7. Bake warm skin-tone anatomical crease AO + ear concha shadow + palm lines + fingernail/toenail pink tint
ear_ao = 0.28 * bell(vz, 1.365, .014) * bell(vy, .005, .007) * (ax > .072) * (vz > 1.335) * (vz < 1.398)
crotch_ao = bell(ax, 0.0, .014) * bell(vz, .718, .032)
waist_ao = .20 * bell(vz, 1.008, .048) * bell(ax, .062, .024)
spine_ao = .40 * bell(ax, 0.0, .010) * bell(vz, 1.045, .120) * (vy > .02)
knee_ao = .30 * (bell(vz, .465, .014) * (vy < -.01) + bell(vz, .488, .016) * (vy > .02)) * bell(ax, .0605, .020)
ao_darken = np.clip(
    .24 * underbust_w + .16 * cleavage_w + .26 * navel_w + .025 * inguinal_w
    + .28 * cleft_w + .24 * subglute_w + .18 * crotch_ao + waist_ao + spine_ao + knee_ao
    + ear_ao + .18 * hand_crease_mask,
    0.0, .34
).astype(np.float32)

vcol = base.data.color_attributes.get("CreaseAO") or base.data.color_attributes.new(
    name="CreaseAO", type="FLOAT_COLOR", domain="POINT"
)
v_rgba = np.ones((n, 4), dtype=np.float32)
# Linear RGB of #F4DAD0 is (0.904, 0.708, 0.638); warm peach-rose crease shading + soft glossy pink nail plate tint
v_rgba[:, 0] = 0.904 * (1.0 - 0.72 * ao_darken) + 0.035 * nail_tint_mask
v_rgba[:, 1] = 0.708 * (1.0 - 1.04 * ao_darken) - 0.045 * nail_tint_mask
v_rgba[:, 2] = 0.638 * (1.0 - 1.14 * ao_darken) - 0.025 * nail_tint_mask
v_rgba[:, :3] = np.clip(v_rgba[:, :3], 0.0, 1.0)
vcol.data.foreach_set("color", v_rgba.ravel())

if mat and mat.use_nodes:
    nt = mat.node_tree
    bsdf = next((nd for nd in nt.nodes if nd.type == "BSDF_PRINCIPLED"), None)
    if bsdf:
        for nd in list(nt.nodes):
            if nd != bsdf and nd.type != "OUTPUT_MATERIAL":
                nt.nodes.remove(nd)
        attr = nt.nodes.new("ShaderNodeVertexColor")
        attr.layer_name = "CreaseAO"
        nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])

base.data.shade_smooth()
set_mats(base, mat)
base.data.update()

result = {"tris": stats([base]), "dims": [round(v, 3) for v in base.dimensions]}
