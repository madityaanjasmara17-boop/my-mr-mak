"""Step 11 (Phase 7b): Full Humanoid + Modular Secondary Armature (Elaina_Rig),
clean game-ready skinning & Data Transfer garment weights (<=4 influences, 0 unweighted),
anti-clipping Mask modifiers on BaseBody, ARKit/Viseme facial shape keys & rig drivers,
and hand-keyed 24 fps game animation clips (Elaina_Idle, Elaina_Walk_Cycle, Elaina_Facial_Demo).
"""
import os
import sys
import json
import math
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-12-05_elaina-modular-3d-blender-only")
BLEND_DIR = os.path.join(CARD, "assets", "blender")
REV_DIR = os.path.join(CARD, "review", "elaina", "11_rig_shapekeys_anim")
os.makedirs(REV_DIR, exist_ok=True)

with open(os.path.join(BLEND_DIR, "face_landmarks.json"), encoding="utf-8") as f:
    FACE = json.load(f)

ALL_COLLECTIONS = [
    "P01_BaseBody", "P02_Underwear", "P03_Blouse", "P04_Skirt",
    "P05_Robe", "P06_Boots", "P07_Head_Eyes_Mouth", "P08_Hair", "P09_Accessories",
]

def select_only(ob):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob

def ensure_collection(name):
    c = bpy.data.collections.get(name)
    if not c:
        c = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(c)
    return c

# Unhide Hair_Ahoge temporarily so we can rig/weight it cleanly
ahoge = bpy.data.objects.get("Hair_Ahoge")
if ahoge:
    ahoge.hide_viewport = False
    ahoge.hide_render = False

# Remove any previous Elaina_Rig & clear old Armature/Mask modifiers and vertex groups on character meshes
rig_coll = ensure_collection("RIG")
for o in list(rig_coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)
for arm_d in list(bpy.data.armatures):
    if arm_d.users == 0 or arm_d.name.startswith("Elaina_Rig"):
        bpy.data.armatures.remove(arm_d)

all_meshes = [o for cn in ALL_COLLECTIONS for o in bpy.data.collections[cn].objects if o.type == "MESH"]
for ob in all_meshes:
    ob.parent = None
    for md in list(ob.modifiers):
        if md.type in ("ARMATURE", "MASK", "DATA_TRANSFER"):
            ob.modifiers.remove(md)
    ob.vertex_groups.clear()
    if ob.data.shape_keys:
        ob.shape_key_clear()

# Clear old Elaina actions cleanly
for act in list(bpy.data.actions):
    if act.name.startswith("Elaina_"):
        bpy.data.actions.remove(act)

# ---------------------------------------------------------------------------
# 1. BUILD FULL HUMANOID + MODULAR SECONDARY ARMATURE (Elaina_Rig)
#    Measured directly from Elaina_BaseBody & face_landmarks.json (1.58m, A-Pose 45 deg, facing -Y)
# ---------------------------------------------------------------------------
arm_data = bpy.data.armatures.new("Elaina_Rig")
arm_data.display_type = "OCTAHEDRAL"
rig = bpy.data.objects.new("Elaina_Rig", arm_data)
rig_coll.objects.link(rig)
rig.show_in_front = True
select_only(rig)
bpy.ops.object.mode_set(mode="EDIT")
eb = arm_data.edit_bones

def add_bone(name, head, tail, parent=None, connect=False, deform=True, roll_vec=(0, 0, 1)):
    b = eb.new(name)
    b.head = Vector(head)
    b.tail = Vector(tail)
    if (b.tail - b.head).length < 0.005:
        b.tail = b.head + Vector((0, -0.02, 0))
    if parent:
        b.parent = eb[parent]
        b.use_connect = connect
    b.use_deform = deform
    if roll_vec is not None:
        b.align_roll(Vector(roll_vec))
    return b

# --- Core Humanoid Spine & Head (Mixamo naming) ---
add_bone("mixamorig:Hips",       (0.0, 0.014, 0.825), (0.0, 0.011, 0.905), None, False, True, (0, -1, 0))
add_bone("mixamorig:Spine",      (0.0, 0.011, 0.905), (0.0, 0.008, 1.000), "mixamorig:Hips",   True, True, (0, -1, 0))
add_bone("mixamorig:Spine1",     (0.0, 0.008, 1.000), (0.0, 0.005, 1.125), "mixamorig:Spine",  True, True, (0, -1, 0))
add_bone("mixamorig:Spine2",     (0.0, 0.005, 1.125), (0.0, 0.003, 1.258), "mixamorig:Spine1", True, True, (0, -1, 0))
add_bone("mixamorig:Neck",       (0.0, 0.003, 1.258), (0.0, 0.002, 1.325), "mixamorig:Spine2", True, True, (0, -1, 0))
add_bone("mixamorig:Head",       (0.0, 0.002, 1.325), (0.0, 0.004, 1.545), "mixamorig:Neck",   True, True, (0, -1, 0))
add_bone("mixamorig:HeadTop_End",(0.0, 0.004, 1.545), (0.0, 0.004, 1.585), "mixamorig:Head",   True, False,(0, -1, 0))

# --- Arms & 5-Finger Hands (Exact A-Pose 45 deg measured from Elaina_BaseBody) ---
for side, sx in (("Left", 1.0), ("Right", -1.0)):
    p_sh = (sx * 0.032, 0.004, 1.224)
    p_ar = (sx * 0.124, 0.004, 1.216)
    p_el = (sx * 0.269, 0.011, 1.070)
    p_wr = (sx * 0.392, 0.006, 0.930)
    p_hd = (sx * 0.452, -0.002, 0.876)
    add_bone(f"mixamorig:{side}Shoulder", p_sh, p_ar, "mixamorig:Spine2", False, True, (0, -1, 0))
    add_bone(f"mixamorig:{side}Arm",      p_ar, p_el, f"mixamorig:{side}Shoulder", True, True, (0, -1, 0))
    add_bone(f"mixamorig:{side}ForeArm",  p_el, p_wr, f"mixamorig:{side}Arm",      True, True, (0, -1, 0))
    add_bone(f"mixamorig:{side}Hand",     p_wr, p_hd, f"mixamorig:{side}ForeArm",  True, True, (0, -1, 0))

    # Build 5 anatomical finger chains along the A-pose palm direction!
    arm_dir = (Vector(p_hd) - Vector(p_wr)).normalized()
    palm_fwd = Vector((0.0, -1.0, 0.0))  # thumb lies toward front (-Y)
    palm_up = arm_dir.cross(palm_fwd).normalized()
    if palm_up.z < 0:
        palm_up = -palm_up
    finger_specs = [
        ("Thumb",  0.022, -0.024,  0.002, (0.020, 0.018, 0.014), 0.35),
        ("Index",  0.056, -0.020,  0.002, (0.022, 0.016, 0.012), 0.06),
        ("Middle", 0.060, -0.005,  0.002, (0.024, 0.017, 0.013), 0.00),
        ("Ring",   0.056,  0.010,  0.001, (0.022, 0.016, 0.012), -0.05),
        ("Pinky",  0.049,  0.022, -0.001, (0.017, 0.013, 0.010), -0.10),
    ]
    w_base = Vector(p_wr)
    for fn, along, y_off, z_off, segs, splay in finger_specs:
        f_dir = (arm_dir + palm_fwd * splay).normalized()
        cur = w_base + arm_dir * along + palm_fwd * (-y_off) + palm_up * z_off
        par = f"mixamorig:{side}Hand"
        for k, slen in enumerate(segs, 1):
            nxt = cur + f_dir * slen
            add_bone(f"mixamorig:{side}Hand{fn}{k}", cur, nxt, par, k > 1, True, (0, 0, 1))
            par = f"mixamorig:{side}Hand{fn}{k}"
            cur = nxt

# --- Legs & Feet (Measured from Elaina_BaseBody) ---
for side, sx in (("Left", 1.0), ("Right", -1.0)):
    p_hip  = (sx * 0.082,  0.014, 0.790)
    p_knee = (sx * 0.078, -0.004, 0.466)
    p_ank  = (sx * 0.084,  0.012, 0.082)
    p_ball = (sx * 0.084, -0.068, 0.022)
    p_toe  = (sx * 0.084, -0.118, 0.016)
    add_bone(f"mixamorig:{side}UpLeg",   p_hip,  p_knee, "mixamorig:Hips",          False, True, (0, -1, 0))
    add_bone(f"mixamorig:{side}Leg",     p_knee, p_ank,  f"mixamorig:{side}UpLeg",  True,  True, (0, -1, 0))
    add_bone(f"mixamorig:{side}Foot",    p_ank,  p_ball, f"mixamorig:{side}Leg",    True,  True, (0, 0, 1))
    add_bone(f"mixamorig:{side}ToeBase", p_ball, p_toe,  f"mixamorig:{side}Foot",   True,  True, (0, 0, 1))

