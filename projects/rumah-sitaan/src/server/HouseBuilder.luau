-- Builds a house from its data (HouseData) and indexes it for the game.
--
-- Rooms are rectangles in local studs (x east, z south, the street lies to +z). They are
-- rasterised on a 1-stud grid per level; a wall runs along every cell edge where the
-- room changes, built as two thin slabs so each side takes its own room's colour. Doors
-- and windows cut openings into those runs.
--
-- build(def)  -> Model (Workspace.RumahSitaan.Houses.<id>)
-- index(def, model) -> runtime table used by the night (rooms, doors, hides, spots, points)

local CollectionService = game:GetService("CollectionService")

local Furniture = require(script.Parent.Furniture)

local HouseBuilder = {}

local V = Vector3.new
local CF = CFrame.new
local C = Color3.fromRGB

local T = 0.25 -- thickness of each wall slab (a wall is two slabs)
HouseBuilder.DOOR_W = 4
HouseBuilder.DOOR_H = 7.6
local OUT = "~"

local FLOORS = {
	Ubin = { Enum.Material.CeramicTiles, C(196, 184, 160) },
	Teraso = { Enum.Material.Granite, C(186, 176, 160) },
	Kayu = { Enum.Material.WoodPlanks, C(128, 88, 56) },
	Semen = { Enum.Material.Concrete, C(130, 128, 122) },
	KamarMandi = { Enum.Material.CeramicTiles, C(140, 176, 186) },
	Karpet = { Enum.Material.Carpet, C(110, 40, 40) },
	Gudang = { Enum.Material.Concrete, C(96, 94, 90) },
}
local WALLS = {
	Krem = { Enum.Material.Plaster, C(212, 200, 170) },
	Hijau = { Enum.Material.Plaster, C(150, 172, 140) },
	Biru = { Enum.Material.Plaster, C(150, 170, 186) },
	Merah = { Enum.Material.Plaster, C(176, 120, 110) },
	Kuning = { Enum.Material.Plaster, C(206, 186, 120) },
	Putih = { Enum.Material.Plaster, C(220, 216, 206) },
	Ubin = { Enum.Material.CeramicTiles, C(170, 196, 200) },
	Kayu = { Enum.Material.WoodPlanks, C(120, 84, 52) },
	Bata = { Enum.Material.Brick, C(150, 92, 70) },
	Kusam = { Enum.Material.Plaster, C(150, 146, 136) },
}
HouseBuilder.WALLS = WALLS

local YAW = { N = 0, W = math.pi / 2, S = math.pi, E = -math.pi / 2 }
HouseBuilder.YAW = YAW

