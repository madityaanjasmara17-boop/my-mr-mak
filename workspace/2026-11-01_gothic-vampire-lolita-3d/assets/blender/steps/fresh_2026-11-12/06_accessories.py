# Fresh build 2026-11-12 - step 06: accessories (bows, ribbons, belts, choker, bat shapes).
import bpy, bmesh, math, os
from mathutils import Vector
REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-11-01_gothic-vampire-lolita-3d")
exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())

AC = collection("ACCESSORIES")
for o in list(bpy.data.objects):
    if o.name.startswith(("Bow_", "Ribbon_", "Belt_", "Strap_", "Choker_", "Bat_",
                          "HairClip_", "Buckle_", "Ring_")):
        bpy.data.objects.remove(o, do_unlink=True)

MatBlack = toon_material("Mat_Cloth_Black", (0.055, 0.048, 0.062), shadow=(0.30, 0.28, 0.34))
MatRed = toon_material("Mat_Cloth_Red", (0.62, 0.028, 0.055), shadow=(0.40, 0.015, 0.035))
MatGold = toon_material("Mat_Acc_Gold", (0.80, 0.60, 0.18), shadow=(0.48, 0.34, 0.08), emission=1.15)
MatSilver = toon_material("Mat_Acc_Silver", (0.72, 0.74, 0.78), shadow=(0.42, 0.44, 0.50), emission=1.2)
MatLeather = toon_material("Mat_Boot_Leather", (0.045, 0.040, 0.052), shadow=(0.26, 0.24, 0.30))

def ell(name, loc, scale, mat, rot=(0, 0, 0), coll=AC):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=1.0, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.scale = scale
    ob.rotation_euler = rot
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    link(ob, coll)
    set_material(ob, mat)
    bpy.ops.object.shade_smooth()
    return ob

def box(name, loc, size, mat, rot=(0, 0, 0), coll=AC):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    ob = bpy.context.object
    ob.name = name
    ob.scale = (size[0] * 2, size[1] * 2, size[2] * 2)
    ob.rotation_euler = rot
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    link(ob, coll)
    set_material(ob, mat)
    return ob

def strip(name, pts, width, thick, mat, taper=(1.0, 0.8), coll=AC):
    ob = strand(name, pts, width, thick, taper=taper, coll=coll)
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

def bow(name, loc, size, mat, facing=-1):
    parts = []
    for sgn in (-1, 1):
        b = ell(f"{name}_loop_{sgn}", (loc[0] + sgn * size * 0.48, loc[1], loc[2]),
                (size * 0.55, size * 0.20, size * 0.34), mat,
                rot=(0, sgn * math.radians(24), 0))
        parts.append(b)
    knot = ell(f"{name}_knot", loc, (size * 0.20, size * 0.16, size * 0.22), mat)
    parts.append(knot)
    return join(parts, name)

