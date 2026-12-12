"""fixkit: helpers for character face cuts, rigging, and review sheets in Blender.

Load once per Blender session through execute_blender_code:

    exec(open(r"<repo>/.agents/skills/blender-eyes-mouth/scripts/fixkit.py").read())

Every later call (new namespace) gets them back with:

    F = bpy.app.driver_namespace["fix"]

Units are metres. The character faces -Y, +X is the character's left, Z is up.
Textures are numpy arrays (H, W, 4) in Blender pixel order (row 0 = bottom).
"""
import bpy, bmesh, math, os
import numpy as np
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree


# --------------------------------------------------------------------- review

def sheet(dirs, path, center, size, res=(500, 500), show=None, hide=None,
          cam_name="FIX_CAM"):
    """Render orthographic views side by side into one PNG.

    dirs: list of directions from the subject toward the camera, e.g.
          (0,-1,0) front, (0,1,0) back, (1,0,0) her left, (-1,0,0) her right.
    center: point looked at. size: orthographic scale (longer image side, m).
    show: only these object names render. hide: these never render.
    Uses the scene's own engine, world and lights; restores every hide flag."""
    sc = bpy.context.scene
    cam = bpy.data.objects.get(cam_name)
    if cam is None:
        cam = bpy.data.objects.new(cam_name, bpy.data.cameras.new(cam_name))
        sc.collection.objects.link(cam)
    cam.data.type = 'ORTHO'
    cam.data.ortho_scale = size
    cam.data.clip_start, cam.data.clip_end = 0.001, 100.0
    old = (sc.camera, sc.render.resolution_x, sc.render.resolution_y,
           sc.render.resolution_percentage, sc.render.filepath,
           sc.render.image_settings.file_format)
    states = {}
    for o in sc.objects:
        if o.type in {'MESH', 'CURVE', 'CURVES', 'SURFACE', 'META', 'FONT'}:
            states[o.name] = o.hide_render
            vis = (o.name in show) if show is not None else not o.hide_render
            if hide and o.name in hide:
                vis = False
            o.hide_render = not vis
    tiles = []
    try:
        sc.camera = cam
        sc.render.resolution_x, sc.render.resolution_y = res
        sc.render.resolution_percentage = 100
        sc.render.image_settings.file_format = 'PNG'
        tmp = os.path.join(bpy.app.tempdir or os.path.dirname(path), "_fix_tile.png")
        for d in dirs:
            d = Vector(d).normalized()
            cam.location = Vector(center) + d * 5.0
            cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
            sc.render.filepath = tmp
            bpy.ops.render.render(write_still=True)
            im = bpy.data.images.load(tmp)
            tiles.append(np.array(im.pixels[:], dtype=np.float32).reshape(res[1], res[0], 4))
            bpy.data.images.remove(im)
        out = np.concatenate(tiles, axis=1)
        img = bpy.data.images.new("_fix_sheet", out.shape[1], out.shape[0], alpha=True)
        img.pixels.foreach_set(out.ravel())
        img.filepath_raw = path
        img.file_format = 'PNG'
        img.save()
        bpy.data.images.remove(img)
    finally:
        for n, h in states.items():
            if n in bpy.data.objects:
                bpy.data.objects[n].hide_render = h
        (sc.camera, sc.render.resolution_x, sc.render.resolution_y,
         sc.render.resolution_percentage, sc.render.filepath,
         sc.render.image_settings.file_format) = old
    return path


# ---------------------------------------------------------------- texture io

def diffuse_image(obj, key="diffuse"):
    """First image texture node of the object's first material whose image name
    contains `key`."""
    for n in obj.data.materials[0].node_tree.nodes:
        if n.type == 'TEX_IMAGE' and n.image and key in n.image.name:
            return n.image
    raise LookupError(f"no image with '{key}' on {obj.name}")


