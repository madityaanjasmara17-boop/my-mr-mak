"""Phase 8: Final Assembly & Rigging — Mixamo-compatible armature parenting all 1-by-1 modular parts + joined GothicLolita_Assembled mesh + GLB/FBX export."""
import bpy, math, os
from mathutils import Vector

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/rigkit.py").read())

rig_coll = collection("RIG")
for o in list(rig_coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)

asm_coll = collection("ASSEMBLED")
for o in list(asm_coll.objects):
    bpy.data.objects.remove(o, do_unlink=True)
# A previous run hid ASSEMBLED; hidden objects cannot be selected, and the export would hold only the rig
asm_coll.hide_viewport = False
asm_coll.hide_render = False
asm_lc = bpy.context.view_layer.layer_collection.children.get(asm_coll.name)
if asm_lc:
    asm_lc.exclude = False
    asm_lc.hide_viewport = False

# 1. Build Mixamo-Compatible Armature (GothicLolita_Rig) at exact anatomical pivots
P = "mixamorig:"
bones = [
    (P + "Hips",       (0.0,  0.006, 0.825), (0.0,  0.005, 0.910), None,          False, (0, -1, 0)),
    (P + "Spine",      (0.0,  0.005, 0.910), (0.0,  0.005, 0.990), P + "Hips",    True,  (0, -1, 0)),
    (P + "Spine1",     (0.0,  0.005, 0.990), (0.0,  0.000, 1.095), P + "Spine",   True,  (0, -1, 0)),
    (P + "Spine2",     (0.0,  0.000, 1.095), (0.0,  0.008, 1.218), P + "Spine1",  True,  (0, -1, 0)),
    (P + "Neck",       (0.0,  0.008, 1.218), (0.0,  0.004, 1.295), P + "Spine2",  True,  (0, -1, 0)),
    (P + "Head",       (0.0,  0.004, 1.295), (0.0,  0.012, 1.530), P + "Neck",    True,  (0, -1, 0)),
]

for side_name, s in (("Left", 1.0), ("Right", -1.0)):
    bones += [
        (P + f"{side_name}Shoulder", (s * 0.045, 0.004, 1.186), (s * 0.132, 0.006, 1.174), P + "Spine2",              False, (0, 0, 1)),
        (P + f"{side_name}Arm",      (s * 0.132, 0.006, 1.174), (s * 0.377, 0.014, 1.142), P + f"{side_name}Shoulder", True,  (0, 0, 1)),
        (P + f"{side_name}ForeArm",  (s * 0.377, 0.014, 1.142), (s * 0.628, 0.006, 1.132), P + f"{side_name}Arm",      True,  (0, 0, 1)),
        (P + f"{side_name}Hand",     (s * 0.628, 0.006, 1.132), (s * 0.708, 0.004, 1.130), P + f"{side_name}ForeArm",  True,  (0, 0, 1)),
        # Legs
        (P + f"{side_name}UpLeg",    (s * 0.074, 0.006, 0.785), (s * 0.079, -0.002, 0.500), P + "Hips",               False, (0, -1, 0)),
        (P + f"{side_name}Leg",      (s * 0.079, -0.002, 0.500), (s * 0.098,  0.006, 0.135), P + f"{side_name}UpLeg",  True,  (0, -1, 0)),
        (P + f"{side_name}Foot",     (s * 0.098,  0.006, 0.135), (s * 0.096, -0.052, 0.068), P + f"{side_name}Leg",    True,  (0, 0, 1)),
        (P + f"{side_name}ToeBase",  (s * 0.096, -0.052, 0.068), (s * 0.096, -0.120, 0.066), P + f"{side_name}Foot",   True,  (0, 0, 1)),
        # Twintail dynamic bone chains
        (f"Twintail_{side_name}_1",  (s * 0.106, 0.035, 1.480), (s * 0.165, 0.110, 1.250), P + "Head",                False, (0, -1, 0)),
        (f"Twintail_{side_name}_2",  (s * 0.165, 0.110, 1.250), (s * 0.235, 0.175, 0.980), f"Twintail_{side_name}_1", True,  (0, -1, 0)),
        (f"Twintail_{side_name}_3",  (s * 0.235, 0.175, 0.980), (s * 0.245, 0.200, 0.735), f"Twintail_{side_name}_2", True,  (0, -1, 0)),
    ]

arm = build_armature("GothicLolita_Rig", bones, coll=rig_coll)
arm.show_in_front = False  # Keep viewport clean for renders

# 2. Parent all modular objects in BODY, HEAD, HAIR, CLOTHES, ACCESSORIES to GothicLolita_Rig
# so moving GothicLolita_Rig moves the entire character as one unit while keeping every part separated 1-by-1!
all_part_objs = []
for cname in ("BODY", "HEAD", "HAIR", "CLOTHES", "ACCESSORIES"):
    c = bpy.data.collections.get(cname)
    if not c:
        continue
    for ob in c.objects:
        if ob.type == "MESH":
            ob.parent = arm
            ob.matrix_parent_inverse = arm.matrix_world.inverted()
            all_part_objs.append(ob)

# 3. Also create a single merged mesh copy (GothicLolita_Assembled) in ASSEMBLED collection
# so the user has both the 1-by-1 modular hierarchy AND a 1-mesh combined character!
dup_objs = []
dg = bpy.context.evaluated_depsgraph_get()
for ob in all_part_objs:
    # Create a clean mesh copy of each part
    copy_ob = ob.copy()
    copy_ob.data = ob.data.copy()
    asm_coll.objects.link(copy_ob)
    dup_objs.append(copy_ob)

assembled = join(dup_objs, "GothicLolita_Assembled")
assembled.parent = arm
assembled.matrix_parent_inverse = arm.matrix_world.inverted()

# Export combined GLB & FBX to card's 3d/ folder while GothicLolita_Assembled is selected
for o in bpy.context.view_layer.objects:
    o.select_set(False)
assembled.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active = arm

glb_path = f"{CARD}/3d/gothic_vampire_lolita.glb"
fbx_path = f"{CARD}/3d/gothic_vampire_lolita.fbx"
bpy.ops.export_scene.gltf(filepath=glb_path, use_selection=True, export_apply=True)
bpy.ops.export_scene.fbx(filepath=fbx_path, use_selection=True, path_mode="COPY", embed_textures=True)
if not assembled.select_get() or min(os.path.getsize(glb_path), os.path.getsize(fbx_path)) < 1_000_000:
    raise RuntimeError("export holds no character mesh: GothicLolita_Assembled was not selectable")

# Hide ASSEMBLED collection in viewport/render so it doesn't z-fight with the live modular collections
asm_coll.hide_viewport = True
asm_coll.hide_render = True

# Frame the 3D Viewport nicely on the full character in Material Preview / Eevee mode
for window in bpy.context.window_manager.windows:
    for area in window.screen.areas:
        if area.type == "VIEW_3D":
            for space in area.spaces:
                if space.type == "VIEW_3D":
                    space.shading.type = "MATERIAL"
                    r3d = space.region_3d
                    r3d.view_location = Vector((0.0, 0.0, 0.80))
                    r3d.view_distance = 2.35
                    r3d.view_rotation = Vector((0.72, 0.68, -0.08, -0.09)).normalized()

bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")

st = stats(all_part_objs)
result = {
    "status": "Phase 8 Assembly & Export complete",
    "modular_part_count": len(all_part_objs),
    "total_tris": st["_total_tris"],
    "glb_export": glb_path,
    "fbx_export": fbx_path
}