# --- Mandatory 3D Facial, Eye, Eyelid, Jaw & Tongue Bones (from face_landmarks.json!) ---
eye_mid_z = 0.5 * (FACE["eye_fits"]["L"]["c"][2] + FACE["eye_fits"]["R"]["c"][2])
add_bone("Eye_Target", (0.0, -2.50, eye_mid_z), (0.0, -2.58, eye_mid_z), "mixamorig:Head", False, False, (0, 0, 1))

for side in ("L", "R"):
    ef = FACE["eye_fits"][side]
    ec = Vector(ef["c"])
    ax = Vector(ef["axis"]).normalized()
    # Child parallel gaze target at exact eye X/Z so rest gaze = 0.00 deg (ZERO cross-eyes!)
    add_bone(f"Eye_Target_{side}", (ec.x, -2.50, ec.z), (ec.x, -2.58, ec.z), "Eye_Target", False, False, (0, 0, 1))
    # Eye bone points STRAIGHT forward (-Y) along parallel gaze line -> zero rest rotation!
    add_bone(f"Eye_{side}", ec, ec + Vector((0.0, -0.042, 0.0)), "mixamorig:Head", False, True, (0, 0, 1))
    # Upper & Lower curved 3D Eyelid pivot bones centered at exact spherical eyeball center along socket axis!
    add_bone(f"Eyelid_{side}_Upper", ec, ec + ax * 0.045 + Vector((0, 0,  0.008)), "mixamorig:Head", False, True, (0, 0, 1))
    add_bone(f"Eyelid_{side}_Lower", ec, ec + ax * 0.045 + Vector((0, 0, -0.008)), "mixamorig:Head", False, True, (0, 0, 1))

# Jaw & Tongue bones (hinge & chin from face_landmarks.json)
jaw_h = Vector(FACE["jaw_hinge"])
jaw_c = Vector(FACE["jaw_chin"])
add_bone("Jaw", jaw_h, jaw_c, "mixamorig:Head", False, True, (0, 0, 1))
add_bone("Tongue_01", (0.0, -0.048, 1.328), (0.0, -0.060, 1.328), "Jaw",       False, True, (0, 0, 1))
add_bone("Tongue_02", (0.0, -0.060, 1.328), (0.0, -0.072, 1.327), "Tongue_01", True,  True, (0, 0, 1))

# --- Secondary Physics Bones: 6 Hair Chains + Ahoge (parented to mixamorig:Head) ---
SECONDARY_DEFORM_BONES = []
def add_chain(prefix, pts, parent, roll_vec=(0, -1, 0)):
    par = parent
    for k in range(len(pts) - 1):
        bn = f"{prefix}_{k+1:02d}"
        add_bone(bn, pts[k], pts[k+1], par, k > 0, True, roll_vec)
        SECONDARY_DEFORM_BONES.append(bn)
        par = bn

# 3 Back hair curtain chains (L, C, R)
add_chain("Hair_Back_C", [( 0.000, 0.125, 1.43), ( 0.000, 0.140, 1.29), ( 0.000, 0.145, 1.15), ( 0.000, 0.138, 1.00)], "mixamorig:Head")
add_chain("Hair_Back_L", [( 0.078, 0.105, 1.43), ( 0.095, 0.118, 1.29), ( 0.112, 0.122, 1.15), ( 0.118, 0.112, 1.01)], "mixamorig:Head")
add_chain("Hair_Back_R", [(-0.078, 0.105, 1.43), (-0.095, 0.118, 1.29), (-0.112, 0.122, 1.15), (-0.118, 0.112, 1.01)], "mixamorig:Head")
# 2 Side face-framing lock chains (L, R)
add_chain("Hair_Side_L", [( 0.092, -0.032, 1.42), ( 0.096, -0.055, 1.30), ( 0.098, -0.068, 1.18)], "mixamorig:Head")
add_chain("Hair_Side_R", [(-0.088, -0.058, 1.42), (-0.090, -0.075, 1.27), (-0.086, -0.082, 1.12)], "mixamorig:Head")
# 1 Left French braid + gold-tied front tail chain
add_chain("Hair_Braid_L",[( 0.096, -0.045, 1.41), ( 0.098, -0.082, 1.26), ( 0.096, -0.092, 1.16), ( 0.090, -0.096, 1.05)], "mixamorig:Head")
# Toggleable Ahoge spring bone
add_bone("Hair_Ahoge_01", (0.000, 0.012, 1.568), (-0.035, 0.008, 1.622), "mixamorig:Head", False, True, (0, -1, 0))
SECONDARY_DEFORM_BONES.append("Hair_Ahoge_01")

# --- Secondary Physics Bones: 2 Bow Ribbon Tail Chains (parented to mixamorig:Spine2) ---
add_chain("Ribbon_L", [( 0.018, -0.108, 1.155), ( 0.026, -0.118, 1.080), ( 0.030, -0.114, 1.005)], "mixamorig:Spine2")
add_chain("Ribbon_R", [(-0.018, -0.108, 1.155), (-0.026, -0.118, 1.080), (-0.030, -0.114, 1.005)], "mixamorig:Spine2")

# --- Secondary Physics Bones: 8 Radial Skirt Bones (parented to mixamorig:Hips) ---
SKIRT_BONES = []
for i in range(8):
    ang = 2.0 * math.pi * i / 8.0
    ca, sa = math.cos(ang), math.sin(ang)
    h_pt = (0.125 * ca, 0.010 + 0.095 * sa, 0.880)
    t_pt = (0.215 * ca, 0.010 + 0.175 * sa, 0.655)
    bn = f"Skirt_{i+1:02d}"
    add_bone(bn, h_pt, t_pt, "mixamorig:Hips", False, True, (0, 0, 1))
    SKIRT_BONES.append(bn)
    SECONDARY_DEFORM_BONES.append(bn)

# --- Secondary Physics Bones: 3 Robe Tail Chains (L, R, Back, parented to mixamorig:Hips) ---
add_chain("Robe_Tail_L", [( 0.165, 0.010, 0.86), ( 0.275, 0.020, 0.64), ( 0.395, 0.030, 0.44), ( 0.485, 0.040, 0.34)], "mixamorig:Hips")
add_chain("Robe_Tail_R", [(-0.165, 0.010, 0.86), (-0.275, 0.020, 0.64), (-0.395, 0.030, 0.44), (-0.485, 0.040, 0.34)], "mixamorig:Hips")
add_chain("Robe_Tail_B", [( 0.000, 0.135, 0.86), ( 0.000, 0.195, 0.62), ( 0.000, 0.245, 0.40), ( 0.000, 0.275, 0.20)], "mixamorig:Hips")

# --- Modular Attachment Sockets: Witch Hat + Hat Tip Bounce + Hanging Gold Charm Pendulum + Brooch ---
hat_piv = Vector((0.008, 0.018, 1.534))
charm_top = Vector((0.2752, 0.0633, 1.7156))
charm_bot = Vector((0.2738, 0.0633, 1.6091))
add_bone("Hat_Top_Socket",    hat_piv,                   (0.065, 0.036, 1.685), "mixamorig:Head", False, True, (0, -1, 0))
add_bone("Hat_Tip_01",        (0.065, 0.036, 1.685),     (0.175, 0.052, 1.735), "Hat_Top_Socket", True,  True, (0, -1, 0))
add_bone("Hat_Tip_02",        (0.175, 0.052, 1.735),     charm_top,             "Hat_Tip_01",     True,  True, (0, -1, 0))
add_bone("Hat_Charm_Pendulum",charm_top,                 charm_bot,             "Hat_Tip_02",     False, True, (0, -1, 0))
SECONDARY_DEFORM_BONES.extend(["Hat_Top_Socket", "Hat_Tip_01", "Hat_Tip_02", "Hat_Charm_Pendulum"])

brooch_c = Vector((0.0774, -0.1112, 1.1583))
add_bone("Chest_L_Socket", brooch_c, brooch_c + Vector((0.0, -0.035, 0.0)), "mixamorig:Spine2", False, True, (0, 0, 1))
SECONDARY_DEFORM_BONES.append("Chest_L_Socket")

FACE_DEFORM_BONES = [
    "Eye_L", "Eye_R", "Eyelid_L_Upper", "Eyelid_L_Lower", "Eyelid_R_Upper", "Eyelid_R_Lower",
    "Jaw", "Tongue_01", "Tongue_02",
]

bpy.ops.object.mode_set(mode="OBJECT")

# Add Eye_L / Eye_R DAMPED_TRACK constraints to parallel Eye_Target_L / Eye_Target_R (ZERO cross-eyes at rest!)
select_only(rig)
bpy.ops.object.mode_set(mode="POSE")
for side in ("L", "R"):
    pb = rig.pose.bones[f"Eye_{side}"]
    con = pb.constraints.new("DAMPED_TRACK")
    con.target = rig
    con.subtarget = f"Eye_Target_{side}"
    con.track_axis = "TRACK_Y"
    con.influence = 0.85
