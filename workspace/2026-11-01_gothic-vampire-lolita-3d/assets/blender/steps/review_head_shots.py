"""Face/head review renders (Eevee): bald head (hair, clothes, accessories hidden) and with hair.
Set TAG before exec."""
import bpy, os

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())
OUT = f"{CARD}/assets/blender/renders/bodyfix"
TAG = globals().get("TAG", "head")
HIDE = ("HAIR", "CLOTHES", "ACCESSORIES", "ASSEMBLED")

def hide_colls(names, hide):
    changed = []
    for n in names:
        c = bpy.data.collections.get(n)
        if c and c.hide_render != hide:
            changed.append((c, c.hide_render))
            c.hide_render = hide
    return changed

changed = hide_colls(HIDE, True)
try:
    for d, n, tgt, dist in [((0, -1, 0.05), "front", (0, 0, 1.38), 0.55), ((-0.75, -1, 0.1), "3q", (0, 0, 1.38), 0.55),
                            ((1, -0.05, 0.05), "side", (0, 0, 1.38), 0.6), ((-0.4, -1, 0.0), "eyes", (0.02, -0.06, 1.35), 0.22),
                            ((0.2, -1, -0.15), "mouth", (0, -0.06, 1.315), 0.18), ((0, -1, 0.05), "bust", (0, 0, 1.25), 1.0),
                            ((0.6, -1, 0.3), "feet", (0.0, -0.02, 0.10), 0.6)]:
        shot(f"{OUT}/{TAG}_{n}.png", tgt, direction=d, distance=dist, lens=50, size=(800, 800), engine="BLENDER_EEVEE")
finally:
    for c, h in changed:
        c.hide_render = h
hide_colls(("CLOTHES", "ACCESSORIES", "ASSEMBLED"), True)
try:
    shot(f"{OUT}/{TAG}_hair_front.png", (0, 0, 1.36), direction=(0, -1, 0.05), distance=0.75, lens=50, size=(800, 800), engine="BLENDER_EEVEE")
    shot(f"{OUT}/{TAG}_hair_3q.png", (0, 0, 1.36), direction=(-0.8, -1, 0.15), distance=0.75, lens=50, size=(800, 800), engine="BLENDER_EEVEE")
finally:
    for n in ("CLOTHES", "ACCESSORIES"):
        bpy.data.collections[n].hide_render = False
result = {"tag": TAG}
