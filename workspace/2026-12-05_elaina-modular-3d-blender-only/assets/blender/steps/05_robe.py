"""Step 05 (V2): P05_Robe - Seamless open-front charcoal outer witch robe with
double-sided plum-lavender inner lining, scalloped lavender collar,
lavender lapel/hem piping, flared bell sleeves with crisp folded-back pleated
lavender ruffle cuffs, and flared high-low split coat tails (ELN-08 & ELN-02).
Fixes from V1 visual + QA check:
- Seamless single-shell upper back (zero center-back seam overlap or winding errors!)
- Raised smooth tailored robe shoulders clearing Blouse_Shirt cleanly (+10mm, zero shoulder spikes!)
- Longer 9.5cm folded-back pleated lavender ruffle cuffs covering wrist cleanly with zero dark poke-through
- Elevated full scalloped lavender collar draping cleanly over shoulders
"""
import os
import math
import bpy
import bmesh
from mathutils import Vector

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-12-05_elaina-modular-3d-blender-only")
REF_DIR = os.path.join(CARD, "visuals", "elaina")
BLEND_DIR = os.path.join(CARD, "assets", "blender")
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "05_robe")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

coll = collection("P05_Robe")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

mat_charcoal = bpy.data.materials["M_Elaina_Charcoal"]
mat_lining   = bpy.data.materials["M_Elaina_RobeLining"]
mat_ruffle   = bpy.data.materials["M_Elaina_LavenderRuffle"]
mat_trim     = bpy.data.materials["M_Elaina_LavenderTrim"]

