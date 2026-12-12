# Master layout 'balkon_menara' - rebuilds the room in a new scene. Run in Blender.
import json
PLAN_INLINE = json.loads("{\n  \"scene\": \"balkon_menara_master\",\n  \"fps\": 24,\n  \"room\": {\n    \"name\": \"balkon_menara\",\n    \"label\": \"the circular open stone balcony at the top of a tall white fantasy tower at night\",\n    \"shape\": \"cylinder\",\n    \"size\": [\n      6,\n      6,\n      1.05\n    ],\n    \"ceiling\": false,\n    \"wall_color\": \"#8c939b\",\n    \"floor_color\": \"#5c4f45\",\n    \"env_master\": null,\n    \"props\": [\n      {\n        \"name\": \"tower_body\",\n        \"shape\": \"cylinder\",\n        \"size\": [\n          3.4,\n          3.4,\n          12\n        ],\n        \"location\": [\n          0,\n          0,\n          -12\n        ],\n        \"color\": \"#6f6a64\"\n      },\n      {\n        \"name\": \"balcony_slab\",\n        \"shape\": \"cylinder\",\n        \"size\": [\n          6.2,\n          6.2,\n          0.35\n        ],\n        \"location\": [\n          0,\n          0,\n          -0.36\n        ],\n        \"color\": \"#6f6a64\"\n      },\n      {\n        \"name\": \"upper_tower\",\n        \"shape\": \"cylinder\",\n        \"size\": [\n          2.2,\n          2.2,\n          5\n        ],\n        \"location\": [\n          0,\n          1.9\n        ],\n        \"color\": \"#7d7770\"\n      },\n      {\n        \"name\": \"door\",\n        \"shape\": \"box\",\n        \"size\": [\n          1,\n          0.15,\n          2.2\n        ],\n        \"location\": [\n          0,\n          0.78\n        ],\n        \"color\": \"#5a4a3e\"\n      },\n      {\n        \"name\": \"table\",\n        \"shape\": \"cylinder\",\n        \"size\": [\n          0.7,\n          0.7,\n          0.75\n        ],\n        \"location\": [\n          1.6,\n          0.6\n        ],\n        \"color\": \"#4d5260\"\n      },\n      {\n        \"name\": \"lantern\",\n        \"shape\": \"cylinder\",\n        \"size\": [\n          0.15,\n          0.15,\n          0.3\n        ],\n        \"location\": [\n          1.45,\n          0.75,\n          0.75\n        ],\n        \"color\": \"#6b6250\"\n      },\n      {\n        \"name\": \"teacup\",\n        \"shape\": \"cylinder\",\n        \"size\": [\n          0.12,\n          0.12,\n          0.1\n        ],\n        \"location\": [\n          1.72,\n          0.5,\n          0.75\n        ],\n        \"important\": true\n      }\n    ]\n  },\n  \"look\": {\n    \"style\": \"hand-drawn 2D anime feature film look, clean delicate line art, soft cel shading, painterly watercolor backgrounds, gentle film grain\",\n    \"architecture\": \"the circular open balcony at the top of a tall slender white-stone fantasy tower; a waist-high carved stone balustrade runs all around; a slimmer upper tower rises at the back of the balcony with an arched wooden door in its front, warm light glowing through the door's small window\",\n    \"wall_material\": \"pale cream carved stone with thin gold filigree inlay along the top rail\",\n    \"floor_material\": \"worn pale stone tiles laid in a circular pattern\",\n    \"key_props\": \"a small round wrought-iron table on the right side of the balcony with a small brass lantern and a white porcelain teacup on it\",\n    \"key_light\": \"cool silver-blue moonlight from high camera left, soft and even\",\n    \"fill_light\": \"warm golden glow from the lantern on the table and from the door window, faint starlight everywhere\",\n    \"time_of_day\": \"late night, clear sky packed with stars and a faint milky way, thin crescent moon high left, far below a misty valley with tiny warm village lights and dark mountain silhouettes\",\n    \"color_grade\": \"deep indigo and violet sky, silver-blue highlights, warm gold accents, soft bloom on lights and gold, calm and dreamy\",\n    \"lens_mm\": 35,\n    \"aspect\": \"16:9\"\n  },\n  \"camera\": {\n    \"lens\": 35\n  },\n  \"characters\": [],\n  \"segments\": []\n}")
RENDER = False
SAVE_MASTER = False

