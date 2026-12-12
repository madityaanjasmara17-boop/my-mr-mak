# One-piece base mannequin in a plain neutral colour: head, neck, arms, hands and
# legs from the built parts, joined to a straight flat column by a voxel remesh.
# It has no anatomy. It sits 1.5 mm inside the skin parts, so the dressed
# character looks the same; hide BODY, HEAD, HAIR and the clothes to see it alone.
for nm in ("Mannequin_Core", "Mannequin_Post_L", "Mannequin_Post_R"):
    o = bpy.data.objects.get(nm)
    if o:
        bpy.data.objects.remove(o, do_unlink=True)
old = bpy.data.materials.get("Mannequin_Wood")
if old:
    bpy.data.materials.remove(old)

basec = clear_coll("BASE")
mat = pbr("Base_Plain", "#D9D6D0", rough=.7)
dg = bpy.context.evaluated_depsgraph_get()
parts = []
for nm in ("Head", "Body_Neck_Shoulders", "Body_Arm_L", "Body_Arm_R", "Body_Leg_L", "Body_Leg_R"):
    src = bpy.data.objects[nm]
    me = bpy.data.meshes.new_from_object(src.evaluated_get(dg))
    ob = bpy.data.objects.new("Base_part", me)
    basec.objects.link(ob)
    parts.append(ob)

rows = [(1.170, .112, .058), (1.150, .103, .059), (1.120, .095, .058), (1.070, .085, .056), (1.000, .080, .054),
        (.930, .081, .055), (.860, .084, .056), (.825, .076, .050), (.790, .046, .030)]
rings = [ring((0, 0, z), rx, ry, 32) for z, rx, ry in dense(rows, 24)]
parts.append(mesh_from_rings("Base_part", rings, coll=basec))
for side in (1, -1):
    # slants out from inside the column to meet the top of the lower leg exactly
    rows = [(.860, .044, .040, .036, .000), (.780, .048, .042, .040, .000), (.660, .054, .041, .040, .002),
            (.560, .059, .038, .039, .003), (.495, .062, .0365, .038, .004)]
    rings = [ring((side * x, cy, z), rx, ry, 20) for z, x, rx, ry, cy in dense(rows, 18)]
    parts.append(mesh_from_rings("Base_part", rings, coll=basec))

base = join(parts, "Base_Mannequin")
base.data.materials.clear()
add_mod(base, "REMESH", "Fuse", mode="VOXEL", voxel_size=.003)
apply_all(base)
# smoothing would thin the fingers and toes to spikes, so it fades out before them
soft = base.vertex_groups.new(name="Soft")
for v in base.data.vertices:
    w = min(max((.50 - abs(v.co.x)) / .06, 0.0), 1.0) * min(max((v.co.z - .10) / .05, 0.0), 1.0)
    soft.add([v.index], w, "REPLACE")
add_mod(base, "SMOOTH", "Soften", factor=.7, iterations=14, vertex_group="Soft")
add_mod(base, "DISPLACE", "Inset", strength=-.0015, mid_level=0.0, direction="NORMAL")
apply_all(base)
base.data.shade_smooth()
set_mats(base, mat)
result = {"tris": stats([base]), "dims": [round(v, 3) for v in base.dimensions]}
