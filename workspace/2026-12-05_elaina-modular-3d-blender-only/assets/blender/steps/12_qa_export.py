"""Step 12 (Phase 8): Final Asset QA (full witch + modular base/underwear assemblies),
360 turnaround, 4-stage modular wardrobe showcase, wireframe topology sheet, final ELN-02 SBS,
hero preview.png, verified full + modular per-part GLB and FBX exports with round-trip checks.
"""
import os
import sys
import json
import math
import struct
import bpy
import numpy as np
from mathutils import Vector, Euler

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-12-05_elaina-modular-3d-blender-only")
REF_DIR = os.path.join(CARD, "visuals", "elaina")
ASSET_DIR = os.path.join(CARD, "assets", "elaina")
MOD_DIR = os.path.join(ASSET_DIR, "modular_glb")
REV_DIR = os.path.join(CARD, "review", "elaina", "12_final_showcase")
os.makedirs(ASSET_DIR, exist_ok=True)
os.makedirs(MOD_DIR, exist_ok=True)
os.makedirs(REV_DIR, exist_ok=True)

qa_dir = os.path.join(REPO, ".agents", "skills", "blender-asset-qa", "scripts")
if qa_dir not in sys.path:
    sys.path.insert(0, qa_dir)
import qa_check

ALL_COLLECTIONS = [
    "P01_BaseBody", "P02_Underwear", "P03_Blouse", "P04_Skirt",
    "P05_Robe", "P06_Boots", "P07_Head_Eyes_Mouth", "P08_Hair", "P09_Accessories",
]

rig = bpy.data.objects["Elaina_Rig"]
body = bpy.data.objects["Elaina_BaseBody"]
head = bpy.data.objects["Head_Anime"]
sc = bpy.context.scene

for o in bpy.data.objects:
    if o.name.startswith("Ref_"):
        o.hide_render = True
        o.hide_viewport = True

def refresh_drivers():
    rig.update_tag()
    if head.data.shape_keys:
        head.data.shape_keys.update_tag()
    for bname in ("Eyebrow_L", "Eyebrow_R"):
        b = bpy.data.objects.get(bname)
        if b and b.data.shape_keys:
            b.data.shape_keys.update_tag()
    for oname in ("Mouth_SmileLine", "Accessory_WitchHat", "Accessory_HatCharm", "Hair_Ahoge"):
        o = bpy.data.objects.get(oname)
        if o:
            o.update_tag()
    bpy.context.view_layer.update()

def reset_rig(use_hat=1.0):
    if rig.animation_data:
        rig.animation_data.action = None
    for pb in rig.pose.bones:
        pb.location = Vector((0, 0, 0))
        pb.rotation_euler = Euler((0, 0, 0), "XYZ")
        pb.scale = Vector((1, 1, 1))
    for k in ("blink","blink_L","blink_R","mouth_open","vis_A","vis_I","vis_U","vis_E","vis_O","smile","frown","brow_up","brow_down"):
        rig[k] = 0.0
    rig["use_hat"] = float(use_hat)
    refresh_drivers()

def set_wardrobe_layer(visible_colls, mask_boots=True, mask_clothes=False, use_hat=1.0):
    reset_rig(use_hat=use_hat)
    for cname in ALL_COLLECTIONS:
        show = cname in visible_colls
        for ob in bpy.data.collections[cname].objects:
            if ob.name in ("Accessory_WitchHat", "Accessory_HatCharm"):
                hide = (not show) or (use_hat < 0.5)
                ob.hide_viewport = hide
                ob.hide_render = hide
                continue
            if ob.name == "Hair_Ahoge":
                hide = (not show) or (use_hat >= 0.5)
                ob.hide_viewport = hide
                ob.hide_render = hide
                continue
            ob.hide_viewport = not show
            ob.hide_render = not show
    if "Mask_Boots" in body.modifiers:
        body.modifiers["Mask_Boots"].show_viewport = mask_boots
        body.modifiers["Mask_Boots"].show_render = mask_boots
    if "Mask_Clothes" in body.modifiers:
        body.modifiers["Mask_Clothes"].show_viewport = mask_clothes
        body.modifiers["Mask_Clothes"].show_render = mask_clothes
    refresh_drivers()