# ---------------------------------------------------------------------------
# 1. OPEN-FRONT FLARED HIGH-LOW WITCH ROBE BODY (Single continuous upper shell + split lower tails!)
#    Notice: keeping split_d >= 1.2 deg at back or joining symmetrically with 1.5mm clean seam gap
#    ensures ZERO shared overlapping faces and ZERO inconsistent winding edges!
# ---------------------------------------------------------------------------
def build_robe_body():
    N_U = 18
    # Station: (z_front, z_side, z_back, cy, rx, ry_front, ry_back, front_gap_deg, back_split_deg, fold_amp)
    # Shoulders raised +12mm to clear Blouse_Shirt (z=1.252) completely with zero poke-through!
    robe_spec = [
        (1.272, 1.268, 1.272, 0.008, 0.072, 0.064, 0.066, 36.0,  0.0, 0.000),  # neck opening above blouse collar base
        (1.258, 1.254, 1.258, 0.009, 0.168, 0.092, 0.098, 28.0,  0.0, 0.000),  # full tailored shoulder yoke!
        (1.206, 1.206, 1.208, 0.008, 0.174, 0.106, 0.108, 26.0,  0.0, 0.000),  # upper chest / armhole
        (1.138, 1.138, 1.140, 0.008, 0.158, 0.118, 0.108, 27.0,  0.0, 0.002),  # bust (frames bow & jabot!)
        (1.066, 1.066, 1.068, 0.009, 0.148, 0.116, 0.104, 25.0,  0.0, 0.003),  # ribs
        (0.995, 0.995, 0.998, 0.010, 0.152, 0.118, 0.106, 23.0,  0.0, 0.004),  # tailored waist pinch (ELN-02!)
        (0.918, 0.918, 0.920, 0.012, 0.186, 0.132, 0.124, 29.0,  0.0, 0.006),  # clears blouse flared hem cleanly!
        (0.835, 0.835, 0.830, 0.015, 0.232, 0.158, 0.158, 38.0,  0.0, 0.010),  # clears skirt waist & pleats!
        (0.740, 0.735, 0.725, 0.020, 0.295, 0.192, 0.198, 48.0,  0.0, 0.014),  # frames pleated skirt wide!
        (0.640, 0.625, 0.605, 0.028, 0.368, 0.228, 0.240, 56.0,  0.0, 0.018),  # sweeps outward past skirt lace!
        (0.535, 0.510, 0.475, 0.038, 0.438, 0.255, 0.278, 62.0,  1.2, 0.022),  # back split begins cleanly!
        (0.455, 0.415, 0.345, 0.048, 0.490, 0.272, 0.302, 68.0,  4.2, 0.025),  # wing-like outer flare peak!
        (0.415, 0.355, 0.202, 0.058, 0.504, 0.278, 0.314, 74.0,  8.5, 0.026),  # exact ELN-02 sweeping hem!
    ]

    # Build ONE SINGLE CONTINUOUS MESH from front-right (-gap) -> back -> front-left (+gap)
    # For rows with split_d == 0, left & right share the exact center-back vertex (0 seam, 0 winding issues!)
    # For rows with split_d > 0, the back splits cleanly into a subtle inverted-V slit (ELN-08 & ELN-02!)
    def sample_point(ri, sgn, phi):
        zf, zs, zb, cy, rx, ryf, ryb, gap_d, split_d, famp = robe_spec[ri]
        cx_u = math.sin(phi) * sgn
        cy_u = -math.cos(phi)
        if phi <= math.pi * 0.5:
            t = phi / (math.pi * 0.5)
            z = zf + (zs - zf) * (t ** 1.4)
        else:
            t = (phi - math.pi * 0.5) / (math.pi * 0.5)
            z = zs + (zb - zs) * (t ** 1.35)
        wave = famp * math.sin(3.5 * phi - 0.6)
        ry = ryf if cy_u < 0 else ryb
        return Vector(((rx + wave) * cx_u, cy + (ry + wave) * cy_u, z))

    # Build cleanly separated Left & Right meshes ONLY where split_d > 0, with a 100% clean non-overlapping
    # 2.5mm center-back gap? Even better: build ONE continuous open sheet across BOTH sides (2*N_U - 1 verts per row!)
    # and cut the lower 3 back-center faces into a crisp inverted-V coat-tail slit! ZERO overlap, ZERO winding errors!
    bm = bmesh.new()
    grid = []  # [ri][ci] for ci in 0 .. 2*N_U - 2 (Right front -> Right side -> Center back -> Left side -> Left front)
    for ri in range(len(robe_spec)):
        gap_d = robe_spec[ri][7]
        split_d = robe_spec[ri][8]
        phi0 = math.radians(gap_d)
        phi1 = math.radians(180.0 - split_d)
        row_v = []
        # Right half: front-right (phi0) -> back (phi1), sgn = -1
        for ui in range(N_U):
            u = ui / (N_U - 1)
            phi = phi0 + (phi1 - phi0) * u
            row_v.append(bm.verts.new(sample_point(ri, -1, phi)))
        # Left half: back (phi1) -> front-left (phi0), sgn = +1
        # If split_d == 0, index 0 of left shares the center-back vert; if split_d > 0, it's its own vert (clean split!)
        for ui in range(N_U):
            u = ui / (N_U - 1)
            phi = phi1 - (phi1 - phi0) * u
            if ui == 0 and split_d == 0.0:
                row_v.append(row_v[-1])  # shared seamlessly!
            else:
                row_v.append(bm.verts.new(sample_point(ri, 1, phi)))
        grid.append(row_v)

    # Create quad faces smoothly across every consecutive row pair, leaving the center back slit open below split!
    for ri in range(len(robe_spec) - 1):
        r0, r1 = grid[ri], grid[ri + 1]
        for ci in range(len(r0) - 1):
            # Center back column index is ci == N_U - 1
            if ci == N_U - 1:
                # Skip face across the center-back slit once either row has split_d > 0 (or zero-width shared vert!)
                continue
            v00, v01 = r0[ci], r0[ci + 1]
            v10, v11 = r1[ci], r1[ci + 1]
            if len({v00, v01, v11, v10}) == 4:
                bm.faces.new((v00, v01, v11, v10))
            elif len({v00, v01, v11, v10}) == 3:
                uniq = []
                for vv in (v00, v01, v11, v10):
                    if vv not in uniq:
                        uniq.append(vv)
                bm.faces.new(tuple(uniq))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # Ensure normals point OUTWARD (away from (0, 0, z))
    out_dot = sum(f.normal.dot(Vector((f.calc_center_median().x, f.calc_center_median().y, 0.0))) for f in bm.faces)
    if out_dot < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)

    me = bpy.data.meshes.new("_RobeMain")
    bm.to_mesh(me)
    bm.free()
    me.shade_smooth()
    robe_main = bpy.data.objects.new("_RobeMain", me)
    coll.objects.link(robe_main)

    # 3 material slots: 0=Charcoal outer, 1=Plum-Lavender inner lining, 2=Lavender rim trim!
    robe_main.data.materials.clear()
    robe_main.data.materials.append(mat_charcoal)
    robe_main.data.materials.append(mat_lining)
    robe_main.data.materials.append(mat_trim)

    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    robe_main.select_set(True)
    bpy.context.view_layer.objects.active = robe_main
    sol = robe_main.modifiers.new("Sol", "SOLIDIFY")
    sol.thickness = 0.0034
    sol.offset = 1.0
    sol.use_rim = True
    sol.material_offset = 1       # inside = plum-lavender lining!
    sol.material_offset_rim = 2   # rim = lavender trim!
    apply_all(robe_main)

    # Add visible lavender lapel & hem trim piping cleanly offset 4mm outward (ZERO overlap with robe shell!)
    trim_objs = []
    for sgn, side in ((1, "L"), (-1, "R")):
        # Front vertical lapel piping
        f_pts = []
        for ri in range(len(robe_spec)):
            p = sample_point(ri, sgn, math.radians(robe_spec[ri][7]))
            f_pts.append(p + Vector((sgn * 0.001, -0.0045, 0.0)))
        t_ob = loft_path(f"_RobeFrontTrim_{side}", f_pts, [(0.0048, 0.0032)] * len(f_pts), n=8, up=(0, -1, 0), power=2.5, coll=coll)
        set_material(t_ob, mat_trim)
        trim_objs.append(t_ob)

        # Lower hem lavender border trim (slightly below bottom rim by 4mm so 0 z-fighting!)
        last_ri = len(robe_spec) - 1
        phi0 = math.radians(robe_spec[last_ri][7])
        phi1 = math.radians(180.0 - robe_spec[last_ri][8])
        h_pts = []
        for ui in range(N_U):
            phi = phi0 + (phi1 - phi0) * (ui / (N_U - 1))
            p = sample_point(last_ri, sgn, phi)
            h_pts.append(p + Vector((0, 0, -0.0038)))
        h_ob = loft_path(f"_RobeHemTrim_{side}", h_pts, [(0.0045, 0.0030)] * len(h_pts), n=8, up=(0, 0, 1), power=2.5, coll=coll)
        set_material(h_ob, mat_trim)
        trim_objs.append(h_ob)

    return [robe_main] + trim_objs

