"""Stage 3 - save the LAST frame of an accepted segment video as the next segment's start frame.

Run it in the Blender the user has open, through the Blender MCP (execute_blender_code):

    p = r"<repo>/.agents/skills/blender-flow-vids-director/scripts/chain_frame.py"
    g = {"__name__": "__main__", "__file__": p,
         "VIDEO_PATH": r"<root>/productions/<scene>/segments/<scene>_seg01.mp4",
         "OUT_PATH": r"<root>/temp_disposable/<scene>/chain_frame_<scene>_seg01.png"}
    exec(compile(open(p, encoding="utf-8").read(), p, "exec"), g)
    result = g["RESULT"]

No ffmpeg is needed: a temporary scene puts the video on the Video Sequencer,
renders its last frame to PNG at the video's own size, and is removed again.
"""
import json
import os

import bpy


def run(video, out, at_seconds=None):
    video = os.path.abspath(video)
    if not os.path.exists(video):
        raise FileNotFoundError(video)
    clip = bpy.data.movieclips.load(video)
    width, height, frames, fps = clip.size[0], clip.size[1], clip.frame_duration, clip.fps or 24
    bpy.data.movieclips.remove(clip)
    sc = bpy.data.scenes.new("CHAIN_tmp")
    try:
        sc.render.resolution_x, sc.render.resolution_y = width, height
        sc.render.resolution_percentage = 100
        sc.render.fps = int(round(fps))
        sc.render.use_sequencer, sc.render.use_compositing = True, False
        sc.view_settings.view_transform = "Standard"  # pass the footage through ungraded
        sc.view_settings.look = "None"
        sed = sc.sequence_editor_create()
        strip = sed.strips.new_movie("seg", video, 1, 1)
        last = strip.right_handle - 1  # 5.x name of the old frame_final_end
        # A Vids take is 10 s even when the segment is shorter, so the chain frame
        # is the frame at the segment's own end, not the clip's end.
        if at_seconds:
            last = min(last, 1 + int(round(float(at_seconds) * fps)) - 1)
        sc.frame_start = sc.frame_end = sc.frame_current = last
        st = sc.render.image_settings
        st.media_type, st.file_format, st.color_mode = "IMAGE", "PNG", "RGB"
        os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
        sc.render.filepath = os.path.abspath(out)
        sc.render.use_file_extension = False
        with bpy.context.temp_override(scene=sc):
            bpy.ops.render.render(write_still=True, scene=sc.name)
    finally:
        bpy.data.scenes.remove(sc)
    size = os.path.getsize(out) if os.path.exists(out) else 0
    return {"ok": size > 0, "video": video, "frames": frames, "last_frame": last, "size": [width, height],
            "out": os.path.abspath(out), "bytes": size}


if __name__ == "__main__":
    RESULT = run(globals().get("VIDEO_PATH") or os.environ["CHAIN_VIDEO"],
                 globals().get("OUT_PATH") or os.environ["CHAIN_OUT"],
                 globals().get("AT_SECONDS"))
    print(json.dumps(RESULT, indent=2))