"""Stage 1 - 3D blocking, camera rig and blocking renders from a shot plan (plan.json).

Run it in the Blender the user has open, through the Blender MCP (execute_blender_code):

    p = r"<repo>/.agents/skills/blender-flow-vids-director/scripts/blocking_scene.py"
    g = {"__name__": "__main__", "__file__": p, "PLAN_PATH": r"<repo>/mr_mak/productions/<scene>/plan.json"}
    exec(compile(open(p, encoding="utf-8").read(), p, "exec"), g)
    result = g["RESULT"]

Optional globals: RENDER (default True), SAVE_MASTER (default True).

It never touches the user's current scene: everything goes into a new scene
"BLK_<scene>" (rebuilt on each run). It builds
  * the room (box or cylinder, open top) and props in flat matte colours,
  * one primitive block per character (body + a nose that shows the facing):
    main = BLACK, second = WHITE, npc / important object = YELLOW,
  * a camera that rides its own Bezier rail (Follow Path) and looks at an Empty
    target that rides a separate Bezier rail (Track To), so either can be edited alone,
and renders (Workbench = the viewport look) into <root>/temp_disposable/<scene>/:
  layout_temp_<scene>.png              frame 1 still (Flow layout reference)
  blocking_chunk_<scene>_segNN.mp4     one blocking video per segment
It writes <production>/blocking_timeline.json (camera + characters at each
segment's first and last frame, with their place in the frame) and saves the
room as a reusable master in <production>/blender_masters/.
"""
import json
import math
import os
import re

import bmesh
import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

ROLE_COLORS = {  # the user's colour code: never reuse these for walls or props
    "main": (0.0, 0.0, 0.0, 1.0),
    "second": (1.0, 1.0, 1.0, 1.0),
    "npc": (1.0, 0.85, 0.0, 1.0),
}
ROLE_NAMES = {"main": "BLACK", "second": "WHITE", "npc": "YELLOW"}
DEFAULTS = {"wall": (0.55, 0.58, 0.62, 1.0), "floor": (0.36, 0.31, 0.27, 1.0),
            "ceiling": (0.70, 0.70, 0.68, 1.0), "prop": (0.45, 0.47, 0.55, 1.0)}


def slug(text):
    return re.sub(r"[^a-z0-9]+", "_", str(text).lower()).strip("_") or "x"


def rgba(value, fallback):
    if value is None:
        return fallback
    if isinstance(value, str):
        h = value.lstrip("#")
        value = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    v = list(value) + [1.0] * (4 - len(value))
    return tuple(v[:4])


def linear(c):
    """Plan colours are display (sRGB) values; Blender stores linear ones."""
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def material(name, color):
    color = tuple(linear(c) for c in color[:3]) + (color[3],)
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    mat.diffuse_color = color  # Workbench (viewport) colour
    mat.roughness, mat.metallic = 1.0, 0.0
    tree = mat.node_tree  # 5.0+: new materials already have Principled + Output
    bsdf = next((n for n in tree.nodes if n.type == "BSDF_PRINCIPLED"), None) if tree else None
    if bsdf:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 1.0
        for key in ("Specular IOR Level", "Specular"):
            if key in bsdf.inputs:
                bsdf.inputs[key].default_value = 0.0
    return mat


def mesh_object(name, bm, coll, mats):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for m in mats:
        me.materials.append(m)
    ob = bpy.data.objects.new(name, me)
    coll.objects.link(ob)
    return ob


def box(bm, size, center=(0, 0, 0)):
    res = bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=res["verts"])
    bmesh.ops.translate(bm, vec=Vector(center), verts=res["verts"])
    return res["verts"]


def cylinder(bm, radius, depth, center=(0, 0, 0), segments=32):
    res = bmesh.ops.create_cone(bm, cap_ends=True, segments=segments, radius1=radius, radius2=radius, depth=depth)
    bmesh.ops.translate(bm, vec=Vector(center), verts=res["verts"])
    return res["verts"]


