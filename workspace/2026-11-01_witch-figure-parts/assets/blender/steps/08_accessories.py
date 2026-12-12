# Accessories as separate objects: hat chain and teardrop charm, hair clasp and
# the two shoulder strap bows.
accc = clear_coll("ACCESSORIES")
gold = bpy.data.materials.get("Gold") or pbr("Gold", "#C9A765", rough=.32, metal=1.0)
teal = bpy.data.materials["Blouse_Satin"]
Z0, HX, HY = 1.472, 0.0, 0.006

# chain: a small ring at the bent tip, then one strand down to the brim edge
tip = Vector((HX + .150, HY, Z0 + .188))
_ev = bpy.data.objects["Hat_Brim_Edge"].data.vertices
_target = Vector((.20, -.145, 0)).normalized()
_bv = max(_ev, key=lambda v: Vector((v.co.x, v.co.y, 0)).normalized().dot(_target) + v.co.length * 1e-3)
brim_edge = (_bv.co.x, _bv.co.y, _bv.co.z)
ring_top = loft_path("Hat_Chain_Ring", [(tip.x + .0055 * math.cos(a), tip.y, tip.z - .006 + .0055 * math.sin(a))
                                        for a in (2 * math.pi * i / 16 for i in range(17))],
                     [(.0009, .0009)] * 17, n=6, up=(0, 1, 0), coll=accc, cap_start=False, cap_end=False)
set_mats(ring_top, gold)
_m = lambda k, dz: (tip.x + (brim_edge[0] - tip.x) * k, tip.y + (brim_edge[1] - tip.y) * k, tip.z + (brim_edge[2] - tip.z) * k + dz)
path = dense([(tip.x, tip.y, tip.z - .012), _m(.33, -.012), _m(.66, -.006), brim_edge], 40)
chain = chain_links("Hat_Chain", path, accc)
set_mats(chain, gold)

# open-frame teardrop charm under the chain
cx, cy, cz = brim_edge[0], brim_edge[1], brim_edge[2] - .006
frame = []
for i in range(25):
    a = 2 * math.pi * i / 24
    k = (1 - math.sin(a)) / 2
    w = .0105 * math.cos(a) * (.45 + .55 * k)
    z = cz - .012 + .012 * math.sin(a) * (1.25 if math.sin(a) > 0 else 1.0)
    frame.append((cx + w, cy, z))
charm = loft_path("Hat_Charm", frame, [(.0012, .0016)] * 25, n=8, up=(0, -1, 0), coll=accc, cap_start=False, cap_end=False)
set_mats(charm, gold)
subsurf(charm, 1, 2)

# barrel hair clasp with a relief band around the tied lock
CX, CY, CZ = .076, -.078, 1.238
rows = dense([(.011, .0072), (.008, .0088), (.003, .0094), (-.003, .0094), (-.008, .0088), (-.011, .0072)], 22)
rings = []
for i, (dz, r) in enumerate(rows):
    v = i / 21
    off = (lambda a, vv=v: .0011 * math.sin(10 * a) * math.sin(math.pi * vv) + .0007 * math.sin(math.pi * vv * 6))
    rings.append(ring((CX, CY, CZ + dz), r, r * .88, 48, offset=off))
clasp = mesh_from_rings("Hair_Clasp", rings, cap_start=False, cap_end=False, coll=accc)
set_mats(clasp, gold)
solid(clasp, .0012)
subsurf(clasp, 1, 2)

# one strap bow on top of each shoulder, two loops and two short tails
yoke = bpy.data.objects["Body_Neck_Shoulders"]
for side, nm in ((1, "L"), (-1, "R")):
    hit = ray_on(yoke, (side * .074, -.006, 2), (0, 0, -1))
    z = hit[0].z if hit else 1.24
    b = make_bow(f"Bow_Strap_{nm}", .046, teal, accc, tail=.95, thick=.0009)
    place(b, (side * .074, -.012, z + .012), (math.radians(16), 0, 0))
result = {"objs": [o.name for o in accc.objects]}