def load_px(img):
    W, H = img.size
    px = np.empty(W * H * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    return px.reshape(H, W, 4)


def save_px(img, px):
    img.pixels.foreach_set(px.ravel())
    img.update()


def backup_image(img):
    """Keep a packed <name>_orig copy once; returns it."""
    name = img.name + "_orig"
    if name not in bpy.data.images:
        b = img.copy()
        b.name = name
        b.pack()
    return bpy.data.images[name]


def save_all():
    """Pack every edited image, then save the .blend."""
    for im in bpy.data.images:
        if im.is_dirty and im.source in {'FILE', 'GENERATED'}:
            im.pack()
    bpy.ops.wm.save_mainfile()
    return bpy.data.filepath


# ------------------------------------------------------------- face sampling

def face_data(obj, key="diffuse"):
    """(colour (n,3), centre (n,3)) per polygon: the diffuse texel at the
    polygon's UV centre, and the polygon centre in object space."""
    me = obj.data
    px = load_px(diffuse_image(obj, key))
    H, W = px.shape[:2]
    uv = np.empty(len(me.loops) * 2, dtype=np.float32)
    me.uv_layers.active.data.foreach_get('uv', uv)
    uv = uv.reshape(-1, 2)
    ls = np.empty(len(me.polygons), dtype=np.int64); me.polygons.foreach_get('loop_start', ls)
    lt = np.empty(len(me.polygons), dtype=np.int64); me.polygons.foreach_get('loop_total', lt)
    fu = np.add.reduceat(uv, ls, axis=0) / lt[:, None]
    x = np.clip((fu[:, 0] % 1) * W, 0, W - 1).astype(int)
    y = np.clip((fu[:, 1] % 1) * H, 0, H - 1).astype(int)
    cen = np.empty(len(me.polygons) * 3); me.polygons.foreach_get('center', cen)
    return px[y, x, :3], cen.reshape(-1, 3)


def colour_masks(fc):
    """Common masks from face colours: dict of white, whiteish, red, dark."""
    mx = fc.max(1); mn = fc.min(1); sat = (mx - mn) / np.maximum(mx, 1e-4)
    return dict(
        white=(mx > 0.55) & (sat < 0.2),
        whiteish=(mx > 0.45) & (sat < 0.3),
        red=(fc[:, 0] > 0.15) & (fc[:, 0] > 2 * fc[:, 1]),
        dark=mx < 0.2,
        sat=sat, mx=mx)


def tri_data(obj):
    """Loop triangles: uv (n,3,2), positions (n,3,3), normal (n,3), polygon index."""
    me = obj.data
    me.calc_loop_triangles()
    lt = me.loop_triangles; n = len(lt)
    li = np.empty(n * 3, dtype=np.int64); lt.foreach_get('loops', li); li = li.reshape(-1, 3)
    vi = np.empty(n * 3, dtype=np.int64); lt.foreach_get('vertices', vi); vi = vi.reshape(-1, 3)
    pi = np.empty(n, dtype=np.int64); lt.foreach_get('polygon_index', pi)
    uv = np.empty(len(me.loops) * 2, dtype=np.float32)
    me.uv_layers.active.data.foreach_get('uv', uv); uv = uv.reshape(-1, 2)
    co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
    nr = np.empty(n * 3); lt.foreach_get('normal', nr); nr = nr.reshape(-1, 3)
    return uv[li], co[vi], nr, pi


# ------------------------------------------------------------------ painting

def _splat(px, tuv, pad, per_k):
    H, W = px.shape[:2]
    P = tuv * np.array([W, H])
    e = np.maximum.reduce([np.linalg.norm(P[:, 0] - P[:, 1], axis=1),
                           np.linalg.norm(P[:, 1] - P[:, 2], axis=1),
                           np.linalg.norm(P[:, 2] - P[:, 0], axis=1)])
    ks = np.clip(np.ceil(e * 1.5 + 2), 3, 400).astype(int)
    c = P.mean(1, keepdims=True); d = P - c
    ln = np.linalg.norm(d, axis=2, keepdims=True)
    P = c + d * (1 + pad / np.maximum(ln, 1e-6))   # grow by `pad` px to cover seams
    for k in np.unique(ks):
        sel = np.where(ks == k)[0]
        i, j = np.meshgrid(np.arange(k + 1), np.arange(k + 1)); m = (i + j) <= k
        a = i[m] / k; b = j[m] / k; g = 1 - a - b
        S = (P[sel, 0][:, None, :] * a[None, :, None] + P[sel, 1][:, None, :] * b[None, :, None]
             + P[sel, 2][:, None, :] * g[None, :, None])
        x = np.clip(S[..., 0].astype(int), 0, W - 1).ravel()
        y = np.clip(S[..., 1].astype(int), 0, H - 1).ravel()
        per_k(sel, a, b, g, x, y, S.shape[1])


def raster(px, tuv, colors, pad=1.0):
    """Fill triangles (uv (n,3,2)) with one colour each (n,3)."""
    def put(sel, a, b, g, x, y, ns):
        cc = np.repeat(colors[sel], ns, axis=0)
        px[y, x, :3] = cc
    _splat(px, tuv, pad, put)


def raster_fn(px, tuv, tco, fn, pad=1.0):
    """Paint each texel with fn(world_pos (m,3), tri_index (m,), current (m,3))
    -> new colour (m,3). World position is interpolated over the triangle, so a
    rule like 'trim below hem + 16 mm' draws a smooth line."""
    def put(sel, a, b, g, x, y, ns):
        X = (tco[sel, 0][:, None, :] * a[None, :, None] + tco[sel, 1][:, None, :] * b[None, :, None]
             + tco[sel, 2][:, None, :] * g[None, :, None]).reshape(-1, 3)
        fi = np.repeat(sel, ns)
        px[y, x, :3] = fn(X, fi, px[y, x, :3])
    _splat(px, tuv, pad, put)


def uv_mask(obj, H, W, sel=None):
    """Boolean (H,W) mask of the texels this object (or triangle subset) uses."""
    tuv = tri_data(obj)[0]
    if sel is not None:
        tuv = tuv[sel]
    m = np.zeros((H, W, 4), np.float32)
    raster(m, tuv, np.ones((len(tuv), 3)), pad=1.5)
    return m[..., 0] > 0.5


def _lum(c):
    return c[..., 0] * 0.2126 + c[..., 1] * 0.7152 + c[..., 2] * 0.0722


def recolor_skin(img, objs, skin=(0.96, 0.78, 0.68), ref=(0.996, 0.965, 0.882),
                 source=None, only_yellowish=True):
    """Recolour skin texels of `objs` (names) in `img` to one tone, keeping shading
    as sqrt(lum/lum(ref)). only_yellowish limits it to bright, low-saturation,
    yellowish texels (a face atlas also holds eyes and brows); False recolours
    the whole UV island (hands). source: image to read from (the _orig backup)."""
    px = load_px(img); src = load_px(source) if source else px.copy()
    H, W = px.shape[:2]; S = np.array(skin); c = src[..., :3]
    m = np.zeros((H, W), bool)
    for n in objs:
        m |= uv_mask(bpy.data.objects[n], H, W)
    new = S * np.clip(np.sqrt(_lum(c) / _lum(np.array(ref))), 0, 1.1)[..., None]
    if only_yellowish:
        mx = c.max(-1); sat = (mx - c.min(-1)) / np.maximum(mx, 1e-4)
        yel = (c[..., 0] + c[..., 1]) / 2 - c[..., 2]
        w = (np.clip((yel - 0.025) / 0.03, 0, 1) * np.clip((mx - 0.55) / 0.1, 0, 1)
             * np.clip((0.4 - sat) / 0.1, 0, 1) * m)[..., None]
        px[..., :3] = np.where(m[..., None], c * (1 - w) + new * w, px[..., :3])
    else:
        px[..., :3] = np.where(m[..., None], new, px[..., :3])
    save_px(img, px)


# ------------------------------------------------------------ mesh selection

def split_faces(obj, mask, name):
    """New object `name` with only the faces where mask is True (same material)."""
    c = obj.copy(); c.data = obj.data.copy(); c.name = name; c.data.name = name
    for col in obj.users_collection:
        col.objects.link(c)
        break
    delete_faces(c, ~np.asarray(mask))
    return c


def delete_faces(obj, mask):
    """Delete faces where mask is True, then loose verts."""
    bm = bmesh.new(); bm.from_mesh(obj.data); bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.faces[i] for i in np.where(mask)[0]], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(obj.data); bm.free()


