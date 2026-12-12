-- The street around a house: yard, fence with a gate, the road where the pick-up parks,
-- street lamps, trees, dark neighbour facades and invisible bounds.

local Furniture = require(script.Parent.Furniture)

local Exterior = {}

local V = Vector3.new
local CF = CFrame.new
local C = Color3.fromRGB

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, extra: { [string]: any }?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for k, v in extra do
			(p :: any)[k] = v
		end
	end
	p.Parent = parent
	return p
end

local function box(parent: Instance, origin: Vector3, name: string, x0: number, z0: number, x1: number, z1: number, y0: number, y1: number, color: Color3, material: Enum.Material?, extra: { [string]: any }?): Part
	return part(parent, name, V(x1 - x0, y1 - y0, z1 - z0), CF(origin + V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)), color, material, extra)
end
Exterior.box = box

local function facade(parent: Instance, origin: Vector3, x0: number, x1: number, z: number, depth: number, height: number, seed: number)
	local rng = Random.new(seed)
	local colors = { C(150, 140, 120), C(120, 130, 120), C(140, 120, 110), C(110, 115, 125), C(160, 150, 130) }
	local body = box(parent, origin, "Tetangga", x0, z, x1, z + depth, 0, height, colors[rng:NextInteger(1, #colors)], Enum.Material.Plaster)
	local _ = body
	-- roof
	local wedge = Instance.new("WedgePart")
	wedge.Name = "AtapTetangga"
	wedge.Anchored = true
	wedge.Size = V(x1 - x0 + 2, 4, depth / 2 + 1)
	wedge.CFrame = CF(origin + V((x0 + x1) / 2, height + 2, z + depth / 4)) * CFrame.Angles(0, math.pi, 0)
	wedge.Color = C(110, 60, 46)
	wedge.Material = Enum.Material.ClayRoofTiles
	wedge.Parent = parent
	-- dark windows and a door facing the street
	local face = z - 0.05
	local n = math.max(1, math.floor((x1 - x0) / 7))
	for i = 1, n do
		local cx = x0 + (i - 0.5) * (x1 - x0) / n
		local lit = rng:NextNumber() < 0.15
		part(parent, "JendelaTetangga", V(2.6, 2.6, 0.1), CF(origin + V(cx, 5, face)), if lit then C(120, 96, 50) else C(18, 20, 24), if lit then Enum.Material.Neon else Enum.Material.Glass, { Transparency = if lit then 0.4 else 0 })
	end
	part(parent, "PintuTetangga", V(3, 7, 0.1), CF(origin + V(x0 + 2.5, 3.5, face)), C(60, 40, 30), Enum.Material.Wood)
end

-- opts: yard = {x0,z0,x1,z1}, fenceZ, gate = {x0,x1}, street = {x0,z0,x1,z1},
--       lamps = {{x,z}}, trees = {{x,z,s}}, neighbours (bool), porch = {x0,z0,x1,z1,y}
function Exterior.build(parent: Instance, origin: Vector3, o: any)
	local yard = o.yard
	local street = o.street
	-- ground: yard grass with a concrete path to the gate
	-- `ground` lists the grass pieces when a cellar must not be covered
	for _, g in o.ground or { yard } do
		box(parent, origin, "Halaman", g[1], g[2], g[3], g[4], -1.2, -0.05, C(54, 66, 44), Enum.Material.Grass)
	end
	if o.path then
		local p = o.path
		box(parent, origin, "JalanSetapak", p[1], p[2], p[3], p[4], -0.1, 0.02, C(140, 136, 128), Enum.Material.Concrete)
	end
	if o.porch then
		local p = o.porch
		box(parent, origin, "Teras", p[1], p[2], p[3], p[4], -1, 0.0, C(170, 150, 120), Enum.Material.CeramicTiles)
		box(parent, origin, "AtapTeras", p[1] - 1, p[2], p[3] + 1, p[4] + 1, 9.0, 9.6, C(130, 70, 50), Enum.Material.ClayRoofTiles)
		for _, x in { p[1] + 0.5, (p[1] + p[3]) / 2, p[3] - 0.5 } do
			box(parent, origin, "TiangTeras", x - 0.3, p[4] - 0.3, x + 0.3, p[4] + 0.3, 0, 9.0, C(220, 214, 200), Enum.Material.Plaster)
		end
	end
	-- perimeter walls of the yard (neighbours' walls), front fence with a gate
	local wallColor = C(150, 146, 136)
	local h = 7
	box(parent, origin, "TembokBelakang", yard[1], yard[2] - 0.6, yard[3], yard[2], 0, h, wallColor, Enum.Material.Concrete)
	box(parent, origin, "TembokKiri", yard[1] - 0.6, yard[2], yard[1], yard[4], 0, h, wallColor, Enum.Material.Concrete)
	box(parent, origin, "TembokKanan", yard[3], yard[2], yard[3] + 0.6, yard[4], 0, h, wallColor, Enum.Material.Concrete)
	local fz = o.fenceZ or yard[4]
	local g = o.gate
	local leftLen = g[1] - yard[1]
	local rightLen = yard[3] + 0.6 - g[2]
	Furniture.Pagar(CF(origin + V(yard[1] + leftLen / 2 - 0.3, 0, fz)), leftLen + 0.6).Parent = parent
	Furniture.Pagar(CF(origin + V(g[2] + rightLen / 2, 0, fz)), rightLen).Parent = parent
	for _, x in { g[1], g[2] } do
		box(parent, origin, "TiangPagar", x - 0.5, fz - 0.5, x + 0.5, fz + 0.5, 0, 5.4, C(170, 166, 156), Enum.Material.Concrete)
	end
	-- road and pavement
	box(parent, origin, "Aspal", street[1], street[2], street[3], street[4], -1, 0.0, C(36, 36, 38), Enum.Material.Asphalt)
	box(parent, origin, "Trotoar", street[1], fz + 0.5, street[3], street[2], -1, 0.25, C(110, 108, 100), Enum.Material.Pavement)
	box(parent, origin, "Selokan", street[1], street[4], street[3], street[4] + 1.5, -1.6, -0.4, C(30, 34, 30), Enum.Material.Concrete)
	for x = street[1] + 4, street[3] - 4, 10 do
		box(parent, origin, "Marka", x - 2, (street[2] + street[4]) / 2 - 0.2, x + 2, (street[2] + street[4]) / 2 + 0.2, 0, 0.03, C(190, 186, 170), Enum.Material.SmoothPlastic, { CanCollide = false })
	end
	for _, l in o.lamps or {} do
		Furniture.TiangLampu(CF(origin + V(l[1], 0, l[2])) * CFrame.Angles(0, l[3] or 0, 0), { brightness = l[4] }).Parent = parent
	end
	for _, t in o.trees or {} do
		Furniture.Pohon(CF(origin + V(t[1], 0, t[2])), { s = t[3] }).Parent = parent
	end
	if o.neighbours ~= false then
		local seed = math.floor(origin.X + origin.Z)
		-- across the road
		local x = street[1]
		local i = 0
		while x < street[3] - 10 do
			local w = 14 + (i % 3) * 4
			facade(parent, origin, x, math.min(x + w, street[3]), street[4] + 2, 16, 9 + (i % 2) * 2, seed + i)
			x += w + 2
			i += 1
		end
		-- beside the yard
		facade(parent, origin, street[1], yard[1] - 2, yard[4] - 18, 16, 10, seed + 50)
		facade(parent, origin, yard[3] + 2, street[3], yard[4] - 18, 16, 10, seed + 51)
	end
	-- invisible bounds around the whole area
	local bx0, bz0, bx1, bz1 = math.min(street[1], yard[1]) - 1, math.min(yard[2], street[2]) - 1, math.max(street[3], yard[3]) + 1, street[4] + 2
	local inv = { Transparency = 1, CanQuery = false }
	box(parent, origin, "Batas", bx0 - 1, bz0, bx0, bz1, -2, 40, C(0, 0, 0), nil, inv)
	box(parent, origin, "Batas", bx1, bz0, bx1 + 1, bz1, -2, 40, C(0, 0, 0), nil, inv)
	box(parent, origin, "Batas", bx0, bz1, bx1, bz1 + 1, -2, 40, C(0, 0, 0), nil, inv)
	box(parent, origin, "Batas", bx0, bz0 - 1, bx1, bz0, -2, 40, C(0, 0, 0), nil, inv)
	-- side strips between the road and the neighbours so nobody walks off the pavement
	box(parent, origin, "Batas", street[1], fz - 18, yard[1] - 1, fz + 0.5, -2, 40, C(0, 0, 0), nil, inv)
	box(parent, origin, "Batas", yard[3] + 1.6, fz - 18, street[3], fz + 0.5, -2, 40, C(0, 0, 0), nil, inv)
end

return Exterior