# ---------------------------------------------------------------------------
# 1. FINAL DUAL-ASSEMBLY QA CHECK (Full Witch + Base/Underwear/Hair/Ahoge!)
# ---------------------------------------------------------------------------
# Assembly A: Full Witch Hero Outfit
set_wardrobe_layer(
    ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"],
    mask_boots=True, mask_clothes=False, use_hat=1.0,
)
dg = bpy.context.evaluated_depsgraph_get()
names_full = [
    o.name for cn in ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"]
    for o in bpy.data.collections[cn].objects
    if o.type == "MESH" and not o.evaluated_get(dg).hide_viewport
]
qa_full = qa_check.run(names_full, profile="game")

# Assembly B: Barefoot BaseBody + Modular Underwear + Head + Hair + Ahoge (ELN-03/04!)
set_wardrobe_layer(
    ["P01_BaseBody","P02_Underwear","P07_Head_Eyes_Mouth","P08_Hair"],
    mask_boots=False, mask_clothes=False, use_hat=0.0,
)
dg = bpy.context.evaluated_depsgraph_get()
names_base = [
    o.name for cn in ["P01_BaseBody","P02_Underwear","P07_Head_Eyes_Mouth","P08_Hair"]
    for o in bpy.data.collections[cn].objects
    if o.type == "MESH" and not o.evaluated_get(dg).hide_viewport
]
qa_base = qa_check.run(names_base, profile="game")

# Restore Full Witch Hero mode for renders
set_wardrobe_layer(
    ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"],
    mask_boots=True, mask_clothes=False, use_hat=1.0,
)

# ---------------------------------------------------------------------------
# 2. SHOWCASE RENDERS (Turnaround 360, 4-Layer Modular Sheet, Wireframe, ELN-02 SBS, Hero Preview)
# ---------------------------------------------------------------------------
orig_cam = sc.camera
orig_res = (sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage)
orig_bg = None
if sc.world and sc.world.use_nodes:
    for n in sc.world.node_tree.nodes:
        if n.type == "BACKGROUND":
            orig_bg = tuple(n.inputs[0].default_value)
            break

cam_d = bpy.data.cameras.new("_RevFinal")
cam_o = bpy.data.objects.new("_RevFinal", cam_d)
sc.collection.objects.link(cam_o)
sc.camera = cam_o
sc.render.resolution_percentage = 100
sc.render.image_settings.file_format = "PNG"

def shoot(path, loc, target, ortho=True, scale=1.96, lens=55.0, size=(640, 880), bg=(0.48, 0.48, 0.51, 1.0)):
    sc.render.resolution_x, sc.render.resolution_y = size
    sc.render.film_transparent = False
    if sc.world and sc.world.use_nodes:
        for n in sc.world.node_tree.nodes:
            if n.type == "BACKGROUND":
                n.inputs[0].default_value = bg
                break
    cam_d.type = "ORTHO" if ortho else "PERSP"
    cam_d.ortho_scale = scale
    cam_d.lens = lens
    cam_o.location = Vector(loc)
    cam_o.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)

def load_rgba(path):
    im = bpy.data.images.load(path, check_existing=False)
    w, h = im.size
    arr = np.array(im.pixels[:], dtype=np.float32).reshape((h, w, 4))
    bpy.data.images.remove(im)
    return arr

def resize_bilinear(arr, new_h, new_w):
    h, w, _ = arr.shape
    ys = np.linspace(0, h - 1, new_h, dtype=np.float32)
    xs = np.linspace(0, w - 1, new_w, dtype=np.float32)
    y0 = np.floor(ys).astype(int); y1 = np.minimum(y0 + 1, h - 1); wy = (ys - y0)[:, None, None]
    x0 = np.floor(xs).astype(int); x1 = np.minimum(x0 + 1, w - 1); wx = (xs - x0)[None, :, None]
    top = arr[y0][:, x0] * (1.0 - wx) + arr[y0][:, x1] * wx
    bot = arr[y1][:, x0] * (1.0 - wx) + arr[y1][:, x1] * wx
    return (top * (1.0 - wy) + bot * wy).astype(np.float32)

def make_row(paths, out_path):
    imgs = [load_rgba(p) for p in paths]
    h = max(im.shape[0] for im in imgs)
    resized = [resize_bilinear(im, h, int(round(im.shape[1] * h / im.shape[0]))) for im in imgs]
    comb = np.ascontiguousarray(np.concatenate(resized, axis=1), dtype=np.float32)
    im = bpy.data.images.new("_TmpRow", width=comb.shape[1], height=h, alpha=True)
    im.pixels.foreach_set(comb.ravel())
    im.filepath_raw = out_path
    im.file_format = "PNG"
    im.save()
    bpy.data.images.remove(im)

