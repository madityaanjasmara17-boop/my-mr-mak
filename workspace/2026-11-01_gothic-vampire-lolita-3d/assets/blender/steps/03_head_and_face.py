"""Phase 3 (v2): Head_Base as a signed-distance field plus face parts set into it.

v1 (03_head_and_face_v1.py) lofted an egg that narrowed to a point at the crown,
pressed the eyes on as flat patches lying on the skin and had a 2 mm mouth
strip that could not be seen. The user asked for a round head, eyes that are
not stickers and a visible mouth.

v2:
- Head_Base: Hermite profile (sdfkit.profile) with a round cranium that stays
  inside the existing hair scalp and behind the bangs, V jaw, soft cheeks, a
  small anime nose, lips, and two carvings: each eye opening is recessed 2.2 mm
  into the face (the lids are the head itself), the mouth is a 1.6 mm groove.
- Eye_Sclera / Eye_Iris sit on the recessed floor; Lash_Upper / Lash_Lower are
  bands projected from the lid rim so they overhang the opening; brows, red
  liner wing, nostril shadow and Mouth_Line (inside the groove) as before.
- Ears are kept from v1 (same positions).
Materials are reused by name (07_materials.py owns their final look).
"""
import bpy, bmesh, math, time
from mathutils import Vector

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())
exec(open(f"{CARD}/assets/blender/steps/sdfkit.py").read())

VS = 0.0007
head_coll = collection("HEAD")

# ---------------------------------------------------------------- head shape
# (z, xc, yc, rx, ry_front, ry_back, power)
HEAD = [
    (1.276, 0.0, -0.046, 0.008, 0.012, 0.008, 2.0),   # chin tip
    (1.284, 0.0, -0.040, 0.018, 0.022, 0.012, 2.0),
    (1.296, 0.0, -0.032, 0.030, 0.036, 0.018, 2.05),
    (1.310, 0.0, -0.023, 0.044, 0.048, 0.028, 2.15),  # jaw line rising to the ear
    (1.325, 0.0, -0.014, 0.060, 0.058, 0.044, 2.25),
    (1.342, 0.0, -0.006, 0.075, 0.066, 0.064, 2.45),  # cheek
    (1.362, 0.0, 0.001, 0.085, 0.072, 0.084, 2.55),   # eye level
    (1.385, 0.0, 0.006, 0.092, 0.077, 0.094, 2.4),    # temple
    (1.410, 0.0, 0.008, 0.095, 0.079, 0.097, 2.3),
    (1.440, 0.0, 0.009, 0.095, 0.080, 0.094, 2.2),    # forehead / occiput
    (1.468, 0.0, 0.010, 0.089, 0.075, 0.088, 2.1),
    (1.493, 0.0, 0.011, 0.077, 0.066, 0.076, 2.05),
    (1.510, 0.0, 0.012, 0.060, 0.052, 0.060, 2.0),
    (1.521, 0.0, 0.012, 0.036, 0.032, 0.038, 2.0),
    (1.526, 0.0, 0.012, 0.012, 0.011, 0.013, 2.0),    # crown
]
EYE_X0, EYE_X1 = 0.019, 0.067

def eye_top(x):
    t = min(1.0, max(0.0, (x - EYE_X0) / (EYE_X1 - EYE_X0)))
    return 1.350 + 0.006 * t + 0.0115 * math.sin(math.pi * t) ** 0.75

def eye_bot(x):
    t = min(1.0, max(0.0, (x - EYE_X0) / (EYE_X1 - EYE_X0)))
    return 1.348 + 0.005 * t - 0.0095 * math.sin(math.pi * t) ** 0.9

MOUTH_HALF = 0.0085
def mouth_z(x):
    return 1.3095 - 0.0006 * (x / MOUTH_HALF) ** 2

