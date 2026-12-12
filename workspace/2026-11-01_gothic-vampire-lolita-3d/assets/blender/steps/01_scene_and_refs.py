"""Phase 1: Scene setup, collections, orthographic reference empties, lighting & review cameras."""
import bpy, math
from mathutils import Vector

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

# 1. Remove default Cube if present
cube = bpy.data.objects.get("Cube")
if cube:
    bpy.data.objects.remove(cube, do_unlink=True)

# 2. Metric units
sc = bpy.context.scene
sc.unit_settings.system = "METRIC"
sc.unit_settings.scale_length = 1.0

# 3. Create standard collections
for cname in ("REF", "BODY", "HEAD", "HAIR", "CLOTHES", "ACCESSORIES", "RIG", "REVIEW"):
    collection(cname)

# Clear existing objects in REF and REVIEW before rebuilding
for cname in ("REF", "REVIEW"):
    c = collection(cname)
    for o in list(c.objects):
        bpy.data.objects.remove(o, do_unlink=True)

# 4. Calibrated reference mappings (height_m = 1.550 m)
REF_FRONT = Ref(1024, 1024, center_px=512.0, floor_px=996, top_px=29, height_m=1.55)
REF_SIDE  = Ref(1024, 1024, center_px=516.0, floor_px=1008, top_px=21, height_m=1.55)
REF_BACK  = Ref(1024, 1024, center_px=512.5, floor_px=1003, top_px=15, height_m=1.55)

refc = collection("REF")
add_reference(f"{CARD}/visuals/ref_front.png", "REF_front", REF_FRONT, "FRONT", alpha=0.65, coll=refc, distance=1.2)
add_reference(f"{CARD}/visuals/ref_back.png",  "REF_back",  REF_BACK,  "BACK",  alpha=0.65, coll=refc, distance=1.2)
add_reference(f"{CARD}/visuals/ref_side.png",  "REF_side",  REF_SIDE,  "RIGHT", alpha=0.65, coll=refc, distance=1.2)

# 5. Orthographic review cameras aligned to each reference view
cams = review_cameras(REF_FRONT, name="Review")
# Calibrate back and right cameras to their exact reference frames
cams["back"].data.ortho_scale = REF_BACK.w * REF_BACK.s
cams["back"].location = (0, 6.0, REF_BACK.z(REF_BACK.h / 2))
cams["right"].data.ortho_scale = REF_SIDE.w * REF_SIDE.s
cams["right"].location = (-6.0, -REF_SIDE.x(512.0), REF_SIDE.z(REF_SIDE.h / 2))

# 6. Lighting rig for Eevee toon shading (front sun + back sun so both front & back views are well lit)
revc = collection("REVIEW")
old_light = bpy.data.objects.get("Light")
if old_light:
    bpy.data.objects.remove(old_light, do_unlink=True)

def make_sun(name, rot_deg, energy=3.2):
    ld = bpy.data.lights.get(name) or bpy.data.lights.new(name, "SUN")
    ld.energy = energy
    ob = bpy.data.objects.get(name) or bpy.data.objects.new(name, ld)
    link(ob, revc)
    ob.location = (0, -3, 2.5)
    ob.rotation_euler = [math.radians(a) for a in rot_deg]
    return ob

make_sun("Sun_Key_Front", (52, 12, 18), energy=3.2)
make_sun("Sun_Fill_Back", (55, -12, 162), energy=2.6)

# Set colour management to Standard so sRGB toon colours stay true
sc.view_settings.view_transform = "Standard"
sc.view_settings.look = "None"
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in [e.identifier for e in sc.render.bl_rna.properties["engine"].enum_items] else "BLENDER_EEVEE"

bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {
    "status": "Phase 1 complete",
    "m_per_px_front": round(REF_FRONT.s, 6),
    "cameras": list(cams.keys()),
    "collections": [c.name for c in bpy.data.collections]
}