def tube_coords(cen, a, b):
    """Position along the segment a->b (t, metres from a), distance from it
    (perp) and segment length L, for points cen (n,3)."""
    a = np.asarray(a, float); b = np.asarray(b, float)
    d = b - a; L = np.linalg.norm(d); d = d / L
    v = cen - a; t = v @ d
    perp = np.linalg.norm(v - np.outer(t, d), axis=1)
    return t, perp, L


def slice_extent(obj, axis, value, tol=0.005):
    """x/y/z min-max of the vertices whose `axis` (0,1,2) is within tol of value."""
    me = obj.data
    a = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', a); a = a.reshape(-1, 3)
    s = a[np.abs(a[:, axis] - value) < tol]
    if not len(s):
        return None
    return {k: [round(float(s[:, i].min()), 4), round(float(s[:, i].max()), 4)]
            for i, k in enumerate("xyz")}


def bone_heads(arm, filt=None):
    """{bone: (head, tail)} in world space."""
    mw = arm.matrix_world
    return {b.name: (tuple(mw @ b.head_local), tuple(mw @ b.tail_local))
            for b in arm.data.bones if not filt or any(f in b.name for f in filt)}


# ------------------------------------------------------------------- lofting

def catmull(P, sub):
    """Catmull-Rom through tuples P (any length), `sub` samples per span."""
    P = [np.array(p, float) for p in P]; out = []
    for i in range(len(P) - 1):
        p0 = P[max(i - 1, 0)]; p1 = P[i]; p2 = P[i + 1]; p3 = P[min(i + 2, len(P) - 1)]
        for k in range(sub):
            t = k / sub
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                              + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    out.append(P[-1]); return out


