# Fresh build 2026-11-12 - step 03: blouse, bell sleeves, cuffs, collar, bib, skirt, socks.
import bpy, math, os
from mathutils import Vector
REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-11-01_gothic-vampire-lolita-3d")
exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())

CL = collection("CLOTHES")
for o in list(bpy.data.objects):
    if o.name.startswith(("Blouse_", "Sleeve_", "Cuff_", "Collar_", "Choker_",
                          "Chest_Bib", "Skirt_", "Sock_")):
        bpy.data.objects.remove(o, do_unlink=True)

MatBlack = toon_material("Mat_Cloth_Black", (0.055, 0.048, 0.062), shadow=(0.30, 0.28, 0.34))
MatWhite = toon_material("Mat_Cloth_White", (0.94, 0.925, 0.935), shadow=(0.72, 0.70, 0.76))
MatRed = toon_material("Mat_Cloth_Red", (0.62, 0.028, 0.055), shadow=(0.40, 0.015, 0.035))

def sock_pattern(N):
    u, v = N.uv()
    band = N.math("FLOOR", N.math("MULTIPLY", v, 9.0))
    red = N.math("MODULO", band, 2.0)
    return N.mix(red, (0.055, 0.048, 0.062, 1), (0.62, 0.028, 0.055, 1))
MatSock = toon_material("Mat_Sock_Striped", (0.06, 0.05, 0.06), shadow=(0.34, 0.30, 0.36),
                        pattern=sock_pattern)

# --------------------------------------------------------------- bodice
BODICE = [(0.985, 0.089, 0.064), (1.005, 0.084, 0.061), (1.040, 0.090, 0.065),
          (1.075, 0.099, 0.071), (1.110, 0.106, 0.075), (1.145, 0.105, 0.072),
          (1.172, 0.098, 0.066)]
rings = [ring((0, 0, z), rx, ry, 32, power=2.05, front_flat=0.10) for z, rx, ry in BODICE]
bodice = mesh_from_rings("Blouse_Bodice", rings, coll=CL)
add_mod(bodice, "SOLIDIFY", "Solidify", thickness=0.004, offset=0.0)
set_material(bodice, MatBlack)

# --------------------------------------------------------------- sleeves
def folds(ob, amp=0.0035, freq=14.0):
    for v in ob.data.vertices:
        a = math.atan2(v.co.z - 1.155, v.co.y)
        r = math.hypot(v.co.y, v.co.z - 1.155)
        if r > 1e-5:
            d = amp * math.sin(freq * a + 18.0 * v.co.x)
            k = d / r
            v.co.y += v.co.y * k
            v.co.z += (v.co.z - 1.155) * k

def sleeve(side, sx):
    xs = [0.100, 0.140, 0.180, 0.240, 0.300, 0.360, 0.420, 0.480, 0.530, 0.570, 0.598]
    rs = [0.060, 0.068, 0.072, 0.068, 0.062, 0.058, 0.056, 0.059, 0.066, 0.074, 0.081]
    pts = [(sx * x, 0, 1.158) for x in xs]
    radii = [(r, r) for r in rs]
    ob = loft_path(f"Sleeve_{side}", pts, radii, n=28, up=(0, 0, 1),
                   coll=CL, cap_start=True, cap_end=False)
    folds(ob)
    add_mod(ob, "SOLIDIFY", "Solidify", thickness=0.004, offset=0.0)
    set_material(ob, MatBlack)
    return ob

def cuff(side, sx):
    xs = [0.594, 0.606, 0.620, 0.636, 0.650]
    rs = [0.088, 0.098, 0.101, 0.095, 0.086]
    rings = []
    for x, r in zip(xs, rs):
        def off(a, x=x):
            return 0.0060 * math.sin(18 * a + x * 40)
        rings.append(ring((sx * x, 0, 1.153), r, r, 48, power=2.0, offset=off,
                          xaxis=(0, 1, 0), yaxis=(0, 0, 1)))
    ob = mesh_from_rings(f"Cuff_Ruffle_{side}", rings, cap_start=False, cap_end=False, coll=CL)
    add_mod(ob, "SOLIDIFY", "Solidify", thickness=0.0025, offset=0.0)
    set_material(ob, MatWhite)
    return ob

for s, sx in (("L", 1), ("R", -1)):
    sleeve(s, sx)
    cuff(s, sx)

# --------------------------------------------------------------- collar
def collar():
    rings = []
    for z, r, amp in ((1.243, 0.0425, 0.0015), (1.262, 0.0445, 0.0030),
                      (1.280, 0.0475, 0.0045), (1.291, 0.0500, 0.0055)):
        def off(a, amp=amp):
            return amp * math.sin(14 * a)
        rings.append(ring((0, 0, z), r, r * 0.92, 48, power=2.0, front_flat=0.05, offset=off))
    ob = mesh_from_rings("Collar_Stand_White", rings, coll=CL)
    add_mod(ob, "SOLIDIFY", "Solidify", thickness=0.0025, offset=0.0)
    set_material(ob, MatWhite)
    return ob
collar()

# --------------------------------------------------------------- chest bib
def arc_ring(center, rx, ry, a0, a1, n, power=2.0):
    c = Vector(center)
    pts = []
    for i in range(n):
        a = math.radians(a0 + (a1 - a0) * i / (n - 1))
        ca, sa = math.cos(a), math.sin(a)
        x = rx * math.copysign(abs(ca) ** (2 / power), ca)
        y = ry * math.copysign(abs(sa) ** (2 / power), sa)
        pts.append(c + Vector((x, y, 0)))
    return pts

