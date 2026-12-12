"""Seren blocking mannequin: a jointed BLACK figure with hand-keyed motion for malam_menara_s01.

Run in the open Blender (MCP execute_blender_code) AFTER blocking_scene.py built BLK_malam_menara_s01:

    p = r"<this file>"; g = {"__name__": "__main__", "__file__": p}
    exec(compile(open(p, encoding="utf-8").read(), p, "exec"), g); result = g["RESULT"]

Rig = a chain of parented parts (pivot at each joint, rest rotation 0), so every key is a
plain Euler in the parent's space. Character faces -Y at rest. Axes for every joint:
  X+  bends forward (spine/head nod down; an arm or leg hanging down swings BACK, so
      a forward raise is X-; knee bend X+; elbow bend X-)
  Y+  tilts toward her left (+X side); left arm out sideways = Y-, right arm out = Y+
  Z+  turns toward her left
The root is parented to the plan's CHAR block, which carries the walk path and facing.
"""
import math

import bmesh
import bpy
from mathutils import Matrix, Vector

SCENE = "BLK_malam_menara_s01"
sc = bpy.data.scenes[SCENE]
block = next(o for o in sc.objects if o.name.startswith("CHAR_BLACK_"))
cup = sc.objects["PROP_teacup"]
coll = block.users_collection[0]

# ---------- clean a previous run ----------
for ob in list(sc.objects):
    if ob.name.startswith("SRN_"):
        bpy.data.objects.remove(ob, do_unlink=True)
for me in list(bpy.data.meshes):
    if me.name.startswith("SRN_") and me.users == 0:
        bpy.data.meshes.remove(me)
cup.animation_data_clear()
cup.parent = None

black = bpy.data.materials.get("BLK_black")


def mesh_part(name, build):
    bm = bmesh.new()
    build(bm)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(black)
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    return ob


def cyl(r1, r2, length, down=True, seg=16, sx=1.0, sy=1.0, off=(0, 0, 0)):
    def b(bm):
        res = bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r1, radius2=r2, depth=length)
        z = -length / 2 if down else length / 2
        bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector(off) + Vector((0, 0, z))) @ Matrix.Diagonal((sx, sy, 1, 1)),
                            verts=res["verts"])
    return b


def boxb(size, center):
    def b(bm):
        res = bmesh.ops.create_cube(bm, size=1.0)
        bmesh.ops.transform(bm, matrix=Matrix.Translation(center) @ Matrix.Diagonal((*size, 1)), verts=res["verts"])
    return b


def sphere(r, center, sx=1.0, sy=1.0, sz=1.0):
    def b(bm):
        res = bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=10, radius=r)
        bmesh.ops.transform(bm, matrix=Matrix.Translation(center) @ Matrix.Diagonal((sx, sy, sz, 1)), verts=res["verts"])
    return b


def multi(*builders):
    def b(bm):
        for f in builders:
            f(bm)
    return b


def part(name, parent, offset, builder=None):
    ob = mesh_part(name, builder) if builder else bpy.data.objects.new(name, None)
    if not builder:
        coll.objects.link(ob)
        ob.empty_display_size = 0.05
    ob.parent = parent
    ob.matrix_parent_inverse = Matrix.Identity(4)
    ob.location = offset
    ob.rotation_mode = "XYZ"
    return ob


# ---------- build ----------
root = part("SRN_root", block, (0, 0, 0))
pelvis = part("SRN_pelvis", root, (0, 0, 0.86), multi(
    boxb((0.30, 0.18, 0.14), (0, 0, 0)),
    cyl(0.16, 0.25, 0.62, down=True, seg=20, sy=0.85, off=(0, 0, 0.0))))      # long skirt to ~0.24 m