def ring_t(N, z, a, yf, yb, e, tilt=0.0):
    """Super-ellipse ring at height z: half width a, front y yf, back y yb,
    exponent e (2 = ellipse, higher = boxier), tilt lowers the front by tilt m."""
    c = (yf + yb) / 2; b = (yb - yf) / 2; pts = []
    for k in range(N):
        th = 2 * math.pi * k / N; co = math.cos(th); si = math.sin(th)
        cx = math.copysign(abs(co) ** (2 / e), co); sy = math.copysign(abs(si) ** (2 / e), si)
        pts.append(Vector((a * cx, c - b * sy, z - tilt * (((si + 1) / 2) ** 1.5))))
    return pts


def build_loft(name, secs, N=40, sub=4, mat=None, extra=None, collection=None):
    """Loft rings through sections (z, a, y_front, y_back, exponent, tilt) into
    mesh object `name` (replaced if it exists), with UVs u=around, v=along.
    extra(bm) may add more geometry (arms) before UVs and normals."""
    S = catmull(secs, sub); bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in ring_t(N, *s)] for s in S]
    for i in range(len(vs) - 1):
        for k in range(N):
            bm.faces.new((vs[i][k], vs[i][(k + 1) % N], vs[i + 1][(k + 1) % N], vs[i + 1][k]))
    if extra:
        extra(bm)
    uvl = bm.loops.layers.uv.new('UVMap'); nr = len(vs)
    idx = {v: (i, k) for i, r in enumerate(vs) for k, v in enumerate(r)}
    for f in bm.faces:
        if not all(l.vert in idx for l in f.loops):
            continue
        ks = [idx[l.vert][1] for l in f.loops]; wrap = max(ks) - min(ks) > 1
        for l in f.loops:
            i, k = idx[l.vert]
            l[uvl].uv = ((N if wrap and k == 0 else k) / N, i / (nr - 1))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons:
        p.use_smooth = True
    ob = bpy.data.objects.get(name)
    if ob:
        old = ob.data; ob.data = me; bpy.data.meshes.remove(old); me.name = name
    else:
        ob = bpy.data.objects.new(name, me)
        (collection or bpy.context.scene.collection).objects.link(ob)
    if mat:
        me.materials.append(mat)
    return ob


def tube_arm(bm, sections, side=1, N=32, cap_end=True):
    """Add an arm tube to bm through (x, y, z, ry, rz) sections (x for the left
    side; side=-1 mirrors). Ends capped so it can sit inside the hand."""
    P = catmull([(x * side, y, z, ry, rz) for x, y, z, ry, rz in sections], 4); rr = []
    for x, y, z, ry, rz in P:
        r = [Vector((x, y + ry * math.cos(2 * math.pi * k / N), z + rz * math.sin(2 * math.pi * k / N)))
             for k in range(N)]
        rr.append(r if side > 0 else list(reversed(r)))
    vs = [[bm.verts.new(p) for p in r] for r in rr]
    for i in range(len(vs) - 1):
        for k in range(N):
            bm.faces.new((vs[i][k], vs[i][(k + 1) % N], vs[i + 1][(k + 1) % N], vs[i + 1][k]))
    if cap_end:
        bm.faces.new(vs[-1])


# ------------------------------------------------------------------- weights

def _seg_dist(P, a, b):
    d = b - a; L2 = max(d @ d, 1e-9)
    t = np.clip(((P - a) @ d) / L2, 0, 1)
    return np.linalg.norm(P - (a + np.outer(t, d)), axis=1)


