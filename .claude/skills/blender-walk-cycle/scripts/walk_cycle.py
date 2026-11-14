"""Hand-keyed walk cycle on a Mixamo-named FK rig, in the open Blender through the MCP.

The method is the four-pose blocking from references/sources.md: contact, down, passing, up
for each foot, a key every 3 frames at 24 fps (1 4 7 10 | 13 16 19 22 | 25 = 1), the second
step the mirror of the first. The rig gets a temporary control layer like an animator's rig
(IK foot controls with a heel/ball pivot, knee poles); the poses are written as numbers in
POSES below, keyed on the controls and the FK upper body, checked, then baked to the FK bones
and the controls removed, so the export holds plain keys on the Mixamo bones.

MCP use:
    import sys; sys.path.insert(0, r"<repo>/.agents/skills/blender-walk-cycle/scripts")
    import importlib, walk_cycle; importlib.reload(walk_cycle)
    print(walk_cycle.run(rig="Armature", action="Hero_Walk"))            # block, constant
    print(walk_cycle.run(rig="Armature", action="Hero_Walk", stage="spline"))  # Bezier, linear plant
    print(walk_cycle.check(rig="Armature"))                               # numbers to read
    print(walk_cycle.bake(rig="Armature"))                                # FK keys, controls removed

Every length is a fraction of the leg length L (hip joint to ankle at rest) and every angle is in
degrees, so one table fits any character size and any armature scale or axis (Y-up FBX too).
Change a number in POSES or STYLE, run again: the action is rebuilt from scratch.
"""
import math

import bpy
from mathutils import Matrix, Quaternion, Vector

# ----------------------------------------------------------------------------------------------
# Style: the whole walk in a handful of numbers (fractions of L, degrees).
STYLE = {
    "fps": 24,
    "cycle": 24,           # frames per cycle (two steps); keys every cycle/8 frames
    "stride": 0.62,        # heel-to-heel distance between the feet at contact (relaxed walk)
    "feet_in": 0.75,       # 1 = feet on their rest lines, <1 toward the centre line (2-3 for a giant: >1)
    "lift": 0.06,          # ankle lift of the swinging foot at passing (keep it low: no wasted energy)
    "arm_out": 8,          # hands kept a little away from the thighs
    "pole": 0.6,           # knee pole distance in front of the knee
}

# One step, left foot in front at frame 1. Frames 13-22 are this table mirrored.
# hips: up (offset from rest height, clamped so legs never overstretch), side (+ = over the
#       LEFT foot), fwd, yaw (+ = left hip forward), roll (+ = left hip up), pitch (+ = lean forward)
# chest_yaw: world yaw of the chest (opposite to the hips = contrapposto)
# arms: swing (+ = hand forward) and elbow bend, for the arm on each side
POSES = {
    "contact": {"hips": dict(up=-0.03, side=0.0, fwd=0.0, yaw=8, roll=0, pitch=4), "chest_yaw": -6,
                "arm_L": dict(swing=-20, bend=10), "arm_R": dict(swing=20, bend=25)},
    "down":    {"hips": dict(up=-0.07, side=0.02, fwd=0.0, yaw=9, roll=-2, pitch=5), "chest_yaw": -7,
                "arm_L": dict(swing=-23, bend=12), "arm_R": dict(swing=23, bend=28)},
    "passing": {"hips": dict(up=-0.015, side=0.035, fwd=0.0, yaw=0, roll=4, pitch=3), "chest_yaw": 0,
                "arm_L": dict(swing=-5, bend=12), "arm_R": dict(swing=6, bend=22)},
    "up":      {"hips": dict(up=0.0, side=0.015, fwd=0.0, yaw=-3, roll=2, pitch=3), "chest_yaw": 2,
                "arm_L": dict(swing=10, bend=10), "arm_R": dict(swing=-10, bend=20)},
}
ORDER = ["contact", "down", "passing", "up"]

