# Boots, measured from the boots sheet side view at 0.65 mm per px: heel back at
# y = +.070, toe tip at y = -.158, sole at z = 0, cuff top at z = .215. Every part
# is its own object, built on the left foot and mirrored.
clothes = collection("CLOTHES")
bootc = clear_coll("BOOTS") if "BOOTS" in bpy.data.collections else collection("BOOTS", clothes)
X0 = .062
leather = pbr("Boot_Leather", "#4A3838", rough=.42, coat=.15)
teal = pbr("Boot_Teal", "#1F7A8C", rough=.38, coat=.15)
cuff_mat = pbr("Boot_Cuff", "#2A84A0", rough=.42, coat=.1)
ramp_input(cuff_mat, coord(cuff_mat, "Object", "Z", .13, .215), [(0, "#1F8FA3"), (.55, "#2A7FA6"), (1, "#3A6EA8")])
gold = pbr("Gold", "#C9A765", rough=.32, metal=1.0)
strap_m = pbr("Boot_Strap", "#25242E", rough=.4)


def yz(path_keys, count, name, n=28, power=2.3):
    """Loft along a path in the YZ plane; rx is width (world X), ry is along the
    in-plane normal. Keys: (y, z, rx, ry)."""
    rows = dense(path_keys, count)
    pts = [Vector((X0, r[0], r[1])) for r in rows]
    rings = []
    for i, r in enumerate(rows):
        t = (pts[min(i + 1, count - 1)] - pts[max(i - 1, 0)]).normalized()
        nrm = Vector((1, 0, 0)).cross(t).normalized()
        rings.append(ring(pts[i], r[2], r[3], n, (1, 0, 0), nrm, power))
    return mesh_from_rings(name, rings, coll=bootc)


# upper in two pieces: a shaft closed under the heel, and the foot with the curled toe
rows = [(.176, .037, .050), (.140, .037, .051), (.100, .039, .056), (.070, .040, .058), (.048, .038, .056), (.040, .030, .046)]
rings = [ring((X0, .012, z), rx, ry, 32, power=2.3) for z, rx, ry in dense(rows, 18)]
shaft = mesh_from_rings("Boot_Shaft_L", rings, cap_start=False, cap_end=True, coll=bootc)
set_mats(shaft, leather)
subsurf(shaft, 1, 2)
keys = [(-.002, .082, .036, .040), (-.028, .058, .040, .040), (-.058, .036, .040, .028), (-.085, .026, .036, .018),
        (-.112, .028, .028, .012), (-.133, .037, .017, .008), (-.150, .058, .007, .004), (-.157, .080, .0012, .001)]
upper = yz(keys, 40, "Boot_Upper_L")
set_mats(upper, leather)
subsurf(upper, 1, 2)

# outsole: follows the underside and wraps up the toe
keys = [(.066, .040, .026, .0030), (.030, .040, .032, .0030), (-.008, .022, .036, .0030), (-.050, .008, .042, .0035),
        (-.090, .007, .040, .0040), (-.122, .015, .030, .0040), (-.146, .038, .014, .0030), (-.1585, .079, .0022, .0012)]
sole = yz(keys, 40, "Boot_Sole_L", n=20, power=3)
set_mats(sole, teal)
subsurf(sole, 1, 2)

# block heel, narrower at the ground
rows = [(.040, .030, .032), (.026, .029, .029), (.012, .027, .026), (.000, .027, .026)]
rings = [ring((X0, .040 + (.032 - ry) * .3, z), rx, ry, 24, power=3.0) for z, rx, ry in dense(rows, 8)]
heel = mesh_from_rings("Boot_Heel_L", rings, coll=bootc)
set_mats(heel, teal)
subsurf(heel, 1, 2)


