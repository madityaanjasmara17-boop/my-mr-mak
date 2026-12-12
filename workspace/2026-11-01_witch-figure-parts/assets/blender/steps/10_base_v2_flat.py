# One-piece base mannequin in a plain neutral colour: head, neck, arms, hands and
# legs from the built parts, joined to a torso and thighs by a voxel remesh.
# It has structure (face planes, ears, rib cage depth, spine curve, shoulder
# blades, knees) and no chest or hip shaping, because the character looks young.
# It sits 1.5 mm inside the skin parts, so the dressed character looks the same;
# hide BODY, HEAD, HAIR and the clothes to see it alone.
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

# z, half width, front depth, back depth: the back rounds over the ribs and comes
# in at the lower back; the front stays plain
rows = [(1.190, .110, .052, .054), (1.160, .109, .057, .063), (1.120, .101, .061, .068), (1.080, .091, .059, .062),
        (1.040, .083, .056, .052), (1.000, .080, .054, .045), (.960, .082, .054, .048), (.920, .085, .054, .054),
        (.880, .087, .053, .056), (.845, .085, .052, .055), (.810, .074, .048, .050), (.785, .046, .030, .032)]
rings = [ring((0, 0, z), rx, yb, 48, power=2.3, front_flat=1 - yf / yb) for z, rx, yf, yb in dense(rows, 48)]
parts.append(mesh_from_rings("Base_part", rings, coll=basec))
for side in (1, -1):
    # slants out from inside the column to meet the top of the lower leg exactly
    rows = [(.860, .044, .043, .046, -.002), (.780, .048, .044, .048, -.003), (.660, .054, .042, .044, -.005),
            (.560, .059, .0385, .0405, -.002), (.495, .062, .0365, .0385, .004)]
    rings = [ring((side * x, cy, z), rx, ry, 24) for z, x, rx, ry, cy in dense(rows, 24)]
    parts.append(mesh_from_rings("Base_part", rings, coll=basec))
    # ear, hidden under the hair when dressed
    rows = [(1.372, .070, .003, .005, .016), (1.382, .073, .0045, .010, .016), (1.398, .076, .005, .015, .020),
            (1.412, .079, .005, .015, .024), (1.424, .080, .004, .010, .026), (1.430, .078, .002, .004, .026)]
    rings = [ring((side * x, cy, z), rx, ry, 16) for z, x, rx, ry, cy in dense(rows, 16)]
    parts.append(mesh_from_rings("Base_part", rings, coll=basec))

base = join(parts, "Base_Mannequin")
base.data.materials.clear()
add_mod(base, "REMESH", "Fuse", mode="VOXEL", voxel_size=.0022)
apply_all(base)

# smoothing only hides the joins between parts; it stays off the face, hands and toes
n = len(base.data.vertices)
co = np.empty(n * 3)
base.data.vertices.foreach_get("co", co)
x, y, z = np.abs(co[::3]), co[1::3], co[2::3]


def bell(v, c, s):
    return np.exp(-.5 * ((v - c) / s) ** 2)


w = bell(x, .125, .035) * bell(z, 1.19, .055)  # shoulder into arm
w = np.maximum(w, bell(z, 1.165, .03) * (x < .14))  # yoke into torso
w = np.maximum(w, .5 * bell(z, 1.31, .012) * (x < .06) * (y > -.03))  # neck into head
w = np.maximum(w, bell(z, .82, .045) * (x < .14))  # top of the legs
w = np.maximum(w, bell(z, .495, .025))  # thigh into lower leg
w = np.maximum(w, .5 * bell(z, .09, .02) * (y > -.04))  # ankle into foot
w = np.maximum(w, .12 * bell(x, .08, .012) * bell(z, 1.40, .04) * (y > -.02))  # voxel steps on the ear
soft = base.vertex_groups.new(name="Soft")
for i, v in enumerate(w):
    if v > .01:
        soft.add([i], float(v), "REPLACE")
add_mod(base, "SMOOTH", "Soften", factor=.8, iterations=40, vertex_group="Soft")
apply_all(base)
base.vertex_groups.clear()

# only under the clothes and the head part; what the outfit shows gets its detail
# in 01_body.py. The face planes cut inward or rise less than the inset.
ops = [((0, -.060, 1.300), (0, -.060, 1.430), (.085, .050, .030), -.0022),  # whole face, under the head part
       ((0, .066, 1.180), (0, .050, .930), (.007, .030, .020), -.0025),  # spine groove
       ((0, -.0735, 1.385), (0, -.0695, 1.345), (.005, .012, .008), .0014),  # nose bridge
       ((0, -.071, 1.343), (0, -.071, 1.343), (.005, .010, .005), .0014),  # nose tip
       ((-.008, -.060, 1.318), (.008, -.060, 1.318), (.006, .010, .0012), -.0012),  # mouth line
       ((0, -.060, 1.312), (0, -.060, 1.312), (.008, .010, .003), .0012),  # lower lip
       ((0, -.060, 1.323), (0, -.060, 1.323), (.008, .010, .002), .0008),  # upper lip
       ((0, -.060, 1.298), (0, -.060, 1.298), (.012, .012, .006), .0010)]  # chin
for s in (1, -1):
    ops += [((s * .040, -.072, 1.378), (s * .040, -.072, 1.378), (.016, .012, .012), -.0026),  # eye socket
            ((s * .018, -.074, 1.410), (s * .060, -.066, 1.414), (.010, .010, .009), .0008),  # brow
            ((s * .013, -.068, 1.355), (s * .013, -.068, 1.355), (.006, .010, .012), -.0012),  # beside the nose
            ((s * .058, -.058, 1.355), (s * .058, -.058, 1.355), (.016, .014, .012), .0012),  # cheekbone
            ((s * .082, .022, 1.405), (s * .082, .022, 1.405), (.005, .007, .011), -.0016),  # ear bowl
            ((s * .045, .066, 1.165), (s * .062, .062, 1.105), (.018, .020, .018), .0045),  # shoulder blade
            ((s * .062, -.034, .505), (s * .062, -.034, .505), (.018, .012, .018), .0045),  # kneecap
            ((s * .062, -.036, .478), (s * .062, -.036, .478), (.016, .010, .008), -.0012),  # under the kneecap
            ((s * .062, .043, .500), (s * .062, .043, .500), (.018, .012, .016), -.0035)]  # back of the knee
sculpt(base, ops)
add_mod(base, "DISPLACE", "Inset", strength=-.0015, mid_level=0.0, direction="NORMAL")
apply_all(base)
base.data.shade_smooth()
set_mats(base, mat)
result = {"tris": stats([base]), "dims": [round(v, 3) for v in base.dimensions]}