# Each foot's own 8 states over the cycle, r = position in the cycle in eighths (0 = its contact).
# x: heel position along walking direction in strides (+ = in front of the hips);
# pitch: + toes up (rolls on the heel), - heel up (rolls on the ball); lift: ankle lift (L);
# yaw: + toes out; side: swing out in the air (L). Planted from r=0 to r=4, linear slide back.
FOOT = [
    dict(x=0.50, pitch=18, lift=0.0, yaw=6, side=0.0),     # 0 contact (heel strike)
    dict(x=0.25, pitch=0, lift=0.0, yaw=3, side=0.0),      # 1 down (flat, takes the weight)
    dict(x=0.00, pitch=0, lift=0.0, yaw=0, side=0.0),      # 2 passing (under the body, supports)
    dict(x=-0.25, pitch=-6, lift=0.0, yaw=0, side=0.0),    # 3 up (pushes, heel rises a little)
    dict(x=-0.50, pitch=-22, lift=0.0, yaw=0, side=0.0),   # 4 other foot's contact (on the ball)
    dict(x=-0.50, pitch=-42, lift=0.0, yaw=-2, side=0.0),  # 5 other's down (pushed far back, last push)
    dict(x=0.00, pitch=-12, lift=1.0, yaw=-3, side=0.03),  # 6 passing in the air (low, swings out, twists in)
    dict(x=0.30, pitch=8, lift=0.5, yaw=4, side=0.01),     # 7 reaching (toes up, turning out)
]

PREFIXES = ("mixamorig:", "mixamorig1:", "mixamorig2:", "")
CTRL = "WC_"


# ----------------------------------------------------------------------------------------------
def _bone(arm, name):
    for p in PREFIXES:
        if p + name in arm.data.bones:
            return p + name
    raise KeyError(f"{name} not found on {arm.name} (Mixamo names expected, see the skill)")


def _names(arm):
    n = {k: _bone(arm, k) for k in ("Hips", "Spine", "Spine1", "Spine2", "Neck", "Head")}
    for s in ("Left", "Right"):
        for k in ("UpLeg", "Leg", "Foot", "ToeBase", "Shoulder", "Arm", "ForeArm", "Hand"):
            n[s + k] = _bone(arm, s + k)
    return n


def _frame_axes(arm, n):
    """Up, forward and character-left in armature space, and the leg length L."""
    b = arm.data.bones
    up = (arm.matrix_world.to_3x3().inverted() @ Vector((0, 0, 1))).normalized()
    left = b[n["LeftUpLeg"]].head_local - b[n["RightUpLeg"]].head_local
    left = (left - up * left.dot(up)).normalized()
    fwd = left.cross(up).normalized()       # facing -Y with Z up: left = +X, so left x up = -Y = forward
    L = (b[n["LeftUpLeg"]].head_local - b[n["LeftFoot"]].head_local).length
    return up, fwd, left, L


def _rot_about(axis, deg, pivot):
    return Matrix.Translation(pivot) @ Matrix.Rotation(math.radians(deg), 4, axis) @ Matrix.Translation(-pivot)


def setup(rig):
    """Create the control bones and constraints (idempotent)."""
    arm = bpy.data.objects[rig]
    n = _names(arm)
    up, fwd, left, L = _frame_axes(arm, n)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.data.edit_bones
    for s in ("Left", "Right"):
        foot, leg = eb[n[s + "Foot"]], eb[n[s + "Leg"]]
        ik = eb.get(CTRL + s + "Foot") or eb.new(CTRL + s + "Foot")
        ik.head, ik.tail, ik.roll = foot.head.copy(), foot.tail.copy(), foot.roll
        ik.parent, ik.use_deform = None, False
        pole = eb.get(CTRL + s + "Pole") or eb.new(CTRL + s + "Pole")
        pole.head = leg.head + fwd * STYLE["pole"] * L
        pole.tail = pole.head + up * 0.1 * L
        pole.parent, pole.use_deform = eb[n["Hips"]], False
    bpy.ops.object.mode_set(mode="POSE")
    for pb in arm.pose.bones:
        pb.rotation_mode = "QUATERNION"
    _clear(arm)
    for s in ("Left", "Right"):
        leg = arm.pose.bones[n[s + "Leg"]]
        c = leg.constraints.get("WC_IK") or leg.constraints.new("IK")
        c.name, c.target, c.subtarget = "WC_IK", arm, CTRL + s + "Foot"
        c.pole_target, c.pole_subtarget, c.chain_count = arm, CTRL + s + "Pole", 2
        c.pole_angle = _pole_angle(arm, n, s)
        foot = arm.pose.bones[n[s + "Foot"]]
        r = foot.constraints.get("WC_ROT") or foot.constraints.new("COPY_ROTATION")
        r.name, r.target, r.subtarget = "WC_ROT", arm, CTRL + s + "Foot"
        c.mute = r.mute = False
    bpy.context.view_layer.update()
    gap = max((arm.pose.bones[n[s + "Leg"]].tail - arm.pose.bones[CTRL + s + "Foot"].head).length for s in ("Left", "Right"))
    return {"ik_gap_L": round(gap / L, 5), "L": round(L, 4), "up": tuple(round(v, 3) for v in up), "forward": tuple(round(v, 3) for v in fwd)}


