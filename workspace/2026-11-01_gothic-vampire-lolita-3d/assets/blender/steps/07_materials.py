"""Phase 7: High-Definition 3D Contour Anime Shaders (Skin, Face, Hair, Gothic Cloth, Lace, Leather)
& Inverted-Hull Anime Outlines.
Uses Geometry Normal + LayerWeight Facing + ShaderToRGB multi-band cel+soft shading so every 3D curve
(sculpted breasts, cleavage, underbust, collarbones, navel, hips, glutes, thighs, knees, 3D nose bridge/tip,
sculpted lips, eye sockets, and clothing folds/pleats) renders with vivid 3D depth in BOTH Material Preview
and Eevee Render mode!
"""
import bpy, math

REPO = r"d:/Data Dari C/1.projek/claude projek/mr-mak-workspace - update"
CARD = f"{REPO}/workspace/2026-11-01_gothic-vampire-lolita-3d"
exec(open(f"{REPO}/.agents/skills/blender-mcp-character/scripts/charkit.py").read())

def contour_toon_material(name, base, shadow, deep_shadow=None, highlight=None, pattern=None,
                          steps=(0.32, 0.56, 0.86), soft_band=True, emission=1.0, softness=None):
    """Multi-band 3D Contour Anime Shader that combines World Normal dot KeyLight + View Facing + ShaderToRGB.
    Guarantees clear 3D form & crease shading in both Material Preview and Rendered modes."""
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    N = Nodes(mat)
    col = pattern(N) if pattern else None
    if col is None:
        col = N.new("ShaderNodeRGB").outputs[0]
        col.default_value = (*base, 1.0)

    hook = N.new("NodeReroute")
    hook.name = hook.label = "BaseColor"
    N.nt.links.new(col, hook.inputs[0])
    col = hook.outputs[0]

    # 1. Compute 3D Surface Normal dot KeyLight L = normalize((0.28, -0.78, 0.56))
    geo = N.new("ShaderNodeNewGeometry")
    sep_n = N.new("ShaderNodeSeparateXYZ")
    N.set(sep_n.inputs[0], geo.outputs["Normal"])
    nx, ny, nz = sep_n.outputs[0], sep_n.outputs[1], sep_n.outputs[2]

    t_x = N.math("MULTIPLY", nx, 0.28)
    t_y = N.math("MULTIPLY", ny, -0.78)
    t_z = N.math("MULTIPLY", nz, 0.56)
    ndotl = N.math("ADD", N.math("ADD", t_x, t_y), t_z)
    # Map ndotl from [-0.6, 0.95] to [0, 1]
    nl_01 = N.new("ShaderNodeMapRange", _clamp=True)
    N.set(nl_01.inputs["Value"], ndotl)
    nl_01.inputs["From Min"].default_value = -0.55
    nl_01.inputs["From Max"].default_value = 0.95

    # 2. View-space silhouette/crease contour via Layer Weight (Facing)
    lw = N.new("ShaderNodeLayerWeight", Blend=0.35)
    facing = N.math("SUBTRACT", 1.0, lw.outputs["Facing"], clamp=True)

    # 3. Real scene light contribution via Diffuse BSDF -> ShaderToRGB
    diff = N.new("ShaderNodeBsdfDiffuse")
    s2r = N.new("ShaderNodeShaderToRGB")
    N.nt.links.new(diff.outputs[0], s2r.inputs[0])
    bw = N.new("ShaderNodeRGBToBW")
    N.nt.links.new(s2r.outputs[0], bw.inputs[0])

    # Blend 55% Normal-KeyLight + 25% View-Facing + 20% Scene Diffuse so 3D contours NEVER wash out!
    s_norm = N.math("MULTIPLY", nl_01.outputs[0], 0.55)
    s_face = N.math("MULTIPLY", facing, 0.25)
    s_diff = N.math("MULTIPLY", bw.outputs[0], 0.20)
    shade_val = N.math("ADD", N.math("ADD", s_norm, s_face), s_diff, clamp=True)

    # 4. Multi-stop ColorRamp (Deep Shadow -> Mid Shadow -> Lit Base -> Specular Highlight)
    d_sh = deep_shadow or tuple(max(0.0, c * 0.82) for c in shadow)
    hi_c = highlight or tuple(min(1.0, c * 1.06 + 0.04) for c in base)

    col_deep = N.mix(1.0, col, (*d_sh, 1.0), "MULTIPLY")
    col_mid  = N.mix(1.0, col, (*shadow, 1.0), "MULTIPLY")
    col_hi   = N.mix(0.35, col, (*hi_c, 1.0), "SCREEN")

    # Smooth anime cel transitions using MapRange steps (wide soft gradient for skin, crisp cel steps for cloth)
    sm, sl, sh = softness or ((0.22, 0.26, 0.14) if soft_band else (0.03, 0.04, 0.03))
    w_mid = N.inside(N.math("SUBTRACT", 1.0, shade_val), edge=1.0 - steps[0], soft=sm)
    w_lit = N.inside(N.math("SUBTRACT", 1.0, shade_val), edge=1.0 - steps[1], soft=sl)
    w_hi  = N.inside(N.math("SUBTRACT", 1.0, shade_val), edge=1.0 - steps[2], soft=sh)

    lit1 = N.mix(w_mid, col_deep, col_mid)
    lit2 = N.mix(w_lit, lit1, col)
    lit3 = N.mix(w_hi,  lit2, col_hi)

    gam = N.new("ShaderNodeGamma", Gamma=2.2)
    N.set(gam.inputs["Color"], lit3)
    em = N.new("ShaderNodeEmission", Strength=emission)
    N.set(em.inputs["Color"], gam.outputs[0])
    out = N.new("ShaderNodeOutputMaterial")
    N.nt.links.new(em.outputs[0], out.inputs["Surface"])
    mat.diffuse_color = (*base, 1.0)
    return mat