bpy.ops.object.mode_set(mode="OBJECT")

# ---------------------------------------------------------------------------
# 2. CLEAN SKINNING & WEIGHTING ACROSS ALL 38 MESHES (<=4 inf, 0 unweighted!)
# ---------------------------------------------------------------------------

def attach_armature(ob):
    ob.parent = rig
    ob.matrix_parent_inverse = Matrix.Identity(4)
    mod = ob.modifiers.new("Armature", "ARMATURE")
    mod.object = rig
    mod.use_deform_preserve_volume = True
    return mod

def assign_rigid_weight(ob, bone_name):
    attach_armature(ob)
    vg = ob.vertex_groups.new(name=bone_name)
    vg.add(list(range(len(ob.data.vertices))), 1.0, "REPLACE")

def clean_and_limit_weights(ob, fallback_bone="mixamorig:Hips"):
    """Ensure EVERY vertex has >=1 deform weight, <=4 influences, and normalized sum=1.0!"""
    deform_names = {b.name for b in arm_data.bones if b.use_deform}
    # Build index -> bone_name map
    idx_to_name = {g.index: g.name for g in ob.vertex_groups}
    fallback_vg = ob.vertex_groups.get(fallback_bone) or ob.vertex_groups.new(name=fallback_bone)

    # First remove tiny weights & limit to top 4 deform bones per vertex
    for v in ob.data.vertices:
        dws = [(g.group, g.weight) for g in v.groups if idx_to_name.get(g.group) in deform_names and g.weight > 1e-4]
        if not dws:
            fallback_vg.add([v.index], 1.0, "REPLACE")
            continue
        dws.sort(key=lambda x: -x[1])
        keep = dws[:4]
        drop = dws[4:]
        for g_idx, _ in drop:
            ob.vertex_groups[g_idx].remove([v.index])
        s = sum(w for _, w in keep)
        if s > 1e-6:
            for g_idx, w in keep:
                ob.vertex_groups[g_idx].add([v.index], w / s, "REPLACE")

# 2A) Bind Elaina_BaseBody via Bone Heat ONLY to humanoid body bones!
body = bpy.data.objects["Elaina_BaseBody"]
non_body_bones = set(SECONDARY_DEFORM_BONES + FACE_DEFORM_BONES + ["mixamorig:Head"])
for bn in non_body_bones:
    if bn in arm_data.bones:
        arm_data.bones[bn].use_deform = False

for o in bpy.context.view_layer.objects:
    o.select_set(False)
body.select_set(True)
rig.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.parent_set(type="ARMATURE_AUTO")

# Re-enable deform on all face & secondary bones
for bn in non_body_bones:
    if bn in arm_data.bones:
        arm_data.bones[bn].use_deform = True

# Clean BaseBody weights (nearest-bone fallback if heat missed any tiny toe/finger vert!)
bone_segs = {
    b.name: (b.head_local.copy(), b.tail_local.copy())
    for b in arm_data.bones
    if b.use_deform and b.name not in non_body_bones
}
def pt_seg_dist(p, a, b):
    ab = b - a
    l2 = ab.length_squared
    if l2 < 1e-10:
        return (p - a).length
    t = max(0.0, min(1.0, (p - a).dot(ab) / l2))
    return (p - (a + ab * t)).length

idx_to_name_b = {g.index: g.name for g in body.vertex_groups}
for v in body.data.vertices:
    dws = [g for g in v.groups if idx_to_name_b.get(g.group) in bone_segs and g.weight > 1e-4]
    if not dws:
        best_bn = min(bone_segs.keys(), key=lambda bn: pt_seg_dist(v.co, *bone_segs[bn]))
        vg = body.vertex_groups.get(best_bn) or body.vertex_groups.new(name=best_bn)
        vg.add([v.index], 1.0, "REPLACE")

# Guarantee clean flat neck seam (top 10mm of Elaina_BaseBody) is 100% mixamorig:Neck so Head_Anime mates seamlessly!
vg_neck = body.vertex_groups.get("mixamorig:Neck") or body.vertex_groups.new(name="mixamorig:Neck")
for v in body.data.vertices:
    if v.co.z > 1.312:
        for g in list(v.groups):
            body.vertex_groups[g.group].remove([v.index])
        vg_neck.add([v.index], 1.0, "REPLACE")

clean_and_limit_weights(body, "mixamorig:Hips")
for md in body.modifiers:
    if md.type == "ARMATURE":
        md.use_deform_preserve_volume = True

# 2B) Data Transfer weights from Elaina_BaseBody -> Underwear, Blouse, Boots, and upper Robe!
def transfer_from_body(ob):
    attach_armature(ob)
    select_only(ob)
    dt = ob.modifiers.new("DT_Weights", "DATA_TRANSFER")
    dt.object = body
    dt.use_vert_data = True
    dt.data_types_verts = {"VGROUP_WEIGHTS"}
    dt.vert_mapping = "POLYINTERP_NEAREST"
    bpy.ops.object.datalayout_transfer(modifier=dt.name)
    bpy.ops.object.modifier_apply(modifier=dt.name)
    clean_and_limit_weights(ob, "mixamorig:Spine1")

for gname in ("Underwear_Spats", "Underwear_Camisole", "Blouse_Shirt", "Boot_L", "Boot_R"):
    transfer_from_body(bpy.data.objects[gname])

# 2C) Robe_Witch: Data Transfer upper torso & sleeves from BaseBody, smooth blend lower flared tails (z < 0.85) into Robe_Tail_L/R/B_01..03!
robe = bpy.data.objects["Robe_Witch"]
transfer_from_body(robe)

robe_tail_chains = {
    "L": ["Robe_Tail_L_01", "Robe_Tail_L_02", "Robe_Tail_L_03"],
    "R": ["Robe_Tail_R_01", "Robe_Tail_R_02", "Robe_Tail_R_03"],
    "B": ["Robe_Tail_B_01", "Robe_Tail_B_02", "Robe_Tail_B_03"],
}
for bns in robe_tail_chains.values():
    for bn in bns:
        if bn not in robe.vertex_groups:
            robe.vertex_groups.new(name=bn)

for v in robe.data.vertices:
    p = v.co
    # Lower flared skirt of robe (below waist z=0.86, clear of wrists/sleeves -> sleeves sit above z=0.88!)
    if p.z < 0.86:
        tail_f = max(0.0, min(1.0, (0.86 - p.z) / 0.14))  # 0 at waist -> 1.0 below z=0.72
        # Pick dominant & neighbor tail chains smoothly by azimuth (L = +X, R = -X, B = +Y back)
        wL = max(0.0, p.x / max(0.08, math.hypot(p.x, max(0.0, p.y))))
        wR = max(0.0, -p.x / max(0.08, math.hypot(p.x, max(0.0, p.y))))
        wB = max(0.0, (p.y + 0.04) / max(0.08, math.hypot(p.x, p.y + 0.04)))
        if p.y > 0.06 and abs(p.x) < 0.18:
            wB *= 1.6
        sw = wL + wR + wB + 1e-6
        wL, wR, wB = wL / sw, wR / sw, wB / sw
        # Vertical chain bone index along z in [0.86 .. 0.20]
        zt = max(0.0, min(1.0, (0.86 - p.z) / 0.64))
        def chain_seg_weights(t):
            # 3 bones: 0 (0..0.4), 1 (0.3..0.75), 2 (0.65..1.0)
            w0 = max(0.0, 1.0 - t / 0.45)
            w2 = max(0.0, (t - 0.55) / 0.45)
            w1 = max(0.0, 1.0 - w0 - w2)
            return w0, w1, w2
        s0, s1, s2 = chain_seg_weights(zt)
        # Scale down existing body weights by (1 - tail_f)
        for g in list(v.groups):
            nw = g.weight * (1.0 - tail_f)
            if nw < 1e-4:
                robe.vertex_groups[g.group].remove([v.index])
            else:
                robe.vertex_groups[g.group].add([v.index], nw, "REPLACE")
        # Add tail chain weights
        for key, kw in (("L", wL), ("R", wR), ("B", wB)):
            if kw > 0.05:
                for bn, sw_b in zip(robe_tail_chains[key], (s0, s1, s2)):
                    wt = tail_f * kw * sw_b
                    if wt > 1e-3:
                        robe.vertex_groups[bn].add([v.index], wt, "ADD")

clean_and_limit_weights(robe, "mixamorig:Hips")