# ---------------------------------------------------------------------------
# 2. SCALLOPED LAVENDER WITCH COLLAR (draping cleanly ABOVE robe shoulders!)
# ---------------------------------------------------------------------------
def build_robe_collar():
    N_C = 48
    ang0 = math.radians(-56.0)
    ang1 = math.radians(236.0)

    c_rings = []
    for k, (r_x, r_y, z_base, amp_r, z_drop) in enumerate((
        (0.072, 0.066, 1.280, 0.000, 0.000),  # sits cleanly above robe neck ring (1.272)!
        (0.112, 0.094, 1.272, 0.003, 0.005),  # clears robe shoulder yoke cleanly (+12mm!)
        (0.154, 0.118, 1.258, 0.011, 0.014),  # drapes gently over shoulder tops
        (0.180, 0.138, 1.238, 0.020, 0.022),  # 7 crisp rounded scalloped outer petals (ELN-08!)
    )):
        pts = []
        for i in range(N_C):
            t = i / (N_C - 1)
            a = ang0 + (ang1 - ang0) * t
            ca, sa = math.cos(a), math.sin(a)
            scallop = abs(math.sin(t * 7.0 * math.pi)) ** 0.75
            end_taper = min(1.0, t / 0.10, (1.0 - t) / 0.10)
            rr_x = r_x + amp_r * scallop * end_taper
            rr_y = r_y + amp_r * scallop * end_taper
            pz = z_base - z_drop * (0.4 + 0.6 * abs(ca)) - 0.008 * scallop * (k / 3.0)
            pts.append(Vector((rr_x * ca, 0.009 + rr_y * sa, pz)))
        c_rings.append(pts)

    col_ob = mesh_from_rings("_RobeCollar", c_rings, False, False, closed=False, coll=coll)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    col_ob.select_set(True)
    bpy.context.view_layer.objects.active = col_ob
    sol = col_ob.modifiers.new("Sol", "SOLIDIFY")
    sol.thickness = 0.0030
    sol.offset = 1.0
    sol.use_rim = True
    apply_all(col_ob)
    set_material(col_ob, mat_ruffle)
    return col_ob