def head_sdf(X, Y, Z, lo, hi):
    d = profile(Z, X, Y, HEAD, cap=0.018)
    d = smin(d, ellipsoid(X, Y, Z, (0.040, -0.036, 1.335), (0.024, 0.024, 0.018)), 0.015)          # cheeks
    d = smin(d, capsule(X, Y, Z, (0.0, -0.0715, 1.357), (0.0, -0.0782, 1.3368), 0.0016, 0.0030), 0.007)  # nose
    d = smax(d, -ellipsoid(X, Y, Z, (0.0045, -0.0805, 1.3318), (0.0018, 0.0020, 0.0012)), 0.0012)  # nostrils
    d = smin(d, ellipsoid(X, Y, Z, (0.0, -0.0680, 1.3128), (0.0100, 0.0030, 0.0028)), 0.003)      # upper lip
    d = smin(d, ellipsoid(X, Y, Z, (0.0, -0.0668, 1.3055), (0.0080, 0.0035, 0.0030)), 0.003)      # lower lip
    shell = d
    # eye openings, 2.2 mm deep, following the face curve
    t = np.clip((X - EYE_X0) / (EYE_X1 - EYE_X0), 0.0, 1.0)
    s = np.clip(np.sin(np.pi * t), 0.0, 1.0)
    ztop = 1.350 + 0.006 * t + 0.0115 * s ** 0.75
    zbot = 1.348 + 0.005 * t - 0.0095 * s ** 0.9
    almond = np.maximum(np.maximum(Z - ztop, zbot - Z), np.maximum(EYE_X0 - X, X - EYE_X1))
    front = Y < -0.03
    eye_cut = np.where(front, np.maximum(almond, -(shell + 0.0022)), 1.0)
    d = smax(d, -eye_cut, 0.0010)
    # mouth groove
    dx = np.maximum(X - MOUTH_HALF, 0.0)
    dz = Z - (1.3095 - 0.0006 * (np.minimum(X, MOUTH_HALF) / MOUTH_HALF) ** 2)
    slot = np.sqrt(dx * dx + dz * dz) - 0.0007
    mouth_cut = np.where(Y < -0.05, np.maximum(slot, -(shell + 0.0016)), 1.0)
    return smax(d, -mouth_cut, 0.0006)

t0 = time.time()
me = build_sdf_mesh("Head_Base", head_sdf, [(-0.10, 0.10, -0.095, 0.115, 1.268, 1.548)], VS,
                    ratio=0.15, chunk=32, mid_soft=0.0015, smooth=3)
head = put_mesh("Head_Base", me, head_coll)
for m in [m for m in head.modifiers if m.type == "SUBSURF"]:
    head.modifiers.remove(m)
old_outline = head.modifiers.get("Outline")
face_mat = bpy.data.materials.get("Mat_Face_Skin") or toon_material(
    "Mat_Face_Skin", base=(0.992, 0.902, 0.886), shadow=(0.90, 0.74, 0.76), steps=(0.38,))
set_material(head, face_mat)
if old_outline or not any(m.type == "SOLIDIFY" for m in head.modifiers):
    add_outline(head, thickness=old_outline.thickness if old_outline else 0.0012)
t_head = time.time() - t0

# ---------------------------------------------------------------- ears (kept from v1)
skin_mat = bpy.data.materials.get("Mat_Skin") or face_mat
for side, s in (("L", 1.0), ("R", -1.0)):
    if bpy.data.objects.get(f"Ear_{side}"):
        continue
    ear_pts = [(s * 0.079, 0.006, 1.328), (s * 0.089, 0.010, 1.340), (s * 0.091, 0.013, 1.354), (s * 0.083, 0.009, 1.366)]
    ear_rads = [(0.005, 0.008), (0.007, 0.012), (0.008, 0.011), (0.004, 0.007)]
    ear = loft_path(f"Ear_{side}", ear_pts, ear_rads, n=16, up=(0, 1, 0), coll=head_coll)
    subsurf(ear, levels=1, render=2)
    set_material(ear, skin_mat)

# ---------------------------------------------------------------- face parts
FACE_PARTS = ("Eye_Sclera_", "Eye_Iris_", "Eye_RedLiner_", "Lash_Upper_", "Lash_Lower_", "Brow_")
for o in list(head_coll.objects):
    if o.name.startswith(FACE_PARTS) or o.name in ("Nose_Dot", "Mouth_Line"):
        me_o = o.data
        bpy.data.objects.remove(o, do_unlink=True)
        if me_o.users == 0:
            bpy.data.meshes.remove(me_o)