# folded cuff: slanted, higher at the back, with two pointed flaps at the front
def cuff_edge(a):
    """Lower edge height at angle a (-90 deg is the front)."""
    d = math.degrees((a + math.pi / 2 + math.pi) % (2 * math.pi) - math.pi)
    back = (1 + math.sin(a)) / 2
    base = .128 + .046 * back
    ad = abs(d)
    if ad < 16:
        base += .040 * (1 - ad / 16)            # centre notch
    elif ad < 62:
        base += .008 * max(0, (ad - 26) / 36)   # eases from the flap point to the side
    else:
        base += .008 * (1 - min((ad - 62) / 60, 1))
    return base


N = 72
rings_c = []
for t in (0, .22, .5, .78, 1):
    row = []
    for i in range(N):
        a = 2 * math.pi * i / N
        top = .176 + .039 * (1 + math.sin(a)) / 2
        z = top + (cuff_edge(a) - top) * t
        grow = .0005 + .012 * t
        row.append(Vector((X0 + (.046 + grow) * math.cos(a), .012 + (.058 + grow) * math.sin(a), z)))
    rings_c.append(row)
cuff = mesh_from_rings("Boot_Cuff_L", rings_c, cap_start=False, cap_end=False, coll=bootc)
set_mats(cuff, cuff_mat)
solid(cuff, .0022)
subsurf(cuff, 1, 2)

# gold trim along the cuff's lower edge and up the flaps
rim = [Vector((X0 + (.0595) * math.cos(a), .012 + (.0715) * math.sin(a), cuff_edge(a)))
       for a in (2 * math.pi * i / 144 for i in range(144))]
rings_t = []
for i, p in enumerate(rim):
    t = (rim[(i + 1) % 144] - rim[i - 1]).normalized()
    out = Vector((p.x - X0, p.y - .012, 0)).normalized()
    side = t.cross(out).normalized()
    rings_t.append(ring(p, .0028, .0016, 8, side, out, 2.5))
rings_t.append(rings_t[0])
trim = mesh_from_rings("Boot_Trim_L", rings_t, cap_start=False, cap_end=False, coll=bootc)
set_mats(trim, gold)
subsurf(trim, 1, 2)

# strap around the shaft under the cuff, and a chevron buckle
rings_s = []
for z, g in ((.112, 0), (.116, .0022), (.126, .0022), (.130, 0)):
    rings_s.append(ring((X0, .012, z), .0395 + g, .0535 + g, 48, power=2.3))
strap = mesh_from_rings("Boot_Strap_L", rings_s, cap_start=False, cap_end=False, coll=bootc)
set_mats(strap, strap_m)
subsurf(strap, 1, 1)
cx, cy, cz = X0 + .010, -.044, .121
b1 = loft_path("Bk", [(cx - .002, cy, cz + .012), (cx - .011, cy - .001, cz), (cx - .002, cy, cz - .012)],
               [(.0022, .0015)] * 3, n=8, up=(0, -1, 0), coll=bootc)
b2 = loft_path("Bk", [(cx + .007, cy + .001, cz + .012), (cx - .002, cy, cz), (cx + .007, cy + .001, cz - .012)],
               [(.0022, .0015)] * 3, n=8, up=(0, -1, 0), coll=bootc)
buckle = join([b1, b2], "Boot_Buckle_L")
set_mats(buckle, gold)

# chevron seam on the vamp: rays pick the front-most of shaft and foot
seam_m = pbr("Boot_Seam", "#332627", rough=.5)
pts = []
for x, z in ((.034, .058), (.024, .072), (.012, .086), (.000, .098), (-.012, .086), (-.024, .072), (-.034, .058)):
    hits = [ray_on(ob, (X0 + x, -1, z), (0, 1, 0)) for ob in (upper, shaft)]
    hits = [h for h in hits if h]
    if hits:
        pts.append(tuple(min((h[0] for h in hits), key=lambda v: v.y) + Vector((0, -.0005, 0))))
s = loft_path("Boot_Seam_L", pts, [(.0011, .0006)] * len(pts), n=6, up=(0, -1, 0), coll=bootc)
set_mats(s, seam_m)
for nm in [o.name for o in bootc.objects if o.name.endswith("_L")]:
    mirrored(bpy.data.objects[nm], nm[:-2] + "_R", bootc)
result = {"objs": len(bootc.objects)}