def build_room(room, coll):
    shape = room.get("shape", "box")
    sx, sy, sz = room.get("size", [6, 5, 3])
    bm = bmesh.new()
    if shape == "cylinder":
        cylinder(bm, sx / 2, sz, (0, 0, sz / 2), segments=48)
    else:
        box(bm, (sx, sy, sz), (0, 0, sz / 2))
    bmesh.ops.reverse_faces(bm, faces=bm.faces[:])  # normals point into the room
    top = [f for f in bm.faces if f.calc_center_median().z > sz - 1e-4]
    if not room.get("ceiling", False):
        bmesh.ops.delete(bm, geom=top, context="FACES")
    for f in bm.faces:
        c = f.calc_center_median().z
        f.material_index = 1 if c < 1e-4 else (2 if c > sz - 1e-4 else 0)
    mats = [material(f"BLK_wall_{slug(room.get('name', 'room'))}", rgba(room.get("wall_color"), DEFAULTS["wall"])),
            material(f"BLK_floor_{slug(room.get('name', 'room'))}", rgba(room.get("floor_color"), DEFAULTS["floor"])),
            material(f"BLK_ceiling_{slug(room.get('name', 'room'))}", rgba(room.get("ceiling_color"), DEFAULTS["ceiling"]))]
    ob = mesh_object(f"ROOM_{slug(room.get('name', 'room'))}", bm, coll, mats)
    built = [ob.name]
    for prop in room.get("props", []):
        bm = bmesh.new()
        size = prop.get("size", [1, 1, 1])
        if prop.get("shape") == "cylinder":
            cylinder(bm, size[0] / 2, size[2], (0, 0, size[2] / 2))
        else:
            box(bm, size, (0, 0, size[2] / 2))
        color = ROLE_COLORS["npc"] if prop.get("important") else rgba(prop.get("color"), DEFAULTS["prop"])
        p = mesh_object(f"PROP_{slug(prop.get('name', 'prop'))}", bm, coll,
                        [material(f"BLK_prop_{slug(prop.get('name', 'prop'))}", color)])
        loc = list(prop.get("location", [0, 0])) + [0.0]
        p.location = loc[:3]
        p.rotation_euler.z = math.radians(prop.get("rotation_z", 0))
        built.append(p.name)
    return built


def build_character(ch, coll):
    role = ch.get("role", "npc")
    if role not in ROLE_COLORS:
        raise ValueError(f"character {ch.get('id')}: role must be main, second or npc")
    h = float(ch.get("height", 1.7))
    w = float(ch.get("width", 0.45))
    bm = bmesh.new()
    box(bm, (w, w * 0.6, h), (0, 0, h / 2))
    box(bm, (w * 0.3, w * 0.3, h * 0.08), (0, -w * 0.45, h * 0.9))  # nose: front = -Y at facing 0
    ob = mesh_object(f"CHAR_{ROLE_NAMES[role]}_{slug(ch.get('id', ch.get('label', role)))}", bm, coll,
                     [material(f"BLK_{ROLE_NAMES[role].lower()}", ROLE_COLORS[role])])
    keys = ch.get("keys") or [{"frame": 1, "location": ch.get("location", [0, 0]), "facing": ch.get("facing", 0)}]
    for k in keys:
        loc = list(k["location"]) + [0.0] * (3 - len(k["location"]))
        ob.location = loc
        ob.rotation_euler.z = math.radians(k.get("facing", 0))
        ob.keyframe_insert("location", frame=k["frame"])
        ob.keyframe_insert("rotation_euler", index=2, frame=k["frame"])
    return ob


def bezier_rail(name, points, coll):
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    sp = cu.splines.new("BEZIER")
    sp.bezier_points.add(len(points) - 1)
    for bp, co in zip(sp.bezier_points, points):
        bp.co = co
        bp.handle_left_type = bp.handle_right_type = "AUTO"
    ob = bpy.data.objects.new(name, cu)
    coll.objects.link(ob)
    return ob


