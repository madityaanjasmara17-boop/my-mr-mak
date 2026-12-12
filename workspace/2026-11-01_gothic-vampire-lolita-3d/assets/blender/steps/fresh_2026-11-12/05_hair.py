# Fresh build 2026-11-12 - step 05 v2: fuller hair with clamped curve handles.
import bpy, math, os
from mathutils import Vector
REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-11-01_gothic-vampire-lolita-3d")
exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())

HA = collection("HAIR")
for o in list(bpy.data.objects):
    if o.name.startswith("Hair_"):
        bpy.data.objects.remove(o, do_unlink=True)

MatHair = toon_material("Mat_Hair_Black", (0.038, 0.020, 0.036), shadow=(0.22, 0.12, 0.22))
MatHairRed = toon_material("Mat_Hair_Red", (0.52, 0.020, 0.045), shadow=(0.30, 0.010, 0.028))

def strand_mesh(name, pts, width, thick, taper=(1.0, 0.05), mat=MatHair):
    ob = strand(name, pts, width, thick, taper=taper, coll=HA)
    bps = ob.data.splines[0].bezier_points
    n = len(bps)
    for i, bp in enumerate(bps):
        prev = bps[i - 1].co if i > 0 else bp.co
        nxt = bps[i + 1].co if i < n - 1 else bp.co
        t = nxt - prev
        if t.length < 1e-6:
            t = Vector((0, 0, 1))
        t.normalize()
        bp.handle_left_type = bp.handle_right_type = "FREE"
        dl = (bp.co - prev).length / 3.0 if i > 0 else t.length
        dr = (nxt - bp.co).length / 3.0 if i < n - 1 else t.length
        bp.handle_left = bp.co - t * dl
        bp.handle_right = bp.co + t * dr
    to_mesh(ob)
    set_material(ob, mat)
    return ob

# ------------------------------------------------------------------ scalp
SCALP = [(1.428, 0.084, 0.084), (1.455, 0.082, 0.082), (1.478, 0.075, 0.077),
         (1.497, 0.064, 0.067), (1.511, 0.048, 0.052), (1.522, 0.027, 0.031)]
rings = [ring((0, 0.002, z), rx, ry, 32, power=2.0) for z, rx, ry in SCALP]
scalp = mesh_from_rings("Hair_Scalp", rings, cap_start=False, cap_end=True, coll=HA)
add_mod(scalp, "SOLIDIFY", "Solidify", thickness=0.004, offset=0.0)
set_material(scalp, MatHair)

# ------------------------------------------------------------------ back mass
back = []
for k in range(9):
    f = (k / 8.0 - 0.5) * 2.0
    x = f * 0.095
    p = [(x * 0.55, 0.045, 1.488), (x * 0.95, 0.085, 1.390),
         (x * 1.12, 0.100, 1.230), (x * 1.16, 0.098, 1.060),
         (x * 1.10, 0.088, 0.930), (x * 1.00, 0.080, 0.866)]
    back.append(strand_mesh(f"Hair_Back_{k}", p, 0.048, 0.028, taper=(0.85, 0.10)))
join(back, "Hair_Back")

reds = []
for k in range(3):
    x = (k - 1) * 0.055
    p = [(x * 0.6, 0.060, 1.440), (x, 0.105, 1.300), (x * 1.1, 0.100, 1.120),
         (x * 1.05, 0.090, 0.940)]
    reds.append(strand_mesh(f"Hair_Back_Red_{k}", p, 0.027, 0.016,
                            taper=(0.8, 0.08), mat=MatHairRed))
join(reds, "Hair_Back_Red")

# ------------------------------------------------------------------ bangs
bang_objs = []
for k in range(13):
    t = k / 12.0
    x0 = (t - 0.5) * 0.150
    tip_z = 1.392 - 0.040 * abs(t - 0.5) * 2.0 - 0.006 * (k % 2)
    p = [(x0 * 0.20, -0.024, 1.507), (x0 * 0.80, -0.066, 1.470),
         (x0 * 1.02, -0.080, 1.430), (x0 * 1.06, -0.082, tip_z)]
    bang_objs.append(strand_mesh(f"Hair_Bang_{k}", p, 0.030, 0.020,
                                 taper=(0.9, 0.10)))
join(bang_objs, "Hair_Bangs")

# ------------------------------------------------------------------ side locks
def side_lock(side, sx, red=False):
    p = [(sx * 0.072, -0.018, 1.458), (sx * 0.094, -0.058, 1.395),
         (sx * 0.100, -0.068, 1.285), (sx * 0.096, -0.056, 1.160),
         (sx * 0.086, -0.036, 1.070)]
    return strand_mesh(f"Hair_SideLock_{'Red' if red else 'Outer'}_{side}", p,
                       0.024 if not red else 0.016, 0.014, taper=(0.85, 0.08),
                       mat=MatHairRed if red else MatHair)

for s, sx in (("L", 1), ("R", -1)):
    side_lock(s, sx, False)
    side_lock(s, sx, True)

# ------------------------------------------------------------------ twintails
def twintail(side, sx):
    black = []
    for k in range(12):
        a = 2 * math.pi * k / 12
        ox, oy = math.cos(a), math.sin(a)
        p = [(sx * (0.126 + 0.008 * ox), 0.010 + 0.008 * oy, 1.474),
             (sx * (0.172 + 0.018 * ox), 0.016 + 0.014 * oy, 1.442),
             (sx * (0.212 + 0.030 * ox), 0.022 + 0.020 * oy, 1.330),
             (sx * (0.228 + 0.032 * ox), 0.016 + 0.022 * oy, 1.160),
             (sx * (0.220 + 0.036 * ox), 0.000 + 0.022 * oy, 0.975),
             (sx * (0.205 + 0.044 * ox), -0.020 + 0.020 * oy, 0.850),
             (sx * (0.195 + 0.050 * ox), -0.036 + 0.018 * oy, 0.780)]
        black.append(strand_mesh(f"Hair_Twintail_{side}_{k}", p,
                                 0.040, 0.028, taper=(0.78, 0.05)))
    join(black, f"Hair_Twintail_{side}")
    reds = []
    for k in range(6):
        a = 2 * math.pi * k / 6 + 0.4
        ox, oy = math.cos(a), math.sin(a)
        p = [(sx * (0.142 + 0.006 * ox), 0.002 + 0.006 * oy, 1.430),
             (sx * (0.190 + 0.016 * ox), -0.004 + 0.012 * oy, 1.320),
             (sx * (0.204 + 0.020 * ox), -0.012 + 0.016 * oy, 1.140),
             (sx * (0.198 + 0.026 * ox), -0.026 + 0.016 * oy, 0.940),
             (sx * (0.188 + 0.032 * ox), -0.038 + 0.014 * oy, 0.815)]
        reds.append(strand_mesh(f"Hair_Twintail_Red_{side}_{k}", p,
                                0.020, 0.013, taper=(0.72, 0.05), mat=MatHairRed))
    join(reds, f"Hair_Twintail_Red_{side}")

for s, sx in (("L", 1), ("R", -1)):
    twintail(s, sx)

for s, sx in (("L", 1), ("R", -1)):
    strand_mesh(f"Hair_Nape_Red_{s}", [(sx * 0.030, 0.082, 1.340),
                                       (sx * 0.042, 0.090, 1.240),
                                       (sx * 0.048, 0.086, 1.150)],
                0.015, 0.009, taper=(0.8, 0.1), mat=MatHairRed)

result = {"hair": sorted(o.name for o in HA.objects),
          "tris": stats([o for o in HA.objects if o.type == "MESH"])["_total_tris"]}