# 2A) 360-degree 4-angle Turnaround Sheet (Front | 3/4 Front-Left | Right Side | Back)
t_angles = [
    ("front",  ( 0.00, -3.10, 0.92), (0.0, 0.0, 0.92), True,  1.96),
    ("q3",     (-1.45, -2.55, 1.05), (0.0, 0.0, 0.90), False, 1.96),
    ("side",   (-3.10,  0.00, 0.92), (0.0, 0.0, 0.92), True,  1.96),
    ("back",   ( 0.00,  3.10, 0.92), (0.0, 0.0, 0.92), True,  1.96),
]
turn_paths = []
for tag, loc, tgt, is_o, sc_o in t_angles:
    p = os.path.join(REV_DIR, f"turn_{tag}.png")
    shoot(p, loc, tgt, ortho=is_o, scale=sc_o, lens=55.0, size=(560, 760), bg=(0.46, 0.46, 0.50, 1.0))
    turn_paths.append(p)
p_turn = os.path.join(REV_DIR, "turnaround_360.png")
make_row(turn_paths, p_turn)

# 2B) Final ELN-02 Side-by-Side Comparison!
p_front_sbs_r = os.path.join(REV_DIR, "final_front_white.png")
shoot(p_front_sbs_r, (0.0, -3.2, 0.90), (0.0, 0.0, 0.90), ortho=True, scale=1.96, size=(896, 1200), bg=(0.86, 0.86, 0.87, 1.0))
p_eln02_sbs = os.path.join(REV_DIR, "full_eln02_final_sbs.png")
make_row([os.path.join(REF_DIR, "ELN-02.png"), p_front_sbs_r], p_eln02_sbs)

