"""Step 00: Scene setup, collections, exact 1.58m reference calibration & lighting."""
import os
import math
import bpy
from mathutils import Vector

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-12-05_elaina-modular-3d-blender-only")
REF_DIR = os.path.join(CARD, "visuals", "elaina")
BLEND_DIR = os.path.join(CARD, "assets", "blender")
REVIEW_DIR = os.path.join(CARD, "review", "elaina")
os.makedirs(BLEND_DIR, exist_ok=True)
os.makedirs(REVIEW_DIR, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())
exec(open(os.path.join(REPO, ".agents", "skills", "blender-detail-parts", "scripts", "detailkit.py")).read())

# Clean default startup Cube / Light / Camera only if this is a fresh default file
for name in ("Cube", "Light", "Camera"):
    ob = bpy.data.objects.get(name)
    if ob is not None:
        bpy.data.objects.remove(ob, do_unlink=True)

sc = bpy.context.scene
sc.unit_settings.system = "METRIC"
sc.unit_settings.scale_length = 1.0
sc.render.fps = 24
sc.render.engine = "BLENDER_EEVEE"
try:
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
except Exception:
    pass

# Soft neutral studio world background
if sc.world is None:
    sc.world = bpy.data.worlds.new("StudioWorld")
wn = sc.world.node_tree
bg = next((n for n in wn.nodes if n.type == "BACKGROUND"), None)
if bg:
    bg.inputs["Color"].default_value = (0.76, 0.76, 0.77, 1.0)
    bg.inputs["Strength"].default_value = 0.85

# Create modular collections
COLL_NAMES = [
    "REF", "REVIEW", "RIG",
    "P01_BaseBody", "P02_Underwear", "P03_Blouse", "P04_Skirt",
    "P05_Robe", "P06_Boots", "P07_Head_Eyes_Mouth", "P08_Hair", "P09_Accessories",
]
for cn in COLL_NAMES:
    collection(cn)

# Master Ref calibration: 896x1200, cx=452, floor=1184, hair crown=142, height=1.58m
REF = Ref(896, 1200, center_px=452.0, floor_px=1184.0, top_px=142.0, height_m=1.58)

# Clear existing REF empties so re-run is idempotent
refc = collection("REF")
for o in list(refc.objects):
    bpy.data.objects.remove(o, do_unlink=True)

# References BEHIND the model (for silhouette alignment)
e02 = add_reference(os.path.join(REF_DIR, "ELN-02.png"), "REF_ELN02_front", REF, "FRONT", alpha=0.45, coll=refc, distance=1.2)
e03 = add_reference(os.path.join(REF_DIR, "ELN-03.png"), "REF_ELN03_front", REF, "FRONT", alpha=0.45, coll=refc, distance=1.3)
e04 = add_reference(os.path.join(REF_DIR, "ELN-04.png"), "REF_ELN04_front", REF, "FRONT", alpha=0.55, coll=refc, distance=1.1)
e02.hide_viewport = True
e03.hide_viewport = True
e04.hide_viewport = False

# References BESIDE the model (for side-by-side detail inspection)
eb04 = add_reference_beside(os.path.join(REF_DIR, "ELN-04.png"), "REFB_ELN04_front", REF, "front", gap=0.12, coll=refc)
eb02 = add_reference_beside(os.path.join(REF_DIR, "ELN-02.png"), "REFB_ELN02_front", REF, "front", gap=0.12, coll=refc)
eb02.hide_viewport = True

# Review ortho cameras matching REF pixel-for-pixel
cams = review_cameras(REF, name="Review")

# Studio lighting in REVIEW collection
rev = collection("REVIEW")
for lname in ("Studio_Sun_Key", "Studio_Fill", "Studio_Rim"):
    old = bpy.data.objects.get(lname)
    if old:
        bpy.data.objects.remove(old, do_unlink=True)

def add_light(name, ltype, loc, rot_deg, energy, color=(1, 1, 1), size=2.0):
    ld = bpy.data.lights.new(name, ltype)
    ld.energy = energy
    ld.color = color
    if ltype == "AREA":
        ld.size = size
    elif ltype == "SUN":
        ld.angle = math.radians(8.0)
    lo = bpy.data.objects.new(name, ld)
    lo.location = loc
    lo.rotation_euler = tuple(math.radians(a) for a in rot_deg)
    rev.objects.link(lo)
    return lo

add_light("Studio_Sun_Key", "SUN", (2.0, -3.0, 3.5), (52, 0, 28), 3.2, (1.0, 0.98, 0.96))
add_light("Studio_Fill", "AREA", (-2.2, -2.5, 1.5), (72, 0, -40), 45.0, (0.92, 0.94, 1.0), size=2.5)
add_light("Studio_Rim", "AREA", (0.5, 2.4, 2.0), (118, 0, 170), 60.0, (0.96, 0.90, 1.0), size=2.0)

# Frame 3D viewport nicely to Front Orthographic
for area in bpy.context.screen.areas:
    if area.type == "VIEW_3D":
        sp = area.spaces.active
        sp.shading.type = "MATERIAL"
        rv = sp.region_3d
        rv.view_perspective = "ORTHO"
        rv.view_location = Vector((0.0, 0.0, 0.85))
        rv.view_distance = 2.6
        rv.view_rotation = Vector((0, 0, 0)).to_track_quat("Z", "Y")
        # Front view (-Y looking +Y): quaternion for Front ortho
        from mathutils import Euler
        rv.view_rotation = Euler((math.pi / 2, 0.0, 0.0), "XYZ").to_quaternion()

blend_path = os.path.join(BLEND_DIR, "elaina_modular.blend")
bpy.ops.wm.save_as_mainfile(filepath=blend_path)
result = {
    "saved": blend_path,
    "collections": [c.name for c in bpy.data.collections],
    "ref_m_per_px": round(REF.s, 6),
    "cameras": list(cams.keys()),
}
