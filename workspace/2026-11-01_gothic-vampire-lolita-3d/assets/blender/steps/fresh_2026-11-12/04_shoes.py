# Fresh build 2026-11-12 - step 04: platform boots (sole, upper, shaft, straps, buckles).
import bpy, math, os
from mathutils import Vector
REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-11-01_gothic-vampire-lolita-3d")
exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())

SH = collection("SHOES")
for o in list(bpy.data.objects):
    if o.name.startswith(("Boot_", "Shoe_")):
        bpy.data.objects.remove(o, do_unlink=True)

MatLeather = toon_material("Mat_Boot_Leather", (0.045, 0.040, 0.052), shadow=(0.26, 0.24, 0.30))
MatSole = toon_material("Mat_Boot_Sole", (0.030, 0.028, 0.036), shadow=(0.18, 0.17, 0.21))
MatSilver = toon_material("Mat_Acc_Silver", (0.72, 0.74, 0.78), shadow=(0.42, 0.44, 0.50), emission=1.2)

def box(name, loc, size, mat, coll=SH, power=2.6):
    sx, sy, sz = size
    rings = [ring((loc[0], loc[1], loc[2] - sz), sx, sy, 16, power=power),
             ring((loc[0], loc[1], loc[2] + sz), sx, sy, 16, power=power)]
    ob = mesh_from_rings(name, rings, coll=coll)
    set_material(ob, mat)
    return ob

def boot(side, sx):
    parts = []
    # platform sole, heel to toe
    SOLE = [(0.085, 0.044, 0.030), (0.060, 0.049, 0.030), (0.020, 0.053, 0.030),
            (-0.030, 0.054, 0.030), (-0.080, 0.053, 0.029), (-0.125, 0.050, 0.027),
            (-0.160, 0.042, 0.024)]
    rings = [ring((sx * 0.092, y, 0.031), rx, rz, 20, xaxis=(1, 0, 0), yaxis=(0, 0, 1),
                  power=3.0) for y, rx, rz in SOLE]
    sole = mesh_from_rings(f"Boot_Sole_Platform_{side}", rings, coll=SH)
    set_material(sole, MatSole)
    parts.append(sole)
    # foot shell
    UPPER = [(0.080, 0.045, 0.050), (0.040, 0.050, 0.060), (0.000, 0.053, 0.062),
             (-0.050, 0.054, 0.055), (-0.100, 0.052, 0.043), (-0.140, 0.047, 0.032),
             (-0.168, 0.040, 0.023)]
    rings = [ring((sx * 0.092, y, 0.108), rx, rz, 24, xaxis=(1, 0, 0), yaxis=(0, 0, 1),
                  power=2.3) for y, rx, rz in UPPER]
    shell = mesh_from_rings(f"Boot_Upper_{side}", rings, coll=SH)
    set_material(shell, MatLeather)
    parts.append(shell)
    # ankle shaft
    rings = []
    for z, r, y in ((0.145, 0.058, 0.006), (0.175, 0.056, 0.006), (0.205, 0.054, 0.006),
                    (0.228, 0.053, 0.006), (0.238, 0.055, 0.006)):
        rings.append(ring((sx * 0.092, y, z), r, r, 24, power=2.2, front_flat=0.05))
    shaft = mesh_from_rings(f"Boot_Shaft_{side}", rings, coll=SH)
    add_mod(shaft, "SOLIDIFY", "Solidify", thickness=0.004, offset=0.0)
    set_material(shaft, MatLeather)
    parts.append(shaft)
    # tongue at the front of the opening
    tongue = box(f"Boot_Tongue_{side}", (sx * 0.092, -0.048, 0.205), (0.034, 0.008, 0.030),
                  MatLeather)
    parts.append(tongue)
    # ankle straps
    for zi, (z, r) in enumerate(((0.196, 0.061), (0.158, 0.062))):
        rings = [ring((sx * 0.092, 0.006, z - 0.007), r, r, 28, power=2.1),
                 ring((sx * 0.092, 0.006, z + 0.007), r, r, 28, power=2.1)]
        st = mesh_from_rings(f"Boot_Strap_{'Upper' if zi == 0 else 'Lower'}_{side}", rings, coll=SH)
        add_mod(st, "SOLIDIFY", "Solidify", thickness=0.0025, offset=0.0)
        set_material(st, MatSole)
    # silver buckles on the outer side
    for zi, z in enumerate((0.196, 0.158)):
        b = box(f"Boot_Buckle_{'Upper' if zi == 0 else 'Lower'}_{side}",
                (sx * 0.154, 0.006, z), (0.012, 0.016, 0.012), MatSilver, power=3.0)
        parts.append(b)
    return parts

for s, sx in (("L", 1), ("R", -1)):
    boot(s, sx)

result = {"shoes": sorted(o.name for o in SH.objects),
          "tris": stats([o for o in SH.objects if o.type == "MESH"])["_total_tris"]}