spine = part("SRN_spine", pelvis, (0, 0, 0.07), cyl(0.12, 0.14, 0.22, down=False, sy=0.7))
chest = part("SRN_chest", spine, (0, 0, 0.20), cyl(0.15, 0.13, 0.17, down=False, sy=0.7))
neck = part("SRN_neck", chest, (0, 0, 0.17), cyl(0.04, 0.04, 0.07, down=False))
head = part("SRN_head", neck, (0, 0, 0.06), multi(
    sphere(0.105, (0, 0, 0.10), sy=1.05, sz=1.12),
    boxb((0.05, 0.05, 0.04), (0, -0.11, 0.08)),                               # nose = facing
    boxb((0.26, 0.07, 0.62), (0, 0.07, -0.15))))                              # long hair down the back
for side, sx in (("L", 1), ("R", -1)):
    sh = part(f"SRN_{side}_upperarm", chest, (0.18 * sx, 0, 0.13), cyl(0.045, 0.04, 0.27))
    fa = part(f"SRN_{side}_forearm", sh, (0, 0, -0.27), cyl(0.038, 0.032, 0.24))
    part(f"SRN_{side}_hand", fa, (0, 0, -0.24), boxb((0.05, 0.08, 0.09), (0, 0, -0.045)))
    th = part(f"SRN_{side}_thigh", pelvis, (0.09 * sx, 0, -0.04), cyl(0.07, 0.055, 0.40))
    sn = part(f"SRN_{side}_shin", th, (0, 0, -0.40), cyl(0.05, 0.04, 0.38))
    part(f"SRN_{side}_foot", sn, (0, 0, -0.38), boxb((0.08, 0.20, 0.06), (0, -0.05, -0.03)))
block.hide_render = True
block.hide_viewport = True

J = {n: sc.objects[f"SRN_{n}"] for n in ["root", "pelvis", "spine", "chest", "neck", "head",
                                         "L_upperarm", "L_forearm", "L_hand", "R_upperarm", "R_forearm", "R_hand",
                                         "L_thigh", "L_shin", "L_foot", "R_thigh", "R_shin", "R_foot"]}
ALL = [k for k in J if k != "root"]

# ---------- poses (degrees) ----------
REST = {k: (0, 0, 0) for k in ALL}
REST.update({"L_upperarm": (0, -6, 0), "R_upperarm": (0, 6, 0), "L_forearm": (-8, 0, 0), "R_forearm": (-8, 0, 0)})


def pose(**kw):
    p = dict(REST)
    p.update(kw)
    return p


LEAN = pose(spine=(14, 0, 0), chest=(10, 0, 0), neck=(-8, 0, 0), head=(-24, 0, 0),
            L_upperarm=(-58, 14, 0), R_upperarm=(-58, -14, 0), L_forearm=(-62, 0, -20), R_forearm=(-62, 0, 20),
            L_thigh=(-3, 0, 0), R_thigh=(4, 0, 0), L_shin=(3, 0, 0))
LEAN_IN = pose(**{**LEAN, "chest": (6, 0, 0), "head": (-30, 0, 0)})           # breath in, chin up
EYES_SHUT = pose(**{**LEAN, "spine": (8, 0, 0), "head": (-14, 0, 0)})
SPEAK1 = pose(**{**LEAN, "spine": (6, 0, 0), "chest": (4, 0, 0), "head": (-6, 4, -12)})
STAND = pose(head=(-4, 0, 0))
REACH = pose(spine=(16, 0, 0), chest=(8, 0, 4), head=(14, 0, 0),
             R_upperarm=(-52, -10, 0), R_forearm=(-22, 0, 0), R_hand=(10, 0, 0), L_upperarm=(4, -8, 0))
HOLD = pose(head=(6, 0, 0), L_upperarm=(-16, -16, 0), R_upperarm=(-16, 16, 0),
            L_forearm=(-92, 0, -28), R_forearm=(-92, 0, 28), L_hand=(0, 0, -10), R_hand=(0, 0, 10))
