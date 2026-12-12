# Render one part alone from the front, right and back, next to its concept sheet.
PARTS = {
    "blouse": ("witch-blouse-3views.png", ["Blouse_"], "Bow_Strap_", (0, 1.11), .95),
    "skirt": ("witch-skirt-3views.png", ["Skirt_"], None, (0, .69), .86),
    "boots": ("witch-boots-3views.png", ["Boot_"], None, (0, .11), .36),
    "hat": ("witch-hat-3views.png", ["Hat_"], None, (0, 1.57), .72),
    "accessories": ("witch-accessories-3views.png", ["Hat_Chain", "Hat_Charm", "Hair_Clasp", "Bow_Strap_"], None, (0, 1.40), .75),
}


def part_views(part, res=(380, 460)):
    sheet, prefixes, extra, (cx, zc), ortho = PARTS[part]
    pre = list(prefixes) + ([extra] if extra else [])
    names = [o.name for o in bpy.data.objects if any(o.name.startswith(p) for p in pre)]
    saved = isolate(names)
    sc = bpy.context.scene
    sc.render.resolution_x, sc.render.resolution_y = res
    cams = setup_review(ortho=ortho, zc=zc)
    paths = []
    for v in ("front", "right", "back"):
        p = REVIEW + f"\{part}_{v}.png"
        render_view(cams[v], p, "BLENDER_EEVEE")
        paths.append(p)
    restore(saved)
    side_by_side(paths, REVIEW + f"\{part}_3views.png")
    return REVIEW + f"\{part}_3views.png"


PANELS = {
    "blouse": ((30, 575), (590, 815), (820, 1360)),
    "skirt": ((20, 510), (520, 880), (885, 1350)),
    "boots": ((100, 450), (515, 885), (950, 1300)),
    "hat": ((30, 470), (470, 890), (920, 1345)),
}


def _bbox(m):
    ys, xs = np.where(m)
    return ys.min(), ys.max() + 1, xs.min(), xs.max() + 1


def sil_scores(part):
    """IoU of the part against its concept sheet, each view scaled to the same
    bounding box, so it scores shape and not placement or size."""
    sheet, prefixes, extra, (cx, zc), ortho = PARTS[part]
    a = _pixels(ROOT + "/visuals/parts/" + sheet)
    bg = np.median(a[:40, :40, :3].reshape(-1, 3), axis=0)
    concept = np.abs(a[:, :, :3] - bg).max(axis=2) > .06
    pre = list(prefixes) + ([extra] if extra else [])
    names = [o.name for o in bpy.data.objects if any(o.name.startswith(p) for p in pre)]
    saved = isolate(names)
    sc = bpy.context.scene
    sc.render.resolution_x, sc.render.resolution_y = 500, 600
    cams = setup_review(ortho=ortho, zc=zc)
    out = {}
    for (x0, x1), v in zip(PANELS[part], ("front", "right", "back")):
        p = REVIEW + "\sil_" + part + "_" + v + ".png"
        render_view(cams[v], p, "BLENDER_WORKBENCH", transparent=True)
        m = _pixels(p)[:, :, 3] > .5
        c = np.zeros_like(concept)
        c[:, x0:x1] = concept[:, x0:x1]
        y0, y1, a0, a1 = _bbox(c)
        cc = c[y0:y1, a0:a1]
        my0, my1, mx0, mx1 = _bbox(m)
        mm = m[my0:my1, mx0:mx1]
        iy = (np.arange(cc.shape[0]) * mm.shape[0] / cc.shape[0]).astype(int)
        ix = (np.arange(cc.shape[1]) * mm.shape[1] / cc.shape[1]).astype(int)
        rs = mm[iy][:, ix]
        out[v] = round(float((rs & cc).sum() / (rs | cc).sum()), 3)
    restore(saved)
    return out
