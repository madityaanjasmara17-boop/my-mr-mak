# Fresh build 2026-11-12 - step 02: head, ears, eyes, lashes, brows, nose, mouth.
import bpy, math, os
from mathutils import Vector
REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-11-01_gothic-vampire-lolita-3d")
exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())

H = collection("HEAD")
for o in list(bpy.data.objects):
    if o.name.startswith(("Head_", "Ear_", "Eye_", "Lash_", "Brow_", "Nose_", "Mouth_")):
        bpy.data.objects.remove(o, do_unlink=True)

MatSkin = bpy.data.materials.get("Mat_Skin") or toon_material("Mat_Skin", (0.96, 0.845, 0.795))
MatWhite = toon_material("Mat_Eye_White", (0.97, 0.95, 0.95), shadow=(0.80, 0.78, 0.82))
MatIris = toon_material("Mat_Eye_Iris", (0.72, 0.045, 0.075), shadow=(0.45, 0.02, 0.05), emission=1.4)
MatPupil = toon_material("Mat_Eye_Pupil", (0.035, 0.010, 0.020), shadow=(0.02, 0.005, 0.01))
MatGlint = toon_material("Mat_Eye_Glint", (1.0, 0.97, 0.95), shadow=(1.0, 1.0, 1.0), emission=2.0)
MatLash = toon_material("Mat_Lash", (0.055, 0.025, 0.045), shadow=(0.03, 0.01, 0.02))
MatRedLine = toon_material("Mat_Eye_RedLiner", (0.62, 0.03, 0.06), shadow=(0.4, 0.02, 0.04))
MatMouth = toon_material("Mat_Mouth", (0.42, 0.09, 0.12), shadow=(0.25, 0.04, 0.07))

def sphere(name, loc, scale, mat, coll=H, seg=24, ring_count=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=ring_count,
                                         radius=1.0, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    link(ob, coll)
    set_material(ob, mat)
    bpy.ops.object.shade_smooth()
    return ob

# ------------------------------------------------------------------ skull
HEAD = [
    (1.272, 0.019, 0.021, 1.7, 0.02),
    (1.282, 0.038, 0.042, 1.8, 0.04),
    (1.294, 0.056, 0.056, 1.9, 0.06),
    (1.308, 0.067, 0.064, 1.95, 0.08),
    (1.322, 0.073, 0.070, 2.0, 0.10),
    (1.338, 0.077, 0.074, 2.0, 0.11),
    (1.354, 0.079, 0.076, 2.05, 0.12),
    (1.372, 0.080, 0.078, 2.05, 0.12),
    (1.392, 0.082, 0.080, 2.05, 0.10),
    (1.414, 0.082, 0.081, 2.05, 0.08),
    (1.438, 0.080, 0.079, 2.05, 0.06),
    (1.462, 0.075, 0.076, 2.0, 0.04),
    (1.484, 0.067, 0.070, 2.0, 0.02),
    (1.500, 0.056, 0.060, 2.0, 0.0),
    (1.513, 0.040, 0.045, 2.0, 0.0),
    (1.523, 0.021, 0.026, 2.0, 0.0),
]
rings = [ring((0, 0, z), rx, ry, 28, power=pw, front_flat=ff)
         for z, rx, ry, pw, ff in HEAD]
head = mesh_from_rings("Head_Base", rings, coll=H)
subsurf(head, 2, 2)
set_material(head, MatSkin)

for s, sx in (("L", 1), ("R", -1)):
    e = sphere(f"Ear_{s}", (sx * 0.079, 0.004, 1.360), (0.011, 0.020, 0.030), MatSkin)
    e.rotation_euler = (0, math.radians(8 * sx), 0)

# ------------------------------------------------------------------ eyes
EYE_Z = 1.359
for s, sx in (("L", 1), ("R", -1)):
    cx = sx * 0.042
    sphere(f"Eye_Sclera_{s}", (cx, -0.0570, EYE_Z), (0.0305, 0.0145, 0.0260), MatWhite)
    sphere(f"Eye_Iris_{s}", (cx, -0.0692, EYE_Z - 0.001), (0.0180, 0.0062, 0.0220), MatIris)
    sphere(f"Eye_Pupil_{s}", (cx, -0.0746, EYE_Z - 0.002), (0.0085, 0.0030, 0.0120), MatPupil)
    sphere(f"Eye_Glint_{s}", (cx - sx * 0.0075, -0.0763, EYE_Z + 0.0090),
           (0.0052, 0.0022, 0.0058), MatGlint)
    # upper lash: thick at the outer half, small wing at the outer corner
    lash_pts = [(cx - sx * 0.026, -0.0700, EYE_Z + 0.0150),
                (cx - sx * 0.013, -0.0735, EYE_Z + 0.0222),
                (cx + sx * 0.004, -0.0748, EYE_Z + 0.0245),
                (cx + sx * 0.020, -0.0725, EYE_Z + 0.0210),
                (cx + sx * 0.030, -0.0668, EYE_Z + 0.0170),
                (cx + sx * 0.038, -0.0605, EYE_Z + 0.0155)]
    lash = strand(f"Lash_Upper_{s}", lash_pts, 0.0080, 0.0038,
                  taper=(0.55, 1.0), coll=H)
    lash
    to_mesh(lash)
    set_material(lash, MatLash)
    # lower lash
    low_pts = [(cx - sx * 0.020, -0.0680, EYE_Z - 0.0205),
               (cx, -0.0712, EYE_Z - 0.0232),
               (cx + sx * 0.022, -0.0670, EYE_Z - 0.0210)]
    low = strand(f"Lash_Lower_{s}", low_pts, 0.0036, 0.0022, taper=(0.7, 0.3), coll=H)
    low
    to_mesh(low)
    set_material(low, MatRedLine)
    # brow
    brow_pts = [(cx - sx * 0.026, -0.0710, EYE_Z + 0.0360),
                (cx, -0.0740, EYE_Z + 0.0402),
                (cx + sx * 0.026, -0.0695, EYE_Z + 0.0380)]
    brow = strand(f"Brow_{s}", brow_pts, 0.0048, 0.0022, taper=(0.8, 0.45), coll=H)
    brow
    to_mesh(brow)
    set_material(brow, MatLash)

# nose and mouth
n = sphere("Nose_Tip", (0, -0.0800, 1.3330), (0.0045, 0.0055, 0.0070), MatSkin)
mouth_pts = [(-0.0085, -0.0745, 1.3120), (0, -0.0756, 1.3112), (0.0085, -0.0745, 1.3120)]
m = strand("Mouth_Line", mouth_pts, 0.0038, 0.0020, taper=(0.4, 0.4), coll=H)
m
to_mesh(m)
set_material(m, MatMouth)

hf = bpy.data.objects["Head_Base"]
hf["part"] = "head"
result = {"head_verts": len(hf.data.vertices), "objects": sorted(o.name for o in H.objects)}
