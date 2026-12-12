# Skin only where the outfit shows it (neck, shoulders, arms, lower legs). The
# whole base mannequin is built from these parts in 10_base.py.
bodyc = clear_coll("BODY")
skin = pbr("Skin", "#F4DAD0", rough=0.42, coat=0.12, sss=0.15)

# neck and shoulders, down to just under the blouse neckline
rows = [(1.335, .029, .032, -.002), (1.29, .030, .032, .000), (1.268, .031, .0325, .002),
        (1.254, .041, .037, .002), (1.245, .062, .043, .002), (1.238, .090, .049, .002),
        (1.226, .118, .053, .002), (1.205, .128, .056, .002), (1.180, .118, .058, .002),
        (1.150, .102, .059, .001), (1.120, .092, .058, .001)]
rings = [ring((0, cy, z), rx, ry, 32, power=2.2) for z, rx, ry, cy in dense(rows, 30)]
yoke = mesh_from_rings("Body_Neck_Shoulders", rings, coll=bodyc)
set_mats(yoke, skin)
subsurf(yoke, 2, 2)
apply_all(yoke)
ops = [((0, -.053, 1.222), (0, -.053, 1.222), (.012, .014, .009), -.0025)]  # neck pit
for s in (1, -1):
    ops += [((s * .020, -.052, 1.216), (s * .098, -.048, 1.234), (.006, .012, .006), .0024),  # collarbone
            ((s * .018, -.030, 1.290), (s * .008, -.050, 1.232), (.005, .006, .012), .0012)]  # side of the neck
ops.append(((0, .032, 1.300), (0, .040, 1.255), (.006, .010, .020), -.0018))  # nape
sculpt(yoke, ops)


def finger(y0, ln, r, spread=1.2):
    """Three joints and a rounded tip, spreading slightly, palm down."""
    prof = [(0, 1), (.14, .95), (.34, .90), (.42, .94), (.60, .86), (.69, .89), (.85, .79),
            (.94, .72), (.985, .55), (1, .28)]
    pts, rad = [], []
    for t, k in prof:
        pts.append((.618 + ln * t, y0 * (1 + (spread - 1) * t), ARM_Z - .008 * t * t))
        rad.append((r * k, r * k * .92))
    return loft_path("Finger", pts, rad, n=10, up=(0, 0, 1))


def build_arm(coll):
    # deltoid, upper arm, narrow elbow, forearm belly, wrist flatter than it is
    # deep, palm; x along the arm, then half depth (y) and half height (z)
    keys = [(.085, .030, .030), (.115, .036, .036), (.150, .040, .040), (.185, .037, .038),
            (.235, .032, .033), (.295, .029, .030), (.340, .027, .026), (.385, .030, .028),
            (.435, .027, .024), (.490, .0225, .0185), (.530, .0195, .0150), (.548, .0205, .0145),
            (.568, .0275, .0135), (.595, .0360, .0125), (.620, .0385, .0108), (.632, .0340, .0085)]
    rings = [ring((x, 0, ARM_Z), ry, rz, 24, (0, 1, 0), (0, 0, 1), 2.2)
             for x, ry, rz in dense(keys, 64)]
    parts = [mesh_from_rings("Arm", rings, coll=coll)]
    for y, ln, r in ((-.0292, .060, .0072), (-.0097, .068, .0076),
                     (.0097, .062, .0073), (.0292, .048, .0063)):
        parts.append(finger(y, ln, r))
    pts = [(.562, -.020, ARM_Z - .004), (.582, -.037, ARM_Z - .008), (.598, -.048, ARM_Z - .011),
           (.612, -.055, ARM_Z - .012), (.622, -.059, ARM_Z - .012), (.628, -.0605, ARM_Z - .012)]
    parts.append(loft_path("Thumb", pts, [(.0115, .0095), (.0088, .0082), (.0078, .0074), (.0076, .0070),
                                          (.0062, .0058), (.0030, .0028)], n=10, up=(0, 0, 1)))
    for p in parts:
        link(p, coll)
    arm = join(parts, "Body_Arm_L")
    subsurf(arm, 2, 2)
    apply_all(arm)
    ops = [((.345, .024, ARM_Z), (.345, .024, ARM_Z), (.012, .009, .012), .0028),  # elbow point
           ((.532, .012, ARM_Z + .012), (.532, .012, ARM_Z + .012), (.008, .007, .006), .0015),  # wrist bone
           ((.580, -.024, ARM_Z - .012), (.580, -.024, ARM_Z - .012), (.016, .012, .008), .0025),  # thumb pad
           ((.600, .000, ARM_Z - .012), (.600, .000, ARM_Z - .012), (.014, .014, .005), -.0012)]  # palm hollow
    for y in (-.0292, -.0097, .0097, .0292):
        ops.append(((.619, y, ARM_Z + .0105), (.619, y, ARM_Z + .0105), (.0055, .0055, .005), .0016))  # knuckle
    sculpt(arm, ops)
    return arm


arm = build_arm(bodyc)
set_mats(arm, skin)
arm_r = mirrored(arm, "Body_Arm_R", bodyc)

# lower leg and foot; the foot stays inside the boot
LEG_X = 0.062
keys = [(.500, .037, .039, .004), (.470, .0355, .037, .004), (.430, .0345, .0375, .005),
        (.385, .0355, .0415, .008), (.340, .0345, .041, .009), (.285, .0305, .036, .008),
        (.225, .0255, .030, .006), (.170, .0225, .0255, .004), (.130, .0225, .025, .004),
        (.100, .024, .028, .005), (.070, .024, .027, .012)]
rings = [ring((LEG_X, cy, z), rx, ry, 28, power=2.1) for z, rx, ry, cy in dense(keys, 40)]
leg = mesh_from_rings("Body_Leg_L", rings, coll=bodyc)
# heel, raised arch, ball of the foot, then five toes
foot = [(.036, .052, .010, .010), (.031, .052, .020, .018), (.018, .058, .0245, .029), (-.005, .068, .0255, .030),
        (-.030, .056, .029, .024), (-.055, .042, .032, .017), (-.075, .034, .033, .012), (-.085, .030, .029, .010)]
parts = [leg, loft_path("Foot", [(LEG_X, y, z) for y, z, _, _ in foot], [(rx, rz) for _, _, rx, rz in foot],
                        n=20, up=(0, 0, 1), coll=bodyc)]
for dx, ln, r in ((-.022, .029, .0094), (-.008, .027, .0068), (.003, .024, .0064), (.013, .021, .0060), (.022, .017, .0056)):
    pts = [(LEG_X + dx, -.078 - ln * t, .030 - .003 * t) for t in (0, .45, .8, .95, 1)]
    rad = [(r * k, r * k * .84) for k in (1, .95, .92, .82, .42)]
    parts.append(loft_path("Toe", pts, rad, n=10, up=(0, 0, 1), coll=bodyc))
leg = join(parts, "Body_Leg_L")
set_mats(leg, skin)
subsurf(leg, 2, 2)
apply_all(leg)
sculpt(leg, [((LEG_X - .024, .004, .118), (LEG_X - .024, .004, .118), (.005, .008, .008), .003),  # inner ankle bone
             ((LEG_X + .024, .008, .108), (LEG_X + .024, .008, .108), (.005, .008, .008), .003)])  # outer ankle bone
leg_r = mirrored(leg, "Body_Leg_R", bodyc)

cams = setup_review()
default = bpy.data.objects.get("Cube")
if default:
    default.hide_set(True)
    default.hide_render = True
result = {"objects": [o.name for o in bodyc.objects]}
