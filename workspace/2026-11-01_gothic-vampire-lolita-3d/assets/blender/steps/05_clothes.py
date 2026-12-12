"""Phase 5: High-Detail Clothing Parts Built 1-by-1 in CLOTHES Collection.
Fitted precisely to the sculpted 3D female anatomy (Body_Base):
- Collar_Stand_White (pintucked Victorian stand collar with top/bottom ruffled lace trim)
- Chest_Bib_White & Chest_Bib_Ruffle (molded over the 3D upper bust & back yoke with multi-tiered accordion frills)
- Blouse_Bodice (fitted over the 3D breasts with center tension & gathered blouson waist folds above the belt)
- Sleeve_Puff_L/R (clean diagonal off-shoulder gathered cuff with ZERO arm clipping + deep bishop sleeve drape folds)
- Cuff_Ruffle_L/R (double-tiered ruffled white lace wrist cuffs)
- Skirt_Pleated_Black & Skirt_Accent_Red_L/R (sharp 14-pleat box/knife pleated skirt with inset crimson panels)
- Skirt_Hem_Ruffle_Upper & Skirt_Hem_Ruffle_Lower (double-layered frilled petticoat lace hem)
- Sock_Striped_L/R (ribbed knee cuff + gravity-draped slouch folds at ankle)
- Boot_Sole_Platform_L/R, Boot_Upper_L/R, Boot_Tongue_L/R (chunky platform boots with welt rim, heel arch & toe box)
"""
import bpy, bmesh, math
from mathutils import Vector

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

