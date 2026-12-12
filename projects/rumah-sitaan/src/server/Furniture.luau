-- Furniture and props, built from parts. Every builder takes the floor CFrame of the
-- piece (its front faces -Z) and returns a Model.
--   LootSpot attachments (attribute Classes = "Rongsok,Antik") mark where loot may lie.
--   Hide spots carry the "Interact" tag (Kind = "Hide") with attachments HidePoint (where
--   the body is held), CamPoint (the hidden player's view) and ExitPoint.

local CollectionService = game:GetService("CollectionService")

local Furniture = {}

local V = Vector3.new
local C = Color3.fromRGB
local CF = CFrame.new

local TEAK = C(112, 70, 38)
local DARK = C(72, 44, 26)
local WOODL = C(150, 104, 62)
local CREAM = C(232, 224, 200)
local LACE = C(238, 232, 214)
local METAL = C(90, 92, 96)
local RATTAN = C(176, 132, 74)

local function part(model: Model, base: CFrame, name: string, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material?, extra: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = base * CF(pos)
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for k, v in extra do
			(p :: any)[k] = v
		end
	end
	p.Parent = model
	return p
end

local function newModel(name: string, cf: CFrame): Model
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = cf
	return m
end

local function spot(host: BasePart, worldPos: Vector3, classes: string, name: string?)
	local a = Instance.new("Attachment")
	a.Name = name or "LootSpot"
	a.Parent = host
	a.WorldPosition = worldPos
	a:SetAttribute("Classes", classes)
	return a
end

local function point(host: BasePart, name: string, world: CFrame)
	local a = Instance.new("Attachment")
	a.Name = name
	a.Parent = host
	a.WorldCFrame = world
	return a
end

local function interact(inst: Instance, kind: string, label: string)
	inst:SetAttribute("Kind", kind)
	inst:SetAttribute("Label", label)
	CollectionService:AddTag(inst, "Interact")
end
Furniture.interact = interact

-------------------------------------------------------------------------------------------
-- Hide spots
-------------------------------------------------------------------------------------------

-- Wardrobe, 3.6 wide, 7 tall, 2.4 deep. The doors leave a slit to peek through.
function Furniture.Lemari(cf: CFrame, opts: any?): Model
	local m = newModel("Lemari", cf)
	local o = opts or {}
	local color = o.color or TEAK
	local wood = Enum.Material.Wood
	part(m, cf, "Back", V(3.6, 7, 0.2), V(0, 3.5, 1.1), DARK, wood)
	part(m, cf, "SideL", V(0.2, 7, 2.4), V(-1.7, 3.5, 0), color, wood)
	part(m, cf, "SideR", V(0.2, 7, 2.4), V(1.7, 3.5, 0), color, wood)
	local top = part(m, cf, "Top", V(3.8, 0.3, 2.6), V(0, 7.15, 0), DARK, wood)
	part(m, cf, "Bottom", V(3.6, 0.4, 2.4), V(0, 0.2, 0), DARK, wood)
	part(m, cf, "DoorL", V(1.6, 6.4, 0.15), V(-0.95, 3.65, -1.12), color, Enum.Material.WoodPlanks)
	part(m, cf, "DoorR", V(1.6, 6.4, 0.15), V(0.95, 3.65, -1.12), color, Enum.Material.WoodPlanks)
	part(m, cf, "KnobL", V(0.12, 0.3, 0.12), V(-0.2, 3.6, -1.24), C(181, 148, 72), Enum.Material.Metal)
	part(m, cf, "KnobR", V(0.12, 0.3, 0.12), V(0.2, 3.6, -1.24), C(181, 148, 72), Enum.Material.Metal)
	part(m, cf, "Mirror", V(1.0, 3.0, 0.05), V(0.88, 4.1, -1.21), C(170, 180, 186), Enum.Material.Glass, { Reflectance = 0.15 })
	-- the hit box the player looks at
	local box = part(m, cf, "Hit", V(3.6, 6.6, 0.4), V(0, 3.6, -1.0), color, nil, { Transparency = 1, CanCollide = false })
	interact(m, "Hide", "Sembunyi di lemari")
	m:SetAttribute("HideType", "Lemari")
	point(box, "HidePoint", cf * CF(0, 0.4, 0.05))
	point(box, "CamPoint", cf * CF(0, 5.2, -0.9))
	point(box, "ExitPoint", cf * CF(0, 0, -3.2) * CFrame.Angles(0, math.pi, 0))
	spot(top, (cf * CF(0.8, 7.3, 0)).Position, "Rongsok")
	return m
end

-- Iron bed, 4.4 wide, 7.4 long, mattress top 2.6, room underneath to lie in.
function Furniture.Kasur(cf: CFrame, opts: any?): Model
	local m = newModel("Kasur", cf)
	local o = opts or {}
	local frame = o.frame or C(70, 78, 70)
	local metal = Enum.Material.Metal
	for _, x in { -2.05, 2.05 } do
		for _, z in { -3.55, 3.55 } do
			part(m, cf, "Kaki", V(0.25, 1.8, 0.25), V(x, 0.9, z), frame, metal)
		end
	end
	part(m, cf, "Rangka", V(4.4, 0.25, 7.4), V(0, 1.9, 0), frame, metal)
	local mattress = part(m, cf, "Kasur", V(4.2, 0.6, 7.2), V(0, 2.3, 0), o.sheet or C(196, 186, 160), Enum.Material.Fabric)
	part(m, cf, "Bantal", V(3.2, 0.4, 1.2), V(0, 2.75, 2.9), C(240, 236, 226), Enum.Material.Fabric)
	part(m, cf, "Kepala", V(4.4, 3.6, 0.2), V(0, 2.4, 3.7), frame, metal)
	part(m, cf, "Kaki2", V(4.4, 2.4, 0.2), V(0, 1.8, -3.7), frame, metal)
	part(m, cf, "Selimut", V(4.24, 0.12, 4.0), V(0, 2.65, -1.4), o.blanket or C(130, 60, 60), Enum.Material.Fabric)
	-- the sheet hangs down over the side the player crawls in from
	part(m, cf, "Seprai", V(0.08, 1.3, 7.2), V(-2.16, 1.6, 0), o.blanket or C(130, 60, 60), Enum.Material.Fabric, { Transparency = 0.15, CanCollide = false })
	local hit = part(m, cf, "Hit", V(0.6, 1.6, 6.6), V(-2.4, 0.9, 0), frame, nil, { Transparency = 1, CanCollide = false })
	interact(m, "Hide", "Sembunyi di kolong kasur")
	m:SetAttribute("HideType", "Kasur")
	-- lying on the stomach along the bed, head toward the foot end; the view looks out
	-- under the hanging sheet on the open side (-X). The body is placed as given, not
	-- raised to standing height.
	m:SetAttribute("Lying", true)
	point(hit, "HidePoint", cf * CF(0, 0.75, 0) * CFrame.Angles(-math.pi / 2, 0, 0))
	point(hit, "CamPoint", cf * CF(-1.5, 0.7, -2.2) * CFrame.Angles(0, math.pi / 2, 0))
	point(hit, "ExitPoint", cf * CF(-3.8, 0, -1) * CFrame.Angles(0, math.pi / 2, 0))
	spot(mattress, (cf * CF(0.6, 2.6, -0.4)).Position, "Rongsok,Antik")
	return m
end

-- Lace curtain in front of a window; the player stands between it and the wall.
-- `cf` is on the floor in front of the window, facing into the room.
function Furniture.Gorden(cf: CFrame, opts: any?): Model
	local m = newModel("Gorden", cf)
	local o = opts or {}
	local width = o.width or 4
	part(m, cf, "Rel", V(width + 1.2, 0.15, 0.15), V(0, 7.4, 0.2), C(181, 148, 72), Enum.Material.Metal)
	local panels = {}
	local count = 2
	for i = 1, count do
		local x = (i - (count + 1) / 2) * ((width + 1.2) / count)
		local p = part(m, cf, "Kain" .. i, V((width + 1.2) / count, 7.0, 0.1), V(x, 3.85, 0.2), o.color or LACE, Enum.Material.Fabric, { Transparency = 0.12, CanCollide = false })
		p:SetAttribute("Curtain", true)
		table.insert(panels, p)
	end
	local hit = part(m, cf, "Hit", V(width, 6.5, 0.5), V(0, 3.4, 0), LACE, nil, { Transparency = 1, CanCollide = false })
	interact(m, "Hide", "Sembunyi di balik gorden")
	m:SetAttribute("HideType", "Gorden")
	point(hit, "HidePoint", cf * CF(0, 0, 1.0))
	point(hit, "CamPoint", cf * CF(0, 4.9, 0.55))
	point(hit, "ExitPoint", cf * CF(0, 0, -2.0) * CFrame.Angles(0, math.pi, 0))
	return m
end

-- Concrete bathtub (bak mandi) with a corner to crouch behind.
function Furniture.BakMandi(cf: CFrame, opts: any?): Model
	local m = newModel("BakMandi", cf)
	local tile = C(150, 190, 200)
	part(m, cf, "Bak", V(3.6, 3.0, 2.6), V(0, 1.5, 0), tile, Enum.Material.CeramicTiles)
	part(m, cf, "Air", V(3.0, 0.1, 2.0), V(0, 2.7, 0), C(40, 70, 80), Enum.Material.Glass, { Transparency = 0.25 })
	part(m, cf, "Gayung", V(0.6, 0.5, 0.6), V(1.1, 3.25, 0.6), C(220, 60, 60), Enum.Material.Plastic)
	local hit = part(m, cf, "Hit", V(1.6, 3.0, 2.6), V(-2.6, 1.5, 0), tile, nil, { Transparency = 1, CanCollide = false })
	interact(m, "Hide", "Jongkok di balik bak mandi")
	m:SetAttribute("HideType", "Bak")
	point(hit, "HidePoint", cf * CF(-2.5, -1.6, 0.4))
	point(hit, "CamPoint", cf * CF(-2.5, 2.6, -0.2) * CFrame.Angles(math.rad(-6), math.rad(20), 0))
	point(hit, "ExitPoint", cf * CF(-2.5, 0, -2.4) * CFrame.Angles(0, math.pi, 0))
	return m
end

-------------------------------------------------------------------------------------------
-- Tables, cupboards, seats
-------------------------------------------------------------------------------------------

function Furniture.Meja(cf: CFrame, opts: any?): Model
	local m = newModel("Meja", cf)
	local o = opts or {}
	local w, d = o.w or 4, o.d or 2.4
	local color = o.color or WOODL
	local top = part(m, cf, "Atas", V(w, 0.2, d), V(0, 2.6, 0), color, Enum.Material.Wood)
	for _, x in { -w / 2 + 0.2, w / 2 - 0.2 } do
		for _, z in { -d / 2 + 0.2, d / 2 - 0.2 } do
			part(m, cf, "Kaki", V(0.2, 2.5, 0.2), V(x, 1.25, z), color, Enum.Material.Wood)
		end
	end
	if o.cloth then
		part(m, cf, "Taplak", V(w + 0.1, 0.05, d + 0.1), V(0, 2.72, 0), o.cloth, Enum.Material.Fabric)
	end
	spot(top, (cf * CF(-w / 4, 2.75, 0)).Position, o.classes or "Rongsok,Antik")
	spot(top, (cf * CF(w / 4, 2.75, 0)).Position, o.classes or "Rongsok,Antik")
	return m
end

function Furniture.Kursi(cf: CFrame, opts: any?): Model
	local m = newModel("Kursi", cf)
	local o = opts or {}
	local color = o.color or WOODL
	part(m, cf, "Dudukan", V(1.8, 0.2, 1.8), V(0, 1.6, 0), color, Enum.Material.Wood)
	part(m, cf, "Sandaran", V(1.8, 2.0, 0.2), V(0, 2.7, 0.8), color, Enum.Material.Wood)
	for _, x in { -0.75, 0.75 } do
		for _, z in { -0.75, 0.75 } do
			part(m, cf, "Kaki", V(0.18, 1.5, 0.18), V(x, 0.75, z), color, Enum.Material.Wood)
		end
	end
	return m
end

function Furniture.KursiRotan(cf: CFrame, opts: any?): Model
	local m = newModel("KursiRotan", cf)
	part(m, cf, "Dudukan", V(2.4, 0.5, 2.2), V(0, 1.4, 0), RATTAN, Enum.Material.Fabric)
	part(m, cf, "Bantal", V(2.2, 0.3, 2.0), V(0, 1.8, 0), C(140, 50, 50), Enum.Material.Fabric)
	part(m, cf, "Sandaran", V(2.4, 2.2, 0.3), V(0, 2.6, 1.0), RATTAN, Enum.Material.Fabric)
	part(m, cf, "LenganL", V(0.3, 1.0, 2.2), V(-1.2, 2.0, 0), RATTAN, Enum.Material.Fabric)
	part(m, cf, "LenganR", V(0.3, 1.0, 2.2), V(1.2, 2.0, 0), RATTAN, Enum.Material.Fabric)
	part(m, cf, "Bawah", V(2.2, 1.15, 2.0), V(0, 0.58, 0), C(140, 100, 56), Enum.Material.Fabric)
	return m
end

function Furniture.Sofa(cf: CFrame, opts: any?): Model
	local m = newModel("Sofa", cf)
	local o = opts or {}
	local color = o.color or C(110, 70, 60)
	part(m, cf, "Dudukan", V(6, 1.4, 2.6), V(0, 0.9, 0), color, Enum.Material.Fabric)
	part(m, cf, "Sandaran", V(6, 2.0, 0.6), V(0, 2.4, 1.0), color, Enum.Material.Fabric)
	part(m, cf, "LenganL", V(0.6, 1.0, 2.6), V(-3.0, 2.0, 0), color, Enum.Material.Fabric)
	part(m, cf, "LenganR", V(0.6, 1.0, 2.6), V(3.0, 2.0, 0), color, Enum.Material.Fabric)
	part(m, cf, "Renda", V(2.0, 1.2, 0.05), V(0, 2.9, 0.68), LACE, Enum.Material.Fabric)
	return m
end

-- Low sideboard; things stand on top and on the open lower shelf.
function Furniture.Bufet(cf: CFrame, opts: any?): Model
	local m = newModel("Bufet", cf)
	local o = opts or {}
	local w = o.w or 5
	local top = part(m, cf, "Atas", V(w, 0.25, 1.8), V(0, 3.0, 0), DARK, Enum.Material.Wood)
	part(m, cf, "Badan", V(w, 2.9, 1.6), V(0, 1.45, 0.05), TEAK, Enum.Material.Wood)
	part(m, cf, "Laci", V(w - 0.4, 0.8, 0.05), V(0, 2.3, -0.78), C(132, 86, 48), Enum.Material.WoodPlanks)
	part(m, cf, "Renda", V(w * 0.6, 0.04, 1.0), V(0, 3.15, 0), LACE, Enum.Material.Fabric)
	for i = -1, 1 do
		spot(top, (cf * CF(i * w / 3, 3.15, 0)).Position, o.classes or "Rongsok,Antik")
	end
	return m
end

-- Open display cabinet (lemari pajangan) with three shelves.
function Furniture.Pajangan(cf: CFrame, opts: any?): Model
	local m = newModel("Pajangan", cf)
	local w = (opts and opts.w) or 3.6
	part(m, cf, "Back", V(w, 6.4, 0.15), V(0, 3.2, 0.7), DARK, Enum.Material.Wood)
	part(m, cf, "SideL", V(0.2, 6.4, 1.5), V(-w / 2, 3.2, 0), TEAK, Enum.Material.Wood)
	part(m, cf, "SideR", V(0.2, 6.4, 1.5), V(w / 2, 3.2, 0), TEAK, Enum.Material.Wood)
	part(m, cf, "Top", V(w + 0.2, 0.25, 1.6), V(0, 6.5, 0), DARK, Enum.Material.Wood)
	for i, y in { 0.3, 2.3, 4.3 } do
		local shelf = part(m, cf, "Rak" .. i, V(w, 0.2, 1.4), V(0, y, 0), TEAK, Enum.Material.Wood)
		spot(shelf, (cf * CF(-w / 4, y + 0.1, -0.1)).Position, "Rongsok,Antik")
		spot(shelf, (cf * CF(w / 4, y + 0.1, -0.1)).Position, "Rongsok,Antik")
	end
	return m
end

-- Vanity with a mirror (a reflective surface for Nyonya di Cermin).
function Furniture.MejaRias(cf: CFrame, opts: any?): Model
	local m = newModel("MejaRias", cf)
	local top = part(m, cf, "Atas", V(3.6, 0.2, 1.6), V(0, 2.6, 0), TEAK, Enum.Material.Wood)
	part(m, cf, "Badan", V(3.6, 2.5, 1.5), V(0, 1.25, 0.05), DARK, Enum.Material.Wood)
	part(m, cf, "Bingkai", V(2.8, 3.6, 0.25), V(0, 4.6, 0.6), TEAK, Enum.Material.Wood)
	local mirror = part(m, cf, "Cermin", V(2.4, 3.2, 0.08), V(0, 4.6, 0.45), C(150, 160, 168), Enum.Material.Glass, { Reflectance = 0.35 })
	mirror:SetAttribute("Mirror", true)
	CollectionService:AddTag(mirror, "Mirror")
	interact(mirror, "Mirror", "Tutupi cermin dengan kain")
	mirror:SetAttribute("Hold", 3)
	spot(top, (cf * CF(-1.0, 2.75, -0.2)).Position, "Rongsok,Antik")
	spot(top, (cf * CF(1.0, 2.75, -0.2)).Position, "Rongsok,Antik")
	return m
end

function Furniture.Rak(cf: CFrame, opts: any?): Model
	local m = newModel("Rak", cf)
	local w = (opts and opts.w) or 4
	part(m, cf, "SideL", V(0.2, 5.6, 1.4), V(-w / 2, 2.8, 0), METAL, Enum.Material.Metal)
	part(m, cf, "SideR", V(0.2, 5.6, 1.4), V(w / 2, 2.8, 0), METAL, Enum.Material.Metal)
	for i, y in { 0.4, 2.0, 3.6, 5.2 } do
		local shelf = part(m, cf, "Rak" .. i, V(w, 0.15, 1.4), V(0, y, 0), C(120, 110, 96), Enum.Material.WoodPlanks)
		if i < 4 then
			spot(shelf, (cf * CF(0, y + 0.08, 0)).Position, "Rongsok")
		end
	end
	return m
end

function Furniture.MejaDapur(cf: CFrame, opts: any?): Model
	local m = newModel("MejaDapur", cf)
	local w = (opts and opts.w) or 6
	local top = part(m, cf, "Atas", V(w, 0.3, 2.2), V(0, 3.0, 0), C(200, 196, 186), Enum.Material.CeramicTiles)
	part(m, cf, "Badan", V(w, 2.85, 2.0), V(0, 1.43, 0.1), C(150, 150, 140), Enum.Material.Concrete)
	part(m, cf, "Kompor", V(1.8, 0.4, 1.2), V(w / 2 - 1.2, 3.35, 0), C(50, 50, 52), Enum.Material.Metal)
	part(m, cf, "Wajan", V(1.2, 0.3, 1.2), V(w / 2 - 1.2, 3.7, 0), C(40, 40, 40), Enum.Material.Metal)
	part(m, cf, "Tabung", V(1.8, 1.0, 1.0), V(w / 2 - 0.8, 0.9, -1.6), C(80, 150, 70), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder, CFrame = cf * CF(w / 2 - 0.8, 0.9, -1.6) * CFrame.Angles(0, 0, math.pi / 2) })
	spot(top, (cf * CF(-w / 4, 3.15, 0)).Position, "Rongsok,Antik")
	spot(top, (cf * CF(0, 3.15, 0)).Position, "Rongsok,Antik")
	return m
end

function Furniture.Gentong(cf: CFrame): Model
	local m = newModel("Gentong", cf)
	local p = part(m, cf, "Gentong", V(2.4, 2.6, 2.4), V(0, 1.3, 0), C(140, 80, 50), Enum.Material.Slate)
	p.Shape = Enum.PartType.Ball
	part(m, cf, "Tutup", V(1.8, 0.2, 1.8), V(0, 2.55, 0), C(110, 80, 50), Enum.Material.Wood)
	return m
end

function Furniture.Kloset(cf: CFrame): Model
	local m = newModel("Kloset", cf)
	part(m, cf, "Lantai", V(2.4, 0.3, 3.0), V(0, 0.15, 0), C(230, 230, 228), Enum.Material.CeramicTiles)
	part(m, cf, "Lubang", V(0.9, 0.05, 1.4), V(0, 0.31, 0.2), C(30, 30, 30))
	return m
end

function Furniture.Karpet(cf: CFrame, opts: any?): Model
	local m = newModel("Karpet", cf)
	local o = opts or {}
	part(m, cf, "Karpet", V(o.w or 6, 0.06, o.d or 4), V(0, 0.03, 0), o.color or C(130, 40, 40), Enum.Material.Fabric, { CanCollide = false })
	part(m, cf, "Tepi", V((o.w or 6) - 0.8, 0.07, (o.d or 4) - 0.8), V(0, 0.035, 0), C(190, 150, 80), Enum.Material.Fabric, { CanCollide = false })
	return m
end

function Furniture.Kardus(cf: CFrame, opts: any?): Model
	local m = newModel("Kardus", cf)
	local s = (opts and opts.s) or 2
	local top = part(m, cf, "Kardus", V(s, s * 0.8, s), V(0, s * 0.4, 0), C(170, 130, 86), Enum.Material.Cardboard)
	spot(top, (cf * CF(0, s * 0.8 + 0.02, 0)).Position, "Rongsok")
	return m
end

-------------------------------------------------------------------------------------------
-- Wall pieces. `cf` sits on the wall surface at the given height, facing into the room.
-------------------------------------------------------------------------------------------

function Furniture.Kalender(cf: CFrame): Model
	local m = newModel("Kalender", cf)
	local p = part(m, cf, "Kertas", V(1.6, 2.2, 0.05), V(0, 0, -0.03), C(240, 236, 226), Enum.Material.SmoothPlastic, { CanCollide = false })
	part(m, cf, "Gambar", V(1.4, 1.0, 0.06), V(0, 0.5, -0.04), C(60, 120, 90), nil, { CanCollide = false })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(160, 220)
	gui.Parent = p
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 0.45, 0)
	t.Position = UDim2.fromScale(0, 0.53)
	t.Text = "MARET 1998\n▢▢▢▢▢▢▢\n▢▢▢▢▢▢▢"
	t.TextColor3 = C(150, 40, 40)
	t.TextScaled = true
	t.Font = Enum.Font.Garamond
	t.Parent = gui
	return m