local function newPart(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function roomOf(def: any, id: string): any
	for _, r in def.rooms do
		if r.id == id then
			return r
		end
	end
	error(`house {def.id}: no room {id}`)
end
HouseBuilder.roomOf = roomOf

local function levelBase(def: any, level: number): number
	return (level - 1) * (def.height or 10)
end
HouseBuilder.levelBase = levelBase

-------------------------------------------------------------------------------------------
-- Grid and wall runs
-------------------------------------------------------------------------------------------
local function rasterize(def: any, level: number)
	local grid = {}
	local b = { x0 = math.huge, z0 = math.huge, x1 = -math.huge, z1 = -math.huge }
	for _, r in def.rooms do
		if (r.level or 1) == level and not r.outdoor then
			local x0, z0, x1, z1 = r.rect[1], r.rect[2], r.rect[3], r.rect[4]
			b.x0, b.z0 = math.min(b.x0, x0), math.min(b.z0, z0)
			b.x1, b.z1 = math.max(b.x1, x1), math.max(b.z1, z1)
			for x = x0, x1 - 1 do
				grid[x] = grid[x] or {}
				for z = z0, z1 - 1 do
					grid[x][z] = r.id
				end
			end
		end
	end
	return grid, b
end
HouseBuilder.rasterize = rasterize

local function cell(grid, x: number, z: number): string
	local col = grid[x]
	return (col and col[z]) or OUT
end

-- Runs of wall: { axis = "z" (line x = const, runs along z) | "x", line, from, to, a, b }
-- `a` is the room on the negative side of the line, `b` on the positive side.
local function wallRuns(grid, b): { any }
	local runs = {}
	if b.x0 == math.huge then
		return runs
	end
	for X = b.x0, b.x1 do
		local run = nil
		for z = b.z0, b.z1 - 1 do
			local ra, rb = cell(grid, X - 1, z), cell(grid, X, z)
			if ra ~= rb then
				if run and run.a == ra and run.b == rb and run.to == z then
					run.to = z + 1
				else
					if run then
						table.insert(runs, run)
					end
					run = { axis = "z", line = X, from = z, to = z + 1, a = ra, b = rb, cuts = {} }
				end
			elseif run then
				table.insert(runs, run)
				run = nil
			end
		end
		if run then
			table.insert(runs, run)
		end
	end
	for Z = b.z0, b.z1 do
		local run = nil
		for x = b.x0, b.x1 - 1 do
			local ra, rb = cell(grid, x, Z - 1), cell(grid, x, Z)
			if ra ~= rb then
				if run and run.a == ra and run.b == rb and run.to == x then
					run.to = x + 1
				else
					if run then
						table.insert(runs, run)
					end
					run = { axis = "x", line = Z, from = x, to = x + 1, a = ra, b = rb, cuts = {} }
				end
			elseif run then
				table.insert(runs, run)
				run = nil
			end
		end
		if run then
			table.insert(runs, run)
		end
	end
	return runs
end

-- Finds the run between room `a` and `b` ("out" = outside). `side` picks which wall of
-- room `a` for outside doors and windows (N, S, E, W). The longest match wins.
local function findRun(runs: { any }, a: string, b: string, side: string?): any
	local target = if b == "out" then OUT else b
	local best, bestLen = nil, 0
	for _, run in runs do
		local match = (run.a == a and run.b == target) or (run.b == a and run.a == target)
		if match and side then
			if side == "N" then
				match = run.axis == "x" and run.b == a
			elseif side == "S" then
				match = run.axis == "x" and run.a == a
			elseif side == "W" then
				match = run.axis == "z" and run.b == a
			elseif side == "E" then
				match = run.axis == "z" and run.a == a
			end
		end
		if match and run.to - run.from > bestLen then
			best, bestLen = run, run.to - run.from
		end
	end
	return best
end

-- World CFrame on a run at coordinate `c` along it, at height y, with -Z pointing toward
-- the positive side of the line.
local function runFrame(origin: Vector3, run: any, c: number, y: number): CFrame
	if run.axis == "z" then
		return CFrame.lookAt(origin + V(run.line, y, c), origin + V(run.line + 1, y, c))
	end
	return CFrame.lookAt(origin + V(c, y, run.line), origin + V(c, y, run.line + 1))
end

local function wallStyle(def: any, roomId: string): (Enum.Material, Color3)
	if roomId == OUT then
		local s = WALLS[def.exterior or "Kusam"] or WALLS.Kusam
		return s[1], s[2]
	end
	local r = roomOf(def, roomId)
	local s = WALLS[r.wall or def.wall or "Krem"] or WALLS.Krem
	return s[1], s[2]
end

-- Builds the slabs of one run between two coordinates and heights.
local function slab(shell: Instance, def: any, origin: Vector3, run: any, id: string, p0: number, p1: number, y0: number, y1: number, extendStart: boolean, extendEnd: boolean)
	if p1 - p0 < 0.05 or y1 - y0 < 0.05 then
		return
	end
	local a0 = if extendStart then p0 - T * 2 else p0
	local a1 = if extendEnd then p1 + T * 2 else p1
	local len = a1 - a0
	local mid = (a0 + a1) / 2
	local h = y1 - y0
	local yc = y0 + h / 2
	for sideIndex, roomId in { run.a, run.b } do
		local mat, color = wallStyle(def, roomId)
		local offset = if sideIndex == 1 then -T / 2 else T / 2
		local size, pos
		if run.axis == "z" then
			size = V(T, h, len)
			pos = V(run.line + offset, yc, mid)
		else
			size = V(len, h, T)
			pos = V(mid, yc, run.line + offset)
		end
		local p = newPart(shell, "Dinding", size, CF(origin + pos), color, mat)
		p:SetAttribute("WallId", id)
		CollectionService:AddTag(p, "Wall")
	end
end

-------------------------------------------------------------------------------------------
-- Doors and windows
-------------------------------------------------------------------------------------------
local DOOR_WOOD = C(118, 78, 46)
local FRAME_WOOD = C(70, 44, 26)

local function buildDoor(doorsFolder: Instance, def: any, origin: Vector3, run: any, d: any, c: number, base: number, index: number)
	local w = d.width or HouseBuilder.DOOR_W
	local h = HouseBuilder.DOOR_H
	local model = Instance.new("Model")
	model.Name = "Pintu" .. index
	-- the hinge stands at the low end of the opening, on the wall line
	local hinge = runFrame(origin, run, c - w / 2, base)
	-- in runFrame space -Z points across the wall, so the opening runs along +X/-X:
	-- rebuild a frame whose +X runs along the wall
	local along = if run.axis == "z" then V(0, 0, 1) else V(1, 0, 0)
	local across = if run.axis == "z" then V(1, 0, 0) else V(0, 0, 1)
	local hingePos = hinge.Position
	-- +X runs along the wall, Y up, Z = X cross Y
	local hingeCf = CFrame.fromMatrix(hingePos, along, Vector3.yAxis)
	local panel = newPart(model, "Panel", V(w - 0.15, h - 0.1, 0.3), hingeCf * CF((w - 0.15) / 2 + 0.05, (h - 0.1) / 2, 0), d.color or DOOR_WOOD, Enum.Material.WoodPlanks)
	panel:SetAttribute("Door", true)
	CollectionService:AddTag(panel, "DoorPanel")
	local mod = Instance.new("PathfindingModifier")
	mod.Label = "Door"
	mod.PassThrough = true
	mod.Parent = panel
	-- knobs and a panel inset, welded so they swing with the panel
	local function deco(name: string, size: Vector3, offset: CFrame, color: Color3, mat: Enum.Material?)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = panel.CFrame * offset
		p.Color = color
		p.Material = mat or Enum.Material.SmoothPlastic
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.Parent = model
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = panel
		weld.Part1 = p
		weld.Parent = p
		return p
	end
	local pw = w - 0.15
	for _, s in { -1, 1 } do
		deco("Gagang", V(0.35, 0.15, 0.25), CF(pw / 2 - 0.45, -0.3, s * 0.25), C(181, 148, 72), Enum.Material.Metal)
		deco("Ukir", V(pw - 0.8, h * 0.35, 0.05), CF(0, h * 0.18, s * 0.17), (d.color or DOOR_WOOD):Lerp(Color3.new(0, 0, 0), 0.2), Enum.Material.Wood)
		deco("Ukir2", V(pw - 0.8, h * 0.3, 0.05), CF(0, -h * 0.22, s * 0.17), (d.color or DOOR_WOOD):Lerp(Color3.new(0, 0, 0), 0.2), Enum.Material.Wood)
	end
	if d.number then
		local plate = deco("Nomor", V(0.8, 0.5, 0.05), CF(0, h * 0.32, -0.18), C(240, 236, 220))
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.Parent = plate
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.TextScaled = true
		t.Font = Enum.Font.GothamBold
		t.Text = tostring(d.number)
		t.TextColor3 = C(30, 30, 30)
		t.Parent = gui
		local back = plate:Clone()
		back.Name = "NomorB"
		back.CFrame = panel.CFrame * CF(0, h * 0.32, 0.18) * CFrame.Angles(0, math.pi, 0)
		back.WeldConstraint.Part0 = panel
		back.WeldConstraint.Part1 = back
		back.Parent = model
	end
	if d.cage then
		deco("Gembok", V(0.4, 0.6, 0.5), CF(pw / 2 - 0.35, 0, 0), C(150, 150, 150), Enum.Material.Metal)
		for i = 1, 3 do
			deco("Rantai" .. i, V(0.1, 0.1, 0.5), CF(pw / 2 - 0.35, 0.4 + i * 0.25, 0), C(110, 110, 110), Enum.Material.Metal)
		end
	end
	-- frame
	local frameCf = hingeCf
	newPart(model, "Kusen", V(0.25, h + 0.3, 0.7), frameCf * CF(-0.12, (h + 0.3) / 2, 0), FRAME_WOOD, Enum.Material.Wood)
	newPart(model, "Kusen", V(0.25, h + 0.3, 0.7), frameCf * CF(w + 0.12, (h + 0.3) / 2, 0), FRAME_WOOD, Enum.Material.Wood)
	newPart(model, "Kusen", V(w + 0.5, 0.3, 0.7), frameCf * CF(w / 2, h + 0.15, 0), FRAME_WOOD, Enum.Material.Wood)
	-- interaction target: the panel
	Furniture.interact(model, "Door", "Pintu")
	model.PrimaryPart = panel
	model:SetAttribute("Hinge", hingeCf)
	model:SetAttribute("Width", pw)
	model:SetAttribute("Height", h - 0.1)
	-- swing toward room `a` of the door entry (the side it opens into)
	local intoNegative = (run.a == d.a)
	if d.swing == "out" then
		intoNegative = not intoNegative
	end
	-- a positive turn about the hinge's Y swings the panel toward the hinge's -Z
	local toward = if intoNegative then -across else across
	local sign = if (-hingeCf.ZVector):Dot(toward) > 0 then 1 else -1
	model:SetAttribute("OpenSign", sign)
	model:SetAttribute("A", d.a)
	model:SetAttribute("B", if d.b == "out" then OUT else d.b)
	model:SetAttribute("Exit", d.b == "out")
	model:SetAttribute("Main", d.main == true)
	model:SetAttribute("Cage", d.cage == true)
	model:SetAttribute("Lockable", d.lockable == true)
	model:SetAttribute("Level", d.level or 1)
	model:SetAttribute("Open", false)
	model:SetAttribute("Locked", d.cage == true)
	-- a spot on each side, for ghosts that knock and for players
	local pA = Instance.new("Attachment")
	pA.Name = "SideNeg"
	pA.Parent = panel
	pA.WorldPosition = hingeCf * V(w / 2, 0, 0) - across * 2.2
	local pB = Instance.new("Attachment")
	pB.Name = "SidePos"
	pB.Parent = panel
	pB.WorldPosition = hingeCf * V(w / 2, 0, 0) + across * 2.2
	model.Parent = doorsFolder
	return model
end

local function buildWindow(windowsFolder: Instance, origin: Vector3, run: any, wdef: any, c: number, base: number, sill: number, top: number, index: number)
	local w = wdef.width or 3
	local model = Instance.new("Model")
	model.Name = "Jendela" .. index
	local along = if run.axis == "z" then V(0, 0, 1) else V(1, 0, 0)
	local center = origin + (if run.axis == "z" then V(run.line, base + (sill + top) / 2, c) else V(c, base + (sill + top) / 2, run.line))
	local cf = CFrame.fromMatrix(center, along, Vector3.yAxis)
	local h = top - sill
	local glass = newPart(model, "Kaca", V(w, h, 0.1), cf, C(70, 90, 100), Enum.Material.Glass)
	glass.Transparency = 0.55
	glass.Reflectance = 0.2
	CollectionService:AddTag(glass, "Reflective")
	newPart(model, "Kusen", V(w + 0.4, 0.25, 0.6), cf * CF(0, h / 2 + 0.12, 0), FRAME_WOOD, Enum.Material.Wood)
	newPart(model, "Kusen", V(w + 0.4, 0.25, 0.7), cf * CF(0, -h / 2 - 0.12, 0), FRAME_WOOD, Enum.Material.Wood)
	newPart(model, "Kusen", V(0.25, h, 0.6), cf * CF(-w / 2 - 0.12, 0, 0), FRAME_WOOD, Enum.Material.Wood)
	newPart(model, "Kusen", V(0.25, h, 0.6), cf * CF(w / 2 + 0.12, 0, 0), FRAME_WOOD, Enum.Material.Wood)
	newPart(model, "Kusen", V(0.15, h, 0.3), cf, FRAME_WOOD, Enum.Material.Wood)
	if wdef.bars then
		for i = 1, 5 do
			newPart(model, "Teralis", V(0.12, h, 0.12), cf * CF(-w / 2 + i * w / 6, 0, -0.25), C(40, 40, 42), Enum.Material.Metal)
		end
	end
	model.Parent = windowsFolder
	return model
end

-------------------------------------------------------------------------------------------
-- Stairs: visual steps over an invisible ramp
-------------------------------------------------------------------------------------------
local function buildStairs(parent: Instance, origin: Vector3, def: any, s: any)
	-- a flight rises `rise` (a whole storey by default) starting `y0` above the floor
	local H = s.rise or def.height or 10
	local base = levelBase(def, s.level or 1) + (s.y0 or 0)
	local x0, z0, x1, z1 = s.rect[1], s.rect[2], s.rect[3], s.rect[4]
	local dir = s.dir or "N" -- the direction you walk while going up
	local model = Instance.new("Model")
	model.Name = "Tangga"
	local steps = math.floor(H / 0.75 + 0.5)
	local rise = H / steps
	local wide, long
	if dir == "N" or dir == "S" then
		wide, long = x1 - x0, z1 - z0
	else
		wide, long = z1 - z0, x1 - x0
	end
	local run = long / steps
	local wood = C(120, 80, 48)
	for i = 1, steps do
		local t = (i - 0.5) * run
		local y = base + i * rise - rise / 2
		local pos
		if dir == "N" then
			pos = V((x0 + x1) / 2, y, z1 - t)
		elseif dir == "S" then
			pos = V((x0 + x1) / 2, y, z0 + t)
		elseif dir == "W" then
			pos = V(x1 - t, y, (z0 + z1) / 2)
		else
			pos = V(x0 + t, y, (z0 + z1) / 2)
		end
		local size = if dir == "N" or dir == "S" then V(wide, rise, run) else V(run, rise, wide)
		local step = newPart(model, "Anak", size, CF(origin + pos - V(0, (i - 1) * rise / 2, 0)), wood, Enum.Material.WoodPlanks)
		step.Size = size + V(0, (i - 1) * rise, 0)
		step.CanCollide = false
		step:SetAttribute("Creaky", def.creakyStairs == true)
	end
	-- the ramp the characters actually walk on
	local lowEnd, highEnd
	if dir == "N" then
		lowEnd, highEnd = V((x0 + x1) / 2, base, z1), V((x0 + x1) / 2, base + H, z0)
	elseif dir == "S" then
		lowEnd, highEnd = V((x0 + x1) / 2, base, z0), V((x0 + x1) / 2, base + H, z1)
	elseif dir == "W" then
		lowEnd, highEnd = V(x1, base, (z0 + z1) / 2), V(x0, base + H, (z0 + z1) / 2)
	else
		lowEnd, highEnd = V(x0, base, (z0 + z1) / 2), V(x1, base + H, (z0 + z1) / 2)
	end
	local length = (highEnd - lowEnd).Magnitude
	local mid = (lowEnd + highEnd) / 2
	local ramp = newPart(model, "Ramp", V(wide, 0.4, length), CFrame.lookAt(origin + mid, origin + highEnd) * CF(0, -0.2, 0), wood)
	ramp.Transparency = 1
	ramp:SetAttribute("Creaky", def.creakyStairs == true)
	CollectionService:AddTag(ramp, "Stairs")
	-- side rails
	for _, side in { -1, 1 } do
		local rail = newPart(model, "Pegangan", V(0.2, 0.2, length), CFrame.lookAt(origin + mid, origin + highEnd) * CF(side * (wide / 2 - 0.15), 3, 0), C(80, 52, 30), Enum.Material.Wood)
		rail.CanCollide = false
	end
	model.Parent = parent
	return model
end

-------------------------------------------------------------------------------------------
-- Build
-------------------------------------------------------------------------------------------
function HouseBuilder.build(def: any, parent: Instance): Model
	local origin: Vector3 = def.origin
	local H = def.height or 10
	local model = Instance.new("Model")
	model.Name = def.id
	model:SetAttribute("House", def.id)
	local shell = folder(model, "Shell")
	local doorsF = folder(model, "Doors")
	local windowsF = folder(model, "Windows")
	local furnF = folder(model, "Furniture")
	local lampsF = folder(model, "Lamps")
	folder(model, "Loot")
	folder(model, "Ghosts")
	local pointsF = folder(model, "Points")
	local outsideF = folder(model, "Exterior")

	local levels = 1
	for _, r in def.rooms do
		levels = math.max(levels, r.level or 1)
	end

	local doorIndex, windowIndex = 0, 0
	for level = 1, levels do
		local base = levelBase(def, level)
		local grid, bounds = rasterize(def, level)
		local runs = wallRuns(grid, bounds)
		for _, d in def.doors do
			if (d.level or roomOf(def, d.a).level or 1) == level then
				local run = findRun(runs, d.a, d.b, d.side)
				assert(run, `house {def.id}: no wall between {d.a} and {d.b}`)
				local w = d.width or HouseBuilder.DOOR_W
				local c = d.at or (run.from + run.to) / 2
				c = math.clamp(c, run.from + w / 2 + 0.5, run.to - w / 2 - 0.5)
				table.insert(run.cuts, { from = c - w / 2, to = c + w / 2, bottom = 0, top = HouseBuilder.DOOR_H + 0.3 })
				if d.arch then
					-- an open doorway with a frame but no panel
					local along = if run.axis == "z" then V(0, 0, 1) else V(1, 0, 0)
					local hingePos = runFrame(origin, run, c - w / 2, base).Position
					local frameCf = CFrame.fromMatrix(hingePos, along, Vector3.yAxis)
					local h = HouseBuilder.DOOR_H
					newPart(shell, "Kusen", V(0.25, h + 0.3, 0.7), frameCf * CF(-0.12, (h + 0.3) / 2, 0), FRAME_WOOD, Enum.Material.Wood)
					newPart(shell, "Kusen", V(0.25, h + 0.3, 0.7), frameCf * CF(w + 0.12, (h + 0.3) / 2, 0), FRAME_WOOD, Enum.Material.Wood)
					newPart(shell, "Kusen", V(w + 0.5, 0.3, 0.7), frameCf * CF(w / 2, h + 0.15, 0), FRAME_WOOD, Enum.Material.Wood)
				else
					doorIndex += 1
					local copy = table.clone(d)
					copy.level = level
					buildDoor(doorsF, def, origin, run, copy, c, base, doorIndex)
				end
			end
		end
		for _, wdef in def.windows or {} do
			if (roomOf(def, wdef.room).level or 1) == level then
				local run = findRun(runs, wdef.room, "out", wdef.side)
				assert(run, `house {def.id}: no outer {wdef.side} wall for window in {wdef.room}`)
				local w = wdef.width or 3
				local c = wdef.at or (run.from + run.to) / 2
				c = math.clamp(c, run.from + w / 2 + 0.6, run.to - w / 2 - 0.6)
				local sill, top = wdef.sill or 3, wdef.top or 7
				table.insert(run.cuts, { from = c - w / 2, to = c + w / 2, bottom = sill, top = top })
				windowIndex += 1
				buildWindow(windowsF, origin, run, wdef, c, base, sill, top, windowIndex)
			end
		end
		for i, run in runs do
			table.sort(run.cuts, function(x, y)
				return x.from < y.from
			end)
			local id = `L{level}R{i}`
			local cursor = run.from
			for _, cut in run.cuts do
				slab(shell, def, origin, run, id, cursor, cut.from, base, base + H, cursor == run.from, false)
				slab(shell, def, origin, run, id, cut.from, cut.to, base, base + cut.bottom, false, false)
				slab(shell, def, origin, run, id, cut.from, cut.to, base + cut.top, base + H, false, false)
				cursor = cut.to
			end
			slab(shell, def, origin, run, id, cursor, run.to, base, base + H, cursor == run.from, true)
		end
	end

	-- floors, ceilings, lamps
	for _, r in def.rooms do
		local level = r.level or 1
		local base = levelBase(def, level)
		local x0, z0, x1, z1 = r.rect[1], r.rect[2], r.rect[3], r.rect[4]
		local w, d = x1 - x0, z1 - z0
		local center = origin + V((x0 + x1) / 2, base, (z0 + z1) / 2)
		if not r.noFloor then
			local style = FLOORS[r.floor or "Ubin"] or FLOORS.Ubin
			local thick = if level == 1 then 1 else 0.2
			-- `floorRects` floors only parts of the room (a stair landing over a stairwell)
			for _, fr in r.floorRects or { r.rect } do
				local fw, fd = fr[3] - fr[1], fr[4] - fr[2]
				local fc = origin + V((fr[1] + fr[3]) / 2, base, (fr[2] + fr[4]) / 2)
				local f = newPart(shell, "Lantai", V(fw, thick, fd), CF(fc - V(0, thick / 2, 0)), r.floorColor or style[2], style[1])
				f:SetAttribute("Room", r.id)
				f:SetAttribute("WallId", "F" .. r.id)
				CollectionService:AddTag(f, "Wall")
				CollectionService:AddTag(f, "Floor")
			end
		end
		if not r.outdoor and not r.noCeiling then
			local c = newPart(shell, "Plafon", V(w, 0.8, d), CF(center + V(0, H - 0.6, 0)), r.ceilingColor or C(200, 196, 184), Enum.Material.Plaster)
			c:SetAttribute("WallId", "C" .. r.id)
			CollectionService:AddTag(c, "Wall")
		end
		if r.lamp ~= false and not r.outdoor then
			local lamp = Furniture.Bohlam(CF(center + V(0, H - 1, 0)))
			lamp.Name = "Bohlam_" .. r.id
			lamp:SetAttribute("Room", r.id)
			lamp.Parent = lampsF
		end
	end

	for _, s in def.stairs or {} do
		buildStairs(shell, origin, def, s)
	end
	-- half-landings between two flights
	for _, l in def.landings or {} do
		local fr = l.rect
		local y = levelBase(def, l.level or 1) + l.y
		local slabPart = newPart(shell, "Lantai", V(fr[3] - fr[1], 0.4, fr[4] - fr[2]), CF(origin + V((fr[1] + fr[3]) / 2, y - 0.2, (fr[2] + fr[4]) / 2)), C(120, 80, 48), Enum.Material.WoodPlanks)
		slabPart:SetAttribute("Landing", true)
	end

	-- roof
	for _, roof in def.roofs or {} do
		local x0, z0, x1, z1 = roof.rect[1] - 1.5, roof.rect[2] - 1.5, roof.rect[3] + 1.5, roof.rect[4] + 1.5
		local y = roof.y or H * levels
		local color = roof.color or C(150, 70, 50)
		if roof.flat then
			newPart(outsideF, "Atap", V(x1 - x0, 1, z1 - z0), CF(origin + V((x0 + x1) / 2, y + 0.5, (z0 + z1) / 2)), C(120, 118, 112), Enum.Material.Concrete)
		else
			local rise = roof.rise or 5
			local w, d = x1 - x0, z1 - z0
			-- ridge along X: two wedges sloping to north and south
			local half = d / 2
			for _, s in { -1, 1 } do
				local wedge = Instance.new("WedgePart")
				wedge.Name = "Atap"
				wedge.Anchored = true
				wedge.Size = V(w, rise, half)
				wedge.Color = color
				wedge.Material = Enum.Material.ClayRoofTiles
				local cz = (z0 + z1) / 2 + s * half / 2
				wedge.CFrame = CF(origin + V((x0 + x1) / 2, y + rise / 2, cz)) * CFrame.Angles(0, if s > 0 then 0 else math.pi, 0)
				wedge.Parent = outsideF
			end
		end
	end

	-- furniture
	for i, f in def.furniture or {} do
		local level = f.level or (f.room and roomOf(def, f.room).level) or 1
		local base = levelBase(def, level)
		local yaw = YAW[f.face or "N"] or 0
		local cf = CF(origin + V(f.at[1], base + (f.y or 0), f.at[2])) * CFrame.Angles(0, yaw, 0)
		local builder = (Furniture :: any)[f.kind]
		assert(builder, `house {def.id}: unknown furniture {f.kind}`)
		local m = builder(cf, f.opts)
		m:SetAttribute("Room", f.room)
		m:SetAttribute("Index", i)
		m.Parent = furnF
	end

	-- wall pieces (photos, calendars, clocks, fuse box) on a room's inner wall
	for i, wp in def.wallItems or {} do
		local r = roomOf(def, wp.room)
		local base = levelBase(def, r.level or 1)
		local x0, z0, x1, z1 = r.rect[1], r.rect[2], r.rect[3], r.rect[4]
		local y = base + (wp.y or 5)
		local pos, face
		if wp.side == "N" then
			pos, face = V(wp.at, y, z0 + T), "S"
		elseif wp.side == "S" then
			pos, face = V(wp.at, y, z1 - T), "N"
		elseif wp.side == "W" then
			pos, face = V(x0 + T, y, wp.at), "E"
		else
			pos, face = V(x1 - T, y, wp.at), "W"
		end
		-- `face` is the direction the piece looks into the room
		local look = ({ N = V(0, 0, -1), S = V(0, 0, 1), E = V(1, 0, 0), W = V(-1, 0, 0) })[face]
		local cf = CFrame.lookAt(origin + pos, origin + pos + look)
		local builder = (Furniture :: any)[wp.kind]
		local m = builder(cf, wp.opts)
		m:SetAttribute("Room", wp.room)
		m:SetAttribute("Index", 1000 + i)
		m.Parent = furnF
	end

	-- explicit loot spots, Pusaka spots and named points live on one invisible anchor
	local anchor = newPart(pointsF, "Anchor", V(1, 1, 1), CF(origin), C(255, 0, 255))
	anchor.Transparency = 1
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	for _, l in def.loot or {} do
		local r = roomOf(def, l.room)
		local base = levelBase(def, r.level or 1)
		local a = Instance.new("Attachment")
		a.Name = "LootSpot"
		a.Parent = anchor
		a.WorldPosition = origin + V(l.at[1], base + (l.at[3] and l.at[2] or 0), l.at[3] or l.at[2])
		a:SetAttribute("Classes", l.classes or "Langka")
		a:SetAttribute("Room", l.room)
	end
	for _, p in def.pusaka or {} do
		local r = roomOf(def, p.room)
		local base = levelBase(def, r.level or 1)
		local a = Instance.new("Attachment")
		a.Name = "PusakaSpot"
		a.Parent = anchor
		a.WorldCFrame = CF(origin + V(p.at[1], base + (p.y or 0), p.at[2])) * CFrame.Angles(0, YAW[p.face or "N"] or 0, 0)
		a:SetAttribute("Room", p.room)
		a:SetAttribute("Surface", p.surface)
	end
	for name, p in def.points or {} do
		local level = p.level or 1
		local a = Instance.new("Attachment")
		a.Name = name
		a.Parent = anchor
		a.WorldCFrame = CF(origin + V(p.at[1], levelBase(def, level) + (p.y or 0), p.at[2])) * CFrame.Angles(0, YAW[p.face or "N"] or 0, 0)
	end

	if def.exteriorBuild then
		def.exteriorBuild(outsideF, origin)
	end

	model.Parent = parent
	return model
end

-------------------------------------------------------------------------------------------
-- Index: everything the night needs, from the data plus the built instances
-------------------------------------------------------------------------------------------
function HouseBuilder.index(def: any, model: Model): any
	local origin: Vector3 = def.origin
	local H = def.height or 10
	local house = {
		id = def.id,
		def = def,
		model = model,
		origin = origin,
		height = H,
		grids = {},
		rooms = {},
		doors = {},
		hides = {},
		lootSpots = {},
		pusakaSpots = {},
		lamps = {},
		points = {},
		photos = {},
		clocks = {},
		mirrors = {},
		reflective = {},
		hatches = {},
		fuse = nil,
		cage = nil,
		exits = {},
		levels = 1,
	}
	for _, r in def.rooms do
		house.levels = math.max(house.levels, r.level or 1)
		local level = r.level or 1
		local base = levelBase(def, level)
		house.rooms[r.id] = {
			id = r.id,
			name = r.name,
			level = level,
			rect = r.rect,
			outdoor = r.outdoor,
			center = origin + V((r.rect[1] + r.rect[3]) / 2, base, (r.rect[2] + r.rect[4]) / 2),
			doors = {},
			hides = {},
			spots = {},
		}
	end
	for level = 1, house.levels do
		house.grids[level] = (rasterize(def, level))
	end
	for _, d in model.Doors:GetChildren() do
		local entry = {
			model = d,
			panel = d.PrimaryPart,
			a = d:GetAttribute("A"),
			b = d:GetAttribute("B"),
			exit = d:GetAttribute("Exit"),
			main = d:GetAttribute("Main"),
			cage = d:GetAttribute("Cage"),
			lockable = d:GetAttribute("Lockable"),
		}
		table.insert(house.doors, entry)
		for _, id in { entry.a, entry.b } do
			if house.rooms[id] then
				table.insert(house.rooms[id].doors, entry)
			end
		end
		if entry.exit then
			table.insert(house.exits, entry)
		end
		if entry.cage then
			house.cage = entry
		end
	end
	for _, f in model.Furniture:GetChildren() do
		if f:GetAttribute("Kind") == "Hide" then
			table.insert(house.hides, f)
			local room = house.rooms[f:GetAttribute("Room")]
			if room then
				table.insert(room.hides, f)
			end
		elseif f:GetAttribute("Kind") == "Fuse" then
			house.fuse = f
		end
		if CollectionService:HasTag(f, "Photo") then
			table.insert(house.photos, f)
		end
		if CollectionService:HasTag(f, "WallClock") then
			table.insert(house.clocks, f)
		end
		if CollectionService:HasTag(f, "Hatch") then
			table.insert(house.hatches, f)
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("Attachment") then
			if d.Name == "LootSpot" then
				local roomId = d:GetAttribute("Room")
				if not roomId then
					local f = d:FindFirstAncestorWhichIsA("Model")
					roomId = f and f:GetAttribute("Room")
				end
				local entry = { pos = d.WorldPosition, classes = string.split(d:GetAttribute("Classes") or "Rongsok", ","), room = roomId }
				table.insert(house.lootSpots, entry)
			elseif d.Name == "PusakaSpot" then
				table.insert(house.pusakaSpots, { cf = d.WorldCFrame, room = d:GetAttribute("Room"), surface = d:GetAttribute("Surface") })
			elseif d.Parent and d.Parent.Name == "Anchor" then
				house.points[d.Name] = d.WorldCFrame
			end
		elseif d:IsA("BasePart") then
			if CollectionService:HasTag(d, "HouseLamp") then
				table.insert(house.lamps, d)
			elseif CollectionService:HasTag(d, "Mirror") then
				table.insert(house.mirrors, d)
			elseif CollectionService:HasTag(d, "Reflective") then
				table.insert(house.reflective, d)
			end
		end
	end
	return house
end

-- Room id at a world position (nil outside the house).
function HouseBuilder.roomAt(house: any, pos: Vector3): string?
	local rel = pos - house.origin
	local level = math.clamp(math.floor((rel.Y + 1) / house.height) + 1, 1, house.levels)
	local grid = house.grids[level]
	local col = grid and grid[math.floor(rel.X)]
	local id = col and col[math.floor(rel.Z)]
	return id
end

return HouseBuilder
