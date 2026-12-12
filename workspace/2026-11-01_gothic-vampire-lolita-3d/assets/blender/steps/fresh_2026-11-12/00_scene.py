# Fresh build 2026-11-12 - step 00: empty scene, references, cameras, lights.
# Nothing from the previous .blend is used: the scene is emptied first.
import bpy, math, os

REPO = r"D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update"
CARD = os.path.join(REPO, "workspace", "2026-11-01_gothic-vampire-lolita-3d")
REFDIR = os.path.join(CARD, "visuals")
OUT = os.path.join(CARD, "assets", "blender", "renders", "fresh")
os.makedirs(OUT, exist_ok=True)

exec(open(os.path.join(REPO, ".agents", "skills", "blender-mcp-character", "scripts", "charkit.py")).read())

# --- empty the live scene (the saved .blend on disk is never touched)
for ob in list(bpy.data.objects):
    bpy.data.objects.remove(ob, do_unlink=True)
for c in list(bpy.data.collections):
    bpy.data.collections.remove(c)
for block in (bpy.data.meshes, bpy.data.materials, bpy.data.curves,
              bpy.data.cameras, bpy.data.lights, bpy.data.images):
    for b in list(block):
        if b.users == 0:
            block.remove(b)

sc = bpy.context.scene
sc.unit_settings.system = "METRIC"
sc.unit_settings.scale_length = 1.0
sc.render.resolution_x = 1024
sc.render.resolution_y = 1024
sc.render.resolution_percentage = 100
sc.render.film_transparent = False
sc.view_settings.view_transform = "Standard"
sc.view_settings.look = "None"
for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try:
        sc.render.engine = eng
        break
    except TypeError:
        pass

for name in ("BODY", "HEAD", "HAIR", "CLOTHES", "SHOES", "ACCESSORIES", "RIG", "REF", "REVIEW"):
    collection(name)

# --- references behind the model, exact scale (measured on the front sheet)
REF_F = Ref(1024, 1024, center_px=512, floor_px=996, top_px=29, height_m=1.550)
REF_B = Ref(1024, 1024, center_px=512, floor_px=1004, top_px=15, height_m=1.550)
REF_S = Ref(1024, 1024, center_px=512, floor_px=1009, top_px=20, height_m=1.550)

refc = collection("REF")
add_reference(os.path.join(REFDIR, "ref_front.png"), "REF_front", REF_F, "FRONT", alpha=0.55, coll=refc)
add_reference(os.path.join(REFDIR, "ref_back.png"), "REF_back", REF_B, "BACK", alpha=0.55, coll=refc)
add_reference(os.path.join(REFDIR, "ref_side.png"), "REF_side", REF_S, "RIGHT", alpha=0.40, coll=refc)

cams = review_cameras(REF_F)

# --- lights (toon materials read the light ramp, so keep one clear key)
sun = bpy.data.objects.new("Sun_Key", bpy.data.lights.new("Sun_Key", "SUN"))
sun.data.energy = 3.2
sun.data.angle = math.radians(25)
sun.rotation_euler = (math.radians(58), 0, math.radians(-28))
collection("REVIEW").objects.link(sun)

fill = bpy.data.objects.new("Sun_Fill", bpy.data.lights.new("Sun_Fill", "SUN"))
fill.data.energy = 1.3
fill.rotation_euler = (math.radians(62), 0, math.radians(150))
collection("REVIEW").objects.link(fill)

bpy.context.view_layer.update()
result = {"objects": len(bpy.data.objects), "collections": [c.name for c in bpy.data.collections],
          "engine": sc.render.engine, "out": OUT,
          "ref_front": REF_F.s, "cameras": sorted(cams)}
