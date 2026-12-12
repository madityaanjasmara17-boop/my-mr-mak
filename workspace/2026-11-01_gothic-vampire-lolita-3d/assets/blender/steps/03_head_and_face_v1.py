"""Phase 3: Porcelain-Smooth 3D Sculpted Anime Head (Head_Base), Detailed Ears, and 3D Facial Features.
Uses a C-infinity smooth analytical cranium/cheek profile (zero staircase ripples on the cheeks!)
combined with localized 3D midline facial sculpting (upturned anime nose bridge & tip, nostrils,
philtrum, Cupid's bow upper lip, recessed oral fissure, plump lower lip, chin groove, and V-jawline).
"""
import bpy, bmesh, math
from mathutils import Vector

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

head_coll = collection("HEAD")
for o in list(head_coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

# 1. C-Infinity Smooth Analytical Cranium & Jaw Envelope for Head_Base (z = 1.278..1.532 m)
# Zero piecewise-smoothstep staircase kinks -> 100% porcelain-smooth cheeks and jawline!
def analytical_head_slice(z):
    # Normalized height t in [0, 1] from chin tip (1.278) to crown apex (1.532)
    t = max(0.0, min(1.0, (z - 1.278) / (1.532 - 1.278)))
    # Smooth y_center progression from chin (-0.022) to cranium (+0.014)
    yc = -0.022 + 0.036 * (t ** 0.65)

    # Smooth anime jaw-to-cheek-to-cranium width rx(t) and depth ry(t)
    if t < 0.42:
        # Chin (t=0) -> Cheek/Temple fullness (t=0.42, z=1.385)
        u = t / 0.42
        # Smooth V-jaw curve into rounded anime cheek
        jaw_curve = max(0.0, math.sin(u * (math.pi / 2.0))) ** 0.78
        rx = 0.014 + (0.092 - 0.014) * jaw_curve
        ry = 0.036 + (0.088 - 0.036) * (max(0.0, math.sin(u * (math.pi / 2.0))) ** 0.72)
    else:
        # Temple/Forehead (t=0.42) -> Crown dome (t=1.0)
        u = (t - 0.42) / 0.58
        dome_curve = max(0.0, math.cos(u * (math.pi / 2.0))) ** 0.88
        rx = 0.018 + (0.092 - 0.018) * dome_curve
        ry = 0.020 + (0.088 - 0.020) * dome_curve

    # Smooth superellipse power (slightly softer at chin and crown, fuller at cheek)
    pw = 1.85 + 0.35 * math.sin(math.pi * min(1.0, t * 1.15))
    return yc, rx, ry, pw

N_z = 44
N_ang = 64
z_levels = [1.278 + (1.532 - 1.278) * (i / (N_z - 1)) for i in range(N_z)]

rings = []
for z in z_levels:
    yc, rx, ry, pw = analytical_head_slice(z)
    rings.append(ring((0.0, yc, z), rx, ry, n=N_ang, power=pw, front_flat=0.08))

head = mesh_from_rings("Head_Base", rings, cap_start=True, cap_end=True, coll=head_coll)

# Pre-smooth the base cranium once so the pole caps and cheeks are 100% silky
me = head.data
bm = bmesh.new()
bm.from_mesh(me)
for _ in range(2):
    bmesh.ops.smooth_laplacian_vert(bm, verts=bm.verts, lambda_factor=0.35,
                                    lambda_border=0.0, use_x=True, use_y=True,
                                    use_z=True, preserve_volume=True)
bm.to_mesh(me)
bm.free()

# 2. Localized 3D Facial Sculpting (Strictly windowed in X so cheeks remain 100% ripple-free!)
def cos_win(val, center, half_width):
    d = abs(val - center)
    if d >= half_width:
        return 0.0
    return max(0.0, 0.5 + 0.5 * math.cos(math.pi * d / half_width)) ** 1.5

for v in me.vertices:
    p = v.co.copy()
    x, y, z = p.x, p.y, p.z
    ax = abs(x)
    sx = 1.0 if x >= 0 else -1.0

    if y < -0.015:
        # --- A. 3D ANIME NOSE BRIDGE, UPTURNED TIP & COLUMELLA (strictly inside |x| < 0.018 m) ---
        wx_nose = cos_win(ax, 0.0, 0.016)
        if wx_nose > 0.0 and 1.321 <= z <= 1.366:
            if z >= 1.333:
                tz = max(0.0, min(1.0, (1.366 - z) / (1.366 - 1.333)))
                nose_dy = (max(0.0, math.sin(tz * (math.pi / 2.0))) ** 1.6) * 0.0165
            else:
                tz = max(0.0, min(1.0, (z - 1.321) / (1.333 - 1.321)))
                nose_dy = (max(0.0, math.sin(tz * (math.pi / 2.0))) ** 1.1) * 0.0165
            p.y -= nose_dy * wx_nose

        # Subtle nostril wings at x = ±0.007, z = 1.329
        w_ala = cos_win(ax, 0.007, 0.0055) * cos_win(z, 1.329, 0.0055)
        if w_ala > 0.0:
            p.y -= 0.0032 * w_ala

        # --- B. 3D LIPS, MOUTH GROOVE, PHILTRUM & CHIN (strictly inside |x| < 0.018 m!) ---
        wx_mouth = cos_win(ax, 0.0, 0.017)
        if wx_mouth > 0.0 and 1.280 <= z <= 1.326:
            # Upper lip protrusion at z = 1.315 m
            w_ulip = cos_win(z, 1.315, 0.0055)
            # Oral fissure (mouth line groove) at z = 1.3105 m
            w_fiss = cos_win(z, 1.3105, 0.0032)
            # Lower lip protrusion at z = 1.305 m
            w_llip = cos_win(z, 1.305, 0.0055)
            # Labiomental groove (chin indent) at z = 1.296 m
            w_ment = cos_win(z, 1.296, 0.0065)
            # Chin tip forward curve at z = 1.285 m
            w_chin = cos_win(z, 1.285, 0.0075)

            dy_mouth = (-0.0065 * w_ulip + 0.0055 * w_fiss - 0.0058 * w_llip
                        + 0.0038 * w_ment - 0.0045 * w_chin)
            p.y += dy_mouth * wx_mouth

        # --- C. GENTLE ORBITAL EYE SOCKET RECESSION & SOFT CHEEK CONTOUR ---
        w_eye = cos_win(ax, 0.043, 0.028) * cos_win(z, 1.353, 0.018)
        if w_eye > 0.0:
            p.y += 0.0045 * w_eye

        w_cheek = cos_win(ax, 0.046, 0.034) * cos_win(z, 1.324, 0.024)
        if w_cheek > 0.0:
            p.y -= 0.0045 * w_cheek
            p.x += sx * 0.0030 * w_cheek

    v.co = p

bm = bmesh.new()
bm.from_mesh(me)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(me)
bm.free()
me.shade_smooth()

subsurf(head, levels=2, render=2)

face_mat = bpy.data.materials.get("Mat_Face_Skin") or toon_material(
    "Mat_Face_Skin", base=(0.992, 0.902, 0.886), shadow=(0.90, 0.74, 0.76), steps=(0.38,)
)
set_material(head, face_mat)

# 2. Sculpted 3D Anime Ears (Ear_L, Ear_R)
skin_mat = bpy.data.materials.get("Mat_Skin") or face_mat
for side, s in (("L", 1.0), ("R", -1.0)):
    ear_pts = [
        (s * 0.079,  0.006, 1.328),
        (s * 0.089,  0.010, 1.340),
        (s * 0.091,  0.013, 1.354),
        (s * 0.083,  0.009, 1.366),
    ]
    ear_rads = [(0.005, 0.008), (0.007, 0.012), (0.008, 0.011), (0.004, 0.007)]
    ear = loft_path(f"Ear_{side}", ear_pts, ear_rads, n=16, up=(0, 1, 0), coll=head_coll)
    for v in ear.data.vertices:
        if v.co.y < 0.008 and 1.335 <= v.co.z <= 1.358 and abs(v.co.x) > 0.082:
            v.co.y += 0.0035
    subsurf(ear, levels=1, render=2)
    set_material(ear, skin_mat)

# Helper: Raycast facial mesh patch onto the newly sculpted 3D Head_Base surface
def make_face_patch(name, pts_xz, offset=0.0015, subdiv_v=8, solidify_t=0.0):
    top_c, bot_c = pts_xz
    M = len(top_c)
    rows = subdiv_v
    bm = bmesh.new()
    verts = []
    for r in range(rows):
        tv = r / (rows - 1)
        row_v = []
        for c in range(M):
            x = bot_c[c][0] * (1 - tv) + top_c[c][0] * tv
            z = bot_c[c][1] * (1 - tv) + top_c[c][1] * tv
            hit = ray_on(head, (x, -0.25, z), (0, 1, 0))
            if hit:
                loc, nor, _ = hit
                p = Vector((x, loc.y - offset, z))
            else:
                p = Vector((x, -0.072 - offset, z))
            row_v.append(bm.verts.new(p))
        verts.append(row_v)
    for r in range(rows - 1):
        for c in range(M - 1):
            bm.faces.new((verts[r][c], verts[r][c + 1], verts[r + 1][c + 1], verts[r + 1][c]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    uvl = bm.loops.layers.uv.new("UVMap")
    v_map = {verts[r][c]: (c / (M - 1), r / (rows - 1)) for r in range(rows) for c in range(M)}
    for f in bm.faces:
        for lp in f.loops:
            lp[uvl].uv = v_map[lp.vert]
    me_p = bpy.data.meshes.new(name)
    bm.to_mesh(me_p)
    bm.free()
    me_p.shade_smooth()
    ob = bpy.data.objects.new(name, me_p)
    head_coll.objects.link(ob)
    if solidify_t > 0:
        add_mod(ob, "SOLIDIFY", "Solidify", thickness=solidify_t, offset=-1.0)
    return ob

def sclera_pattern(N):
    u, v = N.uv()
    top_sh = N.inside(v, edge=0.72, soft=0.18)
    return N.mix(top_sh, (0.82, 0.75, 0.80, 1.0), (0.99, 0.98, 0.99, 1.0))

mat_sclera = toon_material("Mat_Eye_Sclera", base=(0.985, 0.975, 0.985), pattern=sclera_pattern, steps=(0.05,))

def crimson_iris_pattern(N):
    u, v = N.uv()
    dark_top = (0.18, 0.015, 0.045, 1.0)
    mid_red  = (0.78, 0.04, 0.14, 1.0)
    bright_bot = (1.00, 0.18, 0.28, 1.0)
    grad1 = N.mix(N.math("MULTIPLY", v, 1.35, clamp=True), bright_bot, mid_red)
    grad  = N.mix(N.inside(v, edge=0.55, soft=0.25), dark_top, grad1)
    d_outer = N.ellipse(u, v, 0.5, 0.54, 0.48, 0.48)
    rim = N.inside(d_outer, edge=0.86, soft=0.10)
    col = N.mix(rim, (0.12, 0.01, 0.03, 1.0), grad)
    d_pupil = N.ellipse(u, v, 0.5, 0.52, 0.17, 0.23)
    is_pupil = N.inside(d_pupil, edge=1.0, soft=0.07)
    col = N.mix(is_pupil, col, (0.08, 0.008, 0.02, 1.0))
    d_glow = N.ellipse(u, v, 0.5, 0.25, 0.28, 0.13)
    is_glow = N.inside(d_glow, edge=1.0, soft=0.12)
    col = N.mix(N.math("MULTIPLY", is_glow, 0.75), col, (1.0, 0.38, 0.44, 1.0))
    d_hi1 = N.ellipse(u, v, 0.30, 0.68, 0.13, 0.15)
    hi1 = N.inside(d_hi1, edge=1.0, soft=0.04)
    d_hi2 = N.ellipse(u, v, 0.70, 0.28, 0.065, 0.075)
    hi2 = N.inside(d_hi2, edge=1.0, soft=0.04)
    hi = N.math("MAXIMUM", hi1, hi2, clamp=True)
    return N.mix(hi, col, (1.0, 1.0, 1.0, 1.0))

mat_iris = toon_material("Mat_Eye_Iris_Crimson", base=(0.85, 0.08, 0.18),
                         pattern=crimson_iris_pattern, steps=(0.05,), emission=1.02)
mat_lash = toon_material("Mat_Eye_Lash", base=(0.09, 0.04, 0.06), shadow=(0.06, 0.02, 0.04), steps=(0.15,))
mat_red_liner = toon_material("Mat_Eye_RedLiner", base=(0.76, 0.08, 0.16), shadow=(0.55, 0.05, 0.10), steps=(0.15,))
mat_mouth = toon_material("Mat_Mouth", base=(0.68, 0.32, 0.36), shadow=(0.52, 0.22, 0.26), steps=(0.15,))

# 3. Build 3D Eyes, Irises, Extruded 3D Eyelashes, Red Eyeshadow Wing, Brows
for side, s in (("L", 1.0), ("R", -1.0)):
    M = 15
    top_lid, bot_lid = [], []
    for i in range(M):
        t = i / (M - 1)
        x = s * (0.020 + t * 0.048)
        z_top = 1.356 + 0.002 * t + math.sin(math.pi * t) * 0.0075
        z_bot = 1.348 - math.sin(math.pi * t) * 0.0085 + 0.001 * t
        top_lid.append((x, z_top))
        bot_lid.append((x, z_bot))

    scl = make_face_patch(f"Eye_Sclera_{side}", (top_lid, bot_lid), offset=0.0010, subdiv_v=8)
    for v in scl.data.vertices:
        dx_e = (abs(v.co.x) - 0.044) / 0.024
        dz_e = (v.co.z - 1.352) / 0.009
        dome_e = max(0.0, 1.0 - (dx_e * dx_e + dz_e * dz_e))
        v.co.y -= 0.0018 * dome_e
    set_material(scl, mat_sclera)

    top_iris, bot_iris = [], []
    for i in range(M):
        t = i / (M - 1)
        u = (t - 0.5) * 2.0 * 0.96
        x = s * (0.027 + t * 0.033)
        tl_t = (abs(x) - 0.020) / 0.048
        z_lid_top = 1.356 + 0.002 * tl_t + math.sin(math.pi * max(0.0, min(1.0, tl_t))) * 0.0075
        dz_bot = math.sqrt(max(0.0, 1.0 - u * u)) * 0.0155
        z_iris_bot = max(1.348 - math.sin(math.pi * max(0.0, min(1.0, tl_t))) * 0.0082, 1.355 - dz_bot)
        top_iris.append((x, z_lid_top))
        bot_iris.append((x, z_iris_bot))
    iris = make_face_patch(f"Eye_Iris_{side}", (top_iris, bot_iris), offset=0.0022, subdiv_v=9)
    for v in iris.data.vertices:
        dx_e = (abs(v.co.x) - 0.044) / 0.024
        dz_e = (v.co.z - 1.352) / 0.009
        dome_e = max(0.0, 1.0 - (dx_e * dx_e + dz_e * dz_e))
        v.co.y -= 0.0018 * dome_e
    set_material(iris, mat_iris)

    top_red, bot_red = [], []
    for i in range(7):
        t = i / 6.0
        x = s * (0.060 + t * 0.013)
        z_b = 1.356 - t * 0.003
        top_red.append((x, z_b + 0.0032 * (1.0 - 0.6 * t)))
        bot_red.append((x, z_b - 0.0018 * (1.0 - 0.6 * t)))
    rliner = make_face_patch(f"Eye_RedLiner_{side}", (top_red, bot_red), offset=0.0016, subdiv_v=3, solidify_t=0.0008)
    set_material(rliner, mat_red_liner)

    top_lash, bot_lash = [], []
    for i in range(M):
        t = i / (M - 1)
        x = s * (0.018 + t * 0.053)
        z_base = 1.355 + 0.002 * t + math.sin(math.pi * min(1.0, t * 0.95)) * 0.0078
        thick = 0.0028 + 0.0038 * math.sin(math.pi * t) + (0.0022 if t > 0.70 else 0.0)
        top_lash.append((x, z_base + thick))
        bot_lash.append((x, z_base - 0.0012))
    ulash = make_face_patch(f"Lash_Upper_{side}", (top_lash, bot_lash), offset=0.0026, subdiv_v=4, solidify_t=0.0022)
    set_material(ulash, mat_lash)

    top_ll, bot_ll = [], []
    for i in range(9):
        t = i / 8.0
        x = s * (0.026 + t * 0.036)
        arch = math.sin(math.pi * t) * 0.0082
        z_base = 1.348 - arch
        top_ll.append((x, z_base + 0.0010))
        bot_ll.append((x, z_base - 0.0012))
    llash = make_face_patch(f"Lash_Lower_{side}", (top_ll, bot_ll), offset=0.0022, subdiv_v=3, solidify_t=0.0010)
    set_material(llash, mat_lash)

    top_br, bot_br = [], []
    for i in range(9):
        t = i / 8.0
        x = s * (0.018 + t * 0.048)
        z_base = 1.372 + t * 0.008 + math.sin(math.pi * t) * 0.0025
        top_br.append((x, z_base + 0.0018 * (1.1 - 0.4 * t)))
        bot_br.append((x, z_base - 0.0010 * (1.1 - 0.4 * t)))
    brow = make_face_patch(f"Brow_{side}", (top_br, bot_br), offset=0.0020, subdiv_v=3, solidify_t=0.0012)
    set_material(brow, mat_lash)

# 4. Nose shadow accent & 3D Mouth line nestled inside the sculpted oral groove
nose_top = [(-0.0012, 1.334), (0.0, 1.335), (0.0012, 1.334)]
nose_bot = [(-0.0010, 1.330), (0.0, 1.329), (0.0010, 1.330)]
ndot = make_face_patch("Nose_Dot", (nose_top, nose_bot), offset=0.0008, subdiv_v=3)
set_material(ndot, mat_mouth)

top_m, bot_m = [], []
for i in range(11):
    t = i / 10.0
    x = (t - 0.5) * 0.018
    curve = -math.sin(math.pi * t) * 0.0012
    z_base = 1.3105 - curve
    top_m.append((x, z_base + 0.0009))
    bot_m.append((x, z_base - 0.0009))
mouth = make_face_patch("Mouth_Line", (top_m, bot_m), offset=0.0008, subdiv_v=3)
set_material(mouth, mat_mouth)

bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {"status": "Phase 3 Porcelain-Smooth 3D Sculpted Head & Face complete", "count": len(head_coll.objects)}