# 2D) Skirt_Pleated: waistband (z >= 0.87) -> mixamorig:Hips, pleats smoothly weighted across 8 radial Skirt_01..08 bones!
skirt = bpy.data.objects["Skirt_Pleated"]
attach_armature(skirt)
vg_s_hips = skirt.vertex_groups.new(name="mixamorig:Hips")
skirt_vgs = [skirt.vertex_groups.new(name=bn) for bn in SKIRT_BONES]
for v in skirt.data.vertices:
    p = v.co
    ang = math.atan2(p.y - 0.010, p.x) % (2.0 * math.pi)
    f_idx = ang / (2.0 * math.pi / 8.0)
    i0 = int(math.floor(f_idx)) % 8
    i1 = (i0 + 1) % 8
    frac = f_idx - math.floor(f_idx)
    skirt_f = max(0.0, min(1.0, (0.905 - p.z) / 0.085))
    w_hip = 1.0 - skirt_f
    if w_hip > 1e-3:
        vg_s_hips.add([v.index], w_hip, "REPLACE")
    if skirt_f > 1e-3:
        skirt_vgs[i0].add([v.index], skirt_f * (1.0 - frac), "ADD")
        skirt_vgs[i1].add([v.index], skirt_f * frac, "ADD")
clean_and_limit_weights(skirt, "mixamorig:Hips")

# 2E) Blouse_Ribbon: knot & bow loops -> Spine2, hanging tails -> Ribbon_L_01..02 & Ribbon_R_01..02!
ribbon = bpy.data.objects["Blouse_Ribbon"]
attach_armature(ribbon)
vg_sp2 = ribbon.vertex_groups.new(name="mixamorig:Spine2")
vg_rl1 = ribbon.vertex_groups.new(name="Ribbon_L_01")
vg_rl2 = ribbon.vertex_groups.new(name="Ribbon_L_02")
vg_rr1 = ribbon.vertex_groups.new(name="Ribbon_R_01")
vg_rr2 = ribbon.vertex_groups.new(name="Ribbon_R_02")
for v in ribbon.data.vertices:
    p = v.co
    if p.z >= 1.135:
        vg_sp2.add([v.index], 1.0, "REPLACE")
    else:
        t = max(0.0, min(1.0, (1.135 - p.z) / 0.135))
        b1, b2 = (vg_rl1, vg_rl2) if p.x >= 0 else (vg_rr1, vg_rr2)
        if t < 0.5:
            f = t / 0.5
            vg_sp2.add([v.index], max(0.0, 1.0 - f), "REPLACE")
            b1.add([v.index], f, "ADD")
        else:
            f = (t - 0.5) / 0.5
            b1.add([v.index], 1.0 - f, "REPLACE")
            b2.add([v.index], f, "ADD")
clean_and_limit_weights(ribbon, "mixamorig:Spine2")

# 2F) Head_Anime + ALL 3D Eye & Mouth objects!
head = bpy.data.objects["Head_Anime"]
attach_armature(head)
vg_hd = head.vertex_groups.new(name="mixamorig:Head")
vg_nk = head.vertex_groups.new(name="mixamorig:Neck")
vg_jw = head.vertex_groups.new(name="Jaw")

mc = Vector(FACE["mouth_center"])  # (0.0, -0.08764, 1.3315)
for v in head.data.vertices:
    p = v.co
    # Smooth neck seam blend ONLY in lowest 14mm of neck collar (1.325..1.339, y > -0.045)
    if p.z < 1.338 and p.y > -0.042:
        nf = max(0.0, min(1.0, (1.338 - p.z) / 0.014))
        vg_nk.add([v.index], nf, "REPLACE")
        vg_hd.add([v.index], 1.0 - nf, "REPLACE")
        continue
    # Smooth elliptical Jaw weight strictly BELOW the ripped mouth seam (p.z < mc.z - 0.0005, front face p.y < -0.020)!
    jw = 0.0
    if p.z < mc.z - 0.0005 and p.y < -0.022:
        dx = abs(p.x) / 0.044
        dz = (mc.z - p.z) / 0.036
        dy = (-0.022 - p.y) / 0.068
        # Smooth bell peaking on lower lip & chin tip, zero at mouth corners & jaw hinges!
        radial = max(0.0, 1.0 - (dx * dx) * 0.85)
        depth_w = max(0.0, min(1.0, dy * 1.4))
        lip_ramp = max(0.0, min(1.0, dz * 3.5))
        chin_fade = max(0.0, min(1.0, (p.z - 1.288) / 0.015)) if p.z < 1.303 else 1.0
        jw = max(0.0, min(1.0, radial * depth_w * lip_ramp * (0.65 + 0.35 * chin_fade)))
    if jw > 0.01:
        vg_jw.add([v.index], jw, "REPLACE")
        vg_hd.add([v.index], 1.0 - jw, "REPLACE")
    else:
        vg_hd.add([v.index], 1.0, "REPLACE")
clean_and_limit_weights(head, "mixamorig:Head")

# Rigid bindings for all 3D eye, eyelid, lash, brow, mouth cavity, gums, teeth, smile line!
RIGID_FACE_MAP = {
    "Eye_L":           "Eye_L",
    "Iris_L":          "Eye_L",
    "Eye_R":           "Eye_R",
    "Iris_R":          "Eye_R",
    "Eyelid_L_Upper":  "Eyelid_L_Upper",
    "Eyelash_L":       "Eyelid_L_Upper",   # lashes sweep down smoothly WITH upper lid!
    "Eyelid_L_Lower":  "Eyelid_L_Lower",
    "LowerLash_L":     "Eyelid_L_Lower",
    "Eyelid_R_Upper":  "Eyelid_R_Upper",
    "Eyelash_R":       "Eyelid_R_Upper",
    "Eyelid_R_Lower":  "Eyelid_R_Lower",
    "LowerLash_R":     "Eyelid_R_Lower",
    "EyelidCrease_L":  "mixamorig:Head",
    "EyelidCrease_R":  "mixamorig:Head",
    "Eyebrow_L":       "mixamorig:Head",
    "Eyebrow_R":       "mixamorig:Head",
    "Mouth_Cavity":    "mixamorig:Head",
    "Gums_Upper":      "mixamorig:Head",
    "Teeth_Upper":     "mixamorig:Head",
    "Gums_Lower":      "Jaw",
    "Teeth_Lower":     "Jaw",
    "Mouth_SmileLine": "mixamorig:Head",
}
for oname, bname in RIGID_FACE_MAP.items():
    ob = bpy.data.objects.get(oname)
    if ob:
        assign_rigid_weight(ob, bname)

# Tongue smooth weights across Tongue_01 / Tongue_02
tongue = bpy.data.objects["Tongue"]
attach_armature(tongue)
vg_t1 = tongue.vertex_groups.new(name="Tongue_01")
vg_t2 = tongue.vertex_groups.new(name="Tongue_02")
for v in tongue.data.vertices:
    f = max(0.0, min(1.0, (-0.056 - v.co.y) / 0.014))
    vg_t1.add([v.index], 1.0 - f, "REPLACE")
    vg_t2.add([v.index], f, "ADD")
clean_and_limit_weights(tongue, "Tongue_01")

# 2G) Hair_Elaina: Scalp & bangs -> Head; Back curtain -> Hair_Back_L/C/R_01..03; Side locks -> Hair_Side_L/R_01..02; Braid/left lock -> Hair_Braid_L_01..03!
hair = bpy.data.objects["Hair_Elaina"]
attach_armature(hair)
hair_vg_names = [
    "mixamorig:Head",
    "Hair_Back_C_01","Hair_Back_C_02","Hair_Back_C_03",
    "Hair_Back_L_01","Hair_Back_L_02","Hair_Back_L_03",
    "Hair_Back_R_01","Hair_Back_R_02","Hair_Back_R_03",
    "Hair_Side_L_01","Hair_Side_L_02",
    "Hair_Side_R_01","Hair_Side_R_02",
    "Hair_Braid_L_01","Hair_Braid_L_02","Hair_Braid_L_03",
]
hvgs = {n: hair.vertex_groups.new(name=n) for n in hair_vg_names}

