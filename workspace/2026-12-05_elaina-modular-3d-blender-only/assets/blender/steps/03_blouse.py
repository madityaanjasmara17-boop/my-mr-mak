"""Step 03 (V2): P03_Blouse - Tailored white collared blouse with seamless shoulder yoke,
crisp pointed collar lapels, front placket + 3 pearl buttons, cascading chest jabot ruffles,
ruffled long sleeves, and sculpted wide-lobed gold-ochre neck bow ribbon (ELN-06 & ELN-02).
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
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "03_blouse")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

coll = collection("P03_Blouse")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

body = bpy.data.objects["Elaina_BaseBody"]
mat_blouse = bpy.data.materials["M_Elaina_Blouse"]
mat_ribbon = bpy.data.materials["M_Elaina_WitchGold_Ribbon"]

# ---------------------------------------------------------------------------
# 1. BLOUSE TORSO SHELL WITH FULL SHOULDER YOKE (ZERO shoulder skin gap!)
# ---------------------------------------------------------------------------
def build_blouse_torso():
    N_ANG = 36
    # Z levels from bottom hem (0.863) cleanly up across full shoulder top (1.242) to neck collar (1.264)
    z_levels = [0.863, 0.892, 0.925, 0.962, 1.002, 1.045, 1.088, 1.130, 1.170, 1.204, 1.236, 1.252, 1.260, 1.268]
    rings = []
    for ri, z0 in enumerate(z_levels):
        pts = []
        for ai in range(N_ANG):
            ang = 2.0 * math.pi * ai / N_ANG
            ca, sa = math.cos(ang), math.sin(ang)
            z = z0
            # Iconic inverted-V center-front hem notch (ELN-06 & ELN-02)
            if ri == 0 and sa < 0.0:
                notch = math.exp(-((ca / 0.22) ** 2))
                z += 0.032 * notch
            elif ri == 1 and sa < 0.0:
                notch = math.exp(-((ca / 0.26) ** 2))
                z += 0.015 * notch

            # Collar opening front V-dip
            if ri >= len(z_levels) - 2 and sa < 0.0:
                v_dip = math.exp(-((ca / 0.42) ** 2))
                z -= 0.020 * v_dip * (1.0 if ri == len(z_levels) - 1 else 0.5)

            # Top 5 rings form a continuous full shoulder yoke covering clavicles, shoulder blades & armpits cleanly!
            if ri == len(z_levels) - 1:     # z=1.265 neck ring
                rx, ryf, ryb = 0.044, 0.045, 0.044
                pts.append(Vector((rx * ca, 0.004 + (ryf if sa < 0 else ryb) * sa, z)))
                continue
            elif ri == len(z_levels) - 2:   # z=1.254 upper yoke slope
                rx, ryf, ryb = 0.094, 0.060, 0.064
                z_drop = -0.007 * (abs(ca) ** 2)
                pts.append(Vector((rx * ca, 0.006 + (ryf if sa < 0 else ryb) * sa, z + z_drop)))
                continue
            elif ri == len(z_levels) - 3:   # z=1.252 full shoulder yoke (±15.0cm, clears deltoid top cleanly!)
                rx, ryf, ryb = 0.152, 0.072, 0.078
                z_drop = -0.004 * (abs(ca) ** 2.0)
                pts.append(Vector((rx * ca, 0.007 + (ryf if sa < 0 else ryb) * sa, z + z_drop)))
                continue
            elif ri == len(z_levels) - 4:   # z=1.236 upper deltoid/yoke wrap (±15.6cm!)
                rx, ryf, ryb = 0.156, 0.078, 0.084
                z_drop = -0.004 * (abs(ca) ** 2.0)
                pts.append(Vector((rx * ca, 0.007 + (ryf if sa < 0 else ryb) * sa, z + z_drop)))
                continue
            elif ri == len(z_levels) - 5:   # z=1.202 full upper-chest/armhole wrap (±15.0cm!)
                rx, ryf, ryb = 0.150, 0.084, 0.088
                pts.append(Vector((rx * ca, 0.006 + (ryf if sa < 0 else ryb) * sa, z)))
                continue
            elif ri == len(z_levels) - 6:   # z=1.170 symmetric smooth upper-chest ring (no armpit ray dip!)
                rx, ryf, ryb = 0.136, 0.088, 0.088
                pts.append(Vector((rx * ca, 0.005 + (ryf if sa < 0 else ryb) * sa, z)))
                continue

            center = Vector((0.0, 0.005, z))
            ray_r = 0.145 if (z > 0.94 and abs(ca) > 0.45) else 0.195
            dir_out = Vector((ca, sa, 0.0))
            hit = ray_on(body, center + dir_out * ray_r, -dir_out)
            if hit and abs(hit[0].x) < 0.160:
                loc, nor, _ = hit
                clr = 0.0175 if z > 1.12 else 0.0155
                flare = 0.026 * ((max(0.0, 0.975 - z) / 0.112) ** 1.25)
                fold = 0.0026 * math.sin(6.0 * ang) * max(0.0, 0.96 - z) / 0.10
                p = loc + dir_out * (clr + flare + fold)
            else:
                rx = 0.138 if z > 1.15 else (0.118 if z > 0.98 else 0.152)
                ry = 0.086 if z > 1.15 else 0.097
                p = Vector((rx * ca, 0.005 + ry * sa, z))

            # Tailored smooth blouse drape across front chest (no bust shrink-clinging!)
            if p.y < -0.050 and abs(p.x) < 0.072 and 1.04 < p.z < 1.20:
                wx = math.exp(-((p.x / 0.058) ** 2))
                wz = math.exp(-(((p.z - 1.120) / 0.054) ** 2))
                p.y -= 0.018 * wx * wz
            pts.append(p)
        rings.append(pts)

    for _ in range(2):
        for ri in range(len(rings) - 3):
            old = [p.copy() for p in rings[ri]]
            for ai in range(N_ANG):
                p0, p1, p2 = old[(ai - 1) % N_ANG], old[ai], old[(ai + 1) % N_ANG]
                rings[ri][ai].x = 0.25 * p0.x + 0.50 * p1.x + 0.25 * p2.x
                rings[ri][ai].y = 0.25 * p0.y + 0.50 * p1.y + 0.25 * p2.y

    ob = mesh_from_rings("_BlouseTorso", rings, cap_start=False, cap_end=False, closed=True, coll=coll)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    sol = ob.modifiers.new("Solidify", "SOLIDIFY")
    sol.thickness = 0.0022
    sol.offset = 1.0
    sol.use_rim = True
    apply_all(ob)
    return ob

# ---------------------------------------------------------------------------
# 2. CRISP POINTED COLLAR + PLACKET + 3 BUTTONS + CHEST RUFFLE JABOT
# ---------------------------------------------------------------------------
def build_collar_and_jabot(torso_ob):
    sub_objs = []

    N_C = 28
    ang_start = math.radians(-76.0)
    ang_end = math.radians(256.0)
    stand_rings = []
    for z, r_off in ((1.250, 0.044), (1.274, 0.042), (1.294, 0.042)):
        stand_rings.append([
            Vector((r_off * math.cos(ang_start + (ang_end - ang_start) * i / (N_C - 1)),
                    0.004 + r_off * math.sin(ang_start + (ang_end - ang_start) * i / (N_C - 1)), z))
            for i in range(N_C)
        ])
    stand = mesh_from_rings("_CollarStand", stand_rings, False, False, closed=False, coll=coll)

    # Sharp classic anime pointed folded-down collar lapels framing the gold bow (ELN-02 & ELN-06!)
    flap_rings = []
    for k, (drop, out_r) in enumerate(((0.000, 0.044), (0.014, 0.056), (0.032, 0.066), (0.054, 0.072))):
        r_pts = []
        for i in range(N_C):
            t = i / (N_C - 1)
            a = ang_start + (ang_end - ang_start) * t
            # Crisp front collar points dropping cleanly to z ~ 1.225!
            front_tip = max(math.exp(-((t / 0.14) ** 2)), math.exp(-(((1.0 - t) / 0.14) ** 2)))
            z = 1.292 - drop * (0.65 + 0.90 * front_tip)
            r = out_r + 0.010 * front_tip * (k / 3.0)
            r_pts.append(Vector((r * math.cos(a), 0.004 + r * math.sin(a), z)))
        flap_rings.append(r_pts)
    flap = mesh_from_rings("_CollarFlap", flap_rings, False, False, closed=False, coll=coll)

    for c_ob in (stand, flap):
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        c_ob.select_set(True)
        bpy.context.view_layer.objects.active = c_ob
        sol = c_ob.modifiers.new("Sol", "SOLIDIFY")
        sol.thickness = 0.0022
        sol.offset = 1.0
        sol.use_rim = True
        apply_all(c_ob)
        sub_objs.append(c_ob)

    # Center front placket + 3 small sculpted pearl buttons (matching ELN-02!)
    p_rows = []
    for k in range(14):
        z = 0.896 + (1.242 - 0.896) * (k / 13.0)
        hit = ray_on(torso_ob, (0.0, -0.30, z), (0.0, 1.0, 0.0))
        y_surf = hit[0].y if hit else -0.095
        p_rows.append([
            Vector((-0.010, y_surf - 0.0028, z)),
            Vector(( 0.000, y_surf - 0.0036, z)),
            Vector(( 0.010, y_surf - 0.0028, z)),
        ])
    placket = mesh_from_rings("_BlousePlacket", p_rows, False, False, closed=False, coll=coll)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    placket.select_set(True)
    bpy.context.view_layer.objects.active = placket
    sol = placket.modifiers.new("Sol", "SOLIDIFY")
    sol.thickness = 0.0020
    sol.offset = -1.0
    sol.use_rim = True
    apply_all(placket)
    sub_objs.append(placket)

    # 3 small pearl shirt buttons along visible lower placket (ELN-02!)
    for bi, bz in enumerate((1.032, 0.980, 0.928)):
        hit = ray_on(torso_ob, (0.0, -0.30, bz), (0.0, 1.0, 0.0))
        by = (hit[0].y if hit else -0.092) - 0.0055
        bm_b = bmesh.new()
        bmesh.ops.create_uvsphere(bm_b, u_segments=10, v_segments=6, radius=0.0042)
        for v in bm_b.verts:
            v.co.y *= 0.45
            v.co += Vector((0.0, by, bz))
        me_b = bpy.data.meshes.new(f"_Btn_{bi}")
        bm_b.to_mesh(me_b)
        bm_b.free()
        ob_b = bpy.data.objects.new(f"_Btn_{bi}", me_b)
        coll.objects.link(ob_b)
        sub_objs.append(ob_b)

    # Twin cascading wavy Chest Ruffle Jabot strips (ELN-06 & ELN-02)
    for sgn, side in ((1, "L"), (-1, "R")):
        N_Z = 28
        j_rows = []
        for k in range(N_Z):
            u = k / (N_Z - 1)
            z = 0.910 + (1.216 - 0.910) * u
            w_frill = 0.012 + 0.022 * math.sin(math.pi * (u ** 0.85))
            wave = math.sin(u * 5.2 * 2.0 * math.pi + (0.0 if sgn > 0 else 0.4))
            wave2 = math.cos(u * 5.2 * 2.0 * math.pi)
            hit_in = ray_on(torso_ob, (sgn * 0.011, -0.30, z), (0.0, 1.0, 0.0))
            hit_out = ray_on(torso_ob, (sgn * (0.011 + w_frill), -0.30, z), (0.0, 1.0, 0.0))
            y_in = (hit_in[0].y if hit_in else -0.095) - 0.0025
            y_out = (hit_out[0].y if hit_out else y_in + 0.008) - 0.0040
            rpts = []
            for j in range(4):
                s = j / 3.0
                px = sgn * (0.011 + w_frill * s + 0.004 * wave2 * (s ** 1.5))
                py = y_in + (y_out - y_in) * s - (0.011 * (0.5 + 0.5 * wave) * (s ** 1.4))
                pz = z + 0.004 * wave * (s ** 1.5)
                rpts.append(Vector((px, py, pz)))
            j_rows.append(rpts)
        job = mesh_from_rings(f"_Jabot_{side}", j_rows, False, False, closed=False, coll=coll)
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        job.select_set(True)
        bpy.context.view_layer.objects.active = job
        sol = job.modifiers.new("Sol", "SOLIDIFY")
        sol.thickness = 0.0018
        sol.offset = 0.0
        sol.use_rim = True
        apply_all(job)
        sub_objs.append(job)

    return sub_objs

# ---------------------------------------------------------------------------
# 3. LONG BLOUSE SLEEVES SEAMLESSLY TUCKED INTO SHOULDER YOKE + RUFFLED CUFFS
# ---------------------------------------------------------------------------
def build_blouse_sleeves():
    s_objs = []
    for sgn, side in ((1, "L"), (-1, "R")):
        sl_spec = [
            (sgn*0.116,  0.007, 1.202, 0.056, 0.055, 0.000),  # fills shoulder joint cleanly outside skin!
            (sgn*0.144,  0.009, 1.190, 0.052, 0.050, 0.000),  # smooth tailored shoulder cap
            (sgn*0.178,  0.010, 1.156, 0.045, 0.044, 0.000),
            (sgn*0.230,  0.014, 1.102, 0.041, 0.041, 0.001),
            (sgn*0.288,  0.016, 1.040, 0.041, 0.042, 0.002),
            (sgn*0.335,  0.011, 0.992, 0.043, 0.045, 0.003),
            (sgn*0.368,  0.007, 0.958, 0.040, 0.042, 0.003),
            (sgn*0.394,  0.004, 0.932, 0.026, 0.024, 0.001),
            (sgn*0.402,  0.003, 0.924, 0.025, 0.023, 0.002),
            (sgn*0.415,  0.002, 0.913, 0.034, 0.032, 0.006),
            (sgn*0.428,  0.001, 0.901, 0.042, 0.040, 0.010),
        ]
        pts = [Vector((x, y, z)) for (x, y, z, _, _, _) in sl_spec]
        rings = []
        N_S = 24
        for i, (x, y, z, ra, rb, ramp) in enumerate(sl_spec):
            t = (pts[min(len(pts) - 1, i + 1)] - pts[max(0, i - 1)]).normalized()
            up = Vector((0, 0, 1))
            xa = t.cross(up).normalized()
            ya = xa.cross(t).normalized()
            drape = Vector((0, 0, -0.005)) if 4 <= i <= 6 else Vector((0, 0, 0))
            off_fn = (lambda a, amp=ramp: amp * math.sin(8.0 * a)) if ramp > 0 else None
            rings.append(ring(pts[i] + drape, ra, rb, n=N_S, xaxis=xa, yaxis=ya, power=2.05, offset=off_fn))
        sob = mesh_from_rings(f"_BlouseSleeve_{side}", rings, False, False, closed=True, coll=coll)
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        sob.select_set(True)
        bpy.context.view_layer.objects.active = sob
        sol = sob.modifiers.new("Sol", "SOLIDIFY")
        sol.thickness = 0.0018
        sol.offset = 1.0
        sol.use_rim = True
        apply_all(sob)
        s_objs.append(sob)
    return s_objs

# ---------------------------------------------------------------------------
# 4. WIDE-LOBED SCULPTED GOLD-OCHRE NECK BOW RIBBON (matches ELN-02 & ELN-06!)
# ---------------------------------------------------------------------------
def build_gold_ribbon(torso_ob):
    r_parts = []
    hit0 = ray_on(torso_ob, (0.0, -0.35, 1.210), (0.0, 1.0, 0.0))
    y_knot = (hit0[0].y if hit0 else -0.072) - 0.018
    knot_c = Vector((0.0, y_knot, 1.210))

    # A) Plump sculpted square-pillowed center knot
    k_rings = [
        ring(knot_c + Vector((0,  0.005, -0.014)), 0.011, 0.008, n=12, power=2.6),
        ring(knot_c + Vector((0, -0.003,  0.000)), 0.014, 0.011, n=12, power=2.8),
        ring(knot_c + Vector((0,  0.005,  0.014)), 0.011, 0.008, n=12, power=2.6),
    ]
    r_parts.append(mesh_from_rings("_RibKnot", k_rings, True, True, coll=coll))

    # B) Collar tie strips tucking cleanly under the pointed shirt collar lapels
    for sgn, side in ((1, "L"), (-1, "R")):
        t_rows = []
        for k in range(5):
            u = k / 4.0
            cx = sgn * (0.006 + 0.022 * u)
            cy = y_knot + 0.006 + 0.020 * u
            cz = 1.214 + 0.042 * u
            t_rows.append([
                Vector((cx - sgn*0.006, cy, cz - 0.004)),
                Vector((cx,             cy - 0.002, cz)),
                Vector((cx + sgn*0.006, cy, cz + 0.004)),
            ])
        tob = mesh_from_rings(f"_RibStrap_{side}", t_rows, False, False, closed=False, coll=coll)
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        tob.select_set(True)
        bpy.context.view_layer.objects.active = tob
        sol = tob.modifiers.new("Sol", "SOLIDIFY")
        sol.thickness = 0.0024
        sol.offset = 0.0
        sol.use_rim = True
        apply_all(tob)
        r_parts.append(tob)

    # C) FULL, WIDE, PUFFY BOW LOBES facing -Y (explicit vertical height Z = 4.6cm, thin depth Y!)
    # Each lobe is a folded wide ribbon loop curving outward & gently downward matching ELN-02 & ELN-06!
    for sgn, side in ((1, "L"), (-1, "R")):
        # Profile along the loop path in X-Y plane, with ribbon height spanning Z!
        # Station: (dx_from_knot, dy_from_knot, dz_from_knot, half_height_z, half_thick_y)
        lobe_spec = [
            (0.006,  0.002,  0.000, 0.009, 0.006),   # pinched cleanly into center knot!
            (0.018, -0.008, -0.005, 0.018, 0.011),   # flares out wide in Z + puffs forward!
            (0.034, -0.012, -0.014, 0.026, 0.014),   # full wide plump bow lobe (5.2cm tall!)
            (0.050, -0.006, -0.024, 0.028, 0.012),   # outer broad rounded edge
            (0.058,  0.004, -0.030, 0.023, 0.007),   # outer fold crest!
            (0.048,  0.012, -0.028, 0.018, 0.005),   # inner back fold tucking behind
            (0.022,  0.012, -0.012, 0.011, 0.004),   # returns cleanly into back of knot
        ]
        l_rings = []
        for dx, dy, dz, hz, hy in lobe_spec:
            c = knot_c + Vector((sgn * dx, dy, dz))
            # Subtle center pinch groove along middle of bow face (gives crisp anime cloth crease!)
            def bow_crease(a, h_y=hy):
                return -0.28 * h_y * (math.cos(2.0 * a) < 0) * (abs(math.sin(a)) ** 2) * 0.0
            # Build ring in Y-Z plane (xaxis = Y thickness, yaxis = Z full height!)
            pts = []
            for i in range(14):
                a = 2.0 * math.pi * i / 14
                ca, sa = math.cos(a), math.sin(a)
                # Slight bow angle tilt (~22 deg downward along X)
                ry = hy * math.copysign(abs(ca) ** (2.0 / 2.2), ca)
                rz = hz * math.copysign(abs(sa) ** (2.0 / 2.4), sa)
                # Add subtle horizontal pinch crease across middle front of bow lobe
                if ca < 0:
                    ry += 0.0030 * math.exp(-((sa / 0.25) ** 2))
                pts.append(c + Vector((0.0, ry, rz)))
            l_rings.append(pts)
        r_parts.append(mesh_from_rings(f"_RibLobe_{side}", l_rings, True, True, coll=coll))

    # D) WIDE, FLAT, ANGLED HANGING RIBBON TAILS with crisp swallowtail/chevron tips (ELN-02 & ELN-06!)
    for sgn, side in ((1, "L"), (-1, "R")):
        tail_rows = []
        N_T = 14
        for k in range(N_T):
            u = k / (N_T - 1)
            z = 1.204 - 0.168 * u
            cx = sgn * (0.010 + 0.022 * (u ** 0.92))
            hit = ray_on(torso_ob, (cx, -0.35, z), (0.0, 1.0, 0.0))
            y_base = (hit[0].y if hit else -0.095) - (0.024 if u < 0.7 else 0.026)
            # Wide flat ribbon: 14mm at knot -> 28mm broad mid-lower tail -> crisp angled point!
            hw = 0.007 + 0.0115 * min(1.0, u / 0.80)
            if u > 0.86:
                hw *= max(0.08, (1.0 - u) / 0.14)
            tail_rows.append([
                Vector((cx - sgn*hw,       y_base + 0.002, z - (0.014 if u > 0.82 else 0.0))),
                Vector((cx,                y_base - 0.001, z)),
                Vector((cx + sgn*hw,       y_base + 0.002, z)),
            ])
        tob = mesh_from_rings(f"_RibTail_{side}", tail_rows, False, False, closed=False, coll=coll)
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        tob.select_set(True)
        bpy.context.view_layer.objects.active = tob
        sol = tob.modifiers.new("Sol", "SOLIDIFY")
        sol.thickness = 0.0024
        sol.offset = 0.0
        sol.use_rim = True
        apply_all(tob)
        r_parts.append(tob)

    ribbon = join(r_parts, "Blouse_Ribbon")
    bm = bmesh.new()
    bm.from_mesh(ribbon.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(ribbon.data)
    bm.free()
    ribbon.data.shade_smooth()
    set_material(ribbon, mat_ribbon)
    return ribbon

torso = build_blouse_torso()
details = build_collar_and_jabot(torso)
sleeves = build_blouse_sleeves()
ribbon = build_gold_ribbon(torso)

blouse = join([torso] + details + sleeves, "Blouse_Shirt")
bm = bmesh.new()
bm.from_mesh(blouse.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
ngons = [f for f in bm.faces if len(f.verts) > 4]
if ngons:
    bmesh.ops.triangulate(bm, faces=ngons)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(blouse.data)
bm.free()
blouse.data.shade_smooth()
set_material(blouse, mat_blouse)

for bob in (blouse, ribbon):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    bob.select_set(True)
    bpy.context.view_layer.objects.active = bob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_mainfile()
result = {"stats": stats([blouse, ribbon])}
