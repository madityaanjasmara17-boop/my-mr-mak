# Fresh build 2026-11-12 - step 01 v2: base body from explicit lofted rings.
import bpy, math, os
from mathutils import Vector
REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-11-01_gothic-vampire-lolita-3d")
exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())

B = collection("BODY")

def clear(prefix):
    for o in list(bpy.data.objects):
        if o.name.startswith(prefix):
            bpy.data.objects.remove(o, do_unlink=True)

clear("Body")
clear("Arm_"); clear("Hand_"); clear("Leg_"); clear("Foot_")

# ---------------------------------------------------------------- torso + neck
torso_rings = []
# (z, rx, ry, front_flat)
TORSO = [
    (0.855, 0.088, 0.066, 0.10),
    (0.885, 0.103, 0.075, 0.10),
    (0.920, 0.104, 0.074, 0.10),
    (0.965, 0.091, 0.062, 0.12),
    (1.000, 0.080, 0.056, 0.14),
    (1.040, 0.086, 0.058, 0.14),
    (1.075, 0.096, 0.063, 0.16),
    (1.105, 0.103, 0.069, 0.18),
    (1.135, 0.101, 0.067, 0.18),
    (1.165, 0.094, 0.061, 0.16),
    (1.190, 0.086, 0.056, 0.14),
    (1.215, 0.072, 0.050, 0.12),
    (1.240, 0.048, 0.044, 0.06),
    (1.262, 0.036, 0.035, 0.02),
    (1.285, 0.033, 0.033, 0.0),
    (1.305, 0.033, 0.033, 0.0),
]
for z, rx, ry, ff in TORSO:
    torso_rings.append(ring((0, 0, z), rx, ry, 24, power=2.05, front_flat=ff))
torso = mesh_from_rings("Body_Torso", torso_rings, cap_start=True, cap_end=True, coll=B)

# bust and glutes: gaussian pushes on the ring mesh
def push(ob, center, radius, offset):
    c = Vector(center); off = Vector(offset)
    for v in ob.data.vertices:
        w = math.exp(-(((v.co - c).length / radius) ** 2))
        if w > 0.001:
            v.co += off * w

push(torso, (0.046, -0.070, 1.098), 0.048, (0.004, -0.020, 0))
push(torso, (-0.046, -0.070, 1.098), 0.048, (-0.004, -0.020, 0))
push(torso, (0.040, 0.070, 0.900), 0.052, (0.002, 0.018, 0))
push(torso, (-0.040, 0.070, 0.900), 0.052, (-0.002, 0.018, 0))

# ------------------------------------------------------------------ arms
def arm(side, sx):
    pts = [(sx * 0.070, 0, 1.168), (sx * 0.105, 0, 1.166), (sx * 0.131, 0, 1.164),
           (sx * 0.170, 0, 1.162), (sx * 0.230, 0, 1.159), (sx * 0.300, 0, 1.157),
           (sx * 0.360, 0, 1.156), (sx * 0.430, 0, 1.155), (sx * 0.500, 0, 1.154),
           (sx * 0.560, 0, 1.153), (sx * 0.600, 0, 1.152)]
    radii = [(0.050, 0.049), (0.049, 0.048), (0.047, 0.046), (0.044, 0.043),
             (0.040, 0.039), (0.036, 0.035), (0.034, 0.033), (0.031, 0.030),
             (0.028, 0.027), (0.025, 0.024), (0.023, 0.021)]
    return loft_path(f"Arm_{side}", pts, radii, n=20, up=(0, 0, 1), coll=B)

