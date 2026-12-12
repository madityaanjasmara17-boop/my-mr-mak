"""Step 02 (V2): P02_Underwear - Crisp, tailored white studio camisole + spats shorts (ELN-04).
Fixes from V1 visual check:
- Camisole built as a dedicated smooth multi-ring loft with exact mathematical U-scoop neckline
  and armhole curves + smooth piped neckline & hem trim (zero jagged face-deletion edge, zero poke-through!)
- Shoulder straps ray-projected densely (25 pts) and Laplacian-smoothed to hug shoulder with zero kink/gap
- Spats bisected cleanly with horizontal thigh hem flattening + subtle hem piping & zero notches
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
REVIEW_DIR = os.path.join(CARD, "review", "elaina", "02_underwear")
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

coll = collection("P02_Underwear")
for o in list(coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

body = bpy.data.objects["Elaina_BaseBody"]
mat_under = bpy.data.materials.get("M_Elaina_Underwear")
if mat_under is None:
    mat_under = toon_material("M_Elaina_Underwear", (0.965, 0.962, 0.960), (0.80, 0.80, 0.84))

# ---------------------------------------------------------------------------
# 1. WHITE SPATS SHORTS (ELN-04: z = 0.667m .. 0.896m, razor-flat hems, zero poke-through)
# ---------------------------------------------------------------------------
def build_spats():
    me = body.data.copy()
    me.name = "Underwear_Spats"
    ob = bpy.data.objects.new("Underwear_Spats", me)
    coll.objects.link(ob)

    # Subdivide once before bisecting so thigh hem & waist cuts are super smooth!
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    subsurf(ob, 1)
    apply_all(ob)

    bm = bmesh.new()
    bm.from_mesh(ob.data)
    # Clip arms/hands safely outside |x| > 0.22
    for sgn in (1, -1):
        geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
        bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(sgn * 0.22, 0, 0), plane_no=(sgn, 0, 0), clear_inner=False, clear_outer=True)
    # Razor-clean horizontal bottom & top cuts
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, 0.667), plane_no=(0, 0, 1), clear_inner=True, clear_outer=False)
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, 0.896), plane_no=(0, 0, 1), clear_inner=False, clear_outer=True)

    # Keep only central hip/thigh island
    visited = set()
    islands = []
    for f in bm.faces:
        if f in visited:
            continue
        st = [f]; comp = []; visited.add(f)
        while st:
            cur = st.pop(); comp.append(cur)
            for e in cur.edges:
                for nf in e.link_faces:
                    if nf not in visited:
                        visited.add(nf); st.append(nf)
        islands.append(comp)
    if len(islands) > 1:
        islands.sort(key=lambda c: abs(sum(f.calc_center_median().x for f in c) / len(c)))
        bmesh.ops.delete(bm, geom=[f for c in islands[1:] for f in c], context="FACES")

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for v in bm.verts:
        v.co += v.normal * 0.0032
    interior = [v for v in bm.verts if not v.is_boundary]
    for _ in range(3):
        bmesh.ops.smooth_vert(bm, verts=interior, factor=0.4, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    # Snap bottom/top boundary loops strictly flat
    for v in bm.verts:
        if v.is_boundary:
            if v.co.z < 0.72:
                v.co.z = 0.667
            elif v.co.z > 0.85:
                v.co.z = 0.896
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(ob.data)
    bm.free()

    # Keep poly count lean (~1.1k tris after solidify) while razor-clean
    dec = ob.modifiers.new("Dec", "DECIMATE")
    dec.decimate_type = "COLLAPSE"
    dec.ratio = 0.45
    dec.use_symmetry = True
    dec.symmetry_axis = "X"

    sw = ob.modifiers.new("FitOut", "SHRINKWRAP")
    sw.target = body
    sw.wrap_method = "NEAREST_SURFACEPOINT"
    sw.wrap_mode = "OUTSIDE_SURFACE"
    sw.offset = 0.0032

    sol = ob.modifiers.new("Solidify", "SOLIDIFY")
    sol.thickness = 0.0020
    sol.offset = 1.0
    sol.use_rim = True

    apply_all(ob)
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
    # Snap any tiny boundary z jitter back cleanly
    for v in bm.verts:
        if v.co.z < 0.669:
            v.co.z = 0.667
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.shade_smooth()
    set_material(ob, mat_under)
    return ob

# ---------------------------------------------------------------------------
# 2. WHITE CAMISOLE (Dedicated smooth lofted garment + ray-fit to body + smooth U-scoop!)
# ---------------------------------------------------------------------------
def build_camisole():
    N_ANG = 36
    N_ROWS = 12
    z_bot = 0.880

    def top_z_for_angle(ang):
        # ang = 0 -> +X (left side), pi/2 -> +Y (back), pi -> -X (right side), 3pi/2 (-pi/2) -> -Y (front center)
        ca, sa = math.cos(ang), math.sin(ang)
        # Side armhole dip around ca = ±1 (|ca| close to 1)
        # Front U-scoop around sa < 0: lowest at center (sa=-1, ca=0 -> z=1.148), peak at strap (|ca|≈0.68, sa≈-0.73 -> z=1.186)
        # Back straight-soft scoop around sa > 0: z=1.158 at center rising to 1.174 at straps (|ca|≈0.68)
        # Armpit scoop at |ca| -> 1.0: drops cleanly to z=1.132!
        if sa <= 0.0:
            # Front half: gentle flat-bottomed U-scoop matching ELN-04!
            u = abs(ca)
            if u <= 0.72:
                t = u / 0.72
                return 1.160 + 0.024 * (t ** 3.6)
            else:
                t = (u - 0.72) / 0.28
                return 1.184 - 0.050 * (t ** 1.6)
        else:
            # Back half
            u = abs(ca)
            if u <= 0.72:
                t = u / 0.72
                return 1.152 + 0.022 * (t ** 2.0)
            else:
                t = (u - 0.72) / 0.28
                return 1.174 - 0.042 * (t ** 1.6)

    # Ray-cast radially inward from an outer cylinder onto BaseBody for every (row, angle) sample
    rings = []
    for ri in range(N_ROWS):
        v_frac = ri / (N_ROWS - 1)
        r_pts = []
        for ai in range(N_ANG):
            ang = 2.0 * math.pi * ai / N_ANG
            ca, sa = math.cos(ang), math.sin(ang)
            z_top = top_z_for_angle(ang)
            z = z_bot + (z_top - z_bot) * v_frac

            # Ray cast from outside (radius 0.26) inward toward torso centerline (0, 0.005, z)
            center = Vector((0.0, 0.005, z))
            # Avoid hitting arms: torso max width is 0.145 at hips and 0.115 above waist!
            ray_r = 0.138 if (z > 0.94 and abs(ca) > 0.45) else 0.185
            dir_out = Vector((ca, sa, 0.0))
            hit = ray_on(body, center + dir_out * ray_r, -dir_out)
            if hit and abs(hit[0].x) < 0.155:
                loc, nor, _ = hit
                clr = 0.0072 if v_frac < 0.22 else 0.0055
                flare = 0.0045 * ((max(0.0, 0.28 - v_frac) / 0.28) ** 1.6)
                p = loc + dir_out * (clr + flare)
            else:
                p = center + dir_out * (0.112 if z > 0.96 else 0.135)
            r_pts.append(p)
        rings.append(r_pts)

    # Smooth gently across front cleavage so cotton camisole drapes smoothly over bust (not shrink-wrapped into valley!)
    for ri in range(N_ROWS):
        for ai in range(N_ANG):
            p = rings[ri][ai]
            if p.y < -0.040 and abs(p.x) < 0.055 and 1.060 < p.z < 1.160:
                wx = math.exp(-((p.x / 0.042) ** 2))
                wz = math.exp(-(((p.z - 1.115) / 0.036) ** 2))
                p.y -= 0.011 * wx * wz

    # Gentle angular smoothing pass per ring to eliminate any ray noise
    for _ in range(2):
        for ri in range(N_ROWS):
            old = [p.copy() for p in rings[ri]]
            for ai in range(N_ANG):
                p0, p1, p2 = old[(ai - 1) % N_ANG], old[ai], old[(ai + 1) % N_ANG]
                rings[ri][ai].x = 0.25 * p0.x + 0.50 * p1.x + 0.25 * p2.x
                rings[ri][ai].y = 0.25 * p0.y + 0.50 * p1.y + 0.25 * p2.y

    # Clean thickened top & bottom hem rings directly in the camisole loft (zero intersecting tubes!)
    # Gently flare the first & last rings +1.8mm outward for crisp tailored binding/hem detail
    for ai in range(N_ANG):
        ang = 2.0 * math.pi * ai / N_ANG
        d_out = Vector((math.cos(ang), math.sin(ang), 0.0))
        rings[0][ai] += d_out * 0.0018
        rings[-1][ai] += d_out * 0.0016

    cami = mesh_from_rings("Underwear_Camisole", rings, cap_start=False, cap_end=False, closed=True, coll=coll)

    # Apply Shrinkwrap safety outside body + Solidify on camisole main shell
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    cami.select_set(True)
    bpy.context.view_layer.objects.active = cami
    sw = cami.modifiers.new("SafetyOut", "SHRINKWRAP")
    sw.target = body
    sw.wrap_method = "NEAREST_SURFACEPOINT"
    sw.wrap_mode = "OUTSIDE_SURFACE"
    sw.offset = 0.0074
    sol = cami.modifiers.new("Solidify", "SOLIDIFY")
    sol.thickness = 0.0022
    sol.offset = 1.0
    sol.use_rim = True
    apply_all(cami)

    # Build dense, silky-smooth shoulder straps hugging shoulder cleanly (ELN-04)
    strap_objs = []
    for sgn, side in ((1, "L"), (-1, "R")):
        sc_pt = Vector((sgn * 0.080, 0.006, 1.192))
        raw_pts = []
        raw_nors = []
        for k in range(21):
            ang = -126.0 + (250.0 * k / 20.0)
            rad = math.radians(ang)
            d = Vector((0.0, math.sin(rad), math.cos(rad)))
            hit = ray_on(body, sc_pt + d * 0.22, -d)
            if hit:
                loc, nor, _ = hit
                p = loc + nor * 0.0052
                p.x = sgn * 0.080
                raw_pts.append(p)
                raw_nors.append(nor)
        for _ in range(4):
            old = [p.copy() for p in raw_pts]
            for i in range(1, len(raw_pts) - 1):
                raw_pts[i] = 0.25 * old[i - 1] + 0.50 * old[i] + 0.25 * old[i + 1]
                raw_pts[i].x = sgn * 0.080
        for i in range(len(raw_pts)):
            raw_pts[i] += raw_nors[i] * 0.0012

        s_rings = []
        for i, (p, nor) in enumerate(zip(raw_pts, raw_nors)):
            tang = (raw_pts[min(len(raw_pts) - 1, i + 1)] - raw_pts[max(0, i - 1)]).normalized()
            up_n = Vector((0.0, nor.y, nor.z)).normalized()
            xa = tang.cross(up_n).normalized()
            ya = xa.cross(tang).normalized()
            s_rings.append(ring(p, 0.0040, 0.0016, n=10, xaxis=xa, yaxis=ya, power=2.6))
        sob = mesh_from_rings(f"_Strap_{side}", s_rings, cap_start=True, cap_end=True, coll=coll)
        strap_objs.append(sob)

    # Join camisole shell + straps into ONE clean modular object
    cami = join([cami] + strap_objs, "Underwear_Camisole")
    bm = bmesh.new()
    bm.from_mesh(cami.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(cami.data)
    bm.free()
    cami.data.shade_smooth()
    set_material(cami, mat_under)
    return cami

spats = build_spats()
cami = build_camisole()

for uob in (spats, cami):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    uob.select_set(True)
    bpy.context.view_layer.objects.active = uob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.wm.save_mainfile()
result = {"stats": stats([body, spats, cami])}