# 1. Sculpted Body Skin Material (Mat_Skin) with anatomical blush & contour accents
def body_skin_pattern(N):
    x, y, z = N.coords("Object")
    base_col   = (0.992, 0.902, 0.886, 1.0)
    blush_col  = (0.965, 0.715, 0.735, 1.0)
    ax = N.math("ABSOLUTE", x)
    front_only = N.math("LESS_THAN", y, 0.005)

    # Knee blush (z = 0.500 m, x = ±0.079 m)
    d_knee = N.ellipse(ax, z, 0.079, 0.500, 0.032, 0.042)
    m_knee = N.math("MULTIPLY", N.inside(d_knee, edge=1.0, soft=0.50), front_only)

    # Breast apex / cleavage soft rose blush (z = 1.100 m, x = ±0.042 m)
    d_bust = N.ellipse(ax, z, 0.042, 1.100, 0.040, 0.038)
    m_bust = N.math("MULTIPLY", N.inside(d_bust, edge=1.0, soft=0.55), front_only)

    # Collarbone & shoulder warmth (z = 1.190 m, x = ±0.065 m)
    d_clav = N.ellipse(ax, z, 0.065, 1.190, 0.050, 0.016)
    m_clav = N.math("MULTIPLY", N.inside(d_clav, edge=1.0, soft=0.50), front_only)

    # Creases (cleavage, underbust, navel) are no longer painted: the v2 SDF body has them in its
    # geometry, and painted ones at fixed heights showed as dark drips on the new bust.
    blush_tot = N.math("MAXIMUM", N.math("MULTIPLY", m_knee, 0.55),
                       N.math("MAXIMUM", N.math("MULTIPLY", m_bust, 0.25),
                              N.math("MULTIPLY", m_clav, 0.32)))
    return N.mix(blush_tot, base_col, blush_col)

mat_body_skin = contour_toon_material(
    "Mat_Skin",
    base=(0.992, 0.902, 0.886),
    shadow=(0.90, 0.74, 0.75),
    deep_shadow=(0.80, 0.61, 0.64),
    highlight=(1.00, 0.96, 0.95),
    pattern=body_skin_pattern,
    steps=(0.25, 0.50, 1.5),       # no highlight band; its edge drew a bib shape on the chest
    softness=(0.55, 0.65, 0.10),   # wide gradients: hard bands drew drip shapes on the curved v2 bust
)
body_ob = bpy.data.objects.get("Body_Base")
if body_ob:
    set_material(body_ob, mat_body_skin)
for side in ("L", "R"):
    ear_ob = bpy.data.objects.get(f"Ear_{side}")
    if ear_ob:
        set_material(ear_ob, mat_body_skin)

