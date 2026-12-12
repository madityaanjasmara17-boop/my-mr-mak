"""Phase 6: All character accessories built 1-by-1 in the ACCESSORIES collection (calibrated to orthographic masks)."""
import bpy, bmesh, math
from mathutils import Vector, Matrix, Euler

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

acc_coll = collection("ACCESSORIES")
for o in list(acc_coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

mat_red_rib   = toon_material("Mat_Acc_CrimsonRibbon", base=(0.88, 0.06, 0.16), shadow=(0.58, 0.03, 0.10), steps=(0.36,))
mat_black_lth = toon_material("Mat_Acc_BlackLeather",  base=(0.12, 0.10, 0.14), shadow=(0.05, 0.04, 0.07), steps=(0.40,))
mat_gold      = toon_material("Mat_Acc_Gold",          base=(0.94, 0.74, 0.26), shadow=(0.68, 0.48, 0.14), steps=(0.32,))
mat_silver    = toon_material("Mat_Acc_Silver",        base=(0.86, 0.88, 0.92), shadow=(0.56, 0.58, 0.64), steps=(0.32,))

def make_bow(name, center, loop_w=0.048, loop_h=0.028, depth=0.014, rot_euler=(0, 0, 0),
             tail_len=0.0, tail_spread=0.036, tail_w=None, mat=mat_red_rib):
    parts = []
    R = Euler(rot_euler, "XYZ").to_matrix()

    def xform(pt):
        return Vector(center) + R @ Vector(pt)

    knot_pts = [xform((0, 0, -loop_h * 0.38)), xform((0, 0, 0)), xform((0, 0, loop_h * 0.38))]
    knot = loft_path(f"{name}_knot", knot_pts, [(loop_w * 0.22, depth * 0.7), (loop_w * 0.26, depth * 0.8), (loop_w * 0.22, depth * 0.7)],
                     n=12, up=R @ Vector((0, -1, 0)), coll=acc_coll)
    parts.append(knot)

    for s in (-1.0, 1.0):
        lpts = [
            xform((s * 0.004,         0.000,         0.000)),
            xform((s * loop_w * 0.45, -depth * 0.35,  loop_h * 0.22)),
            xform((s * loop_w * 0.90, -depth * 0.45,  loop_h * 0.28)),
            xform((s * loop_w,        -depth * 0.20,  0.000)),
            xform((s * loop_w * 0.88,  depth * 0.15, -loop_h * 0.28)),
            xform((s * 0.006,          0.002,        -0.002)),
        ]
        lrads = [
            (loop_h * 0.30, 0.005),
            (loop_h * 0.65, 0.006),
            (loop_h * 0.85, 0.007),
            (loop_h * 0.88, 0.007),
            (loop_h * 0.68, 0.006),
            (loop_h * 0.30, 0.005),
        ]
        lp = loft_path(f"{name}_loop_{'L' if s>0 else 'R'}", lpts, lrads, n=12,
                       up=R @ Vector((0, 0, 1)), coll=acc_coll)
        parts.append(lp)

        if tail_len > 0:
            tw = tail_w or (loop_h * 0.55)
            tpts = [
                xform((s * 0.008,              0.002,        -loop_h * 0.18)),
                xform((s * tail_spread * 0.55, -depth * 0.25, -tail_len * 0.48)),
                xform((s * tail_spread,        -depth * 0.15, -tail_len)),
            ]
            trads = [(tw * 0.75, 0.004), (tw, 0.004), (tw * 0.85, 0.003)]
            tl = loft_path(f"{name}_tail_{'L' if s>0 else 'R'}", tpts, trads, n=10,
                           up=R @ Vector((0, -1, 0)), coll=acc_coll)
            parts.append(tl)

    bow = join(parts, name)
    subsurf(bow, levels=1, render=1)
    set_material(bow, mat)
    return bow

def make_bat_wings(name, center, span=0.042, height=0.018, thickness=0.003, rot_euler=(0, 0, 0), mat=mat_black_lth):
    R = Euler(rot_euler, "XYZ").to_matrix()
    half_profile = [
        (0.000,  height * 0.35),
        (0.080,  height * 0.70),
        (0.150,  height * 0.28),
        (0.480,  height * 0.58),
        (0.950,  height * 0.85),
        (1.000,  height * 0.15),
        (0.720, -height * 0.18),
        (0.550, -height * 0.52),
        (0.360, -height * 0.22),
        (0.200, -height * 0.58),
        (0.000, -height * 0.70),
    ]
    pts_2d = [(span * x, z) for x, z in half_profile] + [(-span * x, z) for x, z in reversed(half_profile[1:-1])]
    N_p = len(pts_2d)
    bm = bmesh.new()
    front_v = [bm.verts.new(Vector(center) + R @ Vector((px, -thickness * 0.5, pz))) for px, pz in pts_2d]
    back_v  = [bm.verts.new(Vector(center) + R @ Vector((px,  thickness * 0.5, pz))) for px, pz in pts_2d]
    f_front = bm.faces.new(front_v)
    f_back  = bm.faces.new(list(reversed(back_v)))
    for i in range(N_p):
        j = (i + 1) % N_p
        bm.faces.new((front_v[i], back_v[i], back_v[j], front_v[j]))
    bmesh.ops.triangulate(bm, faces=[f_front, f_back])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    uvl = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        for lp in f.loops:
            lp[uvl].uv = (0.5 + (lp.vert.co.x - center[0]) * 10, 0.5 + (lp.vert.co.z - center[2]) * 10)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.shade_smooth()
    ob = bpy.data.objects.new(name, me)
    acc_coll.objects.link(ob)
    set_material(ob, mat)
    return ob

def make_buckle(name, center, w=0.024, h=0.018, bar_r=0.0028, rot_euler=(0, 0, 0), mat=mat_gold):
    R = Euler(rot_euler, "XYZ").to_matrix()
    hw, hh = w * 0.5, h * 0.5
    corners = [(-hw, -hh), (hw, -hh), (hw, hh), (-hw, hh), (-hw, -hh)]
    pts = [Vector(center) + R @ Vector((x, 0.0, z)) for x, z in corners]
    frame = loft_path(f"{name}_frame", pts, [(bar_r, bar_r)] * len(pts), n=10,
                      up=R @ Vector((0, -1, 0)), power=2.4, coll=acc_coll)
    prong_pts = [
        Vector(center) + R @ Vector((0.0, -0.001, -hh)),
        Vector(center) + R @ Vector((0.0, -0.002,  0.002)),
    ]
    prong = loft_path(f"{name}_prong", prong_pts, [(bar_r * 0.7, bar_r * 0.7)] * 2, n=8,
                      up=R @ Vector((0, -1, 0)), coll=acc_coll)
    bk = join([frame, prong], name)
    set_material(bk, mat)
    return bk

def make_silver_tip(name, center, w=0.022, h=0.020, bar_r=0.0025):
    cx, cy, cz = center
    pts = [
        (cx - w * 0.5, cy, cz),
        (cx + w * 0.5, cy, cz),
        (cx,           cy, cz - h),
        (cx - w * 0.5, cy, cz),
    ]
    ob = loft_path(name, pts, [(bar_r, bar_r)] * 4, n=10, up=(0, -1, 0), power=2.2, coll=acc_coll)
    set_material(ob, mat_silver)
    return ob

# 1. HairClip_Bat_L: Black bat wing clip with crimson trim on left bang (+X)
make_bat_wings("HairClip_Bat_RedTrim_L", (0.048, -0.091, 1.442), span=0.032, height=0.016, thickness=0.0025,
               rot_euler=(0.15, -0.22, -0.25), mat=mat_red_rib)
make_bat_wings("HairClip_Bat_L",         (0.048, -0.093, 1.442), span=0.028, height=0.013, thickness=0.0030,
               rot_euler=(0.15, -0.22, -0.25), mat=mat_black_lth)

# 2. Choker_Band_Black + Choker_Studs + Choker_Bat_Charm (fitted cleanly outside Collar_Stand_White!)
choker_ring = [
    ring((0.0, 0.006, 1.241), 0.0435, 0.0425, n=40),
    ring((0.0, 0.006, 1.252), 0.0430, 0.0420, n=40),
]
choker = mesh_from_rings("Choker_Band_Black", choker_ring, cap_start=False, cap_end=False, coll=acc_coll)
add_mod(choker, "SOLIDIFY", "Solidify", thickness=0.0022, offset=1.0)
set_material(choker, mat_black_lth)

stud_objs = []
for i in range(8):
    a = -math.pi * 0.5 + (i - 3.5) * 0.36
    sx = 0.045 * math.cos(a)
    sy = 0.006 + 0.044 * math.sin(a)
    st = loft_path(f"_stud_{i}", [(sx, sy, 1.2465), (sx * 1.06, sy * 1.06, 1.2465)],
                   [(0.0022, 0.0022), (0.0010, 0.0010)], n=8, up=(0, 0, 1), coll=acc_coll)
    stud_objs.append(st)
studs = join(stud_objs, "Choker_Studs")
set_material(studs, mat_silver)

make_bat_wings("Choker_Bat_Charm", (0.0, -0.043, 1.226), span=0.016, height=0.010, thickness=0.0025, mat=mat_black_lth)

# 3. Bat_Emblem_Chest + Bow_Chest_Red (snapped directly onto the 3D surface of Chest_Bib_White so zero floating gap!)
bib_ob = bpy.data.objects.get("Chest_Bib_White")
hit_bat = ray_on(bib_ob, (0.0, -0.35, 1.132), (0, 1, 0)) if bib_ob else None
y_bat = (hit_bat[0].y - 0.0080) if hit_bat else -0.122
make_bat_wings("Bat_Emblem_Chest", (0.0, y_bat, 1.142), span=0.032, height=0.017, thickness=0.0040,
               rot_euler=(-0.18, 0.0, 0.0), mat=mat_black_lth)

hit_bow = ray_on(bib_ob, (0.0, -0.35, 1.188), (0, 1, 0)) if bib_ob else None
y_bow = (hit_bow[0].y - 0.0090) if hit_bow else -0.102
make_bow("Bow_Chest_Red", (0.0, y_bow, 1.188), loop_w=0.060, loop_h=0.032, depth=0.014,
         rot_euler=(-0.22, 0.0, 0.0), tail_len=0.072, tail_spread=0.042, tail_w=0.019, mat=mat_red_rib)

# 4. Bow_Twintail_L and Bow_Twintail_R + Long Hanging Crimson Twintail Ribbons
for side, s in (("L", 1.0), ("R", -1.0)):
    make_bow(f"Bow_Twintail_{side}", (s * 0.104, 0.022, 1.474), loop_w=0.054, loop_h=0.030, depth=0.018,
             rot_euler=(0.0, s * 0.25, -s * 0.35), tail_len=0.145, tail_spread=0.028, tail_w=0.015, mat=mat_red_rib)
    rib_pts = [
        (s * 0.104, 0.028, 1.465),
        (s * 0.114, 0.045, 1.380),
        (s * 0.120, 0.068, 1.260),
        (s * 0.126, 0.095, 1.110),
        (s * 0.132, 0.120, 0.960),
    ]
    rib_rads = [(0.012, 0.003), (0.015, 0.003), (0.016, 0.003), (0.015, 0.003), (0.012, 0.003)]
    tr = loft_path(f"Ribbon_Twintail_Long_{side}", rib_pts, rib_rads, n=10, up=(0, -1, 0), coll=acc_coll)
    subsurf(tr, levels=1, render=1)
    set_material(tr, mat_red_rib)

# 5. Bow_Shoulder_L and Bow_Shoulder_R (snapped flush onto the top-front crest of the off-shoulder Sleeve_Puff cuff!)
for side, s in (("L", 1.0), ("R", -1.0)):
    slv_ob = bpy.data.objects.get(f"Sleeve_Puff_{side}")
    hit_sh = ray_on(slv_ob, (s * 0.182, -0.15, 1.22), (0, 0.70, -0.70)) if slv_ob else None
    if hit_sh:
        sh_loc = hit_sh[0] + Vector((0.0, -0.004, 0.004))
    else:
        sh_loc = Vector((s * 0.182, -0.024, 1.184))
    make_bow(f"Bow_Shoulder_{side}", tuple(sh_loc), loop_w=0.046, loop_h=0.022, depth=0.014,
             rot_euler=(0.52, s * 0.22, -s * 0.10), tail_len=0.058, tail_spread=0.026, tail_w=0.013, mat=mat_red_rib)

# 6. Bow_Wrist_L/R + Twin Long Hanging Red Ribbons (at wx = ±0.568 m!) + Gold Metal End-Caps
for side, s in (("L", 1.0), ("R", -1.0)):
    wx = s * 0.568
    make_bow(f"Bow_Wrist_{side}", (wx, -0.024, 1.154), loop_w=0.044, loop_h=0.026, depth=0.016,
             rot_euler=(0.15, 0.0, 0.0), tail_len=0.058, tail_spread=0.032, tail_w=0.015, mat=mat_red_rib)

    # Two long hanging ribbons per wrist aligned to ref_front (px 136..175 and 849..888)
    for tidx, (dx_top, dx_bot, z_bot, y_off) in enumerate([
        (-0.005, -0.012, 0.868, -0.022),
        ( 0.012,  0.024, 0.854, -0.012),
    ], start=1):
        r_pts = [
            (wx + s * dx_top,                  y_off, 1.140),
            (wx + s * (dx_top + dx_bot) * 0.5, y_off, 1.000),
            (wx + s * dx_bot,                  y_off, z_bot + 0.012),
            (wx + s * (dx_bot + 0.002),        y_off, z_bot),
        ]
        r_rads = [(0.013, 0.006), (0.016, 0.007), (0.018, 0.008), (0.018, 0.008)]
        rtail = loft_path(f"Ribbon_Wrist_Tail_{side}_{tidx}", r_pts, r_rads, n=10, up=(0, -1, 0), coll=acc_coll)
        set_material(rtail, mat_red_rib)

        g_pts = [
            (wx + s * dx_bot,           y_off, z_bot + 0.014),
            (wx + s * (dx_bot + 0.002), y_off, z_bot - 0.002),
        ]
        gtip = loft_path(f"Ribbon_Wrist_GoldTip_{side}_{tidx}", g_pts, [(0.019, 0.009), (0.019, 0.009)],
                         n=10, up=(0, -1, 0), power=2.4, coll=acc_coll)
        set_material(gtip, mat_gold)

# 7. Belt_Waist_Black + Silver Waist Buckle (fitted outside Blouse_Bodice & Skirt_Pleated_Black)
belt_rings = [
    ring((0.0, 0.005, 0.974), 0.098, 0.076, n=48, power=2.15),
    ring((0.0, 0.005, 1.004), 0.096, 0.074, n=48, power=2.15),
]
belt = mesh_from_rings("Belt_Waist_Black", belt_rings, cap_start=False, cap_end=False, coll=acc_coll)
add_mod(belt, "SOLIDIFY", "Solidify", thickness=0.0035, offset=1.0)
set_material(belt, mat_black_lth)
make_buckle("Belt_Waist_Buckle_Silver", (0.042, -0.074, 0.989), w=0.020, h=0.030, bar_r=0.0022, mat=mat_silver)

# 8. Skirt Belt Straps, Gold/Silver Buckles, Hanging Red Ribbons & Black Garter Loops
strap_fr_pts = [
    (-0.048, -0.072, 0.992),
    (-0.088, -0.114, 0.915),
    (-0.118, -0.156, 0.825),
    (-0.132, -0.180, 0.735),
    (-0.128, -0.168, 0.605),
]
strap_fr = loft_path("Strap_Skirt_Red_Front_R", strap_fr_pts,
                     [(0.017, 0.004), (0.018, 0.004), (0.018, 0.004), (0.017, 0.004), (0.005, 0.003)],
                     n=10, up=(0, -1, 0), power=2.3, coll=acc_coll)
set_material(strap_fr, mat_red_rib)
make_buckle("Buckle_Gold_Front_R", (-0.088, -0.118, 0.915), w=0.038, h=0.028, bar_r=0.0035,
            rot_euler=(0.35, 0.15, -0.32), mat=mat_gold)

strap_fl_pts = [
    (0.052, -0.072, 0.992),
    (0.082, -0.115, 0.905),
    (0.112, -0.158, 0.810),
    (0.128, -0.178, 0.720),
    (0.134, -0.162, 0.565),
]
strap_fl = loft_path("Strap_Skirt_Black_Front_L", strap_fl_pts,
                     [(0.015, 0.004), (0.016, 0.004), (0.016, 0.004), (0.015, 0.004), (0.013, 0.004)],
                     n=10, up=(0, -1, 0), power=2.3, coll=acc_coll)
set_material(strap_fl, mat_black_lth)
make_buckle("Buckle_Silver_Front_L", (0.082, -0.119, 0.905), w=0.034, h=0.025, bar_r=0.0030,
            rot_euler=(0.35, -0.15, 0.28), mat=mat_silver)
make_silver_tip("Ring_Heart_Silver_Front_L", (0.134, -0.162, 0.562), w=0.024, h=0.022)

for side, s in (("L", 1.0), ("R", -1.0)):
    b_pts = [
        (s * 0.052, 0.076, 0.992),
        (s * 0.095, 0.122, 0.910),
        (s * 0.132, 0.166, 0.815),
        (s * 0.148, 0.188, 0.725),
        (s * 0.142, 0.172, 0.610),
    ]
    bs = loft_path(f"Strap_Skirt_Red_Back_{side}", b_pts,
                   [(0.017, 0.004), (0.018, 0.004), (0.018, 0.004), (0.017, 0.004), (0.005, 0.003)],
                   n=10, up=(0, 1, 0), power=2.3, coll=acc_coll)
    set_material(bs, mat_red_rib)
    make_buckle(f"Buckle_Gold_Back_{side}", (s * 0.095, 0.126, 0.910), w=0.038, h=0.028, bar_r=0.0035,
                rot_euler=(-0.35, s * 0.15, s * 0.32), mat=mat_gold)

for side, s in (("L", 1.0), ("R", -1.0)):
    # Outer long crimson ribbon + gold tip (flared to x = ±0.236 m at z = 0.495 m to match ref_front & ref_side!)
    rh_pts = [
        (s * 0.176, 0.045, 0.745),
        (s * 0.208, 0.062, 0.620),
        (s * 0.236, 0.075, 0.498),
    ]
    rh = loft_path(f"Ribbon_Hang_Red_{side}", rh_pts, [(0.016, 0.008), (0.017, 0.009), (0.017, 0.009)],
                   n=10, up=(0, -1, 0), power=2.3, coll=acc_coll)
    set_material(rh, mat_red_rib)

    gt_pts = [
        (s * 0.234, 0.074, 0.504),
        (s * 0.238, 0.076, 0.486),
    ]
    gt = loft_path(f"Ribbon_Hang_GoldTip_{side}", gt_pts, [(0.018, 0.010), (0.018, 0.010)],
                   n=10, up=(0, -1, 0), power=2.4, coll=acc_coll)
    set_material(gt, mat_gold)

    bl_pts = [
        (s * 0.156, -0.025, 0.735),
        (s * 0.165, -0.020, 0.615),
        (s * 0.162, -0.016, 0.518),
    ]
    bl = loft_path(f"Strap_Loop_Black_{side}", bl_pts, [(0.013, 0.006), (0.013, 0.006), (0.012, 0.006)],
                   n=10, up=(0, -1, 0), power=2.3, coll=acc_coll)
    set_material(bl, mat_black_lth)
    make_silver_tip(f"Ring_Heart_Silver_{side}", (s * 0.162, -0.016, 0.515), w=0.024, h=0.022)

    loop_pts = [
        (s * 0.130, -0.045, 0.725),
        (s * 0.145, -0.025, 0.605),
        (s * 0.162, -0.018, 0.625),
    ]
    lp_s = loft_path(f"Strap_Garter_Curve_{side}", loop_pts, [(0.011, 0.005)] * 3,
                     n=10, up=(0, -1, 0), power=2.3, coll=acc_coll)
    set_material(lp_s, mat_black_lth)

make_silver_tip("Ring_Heart_Silver_Inner_R", (-0.128, -0.166, 0.598), w=0.022, h=0.020)

# 9. Boot Ankle Straps (2 per boot) + Silver Rectangular Buckles on front-outer ankle
for side, s in (("L", 1.0), ("R", -1.0)):
    xc = s * 0.096
    for bname, z_front, z_back, rx, ry in [
        ("Upper", 0.188, 0.194, 0.051, 0.050),
        ("Lower", 0.136, 0.146, 0.050, 0.053),
    ]:
        s_rings = []
        for dz in (-0.009, 0.009):
            pts = []
            for i in range(32):
                a = 2 * math.pi * i / 32
                ca, sa = math.cos(a), math.sin(a)
                z_p = 0.5 * (z_front + z_back) + 0.5 * (z_back - z_front) * sa + dz
                pts.append(Vector((xc + rx * ca, -0.002 + ry * sa, z_p)))
            s_rings.append(pts)
        bstrap = mesh_from_rings(f"Boot_Strap_{bname}_{side}", s_rings, cap_start=False, cap_end=False, coll=acc_coll)
        add_mod(bstrap, "SOLIDIFY", "Solidify", thickness=0.003, offset=1.0)
        set_material(bstrap, mat_black_lth)

        # Position silver buckle on front-outer ankle (45 deg) so it shows clearly in Front AND Side views!
        bx = xc + s * (rx * 0.72)
        by = -ry * 0.74
        bz = z_front
        make_buckle(f"Boot_Buckle_{bname}_{side}", (bx, by, bz), w=0.024, h=0.025, bar_r=0.0028,
                    rot_euler=(0.14, -s * 0.30, s * 0.65), mat=mat_silver)

bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {"status": "Phase 6 Accessories calibrated", "count": len(acc_coll.objects)}
