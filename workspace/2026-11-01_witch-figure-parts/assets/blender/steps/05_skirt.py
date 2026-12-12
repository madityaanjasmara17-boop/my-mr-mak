# Skirt as separate objects: shell with one open diamond slit on the character's
# left front, teal lining longer at the hem, waistband, waist bow and one small bow.
clothes = collection("CLOTHES")
skirtc = clear_coll("SKIRT") if "SKIRT" in bpy.data.collections else collection("SKIRT", clothes)
cream = pbr("Skirt_Cream", "#DCCFBB", rough=.72, sheen=.35)
lining = pbr("Skirt_Lining", "#1F6E86", rough=.48, sheen=.2)

KEYS = [(1.004, .104, .086), (.960, .112, .095), (.900, .128, .112), (.800, .158, .142),
        (.680, .190, .176), (.550, .225, .212), (.440, .250, .238), (.360, .270, .258)]
SLIT_C = math.radians(-52)
SLIT = [(.668, 0.0), (.640, 3.5), (.600, 7.0), (.555, 6.0), (.520, 3.0), (.497, 1.1), (.470, 1.6), (.420, 4.0), (.370, 7.0), (.335, 9.0)]


def slit_half(z):
    if z >= SLIT[0][0]:
        return 0.0
    for (z0, h0), (z1, h1) in zip(SLIT, SLIT[1:]):
        if z1 <= z <= z0:
            return math.radians(h0 + (h1 - h0) * (z0 - z) / (z0 - z1))
    return math.radians(SLIT[-1][1])


def folds(a, z):
    d = max(0.0, 1.0 - z) / .64
    amp = .0025 + .036 * d ** 1.2
    gather = .0028 * max(0.0, 1 - d * 3.5) * math.sin(27 * a)
    return gather + amp * (.72 * math.sin(7 * a + .6) + .36 * math.sin(11 * a + 2.1) + .22 * math.sin(4 * a + 4 + d))


def point(a, z, rx, ry, scale=1.0, foldk=1.0):
    ca, sa = math.cos(a), math.sin(a)
    r = folds(a, z) * foldk
    d = max(0.0, 1.0 - z) / .64
    zz = z + (.006 * math.sin(6 * a + 1) - .010 * max(sa, 0)) * d ** 3
    return Vector(((rx * scale + r) * ca, (ry * scale + r) * sa, zz))


N, ROWS = 180, 60
rows = dense(KEYS, ROWS)
bm = bmesh.new()
grid, open_row = [], []
for z, rx, ry in rows:
    h = slit_half(z)
    # every ring starts at the slit, so an open ring leaves a clean gap between its two ends
    verts = []
    for i in range(N):
        a = SLIT_C + h + (2 * math.pi - 2 * h) * i / (N - 1) if h > 0 else SLIT_C + 2 * math.pi * i / N
        verts.append(bm.verts.new(point(a, z, rx, ry)))
    grid.append(verts)
    open_row.append(h > 0)
uvl = bm.loops.layers.uv.new("UVMap")
for ri in range(ROWS - 1):
    for i in range(N):
        if i == N - 1 and (open_row[ri] or open_row[ri + 1]):
            continue
        j = (i + 1) % N
        f = bm.faces.new((grid[ri][i], grid[ri][j], grid[ri + 1][j], grid[ri + 1][i]))
        for lp, (u, v) in zip(f.loops, ((i, ri), (i + 1, ri), (i + 1, ri + 1), (i, ri + 1))):
            lp[uvl].uv = (u / N, v / (ROWS - 1))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Skirt_Shell")
bm.to_mesh(me)
bm.free()
me.shade_smooth()
shell = bpy.data.objects.new("Skirt_Shell", me)
skirtc.objects.link(shell)
set_mats(shell, cream, lining)
solid(shell, .0028, inner=1)
subsurf(shell, 1, 2)
bpy.context.view_layer.update()

# lining: a smaller teal skirt that reaches below the shell
rings = []
for z, rx, ry in dense(KEYS + [(.338, .272, .260)], 40):
    rings.append([point(2 * math.pi * i / 180 - math.pi, z, rx, ry, .950, 1.0) for i in range(180)])
lin = mesh_from_rings("Skirt_Lining", rings, cap_start=False, cap_end=False, coll=skirtc)
set_mats(lin, lining)
solid(lin, .0016)
subsurf(lin, 1, 1)

# waistband
rows = dense([(1.038, .1035, .0855), (1.030, .1060, .0880), (1.000, .1070, .0890), (.992, .1050, .0870)], 10)
rings = [ring((0, 0, z), rx, ry, 72, power=2.15) for z, rx, ry in rows]
band = mesh_from_rings("Skirt_Waistband", rings, cap_start=False, cap_end=False, coll=skirtc)
set_mats(band, cream, lining)
solid(band, .0028, inner=1)
subsurf(band, 1, 2)

# large waist bow, centred on the front
bow = make_bow("Skirt_Bow_Waist", .158, cream, skirtc, tail=0, thick=.0026)
place(bow, (0, -.098, 1.012))

# two long tails lying on the skirt
for side, nm, tx, tz in ((1, "L", .070, .760), (-1, "R", -.052, .790)):
    pts = []
    for t in (0, .22, .45, .7, 1):
        x = side * .010 + (tx - side * .010) * t + .012 * math.sin(t * 7.5) * t
        z = 1.005 + (tz - 1.005) * t
        hit = ray_on(shell, (x, -1, z), (0, 1, 0))
        y = (hit[0].y if hit and z < .985 else -.108) - .0045
        pts.append((x, min(y, -.100), z))
    tl = ribbon(f"Skirt_Bow_Tail_{nm}", pts, [.008, .017, .023, .026, .016], thick=.0016, up=(0, 1, 0), coll=skirtc, count=28)
    set_mats(tl, cream)
    subsurf(tl, 1, 2)

# the one small bow, where the slit pinches
z = .497
_, rx, ry = next(r for r in dense(KEYS, 200) if r[0] <= z)
p = point(SLIT_C, z, rx, ry)
# taken from the shell's own formula: a ray here would pass through the open slit
loc = p
nrm = Vector((p.x, p.y, 0)).normalized()
small = make_bow("Skirt_Bow_Slit", .082, cream, skirtc, tail=.9, thick=.0018)
place(small, loc + nrm * .006, (0, 0, math.atan2(nrm.x, -nrm.y)))
result = {"objs": [o.name for o in skirtc.objects], "slit_bow": [round(v, 3) for v in loc]}