end

function Furniture.Foto(cf: CFrame, opts: any?): Model
	local m = newModel("Foto", cf)
	local o = opts or {}
	local frame = part(m, cf, "Bingkai", V(o.w or 1.6, o.h or 2.0, 0.12), V(0, 0, -0.06), o.frame or C(90, 60, 30), Enum.Material.Wood, { CanCollide = false })
	local pic = part(m, cf, "Foto", V((o.w or 1.6) - 0.3, (o.h or 2.0) - 0.3, 0.13), V(0, 0, -0.07), C(120, 108, 92), nil, { CanCollide = false })
	-- simple faces in the old print
	for i, x in { -0.35, 0.05, 0.4 } do
		part(m, cf, "Wajah" .. i, V(0.28, 0.34, 0.14), V(x, 0.15, -0.08), C(70, 60, 52), nil, { CanCollide = false })
	end
	-- the back side, shown when the photo turns around at Murka
	part(m, cf, "Belakang", V((o.w or 1.6) - 0.1, (o.h or 2.0) - 0.1, 0.02), V(0, 0, 0.0), C(60, 50, 40), Enum.Material.Cardboard, { CanCollide = false })
	CollectionService:AddTag(m, "Photo")
	m.PrimaryPart = frame
	m:SetAttribute("Home", cf)
	return m
