"""Signed-distance modelling helpers shared by 02_body.py and 03_head_and_face.py.

Forms are numpy SDFs blended with smooth-min; build_sdf_mesh() samples the field
into an OpenVDB level set, meshes it with convertToQuads and decimates it.
Units: metres, -Y = front, +X = character's left. Symmetric parts are evaluated
at a smoothed |x| so the midline has no crease. exec() after charkit.py.
"""
import bpy, bmesh, math
import numpy as np
import openvdb

F = np.float32

def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
    return b * (1.0 - h) + a * h - k * h * (1.0 - h)

def smax(a, b, k):
    return -smin(-a, -b, k)

def hermite(keys_u, vals, u):
    """C1 cubic Hermite through (keys_u, vals) evaluated at array u."""
    ku = np.asarray(keys_u, F); kv = np.asarray(vals, F)
    n = len(ku)
    m = np.empty(n, F)
    m[1:-1] = (kv[2:] - kv[:-2]) / (ku[2:] - ku[:-2])
    m[0] = (kv[1] - kv[0]) / (ku[1] - ku[0])
    m[-1] = (kv[-1] - kv[-2]) / (ku[-1] - ku[-2])
    i = np.clip(np.searchsorted(ku, u) - 1, 0, n - 2)
    u0, u1 = ku[i], ku[i + 1]
    h = u1 - u0
    t = np.clip((u - u0) / h, 0.0, 1.0)
    t2, t3 = t * t, t * t * t
    out = ((2 * t3 - 3 * t2 + 1) * kv[i] + (t3 - 2 * t2 + t) * h * m[i]
           + (-2 * t3 + 3 * t2) * kv[i + 1] + (t3 - t2) * h * m[i + 1])
    return np.where(u < ku[0], kv[0], np.where(u > ku[-1], kv[-1], out))

def profile(u, A, B, keys, cap=0.012):
    """Superellipse cross-sections along an axis.
    u: axis coordinate, A/B: the two cross coordinates (broadcastable).
    keys rows: (u, cA, cB, rA, rB_neg, rB_pos, power)."""
    K = np.asarray(keys, F)
    cA, cB, rA, rBn, rBp, pw = (hermite(K[:, 0], K[:, j], u) for j in range(1, 7))
    a = A - cA
    b = B - cB
    rB = np.where(b < 0, rBn, rBp)
    r = np.sqrt(a * a + b * b) + 1e-9
    ca = np.abs(a) / r
    sb = np.abs(b) / r
    R = 1.0 / ((ca / rA) ** pw + (sb / rB) ** pw + 1e-12) ** (1.0 / pw)
    du = 0.003   # slope correction keeps the field close to a true distance
    rm = lambda uu: (hermite(K[:, 0], K[:, 4], uu) + hermite(K[:, 0], K[:, 5], uu)
                     + 2 * hermite(K[:, 0], K[:, 3], uu)) * 0.25
    slope = (rm(u + du) - rm(u - du)) / (2 * du)
    d = (r - R) / np.sqrt(1.0 + slope * slope)
    d = smax(d, u - K[-1, 0], cap)
    d = smax(d, K[0, 0] - u, cap)
    return d

def ellipsoid(X, Y, Z, c, r, yaw=0.0, pitch=0.0):
    px, py, pz = X - c[0], Y - c[1], Z - c[2]
    if yaw:
        cy, sy = math.cos(yaw), math.sin(yaw)
        px, py = cy * px + sy * py, -sy * px + cy * py
    if pitch:
        cp, sp = math.cos(pitch), math.sin(pitch)
        py, pz = cp * py + sp * pz, -sp * py + cp * pz
    k0 = np.sqrt((px / r[0]) ** 2 + (py / r[1]) ** 2 + (pz / r[2]) ** 2)
    k1 = np.sqrt((px / r[0] ** 2) ** 2 + (py / r[1] ** 2) ** 2 + (pz / r[2] ** 2) ** 2)
    return k0 * (k0 - 1.0) / (k1 + 1e-9)

def capsule(X, Y, Z, a, b, ra, rb):
    """Tapered capsule from a (radius ra) to b (radius rb)."""
    bax, bay, baz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
    l2 = bax * bax + bay * bay + baz * baz
    pax, pay, paz = X - a[0], Y - a[1], Z - a[2]
    t = np.clip((pax * bax + pay * bay + paz * baz) / l2, 0.0, 1.0)
    dx, dy, dz = pax - bax * t, pay - bay * t, paz - baz * t
    return np.sqrt(dx * dx + dy * dy + dz * dz) - (ra + (rb - ra) * t)

def chain(X, Y, Z, pts, radii):
    d = None
    for i in range(len(pts) - 1):
        s = capsule(X, Y, Z, pts[i], pts[i + 1], radii[i], radii[i + 1])
        d = s if d is None else np.minimum(d, s)
    return d