# 2C) Modular 4-Stage Wardrobe Layer Progression Sheet (ELN-04 -> ELN-03 -> ELN-06/07 -> ELN-02!)
layer_configs = [
    ("01_basebody",     ["P01_BaseBody"],                                                                                      False, False, 0.0),
    ("02_underwear",    ["P01_BaseBody","P02_Underwear","P07_Head_Eyes_Mouth","P08_Hair"],                                     False, False, 0.0),
    ("03_blouse_skirt", ["P01_BaseBody","P02_Underwear","P03_Blouse","P04_Skirt","P07_Head_Eyes_Mouth","P08_Hair"],            False, False, 0.0),
    ("04_full_witch",   ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"], True, False, 1.0),
]
layer_paths = []
for tag, colls, mb, mc_f, uhat in layer_configs:
    set_wardrobe_layer(colls, mask_boots=mb, mask_clothes=mc_f, use_hat=uhat)
    p = os.path.join(REV_DIR, f"layer_{tag}.png")
    shoot(p, (-0.85, -2.75, 1.00), (0.0, 0.0, 0.90), ortho=False, lens=55.0, size=(540, 760), bg=(0.50, 0.50, 0.54, 1.0))
    layer_paths.append(p)
p_layers = os.path.join(REV_DIR, "modular_wardrobe_layers.png")
make_row(layer_paths, p_layers)

# 2D) Wireframe Topology Review Sheet (Front + Back using temporary Wireframe modifier overlay on solid clay!)
set_wardrobe_layer(
    ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"],
    mask_boots=True, mask_clothes=False, use_hat=1.0,
)
mat_wire = bpy.data.materials.new("_TmpWireDark")
mat_wire.use_nodes = True
nt_w = mat_wire.node_tree
nt_w.nodes.clear()
ow = nt_w.nodes.new("ShaderNodeOutputMaterial")
ew = nt_w.nodes.new("ShaderNodeEmission")
ew.inputs["Color"].default_value = (0.02, 0.03, 0.05, 1.0)
ew.inputs["Strength"].default_value = 1.0
nt_w.links.new(ew.outputs[0], ow.inputs[0])

wire_added = []
for cname in ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"]:
    for ob in bpy.data.collections[cname].objects:
        if ob.type == "MESH" and not ob.hide_viewport and ob.name not in ("Mouth_Cavity","Gums_Upper","Gums_Lower","Teeth_Upper","Teeth_Lower","Tongue"):
            ob.data.materials.append(mat_wire)
            wf = ob.modifiers.new("_TmpWire", "WIREFRAME")
            wf.thickness = 0.00055
            wf.use_replace = False
            wf.material_offset = len(ob.data.materials) - 1
            wire_added.append((ob, wf.name))

p_wf_f = os.path.join(REV_DIR, "wire_front.png")
p_wf_b = os.path.join(REV_DIR, "wire_back.png")
shoot(p_wf_f, (0.0, -3.10, 0.92), (0.0, 0.0, 0.92), ortho=True, scale=1.96, size=(640, 860), bg=(0.78, 0.78, 0.80, 1.0))
shoot(p_wf_b, (0.0,  3.10, 0.92), (0.0, 0.0, 0.92), ortho=True, scale=1.96, size=(640, 860), bg=(0.78, 0.78, 0.80, 1.0))
p_wire = os.path.join(REV_DIR, "wireframe_topology.png")
make_row([p_wf_f, p_wf_b], p_wire)

for ob, wname in wire_added:
    ob.modifiers.remove(ob.modifiers[wname])
    ob.data.materials.pop(index=len(ob.data.materials) - 1)
bpy.data.materials.remove(mat_wire)

# 2E) Hero Workspace Card Preview (assets/elaina/preview.png — expressive gentle witch stance with smile!)
reset_rig(use_hat=1.0)
hero_pose = {
    "mixamorig:Hips":         ( 2.0,   8.0,  -2.0),
    "mixamorig:Spine1":       ( 1.5,  -6.0,   2.0),
    "mixamorig:Head":         (-3.0,  -8.0,   4.0),
    "mixamorig:LeftArm":      (10.0,   0.0, -20.0),
    "mixamorig:LeftForeArm":  (28.0,   0.0,  -6.0),
    "mixamorig:RightArm":     (-6.0,   0.0,  26.0),
    "mixamorig:RightForeArm": (14.0,   0.0,   4.0),
    "mixamorig:LeftUpLeg":    ( 8.0,   0.0,  -3.0),
    "mixamorig:LeftLeg":      (-10.0,  0.0,   0.0),
    "mixamorig:RightUpLeg":   (-4.0,   0.0,   2.5),
    "mixamorig:RightLeg":     (-4.0,   0.0,   0.0),
    "Robe_Tail_L_01":         ( 4.0,   0.0,   8.0),
    "Robe_Tail_R_01":         ( 3.0,   0.0,  -6.0),
    "Hair_Back_C_01":         ( 4.0,   0.0,   5.0),
    "Hat_Tip_01":             ( 3.0,   0.0,   4.0),
    "Hat_Charm_Pendulum":     ( 4.0,   0.0,   9.0),
}
for bn, degs in hero_pose.items():
    rig.pose.bones[bn].rotation_euler = Euler(tuple(math.radians(a) for a in degs), "XYZ")
rig["smile"] = 0.65
refresh_drivers()
p_preview = os.path.join(ASSET_DIR, "preview.png")
shoot(p_preview, (-0.95, -2.95, 1.02), (0.0, 0.0, 0.90), ortho=False, lens=50.0, size=(1024, 1024), bg=(0.24, 0.22, 0.29, 1.0))

# Reset back to Rest A-Pose & clean temp camera
reset_rig(use_hat=1.0)
bpy.data.objects.remove(cam_o, do_unlink=True)
bpy.data.cameras.remove(cam_d)
sc.camera = orig_cam
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = orig_res
if orig_bg and sc.world and sc.world.use_nodes:
    for n in sc.world.node_tree.nodes:
        if n.type == "BACKGROUND":
            n.inputs[0].default_value = orig_bg
            break

# ---------------------------------------------------------------------------
# 3. VERIFIED GAME EXPORTS: FULL GLB, FULL FBX & 9 MODULAR PER-PART GLB KIT!
# ---------------------------------------------------------------------------
def select_objs(objs):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    for o in objs:
        o.select_set(True)
    if objs:
        bpy.context.view_layer.objects.active = objs[0]

def export_glb(path, objs, with_anims=True):
    select_objs(objs)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_skins=True,
        export_def_bones=True,
        export_morph=True,
        export_morph_normal=False,
        export_animations=with_anims,
        export_animation_mode="ACTIONS" if with_anims else "ACTIVE_ACTIONS",
        export_frame_step=1,
        export_nla_strips=False,
    )

