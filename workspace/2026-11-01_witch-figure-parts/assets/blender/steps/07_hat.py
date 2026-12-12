# Witch hat as separate objects. Width and height come from the photo: the brim
# spans 0.56 m and the hat stands 0.35 m. It sits level on the head, upright,
# with the front of the brim raised to show the teal underside.
hatc = clear_coll("HAT")
Z0 = 1.472                       # where the crown meets the brim
HX, HY = 0.0, 0.006
brown = pbr("Hat_Brown", "#4B3A38", rough=.62)
under = pbr("Hat_Under", "#1A6F8E", rough=.42)
ramp_input(under, coord(under, "UV", "Y", 0, 1), [(0, "#0F4A60"), (.45, "#1A7FA3"), (.85, "#1C6C88"), (1, "#23303A")])
trim_m = pbr("Hat_Edge", "#2E2526", rough=.45)
pink = pbr("Hat_Band", "#D9B0A8", rough=.7, sheen=.3)


def diamond_pattern(mat):
    """Woven diamond relief on the band's own UVs: darker lines plus real bump."""
    nt = mat.node_tree
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sp = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["UV"], sp.inputs[0])

    def m(op, a, b=None):
        n = nt.nodes.new("ShaderNodeMath")
        n.operation = op
        for idx, val in ((0, a), (1, b)):
            if val is None:
                continue
            if hasattr(val, "is_output"):
                nt.links.new(val, n.inputs[idx])
            else:
                n.inputs[idx].default_value = val
        return n.outputs[0]
    u = m("MULTIPLY", sp.outputs["X"], 26.0)
    v = m("MULTIPLY", sp.outputs["Y"], 1.0)
    lines = []
    for sgn in (1.0, -1.0):
        w = m("ADD", u, m("MULTIPLY", v, sgn))
        f = m("ABSOLUTE", m("SUBTRACT", m("FRACT", w), .5))
        lines.append(f)
    low = m("MINIMUM", lines[0], lines[1])
    line = m("LESS_THAN", low, .09)
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.inputs[6].default_value = (*srgb("#DDB6AD"), 1)
    mix.inputs[7].default_value = (*srgb("#B98D88"), 1)
    nt.links.new(line, mix.inputs[0])
    nt.links.new(mix.outputs[2], nt.nodes["BSDF"].inputs["Base Color"])
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = .7
    bump.inputs["Distance"].default_value = .004
    nt.links.new(m("SUBTRACT", 1.0, line), bump.inputs["Height"])
    nt.links.new(bump.outputs[0], nt.nodes["BSDF"].inputs["Normal"])


diamond_pattern(pink)


def brim_point(a, t):
    """t 0 at the crown, 1 at the edge. a 0 = +X, -90 deg = front."""
    d = (a + math.pi / 2)                       # 0 at the front
    front = (1 + math.cos(d)) / 2               # 1 at the front, 0 at the back
    R = .152 + .026 * (1 - front) + .018 * math.cos(2 * a) * 1.2
    lobe = max(0.0, math.cos(a - math.radians(205))) ** 6
    R += .040 * lobe                            # the extra lobe at the back left
    r0x, r0y = .104, .118
    rr = t * R
    x = HX + (r0x + rr * .96) * math.cos(a)
    y = HY + (r0y + rr * .94) * math.sin(a)
    rise = .078 * front ** 2 - .060 * (1 - front) ** 1.4 - .018 * math.sin(a * 2 + .6)
    wave = .010 * math.sin(3 * a + 1.1) + .006 * math.sin(7 * a + .4)
    curve = t ** 1.5
    z = Z0 + rise * curve + wave * t * t + .012 * (1 - t) * t
    return Vector((x, y, z))


NA, NR = 144, 22
rings = [[brim_point(2 * math.pi * i / NA, t / (NR - 1)) for i in range(NA)] for t in range(NR)]
brim = mesh_from_rings("Hat_Brim", rings, cap_start=False, cap_end=False, coll=hatc)
bm = bmesh.new()
bm.from_mesh(brim.data)
bm.normal_update()
if sum(f.normal.z for f in bm.faces) < 0:
    bmesh.ops.reverse_faces(bm, faces=bm.faces)
bm.to_mesh(brim.data)
bm.free()
set_mats(brim, brown, under, trim_m)
solid(brim, .004, inner=1, rim=2)
subsurf(brim, 1, 2)

# dark edge binding around the rim
edge = [brim_point(2 * math.pi * i / NA, 1.0) + Vector((0, 0, -.002)) for i in range(NA)]
er = []
for i, p in enumerate(edge):
    t = (edge[(i + 1) % NA] - edge[i - 1]).normalized()
    out = Vector((p.x, p.y, 0)).normalized()
    er.append(ring(p, .0048, .0042, 8, out, t.cross(out).normalized()))
er.append(er[0])
edge_ob = mesh_from_rings("Hat_Brim_Edge", er, cap_start=False, cap_end=False, coll=hatc)
set_mats(edge_ob, trim_m)
subsurf(edge_ob, 1, 1)

# crown: a soft, slightly wrinkled cone whose top bends over to +X
keys = [(0, 0, -.004, .105, .119), (.003, .001, .040, .098, .108), (.010, .001, .090, .080, .086), (.022, .001, .140, .060, .062),
        (.040, .000, .190, .040, .040), (.064, .000, .226, .028, .027), (.100, .000, .232, .018, .017),
        (.138, .000, .208, .009, .009), (.168, .000, .172, .0016, .0016)]
rows = dense(keys, 44)
pts = [Vector((HX + r[0], HY + r[1], Z0 + r[2])) for r in rows]
rings = []
for i, r in enumerate(rows):
    t = (pts[min(i + 1, 43)] - pts[max(i - 1, 0)]).normalized()
    ya = Vector((0, 1, 0))
    xa = ya.cross(t).normalized()
    v = i / 43
    off = (lambda a, vv=v: .0045 * (1 - vv) * math.sin(5 * a + 9 * vv) + .0025 * math.sin(9 * a - 13 * vv))
    rings.append(ring(pts[i], r[3], r[4], 56, xa, ya, 2.0, offset=off))
crown = mesh_from_rings("Hat_Crown", rings, cap_start=False, cap_end=True, coll=hatc)
set_mats(crown, brown)
subsurf(crown, 1, 2)


def band(name, h0, h1, tilt_x, puff=.0085, wrinkle=.0014):
    """A band wrapped around the crown between two heights, following its radii."""
    rows_b = dense([(h0 + (h1 - h0) * k, k) for k in (0, .5, 1)], 7)
    rings_b = []
    for h, k in rows_b:
        # crown size at this height
        best = min(rows, key=lambda r: abs(r[2] - h))
        p = Vector((HX + best[0], HY + best[1], Z0 + h))
        bulge = puff * (.72 + .55 * math.sin(math.pi * k))
        row = []
        for i in range(96):
            a = 2 * math.pi * i / 96
            rr = 1 + wrinkle * math.sin(11 * a + k * 3) / .08
            x = (best[3] + bulge) * rr * math.cos(a)
            y = (best[4] + bulge) * rr * math.sin(a)
            row.append(p + Vector((x, y, x * tilt_x)))
        rings_b.append(row)
    ob = mesh_from_rings(name, rings_b, cap_start=False, cap_end=False, coll=hatc)
    set_mats(ob, pink)
    subsurf(ob, 1, 2)
    return ob


band("Hat_Band_Lower", .022, .058, .10)
band("Hat_Band_Upper", .078, .112, -.24)
result = {"objs": [o.name for o in hatc.objects], "brim_dims": [round(v, 3) for v in brim.dimensions]}