def _pole_angle(arm, n, s):
    """Pole angle that keeps the rest knee where it is (searched, rigs differ in bone roll)."""
    best, best_err = 0.0, 1e9
    shin = arm.pose.bones[n[s + "Leg"]]
    c = shin.constraints["WC_IK"] if "WC_IK" in shin.constraints else None
    rest = arm.data.bones[n[s + "Leg"]].matrix_local.copy()
    for deg in range(-180, 180, 5):
        if c is None:
            break
        c.pole_angle = math.radians(deg)
        bpy.context.view_layer.update()
        err = sum(abs(a - b) for ra, rb in zip(shin.matrix, rest) for a, b in zip(ra, rb))
        if err < best_err:
            best, best_err = math.radians(deg), err
    return best


def _clear(arm):
    for pb in arm.pose.bones:
        pb.location = (0, 0, 0)
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.scale = (1, 1, 1)
    bpy.context.view_layer.update()


def _set(arm, name, matrix):
    arm.pose.bones[name].matrix = matrix
    bpy.context.view_layer.update()


def _aim(arm, name, direction):
    """Turn a bone (around its head) so it points along direction (armature space)."""
    pb = arm.pose.bones[name]
    m = pb.matrix.copy()
    cur = (m.to_3x3() @ Vector((0, 1, 0))).normalized()
    q = cur.rotation_difference(direction.normalized())
    _set(arm, name, Matrix.Translation(m.translation) @ q.to_matrix().to_4x4() @ Matrix.Translation(-m.translation) @ m)


def _pose(arm, n, ax, pose, lead, mirror_foot_states, hips_up):
    """Set one full-body pose. lead = 'Left' or 'Right' (the side with the front foot)."""
    up, fwd, left, L = ax
    sgn = 1 if lead == "Left" else -1   # mirror: flip every left/right sign
    b = arm.data.bones
    _clear(arm)
    h = pose["hips"]
    hips = b[n["Hips"]].matrix_local.copy()
    pivot = hips.translation.copy()
    # angle signs: about up, + turns the left side back; about fwd, + lifts the left side;
    # about left, + tips the top forward (fwd = left x up)
    m = _rot_about(up, -sgn * h["yaw"], pivot) @ _rot_about(fwd, sgn * h["roll"], pivot) @ _rot_about(left, h["pitch"], pivot) @ hips
    m = Matrix.Translation(up * hips_up * L + left * sgn * h["side"] * L + fwd * h["fwd"] * L) @ m
    _set(arm, n["Hips"], m)
    # spine: chest world yaw = chest_yaw, spread over three bones; keep the lean on the hips
    spine_turn = -sgn * (pose["chest_yaw"] - h["yaw"]) / 3.0
    for k in ("Spine", "Spine1", "Spine2"):
        mm = arm.pose.bones[n[k]].matrix.copy()
        _set(arm, n[k], _rot_about(up, spine_turn, mm.translation) @ mm)
    for k, share in (("Neck", 0.5), ("Head", 0.5)):   # head looks ahead and stays level
        mm = arm.pose.bones[n[k]].matrix.copy()
        _set(arm, n[k], _rot_about(up, sgn * pose["chest_yaw"] * share, mm.translation) @ _rot_about(left, -h["pitch"] * share, mm.translation) @ mm)
    # arms: hang, swing forward/back, bend the elbow forward
    for side in ("Left", "Right"):
        key = "arm_L" if (side == "Left") == (lead == "Left") else "arm_R"
        a = pose[key]
        out = left if side == "Left" else -left
        sw, bend = math.radians(a["swing"]), math.radians(a["bend"])
        hang = (-up * math.cos(math.radians(STYLE["arm_out"])) + out * math.sin(math.radians(STYLE["arm_out"])))
        upper = (hang * math.cos(sw) + fwd * math.sin(sw)).normalized()
        lower = (hang * math.cos(sw + bend) + fwd * math.sin(sw + bend)).normalized()
        _aim(arm, n[side + "Arm"], upper)
        _aim(arm, n[side + "ForeArm"], lower)
        _aim(arm, n[side + "Hand"], lower)
    # feet
    for side in ("Left", "Right"):
        st = mirror_foot_states[side]
        _foot(arm, n, ax, side, st)
    return True