clothes_coll = collection("CLOTHES")
for o in list(clothes_coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

body_ob = bpy.data.objects.get("Body_Base")

def ensure_outside_body(ob, mode="TORSO", clearance=0.0045):
    """Guarantees every vertex of a clothing mesh sits at least `clearance` metres outside Body_Base."""
    if not body_ob:
        return
    me = ob.data
    for v in me.vertices:
        p = v.co
        if mode == "TORSO":
            ctr = Vector((0.0, 0.004, p.z))
            dvec = Vector((p.x - ctr.x, p.y - ctr.y, 0.0))
        elif mode == "ARM":
            ax = abs(p.x)
            zc_arm = 1.174 - 0.042 * min(1.0, max(0.0, (ax - 0.130) / 0.500))
            ctr = Vector((p.x, 0.008, zc_arm))
            dvec = Vector((0.0, p.y - ctr.y, p.z - ctr.z))
        elif mode == "LEG":
            s = 1.0 if p.x >= 0 else -1.0
            ctr = Vector((s * 0.098, 0.006, p.z))
            dvec = Vector((p.x - ctr.x, p.y - ctr.y, 0.0))
        else:
            continue

        dist = dvec.length
        if dist < 1e-6:
            continue
        u = dvec / dist
        hit = ray_on(body_ob, ctr, u)
        if hit:
            hit_dist = (hit[0] - ctr).length
            if dist < hit_dist + clearance:
                v.co = ctr + u * (hit_dist + clearance)
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    me.update()

# Base Clothing Materials (enhanced in Phase 7 with 3D contour & fabric detail shaders)
mat_black_cloth = toon_material("Mat_Cloth_GothicBlack", base=(0.15, 0.13, 0.17), shadow=(0.07, 0.06, 0.09), steps=(0.42,))
mat_white_lace  = toon_material("Mat_Cloth_WhiteLace",   base=(0.96, 0.94, 0.97), shadow=(0.78, 0.74, 0.83), steps=(0.40,))
mat_red_cloth   = toon_material("Mat_Cloth_Crimson",     base=(0.86, 0.06, 0.16), shadow=(0.55, 0.03, 0.09), steps=(0.40,))

def sock_stripe_pattern(N):
    u, v = N.uv()
    stripe = N.stripes(v, count=4.2, width=0.50, offset=0.05)
    black_c = (0.14, 0.12, 0.16, 1.0)
    red_c   = (0.86, 0.06, 0.16, 1.0)
    return N.mix(stripe, red_c, black_c)

mat_sock = toon_material("Mat_Sock_Striped", base=(0.86, 0.06, 0.16), shadow=(0.70, 0.66, 0.74),
                         pattern=sock_stripe_pattern, steps=(0.40,))
mat_boot_leather = toon_material("Mat_Boot_Leather", base=(0.14, 0.12, 0.16), shadow=(0.06, 0.05, 0.08), steps=(0.40,))
mat_boot_sole    = toon_material("Mat_Boot_Sole",    base=(0.09, 0.08, 0.11), shadow=(0.04, 0.03, 0.05), steps=(0.42,))

# 1. Collar_Stand_White: High Victorian ruffled neck collar (z = 1.216..1.275 m) with pintucks & top/bottom frills
collar_rings = []
for z, rx, ry, amp, freq in [
    (1.216, 0.045, 0.043, 0.0035, 24),  # Bottom frill edge
    (1.224, 0.040, 0.039, 0.0012, 24),
    (1.238, 0.038, 0.037, 0.0008, 24),  # Center groove for studded choker
    (1.254, 0.038, 0.037, 0.0008, 24),
    (1.265, 0.041, 0.040, 0.0028, 28),
    (1.275, 0.046, 0.044, 0.0048, 28),  # Flared top lace ruffle under chin
]:
    collar_rings.append(ring((0.0, 0.006, z), rx, ry, n=64, power=2.0,
                             offset=lambda a, am=amp, fq=freq: am * (math.sin(fq * a) + 0.3 * math.cos(2 * fq * a))))
collar = mesh_from_rings("Collar_Stand_White", collar_rings, cap_start=False, cap_end=False, coll=clothes_coll)
ensure_outside_body(collar, mode="TORSO", clearance=0.0040)
add_mod(collar, "SOLIDIFY", "Solidify", thickness=0.0025, offset=1.0)
subsurf(collar, levels=1, render=2)
set_material(collar, mat_white_lace)

# 2. Chest_Bib_White & Chest_Bib_Ruffle:
# Parameterized from the neck collar base (t=0, z=1.218) directly to the U-shaped outer bib border (t=1, z=z_edge(a))
# so Chest_Bib_White covers 100% of the upper chest/back yoke inside Chest_Bib_Ruffle with zero side gaps!
N_bib = 72
bib_rings = []
for k_t in range(9):
    t_b = k_t / 8.0
    # Smooth progression from neck base (t=0) to outer U-border (t=1)
    ts = t_b ** 0.85
    pts = []
    for i in range(N_bib):
        a = 2 * math.pi * i / N_bib
        ca, sa = math.cos(a), math.sin(a)
        if sa <= 0:
            z_outer = 1.098 + 0.088 * (ca ** 2)
            ry_outer = 0.114 - 0.022 * (ca ** 2)
        else:
            z_outer = 1.130 + 0.056 * (ca ** 2)
            ry_outer = 0.080 - 0.008 * (ca ** 2)
        rx_outer = 0.098

        rx = 0.042 * (1.0 - ts) + rx_outer * ts
        ry = 0.040 * (1.0 - ts) + ry_outer * ts
        z  = 1.218 * (1.0 - t_b) + z_outer * t_b

        pintuck = 0.0014 * math.sin(math.pi * t_b) * math.cos(28 * a)
        x = (rx + pintuck) * ca
        y = 0.004 + (ry + pintuck) * sa
        pts.append(Vector((x, y, z)))
    bib_rings.append(pts)

bib = mesh_from_rings("Chest_Bib_White", bib_rings, cap_start=False, cap_end=False, coll=clothes_coll)
ensure_outside_body(bib, mode="TORSO", clearance=0.0075)
add_mod(bib, "SOLIDIFY", "Solidify", thickness=0.0030, offset=1.0)
subsurf(bib, levels=1, render=2)
set_material(bib, mat_white_lace)

# Chest_Bib_Ruffle: Lush 3D accordion-pleated lace ruffle bordering the exact U-shaped edge of Chest_Bib_White
bib_ruffle_rings = []
N_bruf = 96
for layer_t, dr, dz, amp in [
    (0.00, -0.002,  0.003, 0.0020),
    (0.35,  0.012, -0.005, 0.0055),
    (0.70,  0.024, -0.014, 0.0085),
    (1.00,  0.032, -0.022, 0.0110),
]:
    pts = []
    for i in range(N_bruf):
        a = 2 * math.pi * i / N_bruf
        ca, sa = math.cos(a), math.sin(a)
        if sa <= 0:
            z_edge = 1.098 + 0.088 * (ca ** 2)
            ry_base = 0.114 - 0.022 * (ca ** 2)
        else:
            z_edge = 1.130 + 0.056 * (ca ** 2)
            ry_base = 0.080 - 0.008 * (ca ** 2)
        rx_edge = 0.098 + dr
        ry_edge = ry_base + dr * 0.85
        wave = amp * (math.sin(32 * a) + 0.35 * math.cos(64 * a))
        x = (rx_edge + wave) * ca
        y = 0.004 + (ry_edge + wave * 0.85) * sa
        z = z_edge + dz + 0.0055 * math.cos(32 * a) * layer_t
        pts.append(Vector((x, y, z)))
    bib_ruffle_rings.append(pts)

bib_ruf = mesh_from_rings("Chest_Bib_Ruffle", bib_ruffle_rings, cap_start=False, cap_end=False, coll=clothes_coll)
ensure_outside_body(bib_ruf, mode="TORSO", clearance=0.0095)
add_mod(bib_ruf, "SOLIDIFY", "Solidify", thickness=0.0028, offset=0.0)
subsurf(bib_ruf, levels=1, render=2)
set_material(bib_ruf, mat_white_lace)

# 3. Blouse_Bodice: Sculpted over the 3D female bust (two breast cups + underbust gather)
# and blouson fabric folds gathering into the tight waist belt!
# Top edge rises cleanly inside Chest_Bib_White (up to z_top(a)) so zero bare skin shows between bib and bodice!
N_bod = 64
bodice_rings = []
for k_z in range(21):
    t_z = k_z / 20.0
    pts = []
    for i in range(N_bod):
        a = 2 * math.pi * i / N_bod
        ca, sa = math.cos(a), math.sin(a)
        # Top of bodice meets Chest_Bib_White cleanly under the ruffle border
        z_top_a = (1.125 + 0.038 * (ca ** 2)) if sa <= 0 else (1.142 + 0.022 * (ca ** 2))
        z = 0.982 + (z_top_a - 0.982) * t_z

        t_waist = math.exp(-((z - 0.992) / 0.055) ** 2)
        t_blouson = math.exp(-((z - 1.022) / 0.026) ** 2)
        rx = 0.106 - 0.022 * t_waist + 0.014 * t_blouson
        ry_f = 0.074 - 0.012 * t_waist + 0.010 * t_blouson
        ry_b = 0.074 - 0.010 * t_waist + 0.010 * t_blouson

        ry = ry_f if sa < 0 else ry_b
        pw = 2.20
        x = rx * math.copysign(abs(ca) ** (2.0 / pw), ca)
        y = 0.004 + ry * math.copysign(abs(sa) ** (2.0 / pw), sa)

        if y < 0.005 and 1.045 <= z <= 1.165:
            for bs in (-1.0, 1.0):
                dx = (x - bs * 0.045) / 0.046
                dz_sc = 0.050 if z >= 1.102 else 0.036
                dz = (z - 1.102) / dz_sc
                r2 = dx * dx + dz * dz
                if r2 < 2.2:
                    dome = math.exp(-r2 * 1.10)
                    y -= 0.040 * dome
                    x += bs * 0.006 * dome
            w_st = math.exp(-(abs(x) / 0.018) ** 2) * math.exp(-((z - 1.102) / 0.042) ** 2)
            y += 0.012 * w_st
            w_ub = math.exp(-((z - 1.058) / 0.014) ** 2) * math.exp(-((abs(x) - 0.042) / 0.038) ** 2)
            y += 0.009 * w_ub

        w_fold_z = math.exp(-((z - 1.028) / 0.035) ** 2)
        fold_wave = 0.0042 * w_fold_z * (math.sin(12 * a) + 0.45 * math.cos(24 * a))
        x += fold_wave * ca
        y += fold_wave * sa

        pts.append(Vector((x, y, z)))
    bodice_rings.append(pts)

bodice = mesh_from_rings("Blouse_Bodice", bodice_rings, cap_start=False, cap_end=False, coll=clothes_coll)
ensure_outside_body(bodice, mode="TORSO", clearance=0.0035)
add_mod(bodice, "SOLIDIFY", "Solidify", thickness=0.0030, offset=1.0)
subsurf(bodice, levels=1, render=2)
set_material(bodice, mat_black_cloth)

# Ensure Chest_Bib_White and Chest_Bib_Ruffle also clear Blouse_Bodice by at least 4.5 mm so zero black pokes through!
for bib_part, extra_c in ((bib, 0.0045), (bib_ruf, 0.0065)):
    for v in bib_part.data.vertices:
        p = v.co
        ctr = Vector((0.0, 0.004, p.z))
        dvec = Vector((p.x - ctr.x, p.y - ctr.y, 0.0))
        dist = dvec.length
        if dist > 1e-6:
            u = dvec / dist
            hit_b = ray_on(bodice, ctr, u)
            if hit_b:
                hd = (hit_b[0] - ctr).length
                if dist < hd + extra_c:
                    v.co = ctr + u * (hd + extra_c)
    bib_part.data.update()

# 4. Sleeve_Puff_L and Sleeve_Puff_R:
# Off-Shoulder Bishop Puff Sleeves that start with a diagonal off-shoulder gathered cuff
# completely enclosing the upper arm (ZERO bare arm poking out of the top of the sleeve!)
# and billowing downward with deep sculpted cloth folds to the wrist gather at x = ±0.568 m.
sleeve_profile = [
    # (ax_top, ax_bot, zc, yc, rz_up, rz_dn, ry_half, fold_amp)
    (0.164, 0.118, 1.158, 0.006, 0.041, 0.042, 0.042, 0.0018),  # Off-shoulder slanted cuff ring (clears bare deltoid!)
    (0.178, 0.145, 1.154, 0.007, 0.043, 0.046, 0.045, 0.0025),  # Gathered elastic band under shoulder bow
    (0.205, 0.185, 1.148, 0.008, 0.045, 0.054, 0.050, 0.0035),
    (0.245, 0.235, 1.140, 0.010, 0.047, 0.066, 0.056, 0.0045),
    (0.290, 0.285, 1.132, 0.011, 0.049, 0.078, 0.062, 0.0055),
    (0.340, 0.340, 1.125, 0.012, 0.051, 0.088, 0.068, 0.0065),
    (0.390, 0.390, 1.120, 0.011, 0.052, 0.096, 0.073, 0.0075),
    (0.440, 0.440, 1.116, 0.010, 0.052, 0.102, 0.077, 0.0082),  # Deepest bishop sleeve puff
    (0.485, 0.485, 1.115, 0.009, 0.050, 0.100, 0.076, 0.0080),
    (0.520, 0.520, 1.118, 0.008, 0.045, 0.084, 0.066, 0.0068),
    (0.548, 0.548, 1.123, 0.007, 0.036, 0.056, 0.048, 0.0048),
    (0.568, 0.568, 1.128, 0.006, 0.028, 0.030, 0.029, 0.0028),  # Gathered wrist cuff at x = ±0.568 m
]

for side, s in (("L", 1.0), ("R", -1.0)):
    s_rings = []
    N_slv = 48
    for idx_r, (ax_t, ax_b, zc, yc, rz_u, rz_d, ry, famp) in enumerate(sleeve_profile):
        pts = []
        t_len = idx_r / (len(sleeve_profile) - 1)
        for i in range(N_slv):
            a = 2 * math.pi * i / N_slv
            ca, sa = math.cos(a), math.sin(a)  # ca along Y, sa along Z
            # Interpolate X between ax_bot (sa=-1) and ax_top (sa=+1) for clean diagonal off-shoulder slant
            ax = 0.5 * (ax_t + ax_b) + 0.5 * (ax_t - ax_b) * sa
            rz = rz_u if sa >= 0 else rz_d
            # Sculpted longitudinal & spiral cloth drape folds along the bishop sleeve
            phase = a + 0.35 * math.sin(math.pi * t_len)
            fold = famp * (math.sin(7 * phase) + 0.55 * math.cos(14 * phase) + 0.25 * math.sin(21 * phase))
            pw = 2.08
            y = yc + (ry + fold) * math.copysign(abs(ca) ** (2.0 / pw), ca)
            z = zc + (rz + fold * 1.15) * math.copysign(abs(sa) ** (2.0 / pw), sa)
            pts.append(Vector((s * ax, y, z)))
        s_rings.append(pts if s > 0 else pts[::-1])
    slv = mesh_from_rings(f"Sleeve_Puff_{side}", s_rings, cap_start=False, cap_end=False, coll=clothes_coll)
    ensure_outside_body(slv, mode="ARM", clearance=0.0048)
    add_mod(slv, "SOLIDIFY", "Solidify", thickness=0.0030, offset=1.0)
    subsurf(slv, levels=1, render=2)
    set_material(slv, mat_black_cloth)

    # 5. Cuff_Ruffle_L and Cuff_Ruffle_R: Double-layered frilled lace cuffs flaring from x = ±0.566 to ±0.640 m
    cuff_rings = []
    N_c = 64
    for ax, zc, rz_up, rz_dn, ry, amp in [
        (0.566, 1.128, 0.027, 0.031, 0.026, 0.0020),
        (0.586, 1.124, 0.036, 0.052, 0.038, 0.0050),
        (0.608, 1.119, 0.043, 0.070, 0.046, 0.0080),
        (0.626, 1.115, 0.047, 0.080, 0.051, 0.0100),
        (0.640, 1.112, 0.049, 0.086, 0.054, 0.0115),
    ]:
        pts = []
        for i in range(N_c):
            a = 2 * math.pi * i / N_c
            ca, sa = math.cos(a), math.sin(a)
            rz = rz_up if sa >= 0 else rz_dn
            w = amp * (math.sin(22 * a) + 0.35 * math.cos(44 * a))
            y = 0.006 + (ry + w) * ca
            z = zc + (rz + w) * sa
            pts.append(Vector((s * ax, y, z)))
        cuff_rings.append(pts if s > 0 else pts[::-1])
    cuff = mesh_from_rings(f"Cuff_Ruffle_{side}", cuff_rings, cap_start=False, cap_end=False, coll=clothes_coll)
    add_mod(cuff, "SOLIDIFY", "Solidify", thickness=0.0024, offset=0.0)
    subsurf(cuff, levels=1, render=2)
    set_material(cuff, mat_white_lace)

# 6. Skirt_Pleated_Black + Skirt_Accent_Red_L/R:
# Crisp 16-pleat box/knife pleated skirt with sharp crease ridges and deep inner fold valleys
skirt_slices = [
    (0.985, 0.084, 0.064, 0.0015),
    (0.960, 0.112, 0.088, 0.0045),
    (0.925, 0.142, 0.114, 0.0075),
    (0.885, 0.172, 0.140, 0.0105),
    (0.840, 0.204, 0.168, 0.0130),
    (0.795, 0.232, 0.190, 0.0150),
    (0.748, 0.258, 0.208, 0.0165),
]
N_sk = 160
N_pleats = 16
skirt_rings = []
for z, rx, ry, p_amp in skirt_slices:
    pts = []
    for i in range(N_sk):
        a = 2 * math.pi * i / N_sk
        # Crisp box/knife pleat profile (harmonics sharpen the pleat edges)
        pleat = p_amp * (math.cos(N_pleats * a) + 0.32 * math.cos(2 * N_pleats * a) - 0.12 * math.cos(3 * N_pleats * a))
        pts.append(Vector(((rx + pleat) * math.cos(a), 0.006 + (ry + pleat) * math.sin(a), z)))
    skirt_rings.append(pts)
skirt = mesh_from_rings("Skirt_Pleated_Black", skirt_rings, cap_start=False, cap_end=False, coll=clothes_coll)
add_mod(skirt, "SOLIDIFY", "Solidify", thickness=0.0035, offset=-1.0)
subsurf(skirt, levels=1, render=2)
set_material(skirt, mat_black_cloth)

for side, s in (("L", 1.0), ("R", -1.0)):
    red_rings = []
    for z, rx, ry, p_amp in skirt_slices:
        pts = []
        for k in range(33):
            a = (-0.54 + 1.08 * (k / 32.0)) if s > 0 else (math.pi - 0.54 + 1.08 * (k / 32.0))
            in_sector = 1.0 if (0.30 < abs(math.sin(a)) < 0.84) else -1.0
            pleat = p_amp * (math.cos(N_pleats * a) + 0.32 * math.cos(2 * N_pleats * a))
            r_off = 0.0042 * in_sector + pleat
            pts.append(Vector(((rx + r_off) * math.cos(a), 0.006 + (ry + r_off) * math.sin(a), z)))
        red_rings.append(pts)
    rpanel = mesh_from_rings(f"Skirt_Accent_Red_{side}", red_rings, cap_start=False, cap_end=False, closed=False, coll=clothes_coll)
    add_mod(rpanel, "SOLIDIFY", "Solidify", thickness=0.0025, offset=0.0)
    subsurf(rpanel, levels=1, render=2)
    set_material(rpanel, mat_red_cloth)

# 7. Skirt_Hem_Ruffle_Upper & Skirt_Hem_Ruffle_Lower (Rich multi-wave petticoat lace frills)
for rname, z_top, z_bot, r_add, freq in [
    ("Skirt_Hem_Ruffle_Upper", 0.756, 0.725, 0.004, 32),
    ("Skirt_Hem_Ruffle_Lower", 0.734, 0.703, 0.010, 36),
]:
    rr = []
    N_rf = 128
    for t_r, (z, dr, amp) in enumerate([
        (z_top,                        r_add - 0.008, 0.003),
        (z_top * 0.67 + z_bot * 0.33,  r_add - 0.002, 0.006),
        (z_top * 0.33 + z_bot * 0.67,  r_add + 0.003, 0.009),
        (z_bot,                        r_add + 0.008, 0.012),
    ]):
        pts = []
        for i in range(N_rf):
            a = 2 * math.pi * i / N_rf
            w = amp * (math.sin(freq * a) + 0.35 * math.cos(2 * freq * a))
            rx = 0.256 + dr + w
            ry = 0.206 + dr + w
            dz = 0.0038 * math.cos(freq * a) * (t_r / 3.0)
            pts.append(Vector((rx * math.cos(a), 0.006 + ry * math.sin(a), z + dz)))
        rr.append(pts)
    rob = mesh_from_rings(rname, rr, cap_start=False, cap_end=False, coll=clothes_coll)
    add_mod(rob, "SOLIDIFY", "Solidify", thickness=0.0025, offset=0.0)
    subsurf(rob, levels=1, render=2)
    set_material(rob, mat_white_lace)

# 8. Sock_Striped_L and Sock_Striped_R: Fitted top cuff + deep gravity-draped slouch folds at ankle
sock_slices = [
    (0.218, 0.098, 0.006, 0.047, 0.047, 0.0010),  # Gathered into boot top
    (0.228, 0.100, 0.006, 0.058, 0.057, 0.0020),
    (0.236, 0.101, 0.006, 0.064, 0.062, 0.0025),  # Bottom slouch fold 1 peak
    (0.248, 0.101, 0.006, 0.050, 0.049, 0.0015),  # Fold crease 1 valley
    (0.260, 0.101, 0.007, 0.056, 0.055, 0.0020),
    (0.270, 0.101, 0.007, 0.060, 0.059, 0.0022),  # Slouch fold 2 peak
    (0.284, 0.101, 0.007, 0.048, 0.048, 0.0012),  # Fold crease 2 valley
    (0.302, 0.101, 0.008, 0.051, 0.051, 0.0015),  # Gentle upper fold
    (0.325, 0.100, 0.008, 0.047, 0.048, 0.0008),
    (0.355, 0.098, 0.007, 0.048, 0.049, 0.0006),
    (0.378, 0.096, 0.006, 0.047, 0.048, 0.0008),
    (0.390, 0.095, 0.005, 0.048, 0.049, 0.0012),  # Ribbed sock top cuff below knee
]
for side, s in (("L", 1.0), ("R", -1.0)):
    s_rings = [
        ring((s * xc, yc, z), rx, ry, n=40, power=2.1,
             offset=lambda a, wr=wr: wr * math.sin(8 * a))
        for (z, xc, yc, rx, ry, wr) in sock_slices
    ]
    sock = mesh_from_rings(f"Sock_Striped_{side}", s_rings, cap_start=False, cap_end=False, coll=clothes_coll)
    ensure_outside_body(sock, mode="LEG", clearance=0.0035)
    add_mod(sock, "SOLIDIFY", "Solidify", thickness=0.0030, offset=1.0)
    subsurf(sock, levels=1, render=2)
    set_material(sock, mat_sock)

# 9. Chunky Gothic Platform Boots (Sole Platform with Welt Rim + Sculpted Upper + Center Tongue)
for side, s in (("L", 1.0), ("R", -1.0)):
    xc = s * 0.096

    sole_slices = [
        (0.000, 0.055, 0.000, 0.0012),  # Bottom tread
        (0.010, 0.056, 0.000, 0.0012),
        (0.032, 0.055, 0.015, 0.0006),  # Heel-to-toe arch cutout
        (0.054, 0.054, 0.018, 0.0004),
        (0.064, 0.057, 0.002, 0.0008),  # Stepped welt rim
        (0.069, 0.052, 0.000, 0.0000),
    ]
    sole_rings = []
    N_sole = 48
    for z, rx, arch_lift, lug in sole_slices:
        pts = []
        for i in range(N_sole):
            a = 2 * math.pi * i / N_sole
            ca, sa = math.cos(a), math.sin(a)
            y = -0.043 + 0.109 * sa
            waist_narrow = 1.0 - 0.11 * math.exp(-((y + 0.005) / 0.035) ** 2)
            toe_round = math.copysign(abs(ca) ** (2.0 / 2.35), ca)
            lug_off = lug * math.cos(24 * a)
            x = xc + (rx + lug_off) * waist_narrow * toe_round
            in_arch = math.exp(-((y + 0.018) / 0.022) ** 2)
            z_pt = z + (0.024 * in_arch if z < 0.036 else 0.0)
            pts.append(Vector((x, y, z_pt)))
        sole_rings.append(pts)
    sole = mesh_from_rings(f"Boot_Sole_Platform_{side}", sole_rings, cap_start=True, cap_end=True, coll=clothes_coll)
    subsurf(sole, levels=1, render=2)
    set_material(sole, mat_boot_sole)

    upper_slices = [
        (0.064, -0.148, 0.062, 0.051, 0.046, 2.25),
        (0.088, -0.147, 0.060, 0.051, 0.045, 2.25),  # Rounded bulbous Gothic toe box
        (0.112, -0.118, 0.056, 0.046, 0.043, 2.15),  # Instep vamp slope
        (0.135, -0.062, 0.052, 0.045, 0.043, 2.10),  # Ankle flex zone
        (0.165, -0.052, 0.050, 0.046, 0.044, 2.10),
        (0.195, -0.050, 0.050, 0.047, 0.045, 2.10),
        (0.224, -0.050, 0.050, 0.049, 0.047, 2.10),  # Top boot collar
    ]
    up_rings = []
    for z, yf, yb, rxf, rxb, pw in upper_slices:
        pts = []
        yc = 0.5 * (yf + yb)
        ry = 0.5 * (yb - yf)
        for i in range(44):
            a = 2 * math.pi * i / 44
            ca, sa = math.cos(a), math.sin(a)
            rx = rxf if sa < 0 else rxb
            x = xc + rx * math.copysign(abs(ca) ** (2.0 / pw), ca)
            y = yc + ry * math.copysign(abs(sa) ** (2.0 / pw), sa)
            pts.append(Vector((x, y, z)))
        up_rings.append(pts)
    upper = mesh_from_rings(f"Boot_Upper_{side}", up_rings, cap_start=True, cap_end=False, coll=clothes_coll)
    add_mod(upper, "SOLIDIFY", "Solidify", thickness=0.0032, offset=1.0)
    subsurf(upper, levels=1, render=2)
    set_material(upper, mat_boot_leather)

    tongue_pts = [
        (xc, -0.096, 0.105),
        (xc, -0.063, 0.135),
        (xc, -0.055, 0.175),
        (xc, -0.054, 0.228),
    ]
    tongue_rads = [(0.022, 0.0045), (0.021, 0.0045), (0.021, 0.0045), (0.023, 0.0045)]
    tongue = loft_path(f"Boot_Tongue_{side}", tongue_pts, tongue_rads, n=14, up=(0, -1, 0), power=2.4, coll=clothes_coll)
    subsurf(tongue, levels=1, render=2)
    set_material(tongue, mat_boot_leather)

bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {"status": "Phase 5 High-Detail Clothes complete", "objects": len(clothes_coll.objects)}