BIB = [(1.090, 0.098, 0.074), (1.120, 0.094, 0.071), (1.152, 0.085, 0.066),
       (1.180, 0.073, 0.059), (1.208, 0.058, 0.050), (1.232, 0.047, 0.043),
       (1.250, 0.042, 0.040)]
rings = [arc_ring((0, 0, z), rx, ry, 196, 344, 25, power=2.0) for z, rx, ry in BIB]
bib = mesh_from_rings("Chest_Bib_White", rings, closed=False,
                      cap_start=False, cap_end=False, coll=CL)
add_mod(bib, "SOLIDIFY", "Solidify", thickness=0.004, offset=0.0)
set_material(bib, MatWhite)

# pleated ruffle around the bib bottom edge
def bib_ruffle():
    z0, z1 = 1.072, 1.106
    rings = []
    for t, (z, grow) in enumerate(((z0, 0.0), ((z0 + z1) / 2, 0.010), (z1, 0.0))):
        def off(a, t=t):
            return (0.007 * t) * math.sin(30 * a)
        rings.append(ring((0, 0, z), 0.104 + grow, 0.079 + grow * 0.8, 80,
                          power=2.0, front_flat=0.05, offset=off))
    ob = mesh_from_rings("Chest_Bib_Ruffle", rings, coll=CL)
    add_mod(ob, "SOLIDIFY", "Solidify", thickness=0.0025, offset=0.0)
    set_material(ob, MatWhite)
bib_ruffle()

# --------------------------------------------------------------- skirt
def pleat_offset(n_pleats, amp):
    def off(a):
        t = (a * n_pleats / (2 * math.pi)) % 1.0
        return amp * (2.0 * abs(2.0 * t - 1.0) - 1.0)
    return off

SKIRT = [(0.988, 0.090, 0.065, 0.001), (0.950, 0.104, 0.075, 0.003),
         (0.900, 0.124, 0.089, 0.006), (0.850, 0.148, 0.106, 0.009),
         (0.800, 0.176, 0.126, 0.012), (0.755, 0.204, 0.146, 0.014),
         (0.720, 0.232, 0.166, 0.016), (0.706, 0.246, 0.176, 0.017)]
rings = [ring((0, 0, z), rx, ry, 168, power=2.0, offset=pleat_offset(24, amp))
         for z, rx, ry, amp in SKIRT]
skirt = mesh_from_rings("Skirt_Pleated_Black", rings, coll=CL)
add_mod(skirt, "SOLIDIFY", "Solidify", thickness=0.004, offset=0.0)
set_material(skirt, MatBlack)

# red accent pleat inserts on both sides
for s, angles in (("L", (58, 122)), ("R", (238, 302))):
    for i, ang in enumerate(angles):
        center = math.radians(ang)
        rings_red = [ring((0, 0, z), rx + 0.003, ry + 0.003, 168, power=2.0,
                          offset=pleat_offset(24, amp))
                     for z, rx, ry, amp in SKIRT]
        ob = mesh_from_rings(f"Skirt_Accent_Red_{s}_{i}", rings_red, coll=CL)
        bm = __import__("bmesh").new(); bm.from_mesh(ob.data)
        for f in list(bm.faces):
            c = f.calc_center_median()
            a = math.atan2(c.y, c.x) % (2 * math.pi)
            da = min(abs(a - center), 2 * math.pi - abs(a - center))
            if da > math.radians(9):
                bm.faces.remove(f)
        bm.to_mesh(ob.data); bm.free()
        add_mod(ob, "SOLIDIFY", "Solidify", thickness=0.004, offset=0.0)
        set_material(ob, MatRed)

# white ruffled petticoat hem
def hem_ruffle():
    rings = []
    for z, r, amp in ((0.722, 0.248, 0.006), (0.710, 0.258, 0.009), (0.695, 0.262, 0.010)):
        def off(a, amp=amp):
            return amp * math.sin(40 * a)
        rings.append(ring((0, 0, z), r, r * 0.715, 120, power=2.0, offset=off))
    ob = mesh_from_rings("Skirt_Hem_Ruffle", rings, coll=CL)
    add_mod(ob, "SOLIDIFY", "Solidify", thickness=0.0025, offset=0.0)
    set_material(ob, MatWhite)
hem_ruffle()

# --------------------------------------------------------------- socks
SOCKS = [(0.400, 0.047), (0.380, 0.050), (0.355, 0.047), (0.330, 0.050),
         (0.305, 0.046), (0.280, 0.049), (0.255, 0.045), (0.230, 0.047),
         (0.205, 0.043), (0.180, 0.042), (0.155, 0.039), (0.142, 0.037)]
for s, sx in (("L", 1), ("R", -1)):
    rings = []
    for z, r in SOCKS:
        cx = sx * (0.086 - (0.400 - z) * 0.025)
        rings.append(ring((cx, 0.001, z), r, r, 24, power=2.0))
    ob = mesh_from_rings(f"Sock_Striped_{s}", rings, coll=CL)
    set_material(ob, MatSock)
    add_mod(ob, "SOLIDIFY", "Solidify", thickness=0.003, offset=0.0)

result = {"clothes": sorted(o.name for o in CL.objects),
          "tris": stats([o for o in CL.objects if o.type == "MESH"])["_total_tris"]}