def follow(ob, rail, keys, frame_start, frame_end):
    con = ob.constraints.new("FOLLOW_PATH")
    con.target = rail
    con.use_fixed_location = True
    con.use_curve_follow = False
    keys = keys or [[frame_start, 0.0], [frame_end, 1.0]]
    for frame, factor in keys:
        con.offset_factor = factor
        ob.keyframe_insert(f'constraints["{con.name}"].offset_factor', frame=frame)
    return con


def build_camera(cam_plan, coll, frame_start, frame_end):
    path = cam_plan.get("path") or [[0, -4, 1.6], [1, -3.5, 1.6]]
    target_path = cam_plan.get("target_path") or [[0, 0, 1.2]]
    if len(path) < 2:
        path = [path[0], path[0]]
    cam_rail = bezier_rail("CAM_Rail", path, coll)
    cam = bpy.data.objects.new("CAM_Blocking", bpy.data.cameras.new("CAM_Blocking"))
    coll.objects.link(cam)
    cam.data.lens = float(cam_plan.get("lens", 35))
    cam.data.sensor_width = float(cam_plan.get("sensor_width", 36))
    follow(cam, cam_rail, cam_plan.get("rail_keys"), frame_start, frame_end)
    target = bpy.data.objects.new("CAM_Target", None)
    target.empty_display_type, target.empty_display_size = "SPHERE", 0.2
    coll.objects.link(target)
    if len(target_path) > 1:
        follow(target, bezier_rail("CAM_TargetRail", target_path, coll), cam_plan.get("target_keys"), frame_start, frame_end)
    else:
        target.location = target_path[0]
    track = cam.constraints.new("TRACK_TO")
    track.target, track.track_axis, track.up_axis = target, "TRACK_NEGATIVE_Z", "UP_Y"
    return cam, target


def segment_frames(plan, fps):
    """Contiguous segments: segment k+1 starts on the frame segment k ends (the chain frame)."""
    out, start, warnings = [], 1, []
    for i, seg in enumerate(plan.get("segments", []), 1):
        if "start" in seg and "end" in seg:
            s, e = int(seg["start"]), int(seg["end"])
        else:
            s, e = start, start + round(float(seg.get("seconds", 6)) * fps)
        seconds = (e - s) / fps
        if not 5 <= seconds <= 8:
            warnings.append(f"segment {i} is {seconds:.2f} s; the rule is 5-8 s per segment")
        out.append({"index": i, "id": seg.get("id", i), "start": s, "end": e, "seconds": round(seconds, 3)})
        start = e
    return out, warnings


def frame_state(sc, cam, target, chars):
    dg = bpy.context.evaluated_depsgraph_get()
    cam_e = cam.evaluated_get(dg)
    cam_loc = cam_e.matrix_world.translation
    state = {"camera": {"location": [round(v, 3) for v in cam_loc],
                        "target": [round(v, 3) for v in target.evaluated_get(dg).matrix_world.translation],
                        "lens": cam.data.lens},
             "characters": {}}
    for ch, ob in chars:
        e = ob.evaluated_get(dg)
        head = e.matrix_world @ Vector((0, 0, float(ch.get("height", 1.7)) * 0.9))
        v = world_to_camera_view(sc, cam_e, head)
        state["characters"][ch["id"]] = {
            "location": [round(c, 3) for c in e.matrix_world.translation],
            "facing_deg": round(math.degrees(e.matrix_world.to_euler().z) % 360, 1),
            "screen_x": round(v.x, 3), "screen_y": round(v.y, 3),
            "distance_m": round((head - cam_loc).length, 2),
            "in_frame": bool(0 <= v.x <= 1 and 0 <= v.y <= 1 and v.z > 0)}
    return state


def set_output(sc, path):
    st = sc.render.image_settings
    if path.lower().endswith(".mp4"):
        st.media_type = "VIDEO"  # 5.0+: before file_format
        st.file_format = "FFMPEG"
        ff = sc.render.ffmpeg
        ff.format, ff.codec, ff.constant_rate_factor, ff.ffmpeg_preset = "MPEG4", "H264", "MEDIUM", "GOOD"
        ff.audio_codec = "NONE"
    else:
        st.media_type, st.file_format = "IMAGE", "PNG"
    sc.render.use_file_extension = True
    sc.render.filepath = path


