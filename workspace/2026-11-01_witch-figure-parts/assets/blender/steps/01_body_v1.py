# Skin only where the outfit shows it (neck, shoulders, arms, lower legs). The
# whole base mannequin is built from these parts in 10_base.py.
bodyc = clear_coll("BODY")
skin = pbr("Skin", "#F4DAD0", rough=0.42, coat=0.12, sss=0.15)

# neck and shoulders, down to just under the blouse neckline
rows = [(1.335, .026, .030, -.004), (1.29, .027, .030, .000), (1.264, .029, .031, .002),
        (1.252, .036, .035, .002), (1.244, .060, .043, .002), (1.238, .092, .049, .002),
        (1.226, .118, .053, .002), (1.205, .128, .056, .002), (1.180, .118, .058, .002),
        (1.150, .102, .058, .000), (1.120, .092, .056, .000)]
rings = [ring((0, cy, z), rx, ry, 32, power=2.2) for z, rx, ry, cy in dense(rows, 30)]
yoke = mesh_from_rings("Body_Neck_Shoulders", rings, coll=bodyc)
set_mats(yoke, skin)
subsurf(yoke, 1, 2)


def build_arm(coll):
    keys = [(.085, .030, .030), (.120, .034, .034), (.150, .036, .037), (.200, .034, .035),
            (.260, .031, .031), (.335, .028, .027), (.390, .029, .027), (.450, .026, .024),
            (.520, .021, .018), (.548, .021, .016), (.565, .027, .014), (.595, .036, .012),
            (.622, .037, .010), (.634, .030, .007)]
    rings = [ring((x, 0, ARM_Z), ry, rz, 20, (0, 1, 0), (0, 0, 1), 2.2)
             for x, ry, rz in dense(keys, 44)]
    parts = [mesh_from_rings("Arm", rings, coll=coll)]
    # four fingers, three joints each, together, palm down
    for y, ln, r in ((-.0255, .052, .0062), (-.0085, .064, .0066),
                     (.0085, .060, .0064), (.0255, .046, .0056)):
        pts = [(.622, y, ARM_Z), (.622 + ln * .4, y * 1.04, ARM_Z - .001),
               (.622 + ln * .72, y * 1.06, ARM_Z - .003), (.622 + ln, y * 1.07, ARM_Z - .006)]
        parts.append(loft_path("Finger", pts, [(r, r * .92), (r * .9, r * .85), (r * .78, r * .74), (r * .46, r * .42)],
                               n=10, up=(0, 0, 1)))
    pts = [(.572, -.024, ARM_Z - .003), (.592, -.044, ARM_Z - .006),
           (.612, -.054, ARM_Z - .008), (.630, -.058, ARM_Z - .010)]
    parts.append(loft_path("Thumb", pts, [(.010, .008), (.0078, .0072), (.0066, .0062), (.0036, .0034)],
                           n=10, up=(0, 0, 1)))
    for p in parts:
        link(p, coll)
    return join(parts, "Body_Arm_L")


arm = build_arm(bodyc)
set_mats(arm, skin)
subsurf(arm, 1, 2)
arm_r = mirrored(arm, "Body_Arm_R", bodyc)

# lower leg and foot; the foot stays inside the boot
LEG_X = 0.062
keys = [(.500, .037, .039, .004), (.450, .036, .038, .004), (.400, .034, .037, .004),
        (.340, .036, .041, .007), (.280, .033, .037, .006), (.210, .027, .030, .004),
        (.140, .023, .026, .002), (.100, .024, .028, .004)]
rings = [ring((LEG_X, cy, z), rx, ry, 24, power=2.1) for z, rx, ry, cy in dense(keys, 24)]
leg = mesh_from_rings("Body_Leg_L", rings, coll=bodyc)
foot = [(LEG_X, .012, .100), (LEG_X, -.002, .074), (LEG_X, -.030, .054), (LEG_X, -.070, .036), (LEG_X, -.098, .030)]
ft = loft_path("Foot", foot, [(.024, .030), (.027, .030), (.030, .022), (.030, .014), (.020, .008)], n=16, up=(0, 1, 0), coll=bodyc)
leg = join([leg, ft], "Body_Leg_L")
set_mats(leg, skin)
subsurf(leg, 1, 2)
leg_r = mirrored(leg, "Body_Leg_R", bodyc)

cams = setup_review()
default = bpy.data.objects.get("Cube")
if default:
    default.hide_set(True)
    default.hide_render = True
result = {"objects": [o.name for o in bodyc.objects]}
