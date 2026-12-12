"""Step 06 (V2): P06_Boots - Tailored ankle-height brown leather wandering-witch boots
(Boot_L, Boot_R) matched pixel-for-pixel to ELN-02 & ELN-09:
- True ankle-boot height (cuff top Z = 0.215m, folded wing cuff flaring cleanly to Z = 0.125m)
- Slimmer tailored folded leather collar with crisp front V-notch and angled flared side flaps
- Continuous ray-fitted arched vamp seam + vertical center shaft seam
- Dark flat-heeled outsole dropping cleanly to Z = -0.005m (zero bare-sole z-fighting!)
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
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "06_boots")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

coll = collection("P06_Boots")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

mat_leather = bpy.data.materials["M_Elaina_BootLeather"]
mat_sole    = bpy.data.materials["M_Elaina_BootSole"]

def build_single_boot(sgn, side):
    b_parts = []
    fcx = sgn * 0.084

    # -----------------------------------------------------------------------
    # A) DARK FLAT-HEELED OUTSOLE + HEEL BLOCK (Z = -0.0055m .. +0.015m -> clears bare sole Z=0!)
    # -----------------------------------------------------------------------
    sole_stations = [
        ( 0.056, 0.022, -0.0055, 0.015),
        ( 0.042, 0.036, -0.0055, 0.016),
        ( 0.016, 0.037, -0.0055, 0.016),
        ( 0.004, 0.034, -0.0010, 0.015),  # crisp heel arch step (ELN-09!)
        (-0.028, 0.036, -0.0020, 0.015),
        (-0.068, 0.045, -0.0055, 0.014),
        (-0.102, 0.044, -0.0055, 0.014),
        (-0.123, 0.033, -0.0035, 0.014),
        (-0.132, 0.015, -0.0015, 0.012),
    ]
    s_rings = []
    for (y, rx, zb, zt) in sole_stations:
        cz = 0.5 * (zb + zt)
        rz = 0.5 * (zt - zb)
        s_rings.append(ring((fcx, y, cz), rx, rz, n=16, xaxis=(1, 0, 0), yaxis=(0, 0, 1), power=3.2))
    sole_ob = mesh_from_rings(f"_BootSole_{side}", s_rings, True, True, coll=coll)
    set_material(sole_ob, mat_sole)
    b_parts.append(sole_ob)

    # -----------------------------------------------------------------------
    # B) BOOT FOOT UPPER / VAMP & ROUNDED TOE BOX (clears bare toes cleanly!)
    # -----------------------------------------------------------------------
    vamp_stations = [
        ( 0.052, 0.022, 0.038, 0.024, 2.5),
        ( 0.030, 0.036, 0.048, 0.034, 2.4),
        ( 0.000, 0.038, 0.058, 0.044, 2.3),
        (-0.034, 0.040, 0.050, 0.036, 2.3),
        (-0.068, 0.045, 0.041, 0.027, 2.4),
        (-0.098, 0.044, 0.036, 0.022, 2.5),
        (-0.118, 0.037, 0.030, 0.016, 2.4),
        (-0.129, 0.020, 0.022, 0.010, 2.2),
    ]
    v_rings = []
    for (y, rx, cz, rz, pw) in vamp_stations:
        pts = []
        for i in range(18):
            a = 2.0 * math.pi * i / 18
            ca, sa = math.cos(a), math.sin(a)
            px = fcx + rx * math.copysign(abs(ca) ** (2.0 / pw), ca)
            pz = 0.012 + (cz + rz - 0.012) * (sa ** (2.0 / pw)) if sa >= 0 else 0.012
            pts.append(Vector((px, y, pz)))
        v_rings.append(pts)
    vamp_ob = mesh_from_rings(f"_BootVamp_{side}", v_rings, True, True, coll=coll)
    set_material(vamp_ob, mat_leather)
    b_parts.append(vamp_ob)

    # -----------------------------------------------------------------------
    # C) ANKLE BOOT SHAFT (True ELN-02 ankle height: Z = 0.048 .. 0.212m!)
    # -----------------------------------------------------------------------
    shaft_spec = [
        (0.048,  0.008, 0.037, 0.046, 0.043),
        (0.082,  0.006, 0.035, 0.043, 0.041),
        (0.116,  0.006, 0.035, 0.041, 0.041),  # subtle ankle crease
        (0.148,  0.006, 0.037, 0.042, 0.042),
        (0.180,  0.006, 0.040, 0.044, 0.044),
        (0.210,  0.007, 0.043, 0.046, 0.046),  # crisp ankle boot top rim (matches ELN-02 exact height!)
    ]
    sh_rings = []
    N_SH = 24
    for (z, cy, rx, ryf, ryb) in shaft_spec:
        pts = []
        for i in range(N_SH):
            a = 2.0 * math.pi * i / N_SH
            ca, sa = math.cos(a), math.sin(a)
            # Crisp subtle front vertical leather seam crease (ELN-02 & ELN-09!)
            seam = 0.0018 * math.exp(-((ca / 0.12) ** 2)) if sa < 0 else 0.0
            z_mod = z
            if z > 0.185 and sa < 0:
                z_mod -= 0.022 * math.exp(-((ca / 0.28) ** 2)) * ((z - 0.185) / 0.025)
            ry = ryf if sa < 0 else ryb
            pts.append(Vector((fcx + rx * ca, cy + (ry + seam) * sa, z_mod)))
        sh_rings.append(pts)

    shaft_ob = mesh_from_rings(f"_BootShaft_{side}", sh_rings, False, False, closed=True, coll=coll)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    shaft_ob.select_set(True)
    bpy.context.view_layer.objects.active = shaft_ob
    sol = shaft_ob.modifiers.new("Sol", "SOLIDIFY")
    sol.thickness = 0.0028
    sol.offset = 1.0
    sol.use_rim = True
    apply_all(shaft_ob)
    set_material(shaft_ob, mat_leather)
    b_parts.append(shaft_ob)

    # -----------------------------------------------------------------------
    # D) TAILORED SPLIT-FRONT FOLDED LEATHER COLLAR CUFF (Z = 0.215m flaring down to 0.125m!)
    #    Matches ELN-02 & ELN-09 exact slim top -> angled flaring wing-flap bottom silhouette!
    # -----------------------------------------------------------------------
    N_CF = 30
    # Open front split (-78 deg -> +258 deg -> clean V opening showing front shaft seam!)
    a0 = math.radians(-78.0)
    a1 = math.radians(258.0)

    # Narrower at top rim (0.044) flaring smoothly OUTWARD toward bottom tips (0.056) just like ELN-02!
    cuff_prof = [
        (0.202, 0.044, 0.046, 0.047, 0.000),  # inner tucked lip meeting boot shaft top
        (0.216, 0.047, 0.049, 0.050, 0.001),  # neat slim folded top rim (NOT bulky donut!)
        (0.186, 0.050, 0.051, 0.052, 0.005),  # crisp tailored downward fold
        (0.152, 0.054, 0.053, 0.053, 0.011),  # flaring angled side flaps!
        (0.124, 0.056, 0.054, 0.052, 0.015),  # crisp pointed flared outer corners (ELN-02!)
    ]
    cf_rings = []
    for row_i, (z0, rx, ryf, ryb, flare) in enumerate(cuff_prof):
        pts = []
        for i in range(N_CF):
            t = i / (N_CF - 1)
            a = a0 + (a1 - a0) * t
            ca, sa = math.cos(a), math.sin(a)
            front_edge = max(math.exp(-((t / 0.15) ** 2)), math.exp(-(((1.0 - t) / 0.15) ** 2)))
            side_wing = abs(ca) ** 1.6
            z = z0
            if row_i <= 1:
                z -= 0.024 * front_edge
            else:
                # Front split edges taper gently back up into the V-split while outer sides droop to angled wings!
                z += 0.014 * max(0.0, sa) * (row_i / 4.0) - 0.006 * side_wing * (row_i / 4.0)
            # Widen flare cleanly along sides as collar drops downward
            r_x = rx + flare * (0.75 * side_wing + 0.15 * front_edge)
            r_y = (ryf if sa < 0 else ryb) + flare * 0.18 * front_edge
            # Pull front split corners slightly outward so front shaft seam peeks clearly between flaps!
            if row_i >= 2 and front_edge > 0.25:
                r_x += 0.005 * front_edge * (row_i / 4.0)
            pts.append(Vector((fcx + r_x * ca, 0.007 + r_y * sa, z)))
        cf_rings.append(pts)

    cuff_ob = mesh_from_rings(f"_BootCuff_{side}", cf_rings, False, False, closed=False, coll=coll)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    cuff_ob.select_set(True)
    bpy.context.view_layer.objects.active = cuff_ob
    sol = cuff_ob.modifiers.new("Sol", "SOLIDIFY")
    sol.thickness = 0.0030
    sol.offset = 1.0
    sol.use_rim = True
    apply_all(cuff_ob)
    set_material(cuff_ob, mat_leather)
    b_parts.append(cuff_ob)

    # -----------------------------------------------------------------------
    # E) CONTINUOUS RAY-PROJECTED ARCHED VAMP SEAM RIDGE (ELN-09!)
    # -----------------------------------------------------------------------
    seam_pts = []
    for k in range(15):
        u = -0.92 + 1.84 * (k / 14.0)
        px = fcx + 0.046 * u
        py = -0.058 - 0.020 * (1.0 - u * u)
        # Cast ray from above-front directly onto vamp_ob so seam sits flush on the leather!
        origin = Vector((px, py - 0.08, 0.12))
        target = Vector((px, py + 0.02, 0.015))
        hit = ray_on(vamp_ob, origin, (target - origin).normalized())
        if hit:
            loc, nor, _ = hit
            seam_pts.append(loc + nor * 0.0014)
    if len(seam_pts) >= 4:
        vamp_seam = loft_path(f"_BootVampSeam_{side}", seam_pts, [(0.0018, 0.0014)] * len(seam_pts), n=6, up=(0, 0, 1), power=2.2, coll=coll)
        set_material(vamp_seam, mat_sole)
        b_parts.append(vamp_seam)

    boot = join(b_parts, f"Boot_{side}")
    bm = bmesh.new()
    bm.from_mesh(boot.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(boot.data)
    bm.free()
    boot.data.shade_smooth()

    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    boot.select_set(True)
    bpy.context.view_layer.objects.active = boot
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")
    return boot

boot_l = build_single_boot(1, "L")
boot_r = build_single_boot(-1, "R")

bpy.ops.wm.save_mainfile()
result = {"stats": stats([boot_l, boot_r])}
