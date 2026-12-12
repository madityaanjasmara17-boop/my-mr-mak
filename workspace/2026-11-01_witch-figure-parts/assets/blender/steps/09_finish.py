from mathutils import Quaternion
# Reference photo behind the model in Front view, material shading in the viewport.
REF = Ref(1493, 2000, center_px=690, floor_px=1805, top_px=285, height_m=1.52)
refc = clear_coll("REF")
add_reference(ROOT + "/visuals/reference/witch-figure-reference.jpg", "REF_photo_front", REF, "FRONT", alpha=.55, coll=refc, distance=.6)
for win in bpy.context.window_manager.windows:
    for area in win.screen.areas:
        if area.type == "VIEW_3D":
            area.spaces.active.shading.type = "MATERIAL"
            area.spaces.active.overlay.show_extras = True
            r3d = area.spaces.active.region_3d
            r3d.view_perspective = "ORTHO"
            r3d.view_rotation = Quaternion((math.sqrt(.5), math.sqrt(.5), 0, 0))
            r3d.view_location = (0, 0, .92)
            r3d.view_distance = 2.3
# review cameras and lights out of the way; they still work for rendering
bpy.context.view_layer.layer_collection.children["REVIEW"].hide_viewport = True
groups = {}
for c in ("BODY", "HEAD", "HAIR", "BLOUSE", "SKIRT", "BOOTS", "HAT", "ACCESSORIES"):
    objs = [o for o in bpy.data.collections[c].objects if o.type == "MESH"]
    s = stats(objs)
    groups[c] = {"objects": len(objs), "tris": s["_total_tris"]}
result = {"parts": groups, "total_tris": sum(g["tris"] for g in groups.values())}