# 2. Sculpted Face Skin Material (Mat_Face_Skin) with 3D Nose, Lip, Socket & Cheek Contouring
def face_skin_pattern(N):
    x, y, z = N.coords("Object")
    base_col  = (0.992, 0.902, 0.886, 1.0)
    blush_col = (0.980, 0.650, 0.670, 1.0)
    lip_col   = (0.955, 0.690, 0.715, 1.0)
    shad_col  = (0.905, 0.700, 0.720, 1.0)
    ax = N.math("ABSOLUTE", x)
    front_only = N.math("LESS_THAN", y, -0.025)

    # Cheek blush
    d_chk = N.ellipse(ax, z, 0.046, 1.334, 0.025, 0.014)
    m_chk = N.inside(d_chk, edge=1.0, soft=0.48)
    # Nose tip blush
    d_nos = N.ellipse(ax, z, 0.000, 1.333, 0.007, 0.006)
    m_nos = N.math("MULTIPLY", N.inside(d_nos, edge=1.0, soft=0.45), 0.50)
    # Upper & lower lip natural rose tint
    d_lip = N.ellipse(ax, z, 0.000, 1.310, 0.013, 0.0065)
    m_lip = N.math("MULTIPLY", N.inside(d_lip, edge=1.0, soft=0.45), 0.62)
    # Soft shadow under the nose tip (the v2 head has its own lips and chin, so no painted chin groove)
    d_unos = N.ellipse(ax, z, 0.000, 1.3315, 0.006, 0.0025)
    m_sh   = N.math("MULTIPLY", N.inside(d_unos, edge=1.0, soft=0.40), 0.30)

    fac_blush = N.math("MULTIPLY", N.math("MAXIMUM", m_chk, m_nos, clamp=True), front_only)
    col1 = N.mix(N.math("MULTIPLY", fac_blush, 0.48), base_col, blush_col)
    col2 = N.mix(N.math("MULTIPLY", m_lip, front_only), col1, lip_col)
    return N.mix(N.math("MULTIPLY", m_sh, front_only), col2, shad_col)

mat_face_skin = contour_toon_material(
    "Mat_Face_Skin",
    base=(0.992, 0.902, 0.886),
    shadow=(0.91, 0.75, 0.76),
    deep_shadow=(0.82, 0.64, 0.66),
    highlight=(1.00, 0.96, 0.95),
    pattern=face_skin_pattern,
    steps=(0.25, 0.50, 1.5),
    softness=(0.55, 0.65, 0.10),
)
head_ob = bpy.data.objects.get("Head_Base")
if head_ob:
    set_material(head_ob, mat_face_skin)

# 3. Gothic Black Cloth Material (Mat_Cloth_GothicBlack) with 3D Fold & Pleat Highlights
def gothic_cloth_pattern(N):
    u, v = N.uv()
    base_c = (0.14, 0.12, 0.16, 1.0)
    # Subtle woven silk micro-sheen along UV v
    w = N.math("MULTIPLY", N.math("SINE", N.math("MULTIPLY", u, 64.0 * math.pi)), 0.5)
    w = N.math("ADD", w, 0.5, clamp=True)
    return N.mix(N.math("MULTIPLY", w, 0.08), base_c, (0.19, 0.16, 0.22, 1.0))

mat_black_cloth = contour_toon_material(
    "Mat_Cloth_GothicBlack",
    base=(0.15, 0.13, 0.18),
    shadow=(0.08, 0.07, 0.10),
    deep_shadow=(0.04, 0.03, 0.06),
    highlight=(0.28, 0.25, 0.33),
    pattern=gothic_cloth_pattern,
    steps=(0.35, 0.58, 0.84),
    soft_band=False,
)

# 4. White Lace & Pintuck Material (Mat_Cloth_WhiteLace) with Scalloped Eyelet Lace Detail
def white_lace_pattern(N):
    u, v = N.uv()
    white_c = (0.97, 0.95, 0.99, 1.0)
    pin_c   = (0.83, 0.79, 0.88, 1.0)
    # Fine vertical pintuck grooves
    p_line = N.stripes(u, count=32.0, width=0.18)
    # Delicate lace border pattern near outer edge (v > 0.75)
    in_border = N.inside(N.math("SUBTRACT", 1.0, v), edge=0.28, soft=0.08)
    lace_dots = N.stripes(u, count=48.0, width=0.45)
    fac = N.math("MAXIMUM", N.math("MULTIPLY", p_line, 0.45),
                 N.math("MULTIPLY", N.math("MULTIPLY", in_border, lace_dots), 0.55))
    return N.mix(fac, white_c, pin_c)

mat_white_lace = contour_toon_material(
    "Mat_Cloth_WhiteLace",
    base=(0.97, 0.95, 0.99),
    shadow=(0.80, 0.76, 0.86),
    deep_shadow=(0.68, 0.64, 0.75),
    highlight=(1.00, 0.99, 1.00),
    pattern=white_lace_pattern,
    steps=(0.34, 0.56, 0.86),
    soft_band=True,
)