def round_box(X, Y, Z, c, b, r):
    qx = np.abs(X - c[0]) - b[0] + r
    qy = np.abs(Y - c[1]) - b[1] + r
    qz = np.abs(Z - c[2]) - b[2] + r
    out = np.sqrt(np.maximum(qx, 0) ** 2 + np.maximum(qy, 0) ** 2 + np.maximum(qz, 0) ** 2)
    return out + np.minimum(np.maximum(qx, np.maximum(qy, qz)), 0) - r

def ramp(v, v0, v1, k0, k1):
    t = np.clip((v - v0) / (v1 - v0), 0.0, 1.0)
    t = t * t * (3 - 2 * t)
    return k0 + (k1 - k0) * t

def overlaps(lo, hi, bmin, bmax, pad=0.04):
    return all(lo[i] - pad <= bmax[i] and hi[i] + pad >= bmin[i] for i in range(3))

def build_sdf_mesh(name, sdf, regions, vs, ratio=None, chunk=24, mid_soft=0.005, smooth=0):
    """sdf(X, Y, Z, lo, hi) with X = smoothed |x| (shape (nx,1,1)), Y (1,ny,1), Z (1,1,nz).
    regions: [(x0, x1, y0, y1, z0, z1)]. Returns a new mesh (decimated to `ratio`).
    smooth: volume-preserving Laplacian passes that remove voxel stair lines."""
    band = 3 * vs
    grid = openvdb.FloatGrid()
    grid.background = band
    grid.transform = openvdb.createLinearTransform(voxelSize=vs)
    grid.gridClass = openvdb.GridClass.LEVEL_SET
    for x0, x1, y0, y1, z0, z1 in regions:
        i0, i1 = int(math.floor(x0 / vs)), int(math.ceil(x1 / vs))
        j0, j1 = int(math.floor(y0 / vs)), int(math.ceil(y1 / vs))
        k0, k1 = int(math.floor(z0 / vs)), int(math.ceil(z1 / vs))
        xs = np.arange(i0, i1 + 1, dtype=F) * vs
        ys = np.arange(j0, j1 + 1, dtype=F) * vs
        X = np.sqrt(xs * xs + F(mid_soft ** 2))[:, None, None]
        Y = ys[None, :, None]
        for kk in range(k0, k1 + 1, chunk):
            ke = min(kk + chunk, k1 + 1)
            zs = np.arange(kk, ke, dtype=F) * vs
            lo = (float(np.abs(xs).min()), float(ys[0]), float(zs[0]))
            hi = (float(np.abs(xs).max()), float(ys[-1]), float(zs[-1]))
            d = sdf(X, Y, zs[None, None, :], lo, hi)
            d = np.broadcast_to(d, (len(xs), len(ys), len(zs)))
            grid.copyFromArray(np.ascontiguousarray(np.clip(d, -band, band), dtype=F),
                               ijk=(i0, j0, kk), tolerance=0.0)
    pts, quads = grid.convertToQuads(isovalue=0.0)
    pts = np.asarray(pts, dtype=F)
    quads = np.asarray(quads, dtype=np.int32)
    me = bpy.data.meshes.new(name + "_sdf")
    me.vertices.add(len(pts))
    me.vertices.foreach_set("co", pts.ravel())
    me.loops.add(quads.size)
    me.loops.foreach_set("vertex_index", quads.ravel())
    me.polygons.add(len(quads))
    me.polygons.foreach_set("loop_start", np.arange(0, quads.size, 4, dtype=np.int32))
    me.update(calc_edges=True)
    me.validate()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=vs * 0.05)
    for _ in range(smooth):
        bmesh.ops.smooth_laplacian_vert(bm, verts=bm.verts, lambda_factor=0.5, lambda_border=0.0,
                                        use_x=True, use_y=True, use_z=True, preserve_volume=True)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    if ratio:
        tmp = bpy.data.objects.new("_sdf_decimate", me)
        bpy.context.scene.collection.objects.link(tmp)
        add_mod(tmp, "DECIMATE", "Decimate", decimate_type="COLLAPSE", ratio=ratio)
        dg = bpy.context.evaluated_depsgraph_get()
        dec = bpy.data.meshes.new_from_object(tmp.evaluated_get(dg))
        bpy.data.objects.remove(tmp, do_unlink=True)
        bpy.data.meshes.remove(me)
        me = dec
    me.shade_smooth()
    return me

def put_mesh(obj_name, me, coll):
    """Give obj_name the new mesh, keeping its parent, modifiers and material slots."""
    ob = bpy.data.objects.get(obj_name)
    if ob is None:
        ob = bpy.data.objects.new(obj_name, me)
        coll.objects.link(ob)
    else:
        old = ob.data
        ob.data = me
        if old.users == 0:
            bpy.data.meshes.remove(old)
    me.name = obj_name
    return ob