def parse_glb_summary(path):
    with open(path, "rb") as f:
        magic, ver, length = struct.unpack("<III", f.read(12))
        clen, ctype = struct.unpack("<II", f.read(8))
        j = json.loads(f.read(clen).decode("utf-8"))
    morph_cnt = sum(len(p.get("targets", [])) for m in j.get("meshes", []) for p in m.get("primitives", []))
    return {
        "file_mb": round(os.path.getsize(path) / (1024 * 1024), 2),
        "meshes": len(j.get("meshes", [])),
        "materials": len(j.get("materials", [])),
        "images": len(j.get("images", [])),
        "skins": len(j.get("skins", [])),
        "joints": len(j["skins"][0]["joints"]) if j.get("skins") else 0,
        "animations": [a.get("name") for a in j.get("animations", [])],
        "morph_targets": morph_cnt,
    }

# Temporarily make ALL 38 modular meshes visible (with Mask_Boots ON for Full export) so Full GLB/FBX include the complete modular wardrobe!
# First export Full Active Witch Outfit (elaina_modular.glb + elaina_modular.fbx)
set_wardrobe_layer(
    ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"],
    mask_boots=True, mask_clothes=False, use_hat=1.0,
)
dg = bpy.context.evaluated_depsgraph_get()
full_export_objs = [rig] + [
    o for cn in ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"]
    for o in bpy.data.collections[cn].objects
    if o.type == "MESH" and not o.evaluated_get(dg).hide_viewport
]

glb_full_path = os.path.join(ASSET_DIR, "elaina_modular.glb")
export_glb(glb_full_path, full_export_objs, with_anims=True)
glb_full_info = parse_glb_summary(glb_full_path)

# Export Full FBX (Unity/Unreal compatible skeletal FBX with embedded textures, all 3 actions, no leaf bones!)
fbx_full_path = os.path.join(ASSET_DIR, "elaina_modular.fbx")
select_objs(full_export_objs)
bpy.ops.export_scene.fbx(
    filepath=fbx_full_path,
    use_selection=True,
    object_types={"ARMATURE", "MESH"},
    use_mesh_modifiers=True,
    mesh_smooth_type="FACE",
    use_tspace=True,
    use_triangles=True,
    add_leaf_bones=False,
    primary_bone_axis="Y",
    secondary_bone_axis="X",
    armature_nodetype="NULL",
    bake_anim=True,
    bake_anim_use_all_bones=True,
    bake_anim_use_nla_strips=False,
    bake_anim_use_all_actions=True,
    bake_anim_force_startend_keying=True,
    path_mode="COPY",
    embed_textures=True,
    axis_forward="-Z",
    axis_up="Y",
    apply_scale_options="FBX_SCALE_ALL",
)

# Export Modular Per-Part GLB Kit (all 9 blueprint modules in assets/elaina/modular_glb/!)
MODULAR_EXPORT_SPECS = [
    ("01_Elaina_BaseBody.glb",        ["P01_BaseBody"],        False, 0.0),
    ("02_Elaina_Underwear.glb",       ["P02_Underwear"],       False, 0.0),
    ("03_Elaina_Blouse_Ribbon.glb",   ["P03_Blouse"],          False, 0.0),
    ("04_Elaina_Skirt_Pleated.glb",   ["P04_Skirt"],           False, 0.0),
    ("05_Elaina_Robe_Witch.glb",      ["P05_Robe"],            False, 0.0),
    ("06_Elaina_Boots.glb",           ["P06_Boots"],           False, 0.0),
    ("07_Elaina_Head_Eyes_Mouth.glb", ["P07_Head_Eyes_Mouth"], False, 0.0),
    ("08_Elaina_Hair.glb",            ["P08_Hair"],            False, 0.0),
    ("09_Elaina_Accessories.glb",     ["P09_Accessories"],     False, 1.0),
]
modular_summaries = {}
for fname, cnames, mb, uhat in MODULAR_EXPORT_SPECS:
    set_wardrobe_layer(cnames, mask_boots=mb, mask_clothes=False, use_hat=uhat)
    # For P08_Hair, make BOTH Hair_Elaina and Hair_Ahoge visible for the modular hair pack!
    mobjs = [o for cn in cnames for o in bpy.data.collections[cn].objects if o.type == "MESH"]
    for o in mobjs:
        o.hide_viewport = False
        o.hide_render = False
    bpy.context.view_layer.update()
    fpath = os.path.join(MOD_DIR, fname)
    export_glb(fpath, [rig] + mobjs, with_anims=(fname == "01_Elaina_BaseBody.glb"))
    modular_summaries[fname] = parse_glb_summary(fpath)

