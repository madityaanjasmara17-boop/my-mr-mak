# Master layout 'aethelgard_round_library' - rebuilds the room in a new scene. Run in Blender.
import json
PLAN_INLINE = json.loads("{\n  \"scene\": \"aethelgard_round_library_master\",\n  \"fps\": 24,\n  \"room\": {\n    \"name\": \"aethelgard_round_library\",\n    \"label\": \"round library under a crystal dome at the top of Aethelgard Tower\",\n    \"shape\": \"cylinder\",\n    \"size\": [\n      12,\n      12,\n      7\n    ],\n    \"ceiling\": false,\n    \"props\": [\n      {\n        \"name\": \"round_marble_table\",\n        \"shape\": \"cylinder\",\n        \"size\": [\n          2.2,\n          2.2,\n          0.9\n        ],\n        \"location\": [\n          0,\n          0,\n          0.45\n        ],\n        \"important\": true\n      },\n      {\n        \"name\": \"arched_window\",\n        \"shape\": \"box\",\n        \"size\": [\n          3,\n          0.3,\n          4.5\n        ],\n        \"location\": [\n          0,\n          5.6,\n          2.4\n        ]\n      },\n      {\n        \"name\": \"book_shelves\",\n        \"shape\": \"box\",\n        \"size\": [\n          10,\n          0.6,\n          3.2\n        ],\n        \"location\": [\n          0,\n          -5,\n          1.6\n        ]\n      },\n      {\n        \"name\": \"tall_door\",\n        \"shape\": \"box\",\n        \"size\": [\n          1.8,\n          0.3,\n          3\n        ],\n        \"location\": [\n          5.4,\n          0,\n          1.5\n        ],\n        \"important\": true\n      }\n    ]\n  },\n  \"look\": {},\n  \"camera\": {\n    \"lens\": 35\n  },\n  \"characters\": [],\n  \"segments\": []\n}")
RENDER = False
SAVE_MASTER = False