HOLD_SPEAK = pose(**{**HOLD, "spine": (-2, 0, 0), "head": (2, -6, 10), "L_thigh": (0, 0, 0), "R_thigh": (6, 0, 0)})
HOLD_LOOKUP = pose(**{**HOLD, "spine": (-4, 0, 0), "chest": (-8, 0, 0), "neck": (-12, 0, 0), "head": (-30, 0, 0)})
HOLD_WIDE = pose(**{**HOLD_LOOKUP, "chest": (-11, 0, 0), "head": (-34, 0, 0)})  # eyes widen: small jolt back
HOLD_SMILE = pose(**{**HOLD, "head": (-6, 8, 6), "neck": (-2, 0, 0)})
SET_CUP = pose(spine=(4, 0, 0), chest=(2, 0, 0), head=(4, 6, 4),
               R_upperarm=(-30, -6, 0), R_forearm=(-70, 0, 0), L_upperarm=(-10, -10, 0), L_forearm=(-40, 0, -10))
CHIN = pose(head=(-4, 9, 6), neck=(-2, 0, 0),
            R_upperarm=(-22, -26, 0), R_forearm=(-138, 0, 24), R_hand=(-20, 0, 0),
            L_upperarm=(-24, -18, 0), L_forearm=(-80, 0, -40))                 # left arm folded under
CHIN_SPEAK = pose(**{**CHIN, "head": (0, 10, 2)})
TURN_CAM = pose(head=(-6, 4, 16), neck=(0, 0, 6), L_upperarm=(0, -6, 0), R_upperarm=(0, 6, 0))
LOOK_SKY = pose(spine=(-3, 0, 0), chest=(-8, 0, 0), neck=(-12, 0, 0), head=(-28, 0, -4),
                L_upperarm=(0, -6, 0), R_upperarm=(0, 6, 0))


def key(frame, p, only=None):
    for k in (only or ALL):
        ob = J[k]
        ob.rotation_euler = [math.radians(a) for a in p[k]]
        ob.keyframe_insert("rotation_euler", frame=frame)


def blend(a, b, t):
    return {k: tuple(a[k][i] + (b[k][i] - a[k][i]) * t for i in range(3)) for k in ALL}


def walk(start, end, base, arms_free=True, period=40):
    """Hand-keyed walk on top of `base`: contact / passing poses every quarter cycle."""
    f, i = start, 0
    while f <= end:
        ph = i % 4
        p = dict(base)
        sw = {0: 1, 1: 0, 2: -1, 3: 0}[ph]               # +1 = left leg forward
        p["L_thigh"] = (-24 * sw + (0 if sw else -6), 0, 0)
        p["R_thigh"] = (24 * sw + (0 if sw else -6), 0, 0)
        p["L_shin"] = ((32 if ph == 3 else 6), 0, 0)
        p["R_shin"] = ((32 if ph == 1 else 6), 0, 0)
        p["L_foot"] = ((-12 if sw == 1 else 8), 0, 0)
        p["R_foot"] = ((-12 if sw == -1 else 8), 0, 0)
        p["pelvis"] = (0, 0, -6 * sw)
        p["chest"] = (base["chest"][0], 0, base["chest"][2] + 5 * sw)
        if arms_free:
            p["L_upperarm"] = (14 * sw, -6, 0)
            p["R_upperarm"] = (-14 * sw, 6, 0)
        key(f, p)
        f += period // 4
        i += 1


# ---------- keys, segment by segment (24 fps, segments start at 1,181,...,1261) ----------
for ob in J.values():
    ob.animation_data_clear()