# Restore Full Witch Hero mode!
set_wardrobe_layer(
    ["P01_BaseBody","P03_Blouse","P04_Skirt","P05_Robe","P06_Boots","P07_Head_Eyes_Mouth","P08_Hair","P09_Accessories"],
    mask_boots=True, mask_clothes=False, use_hat=1.0,
)

# ---------------------------------------------------------------------------
# 4. ROUND-TRIP FBX RE-IMPORT VERIFICATION (isolated temp scene, then deleted!)
# ---------------------------------------------------------------------------
orig_scene = bpy.context.window.scene
ver_scene = bpy.data.scenes.new("_Verify_FBX_Scene")
bpy.context.window.scene = ver_scene
bpy.ops.import_scene.fbx(filepath=fbx_full_path)

fbx_arms = [o for o in ver_scene.objects if o.type == "ARMATURE"]
fbx_meshes = [o for o in ver_scene.objects if o.type == "MESH"]
fbx_arm_scale = [round(v, 4) for v in fbx_arms[0].scale] if fbx_arms else None
fbx_arm_bones = len(fbx_arms[0].data.bones) if fbx_arms else 0
fbx_head = next((o for o in fbx_meshes if "Head_Anime" in o.name), None)
fbx_head_sks = len(fbx_head.data.shape_keys.key_blocks) if (fbx_head and fbx_head.data.shape_keys) else 0
fbx_min_z = min((o.matrix_world @ v.co).z for o in fbx_meshes for v in o.data.vertices) if fbx_meshes else 0.0
fbx_max_z = max((o.matrix_world @ v.co).z for o in fbx_meshes for v in o.data.vertices) if fbx_meshes else 0.0
fbx_actions = [a.name for a in bpy.data.actions if "Elaina_Rig" in a.name or a.name.startswith("Elaina_")]

fbx_verify = {
    "file_mb": round(os.path.getsize(fbx_full_path) / (1024 * 1024), 2),
    "armatures": len(fbx_arms),
    "armature_scale": fbx_arm_scale,
    "bones": fbx_arm_bones,
    "meshes": len(fbx_meshes),
    "head_shape_keys": fbx_head_sks,
    "height_m": [round(fbx_min_z, 4), round(fbx_max_z, 4)],
    "actions_found": len(fbx_actions),
}

# Cleanly remove temporary FBX verification scene & imported objects/actions/data!
ver_objs = list(ver_scene.objects)
bpy.context.window.scene = orig_scene
for o in ver_objs:
    bpy.data.objects.remove(o, do_unlink=True)
bpy.data.scenes.remove(ver_scene)
for a in list(bpy.data.actions):
    if a.name not in ("Elaina_Idle", "Elaina_Walk_Cycle", "Elaina_Facial_Demo"):
        bpy.data.actions.remove(a)
bpy.ops.outliner.orphans_purge(do_local_ids=True, do_linked_ids=True, do_recursive=True)

# Final pack & save of elaina_modular.blend
bpy.ops.file.pack_all()
bpy.ops.wm.save_mainfile()

# Write QA & export receipt JSON!
receipt = {
    "qa_full_witch": {
        "pass": qa_full["pass"],
        "errors": qa_full["errors"],
        "warning_count": len(qa_full["warnings"]),
    },
    "qa_base_underwear_hair": {
        "pass": qa_base["pass"],
        "errors": qa_base["errors"],
        "warning_count": len(qa_base["warnings"]),
    },
    "glb_full": glb_full_info,
    "fbx_full_roundtrip": fbx_verify,
    "modular_glb_kit": modular_summaries,
    "renders": {
        "turnaround_360": p_turn,
        "modular_wardrobe_layers": p_layers,
        "wireframe_topology": p_wire,
        "full_eln02_final_sbs": p_eln02_sbs,
        "preview": p_preview,
    },
}
with open(os.path.join(ASSET_DIR, "qa_report.json"), "w", encoding="utf-8") as f:
    json.dump(receipt, f, indent=2)

result = receipt