# ------------------------------------------------------------------ hands
def hand(side, sx):
    # palm faces the viewer (-Y), fingers fan in Z like the reference sheet
    rings = []
    PALM = [(0.600, 0.030, 0.013), (0.618, 0.034, 0.014),
            (0.640, 0.039, 0.014), (0.662, 0.041, 0.013),
            (0.680, 0.040, 0.012), (0.690, 0.037, 0.011)]
    for x, rw, rt in PALM:
        rings.append(ring((sx * x, 0, 1.150), rw, rt, 16,
                          xaxis=(0, 0, 1), yaxis=(0, 1, 0), power=2.2))
    palm = mesh_from_rings(f"Hand_{side}", rings, coll=B)
    parts = [palm]
    fingers = [(-0.026, 0.752, 0.0068), (-0.009, 0.770, 0.0072),
               (0.009, 0.760, 0.0066), (0.026, 0.734, 0.0058)]
    for i, (fz, tipx, fr) in enumerate(fingers):
        z = 1.150 + fz
        p = [(sx * 0.684, 0, z), (sx * (0.684 + (tipx - 0.684) * 0.45), 0, z),
             (sx * tipx, 0, z - 0.001)]
        parts.append(loft_path(f"Finger_{side}_{i}", p, [(fr, fr * 0.85)] * 3, n=8,
                               up=(0, 1, 0), coll=B))
    p = [(sx * 0.636, 0, 1.126), (sx * 0.654, 0, 1.110),
         (sx * 0.666, 0, 1.098), (sx * 0.674, 0, 1.090)]
    parts.append(loft_path(f"Thumb_{side}", p, [(0.011, 0.010), (0.0095, 0.009),
                                                (0.008, 0.0075), (0.0065, 0.006)],
                           n=8, up=(0, 1, 0), coll=B))
    return join(parts, f"Hand_{side}")

# ------------------------------------------------------------------ legs
def leg(side, sx):
    pts = [(sx * 0.072, 0.000, 0.905), (sx * 0.076, 0.000, 0.840),
           (sx * 0.078, 0.000, 0.760), (sx * 0.078, 0.000, 0.660),
           (sx * 0.077, 0.000, 0.580), (sx * 0.077, 0.000, 0.500),
           (sx * 0.080, 0.002, 0.440), (sx * 0.083, 0.004, 0.380),
           (sx * 0.086, 0.003, 0.300), (sx * 0.089, 0.000, 0.230),
           (sx * 0.092, 0.000, 0.160), (sx * 0.092, 0.000, 0.090),
           (sx * 0.092, 0.000, 0.050)]
    radii = [(0.066, 0.064), (0.062, 0.061), (0.057, 0.057), (0.051, 0.052),
             (0.047, 0.048), (0.043, 0.044), (0.043, 0.044), (0.044, 0.045),
             (0.037, 0.038), (0.030, 0.031), (0.026, 0.027), (0.025, 0.026),
             (0.027, 0.028)]
    return loft_path(f"Leg_{side}", pts, radii, n=20, up=(0, 1, 0), coll=B)

def foot(side, sx):
    rings = []
    FOOT = [(0.075, 0.030, 0.030, 0.045), (0.030, 0.034, 0.033, 0.030),
            (-0.020, 0.036, 0.030, 0.028), (-0.070, 0.038, 0.024, 0.026),
            (-0.110, 0.034, 0.017, 0.024), (-0.135, 0.028, 0.012, 0.022)]
    for y, rx, rz, zc in FOOT:
        rings.append(ring((sx * 0.092, y, zc), rx, rz, 16,
                          xaxis=(1, 0, 0), yaxis=(0, 0, 1), power=2.4))
    return mesh_from_rings(f"Foot_{side}", rings, coll=B)

parts = [torso, arm("L", 1), arm("R", -1), leg("L", 1), leg("R", -1),
         hand("L", 1), hand("R", -1), foot("L", 1), foot("R", -1)]
body = join(parts, "Body_Base")
subsurf(body, 1, 1)
body.data.materials.clear()
body.data.materials.append(toon_material("Mat_Skin", (0.96, 0.845, 0.795),
                                         shadow=(0.84, 0.73, 0.73)))
body["part"] = "base_body"
result = {"body": body.name, "verts": len(body.data.vertices),
          "tris": stats([body])["Body_Base"]["tris"],
          "dims": stats([body])["Body_Base"]["dims"]}