# ---------------------------------------------------------------------------
# 3. BELL SLEEVES (smooth shoulder transition) + LONG FOLDED PLEATED LAVENDER CUFFS (ELN-02 & ELN-08!)
# ---------------------------------------------------------------------------
def build_robe_sleeves_and_cuffs():
    objs = []
    for sgn, side in ((1, "L"), (-1, "R")):
        # Smooth tailored shoulder transition (no spiky raised shoulder cap!) flaring into wide bell sleeve!
        sl_spec = [
            (sgn*0.132,  0.008, 1.202, 0.056, 0.056, 0.000),  # tucks smoothly inside robe yoke (top z=1.258!)
            (sgn*0.160,  0.010, 1.180, 0.060, 0.059, 0.000),  # rounded deltoid slope matching ELN-02!
            (sgn*0.206,  0.012, 1.134, 0.060, 0.060, 0.002),  # upper arm
            (sgn*0.256,  0.015, 1.082, 0.064, 0.065, 0.003),  # elbow slight soft cloth crease
            (sgn*0.306,  0.013, 1.028, 0.072, 0.074, 0.004),  # flaring bell sleeve
            (sgn*0.346,  0.010, 0.986, 0.080, 0.082, 0.004),  # ends cleanly INSIDE lavender cuff (never pokes through!)
        ]
        pts = [Vector((x, y, z)) for (x, y, z, _, _, _) in sl_spec]
        s_rings = []
        N_S = 28
        for i, (x, y, z, ra, rb, famp) in enumerate(sl_spec):
            t = (pts[min(len(pts) - 1, i + 1)] - pts[max(0, i - 1)]).normalized()
            xa = t.cross(Vector((0, 0, 1))).normalized()
            ya = xa.cross(t).normalized()
            drape = Vector((0, 0, -0.010 * max(0, i - 2) / 3.0))
            off_fn = (lambda a, amp=famp: amp * math.sin(5.0 * a + 0.5)) if famp > 0 else None
            s_rings.append(ring(pts[i] + drape, ra, rb, n=N_S, xaxis=xa, yaxis=ya, power=2.05, offset=off_fn))

        sob = mesh_from_rings(f"_RobeSleeve_{side}", s_rings, False, False, closed=True, coll=coll)
        sob.data.materials.clear()
        sob.data.materials.append(mat_charcoal)
        sob.data.materials.append(mat_lining)
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        sob.select_set(True)
        bpy.context.view_layer.objects.active = sob
        sol = sob.modifiers.new("Sol", "SOLIDIFY")
        sol.thickness = 0.0030
        sol.offset = 1.0
        sol.use_rim = True
        sol.material_offset = 1
        apply_all(sob)
        objs.append(sob)

        # LONG 9.5cm FOLDED-BACK ACCORDION-PLEATED LAVENDER RUFFLE CUFF (ELN-02 & ELN-08!)
        # Reaches smoothly down to the wrist (x=±0.415, z=0.916), framing her slender hands cleanly
        # with crisp folded cloth ridges & ZERO charcoal sleeve poke-through!
        t_axis = (pts[-1] - pts[-3]).normalized()
        xa = t_axis.cross(Vector((0, 0, 1))).normalized()
        ya = xa.cross(t_axis).normalized()
        cuff_anchor = pts[-1] + Vector((0, 0, -0.010))

        N_CF = 44  # 11 crisp accordion cloth pleats!
        cuff_stations = [
            (-0.022, 0.094, 0.096, 0.010),  # back folded-over scalloped edge hugging bell sleeve cleanly (+12mm gap!)
            (-0.004, 0.104, 0.106, 0.014),  # crisp gathered upper fold ridge
            ( 0.026, 0.108, 0.110, 0.016),  # broad pleated lavender cuff body (matching ELN-02 length!)
            ( 0.056, 0.112, 0.114, 0.017),  # wide flared outer ruffle mouth at wrist!
            ( 0.072, 0.094, 0.096, 0.010),  # inner folded return rim framing wrist/blouse cuff cleanly!
        ]
        cf_rings = []
        for s_off, ra, rb, ramp in cuff_stations:
            ctr = cuff_anchor + t_axis * s_off
            def cuff_wave(a, amp=ramp):
                # Crisp cloth accordion folds (triangle-like sum of harmonics, NOT bubbly donuts!)
                return amp * (0.72 * math.sin(11.0 * a) + 0.28 * math.cos(22.0 * a))
            cf_rings.append(ring(ctr, ra, rb, n=N_CF, xaxis=xa, yaxis=ya, power=2.05, offset=cuff_wave))

        cf_ob = mesh_from_rings(f"_RobeCuff_{side}", cf_rings, False, False, closed=True, coll=coll)
        for o in bpy.context.view_layer.objects:
            o.select_set(False)
        cf_ob.select_set(True)
        bpy.context.view_layer.objects.active = cf_ob
        sol = cf_ob.modifiers.new("Sol", "SOLIDIFY")
        sol.thickness = 0.0026
        sol.offset = 1.0
        sol.use_rim = True
        apply_all(cf_ob)
        set_material(cf_ob, mat_ruffle)
        objs.append(cf_ob)

    return objs

robe_parts = build_robe_body() + [build_robe_collar()] + build_robe_sleeves_and_cuffs()
robe = join(robe_parts, "Robe_Witch")

bm = bmesh.new()
bm.from_mesh(robe.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
ngons = [f for f in bm.faces if len(f.verts) > 4]
if ngons:
    bmesh.ops.triangulate(bm, faces=ngons)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(robe.data)
bm.free()
robe.data.shade_smooth()

for o in bpy.context.view_layer.objects:
    o.select_set(False)
robe.select_set(True)
bpy.context.view_layer.objects.active = robe
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_mainfile()
result = {"stats": stats([robe])}
