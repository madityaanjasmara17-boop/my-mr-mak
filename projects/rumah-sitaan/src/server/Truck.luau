-- The crew's pick-up (double cabin with an open bed), built from parts.
-- Model space: ground centre, the cab faces -Z, the bed is at +Z.
--   Bed (Interact Kind "Bed"): put what you carry into the bed; only banked items count.
--   BedZone: invisible box; a thrown item that comes to rest inside it is banked too.
--   Seat1..4: cab seats. Sitting in one and holding E starts the engine (go home).
--   Papan: chalkboard on the bed side showing the bed's value.

local CollectionService = game:GetService("CollectionService")

local Furniture = require(script.Parent.Furniture)

local Truck = {}

local V = Vector3.new
local CF = CFrame.new
local C = Color3.fromRGB

local function part(model: Instance, base: CFrame, name: string, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material?, extra: { [string]: any }?): Part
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

Truck.PAINTS = {
	Biru = C(46, 84, 130),
	Toska = C(40, 130, 120),
	Marun = C(110, 30, 36),
	Putih = C(220, 220, 214),
}

function Truck.build(cf: CFrame, opts: any?): Model
	local o = opts or {}
	local m = Instance.new("Model")
	m.Name = o.name or "PickUp"
	local paint = Truck.PAINTS[o.paint or "Biru"] or Truck.PAINTS.Biru
	local dark = C(30, 30, 32)
	local chrome = C(190, 190, 186)
	-- chassis and wheels
	part(m, cf, "Sasis", V(6.4, 1.0, 17), V(0, 1.9, 0), dark, Enum.Material.Metal)
	for _, x in { -3.1, 3.1 } do
		for _, z in { -5.2, 5.4 } do
			local wheel = part(m, cf, "Roda", V(1.2, 2.8, 2.8), V(x, 1.4, z), C(24, 24, 24), Enum.Material.Rubber)
			wheel.Shape = Enum.PartType.Cylinder
			part(m, cf, "Velg", V(1.25, 1.2, 1.2), V(x, 1.4, z), chrome, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
		end
	end
	-- cab
	part(m, cf, "Kap", V(6.6, 2.0, 3.4), V(0, 3.4, -6.8), paint, Enum.Material.Metal)
	part(m, cf, "Kabin", V(6.6, 2.4, 6.4), V(0, 3.6, -2.4), paint, Enum.Material.Metal)
	part(m, cf, "AtapKabin", V(6.6, 0.3, 5.6), V(0, 7.3, -2.2), paint, Enum.Material.Metal)
	for _, x in { -3.15, 3.15 } do
		part(m, cf, "TiangA", V(0.3, 2.6, 0.3), V(x, 6.0, -5.2), paint, Enum.Material.Metal)
		part(m, cf, "TiangB", V(0.3, 2.6, 0.3), V(x, 6.0, -2.0), paint, Enum.Material.Metal)
		part(m, cf, "TiangC", V(0.3, 2.6, 0.3), V(x, 6.0, 0.7), paint, Enum.Material.Metal)
		part(m, cf, "KacaSamping", V(0.1, 2.4, 5.6), V(x, 6.0, -2.2), C(60, 80, 90), Enum.Material.Glass, { Transparency = 0.5, CanCollide = false })
	end
	part(m, cf, "KacaDepan", V(6.2, 2.6, 0.1), V(0, 6.0, -5.25), C(60, 80, 90), Enum.Material.Glass, { Transparency = 0.5 })
	part(m, cf, "KacaBelakang", V(6.2, 2.4, 0.1), V(0, 6.0, 0.8), C(60, 80, 90), Enum.Material.Glass, { Transparency = 0.5 })
	part(m, cf, "Gril", V(5.0, 1.0, 0.1), V(0, 3.4, -8.55), chrome, Enum.Material.Metal)
	for _, x in { -2.5, 2.5 } do
		local lamp = part(m, cf, "LampuDepan", V(1.0, 0.6, 0.1), V(x, 3.8, -8.55), C(255, 240, 200), Enum.Material.Neon)
		local light = Instance.new("SpotLight")
		light.Face = Enum.NormalId.Front
		light.Range = 50
		light.Angle = 60
		light.Brightness = 1.5
		light.Color = C(255, 230, 180)
		light.Enabled = o.headlights ~= false
		light.Parent = lamp
		CollectionService:AddTag(lamp, "Headlight")
		part(m, cf, "LampuBelakang", V(0.6, 0.8, 0.1), V(x * 1.2, 3.6, 8.5), C(200, 30, 30), Enum.Material.Neon)
	end
	-- seats (double cabin): the driver at front left
	local seats = { V(-1.6, 3.9, -3.6), V(1.6, 3.9, -3.6), V(-1.6, 3.9, -0.9), V(1.6, 3.9, -0.9) }
	for i, pos in seats do
		local seat = Instance.new("Seat")
		seat.Name = "Seat" .. i
		seat.Anchored = true
		seat.Size = V(2.4, 0.4, 2.0)
		seat.CFrame = cf * CF(pos)
		seat.Color = C(60, 50, 44)
		seat.Material = Enum.Material.Leather
		seat.Disabled = true -- the server seats players; touching does nothing
		seat.TopSurface = Enum.SurfaceType.Smooth
		seat.Parent = m
		part(m, cf, "Sandaran" .. i, V(2.4, 2.0, 0.4), pos + V(0, 1.2, 1.1), C(60, 50, 44), Enum.Material.Leather)
		CollectionService:AddTag(seat, "CabSeat")
	end
	part(m, cf, "Setir", V(1.4, 1.4, 0.15), V(-1.6, 5.2, -4.6), dark, Enum.Material.Rubber, { Shape = Enum.PartType.Cylinder, CFrame = cf * CF(-1.6, 5.2, -4.6) * CFrame.Angles(math.rad(-30), math.pi / 2, 0), Size = V(0.15, 1.4, 1.4) })
	local dash = part(m, cf, "Dasbor", V(6.0, 1.0, 0.8), V(0, 4.7, -4.9), dark)
	local ignition = Instance.new("Attachment")
	ignition.Name = "Kunci"
	ignition.Position = V(0, 0, 0)
	ignition.Parent = dash
	-- cab doors: the interaction to get in
	for _, x in { -3.3, 3.3 } do
		local door = part(m, cf, "PintuKabin", V(0.2, 3.0, 5.4), V(x, 4.0, -2.3), paint, Enum.Material.Metal)
		part(m, cf, "Gagang", V(0.15, 0.2, 0.6), V(x * 1.03, 4.8, -1.0), chrome, Enum.Material.Metal)
		Furniture.interact(door, "Cab", "Masuk kabin")
	end
	-- bed
	local floor = part(m, cf, "LantaiBak", V(6.4, 0.3, 8.6), V(0, 2.55, 4.3), C(80, 70, 60), Enum.Material.DiamondPlate)
	for _, x in { -3.15, 3.15 } do
		part(m, cf, "SisiBak", V(0.3, 2.2, 8.6), V(x, 3.8, 4.3), paint, Enum.Material.Metal)
	end
	part(m, cf, "DepanBak", V(6.6, 2.2, 0.3), V(0, 3.8, 0.1), paint, Enum.Material.Metal)
	part(m, cf, "PintuBak", V(6.6, 2.2, 0.3), V(0, 3.8, 8.55), paint, Enum.Material.Metal)
	local hit = part(m, cf, "Bak", V(6.0, 2.5, 8.2), V(0, 3.9, 4.3), paint, nil, { Transparency = 1, CanCollide = false })
	Furniture.interact(hit, "Bed", "Masukkan ke bak")
	local zone = part(m, cf, "BedZone", V(6.6, 5, 9), V(0, 5.0, 4.3), paint, nil, { Transparency = 1, CanCollide = false, CanQuery = false })
	zone:SetAttribute("Zone", true)
	local _ = floor
	-- the chalkboard on the right side of the bed
	local board = part(m, cf, "Papan", V(0.15, 2.2, 3.4), V(3.55, 4.4, 5.8), C(30, 40, 34), Enum.Material.Slate)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Kapur"
	gui.Face = Enum.NormalId.Right
	gui.CanvasSize = Vector2.new(340, 220)
	gui.LightInfluence = 0.3
	gui.Parent = board
	local t = Instance.new("TextLabel")
	t.Name = "Nilai"
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.PatrickHand
	t.TextScaled = true
	t.TextColor3 = C(236, 236, 226)
	t.Text = "BAK\nRp 0 rb"
	t.Parent = gui
	-- slots where banked items are laid out
	local slots = Instance.new("Folder")
	slots.Name = "Isi"
	slots.Parent = m
	m.PrimaryPart = floor
	m.WorldPivot = cf
	m:SetAttribute("Truck", true)
	return m
end

-- Where the n-th banked item goes in the bed (a 3 x 4 grid, then stacked).
function Truck.slot(truck: Model, n: number): CFrame
	local base = truck.WorldPivot
	local layer = math.floor((n - 1) / 12)
	local k = (n - 1) % 12
	local col = k % 3
	local row = math.floor(k / 3)
	return base * CF(-2.0 + col * 2.0, 2.7 + layer * 1.6, 1.4 + row * 2.0)
end

return Truck
