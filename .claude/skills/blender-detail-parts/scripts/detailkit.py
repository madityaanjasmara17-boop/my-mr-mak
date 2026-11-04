"""detailkit: compare a model's details BESIDE the reference, at the same angle.

A reference behind the model is hidden by the model, so it only shows the shape.
These helpers put the reference next to the model and render both with the same
view, scale and crop.

Load inside Blender (execute_blender_code), after charkit:

    exec(open(r"<repo>/.agents/skills/blender-mcp-character/scripts/charkit.py").read())
    exec(open(r"<repo>/.agents/skills/blender-detail-parts/scripts/detailkit.py").read())

Views are named by where the viewer stands. The character faces -Y, its left is +X:
    front       viewer at -Y   numpad 1
    back        viewer at +Y   ctrl+numpad 1
    char_left   viewer at +X   numpad 3 (sees the character's left side)
    char_right  viewer at -X   ctrl+numpad 3 (sees the character's right side)
"""
import bpy, math
import numpy as np
from mathutils import Vector

_DETAIL_VIEWS = {
    # toward: from the model to the viewer. right: world direction of screen right.
    "front": {"toward": (0, -1, 0), "right": (1, 0, 0), "rz": 0.0},
    "back": {"toward": (0, 1, 0), "right": (-1, 0, 0), "rz": math.pi},
    "char_left": {"toward": (1, 0, 0), "right": (0, 1, 0), "rz": math.pi / 2},
    "char_right": {"toward": (-1, 0, 0), "right": (0, -1, 0), "rz": -math.pi / 2},
}


def _span(ref):
    """Blender sizes image empties and ortho cameras by the longer image side."""
    return max(ref.w, ref.h) * ref.s


def add_reference_beside(path, name, ref, view="front", gap=0.15, coll=None):
    """Put a reference image NEXT TO the model at the same scale, in the model's
    own plane, so nothing covers it. Visible only in the matching orthographic
    view. It is not rendered and cannot be selected. Returns the empty."""
    v = _DETAIL_VIEWS[view]
    img = bpy.data.images.load(path, check_existing=True)
    e = bpy.data.objects.get(name)
    if e is None:
        e = bpy.data.objects.new(name, None)
        (coll or collection("REF")).objects.link(e)
    e.empty_display_type = "IMAGE"
    e.data = img
    e.empty_display_size = _span(ref)
    e.empty_image_offset = (-0.5, -0.5)
    e.empty_image_depth = "DEFAULT"
    e.empty_image_side = "FRONT"
    e.show_empty_image_perspective = False
    e.show_empty_image_orthographic = True
    e.use_empty_image_alpha = False
    e.color[3] = 1.0
    # The model's half width is at most half the image width, so one full image
    # width from the centre plus the gap leaves the two clear of each other.
    width = ref.w * ref.s
    e.location = Vector(v["right"]) * (width + gap) + Vector((0, 0, ref.z(ref.h / 2)))
    e.rotation_euler = (math.pi / 2, 0, v["rz"])
    e.hide_select = True
    e.hide_render = True
    return e


def detail_camera(ref, view="front", name="Detail"):
    """Orthographic camera that frames the world exactly like the reference
    image, so a pixel box means the same thing on the render and the reference."""
    v = _DETAIL_VIEWS[view]
    cname = f"{name}_{view}"
    cam = bpy.data.objects.get(cname)
    if cam is None:
        cam = bpy.data.objects.new(cname, bpy.data.cameras.new(cname))
        collection("REVIEW").objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = _span(ref)
    cam.data.sensor_fit = "AUTO"
    cam.data.clip_end = 20
    # The image centre may not be the character's centre.
    offset = Vector(v["right"]) * ((ref.w / 2 - ref.cx) * ref.s)
    cam.location = Vector(v["toward"]) * 6 + offset + Vector((0, 0, ref.z(ref.h / 2)))
    cam.rotation_euler = (math.pi / 2, 0, v["rz"])
    return cam


def _write_png(rgba, path):
    h, w = rgba.shape[:2]
    out = bpy.data.images.new("detail_tmp", w, h, alpha=True)
    out.pixels[:] = rgba[::-1].ravel()
    out.filepath_raw = path
    out.file_format = "PNG"
    out.save()
    bpy.data.images.remove(out)
    return path


def _flatten(a, bg=(1.0, 1.0, 1.0)):
    al = a[:, :, 3:4]
    a = a.copy()
    a[:, :, :3] = a[:, :, :3] * al + np.array(bg, dtype=np.float32) * (1 - al)
    a[:, :, 3] = 1
    return a


def detail_compare(ref_path, ref, view, box, out, engine="BLENDER_WORKBENCH", scale=3, gap_px=12,
                   name="Detail"):
    """Render the model from `view` with the reference's exact framing, crop the
    same pixel box from both, and write reference | model next to each other.

    box: (x0, y0, x1, y1) in reference pixels, top-left origin.
    Renders go through the scene's visibility, so hide what must not show first.
    The render settings it changes are restored afterwards."""
    sc = bpy.context.scene
    cam = detail_camera(ref, view, name)
    keep = (sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage,
            sc.render.filepath, sc.render.image_settings.file_format,
            sc.render.image_settings.color_mode)
    sc.render.resolution_x, sc.render.resolution_y = ref.w, ref.h
    sc.render.resolution_percentage = 100
    raw = out[:-4] + "_render.png" if out.lower().endswith(".png") else out + "_render.png"
    try:
        render_view(cam, raw, engine, transparent=True)
    finally:
        (sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage,
         sc.render.filepath, sc.render.image_settings.file_format,
         sc.render.image_settings.color_mode) = keep
    r, m = _pixels(ref_path), _pixels(raw)
    if r.shape[:2] != (ref.h, ref.w):
        raise ValueError(f"Ref says {ref.w}x{ref.h}, the image is {r.shape[1]}x{r.shape[0]}")
    x0, y0, x1, y1 = box
    if not (0 <= x0 < x1 <= ref.w and 0 <= y0 < y1 <= ref.h):
        raise ValueError(f"box {box} is outside the {ref.w}x{ref.h} reference")
    crop = lambda a: _flatten(a[y0:y1, x0:x1]).repeat(scale, 0).repeat(scale, 1)
    left, right = crop(r), crop(m)
    # White strip so the two pictures cannot be read as one.
    strip = np.ones((left.shape[0], gap_px, 4), dtype=np.float32)
    _write_png(np.concatenate([left, strip, right], axis=1), out)
    filled = float((m[y0:y1, x0:x1, 3] > 0.5).mean())
    return {"out": out, "render": raw, "view": view, "box": list(box),
            "model_covers_crop": round(filled, 3)}