for v in hair.data.vertices:
    p = v.co
    # Crown & upper bangs (z >= 1.43) stay cleanly rigid on Head!
    if p.z >= 1.43:
        hvgs["mixamorig:Head"].add([v.index], 1.0, "REPLACE")
        continue
    # Bangs directly across forehead (|x| < 0.072, y < -0.05) stay rigid on Head!
    if abs(p.x) < 0.072 and p.y < -0.05:
        hvgs["mixamorig:Head"].add([v.index], 1.0, "REPLACE")
        continue
    # Back curtain (y >= 0.02)
    if p.y >= 0.02:
        t = max(0.0, min(1.0, (1.43 - p.z) / 0.43))
        # Blend across L / C / R back chains by X
        wL = max(0.0, min(1.0, (p.x - 0.02) / 0.07))
        wR = max(0.0, min(1.0, (-p.x - 0.02) / 0.07))
        wC = max(0.0, 1.0 - wL - wR)
        sw = wL + wC + wR + 1e-6
        wL, wC, wR = wL / sw, wC / sw, wR / sw
        w_hd = max(0.0, 1.0 - t / 0.25)
        w_c1 = max(0.0, 1.0 - abs(t - 0.35) / 0.35) * (1.0 - w_hd)
        w_c2 = max(0.0, 1.0 - abs(t - 0.70) / 0.35) * (1.0 - w_hd)
        w_c3 = max(0.0, (t - 0.65) / 0.35) * (1.0 - w_hd)
        cs = w_c1 + w_c2 + w_c3 + 1e-6
        w_c1, w_c2, w_c3 = (1.0 - w_hd) * w_c1 / cs, (1.0 - w_hd) * w_c2 / cs, (1.0 - w_hd) * w_c3 / cs
        if w_hd > 1e-3:
            hvgs["mixamorig:Head"].add([v.index], w_hd, "ADD")
        # Pick dominant back chain to stay cleanly <= 4 bone influences!
        dom = "L" if (wL >= wC and wL >= wR) else ("R" if (wR >= wC and wR >= wL) else "C")
        for bidx, wb in ((1, w_c1), (2, w_c2), (3, w_c3)):
            if wb > 1e-3:
                hvgs[f"Hair_Back_{dom}_{bidx:02d}"].add([v.index], wb, "ADD")
    elif p.x > 0.055:
        # Left braid & gold-tied front lock (+X side, y < 0.02)
        t = max(0.0, min(1.0, (1.43 - p.z) / 0.38))
        if p.y < -0.055 or p.z < 1.26:
            # Braid + front tied tail
            w_hd = max(0.0, 1.0 - t / 0.22)
            b1 = max(0.0, 1.0 - abs(t - 0.35) / 0.35)
            b2 = max(0.0, 1.0 - abs(t - 0.68) / 0.35)
            b3 = max(0.0, (t - 0.65) / 0.35)
            bs = b1 + b2 + b3 + 1e-6
            if w_hd > 1e-3:
                hvgs["mixamorig:Head"].add([v.index], w_hd, "ADD")
            for k, wk in ((1, b1), (2, b2), (3, b3)):
                val = (1.0 - w_hd) * wk / bs
                if val > 1e-3:
                    hvgs[f"Hair_Braid_L_{k:02d}"].add([v.index], val, "ADD")
        else:
            w_hd = max(0.0, 1.0 - t / 0.30)
            b1 = (1.0 - w_hd) * max(0.0, 1.0 - max(0.0, (t - 0.45) / 0.55))
            b2 = (1.0 - w_hd) - b1
            if w_hd > 1e-3: hvgs["mixamorig:Head"].add([v.index], w_hd, "ADD")
            if b1 > 1e-3: hvgs["Hair_Side_L_01"].add([v.index], b1, "ADD")
            if b2 > 1e-3: hvgs["Hair_Side_L_02"].add([v.index], b2, "ADD")
    else:
        # Right front lock (-X side, y < 0.02)
        t = max(0.0, min(1.0, (1.43 - p.z) / 0.31))
        w_hd = max(0.0, 1.0 - t / 0.28)
        b1 = (1.0 - w_hd) * max(0.0, 1.0 - max(0.0, (t - 0.45) / 0.55))
        b2 = (1.0 - w_hd) - b1
        if w_hd > 1e-3: hvgs["mixamorig:Head"].add([v.index], w_hd, "ADD")
        if b1 > 1e-3: hvgs["Hair_Side_R_01"].add([v.index], b1, "ADD")
        if b2 > 1e-3: hvgs["Hair_Side_R_02"].add([v.index], b2, "ADD")

clean_and_limit_weights(hair, "mixamorig:Head")

if ahoge:
    assign_rigid_weight(ahoge, "Hair_Ahoge_01")

# 2H) P09_Accessories: WitchHat (socket + tip bounce), HatCharm (pendulum!), Brooch (chest socket!)
hat = bpy.data.objects["Accessory_WitchHat"]
attach_armature(hat)
vg_hs = hat.vertex_groups.new(name="Hat_Top_Socket")
vg_ht1 = hat.vertex_groups.new(name="Hat_Tip_01")
vg_ht2 = hat.vertex_groups.new(name="Hat_Tip_02")
for v in hat.data.vertices:
    p = v.co
    # Only bent upper crown tip (z > 1.66 and x > 0.04) bends gently with Hat_Tip_01/02; brim & lower crown stay rock solid on Hat_Top_Socket!
    if p.z > 1.66 and p.x > 0.04:
        t = max(0.0, min(1.0, (p.x - 0.04) / 0.22))
        if t < 0.5:
            f = t / 0.5
            vg_hs.add([v.index], 1.0 - f, "REPLACE")
            vg_ht1.add([v.index], f, "ADD")
        else:
            f = (t - 0.5) / 0.5
            vg_ht1.add([v.index], 1.0 - f, "REPLACE")
            vg_ht2.add([v.index], f, "ADD")
    else:
        vg_hs.add([v.index], 1.0, "REPLACE")
clean_and_limit_weights(hat, "Hat_Top_Socket")

assign_rigid_weight(bpy.data.objects["Accessory_HatCharm"], "Hat_Charm_Pendulum")
assign_rigid_weight(bpy.data.objects["Accessory_Brooch"],   "Chest_L_Socket")

# ---------------------------------------------------------------------------
# 3. ANTI-CLIPPING MODULAR MASK MODIFIERS ON Elaina_BaseBody (PDF Page 5 Step 4!)
# ---------------------------------------------------------------------------
vg_mc = body.vertex_groups.new(name="MaskVG_Clothes")
vg_mb = body.vertex_groups.new(name="MaskVG_Boots")
mc_ids, mb_ids = [], []
for v in body.data.vertices:
    p = v.co
    # Torso & upper thighs covered by Blouse + Skirt (kept cleanly clear of neck z>1.255, wrists x>0.38, and visible thighs z<0.70!)
    in_torso = (0.715 < p.z < 1.245 and abs(p.x) < 0.21)
    in_sleeves = (0.960 < p.z < 1.240 and 0.12 <= abs(p.x) < 0.365)
    if in_torso or in_sleeves:
        mc_ids.append(v.index)
    # Bare feet & lower ankles fully enclosed inside Boot_L / Boot_R (below boot cuff rim z < 0.165!)
    if p.z < 0.165:
        mb_ids.append(v.index)

vg_mc.add(mc_ids, 1.0, "REPLACE")
vg_mb.add(mb_ids, 1.0, "REPLACE")

m_clothes = body.modifiers.new("Mask_Clothes", "MASK")
m_clothes.vertex_group = "MaskVG_Clothes"
m_clothes.invert_vertex_group = True
m_clothes.show_viewport = False
m_clothes.show_render = False

m_boots = body.modifiers.new("Mask_Boots", "MASK")
m_boots.vertex_group = "MaskVG_Boots"
m_boots.invert_vertex_group = True
m_boots.show_viewport = True
m_boots.show_render = True

# ---------------------------------------------------------------------------
# 4. FACIAL BLENDSHAPES / SHAPE KEYS (Head_Anime) & RIG DRIVERS!
# ---------------------------------------------------------------------------
head.shape_key_add(name="Basis", from_mix=False)
head.data.shape_keys.use_relative = True
basis_co = [v.co.copy() for v in head.data.vertices]
mc = Vector(FACE["mouth_center"])   # (0.0, -0.08764, 1.3315)
mhw = FACE["mouth_hw"]              # 0.0135

def make_key(name, fn):
    sk = head.shape_key_add(name=name, from_mix=False)
    for i, co in enumerate(basis_co):
        sk.data[i].co = co + fn(co)
    return sk

def gauss(val, sigma):
    return math.exp(-0.5 * (val / sigma) ** 2)

def corner_arch(x, hw=0.0155):
    """Smooth anime lip arch: 1.0 at center (x=0), smoothly tapers to 0.0 at mouth corners (|x|>=hw) -> rounded oval mouth!"""
    t = min(1.0, abs(x) / hw)
    return math.cos(0.5 * math.pi * t) ** 1.25

# Viseme A: smooth rounded anime open "A" mouth (upper lip arches up +3.5mm, lower lip arches down -7.5mm, 0 corner pinch!)
make_key("vis_A", lambda p: (
    Vector((
        -p.x * 0.06 * gauss(p.z - mc.z, 0.016) * gauss(p.x, 0.022),
        0.0012 * gauss(p.z - mc.z, 0.016) * corner_arch(p.x, 0.020),
        (0.0038 if p.z >= mc.z - 0.0002 else -0.0075) * gauss(p.z - mc.z, 0.015) * corner_arch(p.x, 0.0175),
    )) if (p.y < -0.055 and abs(p.x) < 0.042 and abs(p.z - mc.z) < 0.036) else Vector()
))