def auto_weights(ob, arm, bones, p=6, top=3):
    """Inverse-distance-to-bone weights (power p, best `top` bones), Left* bones
    blocked on x<-1 cm and Right* on x>1 cm. Replaces vertex groups, adds an
    Armature modifier at the top of the stack and parents to the rig."""
    mw = arm.matrix_world
    B = {b.name: (np.array(mw @ b.head_local), np.array(mw @ b.tail_local)) for b in arm.data.bones}
    me = ob.data
    P = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', P)
    M = np.array(ob.matrix_world)
    P = (M[:3, :3] @ P.reshape(-1, 3).T).T + M[:3, 3]
    D = np.stack([_seg_dist(P, *B[b]) for b in bones], 1)
    for j, b in enumerate(bones):
        if b.startswith('Left'): D[P[:, 0] < -0.01, j] = 1e3
        if b.startswith('Right'): D[P[:, 0] > 0.01, j] = 1e3
    W = 1.0 / np.maximum(D, 1e-4) ** p
    np.put_along_axis(W, np.argsort(-W, 1)[:, top:], 0, 1)
    W /= W.sum(1, keepdims=True)
    ob.vertex_groups.clear()
    for j, b in enumerate(bones):
        vg = ob.vertex_groups.new(name=b)
        for i in np.where(W[:, j] > 0.002)[0]:
            vg.add([int(i)], float(W[i, j]), 'REPLACE')
    for m in [m for m in ob.modifiers if m.type == 'ARMATURE']:
        ob.modifiers.remove(m)
    md = ob.modifiers.new('Armature', 'ARMATURE'); md.object = arm
    ob.modifiers.move(ob.modifiers.find(md.name), 0)
    if ob.parent != arm:
        keep = ob.matrix_world.copy(); ob.parent = arm; ob.matrix_world = keep


def rot_world(arm, bname, axis, deg):
    """Rotate a pose bone about a WORLD axis (for pose tests)."""
    b = arm.pose.bones[bname]; b.rotation_mode = 'QUATERNION'
    M = arm.matrix_world @ b.bone.matrix_local
    ax = (M.to_3x3().inverted() @ Vector(axis)).normalized()
    b.rotation_quaternion = Quaternion(ax, math.radians(deg)) @ b.rotation_quaternion


def reset_pose(arm, props=()):
    for b in arm.pose.bones:
        b.rotation_mode = 'QUATERNION'; b.rotation_quaternion = (1, 0, 0, 0)
        b.location = (0, 0, 0); b.scale = (1, 1, 1)
    for k in props:
        arm[k] = 0.0
    bpy.context.view_layer.update()


def stretched_edges(obj, factor=3.0, min_len=0.003):
    """Edges whose deformed length is > factor x rest length (after posing the
    rig). Returns their count and up to 15 vertex pairs."""
    me = obj.data
    dg = bpy.context.evaluated_depsgraph_get(); ev = obj.evaluated_get(dg); em = ev.to_mesh()
    P0 = np.array([v.co[:] for v in me.vertices]); P1 = np.array([v.co[:] for v in em.vertices])
    ev.to_mesh_clear()
    if len(P0) != len(P1):
        return {"error": "modifier changes vertex count"}
    ed = np.array([e.vertices[:] for e in me.edges])
    l0 = np.linalg.norm(P0[ed[:, 0]] - P0[ed[:, 1]], axis=1)
    l1 = np.linalg.norm(P1[ed[:, 0]] - P1[ed[:, 1]], axis=1)
    bad = np.where((l1 > l0 * factor) & (l1 > min_len))[0]
    return {"count": int(len(bad)), "pairs": ed[bad[:15]].tolist()}


# --------------------------------------------------------------------- mouth