# 5. Crimson Cloth & Ribbon Material with Rich Velvet Shading
mat_red_cloth = contour_toon_material(
    "Mat_Cloth_Crimson",
    base=(0.86, 0.06, 0.16),
    shadow=(0.56, 0.03, 0.09),
    deep_shadow=(0.36, 0.01, 0.05),
    highlight=(0.98, 0.24, 0.34),
    steps=(0.34, 0.56, 0.85),
    soft_band=False,
)
mat_red_rib = contour_toon_material(
    "Mat_Acc_CrimsonRibbon",
    base=(0.88, 0.06, 0.16),
    shadow=(0.56, 0.03, 0.09),
    deep_shadow=(0.36, 0.01, 0.05),
    highlight=(0.98, 0.26, 0.36),
    steps=(0.34, 0.56, 0.85),
    soft_band=False,
)

# 6. Boot Leather Material with Glossy Toe-Box & Ankle Highlights
def boot_leather_pattern(N):
    x, y, z = N.coords("Object")
    base_col = (0.14, 0.12, 0.16, 1.0)
    spec_col = (0.50, 0.47, 0.55, 1.0)
    ax = N.math("ABSOLUTE", x)
    d_toe = N.ellipse(ax, z, 0.096, 0.090, 0.028, 0.014)
    is_toe = N.inside(d_toe, edge=1.0, soft=0.35)
    in_front = N.math("LESS_THAN", y, -0.105)
    fac = N.math("MULTIPLY", N.math("MULTIPLY", is_toe, in_front), 0.68)
    return N.mix(fac, base_col, spec_col)

mat_boot_lth = contour_toon_material(
    "Mat_Boot_Leather",
    base=(0.14, 0.12, 0.16),
    shadow=(0.06, 0.05, 0.08),
    deep_shadow=(0.03, 0.02, 0.04),
    highlight=(0.34, 0.31, 0.40),
    pattern=boot_leather_pattern,
    steps=(0.36, 0.58, 0.82),
    soft_band=False,
)
for side in ("L", "R"):
    for bpart in (f"Boot_Upper_{side}", f"Boot_Tongue_{side}"):
        ob = bpy.data.objects.get(bpart)
        if ob:
            set_material(ob, mat_boot_lth)

# 7. Black Front Skirt Strap with Silver Eyelets along its length
def eyelet_strap_pattern(N):
    u, v = N.uv()
    base_col = (0.12, 0.10, 0.14, 1.0)
    silv_col = (0.88, 0.90, 0.94, 1.0)
    vf = N.math("FRACT", N.math("MULTIPLY", v, 7.0))
    d = N.ellipse(u, vf, 0.25, 0.50, 0.12, 0.22)
    ring_out = N.inside(d, edge=1.0, soft=0.15)
    ring_in  = N.inside(d, edge=0.55, soft=0.15)
    eyelet = N.math("SUBTRACT", ring_out, ring_in, clamp=True)
    in_band = N.math("MULTIPLY", N.math("GREATER_THAN", v, 0.22), N.math("LESS_THAN", v, 0.78))
    return N.mix(N.math("MULTIPLY", eyelet, in_band), base_col, silv_col)

mat_eyelet_strap = contour_toon_material(
    "Mat_Strap_Eyelet",
    base=(0.12, 0.10, 0.14),
    shadow=(0.05, 0.04, 0.07),
    pattern=eyelet_strap_pattern,
    steps=(0.36, 0.58, 0.84),
)
fl_strap = bpy.data.objects.get("Strap_Skirt_Black_Front_L")
if fl_strap:
    set_material(fl_strap, mat_eyelet_strap)

# 8. Add Inverted-Hull Anime Outlines (skipping facial decals and tiny studs)
skip_prefixes = ("Eye_", "Lash_", "Brow_", "Mouth_", "Nose_", "Choker_Studs")
outlined_count = 0
for cname in ("BODY", "HEAD", "HAIR", "CLOTHES", "ACCESSORIES"):
    coll = bpy.data.collections.get(cname)
    if not coll:
        continue
    for ob in coll.objects:
        if ob.type != "MESH" or ob.name.startswith(skip_prefixes):
            continue
        thick = 0.0011 if cname in ("HEAD", "ACCESSORIES") else 0.0014
        add_outline(ob, thickness=thick)
        if cname == "HAIR" and hasattr(ob, "visible_shadow"):
            ob.visible_shadow = False
        outlined_count += 1

bpy.ops.wm.save_as_mainfile(filepath=f"{CARD}/assets/blender/gothic_vampire_lolita.blend")
result = {
    "status": "Phase 7 3D Contour Materials & Outlines complete",
    "outlined_objects": outlined_count
}