end

function Furniture.JamDinding(cf: CFrame): Model
	local m = newModel("JamDinding", cf)
	local body = part(m, cf, "Badan", V(1.2, 2.6, 0.45), V(0, 0, -0.23), DARK, Enum.Material.Wood, { CanCollide = false })
	part(m, cf, "Muka", V(0.8, 0.8, 0.05), V(0, 0.65, -0.47), CREAM, nil, { Shape = Enum.PartType.Cylinder, CFrame = cf * CF(0, 0.65, -0.47) * CFrame.Angles(0, math.pi / 2, 0), Size = V(0.05, 0.8, 0.8), CanCollide = false })
	local bandul = part(m, cf, "Bandul", V(0.08, 0.9, 0.05), V(0, -0.5, -0.47), C(212, 170, 70), Enum.Material.Metal, { CanCollide = false })
	bandul:SetAttribute("Pendulum", true)
	CollectionService:AddTag(m, "WallClock")
	m.PrimaryPart = body
	return m
end

-- Fuse box (kotak sekering). Turning it on lights the house and wakes the electronics.
function Furniture.Sekering(cf: CFrame): Model
	local m = newModel("Sekering", cf)
	local box = part(m, cf, "Kotak", V(1.4, 1.8, 0.4), V(0, 0, -0.2), C(150, 150, 140), Enum.Material.Metal)
	local lever = part(m, cf, "Tuas", V(0.3, 0.6, 0.2), V(0, -0.2, -0.45), C(200, 40, 40), Enum.Material.Plastic)
	lever:SetAttribute("Lever", true)
	part(m, cf, "Label", V(1.0, 0.3, 0.05), V(0, 0.6, -0.42), C(240, 220, 60))
	interact(m, "Fuse", "Nyalakan sekering")
	m:SetAttribute("Hold", 1)
	m.PrimaryPart = box
	return m