"""Stage 1 - 3D blocking, camera rig and blocking renders from a shot plan (plan.json).

Run it in the Blender the user has open, through the Blender MCP (execute_blender_code):

    p = r"<repo>/.agents/skills/blender-flow-vids-director/scripts/blocking_scene.py"
    g = {"__name__": "__main__", "__file__": p, "PLAN_PATH": r"<repo>/mr_mak/productions/<scene>/plan.json"}
    exec(compile(open(p, encoding="utf-8").read(), p, "exec"), g)
    result = g["RESULT"]

Optional globals: RENDER (default True), SAVE_MASTER (default True), RENDER_CHUNKS (default False:
one mp4 per segment is 20+ extra encodes and the full cut already shows the same frames).

Long single renders are what gets Blender killed: a 268 s 1080p full cut froze the UI for
minutes and the process was closed. So work is split into short modes instead:
  STILLS_ONLY = True   one still per cut at STILL_RES % (default 50): seconds, not minutes
  SEGMENTS_ONLY = [n]  render only those segment mp4s, at CHUNK_RES % (default 40) and
                       CHUNK_FPS (default 12): a dozen segments per call is still short
RENDER with neither flag keeps the old stills + full-cut behaviour.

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
from mathutils import Matrix, Vector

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


MARK_COLOR = (0.85, 0.05, 0.05, 1.0)  # red marks: tail lights, the key small object


def build_character(ch, coll):
    """One block per actor. "body": "car" makes a vehicle (front = -Y at facing 0).
    Two look-alike vehicles must differ in SHAPE as well as colour (AI video swaps
    look-alikes): give them a different "mark" (stripe / dots) and "back" (sloped / trunk)."""
    role = ch.get("role", "npc")
    if role not in ROLE_COLORS:
        raise ValueError(f"character {ch.get('id')}: role must be main, second or npc")
    h = float(ch.get("height", 1.7))
    w = float(ch.get("width", 0.45))
    bm = bmesh.new()
    mats = [material(f"BLK_{ROLE_NAMES[role].lower()}", ROLE_COLORS[role])]
    if ch.get("body") == "car":
        L, W, H = (float(v) for v in ch.get("size", [4.2, 1.8, 1.3]))
        clear = 0.25
        box(bm, (W, L, H * 0.45), (0, 0, clear + H * 0.225))
        sloped = ch.get("back", "trunk") == "sloped"
        cabin_len = L * (0.62 if sloped else 0.45)
        box(bm, (W * 0.86, cabin_len, H * 0.42), (0, L * (0.08 if sloped else 0.0), clear + H * 0.66))
        for sx in (-1, 1):
            for sy in (-1, 1):
                res = bmesh.ops.create_cone(bm, cap_ends=True, segments=16, radius1=0.33, radius2=0.33, depth=0.24)
                bmesh.ops.rotate(bm, verts=res["verts"], cent=Vector((0, 0, 0)),
                                 matrix=Matrix.Rotation(math.radians(90), 3, "Y"))  # axle along X
                bmesh.ops.translate(bm, verts=res["verts"], vec=Vector((sx * W / 2, sy * L * 0.32, 0.33)))
        n_body = len(bm.faces)
        mark = ch.get("mark", "stripe")
        rear_y, z = L / 2 + 0.01, clear + H * 0.32
        if mark == "dots":  # four round lights
            for x in (-0.6, -0.35, 0.35, 0.6):
                res = bmesh.ops.create_cone(bm, cap_ends=True, segments=12, radius1=0.09, radius2=0.09, depth=0.04)
                bmesh.ops.rotate(bm, verts=res["verts"], cent=Vector((0, 0, 0)),
                                 matrix=Matrix.Rotation(math.radians(90), 3, "X"))  # faces +Y (rear)
                bmesh.ops.translate(bm, verts=res["verts"], vec=Vector((x * W / 1.8, rear_y, z)))
        else:  # one long stripe
            box(bm, (W * 0.8, 0.04, 0.12), (0, rear_y, z))
        bm.faces.ensure_lookup_table()
        for f in bm.faces[n_body:]:
            f.material_index = 1
        mats.append(material("BLK_mark_red", MARK_COLOR))
        h = clear + H * 0.87
    else:
        box(bm, (w, w * 0.6, h), (0, 0, h / 2))
        box(bm, (w * 0.3, w * 0.3, h * 0.08), (0, -w * 0.45, h * 0.9))  # nose: front = -Y at facing 0
    ob = mesh_object(f"CHAR_{ROLE_NAMES[role]}_{slug(ch.get('id', ch.get('label', role)))}", bm, coll, mats)
    # the point used for frame position and visibility: a person's head, a vehicle's body
    ch["_center_z"] = h * (0.6 if ch.get("body") == "car" else 0.9)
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


def build_camera(cam_plan, coll, frame_start, frame_end, name="CAM_Blocking"):
    """A camera on its own Bezier rail, aimed (Track To) at an Empty on a second rail.
    The default name keeps the single-camera mode; shot cameras are CAM_NN_<shot id>."""
    path = cam_plan.get("path") or [[0, -4, 1.6], [1, -3.5, 1.6]]
    target_path = cam_plan.get("target_path") or [[0, 0, 1.2]]
    if len(path) < 2:
        path = [path[0], path[0]]
    tag = name[len("CAM_"):] if name.startswith("CAM_") and name != "CAM_Blocking" else ""
    rail_name, tgt_name, tgt_rail = ((f"CAMRAIL_{tag}", f"CAMTGT_{tag}", f"CAMTGTRAIL_{tag}") if tag
                                     else ("CAM_Rail", "CAM_Target", "CAM_TargetRail"))
    cam = bpy.data.objects.new(name, bpy.data.cameras.new(name))
    coll.objects.link(cam)
    cam.data.lens = float(cam_plan.get("lens", 35))
    cam.data.sensor_width = float(cam_plan.get("sensor_width", 36))
    span = max((Vector(p) - Vector(path[0])).length for p in path)
    if span < 1e-3:
        # a locked-off camera: Follow Path on a zero-length rail throws the camera
        # elsewhere between the keys, so place it still instead
        cam.location = path[0]
    else:
        follow(cam, bezier_rail(rail_name, path, coll), cam_plan.get("rail_keys"), frame_start, frame_end)
    target = bpy.data.objects.new(tgt_name, None)
    target.empty_display_type, target.empty_display_size = "SPHERE", 0.2
    coll.objects.link(target)
    if len(target_path) > 1 and max((Vector(p) - Vector(target_path[0])).length for p in target_path) >= 1e-3:
        follow(target, bezier_rail(tgt_rail, target_path, coll), cam_plan.get("target_keys"), frame_start, frame_end)
    else:
        target.location = target_path[0]
    track = cam.constraints.new("TRACK_TO")
    track.target, track.track_axis, track.up_axis = target, "TRACK_NEGATIVE_Z", "UP_Y"
    return cam, target


def shot_frames(plan, fps):
    """Shots are contiguous camera cuts in ONE continuous world: shot k+1 starts on the
    frame after shot k ends. Each gets "start"/"end" frames (inclusive)."""
    out, start = [], 1
    for i, shot in enumerate(plan.get("shots") or [], 1):
        if "start" in shot and "end" in shot:
            s, e = int(shot["start"]), int(shot["end"])
        else:
            s = start
            e = s + max(1, round(float(shot.get("seconds", 2)) * fps)) - 1
        out.append({**shot, "index": i, "id": slug(shot.get("id", i)), "start": s, "end": e,
                    "seconds": round((e - s + 1) / fps, 3)})
        start = e + 1
    return out


def build_shot_cameras(shots, coll, sc):
    """One camera per shot (CAM_NN_<id>) bound to a timeline marker at the shot's first
    frame, so the render cuts between cameras exactly like an edit."""
    cams = []
    for m in list(sc.timeline_markers):
        sc.timeline_markers.remove(m)
    for shot in shots:
        name = f"CAM_{shot['index']:02d}_{shot['id']}"
        cam, target = build_camera(shot, coll, shot["start"], shot["end"], name=name)
        marker = sc.timeline_markers.new(f"S{shot['index']:02d}_{shot['id']}", frame=shot["start"])
        marker.camera = cam
        cams.append((shot, cam, target))
    return cams


VIDS_MAX_SECONDS = 10.0   # Google Vids Omni Edit: "Pilih segmen 10 detik untuk diedit" - a clip is 10 s
CAMERA_MAX_SECONDS = 15.0  # the camera changes in under 15 s so the film never drags


def shot_warnings(shots):
    """Every shot must cut to a new camera in under 15 s."""
    return [f"shot {s['index']:02d} ({s['id']}) holds one camera for {s['seconds']:.2f} s; "
            f"cut to a new camera before {CAMERA_MAX_SECONDS:.0f} s so it does not drag"
            for s in shots if s["seconds"] >= CAMERA_MAX_SECONDS]


def segments_from_shots(shots, fps, longest=VIDS_MAX_SECONDS):
    """One Google Vids Omni clip is up to 15 s (its length set to what the clip needs):
    group whole shots into segments up to `longest` seconds, cutting only on shot
    boundaries (a shot longer than that is split)."""
    out, cur = [], []
    for shot in shots:
        if cur and (shot["end"] - cur[0]["start"] + 1) / fps > longest:
            out.append(cur)
            cur = []
        cur.append(shot)
    if cur:
        out.append(cur)
    segs = []
    for group in out:
        s, e = group[0]["start"], group[-1]["end"]
        while (e - s + 1) / fps > longest:  # one very long shot
            cut = s + round(longest * fps) - 1
            segs.append({"start": s, "end": cut, "shots": [g["index"] for g in group]})
            s = cut + 1
        segs.append({"start": s, "end": e, "shots": [g["index"] for g in group]})
    return segs


def active_camera(sc, frame, default):
    best = None
    for m in sc.timeline_markers:
        if m.camera and m.frame <= frame and (best is None or m.frame > best.frame):
            best = m
    return best.camera if best else default


def visible(sc, dg, cam_e, point, own_name):
    """In frame AND not hidden behind other geometry: what the camera cannot see, the
    video model cannot see either. Back faces of the room are skipped (the render culls
    them, so a dollhouse camera outside a wall still sees in)."""
    v = world_to_camera_view(sc, cam_e, point)
    in_frame = bool(0 <= v.x <= 1 and 0 <= v.y <= 1 and v.z > 0)
    origin = cam_e.matrix_world.translation.copy()
    direction = point - origin
    dist = direction.length
    direction.normalize()
    blocker = None
    for _ in range(6):
        hit, loc, normal, _i, ob, _m = sc.ray_cast(dg, origin, direction, distance=dist)
        if not hit:
            break
        name = ob.original.name if ob else ""
        if name == own_name:
            break
        if name.startswith("ROOM_") and normal.dot(direction) > 0:  # culled back face
            step = (loc - origin).length + 1e-3
            origin, dist = origin + direction * step, dist - step
            continue
        blocker = name
        break
    return v, in_frame, blocker


def segment_frames(plan, fps):
    """Contiguous segments: segment k+1 starts on the frame segment k ends (the chain frame)."""
    out, start, warnings = [], 1, []
    for i, seg in enumerate(plan.get("segments", []), 1):
        if "start" in seg and "end" in seg:
            s, e = int(seg["start"]), int(seg["end"])
        else:
            s, e = start, start + round(float(seg.get("seconds", 6)) * fps)
        seconds = (e - s) / fps
        if seconds > VIDS_MAX_SECONDS:
            warnings.append(f"segment {i} is {seconds:.2f} s; a Google Vids Omni clip is at most {VIDS_MAX_SECONDS:.0f} s")
        out.append({"index": i, "id": seg.get("id", i), "start": s, "end": e, "seconds": round(seconds, 3)})
        start = e
    return out, warnings


def frame_state(sc, cam, target, chars, props=()):
    dg = bpy.context.evaluated_depsgraph_get()
    cam_e = cam.evaluated_get(dg)
    cam_loc = cam_e.matrix_world.translation
    track = next((c for c in cam.constraints if c.type == "TRACK_TO"), None)
    target = track.target if track and track.target else target
    state = {"camera": {"name": cam.name, "location": [round(v, 3) for v in cam_loc],
                        "target": [round(v, 3) for v in target.evaluated_get(dg).matrix_world.translation],
                        "lens": cam.data.lens},
             "characters": {}, "props": {}}
    for ch, ob in chars:
        e = ob.evaluated_get(dg)
        point = e.matrix_world @ Vector((0, 0, float(ch.get("_center_z", float(ch.get("height", 1.7)) * 0.9))))
        v, in_frame, blocker = visible(sc, dg, cam_e, point, ob.name)
        state["characters"][ch["id"]] = {
            "location": [round(c, 3) for c in e.matrix_world.translation],
            "facing_deg": round(math.degrees(e.matrix_world.to_euler().z) % 360, 1),
            "screen_x": round(v.x, 3), "screen_y": round(v.y, 3),
            "distance_m": round((point - cam_loc).length, 2),
            "in_frame": in_frame, "hidden_by": blocker if in_frame else None}
    for name, ob, height in props:
        e = ob.evaluated_get(dg)
        point = e.matrix_world @ Vector((0, 0, height / 2))
        v, in_frame, blocker = visible(sc, dg, cam_e, point, ob.name)
        state["props"][name] = {"screen_x": round(v.x, 3), "screen_y": round(v.y, 3),
                                "distance_m": round((point - cam_loc).length, 2),
                                "in_frame": in_frame, "hidden_by": blocker if in_frame else None}
    return state


def shot_report(sc, shots_cams, chars, props):
    """Samples every shot at its first, middle and last frame. A problem is any actor or
    important prop that is in the frame but hidden behind geometry, and anything the
    shot's "must_see" list names that is not visible."""
    report, problems = [], []
    for shot, cam, target in shots_cams:
        samples = {}
        for label, f in (("first", shot["start"]), ("mid", (shot["start"] + shot["end"]) // 2), ("last", shot["end"])):
            sc.frame_set(f)
            st = frame_state(sc, cam, target, chars, props)
            samples[label] = {"frame": f, **st}
            for kind in ("characters", "props"):
                for name, info in st[kind].items():
                    if info["in_frame"] and info["hidden_by"]:
                        problems.append(f"shot {shot['index']:02d} frame {f}: {name} is in frame but hidden by {info['hidden_by']}")
            for name in shot.get("must_see", []):
                info = st["characters"].get(name) or st["props"].get(slug(name))
                if not info or not info["in_frame"] or info["hidden_by"]:
                    problems.append(f"shot {shot['index']:02d} frame {f}: must_see '{name}' is not visible")
        report.append({k: shot[k] for k in ("index", "id", "start", "end", "seconds")}
                      | {"camera_name": cam.name, "camera": shot.get("camera_move", ""), "action": shot.get("action", ""),
                         "samples": samples})
    return report, problems


def set_output(sc, path):
    st = sc.render.image_settings
    if path.lower().endswith(".mp4"):
        st.media_type = "VIDEO"  # 5.0+: before file_format
        st.file_format = "FFMPEG"
        ff = sc.render.ffmpeg
        ff.format, ff.codec, ff.constant_rate_factor, ff.ffmpeg_preset = "MPEG4", "H264", "MEDIUM", "GOOD"
        se = sc.sequence_editor
        every = (se.strips_all if hasattr(se, "strips_all") else se.sequences_all) if se else []
        has_sound = any(s.type == "SOUND" for s in every)
        ff.audio_codec = "AAC" if has_sound else "NONE"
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
    shots = shot_frames(plan, fps)
    if shots and not plan.get("segments"):
        segments, warnings = [], shot_warnings(shots)
        for i, g in enumerate(segments_from_shots(shots, fps), 1):
            seconds = round((g["end"] - g["start"] + 1) / fps, 3)
            segments.append({"index": i, "id": i, "start": g["start"], "end": g["end"], "seconds": seconds,
                             "shots": g["shots"], "opens_on_cut": True})
    else:
        segments, warnings = segment_frames(plan, fps)
        total = (segments[-1]["end"] - segments[0]["start"]) / fps if segments else 0
        if total >= CAMERA_MAX_SECONDS:
            warnings.append(f"one camera runs {total:.2f} s; cut to a new camera before {CAMERA_MAX_SECONDS:.0f} s "
                            f"(use \"shots\" in the plan) so it does not drag")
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
    def own_prop(name):  # the object of THIS scene (other BLK_ scenes may hold PROP_x, PROP_x.001, ...)
        base = f"PROP_{slug(name)}"
        return next(o for o in room_coll.objects if o.name == base or (o.name.startswith(base + ".") and o.name[len(base) + 1:].isdigit()))
    props = [(slug(p.get("name", "prop")), own_prop(p.get("name", "prop")), float(p.get("size", [1, 1, 1])[2]))
             for p in plan["room"].get("props", []) if p.get("important")]
    shots_cams = []
    if shots:
        shots_cams = build_shot_cameras(shots, rig, sc)
        cam, target = shots_cams[0][1], shots_cams[0][2]
    else:
        cam, target = build_camera(plan.get("camera", {}), rig, sc.frame_start, sc.frame_end)
    sc.camera = cam
    music = plan.get("music") or {}
    if music.get("path") and os.path.exists(music["path"]):
        # watch the blocking with its music: the beat sets the cuts (sound only, the
        # sequencer is not used for the picture)
        sc.sequence_editor_create()
        se = sc.sequence_editor  # 5.0+: strips (an empty collection is falsy, so no `or`)
        strips = se.strips if hasattr(se, "strips") else se.sequences
        strips.new_sound("MUSIC", music["path"], channel=1, frame_start=int(music.get("start_frame", 1)))
        sc.render.use_sequencer = False
    win = getattr(bpy.context, "window", None)
    if win is not None:
        win.scene = sc  # show it in the viewport for checking

    timeline = {"scene": scene_slug, "fps": fps, "resolution": [sc.render.resolution_x, sc.render.resolution_y],
                "frame_end": sc.frame_end, "segments": [], "warnings": warnings,
                "mapping": [{"id": ch["id"], "label": ch.get("label", ch["id"]), "role": ch.get("role"),
                             "block": ROLE_NAMES[ch.get("role", "npc")], "object": ob.name} for ch, ob in chars]}
    for seg in segments:
        sc.frame_set(seg["start"])
        first = frame_state(sc, active_camera(sc, seg["start"], cam), target, chars, props)
        sc.frame_set(seg["end"])
        last = frame_state(sc, active_camera(sc, seg["end"], cam), target, chars, props)
        timeline["segments"].append({**seg, "first": first, "last": last})
    problems = []
    if shots_cams:
        timeline["shots"], problems = shot_report(sc, shots_cams, chars, props)
    else:  # one camera: check every segment at its first, middle and last frame
        for seg in timeline["segments"]:
            mid = (seg["start"] + seg["end"]) // 2
            sc.frame_set(mid)
            states = {seg["start"]: seg["first"], mid: frame_state(sc, cam, target, chars, props), seg["end"]: seg["last"]}
            for f, st in states.items():
                for kind in ("characters", "props"):
                    for name, info in st[kind].items():
                        if info["in_frame"] and info["hidden_by"]:
                            problems.append(f"segment {seg['index']:02d} frame {f}: {name} is in frame but hidden by {info['hidden_by']}")
                for cid, info in st["characters"].items():  # the subject leaving the frame mid-shot is a camera fault
                    if not info["in_frame"] and f == mid and seg["first"]["characters"][cid]["in_frame"] and seg["last"]["characters"][cid]["in_frame"]:
                        problems.append(f"segment {seg['index']:02d} frame {f}: {cid} leaves the frame mid-shot (camera jump?)")
    timeline["visibility_problems"] = problems
    sc.frame_set(1)

    result = {"ok": True, "scene": sc.name, "temp_dir": temp_dir, "segments": segments, "warnings": warnings,
              "visibility_problems": problems, "renders": []}
    segment_only = globals().get("SEGMENTS_ONLY")
    stills_only = globals().get("STILLS_ONLY", False)
    if segments and (stills_only or segment_only):
        os.makedirs(temp_dir, exist_ok=True)
        res_pct, fps = sc.render.resolution_percentage, sc.render.fps
        if stills_only:
            sc.render.resolution_percentage = int(globals().get("STILL_RES", 50))
            sc.frame_set((shots_cams[0][0]["start"] + shots_cams[0][0]["end"]) // 2 if shots_cams else 1)
            result["renders"].append(render(sc, os.path.join(temp_dir, f"layout_temp_{scene_slug}.png"), False))
            for shot, _cam, _t in shots_cams:  # one still per shot to check every cut without freezing
                sc.frame_set((shot["start"] + shot["end"]) // 2)
                result["renders"].append(render(sc, os.path.join(temp_dir, f"shot_still_{scene_slug}_{shot['index']:02d}.png"), False))
        if segment_only:
            sc.render.resolution_percentage = int(globals().get("CHUNK_RES", 40))
            # Skip frames, never stretch them: lowering fps over the same frame
            # range turns the clip into slow motion, and Vids then reads a
            # reference that runs at half speed (a 10 s segment became 20 s).
            chunk_fps = int(globals().get("CHUNK_FPS", 12))
            step = max(1, round(fps / chunk_fps))
            sc.render.fps = int(round(fps / step))
            sc.frame_step = step
            for seg in segments:
                if seg["index"] not in segment_only:
                    continue
                sc.frame_start, sc.frame_end = seg["start"], seg["end"]
                name = f"blocking_chunk_{scene_slug}_seg{seg['index']:02d}.mp4"
                result["renders"].append(render(sc, os.path.join(temp_dir, name), True))
            sc.frame_step = 1
        sc.render.resolution_percentage, sc.render.fps = res_pct, fps
        sc.frame_start, sc.frame_end = 1, timeline["frame_end"]
        bad = [r["path"] for r in result["renders"] if not r["bytes"]]
        if bad:
            result["ok"] = False
            result["error"] = f"empty or missing render: {bad}"
    elif globals().get("RENDER", True) and segments:
        os.makedirs(temp_dir, exist_ok=True)
        result["renders"].append(render(sc, os.path.join(temp_dir, f"layout_temp_{scene_slug}.png"), False))
        for shot, _cam, _t in shots_cams:  # one still per shot (middle frame) to check every cut
            sc.frame_set((shot["start"] + shot["end"]) // 2)
            result["renders"].append(render(sc, os.path.join(temp_dir, f"shot_still_{scene_slug}_{shot['index']:02d}.png"), False))
        if shots_cams:  # the whole cut, with music when there is some: watch it before any generation
            sc.frame_start, sc.frame_end = 1, timeline["frame_end"]
            result["renders"].append(render(sc, os.path.join(temp_dir, f"blocking_full_{scene_slug}.mp4"), True))
        # One mp4 per segment is optional: it is 20+ extra ffmpeg encodes per scene
        # and the blocking full cut already shows the same frames in order.
        if globals().get("RENDER_CHUNKS", False):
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