def _foot(arm, n, ax, side, st):
    up, fwd, left, L = ax
    b = arm.data.bones
    foot = b[n[side + "Foot"]].matrix_local.copy()
    ankle = foot.translation.copy()
    toe_tail = b[n[side + "ToeBase"]].tail_local
    ball = b[n[side + "ToeBase"]].head_local
    ground = toe_tail.dot(up)
    flat = lambda p: p - up * (p.dot(up) - ground)   # noqa: E731
    out = left if side == "Left" else -left
    centre = (b[n["LeftUpLeg"]].head_local + b[n["RightUpLeg"]].head_local) / 2
    rest_side = (ankle - centre).dot(left)
    lateral = left * (rest_side * STYLE["feet_in"] - rest_side) + out * st["side"] * L
    planar = fwd * st["x"] * STYLE["stride"] * L + lateral
    heel = flat(ankle) - fwd * 0.04 * L
    pivot = heel if st["pitch"] > 0 else flat(ball)
    m = _rot_about(left, -st["pitch"], pivot) @ foot            # + pitch lifts the toes
    m = _rot_about(up, (1 if side == "Left" else -1) * st["yaw"], heel) @ m
    m = Matrix.Translation(planar + up * st["lift"] * STYLE["lift"] * L) @ m
    _set(arm, CTRL + side + "Foot", m)
    # keep the toes on the ground while the heel is up
    toe = arm.pose.bones[n[side + "ToeBase"]]
    if st["pitch"] < 0 and st["lift"] == 0:
        mm = toe.matrix.copy()
        _set(arm, n[side + "ToeBase"], _rot_about(left, st["pitch"], mm.translation) @ mm)


def _hips_reach(arm, n, ax, pose, lead, states, desired):
    """Highest hips offset <= desired at which both legs reach their ankles (no overstretch)."""
    if _reach_ok(arm, n, ax, pose, lead, states, desired):
        return desired
    lo, hi = desired - 0.3, desired
    for _ in range(16):
        mid = (lo + hi) / 2
        if _reach_ok(arm, n, ax, pose, lead, states, mid):
            lo = mid
        else:
            hi = mid
    return lo


def _reach_ok(arm, n, ax, pose, lead, states, hips_up):
    _pose(arm, n, ax, pose, lead, states, hips_up)
    L = ax[3]
    for s in ("Left", "Right"):
        hip = arm.pose.bones[n[s + "UpLeg"]].head
        target = arm.pose.bones[CTRL + s + "Foot"].head
        if (target - hip).length > 0.985 * L:
            return False
    return True


def _keys(arm, n, frame):
    names = [n[k] for k in ("Hips", "Spine", "Spine1", "Spine2", "Neck", "Head")]
    names += [n[s + k] for s in ("Left", "Right") for k in ("Arm", "ForeArm", "Hand", "ToeBase")]
    names += [CTRL + s + k for s in ("Left", "Right") for k in ("Foot", "Pole")]
    for name in names:
        pb = arm.pose.bones[name]
        pb.keyframe_insert("location", frame=frame, group=name)
        pb.keyframe_insert("rotation_quaternion", frame=frame, group=name)


def _fcurves(arm):
    act = arm.animation_data.action
    try:
        from bpy_extras import anim_utils
        cb = anim_utils.action_get_channelbag_for_slot(act, arm.animation_data.action_slot)
        return list(cb.fcurves) if cb else []
    except Exception:
        return list(getattr(act, "fcurves", []))


def run(rig, action=None, stage="blocking"):
    """Build the cycle on frames 1..cycle+1. stage: 'blocking' (constant) or 'spline'."""
    arm = bpy.data.objects[rig]
    info = setup(rig)
    n = _names(arm)
    ax = _frame_axes(arm, n)
    sc = bpy.context.scene
    cyc = STYLE["cycle"]
    step = cyc // 8
    sc.render.fps = STYLE["fps"]
    sc.frame_start, sc.frame_end = 1, cyc          # loop plays 1..24; 25 is a copy of 1 for the seam
    arm.animation_data_create()
    name = action or f"{rig}_Walk"
    old = bpy.data.actions.get(name)
    if old:
        bpy.data.actions.remove(old)
    arm.animation_data.action = bpy.data.actions.new(name)
    report = []
    for i in range(9):
        frame = 1 + i * step
        k = i % 8
        lead = "Left" if k < 4 else "Right"
        pose = POSES[ORDER[k % 4]]
        states = {"Left": FOOT[k % 8], "Right": FOOT[(k + 4) % 8]}
        hips_up = _hips_reach(arm, n, ax, pose, lead, states, pose["hips"]["up"])
        _pose(arm, n, ax, pose, lead, states, hips_up)
        _keys(arm, n, frame)
        report.append({"frame": frame, "pose": ORDER[k % 4], "lead": lead, "hips_up_L": round(hips_up, 4)})
    interp = "CONSTANT" if stage == "blocking" else "BEZIER"
    for fc in _fcurves(arm):
        for kp in fc.keyframe_points:
            kp.interpolation = interp
            if interp == "BEZIER":
                kp.handle_left_type = kp.handle_right_type = "AUTO_CLAMPED"
        if interp == "BEZIER" and fc.data_path.startswith(f'pose.bones["{CTRL}') and "Foot" in fc.data_path and fc.data_path.endswith("location"):
            side = "Left" if "Left" in fc.data_path else "Right"
            start = 1 if side == "Left" else 1 + cyc // 2
            for kp in fc.keyframe_points:      # planted: from its contact to the other's contact
                rel = (kp.co.x - start) % cyc
                if rel < cyc // 2:
                    kp.interpolation = "LINEAR"
    sc.frame_set(1)
    return {"setup": info, "keys": report, "stage": stage, "action": name}