end

-------------------------------------------------------------------------------------------
-- Room lamp (a bare bulb). Lit only while the fuse is on.
-------------------------------------------------------------------------------------------
function Furniture.Bohlam(cf: CFrame): Model
	local m = newModel("Bohlam", cf)
	part(m, cf, "Kabel", V(0.06, 1.2, 0.06), V(0, -0.6, 0), C(30, 30, 30), nil, { CanCollide = false })
	local bulb = part(m, cf, "Bola", V(0.6, 0.7, 0.6), V(0, -1.45, 0), C(255, 240, 200), Enum.Material.Glass, { Shape = Enum.PartType.Ball, CanCollide = false, CastShadow = false })
	local light = Instance.new("PointLight")
	light.Range = 22
	light.Brightness = 1.4
	light.Color = C(255, 214, 160)
	light.Shadows = true
	light.Enabled = false
	light.Parent = bulb
	CollectionService:AddTag(bulb, "HouseLamp")
	return m
end

-------------------------------------------------------------------------------------------
-- Signs around a Pusaka: candle light, jasmine, the owner's photo facing it (5.2).
-------------------------------------------------------------------------------------------
function Furniture.PusakaSigns(cf: CFrame, parent: Instance): Model
	local m = newModel("TandaPusaka", cf)
	for i, off in { V(-1.1, 0, 0.4), V(1.1, 0, 0.4), V(0, 0, 1.0) } do
		local candle = part(m, cf, "Lilin" .. i, V(0.25, 0.7, 0.25), off + V(0, 0.35, 0), C(240, 236, 220), nil, { CanCollide = false })
		local flame = part(m, cf, "Api" .. i, V(0.12, 0.22, 0.12), off + V(0, 0.82, 0), C(255, 190, 90), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		if i == 1 then
			local light = Instance.new("PointLight")
			light.Range = 9
			light.Brightness = 1.6
			light.Color = C(255, 170, 90)
			light.Parent = flame
		end
		CollectionService:AddTag(flame, "CandleFlame")
		local _ = candle
	end
	for i = 1, 7 do
		local a = i / 7 * math.pi * 2
		part(m, cf, "Melati", V(0.16, 0.08, 0.16), V(math.cos(a) * 0.9, 0.04, math.sin(a) * 0.9 - 0.2), C(250, 250, 244), nil, { CanCollide = false })
	end
	-- a small framed photo of the owner, standing on the floor and facing the Pusaka
	local photoCf = cf * CF(0, 0, -1.4) * CFrame.Angles(0, math.pi, 0)
	part(m, photoCf, "FotoPemilik", V(0.9, 1.2, 0.1), V(0, 0.6, 0), C(212, 170, 70), Enum.Material.Metal, { CanCollide = false, CFrame = photoCf * CF(0, 0.6, 0) * CFrame.Angles(math.rad(-12), 0, 0) })
	m.Parent = parent
	return m
end

-------------------------------------------------------------------------------------------
-- Rocking chair for Juragan Tanah, sewing table for Pak Darsa, ceiling hatch for the child
-------------------------------------------------------------------------------------------
function Furniture.KursiGoyang(cf: CFrame): Model
	local m = newModel("KursiGoyang", cf)
	part(m, cf, "Dudukan", V(2.2, 0.25, 2.2), V(0, 1.7, 0), TEAK, Enum.Material.Wood)
	part(m, cf, "Sandaran", V(2.2, 3.0, 0.25), V(0, 3.2, 1.0), TEAK, Enum.Material.Wood, { CFrame = cf * CF(0, 3.2, 1.05) * CFrame.Angles(math.rad(-12), 0, 0) })
	for _, x in { -1.0, 1.0 } do
		part(m, cf, "Goyang", V(0.2, 0.25, 3.0), V(x, 0.2, 0), DARK, Enum.Material.Wood)
		part(m, cf, "Kaki", V(0.18, 1.5, 0.18), V(x, 0.95, -0.8), TEAK, Enum.Material.Wood)
		part(m, cf, "Kaki", V(0.18, 1.5, 0.18), V(x, 0.95, 0.8), TEAK, Enum.Material.Wood)
		part(m, cf, "Lengan", V(0.2, 0.2, 2.0), V(x * 1.05, 2.5, 0), TEAK, Enum.Material.Wood)
	end
	return m
end

function Furniture.Tingkap(cf: CFrame): Model
	-- `cf` sits on the ceiling, facing down into the room
	local m = newModel("Tingkap", cf)
	part(m, cf, "Bingkai", V(3.2, 0.2, 3.2), V(0, 0, 0), C(150, 120, 90), Enum.Material.Wood, { CanCollide = false })
	local lid = part(m, cf, "Tutup", V(2.8, 0.15, 2.8), V(0, -0.12, 0), C(170, 140, 110), Enum.Material.WoodPlanks, { CanCollide = false })
	lid:SetAttribute("Lid", true)
	local rope = part(m, cf, "Tali", V(0.1, 3.4, 0.1), V(1.0, -1.8, 0), C(200, 180, 130), Enum.Material.Fabric, { CanCollide = false })
	interact(rope, "Hatch", "Tutup tingkap plafon")
	rope:SetAttribute("Hold", 2)
	CollectionService:AddTag(m, "Hatch")
	return m
end

function Furniture.MejaJahit(cf: CFrame): Model
	local m = newModel("MejaJahit", cf)
	local top = part(m, cf, "Atas", V(4.4, 0.2, 2.2), V(0, 2.6, 0), WOODL, Enum.Material.Wood)
	part(m, cf, "Kaki", V(4.2, 2.5, 2.0), V(0, 1.25, 0), DARK, Enum.Material.Wood, { Transparency = 0 })
	for i = 1, 4 do
		part(m, cf, "Kain" .. i, V(0.9, 0.1, 1.4), V(-1.6 + i * 0.7, 2.75 + i * 0.03, 0.1), C(150 + i * 20, 60, 60 + i * 30), Enum.Material.Fabric)
	end
	spot(top, (cf * CF(1.4, 2.75, 0)).Position, "Rongsok")
	return m
end

-- A tailor's dummy (creepy in a flashlight beam).
function Furniture.Manekin(cf: CFrame, opts: any?): Model
	local m = newModel("Manekin", cf)
	local cloth = (opts and opts.color) or C(170, 60, 70)
	part(m, cf, "Kaki", V(1.2, 0.2, 1.2), V(0, 0.1, 0), DARK, Enum.Material.Wood)
	part(m, cf, "Tiang", V(0.2, 2.6, 0.2), V(0, 1.4, 0), DARK, Enum.Material.Wood)
	part(m, cf, "Badan", V(1.6, 2.2, 0.9), V(0, 3.7, 0), C(214, 200, 176), Enum.Material.Fabric)
	part(m, cf, "Kebaya", V(1.7, 1.6, 1.0), V(0, 3.9, 0), cloth, Enum.Material.Fabric, { Transparency = 0.05 })
	part(m, cf, "Leher", V(0.4, 0.5, 0.4), V(0, 5.05, 0), DARK, Enum.Material.Wood)
	part(m, cf, "Kepala", V(0.8, 1.0, 0.8), V(0, 5.7, 0), C(200, 186, 160), Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
	CollectionService:AddTag(m, "Mannequin")
	return m
end

-- Shelves of fabric rolls.
function Furniture.RakKain(cf: CFrame, opts: any?): Model
	local m = newModel("RakKain", cf)
	local w = (opts and opts.w) or 4
	part(m, cf, "Back", V(w, 6, 0.2), V(0, 3, 0.6), DARK, Enum.Material.Wood)
	part(m, cf, "SideL", V(0.2, 6, 1.4), V(-w / 2, 3, 0), TEAK, Enum.Material.Wood)
	part(m, cf, "SideR", V(0.2, 6, 1.4), V(w / 2, 3, 0), TEAK, Enum.Material.Wood)
	local colors = { C(170, 40, 40), C(40, 90, 150), C(220, 200, 120), C(60, 120, 70), C(150, 80, 150), C(230, 230, 220), C(120, 70, 40) }
	for row, y in { 0.3, 2.2, 4.1 } do
		local shelf = part(m, cf, "Rak" .. row, V(w, 0.15, 1.3), V(0, y, 0), TEAK, Enum.Material.Wood)
		local n = math.floor(w / 0.75)
		for i = 1, n do
			local roll = part(m, cf, "Gulungan", V(0.6, 0.6, 1.2), V(-w / 2 + 0.45 + (i - 1) * 0.72, y + 0.4, 0), colors[(row * 3 + i) % #colors + 1], Enum.Material.Fabric)
			roll.Shape = Enum.PartType.Cylinder
			roll.CFrame = cf * CF(-w / 2 + 0.45 + (i - 1) * 0.72, y + 0.4, 0) * CFrame.Angles(0, math.pi / 2, 0)
			roll.Size = V(1.2, 0.6, 0.6)
		end
		if row == 2 then
			spot(shelf, (cf * CF(0, y + 0.1, -0.3)).Position, "Rongsok")
		end
	end
	return m
end

-- Tall standing mirror (shop fitting mirror). A reflective surface for Nyonya.
function Furniture.CerminBesar(cf: CFrame): Model
	local m = newModel("CerminBesar", cf)
	part(m, cf, "Kaki", V(2.2, 0.3, 1.2), V(0, 0.15, 0.3), DARK, Enum.Material.Wood)
	part(m, cf, "Bingkai", V(2.6, 6.6, 0.3), V(0, 3.6, 0.3), C(150, 110, 60), Enum.Material.Wood)
	local mirror = part(m, cf, "Cermin", V(2.2, 6.0, 0.08), V(0, 3.6, 0.12), C(150, 160, 168), Enum.Material.Glass, { Reflectance = 0.35 })
	mirror:SetAttribute("Mirror", true)
	CollectionService:AddTag(mirror, "Mirror")
	interact(mirror, "Mirror", "Tutupi cermin dengan kain")
	mirror:SetAttribute("Hold", 3)
	return m
end

-- Small wall mirror (bathroom).
function Furniture.CerminKecil(cf: CFrame): Model
	local m = newModel("CerminKecil", cf)
	part(m, cf, "Bingkai", V(1.6, 2.0, 0.12), V(0, 0, -0.06), C(200, 200, 196), Enum.Material.Plastic, { CanCollide = false })
	local mirror = part(m, cf, "Cermin", V(1.4, 1.8, 0.05), V(0, 0, -0.14), C(150, 160, 168), Enum.Material.Glass, { Reflectance = 0.35, CanCollide = false })
	mirror:SetAttribute("Mirror", true)
	CollectionService:AddTag(mirror, "Mirror")
	interact(mirror, "Mirror", "Tutupi cermin dengan kain")
	mirror:SetAttribute("Hold", 3)
	return m
end

-- An old dark TV on a stand (a reflective screen; it hisses when the fuse is on).
function Furniture.TVMati(cf: CFrame): Model
	local m = newModel("TVMati", cf)
	part(m, cf, "Meja", V(3, 2, 1.8), V(0, 1, 0), DARK, Enum.Material.Wood)
	part(m, cf, "Badan", V(2.4, 2.0, 1.8), V(0, 3.0, 0.1), C(70, 56, 40), Enum.Material.Wood)
	local screen = part(m, cf, "Layar", V(1.7, 1.3, 0.06), V(-0.2, 3.05, -0.82), C(20, 26, 24), Enum.Material.Glass, { Reflectance = 0.25 })
	CollectionService:AddTag(screen, "Reflective")
	CollectionService:AddTag(screen, "TVScreen")
	return m
end

-- Glass display counter of the gold shop (empty trays; loot may stand on top).
function Furniture.Etalase(cf: CFrame, opts: any?): Model
	local m = newModel("Etalase", cf)
	local w = (opts and opts.w) or 4
	part(m, cf, "Kaki", V(w, 1.8, 1.6), V(0, 0.9, 0), DARK, Enum.Material.Wood)
	part(m, cf, "Kaca", V(w, 1.3, 1.6), V(0, 2.45, 0), C(180, 200, 210), Enum.Material.Glass, { Transparency = 0.6, Reflectance = 0.15 })
	part(m, cf, "Alas", V(w - 0.2, 0.08, 1.4), V(0, 1.85, 0), C(120, 20, 30), Enum.Material.Fabric)
	for i = 1, 3 do
		part(m, cf, "Nampan" .. i, V(0.7, 0.06, 0.5), V(-w / 2 + i * w / 4, 1.92, 0), C(212, 170, 70), Enum.Material.Metal)
	end
	local top = part(m, cf, "Atas", V(w + 0.1, 0.12, 1.7), V(0, 3.16, 0), C(160, 170, 176), Enum.Material.Glass, { Transparency = 0.3 })
	spot(top, (cf * CF(0, 3.24, 0)).Position, "Rongsok,Antik")
	return m
end

-- The shop's iron safe.
function Furniture.Brankas(cf: CFrame): Model
	local m = newModel("Brankas", cf)
	local body = part(m, cf, "Badan", V(2.4, 3.2, 2.2), V(0, 1.6, 0), C(60, 66, 62), Enum.Material.DiamondPlate)
	part(m, cf, "Pintu", V(2.0, 2.8, 0.1), V(0, 1.6, -1.12), C(70, 76, 72), Enum.Material.Metal)
	part(m, cf, "Putaran", V(0.1, 0.7, 0.7), V(0.3, 1.9, -1.2), C(200, 190, 150), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder, CFrame = cf * CF(0.3, 1.9, -1.2) * CFrame.Angles(0, math.pi / 2, 0) })
	spot(body, (cf * CF(0, 3.22, 0)).Position, "Rongsok")
	return m
end

-- A tall warehouse rack of sheet-covered auction goods; loot lies on its lower shelves.
function Furniture.RakGudang(cf: CFrame, opts: any?): Model
	local m = newModel("RakGudang", cf)
	local w = (opts and opts.w) or 10
	local metal = C(70, 80, 90)
	for _, x in { -w / 2 + 0.2, w / 2 - 0.2 } do
		for _, z in { -1.3, 1.3 } do
			part(m, cf, "Tiang", V(0.3, 10, 0.3), V(x, 5, z), metal, Enum.Material.Metal)
		end
	end
	local rng = Random.new(math.floor(cf.X * 7 + cf.Z * 13))
	for row, y in { 0.4, 3.6, 6.8, 9.8 } do
		local shelf = part(m, cf, "Papan" .. row, V(w, 0.3, 2.9), V(0, y, 0), C(110, 90, 66), Enum.Material.WoodPlanks)
		if row <= 2 then
			spot(shelf, (cf * CF(-w / 4, y + 0.16, 0)).Position, "Rongsok,Antik")
			spot(shelf, (cf * CF(w / 4, y + 0.16, 0)).Position, "Rongsok,Antik")
		elseif row == 3 then
			local x = -w / 2 + 0.6
			while x < w / 2 - 1.2 do
				local bw = rng:NextNumber(1.2, 2.6)
				local bh = rng:NextNumber(1.2, 2.4)
				local covered = rng:NextNumber() < 0.5
				part(m, cf, if covered then "Selubung" else "Peti", V(bw, bh, 2.2), V(x + bw / 2, y + 0.15 + bh / 2, 0),
					if covered then C(220, 216, 204) else C(150, 116, 76), if covered then Enum.Material.Fabric else Enum.Material.WoodPlanks)
				x += bw + 0.4
			end
		end
	end
	return m
end

-- The furnace in the cellar of the auction warehouse (Ending B).
function Furniture.Tungku(cf: CFrame): Model
	local m = newModel("Tungku", cf)
	local brick = C(120, 60, 44)
	part(m, cf, "Badan", V(7, 6, 5), V(0, 3, 0.5), brick, Enum.Material.Brick)
	part(m, cf, "Cerobong", V(2.2, 8, 2.2), V(0, 10, 1.5), brick, Enum.Material.Brick)
	local mouth = part(m, cf, "Mulut", V(3.2, 2.4, 0.4), V(0, 2.2, -2.05), C(30, 12, 6), Enum.Material.SmoothPlastic)
	local fire = part(m, cf, "Api", V(2.8, 1.6, 0.3), V(0, 1.8, -1.9), C(255, 120, 40), Enum.Material.Neon, { CanCollide = false })
	local light = Instance.new("PointLight")
	light.Range = 24
	light.Brightness = 2
	light.Color = C(255, 140, 70)
	light.Parent = fire
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(C(255, 160, 60), C(120, 40, 10))
	e.Size = NumberSequence.new(0.8, 0.1)
	e.Lifetime = NumberRange.new(0.6, 1.2)
	e.Speed = NumberRange.new(1, 3)
	e.Rate = 30
	e.LightEmission = 1
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = fire
	interact(mouth, "Furnace", "Lempar ke tungku")
	CollectionService:AddTag(m, "Furnace")
	return m
end

-- A big safe in Juragan Sentosa's office: hold E to open it and take the cash inside.
function Furniture.BrankasBesar(cf: CFrame): Model
	local m = newModel("BrankasBesar", cf)
	local body = part(m, cf, "Badan", V(3.2, 4.6, 2.8), V(0, 2.3, 0), C(50, 56, 52), Enum.Material.DiamondPlate)
	local door = part(m, cf, "Pintu", V(2.8, 4.0, 0.15), V(0, 2.3, -1.45), C(64, 70, 66), Enum.Material.Metal)
	part(m, cf, "Putaran", V(0.12, 0.9, 0.9), V(0.5, 2.6, -1.55), C(210, 196, 150), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder, CFrame = cf * CF(0.5, 2.6, -1.55) * CFrame.Angles(0, math.pi / 2, 0) })
	interact(door, "Safe", "Buka brankas")
	door:SetAttribute("Hold", 4)
	m:SetAttribute("Opened", false)
	local _ = body
	return m
end

-- A light switch for one section of the warehouse (Malam Pelunasan).
function Furniture.Saklar(cf: CFrame): Model
	local m = newModel("Saklar", cf)
	local plate = part(m, cf, "Pelat", V(0.8, 1.2, 0.12), V(0, 0, -0.06), C(230, 226, 214), Enum.Material.Plastic, { CanCollide = false })
	part(m, cf, "Tombol", V(0.25, 0.45, 0.1), V(0, 0.1, -0.16), C(40, 40, 40), Enum.Material.Plastic, { CanCollide = false })
	interact(plate, "LightSwitch", "Saklar lampu gudang")
	return m
end

-- A wooden crate stack for warehouses.
function Furniture.Peti(cf: CFrame, opts: any?): Model
	local m = newModel("Peti", cf)
	local s = (opts and opts.s) or 3
	local top = part(m, cf, "Peti", V(s, s * 0.8, s), V(0, s * 0.4, 0), C(140, 106, 70), Enum.Material.WoodPlanks)
	spot(top, (cf * CF(0, s * 0.8 + 0.02, 0)).Position, (opts and opts.classes) or "Rongsok,Antik")
	return m
end

-------------------------------------------------------------------------------------------
-- Outdoors
-------------------------------------------------------------------------------------------
function Furniture.Pohon(cf: CFrame, opts: any?): Model
	local m = newModel("Pohon", cf)
	local s = (opts and opts.s) or 1
	part(m, cf, "Batang", V(1.4 * s, 12 * s, 1.4 * s), V(0, 6 * s, 0), C(70, 52, 38), Enum.Material.Wood)
	for i, o in { V(0, 13, 0), V(2.5, 11, 1), V(-2.2, 11.5, -1.4), V(0.5, 15, -0.5) } do
		local leaf = part(m, cf, "Daun" .. i, V(8 * s, 6 * s, 8 * s), o * s, C(30, 52, 34), Enum.Material.LeafyGrass)
		leaf.Shape = Enum.PartType.Ball
	end
	return m
end

function Furniture.TiangLampu(cf: CFrame, opts: any?): Model
	local m = newModel("TiangLampu", cf)
	part(m, cf, "Tiang", V(0.5, 16, 0.5), V(0, 8, 0), C(80, 80, 84), Enum.Material.Metal)
	part(m, cf, "Lengan", V(0.3, 0.3, 3), V(0, 15.8, -1.4), C(80, 80, 84), Enum.Material.Metal)
	local lamp = part(m, cf, "Lampu", V(1.0, 0.4, 1.4), V(0, 15.5, -2.8), C(255, 220, 160), Enum.Material.Neon, { CastShadow = false })
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Bottom
	light.Range = 40
	light.Angle = 100
	light.Brightness = (opts and opts.brightness) or 1.2
	light.Color = C(255, 200, 140)
	light.Shadows = true
	light.Parent = lamp
	CollectionService:AddTag(lamp, "StreetLamp")
	return m
end

function Furniture.Pagar(cf: CFrame, length: number): Model
	local m = newModel("Pagar", cf)
	part(m, cf, "Bawah", V(length, 2.4, 0.6), V(0, 1.2, 0), C(170, 166, 156), Enum.Material.Concrete)
	local n = math.max(2, math.floor(length / 1.2))
	for i = 0, n do
		local x = -length / 2 + i * (length / n)
		part(m, cf, "Jeruji", V(0.15, 2.4, 0.15), V(x, 3.6, 0), C(40, 46, 44), Enum.Material.Metal)
	end
	part(m, cf, "Atas", V(length, 0.2, 0.2), V(0, 4.8, 0), C(40, 46, 44), Enum.Material.Metal)
	return m
end

return Furniture