def render(sc, path, animation):
    set_output(sc, path)
    with bpy.context.temp_override(scene=sc):
        bpy.ops.render.render(animation=animation, write_still=not animation, scene=sc.name)
    return {"path": path, "bytes": os.path.getsize(path) if os.path.exists(path) else 0}


def save_master(sc, plan, plan_path, prod_dir, room_objects):
    loc = slug(plan["room"].get("name", "room"))
    out = os.path.join(prod_dir, "blender_masters")
    os.makedirs(out, exist_ok=True)
    blend = os.path.join(out, f"{loc}_layout_master.blend")
    blocks = {bpy.data.objects[n] for n in room_objects}
    bpy.data.libraries.write(blend, blocks, fake_user=True)  # room only, not the user's whole file
    source = open(__file__, encoding="utf-8").read() if "__file__" in globals() else None
    py = None
    if source:
        master_plan = {"scene": f"{loc}_master", "fps": plan.get("fps", 24), "room": plan["room"],
                       "look": plan.get("look", {}), "camera": {"lens": plan.get("camera", {}).get("lens", 35)},
                       "characters": [], "segments": []}
        py = os.path.join(out, f"{loc}_layout_master.py")
        with open(py, "w", encoding="utf-8") as f:
            f.write(f"# Master layout '{loc}' - rebuilds the room in a new scene. Run in Blender.\n")
            f.write("import json\n")  # the plan is stored as a JSON string: true/false/null stay valid
            f.write(f"PLAN_INLINE = json.loads({json.dumps(json.dumps(master_plan, indent=2))})\n")
            f.write("RENDER = False\nSAVE_MASTER = False\n\n")
            f.write(source)
    return {"blend": blend, "py": py}