# Viseme I: wide cheerful stretched corners!
make_key("vis_I", lambda p: (
    Vector((
        (0.0052 if p.x >= 0 else -0.0052) * gauss(abs(p.x) - mhw, 0.014) * gauss(p.z - mc.z, 0.014),
        0.0020 * gauss(abs(p.x) - mhw, 0.012) * gauss(p.z - mc.z, 0.014),
        (0.0022 if p.z >= mc.z else -0.0028) * corner_arch(p.x, 0.018) * gauss(p.z - mc.z, 0.012),
    )) if (p.y < -0.055 and abs(p.x) < 0.045 and abs(p.z - mc.z) < 0.030) else Vector()
))

# Viseme U: narrow pursed forward lips!
make_key("vis_U", lambda p: (
    Vector((
        -p.x * 0.34 * gauss(p.z - mc.z, 0.016) * gauss(p.x, 0.024),
        -0.0052 * gauss(p.x, 0.018) * gauss(p.z - mc.z, 0.014),
        (0.0018 if p.z >= mc.z else -0.0026) * corner_arch(p.x, 0.014) * gauss(p.z - mc.z, 0.010),
    )) if (p.y < -0.055 and abs(p.x) < 0.040 and abs(p.z - mc.z) < 0.030) else Vector()
))

# Viseme E: medium wide open vowel
make_key("vis_E", lambda p: (
    Vector((
        (0.0038 if p.x >= 0 else -0.0038) * gauss(abs(p.x) - mhw, 0.014) * gauss(p.z - mc.z, 0.014),
        0.0014 * gauss(abs(p.x) - mhw, 0.012) * gauss(p.z - mc.z, 0.014),
        (0.0028 if p.z >= mc.z else -0.0044) * corner_arch(p.x, 0.018) * gauss(p.z - mc.z, 0.013),
    )) if (p.y < -0.055 and abs(p.x) < 0.042 and abs(p.z - mc.z) < 0.032) else Vector()
))

# Viseme O: tall rounded oval anime "O" lips
make_key("vis_O", lambda p: (
    Vector((
        -p.x * 0.28 * gauss(p.z - mc.z, 0.018) * gauss(p.x, 0.024),
        -0.0035 * gauss(p.x, 0.018) * gauss(p.z - mc.z, 0.016),
        (0.0032 if p.z >= mc.z else -0.0058) * corner_arch(p.x, 0.015) * gauss(p.z - mc.z, 0.015),
    )) if (p.y < -0.055 and abs(p.x) < 0.042 and abs(p.z - mc.z) < 0.034) else Vector()
))

# Mouth Smile: lifted corners + gentle happy cheek puff!
make_key("mouthSmile", lambda p: (
    Vector((
        (0.0042 if p.x >= 0 else -0.0042) * gauss(abs(p.x) - mhw, 0.015) * gauss(p.z - mc.z, 0.016),
        0.0028 * gauss(abs(p.x) - mhw, 0.014) * gauss(p.z - mc.z, 0.016),
        0.0052 * gauss(abs(p.x) - mhw, 0.012) * gauss(p.z - mc.z, 0.016)
        + 0.0022 * gauss(abs(p.x) - 0.038, 0.018) * gauss(p.z - 1.362, 0.016),
    )) if (p.y < -0.050 and abs(p.x) < 0.062 and 1.305 < p.z < 1.390) else Vector()
))

# Mouth Frown: downturned outer corners
make_key("mouthFrown", lambda p: (
    Vector((
        -p.x * 0.06 * gauss(p.z - mc.z, 0.014),
        0.0010 * gauss(abs(p.x) - mhw, 0.012) * gauss(p.z - mc.z, 0.014),
        -0.0045 * gauss(abs(p.x) - mhw, 0.012) * gauss(p.z - mc.z, 0.014),
    )) if (p.y < -0.055 and abs(p.x) < 0.042 and abs(p.z - mc.z) < 0.028) else Vector()
))

# Brow Up & Brow Down (also add matching keys on Eyebrow_L/R!)
make_key("browUp", lambda p: (
    Vector((0.0, 0.0, 0.0038 * gauss(p.z - 1.432, 0.014) * gauss(abs(p.x) - 0.040, 0.026)))
    if (p.y < -0.055 and 1.410 < p.z < 1.460) else Vector()
))
make_key("browDown", lambda p: (
    Vector((0.0, 0.0, -0.0036 * gauss(p.z - 1.432, 0.014) * gauss(abs(p.x) - 0.028, 0.022)))
    if (p.y < -0.055 and 1.410 < p.z < 1.460) else Vector()
))

# Add matching brow shape keys on Eyebrow_L and Eyebrow_R so brows visibly animate!
for b_ob_name in ("Eyebrow_L", "Eyebrow_R"):
    bob = bpy.data.objects[b_ob_name]
    bob.shape_key_add(name="Basis", from_mix=False)
    b0 = [v.co.copy() for v in bob.data.vertices]
    sk_u = bob.shape_key_add(name="browUp", from_mix=False)
    sk_d = bob.shape_key_add(name="browDown", from_mix=False)
    for i, co in enumerate(b0):
        sk_u.data[i].co = co + Vector((0.0, 0.0, 0.0055))
        inner_f = max(0.0, min(1.0, (0.055 - abs(co.x)) / 0.032))
        sk_d.data[i].co = co + Vector((0.0, 0.0, -0.0055 * inner_f))

# Custom Rig Properties (0..1) + Scripted Drivers!
RIG_PROPS = [
    ("blink", 0.0), ("blink_L", 0.0), ("blink_R", 0.0),
    ("mouth_open", 0.0),
    ("vis_A", 0.0), ("vis_I", 0.0), ("vis_U", 0.0), ("vis_E", 0.0), ("vis_O", 0.0),
    ("smile", 0.0), ("frown", 0.0), ("brow_up", 0.0), ("brow_down", 0.0),
    ("use_hat", 1.0),
]
for pname, default_val in RIG_PROPS:
    rig[pname] = float(default_val)
    ui = rig.id_properties_ui(pname)
    ui.update(min=0.0, max=1.0, soft_min=0.0, soft_max=1.0)

def add_rig_driver(target_id, data_path, index, var_map, expr):
    fc = target_id.driver_add(data_path, index) if index is not None else target_id.driver_add(data_path)
    drv = fc.driver
    drv.type = "SCRIPTED"
    for vname, prop_name in var_map.items():
        var = drv.variables.new()
        var.name = vname
        var.type = "SINGLE_PROP"
        t = var.targets[0]
        t.id_type = "OBJECT"
        t.id = rig
        t.data_path = f'["{prop_name}"]'
    drv.expression = expr

# Use XYZ Euler rotation on pose bones driven by drivers (eyelids & jaw)
for bn in ("Eyelid_L_Upper", "Eyelid_L_Lower", "Eyelid_R_Upper", "Eyelid_R_Lower", "Jaw"):
    rig.pose.bones[bn].rotation_mode = "XYZ"

# Blink drivers: Upper lid closes flush DOWN (-64 deg = -1.12 rad), Lower lid lifts UP (+22 deg = +0.38 rad) -> seamless 100% closed blink!
for side in ("L", "R"):
    add_rig_driver(
        rig, f'pose.bones["Eyelid_{side}_Upper"].rotation_euler', 0,
        {"b": "blink", "bs": f"blink_{side}"},
        "-1.12 * min(1.0, b + bs)",
    )
    add_rig_driver(
        rig, f'pose.bones["Eyelid_{side}_Lower"].rotation_euler', 0,
        {"b": "blink", "bs": f"blink_{side}"},
        "0.38 * min(1.0, b + bs)",
    )

# Jaw open driver: combines mouth_open + visemes cleanly (max -14 deg = -0.244 rad around local +X)!
add_rig_driver(
    rig, 'pose.bones["Jaw"].rotation_euler', 0,
    {"m": "mouth_open", "a": "vis_A", "i": "vis_I", "u": "vis_U", "e": "vis_E", "o": "vis_O"},
    "-0.244 * min(1.0, m + 0.92*a + 0.28*i + 0.32*u + 0.56*e + 0.78*o)",
)

# Hide Mouth_SmileLine automatically when mouth opens (> 0.12) so interior mouth cavity/teeth/tongue shine cleanly!
smile_line = bpy.data.objects["Mouth_SmileLine"]
for hprop in ("hide_viewport", "hide_render"):
    add_rig_driver(
        smile_line, hprop, None,
        {"m": "mouth_open", "a": "vis_A", "i": "vis_I", "u": "vis_U", "e": "vis_E", "o": "vis_O"},
        "(m + a + i + u + e + o) > 0.12",
    )

# Shape key drivers on Head_Anime & Eyebrow_L/R!
sk_map = {
    "vis_A": "vis_A", "vis_I": "vis_I", "vis_U": "vis_U", "vis_E": "vis_E", "vis_O": "vis_O",
    "mouthSmile": "smile", "mouthFrown": "frown", "browUp": "brow_up", "browDown": "brow_down",
}
for kname, pname in sk_map.items():
    add_rig_driver(head.data.shape_keys, f'key_blocks["{kname}"].value', None, {"v": pname}, "v")