def rip_lip(obj, XC, Z0, HW, region_w=0.034, region_h=0.014, eps=3e-5):
    """Open a closed painted mouth: merge doubles, subdivide the mouth area twice,
    bisect at z=Z0 and duplicate the cut verts within |x-XC|<HW for the faces
    below (UVs kept). Corners stay joined. Stores obj['lip_upper'/'lip_lower'].
    Never use bmesh.ops.split_edges here: it tears both sides."""
    me = obj.data
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.00005)

    def region(w, h):
        return [f for f in bm.faces if (lambda c: abs(c.x - XC) < w and abs(c.z - Z0) < h and c.y < -0.17)(f.calc_center_median())]
    for _ in range(2):
        es = list({e for f in region(region_w, region_h) for e in f.edges})
        bmesh.ops.subdivide_edges(bm, edges=es, cuts=1, use_grid_fill=True)
    bmesh.ops.triangulate(bm, faces=region(region_w, region_h))
    fs = region(region_w - 0.004, region_h - 0.004)
    geom = list({v for f in fs for v in f.verts}) + list({e for f in fs for e in f.edges}) + fs
    bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, Z0), plane_no=(0, 0, 1), dist=eps)
    cut = [v for v in bm.verts if abs(v.co.z - Z0) < eps * 2 and abs(v.co.x - XC) < HW and v.co.y < -0.17]
    for v in cut:
        v.co.z = Z0
    dup = {}; lower = set()
    for v in cut:
        below = [f for f in v.link_faces if f.calc_center_median().z < Z0 - 1e-6]
        if below:
            dup[v] = bm.verts.new(v.co); lower.update(below)
    uvl = bm.loops.layers.uv.active
    for f in list(lower):
        vs = [dup.get(l.vert, l.vert) for l in f.loops]
        uvs = [l[uvl].uv.copy() for l in f.loops]
        mat, sm = f.material_index, f.smooth
        bm.faces.remove(f)
        nf = bm.faces.new(vs); nf.material_index = mat; nf.smooth = sm
        for l, uv in zip(nf.loops, uvs):
            l[uvl].uv = uv
    bm.normal_update(); bm.verts.index_update()
    obj['lip_upper'] = [v.index for v in dup.keys()]
    obj['lip_lower'] = [v.index for v in dup.values()]
    bm.to_mesh(me); bm.free()
    return len(dup)


def jaw_weight(co, XC, Z0, HW):
    """Jaw share 0..1 for head vertices co (n,3): elliptical lower lip so the
    corners do not tear, 9 mm rise below the lip, soft fade outside the mouth."""
    x, y, z = co.T; dx = np.abs(x - XC)
    wl = np.sqrt(np.clip(1 - (dx / HW) ** 2, 0, 1))
    band = 0.0035 + 0.5 * np.maximum(dx - HW, 0)
    w = np.where(dx < HW, wl + (1 - wl) * np.clip((Z0 - z) / 0.009, 0, 1),
                 np.clip((Z0 - z) / band, 0, 1))
    w[z >= Z0 - 1e-6] = 0
    w *= np.clip((0.075 - dx) / 0.03, 0, 1) * np.clip((-0.095 - y) / 0.04, 0, 1) * np.clip((z - 1.512) / 0.012, 0, 1)
    return w


# ---------------------------------------------------------------------- eyes

def almond_outline(cx, cz, A=0.0295, BT=0.0158, BB=0.0130, n=96):
    """(x, z) points of an anime almond eye opening centred at (cx, cz)."""
    pts = []
    for i in range(n):
        th = 2 * math.pi * i / n; u = math.cos(th)
        if math.sin(th) >= 0:
            z = cz + BT * max(0, 1 - u * u) ** 0.55 * (1 - 0.10 * u)
        else:
            z = cz - BB * max(0, 1 - u * u) ** 0.8
        pts.append((cx + A * u, z))
    return pts


