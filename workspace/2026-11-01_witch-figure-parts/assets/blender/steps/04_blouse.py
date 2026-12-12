# Blouse as separate objects: body with ruffled hem, neckline ruffle, two sleeves
# held out for the T-pose, and two straps. The strap bows are in the accessories step.
clothes = collection("CLOTHES")
blousec = clear_coll("BLOUSE") if "BLOUSE" in bpy.data.collections else collection("BLOUSE", clothes)
teal = pbr("Blouse_Satin", "#185F78", rough=.42, sheen=.08)
teal_in = pbr("Blouse_Inside", "#174F62", rough=.45)


def folds(z, amp):
    def f(a):
        return amp * (.6 * math.sin(5 * a + 11 * z) + .4 * math.sin(9 * a - 7 * z + 1.3) + .3 * math.sin(14 * a + 3 * z))
    return f


# body: gathered at the waist, blousing above it over the bust, flared ruffle at the hem
keys = [(1.197, .106, .074, .0012), (1.170, .111, .082, .0022), (1.130, .114, .092, .0032),
        (1.095, .112, .092, .0042), (1.062, .103, .082, .0040), (1.046, .088, .068, .0018),
        (1.040, .087, .067, .0012), (1.024, .090, .070, .0030), (1.006, .094, .074, .0050),
        (.994, .096, .076, .0058)]
rings = []
for z, rx, ry, amp in dense(keys, 40):
    ruffled = z < 1.04
    off = (lambda a, am=amp: am * math.sin(17 * a)) if ruffled else folds(z, amp)
    pts = ring((0, 0, z), rx, ry, 120, power=2.2, offset=off)
    # Extra front bust room (-Y) so the blouse drapes cleanly over the sculpted chest
    bust_room = .0085 * math.exp(-.5 * ((z - 1.112) / .038) ** 2)
    for p in pts:
        if p.y < 0:
            p.y -= bust_room * ((-p.y / max(ry, 1e-4)) ** 1.2)
    rings.append(pts)
body = mesh_from_rings("Blouse_Body", rings, cap_start=False, cap_end=False, coll=blousec)
set_mats(body, teal, teal_in)
solid(body, .0018, inner=1)
subsurf(body, 1, 2)


def neck_ruffle(name, a0, a1):
    rows = dense([(1.204, .106, .073, .0012), (1.190, .112, .082, .0040), (1.172, .122, .092, .0080), (1.156, .130, .099, .0085)], 10)
    n = 56
    rings = []
    for z, rx, ry, amp in rows:
        pts = []
        for i in range(n):
            a = math.radians(a0 + (a1 - a0) * i / (n - 1))
            wave = math.sin(a * 17 + .4)
            r = 1 + wave * amp / max(rx, ry)
            x = rx * r * math.copysign(abs(math.cos(a)) ** (2 / 2.3), math.cos(a))
            y = ry * r * math.copysign(abs(math.sin(a)) ** (2 / 2.3), math.sin(a))
            pts.append((x, y, z + wave * amp * .35))
        rings.append(pts)
    ob = mesh_from_rings(name, [[Vector(p) for p in r] for r in rings], cap_start=False, cap_end=False, closed=False, coll=blousec)
    set_mats(ob, teal, teal_in)
    solid(ob, .0016, inner=1)
    subsurf(ob, 1, 2)
    return ob


neck_ruffle("Blouse_Ruffle_Front", -168, -12)
neck_ruffle("Blouse_Ruffle_Back", 12, 168)

# sleeve: capped ruffle tier, puff, gathered band, ruffled cuff
keys = [(.112, .046, .044, .0006, .000), (.126, .050, .048, .0012, .001), (.160, .059, .058, .0040, .004), (.205, .064, .065, .0070, .007),
        (.228, .068, .070, .0078, .010), (.236, .066, .068, .0060, .010), (.226, .056, .056, .0026, .006), (.226, .051, .051, .0012, .003), (.246, .056, .057, .0024, .003),
        (.276, .062, .063, .0032, .004), (.308, .058, .059, .0032, .004), (.332, .044, .044, .0022, .003), (.346, .032, .032, .0012, .001),
        (.354, .032, .032, .0014, .001), (.374, .040, .041, .0040, .003), (.398, .049, .051, .0072, .006), (.416, .053, .056, .0080, .008), (.423, .051, .054, .0060, .008)]
rings = []
for x, ry, rz, amp, droop in dense(keys, 66):
    x = .112 + (x - .112) * .82
    k = 11 if (x < .205 and ry > .056) or x > .31 else 9
    off = (lambda a, am=amp * .75, kk=k, xx=x: am * math.sin(kk * a + xx * 6))
    pts = ring((x, 0, ARM_Z - .002 - droop), ry * .94, rz * .94, 96, (0, 1, 0), (0, 0, 1), 2.0, offset=off)
    # wavy ruffle edge along the arm, longer underneath so the cloth hangs
    for i, p in enumerate(pts):
        a = 2 * math.pi * i / 96
        p.x += amp * .45 * math.sin(k * a + x * 6) - amp * 1.5 * math.sin(a)
    rings.append(pts)
sleeve = mesh_from_rings("Blouse_Sleeve_L", rings, cap_start=False, cap_end=False, coll=blousec)
set_mats(sleeve, teal, teal_in)
solid(sleeve, .0016, inner=1)
subsurf(sleeve, 1, 2)
mirrored(sleeve, "Blouse_Sleeve_R", blousec)

# straps lie on the shoulder surface, front neckline over to the back
yoke = bpy.data.objects["Body_Neck_Shoulders"]
for side, nm in ((1, "L"), (-1, "R")):
    pts = []
    for y in (-.066, -.054, -.040, -.024, -.008, .008, .024, .040, .054, .066):
        hit = ray_on(yoke, (side * .074, y, 2), (0, 0, -1))
        z = (hit[0].z if hit else 1.23) + .0028
        pts.append((side * .074, y, z))
    pts = [(side * .074, -.074, 1.195)] + pts + [(side * .074, .074, 1.195)]
    st = ribbon(f"Blouse_Strap_{nm}", pts, [.0048] * len(pts), thick=.0012, up=(0, 0, 1), coll=blousec, count=44)
    set_mats(st, teal)
result = {"objs": [o.name for o in blousec.objects]}