for b_ob_name in ("Eyebrow_L", "Eyebrow_R"):
    bob = bpy.data.objects[b_ob_name]
    add_rig_driver(bob.data.shape_keys, 'key_blocks["browUp"].value', None, {"v": "brow_up"}, "v")
    add_rig_driver(bob.data.shape_keys, 'key_blocks["browDown"].value', None, {"v": "brow_down"}, "v")

# use_hat driver: toggles WitchHat + HatCharm vs Hair_Ahoge cleanly!
for hob_name in ("Accessory_WitchHat", "Accessory_HatCharm"):
    hob = bpy.data.objects[hob_name]
    for hprop in ("hide_viewport", "hide_render"):
        add_rig_driver(hob, hprop, None, {"h": "use_hat"}, "h < 0.5")
if ahoge:
    for hprop in ("hide_viewport", "hide_render"):
        add_rig_driver(ahoge, hprop, None, {"h": "use_hat"}, "h >= 0.5")

# ---------------------------------------------------------------------------
# 5. HAND-KEYED 24 FPS GAME ANIMATION CLIPS (Elaina_Idle, Elaina_Walk_Cycle, Elaina_Facial_Demo)
#    All stored on Elaina_Rig as NLA-backed Actions for native GLB & FBX export!
# ---------------------------------------------------------------------------
sc = bpy.context.scene
sc.render.fps = 24

# Set Euler XYZ on all pose bones for clean predictable hand-keyed animation!
for pb in rig.pose.bones:
    pb.rotation_mode = "XYZ"

def clear_pose():
    for pb in rig.pose.bones:
        pb.location = Vector((0, 0, 0))
        pb.rotation_euler = Euler((0, 0, 0), "XYZ")
        pb.scale = Vector((1, 1, 1))
    for pname, default_val in RIG_PROPS:
        rig[pname] = float(default_val)

def key_bones(frame, bone_rots, bone_locs=None, prop_vals=None):
    sc.frame_set(frame)
    for bn, degs in bone_rots.items():
        pb = rig.pose.bones[bn]
        pb.rotation_euler = Euler(tuple(math.radians(a) for a in degs), "XYZ")
        pb.keyframe_insert(data_path="rotation_euler", frame=frame)
    if bone_locs:
        for bn, loc in bone_locs.items():
            pb = rig.pose.bones[bn]
            pb.location = Vector(loc)
            pb.keyframe_insert(data_path="location", frame=frame)
    if prop_vals:
        for pn, pv in prop_vals.items():
            rig[pn] = float(pv)
            rig.keyframe_insert(data_path=f'["{pn}"]', frame=frame)

def start_action(name):
    clear_pose()
    act = bpy.data.actions.new(name=name)
    act.use_fake_user = True
    if not rig.animation_data:
        rig.animation_data_create()
    rig.animation_data.action = act
    return act

def push_to_nla(act, start_frame=1, mute=True):
    tr = rig.animation_data.nla_tracks.new()
    tr.name = act.name
    tr.mute = mute
    st = tr.strips.new(act.name, start_frame, act)
    st.mute = mute

# --- CLIP 1: Elaina_Idle (Frames 1..49, 2.0s seamless loop at 24 fps!) ---
# Note on bone axes (facing -Y, roll (0,-1,0)):
#   Spine/Hips/Legs: +Y = along bone, +Z = forward (-Y world) or check sign via stress render!
#   Arms (A-pose 45 deg): lowering arms relaxed toward body = rotate around +Z or +Y (we will verify visually!)
act_idle = start_action("Elaina_Idle")
idle_frames = [1, 13, 25, 37, 49]
for idx_f, fr in enumerate(idle_frames):
    ph = 2.0 * math.pi * (fr - 1) / 48.0
    breath = math.sin(ph)
    sway = math.sin(ph)
    lag = math.sin(ph - 0.65)
    # Gentle natural A-pose -> relaxed witch idle stance
    rots = {
        "mixamorig:Hips":          (0.0, 1.2 * sway, 0.0),
        "mixamorig:Spine":         (1.2 * breath, -0.8 * sway, 0.0),
        "mixamorig:Spine1":        (1.8 * breath, -0.6 * sway, 0.0),
        "mixamorig:Spine2":        (1.4 * breath, 0.0, 0.0),
        "mixamorig:Neck":          (-1.0 * breath, 0.5 * sway, 0.0),
        "mixamorig:Head":          (-1.4 * breath, 1.5 * sway, 1.2 * math.cos(ph)),
        "mixamorig:LeftArm":       (0.0, 0.0, -24.0 - 2.0 * breath),
        "mixamorig:LeftForeArm":   (8.0 + 1.5 * breath, 0.0, -4.0),
        "mixamorig:RightArm":      (0.0, 0.0,  24.0 + 2.0 * breath),
        "mixamorig:RightForeArm":  (8.0 + 1.5 * breath, 0.0,  4.0),
        "Hair_Back_C_01":          (2.2 * lag, 0.0, 0.0),
        "Hair_Back_L_01":          (1.8 * lag, 0.0, 1.5 * lag),
        "Hair_Back_R_01":          (1.8 * lag, 0.0, -1.5 * lag),
        "Hair_Braid_L_01":         (2.0 * lag, 0.0, 1.8 * lag),
        "Ribbon_L_01":             (2.5 * lag, 0.0, 0.0),
        "Ribbon_R_01":             (2.5 * lag, 0.0, 0.0),
        "Robe_Tail_L_01":          (0.0, 0.0, 2.5 * lag),
        "Robe_Tail_R_01":          (0.0, 0.0, -2.5 * lag),
        "Robe_Tail_B_01":          (2.5 * lag, 0.0, 0.0),
        "Hat_Tip_01":              (1.8 * lag, 0.0, 1.2 * lag),
        "Hat_Charm_Pendulum":      (3.0 * lag, 0.0, 4.5 * lag),
    }
    locs = {
        "mixamorig:Hips": (0.004 * sway, 0.003 * breath, 0.0),
    }
    key_bones(fr, rots, locs, {"smile": 0.25 + 0.08 * breath, "blink": 0.0})

# Add a crisp natural eye blink in Elaina_Idle around frames 28-34!
for fr, bv in ((27, 0.0), (30, 1.0), (34, 0.0)):
    key_bones(fr, {}, None, {"blink": bv})
push_to_nla(act_idle, 1, mute=True)

# --- CLIP 2: Elaina_Walk_Cycle (Frames 1..25 at 24 fps — exact blender-walk-cycle 3-frame blocking!) ---
# Frames: 1=Contact L, 4=Down L, 7=Passing L, 10=Up L, 13=Contact R, 16=Down R, 19=Passing R, 22=Up R, 25=1!
act_walk = start_action("Elaina_Walk_Cycle")

# Note: In our rig, Spine/Leg bones have +Y pointing along the bone (legs point DOWN -Z, roll (0,-1,0) -> +Z_local = world -Y forward!).
# By right-hand rule around +X_local (pointing +X on legs because (+Y=-Z) x (+Z=-Y) = (+X)!):
#   Wait: let's verify! Leg bone Y = (0,0,-1), Z = (0,-1,0) -> X = Y x Z = (0,0,-1) x (0,-1,0) = (-1,0,0)!
#   Wait: (0,0,-1) x (0,-1,0): i*(0 - (-1)*(-1)) = -1 -> X_local = (-1, 0, 0)!
#   Right-hand rule around X_local = (-1, 0, 0): thumb -X, fingers curl from Y=(0,0,-1) toward Z=(0,-1,0) = FORWARD (-Y)!
#   SO +ROT_X ON UPLEG SWINGS LEG FORWARD (-Y), AND -ROT_X ON LEG BENDS KNEE BACKWARD (+Y)!!
#   (And on Spine where Y=(0,0,+1) and Z=(0,-1,0), X = (0,0,1) x (0,-1,0) = (+1,0,0): +ROT_X pitches torso FORWARD (-Y)!)
#   We will visually confirm all 8 frames in walk_cycle_sheet.png right after Step 11!
WALK_KEY_POSES = [
    # frame, hips_up, hips_sway, hips_yaw, chest_yaw, L_hip, L_knee, L_foot, R_hip, R_knee, R_foot, L_arm_fwd, R_arm_fwd
    ( 1, -0.010,  0.000,  7.5, -6.5,  21.0,  -4.0,  11.0, -16.0, -10.0, -14.0, -14.0,  15.0), # Contact L
    ( 4, -0.028,  0.014,  8.5, -7.5,  15.0, -16.0,  -1.0, -18.0, -14.0, -18.0, -17.0,  18.0), # Down L (lowest)
    ( 7, -0.004,  0.017,  0.0,  0.0,   2.0,  -5.0,   0.0,   6.0, -40.0,  -8.0,  -2.0,   3.0), # Passing L
    (10,  0.013,  0.008, -6.0,  5.0, -12.0,  -5.0, -11.0,  22.0, -16.0,   7.0,  12.0, -12.0), # Up L (highest)
    (13, -0.010,  0.000, -7.5,  6.5, -16.0, -10.0, -14.0,  21.0,  -4.0,  11.0,  15.0, -14.0), # Contact R (mirror 1)
    (16, -0.028, -0.014, -8.5,  7.5, -18.0, -14.0, -18.0,  15.0, -16.0,  -1.0,  18.0, -17.0), # Down R (mirror 4)
    (19, -0.004, -0.017,  0.0,  0.0,   6.0, -40.0,  -8.0,   2.0,  -5.0,   0.0,   3.0,  -2.0), # Passing R (mirror 7)
    (22,  0.013, -0.008,  6.0, -5.0,  22.0, -16.0,   7.0, -12.0,  -5.0, -11.0, -12.0,  12.0), # Up R (mirror 10)
    (25, -0.010,  0.000,  7.5, -6.5,  21.0,  -4.0,  11.0, -16.0, -10.0, -14.0, -14.0,  15.0), # Loop close = 1!
]

