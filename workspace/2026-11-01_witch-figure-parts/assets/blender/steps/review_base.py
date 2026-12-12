# Base mannequin alone: three orthographic views and clay close-ups.
SHOTS = {
    "torso_front": ((.55, -1.15, 1.25), (0, 0, 1.03), 42),
    "torso_back": ((-.55, 1.15, 1.25), (0, 0, 1.03), 42),
    "torso_side": ((-1.25, -.15, 1.05), (0, 0, 1.03), 42),
    "hips_legs": ((.55, -1.5, .75), (0, 0, .62), 40),
    "hand_top": ((.72, -.22, 1.48), (.60, 0, 1.2), 50),
    "hand_under": ((.72, -.25, .98), (.60, 0, 1.2), 50),
    "foot": ((.28, -.42, .22), (.06, -.03, .06), 50),
    "head_34": ((.38, -.62, 1.46), (0, 0, 1.38), 60),
    "neck_back": ((-.3, .62, 1.38), (0, 0, 1.25), 60),
}


def poke_view(view, res=(900, 1100)):
    """Dressed render with the base in flat red: red pixels mean the base shows."""
    sc = bpy.context.scene
    saved = isolate([o.name for o in bpy.data.objects if o.type in ("MESH", "CURVE") and o.name != "Cube"])
    red = bpy.data.materials.new("TMP_Poke")
    red.use_nodes = True
    nt = red.node_tree
    nt.nodes.clear()
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = (1, 0, 0, 1)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(em.outputs[0], out.inputs["Surface"])
    base = bpy.data.objects["Base_Mannequin"]
    keep = base.data.materials[0]
    base.data.materials[0] = red
    old_res = sc.render.resolution_x, sc.render.resolution_y
    sc.render.resolution_x, sc.render.resolution_y = res
    cams = setup_review(ortho=1.75, zc=.78)
    p = REVIEW + f"\\poke_{view}.png"
    render_view(cams[view], p, "BLENDER_EEVEE")
    base.data.materials[0] = keep
    bpy.data.materials.remove(red)
    sc.render.resolution_x, sc.render.resolution_y = old_res
    restore(saved)
    a = _pixels(p)
    m = (a[:, :, 0] > .7) & (a[:, :, 1] < .25) & (a[:, :, 2] < .25)
    ys, xs = np.where(m)
    return {"red_px": int(m.sum()), "box_px": [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())] if m.any() else None}


def base_review(names=None, res=(520, 520), target=None):
    saved = isolate(target or ["Base_Mannequin"])
    sc = bpy.context.scene
    old_res = sc.render.resolution_x, sc.render.resolution_y
    cams = setup_review(ortho=1.75, zc=.78)
    out = []
    if names is None:
        sc.render.resolution_x, sc.render.resolution_y = 660, 640
        paths = []
        for v in ("front", "right", "back"):
            p = REVIEW + f"\\base_{v}.png"
            render_view(cams[v], p, "BLENDER_EEVEE")
            paths.append(p)
        side_by_side(paths, REVIEW + "\\base_3views.png")
        out.append(REVIEW + "\\base_3views.png")
    else:
        sc.render.resolution_x, sc.render.resolution_y = res
        cam = bpy.data.objects["Review_shot"]
        cam.data.type = "PERSP"
        cam.data.clip_end = 20
        paths = []
        for nm in names:
            loc, aim, lens = SHOTS[nm]
            cam.location = loc
            cam.rotation_euler = (Vector(aim) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
            cam.data.lens = lens
            bpy.context.view_layer.update()
            p = REVIEW + f"\\base_{nm}.png"
            render_view(cam, p, "BLENDER_EEVEE")
            paths.append(p)
        joined = REVIEW + "\\base_closeups.png"
        side_by_side(paths, joined)
        out.append(joined)
    sc.render.resolution_x, sc.render.resolution_y = old_res
    restore(saved)
    return out