def almond_cutter(eyes, y_front=-0.232, y_back=-0.168, name="_eyecut", **kw):
    """Closed prism through the almond outlines of eyes {key: (cx, cz)}."""
    bm = bmesh.new()
    for cx, cz in eyes.values():
        pts = almond_outline(cx, cz, **kw); N = len(pts)
        f = [bm.verts.new((x, y_front, z)) for x, z in pts]
        b = [bm.verts.new((x, y_back, z)) for x, z in pts]
        for i in range(N):
            j = (i + 1) % N; bm.faces.new((f[i], f[j], b[j], b[i]))
        bm.faces.new(f); bm.faces.new(list(reversed(b)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    ob.hide_render = True
    return ob


def cut_eyes(head, eyes, **kw):
    """Boolean DIFFERENCE (Exact) of the almond cutter from the head, applied.
    Clears the head's shape keys first (a Boolean cannot be applied with them):
    re-add mouth shape keys afterwards."""
    if head.data.shape_keys:
        head.shape_key_clear()
    cut = almond_cutter(eyes, **kw)
    mod = head.modifiers.new('EyeCut', 'BOOLEAN')
    mod.operation = 'DIFFERENCE'; mod.solver = 'EXACT'; mod.object = cut
    if hasattr(mod, 'use_hole_tolerant'):
        mod.use_hole_tolerant = True
    head.modifiers.move(head.modifiers.find('EyeCut'), 0)
    for o in bpy.context.selected_objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = head; head.select_set(True)
    with bpy.context.temp_override(object=head, active_object=head):
        bpy.ops.object.modifier_apply(modifier='EyeCut')
    me = cut.data; bpy.data.objects.remove(cut); bpy.data.meshes.remove(me)


def rim_depths(head, cx, cz, step_deg=30, **kw):
    """Ray-cast the head from the front at the almond outline every step_deg;
    returns [(x, y, z)] of the rim (missing rays skipped)."""
    me = head.data
    bvh = BVHTree.FromPolygons([v.co.copy() for v in me.vertices], [tuple(p.vertices) for p in me.polygons])
    pts = almond_outline(cx, cz, n=int(360 / step_deg), **kw); out = []
    for x, z in pts:
        # step 0.6 mm outward from the centre so the ray hits the rim, not the hole
        d = Vector((x - cx, 0, z - cz)).normalized() * 0.0006
        hit = bvh.ray_cast(Vector((x + d.x, -0.5, z + d.z)), Vector((0, 1, 0)))
        if hit[0]:
            out.append(tuple(hit[0]))
    return out


def fit_eye_sphere(rim, clearance=0.0015, radii=(0.026, 0.07, 0.002)):
    """Sphere (centre, radius, axis) behind the rim points (n,3): every point at
    least `clearance` outside, smallest mean gap. Densify rim first (>= 36 pts)."""
    rim = np.asarray(rim, float); G = rim.mean(0); best = None
    for R in np.arange(*radii):
        for dx in np.arange(-0.016, 0.0161, 0.002):
            for dz in np.arange(-0.010, 0.0101, 0.002):
                for yc in np.arange(G[1] + 0.004, G[1] + 0.09, 0.0005):
                    c = np.array([G[0] + dx, yc, G[2] + dz])
                    d = np.linalg.norm(rim - c, axis=1) - R
                    if d.min() >= clearance:
                        score = d.mean() + 0.3 * d.max()
                        if best is None or score < best[0]:
                            best = (score, R, c.copy(), d.mean(), d.max())
                        break
    _, R, c, mean, mx = best
    axis = (G - c) / np.linalg.norm(G - c)
    return dict(c=c.tolist(), R=float(R), axis=axis.tolist(), mean_gap=float(mean), max_gap=float(mx))


def eye_frame(fit):
    """(centre, axis, ex, ez, R) Vectors from a fit_eye_sphere result."""
    c = Vector(fit['c']); ax = Vector(fit['axis']).normalized()
    ex = Vector((1, 0, 0)); ex = (ex - ax * ex.dot(ax)).normalized()
    ez = ax.cross(ex).normalized()
    if ez.z < 0:
        ez = -ez
    return c, ax, ex, ez, fit['R']


def rim_walls(head, eyes, frames, lash_mat, rim_mat, top_mat):
    """Two extrusions of each eye-hole boundary: a 0.9 mm lip toward the eye
    centre (lash on the upper half) and a wall onto the eyeball sphere at
    R + 2.2 mm. frames: {key: eye_frame(...)}. Materials must be on the head."""
    me = head.data
    names = [m.name for m in me.materials]
    sL, sR, sT = names.index(lash_mat), names.index(rim_mat), names.index(top_mat)
    bm = bmesh.new(); bm.from_mesh(me)
    for k, (cx, cz) in eyes.items():
        c, ax, ex, ez, R = frames[k]
        bv = set(v for v in bm.verts if v.is_boundary and v.co.y < -0.16
                 and ((v.co.x - cx) / 0.034) ** 2 + ((v.co.z - cz) / 0.02) ** 2 < 1)
        be = [e for e in bm.edges if e.is_boundary and all(x in bv for x in e.verts)]
        r = bmesh.ops.extrude_edge_only(bm, edges=be)
        nv = [g for g in r['geom'] if isinstance(g, bmesh.types.BMVert)]
        for v in nv:
            v.co += (c - v.co).normalized() * 0.0009
        for g in r['geom']:
            if isinstance(g, bmesh.types.BMFace):
                g.material_index = sL if g.calc_center_median().z > cz + 0.004 else sR; g.smooth = True
        ne = [g for g in r['geom'] if isinstance(g, bmesh.types.BMEdge) and all(x in nv for x in g.verts)]
        r2 = bmesh.ops.extrude_edge_only(bm, edges=ne); tgt = R + 0.0022
        for g in r2['geom']:
            if isinstance(g, bmesh.types.BMVert):
                d = g.co - c
                g.co = c + d.normalized() * tgt if d.length > tgt else g.co + (c - g.co).normalized() * 0.0004
            elif isinstance(g, bmesh.types.BMFace):
                g.material_index = sT if g.calc_center_median().z > cz + 0.004 else sR; g.smooth = True
    bm.normal_update(); bm.to_mesh(me); bm.free()
    hg = head.vertex_groups.get('Head')
    if hg:
        for v in me.vertices:
            if not v.groups:
                hg.add([v.index], 1.0, 'REPLACE')


def eye_bones(arm, frames, parent='Head', target_dist=0.55):
    """Eye_<k>, Eyelid_<k> at each eyeball centre along its axis, Eye_Target and
    Eye_Target_<k> in front, Damped Track from each eye to its target."""
    for o in bpy.context.selected_objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = arm; arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones; inv = arm.matrix_world.inverted()

    def mk(name, h, t, par, deform=True, up=None):
        b = eb.get(name) or eb.new(name)
        b.head = inv @ h; b.tail = inv @ t; b.parent = eb[par]; b.use_deform = deform
        if up is not None:
            b.align_roll(arm.matrix_world.inverted().to_3x3() @ up)
        return b
    tgt = []
    for k, (c, ax, ex, ez, R) in frames.items():
        mk('Eye_' + k, c, c + ax * 0.035, parent, up=ez)
        mk('Eyelid_' + k, c, c + ax * 0.025, parent, up=ez)
        tgt.append((k, c + ax * target_dist, ax))
    mid = sum((p for _, p, _ in tgt), Vector()) / len(tgt)
    mk('Eye_Target', mid, mid + Vector((0, -0.04, 0)), parent, deform=False)
    for k, p, ax in tgt:
        mk('Eye_Target_' + k, p, p + ax * 0.02, 'Eye_Target', deform=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    for k in frames:
        pb = arm.pose.bones['Eye_' + k]
        for c in list(pb.constraints):
            pb.constraints.remove(c)
        con = pb.constraints.new('DAMPED_TRACK'); con.target = arm
        con.subtarget = 'Eye_Target_' + k; con.track_axis = 'TRACK_Y'


def add_prop(arm, name, desc="Face control"):
    arm[name] = 0.0
    arm.id_properties_ui(name).update(min=0.0, max=1.0, soft_min=0.0, soft_max=1.0, description=desc)


def prop_driver(owner, path, index, arm, names, expr):
    """Scripted driver on owner.path[index] reading rig props `names`."""
    if index is None:
        owner.driver_remove(path); fc = owner.driver_add(path)
    else:
        owner.driver_remove(path, index); fc = owner.driver_add(path, index)
    d = fc.driver; d.type = 'SCRIPTED'
    for n in names:
        v = d.variables.new(); v.name = n; v.type = 'SINGLE_PROP'
        v.targets[0].id_type = 'OBJECT'; v.targets[0].id = arm; v.targets[0].data_path = f'["{n}"]'
    d.expression = expr
    return fc


# -------------------------------------------------------------------- safety

def restore_mesh(obj, blend_path, mesh_name):
    """Swap obj's mesh for `mesh_name` loaded from the untouched backup .blend,
    keeping the current material list. Vertex groups by name still apply."""
    with bpy.data.libraries.load(blend_path, link=False) as (src, dst):
        dst.meshes = [mesh_name]
    new = dst.meshes[0]; old = obj.data; mats = list(old.materials)
    obj.data = new; new.materials.clear()
    for m in mats:
        new.materials.append(m)
    bpy.data.meshes.remove(old); new.name = obj.name
    return new


_FIX_NAMES = (
    'sheet', 'diffuse_image', 'load_px', 'save_px', 'backup_image', 'save_all', 'face_data',
    'colour_masks', 'tri_data', 'raster', 'raster_fn', 'uv_mask', 'recolor_skin', 'split_faces',
    'delete_faces', 'tube_coords', 'slice_extent', 'bone_heads', 'catmull', 'ring_t', 'build_loft',
    'tube_arm', 'auto_weights', 'rot_world', 'reset_pose', 'stretched_edges', 'rip_lip', 'jaw_weight',
    'almond_outline', 'almond_cutter', 'cut_eyes', 'rim_depths', 'fit_eye_sphere', 'eye_frame',
    'rim_walls', 'eye_bones', 'add_prop', 'prop_driver', 'restore_mesh')
bpy.app.driver_namespace["fix"] = {k: globals()[k] for k in _FIX_NAMES}