for (fr, h_up, h_sw, h_yaw, c_yaw, lh, lk, lf, rh, rk, rf, la, ra) in WALK_KEY_POSES:
    ph = 2.0 * math.pi * (fr - 1) / 24.0
    bounce = math.sin(2.0 * ph - 0.8)  # 2x frequency vertical bounce lag for hair/robe/hat charm!
    sway_lag = math.sin(ph - 0.6)
    rots = {
        "mixamorig:Hips":         ( 3.5, h_yaw,  2.2 * math.sin(ph)),
        "mixamorig:Spine":        ( 2.0, c_yaw * 0.45, -1.5 * math.sin(ph)),
        "mixamorig:Spine1":       ( 1.5, c_yaw * 0.55, -1.0 * math.sin(ph)),
        "mixamorig:Spine2":       ( 1.0, 0.0, 0.0),
        "mixamorig:Neck":         (-2.5, -c_yaw * 0.35, 0.0),
        "mixamorig:Head":         (-3.0, -c_yaw * 0.45, 0.0),
        # Legs (symmetric narrow feminine track, hip swing + knee bend + foot roll!)
        "mixamorig:LeftUpLeg":    (lh, 0.0, -2.5),
        "mixamorig:LeftLeg":      (lk, 0.0,  0.0),
        "mixamorig:LeftFoot":     (lf, 0.0,  0.0),
        "mixamorig:RightUpLeg":   (rh, 0.0,  2.5),
        "mixamorig:RightLeg":     (rk, 0.0,  0.0),
        "mixamorig:RightFoot":    (rf, 0.0,  0.0),
        # Arms lowered gracefully from A-pose with gentle walking swing & elbow drag
        "mixamorig:LeftArm":      (la,  0.0, -28.0),
        "mixamorig:LeftForeArm":  (14.0 + max(0.0, la * 0.55), 0.0, -4.0),
        "mixamorig:RightArm":     (ra,  0.0,  28.0),
        "mixamorig:RightForeArm": (14.0 + max(0.0, ra * 0.55), 0.0,  4.0),
        # Secondary physics follow-through: skirt kicks forward/back with legs, robe billows, hair & charm bounce!
        "Skirt_07":               (max(0.0, lh * 0.65) + 4.0, 0.0, 0.0), # Front-left skirt follows L thigh!
        "Skirt_06":               (max(0.0, rh * 0.65) + 4.0, 0.0, 0.0), # Front-right skirt follows R thigh!
        "Skirt_03":               (-6.0 + 4.0 * bounce, 0.0, 0.0),       # Back skirt bounce
        "Robe_Tail_L_01":         (4.0 + 5.0 * sway_lag, 0.0,  6.0 + 4.0 * bounce),
        "Robe_Tail_L_02":         (5.0 + 4.0 * bounce,   0.0,  5.0 * bounce),
        "Robe_Tail_R_01":         (4.0 - 5.0 * sway_lag, 0.0, -6.0 - 4.0 * bounce),
        "Robe_Tail_R_02":         (5.0 + 4.0 * bounce,   0.0, -5.0 * bounce),
        "Robe_Tail_B_01":         (9.0 + 5.0 * bounce,   0.0,  3.0 * sway_lag),
        "Robe_Tail_B_02":         (7.0 + 6.0 * bounce,   0.0,  4.0 * sway_lag),
        "Hair_Back_C_01":         (6.0 + 5.0 * bounce,   0.0,  3.5 * sway_lag),
        "Hair_Back_C_02":         (4.0 + 6.0 * bounce,   0.0,  4.5 * sway_lag),
        "Hair_Back_L_01":         (5.0 + 4.5 * bounce,   0.0,  4.0 * sway_lag),
        "Hair_Back_R_01":         (5.0 + 4.5 * bounce,   0.0,  4.0 * sway_lag),
        "Hair_Braid_L_01":        (4.0 + 3.5 * bounce,   0.0,  4.5 * sway_lag),
        "Ribbon_L_01":            (6.0 + 5.0 * bounce,   0.0,  3.0 * sway_lag),
        "Ribbon_R_01":            (6.0 + 5.0 * bounce,   0.0, -3.0 * sway_lag),
        "Hat_Tip_01":             (3.5 * bounce,         0.0,  3.0 * sway_lag),
        "Hat_Charm_Pendulum":     (6.0 * bounce,         0.0,  11.0 * sway_lag),
    }
    # Hips location in bone local space (+Y = UP along Hips bone, +X = right/left!)
    locs = {
        "mixamorig:Hips": (h_sw, h_up, 0.0),
    }
    key_bones(fr, rots, locs, {"smile": 0.30})
push_to_nla(act_walk, 1, mute=True)

# --- CLIP 3: Elaina_Facial_Demo (Frames 1..97 at 24 fps: Blink, Gaze, Smile, A-I-U-E-O Visemes!) ---
act_face = start_action("Elaina_Facial_Demo")
face_seq = [
    ( 1, {}, {}),
    (10, {"blink": 1.0}, {}),
    (16, {"blink": 0.0}, {}),
    (24, {}, {"Eye_Target": ( 0.65, 0.0,  0.22)}),  # look left-up (2.5m target!)
    (34, {}, {"Eye_Target": (-0.65, 0.0, -0.08)}),  # look right
    (42, {}, {"Eye_Target": ( 0.00, 0.0,  0.00)}),  # center
    (50, {"smile": 1.0, "brow_up": 0.5}, {}),
    (58, {"smile": 0.0, "brow_up": 0.0, "vis_A": 1.0}, {}),
    (66, {"vis_A": 0.0, "vis_I": 1.0}, {}),
    (74, {"vis_I": 0.0, "vis_U": 1.0}, {}),
    (82, {"vis_U": 0.0, "vis_E": 1.0}, {}),
    (90, {"vis_E": 0.0, "vis_O": 1.0}, {}),
    (97, {"vis_O": 0.0}, {}),
]
for fr, pvals, bls in face_seq:
    full_p = {pn: 0.0 for pn, _ in RIG_PROPS if pn != "use_hat"}
    full_p.update(pvals)
    full_l = {"Eye_Target": (0.0, 0.0, 0.0)}
    full_l.update(bls)
    key_bones(fr, {}, full_l, full_p)
push_to_nla(act_face, 1, mute=True)

# Leave rig cleanly in Rest A-Pose with Witch Hat visible (use_hat=1.0), all 3 clips in NLA!
rig.animation_data.action = None
clear_pose()
rig["use_hat"] = 1.0
rig.update_tag()
head.data.shape_keys.update_tag()
bpy.context.view_layer.update()

# ---------------------------------------------------------------------------
# 6. AUTOMATIC WEIGHT SANITY AUDIT ACROSS ALL 38 MESHES!
# ---------------------------------------------------------------------------
deform_names = {b.name for b in arm_data.bones if b.use_deform}
weight_issues = {}
for ob in all_meshes:
    gidx = {g.index for g in ob.vertex_groups if g.name in deform_names}
    unw = ov4 = 0
    for v in ob.data.vertices:
        ws = [g for g in v.groups if g.group in gidx and g.weight > 1e-4]
        if not ws:
            unw += 1
        if len(ws) > 4:
            ov4 += 1
    if unw or ov4:
        weight_issues[ob.name] = {"unweighted": unw, "over4": ov4}

bpy.ops.wm.save_mainfile()

result = {
    "total_bones": len(arm_data.bones),
    "deform_bones": len(deform_names),
    "head_shape_keys": [k.name for k in head.data.shape_keys.key_blocks],
    "actions": [a.name for a in bpy.data.actions if a.name.startswith("Elaina_")],
    "weight_issues": weight_issues,
    "mask_clothes_verts": len(mc_ids),
    "mask_boots_verts": len(mb_ids),
}