def torus(name, loc, major, minor, mat, rot=(math.pi / 2, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor,
                                     major_segments=24, minor_segments=10,
                                     location=loc, rotation=rot)
    ob = bpy.context.object
    ob.name = name
    link(ob, AC)
    set_material(ob, mat)
    bpy.ops.object.shade_smooth()
    return ob

def bat(name, loc, w, h, depth, mat, coll=AC):
    pts = [(-1, 0.15), (-0.62, 0.38), (-0.30, 0.10), (-0.13, 0.34), (0, 0.02),
           (0.13, 0.34), (0.30, 0.10), (0.62, 0.38), (1, 0.15), (0.76, -0.28),
           (0.36, -0.12), (0, -0.50), (-0.36, -0.12), (-0.76, -0.28)]
    bm = bmesh.new()
    vs = [bm.verts.new((loc[0] + x * w, loc[1], loc[2] + y * h)) for x, y in pts]
    f = bm.faces.new(vs)
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    verts = [e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=(0, depth, 0), verts=verts)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    set_material(ob, mat)
    return ob

# --------------------------------------------------------------- choker
rings = [ring((0, 0, z), r, r * 0.94, 40, power=2.0, front_flat=0.05)
         for z, r in ((1.229, 0.0435), (1.252, 0.0445))]
ch = mesh_from_rings("Choker_Band_Black", rings, coll=AC)
add_mod(ch, "SOLIDIFY", "Solidify", thickness=0.002, offset=0.0)
set_material(ch, MatLeather)
studs = []
for k in range(9):
    a = math.radians(210 + k * 15)
    studs.append(ell(f"Choker_Stud_{k}", (0.045 * math.cos(a), 0.042 * math.sin(a), 1.2405),
                     (0.0032, 0.0032, 0.0032), MatSilver))
join(studs, "Choker_Studs")
bat("Choker_Bat_Charm", (0, -0.047, 1.222), 0.020, 0.014, 0.003, MatLeather)

# --------------------------------------------------------------- chest
bow("Bow_Chest_Red", (0, -0.099, 1.202), 0.058, MatRed)
bat("Bat_Emblem_Chest", (0, -0.089, 1.158), 0.030, 0.017, 0.003, MatBlack)
for s, sx in (("L", 1), ("R", -1)):
    strip(f"Ribbon_Chest_Tail_{s}",
          [(sx * 0.012, -0.101, 1.196), (sx * 0.022, -0.105, 1.155),
           (sx * 0.030, -0.101, 1.118)],
          0.012, 0.003, MatRed, taper=(1.0, 0.9))

# --------------------------------------------------------------- twintail bows + ribbons
for s, sx in (("L", 1), ("R", -1)):
    bow(f"Bow_Twintail_{s}", (sx * 0.150, 0.004, 1.452), 0.045, MatRed)
    strip(f"Ribbon_Twintail_Long_{s}",
          [(sx * 0.160, 0.005, 1.430), (sx * 0.185, -0.030, 1.300),
           (sx * 0.195, -0.045, 1.160), (sx * 0.195, -0.050, 1.050)],
          0.020, 0.004, MatRed, taper=(1.0, 0.9))
    box(f"Ribbon_Twintail_Gold_{s}", (sx * 0.195, -0.050, 1.030),
        (0.019, 0.005, 0.010), MatGold)

# --------------------------------------------------------------- shoulder bows
for s, sx in (("L", 1), ("R", -1)):
    bow(f"Bow_Shoulder_{s}", (sx * 0.195, -0.004, 1.176), 0.028, MatRed)

# --------------------------------------------------------------- wrist bows + ribbons
for s, sx in (("L", 1), ("R", -1)):
    bow(f"Bow_Wrist_{s}", (sx * 0.623, -0.012, 1.258), 0.032, MatRed)
    for k in range(2):
        dx = (k - 0.5) * 0.028
        strip(f"Ribbon_Wrist_Tail_{s}_{k}",
              [(sx * 0.623 + dx, -0.030, 1.238), (sx * 0.630 + dx, -0.040, 1.100),
               (sx * 0.635 + dx, -0.042, 0.960), (sx * 0.640 + dx, -0.040, 0.880)],
              0.016, 0.004, MatRed, taper=(1.0, 0.9))
        box(f"Ribbon_Wrist_GoldTip_{s}_{k}",
            (sx * 0.640 + dx, -0.040, 0.868), (0.016, 0.005, 0.010), MatGold)

# --------------------------------------------------------------- waist belt
rings = [ring((0, 0, z), rx, ry, 48, power=2.05) for z, rx, ry in
         ((0.982, 0.092, 0.067), (1.008, 0.091, 0.066))]
belt = mesh_from_rings("Belt_Waist_Black", rings, coll=AC)
add_mod(belt, "SOLIDIFY", "Solidify", thickness=0.003, offset=0.0)
set_material(belt, MatLeather)
box("Belt_Waist_Buckle_Silver", (0, -0.070, 0.995), (0.019, 0.007, 0.013), MatSilver)

# diagonal red strap with gold buckle
strip("Strap_Skirt_Red_Front_R",
      [(0.050, -0.082, 0.990), (0.062, -0.110, 0.920), (0.078, -0.140, 0.830),
       (0.094, -0.163, 0.740), (0.104, -0.173, 0.706)],
      0.015, 0.003, MatRed, taper=(1.0, 1.0))
box("Buckle_Gold_Front_R", (0.058, -0.108, 0.955), (0.014, 0.005, 0.010), MatGold)
# black studded strap on the other side
strip("Strap_Skirt_Black_Front_L",
      [(-0.052, -0.080, 0.995), (-0.070, -0.112, 0.910), (-0.090, -0.145, 0.820),
       (-0.104, -0.168, 0.740)],
      0.017, 0.003, MatLeather, taper=(1.0, 1.0))
box("Buckle_Silver_Front_L", (-0.066, -0.110, 0.955), (0.013, 0.005, 0.009), MatSilver)
for k in range(5):
    t = k / 4.0
    x = -0.052 + (-0.104 + 0.052) * t
    y = -0.080 + (-0.168 + 0.080) * t
    z = 0.985 - 0.245 * t
    ell(f"Strap_Stud_{k}", (x, y - 0.004, z), (0.0025, 0.0025, 0.0025), MatSilver)

# --------------------------------------------------------------- hanging ribbons + garters
for s, sx in (("L", 1), ("R", -1)):
    strip(f"Ribbon_Hang_Red_{s}",
          [(sx * 0.100, -0.050, 0.950), (sx * 0.130, -0.052, 0.800),
           (sx * 0.150, -0.040, 0.650), (sx * 0.158, -0.032, 0.520)],
          0.016, 0.003, MatRed, taper=(1.0, 0.95))
    box(f"Ribbon_Hang_GoldTip_{s}", (sx * 0.158, -0.032, 0.508),
        (0.016, 0.005, 0.010), MatGold)
    strip(f"Strap_Loop_Black_{s}",
          [(sx * 0.088, 0.010, 0.900), (sx * 0.100, 0.030, 0.800),
           (sx * 0.104, 0.020, 0.680), (sx * 0.100, -0.010, 0.620)],
          0.008, 0.003, MatLeather, taper=(1.0, 1.0))
    torus(f"Ring_Heart_Silver_{s}", (sx * 0.100, -0.012, 0.606), 0.014, 0.0025, MatSilver,
          rot=(math.radians(78), 0, 0))

# --------------------------------------------------------------- hair clip (bat on the left bang)
bat("HairClip_Bat_L", (0.066, -0.094, 1.447), 0.032, 0.022, 0.003, MatLeather)
bat("HairClip_Bat_RedTrim_L", (0.066, -0.097, 1.447), 0.024, 0.016, 0.002, MatRed)

result = {"accessories": sorted(o.name for o in AC.objects),
          "tris": stats([o for o in AC.objects if o.type == "MESH"])["_total_tris"]}