def make_face_patch(name, top_c, bot_c, offset, rows=8, solidify_t=0.0, ray_z=None):
    """Grid between two curves (lists of (x, z)), placed on Head_Base by rays from the front.
    ray_z(x, z) -> z to cast at (lashes take their depth from the lid, not the recessed eye)."""
    M = len(top_c)
    bm = bmesh.new()
    grid = []
    for r in range(rows):
        tv = r / (rows - 1)
        row = []
        for c in range(M):
            x = bot_c[c][0] * (1 - tv) + top_c[c][0] * tv
            z = bot_c[c][1] * (1 - tv) + top_c[c][1] * tv
            zr = ray_z(x, z) if ray_z else z
            hit = ray_on(head, (x, -0.25, zr), (0, 1, 0))
            y = (hit[0].y if hit else -0.07) - offset
            row.append(bm.verts.new((x, y, z)))
        grid.append(row)
    for r in range(rows - 1):
        for c in range(M - 1):
            bm.faces.new((grid[r][c], grid[r][c + 1], grid[r + 1][c + 1], grid[r + 1][c]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    uvl = bm.loops.layers.uv.new("UVMap")
    uv = {grid[r][c]: (c / (M - 1), r / (rows - 1)) for r in range(rows) for c in range(M)}
    for f in bm.faces:
        if f.normal.y > 0:          # face the camera (-Y)
            f.normal_flip()
        for lp in f.loops:
            lp[uvl].uv = uv[lp.vert]
    pm = bpy.data.meshes.new(name)
    bm.to_mesh(pm)
    bm.free()
    pm.shade_smooth()
    ob = bpy.data.objects.new(name, pm)
    head_coll.objects.link(ob)
    if solidify_t > 0:
        add_mod(ob, "SOLIDIFY", "Solidify", thickness=solidify_t, offset=-1.0)
    return ob

def mat(name, **kw):
    return bpy.data.materials.get(name) or toon_material(name, **kw)

mat_sclera = mat("Mat_Eye_Sclera", base=(0.985, 0.975, 0.985), steps=(0.05,))
mat_iris = mat("Mat_Eye_Iris_Crimson", base=(0.85, 0.08, 0.18), steps=(0.05,))
mat_lash = mat("Mat_Eye_Lash", base=(0.09, 0.04, 0.06), shadow=(0.06, 0.02, 0.04), steps=(0.15,))
mat_liner = mat("Mat_Eye_RedLiner", base=(0.76, 0.08, 0.16), shadow=(0.55, 0.05, 0.10), steps=(0.15,))
mat_mouth = mat("Mat_Mouth", base=(0.68, 0.32, 0.36), shadow=(0.52, 0.22, 0.26), steps=(0.15,))

outline = head.modifiers.get("Outline")
if outline:
    outline.show_viewport = False   # ray_on hits the evaluated mesh: aim at the skin, not the outline hull
    bpy.context.view_layer.update()

M = 17
for side, s in (("L", 1.0), ("R", -1.0)):
    xs = [EYE_X0 + 0.0004 + (EYE_X1 - EYE_X0 - 0.0008) * i / (M - 1) for i in range(M)]
    # sclera: fills the opening, 0.4 mm above the recessed floor (tucked 0.4 mm under the lids)
    top = [(s * x, eye_top(x) + 0.0004) for x in xs]
    bot = [(s * x, eye_bot(x) - 0.0004) for x in xs]
    set_material(make_face_patch(f"Eye_Sclera_{side}", top, bot, offset=0.0004, rows=9), mat_sclera)
    # iris: ellipse (centre x 0.044, z 1.3515) clipped by the lids, 0.35 mm in front of the sclera
    ic, iz, irx, irz = 0.0440, 1.3515, 0.0118, 0.0148
    ixs = [ic - irx + 2 * irx * i / (M - 1) for i in range(M)]
    itop, ibot = [], []
    for x in ixs:
        h = irz * math.sqrt(max(0.0, 1.0 - ((x - ic) / irx) ** 2))
        itop.append((s * x, min(iz + h, eye_top(x) + 0.0003)))
        ibot.append((s * x, max(iz - h, eye_bot(x) - 0.0002)))
    set_material(make_face_patch(f"Eye_Iris_{side}", itop, ibot, offset=0.00075, rows=11), mat_iris)
    # upper lash band: from 0.8 mm inside the opening up over the lid, thick at the outer corner
    lxs = [EYE_X0 - 0.002 + (EYE_X1 + 0.004 - EYE_X0) * i / (M - 1) for i in range(M)]
    ltop, lbot = [], []
    for x in lxs:
        t = min(1.0, max(0.0, (x - EYE_X0) / (EYE_X1 - EYE_X0)))
        thick = 0.0018 + 0.0022 * math.sin(math.pi * t) + 0.0016 * max(0.0, t - 0.65) / 0.35
        base = eye_top(min(x, EYE_X1))
        ltop.append((s * x, base + thick))
        lbot.append((s * x, base - 0.0008))
    lash = make_face_patch(f"Lash_Upper_{side}", ltop, lbot, offset=0.0009, rows=4, solidify_t=0.0016,
                           ray_z=lambda x, z, s=s: max(z, eye_top(min(abs(x), EYE_X1)) + 0.0016))
    set_material(lash, mat_lash)
    # lower lash: thin line along the lower lid, outer two thirds
    bxs = [0.030 + (EYE_X1 - 0.001 - 0.030) * i / 10 for i in range(11)]
    set_material(make_face_patch(f"Lash_Lower_{side}", [(s * x, eye_bot(x) + 0.0002) for x in bxs],
                                 [(s * x, eye_bot(x) - 0.0010) for x in bxs], offset=0.0006, rows=3,
                                 solidify_t=0.0008, ray_z=lambda x, z: min(z, eye_bot(abs(x)) - 0.0012)), mat_lash)
    # red wing at the outer corner
    wxs = [0.061 + 0.014 * i / 6 for i in range(7)]
    wtop = [(s * x, eye_top(min(x, EYE_X1)) + 0.0010 - 0.0002 * i) for i, x in enumerate(wxs)]
    wbot = [(s * x, eye_top(min(x, EYE_X1)) - 0.0018 + 0.0002 * i) for i, x in enumerate(wxs)]
    set_material(make_face_patch(f"Eye_RedLiner_{side}", wtop, wbot, offset=0.0012, rows=3, solidify_t=0.0006,
                                 ray_z=lambda x, z: max(z, eye_top(min(abs(x), EYE_X1)) + 0.0016)), mat_liner)
    # brows: thin, slightly arched, above the eye
    bx = [0.020 + 0.046 * i / 8 for i in range(9)]
    btop, bbot = [], []
    for i, x in enumerate(bx):
        t = i / 8
        zb = 1.381 + 0.007 * t + 0.0025 * math.sin(math.pi * t)
        btop.append((s * x, zb + 0.0016 * (1.1 - 0.5 * t)))
        bbot.append((s * x, zb - 0.0009 * (1.1 - 0.5 * t)))
    set_material(make_face_patch(f"Brow_{side}", btop, bbot, offset=0.0010, rows=3, solidify_t=0.0010), mat_lash)

# nostril shadow under the nose tip and the mouth line inside its groove
nd = make_face_patch("Nose_Dot", [(-0.0018, 1.3322), (0.0, 1.3320), (0.0018, 1.3322)],
                     [(-0.0014, 1.3314), (0.0, 1.3312), (0.0014, 1.3314)], offset=0.0003, rows=3)
set_material(nd, mat_mouth)
mxs = [-MOUTH_HALF + 0.0004 + (2 * MOUTH_HALF - 0.0008) * i / 14 for i in range(15)]
ml = make_face_patch("Mouth_Line", [(x, mouth_z(x) + 0.0006) for x in mxs], [(x, mouth_z(x) - 0.0006) for x in mxs],
                     offset=0.0003, rows=3)
set_material(ml, mat_mouth)
if outline:
    outline.show_viewport = True

# keep the face parts with the rig if it exists
rig = bpy.data.objects.get("GothicLolita_Rig")
if rig:
    for o in head_coll.objects:
        if o.parent is None and o.type == "MESH":
            o.parent = rig
            o.matrix_parent_inverse = rig.matrix_world.inverted()

if not globals().get("NO_SAVE", False):
    bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {"status": "Phase 3 v2 head", "head_s": round(t_head, 1), "head_verts": len(head.data.vertices),
          "head_faces": len(head.data.polygons), "objects": len(head_coll.objects)}