def check(rig, frames=None):
    """Numbers to read after each stage: foot slide, ground, overstretch, loop seam."""
    arm = bpy.data.objects[rig]
    n = _names(arm)
    up, fwd, left, L = _frame_axes(arm, n)
    sc = bpy.context.scene
    cyc = STYLE["cycle"]
    ground = arm.data.bones[n["LeftToeBase"]].tail_local.dot(up)
    out = {"L": round(L, 4), "feet": {}, "loop": None}
    for s, start in (("Left", 1), ("Right", 1 + cyc // 2)):
        speeds, low, stretch = [], 1e9, 0.0
        prev = None
        for f in range(1, cyc + 2):
            sc.frame_set(f)
            heel_world = arm.pose.bones[n[s + "Foot"]].head
            toe = arm.pose.bones[n[s + "ToeBase"]].tail
            low = min(low, (toe.dot(up) - ground) / L, (heel_world.dot(up) - ground) / L)
            hip = arm.pose.bones[n[s + "UpLeg"]].head
            stretch = max(stretch, (heel_world - hip).length / L)
            rel = (f - start) % cyc
            if prev is not None and cyc // 8 < rel <= cyc // 3:   # flat part of the plant (down to passing to up)
                speeds.append((heel_world - prev).dot(fwd) / L)
            prev = heel_world.copy()
        expect = -STYLE["stride"] / (cyc / 2)
        out["feet"][s] = {"lowest_above_ground_L": round(low, 4), "max_leg_stretch": round(stretch, 3),
                          "plant_speed_per_frame_L": [round(v, 4) for v in speeds], "expected": round(expect, 4)}
    sc.frame_set(1)
    a = {pb.name: pb.matrix.copy() for pb in arm.pose.bones}
    sc.frame_set(cyc + 1)
    b = {pb.name: pb.matrix.copy() for pb in arm.pose.bones}
    out["loop"] = round(max((a[k].translation - b[k].translation).length / L for k in a), 5)
    sc.frame_set(1)
    return out


def bake(rig):
    """Bake the controls into the FK bones, then remove the control layer."""
    arm = bpy.data.objects[rig]
    n = _names(arm)
    sc = bpy.context.scene
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    fk = [pb for pb in arm.pose.bones if not pb.name.startswith(CTRL)]
    for pb in arm.pose.bones:
        for owner in (pb, pb.bone):          # selection moved to pose bones in 5.x
            if hasattr(owner, "select"):
                owner.select = pb in fk
    bpy.ops.nla.bake(frame_start=1, frame_end=sc.frame_end + 1, only_selected=True, visual_keying=True,
                     clear_constraints=False, use_current_action=True, bake_types={"POSE"})
    for s in ("Left", "Right"):
        for bone, cname in ((n[s + "Leg"], "WC_IK"), (n[s + "Foot"], "WC_ROT")):
            c = arm.pose.bones[bone].constraints.get(cname)
            if c:
                arm.pose.bones[bone].constraints.remove(c)
    act = arm.animation_data.action
    try:
        from bpy_extras import anim_utils
        cb = anim_utils.action_get_channelbag_for_slot(act, arm.animation_data.action_slot)
        for fc in [fc for fc in cb.fcurves if CTRL in fc.data_path]:
            cb.fcurves.remove(fc)
    except Exception:
        pass
    bpy.ops.object.mode_set(mode="EDIT")
    for eb in [eb for eb in arm.data.edit_bones if eb.name.startswith(CTRL)]:
        arm.data.edit_bones.remove(eb)
    bpy.ops.object.mode_set(mode="POSE")
    sc.frame_set(1)
    return {"baked": len(fk), "frames": [1, sc.frame_end + 1]}
