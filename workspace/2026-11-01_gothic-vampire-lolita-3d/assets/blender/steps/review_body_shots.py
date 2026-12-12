"""Review renders of the bare base body (Workbench, light clay) from 4 angles plus close-ups.
Set BODY_NAME and TAG before exec. Hides everything except the body, head and ears."""
import bpy, os

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())
OUT = f"{CARD}/assets/blender/renders/bodyfix"
os.makedirs(OUT, exist_ok=True)
BODY_NAME = globals().get("BODY_NAME", "Body_Base")
TAG = globals().get("TAG", "after")
CLOSEUPS = globals().get("CLOSEUPS", True)

keep = {BODY_NAME, "Head_Base", "Ear_L", "Ear_R"}
sc = bpy.context.scene
disp = sc.display.shading
old_disp = (disp.light, disp.color_type, tuple(disp.single_color), disp.show_cavity)
disp.light, disp.color_type, disp.single_color = "STUDIO", "SINGLE", (0.86, 0.72, 0.68)
toggled = []
for o in sc.objects:
    want_hidden = o.name not in keep
    if o.hide_render != want_hidden:
        toggled.append((o.name, o.hide_render))
        o.hide_render = want_hidden
mods_off = []
for n in keep:
    o = bpy.data.objects.get(n)
    if o:
        for m in o.modifiers:
            if m.type == "SOLIDIFY" and m.show_render:
                m.show_render = False
                mods_off.append((n, m.name))
try:
    views = [((0, -1, 0.05), "front", (0, 0, 0.72), 3.0), ((1, 0, 0.05), "side", (0, 0, 0.72), 3.0),
             ((-0.8, -1, 0.25), "3q", (0, 0, 0.72), 3.0), ((0.6, 1, 0.2), "back3q", (0, 0, 0.72), 3.0)]
    if CLOSEUPS:
        views += [((-0.7, -1, 0.25), "torso3q", (0.0, 0, 1.08), 1.0), ((1, -0.15, 0.1), "torsoside", (0.0, 0, 1.0), 1.1),
                  ((0.5, 1, 0.15), "hipsback", (0, 0, 0.85), 1.0), ((0, -1, 0.1), "shouldersfront", (0, 0, 1.17), 0.9),
                  ((0.2, -0.3, 1), "handtop", (0.70, 0, 1.13), 0.35), ((-0.6, 1, 0.2), "back", (0, 0, 1.02), 1.0),
                  ((1, -0.8, 0.3), "foot", (0.097, -0.03, 0.12), 0.45), ((0.5, -1, 0.1), "neck", (0, 0, 1.24), 0.55)]
    for d, n, tgt, dist in views:
        shot(f"{OUT}/{TAG}_{n}.png", tgt, direction=d, distance=dist, lens=50,
             size=(700, 900) if dist > 2 else (800, 800))
finally:
    for n, h in toggled:
        bpy.data.objects[n].hide_render = h
    for n, mn in mods_off:
        bpy.data.objects[n].modifiers[mn].show_render = True
    disp.light, disp.color_type, disp.single_color, disp.show_cavity = old_disp
result = {"out": OUT, "tag": TAG}