# seg 1 (1-181): leaning on the rail, gazing at the stars, slow breathing
key(1, LEAN); key(60, LEAN_IN); key(120, LEAN); key(181, LEAN_IN)
# seg 2 (181-361): eyes shut, deep breath, then speaks "Malam ini... tenang sekali." (~250-320)
key(205, EYES_SHUT); key(235, blend(EYES_SHUT, LEAN_IN, 0.6)); key(255, SPEAK1)
key(280, pose(**{**SPEAK1, "head": (-2, 4, -14)})); key(300, SPEAK1); key(325, SPEAK1)
key(350, STAND); key(361, STAND)
# seg 3 (361-541): turn, walk to the table (380-500), reach for the cup (510-530)
key(378, STAND)
walk(380, 500, STAND)
key(505, STAND); key(522, REACH); key(530, REACH); key(541, blend(REACH, HOLD, 0.5))
# seg 4 (541-721): cup in both hands, turn, walk back (560-660), lean, speak (~680-718)
key(556, HOLD)
walk(560, 660, HOLD, arms_free=False)
key(668, HOLD); key(690, HOLD_SPEAK); key(705, pose(**{**HOLD_SPEAK, "head": (6, -6, 8)})); key(721, HOLD_SPEAK)
# seg 5 (721-901): looks up at the sky; the shooting star crosses
key(745, HOLD); key(790, HOLD_LOOKUP); key(870, HOLD_LOOKUP); key(901, HOLD_LOOKUP)
# seg 6 (901-1081): eyes widen (jolt), then the head comes down with a gentle smile
key(915, HOLD_WIDE); key(935, HOLD_WIDE); key(985, HOLD_SMILE); key(1081, HOLD_SMILE)
# seg 7 (1081-1261): sets the cup on the rail (1105), right hand to the chin, speaks (~1170-1240)
key(1088, HOLD_SMILE); key(1106, SET_CUP); key(1114, SET_CUP); key(1150, CHIN)
key(1180, CHIN_SPEAK); key(1210, CHIN); key(1240, CHIN_SPEAK); key(1261, CHIN)
# seg 8 (1261-1441): hand down, turns her face to the camera, smiles, looks back at the sky; holds
key(1275, CHIN); key(1305, TURN_CAM); key(1350, TURN_CAM); key(1395, LOOK_SKY); key(1441, LOOK_SKY)

for ob in J.values():
    ad = ob.animation_data
    if not ad or not ad.action:
        continue
    for fc in getattr(ad.action, "fcurves", []) or []:
        for kp in fc.keyframe_points:
            kp.interpolation = "BEZIER"
            kp.handle_left_type = kp.handle_right_type = "AUTO_CLAMPED"

# ---------- the cup: on the table, in the right hand (525-1106), then on the rail ----------
GRAB, RELEASE = 525, 1106
grip = bpy.data.objects.new("SRN_grip", None)
coll.objects.link(grip)
grip.parent = J["R_hand"]
grip.matrix_parent_inverse = Matrix.Identity(4)
grip.location = (0, -0.06, -0.09)
table_loc = Vector((1.72, 0.5, 0.75))                  # plan: teacup on the table top
cup.rotation_euler = (0, 0, 0)
cup.location = table_loc
cup.keyframe_insert("location", frame=1)
cup.keyframe_insert("location", frame=GRAB - 1)
rail_loc = None
for f in range(GRAB, RELEASE + 1):
    sc.frame_set(f)
    w = grip.matrix_world.translation.copy()
    w.z -= 0.05                                         # cup base under the fingers
    if f == RELEASE:
        w.z = 1.05                                      # sits on the balustrade top
        r = math.hypot(w.x, w.y)
        if r > 2.95:                                    # keep it on the rail, never past it
            w.x, w.y = w.x * 2.95 / r, w.y * 2.95 / r
        rail_loc = w.copy()
    cup.location = w
    cup.keyframe_insert("location", frame=f)
cup.location = rail_loc
cup.keyframe_insert("location", frame=1441)
if cup.animation_data and cup.animation_data.action:
    for fc in getattr(cup.animation_data.action, "fcurves", []) or []:
        for kp in fc.keyframe_points:
            kp.interpolation = "LINEAR"
sc.frame_set(1)
RESULT = {"parts": len(J), "cup_on_rail": [round(v, 3) for v in rail_loc]}