def run(plan, plan_path):
    scene_slug = slug(plan.get("scene", "scene"))
    fps = int(plan.get("fps", 24))
    # plan.json lives in <root>/productions/<scene>/, so <root> is three levels up
    root = plan.get("root") or (os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(plan_path))))
                                if plan_path else os.getcwd())
    prod_dir = os.path.dirname(os.path.abspath(plan_path)) if plan_path else os.path.join(root, "productions", scene_slug)
    temp_dir = os.path.join(root, "temp_disposable", scene_slug)
    segments, warnings = segment_frames(plan, fps)
    roles = [c.get("role") for c in plan.get("characters", [])]
    for r in ("main", "second"):
        if roles.count(r) > 1:
            raise ValueError(f"only one '{r}' character: its colour ({ROLE_NAMES[r]}) must map to one sheet")

    old = bpy.data.scenes.get(f"BLK_{scene_slug}")
    if old:  # rebuild: remove only what the previous run made, so names never get .001
        datas = set()
        for ob in list(old.collection.all_objects):
            if ob.data is not None:
                datas.add(ob.data)
            bpy.data.objects.remove(ob, do_unlink=True)
        for coll in list(old.collection.children_recursive):
            bpy.data.collections.remove(coll)
        bpy.data.scenes.remove(old)
        for data in datas:
            if data.users == 0:
                for store in (bpy.data.meshes, bpy.data.curves, bpy.data.cameras):
                    if data.name in store and store[data.name] == data:
                        store.remove(data)
                        break
    sc = bpy.data.scenes.new(f"BLK_{scene_slug}")
    sc.render.fps, sc.render.fps_base = fps, 1.0
    sc.render.resolution_x, sc.render.resolution_y = plan.get("resolution", [1920, 1080])
    sc.render.resolution_percentage = 100
    sc.frame_start = 1
    sc.frame_end = segments[-1]["end"] if segments else 1
    sc.render.engine = "BLENDER_WORKBENCH"  # the viewport (OpenGL) look, works with or without a UI
    sh = sc.display.shading
    # FLAT keeps every colour exact (a side wall never turns as dark as the BLACK block); cavity draws the edges
    sh.light, sh.color_type = "FLAT", "MATERIAL"
    sh.show_cavity, sh.cavity_type = True, "BOTH"
    sh.show_specular_highlight = False
    world = bpy.data.worlds.get("BLK_world") or bpy.data.worlds.new("BLK_world")
    world.color = (0.05, 0.06, 0.08)  # dark blue-grey sky: never mistaken for the WHITE block
    sc.world = world
    # room normals point inward: a wall between an outside camera and the room is skipped (dollhouse view)
    sh.show_backface_culling = True
    sc.view_settings.view_transform = "Standard"

    rig = bpy.data.collections.new(f"BLK_{scene_slug}_rig")
    room_coll = bpy.data.collections.new(f"BLK_{scene_slug}_room")
    char_coll = bpy.data.collections.new(f"BLK_{scene_slug}_characters")
    for c in (room_coll, char_coll, rig):
        sc.collection.children.link(c)
    room_objects = build_room(plan["room"], room_coll)
    chars = [(ch, build_character(ch, char_coll)) for ch in plan.get("characters", [])]
    cam, target = build_camera(plan.get("camera", {}), rig, sc.frame_start, sc.frame_end)
    sc.camera = cam
    win = getattr(bpy.context, "window", None)
    if win is not None:
        win.scene = sc  # show it in the viewport for checking

    timeline = {"scene": scene_slug, "fps": fps, "resolution": [sc.render.resolution_x, sc.render.resolution_y],
                "frame_end": sc.frame_end, "segments": [], "warnings": warnings,
                "mapping": [{"id": ch["id"], "label": ch.get("label", ch["id"]), "role": ch.get("role"),
                             "block": ROLE_NAMES[ch.get("role", "npc")], "object": ob.name} for ch, ob in chars]}
    for seg in segments:
        sc.frame_set(seg["start"])
        first = frame_state(sc, cam, target, chars)
        sc.frame_set(seg["end"])
        last = frame_state(sc, cam, target, chars)
        timeline["segments"].append({**seg, "first": first, "last": last})
    sc.frame_set(1)

    result = {"ok": True, "scene": sc.name, "temp_dir": temp_dir, "segments": segments, "warnings": warnings,
              "renders": []}
    if globals().get("RENDER", True) and segments:
        os.makedirs(temp_dir, exist_ok=True)
        result["renders"].append(render(sc, os.path.join(temp_dir, f"layout_temp_{scene_slug}.png"), False))
        for seg in segments:
            sc.frame_start, sc.frame_end = seg["start"], seg["end"]
            name = f"blocking_chunk_{scene_slug}_seg{seg['index']:02d}.mp4"
            result["renders"].append(render(sc, os.path.join(temp_dir, name), True))
        sc.frame_start, sc.frame_end = 1, timeline["frame_end"]
        bad = [r["path"] for r in result["renders"] if not r["bytes"]]
        if bad:
            result["ok"] = False
            result["error"] = f"empty or missing render: {bad}"
    if plan_path:
        os.makedirs(prod_dir, exist_ok=True)
        with open(os.path.join(prod_dir, "blocking_timeline.json"), "w", encoding="utf-8") as f:
            json.dump(timeline, f, indent=2)
        result["timeline"] = os.path.join(prod_dir, "blocking_timeline.json")
    if globals().get("SAVE_MASTER", True) and plan_path:
        result["master"] = save_master(sc, plan, plan_path, prod_dir, room_objects)
    return result


def _load_plan():
    if "PLAN_INLINE" in globals():
        return globals()["PLAN_INLINE"], globals().get("PLAN_PATH")
    path = globals().get("PLAN_PATH") or os.environ.get("BLOCKING_PLAN")
    if not path:
        import sys
        if "--" in sys.argv:
            path = sys.argv[sys.argv.index("--") + 1]
    if not path:
        raise ValueError("set PLAN_PATH (path to plan.json)")
    with open(path, encoding="utf-8") as f:
        return json.load(f), path


if __name__ == "__main__":
    _plan, _path = _load_plan()
    RESULT = run(_plan, _path)
    print(json.dumps(RESULT, indent=2))
