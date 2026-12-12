-- 02_BuildShellAndCorridors.luau
-- Builds all 20 Rooms (R01-R20), 17 connecting Corridors (18-26 studs wide), tunnel vaults,
-- room signage, core lighting, and 460x360 Mount Inunaki mountain/pine framing.

local Workspace = game:GetService('Workspace')
local root = Workspace:WaitForChild('InunakiComplex')
local sectorsFolder = root:WaitForChild('Sectors')
local roomsFolder = root:WaitForChild('Rooms')
local corridorsFolder = root:WaitForChild('Corridors')
local envFolder = root:WaitForChild('Environment')

-- Clear prior build cleanly for idempotent reruns
for _, f in ipairs({ roomsFolder, corridorsFolder, envFolder }) do
	for _, c in ipairs(f:GetChildren()) do c:Destroy() end
end
for _, sec in ipairs(sectorsFolder:GetChildren()) do
	for _, c in ipairs(sec:GetChildren()) do c:Destroy() end
end

local partCount = 0
local function makePart(parent, name, size, cf, col, mat, props)
	local p = Instance.new('Part')
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = col
	p.Material = mat
	if props then
		for k, v in pairs(props) do p[k] = v end
	end
	p.Parent = parent
	partCount += 1
	return p
end

local function addLight(parent, pos, col, bright, range, shadows, invisible)
	local fix = makePart(parent, 'LightFixture', Vector3.new(3.2, 0.32, 1.0), CFrame.new(pos), col, Enum.Material.Neon, { Transparency = invisible and 1 or 0, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	local pl = Instance.new('PointLight')
	pl.Color = col
	pl.Brightness = bright
	pl.Range = range
	pl.Shadows = shadows or false
	pl.Parent = fix
	return fix
end

local function addTunnelRibs(parent, x1, x2, z1, z2, h, axis)
	local ribCol = Color3.fromRGB(58, 60, 58)
	if axis == 'X' then
		local zSpan = z2 - z1
		for x = x1 + 8, x2 - 8, 16 do
			-- Upper overhead beam + angled haunches (keeps >= 12 stud clearance and full floor width!)
			makePart(parent, 'TunnelRibTop', Vector3.new(1.2, 1.0, zSpan - 1.4), CFrame.new(x, h - 0.55, (z1 + z2)/2), ribCol, Enum.Material.Concrete, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
			makePart(parent, 'TunnelHaunchN', Vector3.new(1.1, 3.2, 1.4), CFrame.new(x, h - 1.6, z1 + 1.4) * CFrame.Angles(math.rad(-35), 0, 0), ribCol, Enum.Material.Concrete, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
			makePart(parent, 'TunnelHaunchS', Vector3.new(1.1, 3.2, 1.4), CFrame.new(x, h - 1.6, z2 - 1.4) * CFrame.Angles(math.rad(35), 0, 0), ribCol, Enum.Material.Concrete, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
		end
	else
		local xSpan = x2 - x1
		for z = z1 + 8, z2 - 8, 18 do
			makePart(parent, 'TunnelRibTop', Vector3.new(xSpan - 1.4, 1.0, 1.2), CFrame.new((x1 + x2)/2, h - 0.55, z), ribCol, Enum.Material.Concrete, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
			makePart(parent, 'TunnelHaunchW', Vector3.new(1.4, 3.2, 1.1), CFrame.new(x1 + 1.4, h - 1.6, z) * CFrame.Angles(0, 0, math.rad(35)), ribCol, Enum.Material.Concrete, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
			makePart(parent, 'TunnelHaunchE', Vector3.new(1.4, 3.2, 1.1), CFrame.new(x2 - 1.4, h - 1.6, z) * CFrame.Angles(0, 0, math.rad(-35)), ribCol, Enum.Material.Concrete, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
		end
	end
end

local function addRoomPlaque(parent, cx, cz, h, outdoor, roomId, title)
	if outdoor then
		-- Ground-anchored signpost at corner edge so it never floats or clips sign text
		local sx, sz = cx - 10, cz + 10
		makePart(parent, 'SignPostL_' .. roomId, Vector3.new(0.45, 5.5, 0.45), CFrame.new(sx - 2.95, 2.75, sz), Color3.fromRGB(54, 40, 30), Enum.Material.Wood, { CanCollide = false, CastShadow = false })
		makePart(parent, 'SignPostR_' .. roomId, Vector3.new(0.45, 5.5, 0.45), CFrame.new(sx + 2.95, 2.75, sz), Color3.fromRGB(54, 40, 30), Enum.Material.Wood, { CanCollide = false, CastShadow = false })
		local board = makePart(parent, 'Sign_' .. roomId, Vector3.new(5.6, 2.1, 0.3), CFrame.new(sx, 4.6, sz), Color3.fromRGB(36, 28, 22), Enum.Material.Wood, { CanCollide = false, CastShadow = false })
		for _, f in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local sg = Instance.new('SurfaceGui'); sg.Face = f; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 40; sg.Parent = board
			local bg = Instance.new('Frame'); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = Color3.fromRGB(30, 24, 20); bg.BorderSizePixel = 2; bg.BorderColor3 = Color3.fromRGB(165, 130, 72); bg.Parent = sg
			local lbl = Instance.new('TextLabel'); lbl.Size = UDim2.fromScale(0.94, 0.9); lbl.Position = UDim2.fromScale(0.03, 0.05); lbl.BackgroundTransparency = 1; lbl.Text = roomId .. '\n' .. title; lbl.TextColor3 = Color3.fromRGB(238, 228, 204); lbl.TextScaled = true; lbl.Font = Enum.Font.GothamBold; lbl.Parent = bg
		end
	else
		-- Ceiling-hung Japanese industrial tunnel sign (rods firmly anchored to ceiling Y=h)
		local boardY = h - 1.8
		makePart(parent, 'SignRodL_' .. roomId, Vector3.new(0.18, 1.8, 0.18), CFrame.new(cx - 2.2, h - 0.9, cz), Color3.fromRGB(48, 50, 54), Enum.Material.Metal, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
		makePart(parent, 'SignRodR_' .. roomId, Vector3.new(0.18, 1.8, 0.18), CFrame.new(cx + 2.2, h - 0.9, cz), Color3.fromRGB(48, 50, 54), Enum.Material.Metal, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
		local board = makePart(parent, 'Sign_' .. roomId, Vector3.new(5.8, 1.5, 0.25), CFrame.new(cx, boardY, cz), Color3.fromRGB(26, 28, 32), Enum.Material.Metal, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
		for _, f in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local sg = Instance.new('SurfaceGui'); sg.Face = f; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 40; sg.Parent = board
			local bg = Instance.new('Frame'); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = Color3.fromRGB(20, 24, 28); bg.BorderSizePixel = 2; bg.BorderColor3 = Color3.fromRGB(185, 148, 72); bg.Parent = sg
			local lbl = Instance.new('TextLabel'); lbl.Size = UDim2.fromScale(0.95, 0.9); lbl.Position = UDim2.fromScale(0.025, 0.05); lbl.BackgroundTransparency = 1; lbl.Text = roomId .. ' — ' .. title; lbl.TextColor3 = Color3.fromRGB(240, 234, 212); lbl.TextScaled = true; lbl.Font = Enum.Font.GothamBold; lbl.Parent = bg
		end
	end
end

-- Deep bedrock sub-floor (strictly below Y=-2 so zero z-fighting with room floors)
makePart(envFolder, 'BedrockSubfloor', Vector3.new(500, 4, 400), CFrame.new(0, -5, 0), Color3.fromRGB(24, 26, 28), Enum.Material.Basalt, { CastShadow = false })

-- Exterior perimeter mountain rock walls bounding the 460x360 complex (X in [-230,230], Z in [-180,180])
local mountainCol = Color3.fromRGB(36, 40, 38)
-- West mountain wall
makePart(envFolder, 'MountainWall_W', Vector3.new(24, 58, 390), CFrame.new(-240, 22, 0), mountainCol, Enum.Material.Rock, { CastShadow = false })
-- East mountain wall
makePart(envFolder, 'MountainWall_E', Vector3.new(24, 58, 390), CFrame.new(236, 22, 0), mountainCol, Enum.Material.Rock, { CastShadow = false })
-- South mountain ridge
makePart(envFolder, 'MountainWall_S', Vector3.new(480, 54, 24), CFrame.new(0, 20, 186), mountainCol, Enum.Material.Rock, { CastShadow = false })
-- North ridge (leaves dramatic open valley cliff view directly north of R20 at X in [100..158], Z < -144!)
makePart(envFolder, 'MountainWall_N_West', Vector3.new(330, 56, 24), CFrame.new(-68, 21, -186), mountainCol, Enum.Material.Rock, { CastShadow = false })
makePart(envFolder, 'MountainWall_N_East', Vector3.new(90, 56, 24), CFrame.new(203, 21, -186), mountainCol, Enum.Material.Rock, { CastShadow = false })
-- Deep Misty North Canyon Floor below R20 Cliff
makePart(envFolder, 'NorthValleyFloor', Vector3.new(260, 6, 180), CFrame.new(128, -42, -230), Color3.fromRGB(24, 34, 28), Enum.Material.Grass, { CastShadow = false })
makePart(envFolder, 'NorthCliffDropFace', Vector3.new(80, 44, 8), CFrame.new(129, -22, -148), Color3.fromRGB(44, 46, 44), Enum.Material.Rock, { CastShadow = false })

-- Stylized Japanese cedar/pine trees around outdoor mountain edges & valley
local function makePineTree(parent, x, y, z, scale)
	local s = scale or 1
	makePart(parent, 'PineTrunk', Vector3.new(1.6*s, 10*s, 1.6*s), CFrame.new(x, y + 5*s, z), Color3.fromRGB(58, 42, 30), Enum.Material.Wood, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	for tier = 1, 3 do
		local w = (10 - tier * 2.2) * s
		local h = 5.5 * s
		local ty = y + (7.5 + (tier - 1) * 4.2) * s
		makePart(parent, 'PineCanopy', Vector3.new(w, h, w), CFrame.new(x, ty, z) * CFrame.Angles(0, math.rad(tier * 25), 0), Color3.fromRGB(24, 42, 28), Enum.Material.Grass, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	end
end
local pineCoords = {
	-- West / Sector A-B hillside
	{-222, 0, 12, 1.2}, {-222, 0, -14, 1.4}, {-208, 0, -24, 1.3}, {-184, 0, -20, 1.2}, {-162, 0, -18, 1.3},
	{-222, 0, 126, 1.2}, {-196, 0, 132, 1.3}, {-160, 0, 128, 1.1},
	-- Sector D forest behind R14 Shinto Shrine
	{190, 0, 14, 1.3}, {192, 0, 32, 1.4}, {190, 0, 50, 1.2}, {172, 0, 62, 1.3}, {154, 0, -4, 1.3}, {178, 0, -6, 1.4},
	-- Sector E ridge framing R17/R19/R18
	{198, 0, -32, 1.4}, {204, 0, -64, 1.3}, {192, 0, -104, 1.4}, {174, 0, -130, 1.3},
	{72, 0, -118, 1.3}, {74, 0, -90, 1.2}, {74, 0, -144, 1.4},
	-- Deep North Valley pines below R20 cliff
	{82, -39, -172, 1.8}, {108, -39, -188, 2.0}, {136, -39, -178, 1.9}, {164, -39, -186, 2.1}, {122, -39, -214, 2.2}, {92, -39, -208, 1.9},
}
for _, tc in ipairs(pineCoords) do makePineTree(envFolder, tc[1], tc[2], tc[3], tc[4]) end

-- === R01: Pos Jaga Utama (SectorA, 28x24x14) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R01'
	rm:SetAttribute('RoomId', 'R01')
	rm:SetAttribute('RoomName', "Pos Jaga Utama")
	rm:SetAttribute('Sector', 'SectorA')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R01'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorA')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R01', Vector3.new(28, 2, 24), CFrame.new(-130.0, -1, 64.0), Color3.fromRGB(62,64,60), Enum.Material.Concrete)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(-130.0, 0.5, 64.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R01', Vector3.new(28, 1.5, 24), CFrame.new(-130.0, 14.75, 64.0), Color3.fromRGB(74,74,70), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(2.0, 14, 0.6), CFrame.new(-143.0, 7.0, 52.3), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Wall_1', Vector3.new(2.0, 14, 0.6), CFrame.new(-129.0, 7.0, 52.3), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Wall_2', Vector3.new(2.0, 14, 0.6), CFrame.new(-117.0, 7.0, 52.3), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Lintel_3', Vector3.new(12.0, 2.0, 0.6), CFrame.new(-136.0, 13.0, 52.3), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Wall_4', Vector3.new(10.0, 3.5, 0.6), CFrame.new(-123.0, 1.75, 52.3), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Lintel_5', Vector3.new(10.0, 4.5, 0.6), CFrame.new(-123.0, 11.75, 52.3), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Wall_6', Vector3.new(10.0, 14, 0.6), CFrame.new(-139.0, 7.0, 75.7), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Wall_7', Vector3.new(6.0, 14, 0.6), CFrame.new(-119.0, 7.0, 75.7), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Lintel_8', Vector3.new(12.0, 4.0, 0.6), CFrame.new(-128.0, 12.0, 75.7), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Wall_9', Vector3.new(0.6, 14, 5.4), CFrame.new(-143.7, 7.0, 55.3), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Wall_10', Vector3.new(0.6, 14, 5.4), CFrame.new(-143.7, 7.0, 72.7), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Lintel_11', Vector3.new(0.6, 2.0, 12.0), CFrame.new(-143.7, 13.0, 64.0), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	makePart(arch, 'Wall_12', Vector3.new(0.6, 14, 22.8), CFrame.new(-116.3, 7.0, 64.0), Color3.fromRGB(88,86,78), Enum.Material.Concrete)
	addLight(lights, Vector3.new(-130.0, 13.84, 64.0), Color3.fromRGB(255,224,175), 1.6, 26, true, false)
	addRoomPlaque(arch, -130.0, 64.0, 14, false, 'R01', "Pos Jaga Utama")
end

-- === R02: Gerbang Palang & Pos Pom Bensin Tua (SectorA, 56x40x20) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R02'
	rm:SetAttribute('RoomId', 'R02')
	rm:SetAttribute('RoomName', "Gerbang Palang & Pos Pom Bensin Tua")
	rm:SetAttribute('Sector', 'SectorA')
	rm:SetAttribute('Outdoor', true)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R02'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorA')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R02', Vector3.new(56, 2, 40), CFrame.new(-172.0, -1, 72.0), Color3.fromRGB(38,40,44), Enum.Material.Asphalt)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(-172.0, 0.5, 72.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	addLight(lights, Vector3.new(-172.0, 14, 72.0), Color3.fromRGB(195,232,245), 1.2, 36, false, true)
	addRoomPlaque(arch, -172.0, 72.0, 20, true, 'R02', "Gerbang Palang & Pos Pom Bensin Tua")
end

-- === R03: Ruang Istirahat & Mess Petugas (SectorA, 24x20x12) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R03'
	rm:SetAttribute('RoomId', 'R03')
	rm:SetAttribute('RoomName', "Ruang Istirahat & Mess Petugas")
	rm:SetAttribute('Sector', 'SectorA')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R03'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorA')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R03', Vector3.new(24, 2, 20), CFrame.new(-128.0, -1, 86.0), Color3.fromRGB(74,58,46), Enum.Material.WoodPlanks)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(-128.0, 0.5, 86.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R03', Vector3.new(24, 1.5, 20), CFrame.new(-128.0, 12.75, 86.0), Color3.fromRGB(78,76,70), Enum.Material.Plaster, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(6.0, 12, 0.6), CFrame.new(-137.0, 6.0, 76.3), Color3.fromRGB(96,92,82), Enum.Material.Plaster)
	makePart(arch, 'Wall_1', Vector3.new(6.0, 12, 0.6), CFrame.new(-119.0, 6.0, 76.3), Color3.fromRGB(96,92,82), Enum.Material.Plaster)
	makePart(arch, 'Lintel_2', Vector3.new(12.0, 2.0, 0.6), CFrame.new(-128.0, 11.0, 76.3), Color3.fromRGB(96,92,82), Enum.Material.Plaster)
	makePart(arch, 'Wall_3', Vector3.new(24, 12, 0.6), CFrame.new(-128.0, 6.0, 95.7), Color3.fromRGB(96,92,82), Enum.Material.Plaster)
	makePart(arch, 'Wall_4', Vector3.new(0.6, 12, 18.8), CFrame.new(-139.7, 6.0, 86.0), Color3.fromRGB(96,92,82), Enum.Material.Plaster)
	makePart(arch, 'Wall_5', Vector3.new(0.6, 12, 18.8), CFrame.new(-116.3, 6.0, 86.0), Color3.fromRGB(96,92,82), Enum.Material.Plaster)
	addLight(lights, Vector3.new(-128.0, 11.84, 86.0), Color3.fromRGB(255,210,155), 1.3, 22, true, false)
	addRoomPlaque(arch, -128.0, 86.0, 12, false, 'R03', "Ruang Istirahat & Mess Petugas")
end

-- === R04: Gudang Genset & Bengkel Peralatan (SectorA, 32x28x16) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R04'
	rm:SetAttribute('RoomId', 'R04')
	rm:SetAttribute('RoomName', "Gudang Genset & Bengkel Peralatan")
	rm:SetAttribute('Sector', 'SectorA')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R04'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorA')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R04', Vector3.new(32, 2, 28), CFrame.new(-172.0, -1, 106.0), Color3.fromRGB(56,56,54), Enum.Material.Concrete)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(-172.0, 0.5, 106.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R04', Vector3.new(32, 1.5, 28), CFrame.new(-172.0, 16.75, 106.0), Color3.fromRGB(60,62,64), Enum.Material.DiamondPlate, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(10.0, 16, 0.6), CFrame.new(-183.0, 8.0, 92.3), Color3.fromRGB(78,72,64), Enum.Material.CorrodedMetal)
	makePart(arch, 'Wall_1', Vector3.new(10.0, 16, 0.6), CFrame.new(-161.0, 8.0, 92.3), Color3.fromRGB(78,72,64), Enum.Material.CorrodedMetal)
	makePart(arch, 'Lintel_2', Vector3.new(12.0, 2.0, 0.6), CFrame.new(-172.0, 15.0, 92.3), Color3.fromRGB(78,72,64), Enum.Material.CorrodedMetal)
	makePart(arch, 'Wall_3', Vector3.new(32, 16, 0.6), CFrame.new(-172.0, 8.0, 119.7), Color3.fromRGB(78,72,64), Enum.Material.CorrodedMetal)
	makePart(arch, 'Wall_4', Vector3.new(0.6, 16, 3.4), CFrame.new(-187.7, 8.0, 94.3), Color3.fromRGB(78,72,64), Enum.Material.CorrodedMetal)
	makePart(arch, 'Wall_5', Vector3.new(0.6, 16, 3.4), CFrame.new(-187.7, 8.0, 117.7), Color3.fromRGB(78,72,64), Enum.Material.CorrodedMetal)
	makePart(arch, 'Lintel_6', Vector3.new(0.6, 2.0, 20.0), CFrame.new(-187.7, 15.0, 106.0), Color3.fromRGB(78,72,64), Enum.Material.CorrodedMetal)
	makePart(arch, 'Wall_7', Vector3.new(0.6, 16, 26.8), CFrame.new(-156.3, 8.0, 106.0), Color3.fromRGB(78,72,64), Enum.Material.CorrodedMetal)
	addLight(lights, Vector3.new(-172.0, 15.84, 106.0), Color3.fromRGB(255,198,130), 1.4, 28, true, false)
	addRoomPlaque(arch, -172.0, 106.0, 16, false, 'R04', "Gudang Genset & Bengkel Peralatan")
end

-- === R05: Pelataran Mulut Terowongan & Rambu Larangan (SectorB, 64x44x24) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R05'
	rm:SetAttribute('RoomId', 'R05')
	rm:SetAttribute('RoomName', "Pelataran Mulut Terowongan & Rambu Larangan")
	rm:SetAttribute('Sector', 'SectorB')
	rm:SetAttribute('Outdoor', true)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R05'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorB')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R05', Vector3.new(64, 2, 44), CFrame.new(-160.0, -1, 30.0), Color3.fromRGB(40,42,46), Enum.Material.Asphalt)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(-160.0, 0.5, 30.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'OuterBorder_0', Vector3.new(64, 14.0, 1.2), CFrame.new(-160.0, 7.0, 7.4), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	addLight(lights, Vector3.new(-160.0, 14, 30.0), Color3.fromRGB(255,196,128), 1.3, 42, false, true)
	addRoomPlaque(arch, -160.0, 30.0, 24, true, 'R05', "Pelataran Mulut Terowongan & Rambu Larangan")
end

-- === R06: Koridor Terowongan Barat - Segmen 1 (SectorB, 90x26x18) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R06'
	rm:SetAttribute('RoomId', 'R06')
	rm:SetAttribute('RoomName', "Koridor Terowongan Barat - Segmen 1")
	rm:SetAttribute('Sector', 'SectorB')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R06'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorB')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R06', Vector3.new(90, 2, 26), CFrame.new(-83.0, -1, 30.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(-83.0, 0.5, 30.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R06', Vector3.new(90, 1.5, 26), CFrame.new(-83.0, 18.75, 30.0), Color3.fromRGB(54,56,54), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(45.0, 18, 0.6), CFrame.new(-105.5, 9.0, 17.3), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Wall_1', Vector3.new(25.0, 18, 0.6), CFrame.new(-50.5, 9.0, 17.3), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Lintel_2', Vector3.new(20.0, 6.0, 0.6), CFrame.new(-73.0, 15.0, 17.3), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Wall_3', Vector3.new(50.0, 18, 0.6), CFrame.new(-103.0, 9.0, 42.7), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Wall_4', Vector3.new(16.0, 18, 0.6), CFrame.new(-46.0, 9.0, 42.7), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Lintel_5', Vector3.new(24.0, 4.0, 0.6), CFrame.new(-66.0, 16.0, 42.7), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Wall_6', Vector3.new(0.6, 18, 0.4), CFrame.new(-127.7, 9.0, 17.8), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Wall_7', Vector3.new(0.6, 18, 0.4), CFrame.new(-127.7, 9.0, 42.2), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Lintel_8', Vector3.new(0.6, 4.0, 24.0), CFrame.new(-127.7, 16.0, 30.0), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Wall_9', Vector3.new(0.6, 18, 0.4), CFrame.new(-38.3, 9.0, 17.8), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Wall_10', Vector3.new(0.6, 18, 0.4), CFrame.new(-38.3, 9.0, 42.2), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	makePart(arch, 'Lintel_11', Vector3.new(0.6, 4.0, 24.0), CFrame.new(-38.3, 16.0, 30.0), Color3.fromRGB(72,74,70), Enum.Material.Concrete)
	addTunnelRibs(arch, -128, -38, 17, 43, 18, 'X')
	addLight(lights, Vector3.new(-110.0, 17.84, 30.0), Color3.fromRGB(255,168,88), 1.2, 34, false, false)
	addLight(lights, Vector3.new(-83.0, 17.84, 30.0), Color3.fromRGB(255,168,88), 1.2, 34, true, false)
	addLight(lights, Vector3.new(-56.0, 17.84, 30.0), Color3.fromRGB(255,168,88), 1.2, 34, false, false)
	addRoomPlaque(arch, -83.0, 30.0, 18, false, 'R06', "Koridor Terowongan Barat - Segmen 1")
end

-- === R07: Bilik Telepon Darurat SOS (SectorB, 22x20x14) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R07'
	rm:SetAttribute('RoomId', 'R07')
	rm:SetAttribute('RoomName', "Bilik Telepon Darurat SOS")
	rm:SetAttribute('Sector', 'SectorB')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R07'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorB')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R07', Vector3.new(22, 2, 20), CFrame.new(-73.0, -1, 7.0), Color3.fromRGB(58,62,58), Enum.Material.Concrete)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(-73.0, 0.5, 7.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R07', Vector3.new(22, 1.5, 20), CFrame.new(-73.0, 14.75, 7.0), Color3.fromRGB(62,66,62), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(22, 14, 0.6), CFrame.new(-73.0, 7.0, -2.7), Color3.fromRGB(74,78,74), Enum.Material.Concrete)
	makePart(arch, 'Wall_1', Vector3.new(1.0, 14, 0.6), CFrame.new(-83.5, 7.0, 16.7), Color3.fromRGB(74,78,74), Enum.Material.Concrete)
	makePart(arch, 'Wall_2', Vector3.new(1.0, 14, 0.6), CFrame.new(-62.5, 7.0, 16.7), Color3.fromRGB(74,78,74), Enum.Material.Concrete)
	makePart(arch, 'Lintel_3', Vector3.new(20.0, 2.0, 0.6), CFrame.new(-73.0, 13.0, 16.7), Color3.fromRGB(74,78,74), Enum.Material.Concrete)
	makePart(arch, 'Wall_4', Vector3.new(0.6, 14, 18.8), CFrame.new(-83.7, 7.0, 7.0), Color3.fromRGB(74,78,74), Enum.Material.Concrete)
	makePart(arch, 'Wall_5', Vector3.new(0.6, 14, 18.8), CFrame.new(-62.3, 7.0, 7.0), Color3.fromRGB(74,78,74), Enum.Material.Concrete)
	addLight(lights, Vector3.new(-73.0, 13.84, 7.0), Color3.fromRGB(210,235,245), 1.5, 22, true, false)
	addRoomPlaque(arch, -73.0, 7.0, 14, false, 'R07', "Bilik Telepon Darurat SOS")
end

-- === R08: Ruang Panel Kontrol & Pompa Drainase (SectorB, 36x30x16) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R08'
	rm:SetAttribute('RoomId', 'R08')
	rm:SetAttribute('RoomName', "Ruang Panel Kontrol & Pompa Drainase")
	rm:SetAttribute('Sector', 'SectorB')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R08'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorB')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R08', Vector3.new(36, 2, 30), CFrame.new(-66.0, -1, 58.0), Color3.fromRGB(52,58,56), Enum.Material.DiamondPlate)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(-66.0, 0.5, 58.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R08', Vector3.new(36, 1.5, 30), CFrame.new(-66.0, 16.75, 58.0), Color3.fromRGB(56,60,58), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(6.0, 16, 0.6), CFrame.new(-81.0, 8.0, 43.3), Color3.fromRGB(68,72,68), Enum.Material.Concrete)
	makePart(arch, 'Wall_1', Vector3.new(6.0, 16, 0.6), CFrame.new(-51.0, 8.0, 43.3), Color3.fromRGB(68,72,68), Enum.Material.Concrete)
	makePart(arch, 'Lintel_2', Vector3.new(24.0, 2.0, 0.6), CFrame.new(-66.0, 15.0, 43.3), Color3.fromRGB(68,72,68), Enum.Material.Concrete)
	makePart(arch, 'Wall_3', Vector3.new(36, 16, 0.6), CFrame.new(-66.0, 8.0, 72.7), Color3.fromRGB(68,72,68), Enum.Material.Concrete)
	makePart(arch, 'Wall_4', Vector3.new(0.6, 16, 28.8), CFrame.new(-83.7, 8.0, 58.0), Color3.fromRGB(68,72,68), Enum.Material.Concrete)
	makePart(arch, 'Wall_5', Vector3.new(0.6, 16, 5.4), CFrame.new(-48.3, 8.0, 46.3), Color3.fromRGB(68,72,68), Enum.Material.Concrete)
	makePart(arch, 'Wall_6', Vector3.new(0.6, 16, 5.4), CFrame.new(-48.3, 8.0, 69.7), Color3.fromRGB(68,72,68), Enum.Material.Concrete)
	makePart(arch, 'Lintel_7', Vector3.new(0.6, 4.0, 18.0), CFrame.new(-48.3, 14.0, 58.0), Color3.fromRGB(68,72,68), Enum.Material.Concrete)
	addLight(lights, Vector3.new(-66.0, 15.84, 58.0), Color3.fromRGB(200,232,215), 1.3, 28, true, false)
	addRoomPlaque(arch, -66.0, 58.0, 16, false, 'R08', "Ruang Panel Kontrol & Pompa Drainase")
end

-- === R09: Terowongan Servis Samping (SectorC, 84x18x14) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R09'
	rm:SetAttribute('RoomId', 'R09')
	rm:SetAttribute('RoomName', "Terowongan Servis Samping")
	rm:SetAttribute('Sector', 'SectorC')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R09'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorC')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R09', Vector3.new(84, 2, 18), CFrame.new(24.0, -1, -45.0), Color3.fromRGB(54,52,52), Enum.Material.DiamondPlate)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(24.0, 0.5, -45.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R09', Vector3.new(84, 1.5, 18), CFrame.new(24.0, 14.75, -45.0), Color3.fromRGB(52,48,46), Enum.Material.CorrodedMetal, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(84, 14, 1.0), CFrame.new(24.0, 7.0, -54.5), Color3.fromRGB(64,62,60), Enum.Material.Concrete)
	makePart(arch, 'Wall_1', Vector3.new(33.0, 14, 0.6), CFrame.new(-1.5, 7.0, -36.3), Color3.fromRGB(64,62,60), Enum.Material.Concrete)
	makePart(arch, 'Wall_2', Vector3.new(33.0, 14, 0.6), CFrame.new(49.5, 7.0, -36.3), Color3.fromRGB(64,62,60), Enum.Material.Concrete)
	makePart(arch, 'Lintel_3', Vector3.new(18.0, 2.0, 0.6), CFrame.new(24.0, 13.0, -36.3), Color3.fromRGB(64,62,60), Enum.Material.Concrete)
	makePart(arch, 'Lintel_4', Vector3.new(0.6, 2.0, 18.0), CFrame.new(-17.7, 13.0, -45.0), Color3.fromRGB(64,62,60), Enum.Material.Concrete)
	makePart(arch, 'Lintel_5', Vector3.new(0.6, 2.0, 18.0), CFrame.new(65.7, 13.0, -45.0), Color3.fromRGB(64,62,60), Enum.Material.Concrete)
	addTunnelRibs(arch, -18, 66, -54, -36, 14, 'X')
	addLight(lights, Vector3.new(-1.2, 13.84, -45.0), Color3.fromRGB(220,75,65), 1.1, 26, false, false)
	addLight(lights, Vector3.new(24.0, 13.84, -45.0), Color3.fromRGB(220,75,65), 1.1, 26, true, false)
	addLight(lights, Vector3.new(49.2, 13.84, -45.0), Color3.fromRGB(220,75,65), 1.1, 26, false, false)
	addRoomPlaque(arch, 24.0, -45.0, 14, false, 'R09', "Terowongan Servis Samping")
end

-- === R10: Pos Sinyal Rel Kereta Mati (SectorC, 32x26x16) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R10'
	rm:SetAttribute('RoomId', 'R10')
	rm:SetAttribute('RoomName', "Pos Sinyal Rel Kereta Mati")
	rm:SetAttribute('Sector', 'SectorC')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R10'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorC')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R10', Vector3.new(32, 2, 26), CFrame.new(24.0, -1, -5.0), Color3.fromRGB(56,58,56), Enum.Material.Concrete)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(24.0, 0.5, -5.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R10', Vector3.new(32, 1.5, 26), CFrame.new(24.0, 16.75, -5.0), Color3.fromRGB(58,58,56), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(7.0, 16, 0.6), CFrame.new(11.5, 8.0, -17.7), Color3.fromRGB(78,66,60), Enum.Material.Brick)
	makePart(arch, 'Wall_1', Vector3.new(7.0, 16, 0.6), CFrame.new(36.5, 8.0, -17.7), Color3.fromRGB(78,66,60), Enum.Material.Brick)
	makePart(arch, 'Lintel_2', Vector3.new(18.0, 4.0, 0.6), CFrame.new(24.0, 14.0, -17.7), Color3.fromRGB(78,66,60), Enum.Material.Brick)
	makePart(arch, 'Wall_3', Vector3.new(7.0, 16, 0.6), CFrame.new(11.5, 8.0, 7.7), Color3.fromRGB(78,66,60), Enum.Material.Brick)
	makePart(arch, 'Wall_4', Vector3.new(7.0, 16, 0.6), CFrame.new(36.5, 8.0, 7.7), Color3.fromRGB(78,66,60), Enum.Material.Brick)
	makePart(arch, 'Lintel_5', Vector3.new(18.0, 4.0, 0.6), CFrame.new(24.0, 14.0, 7.7), Color3.fromRGB(78,66,60), Enum.Material.Brick)
	makePart(arch, 'Wall_6', Vector3.new(0.6, 16, 24.8), CFrame.new(8.3, 8.0, -5.0), Color3.fromRGB(78,66,60), Enum.Material.Brick)
	makePart(arch, 'Wall_7', Vector3.new(0.6, 16, 24.8), CFrame.new(39.7, 8.0, -5.0), Color3.fromRGB(78,66,60), Enum.Material.Brick)
	addLight(lights, Vector3.new(24.0, 15.84, -5.0), Color3.fromRGB(255,198,128), 1.3, 26, true, false)
	addRoomPlaque(arch, 24.0, -5.0, 16, false, 'R10', "Pos Sinyal Rel Kereta Mati")
end

-- === R11: Ruang Arsip Proyek 1988 (SectorC, 34x28x14) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R11'
	rm:SetAttribute('RoomId', 'R11')
	rm:SetAttribute('RoomName', "Ruang Arsip Proyek 1988")
	rm:SetAttribute('Sector', 'SectorC')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R11'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorC')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R11', Vector3.new(34, 2, 28), CFrame.new(24.0, -1, 55.0), Color3.fromRGB(64,62,56), Enum.Material.Slate)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(24.0, 0.5, 55.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R11', Vector3.new(34, 1.5, 28), CFrame.new(24.0, 14.75, 55.0), Color3.fromRGB(72,70,64), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(5.0, 14, 0.6), CFrame.new(9.5, 7.0, 41.3), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Wall_1', Vector3.new(5.0, 14, 0.6), CFrame.new(38.5, 7.0, 41.3), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Lintel_2', Vector3.new(24.0, 2.0, 0.6), CFrame.new(24.0, 13.0, 41.3), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Wall_3', Vector3.new(8.0, 14, 0.6), CFrame.new(11.0, 7.0, 68.7), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Wall_4', Vector3.new(8.0, 14, 0.6), CFrame.new(37.0, 7.0, 68.7), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Lintel_5', Vector3.new(18.0, 2.0, 0.6), CFrame.new(24.0, 13.0, 68.7), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Wall_6', Vector3.new(0.6, 14, 7.4), CFrame.new(7.3, 7.0, 45.3), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Wall_7', Vector3.new(0.6, 14, 1.4), CFrame.new(7.3, 7.0, 67.7), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Lintel_8', Vector3.new(0.6, 2.0, 18.0), CFrame.new(7.3, 13.0, 58.0), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	makePart(arch, 'Wall_9', Vector3.new(0.6, 14, 26.8), CFrame.new(40.7, 7.0, 55.0), Color3.fromRGB(92,88,76), Enum.Material.Plaster)
	addLight(lights, Vector3.new(24.0, 13.84, 55.0), Color3.fromRGB(255,216,160), 1.4, 26, true, false)
	addRoomPlaque(arch, 24.0, 55.0, 14, false, 'R11', "Ruang Arsip Proyek 1988")
end

-- === R12: Simpang Tiga Terowongan & Mobil Terbengkalai (SectorC, 68x48x20) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R12'
	rm:SetAttribute('RoomId', 'R12')
	rm:SetAttribute('RoomName', "Simpang Tiga Terowongan & Mobil Terbengkalai")
	rm:SetAttribute('Sector', 'SectorC')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R12'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorC')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R12', Vector3.new(68, 2, 48), CFrame.new(24.0, -1, 113.0), Color3.fromRGB(42,44,46), Enum.Material.Asphalt)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(24.0, 0.5, 113.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R12', Vector3.new(68, 1.5, 48), CFrame.new(24.0, 20.75, 113.0), Color3.fromRGB(54,56,54), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(25.0, 20, 0.6), CFrame.new(2.5, 10.0, 89.3), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_1', Vector3.new(25.0, 20, 0.6), CFrame.new(45.5, 10.0, 89.3), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Lintel_2', Vector3.new(18.0, 8.0, 0.6), CFrame.new(24.0, 16.0, 89.3), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_3', Vector3.new(68, 20, 0.6), CFrame.new(24.0, 10.0, 136.7), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_4', Vector3.new(0.6, 20, 13.4), CFrame.new(-9.7, 10.0, 96.3), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_5', Vector3.new(0.6, 20, 13.4), CFrame.new(-9.7, 10.0, 129.7), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Lintel_6', Vector3.new(0.6, 6.0, 20.0), CFrame.new(-9.7, 17.0, 113.0), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_7', Vector3.new(0.6, 20, 13.4), CFrame.new(57.7, 10.0, 96.3), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_8', Vector3.new(0.6, 20, 13.4), CFrame.new(57.7, 10.0, 129.7), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	makePart(arch, 'Lintel_9', Vector3.new(0.6, 6.0, 20.0), CFrame.new(57.7, 17.0, 113.0), Color3.fromRGB(74,76,72), Enum.Material.Concrete)
	addTunnelRibs(arch, -10, 58, 89, 137, 20, 'X')
	addLight(lights, Vector3.new(3.6, 19.84, 113.0), Color3.fromRGB(255,182,108), 1.3, 40, false, false)
	addLight(lights, Vector3.new(24.0, 19.84, 113.0), Color3.fromRGB(255,182,108), 1.3, 40, true, false)
	addLight(lights, Vector3.new(44.4, 19.84, 113.0), Color3.fromRGB(255,182,108), 1.3, 40, false, false)
	addRoomPlaque(arch, 24.0, 113.0, 20, false, 'R12', "Simpang Tiga Terowongan & Mobil Terbengkalai")
end

-- === R13: Dinding Beton Segel Lama (SectorD, 44x32x18) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R13'
	rm:SetAttribute('RoomId', 'R13')
	rm:SetAttribute('RoomName', "Dinding Beton Segel Lama")
	rm:SetAttribute('Sector', 'SectorD')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R13'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorD')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R13', Vector3.new(44, 2, 32), CFrame.new(108.0, -1, 30.0), Color3.fromRGB(52,50,48), Enum.Material.Concrete)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(108.0, 0.5, 30.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R13', Vector3.new(44, 1.5, 32), CFrame.new(108.0, 18.75, 30.0), Color3.fromRGB(50,48,46), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(12.0, 18, 0.6), CFrame.new(92.0, 9.0, 14.3), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Wall_1', Vector3.new(12.0, 18, 0.6), CFrame.new(124.0, 9.0, 14.3), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Lintel_2', Vector3.new(20.0, 4.0, 0.6), CFrame.new(108.0, 16.0, 14.3), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Wall_3', Vector3.new(44, 18, 0.6), CFrame.new(108.0, 9.0, 45.7), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Wall_4', Vector3.new(0.6, 18, 3.4), CFrame.new(86.3, 9.0, 16.3), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Wall_5', Vector3.new(0.6, 18, 3.4), CFrame.new(86.3, 9.0, 43.7), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Lintel_6', Vector3.new(0.6, 4.0, 24.0), CFrame.new(86.3, 16.0, 30.0), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Wall_7', Vector3.new(0.6, 18, 9.4), CFrame.new(129.7, 9.0, 19.3), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Wall_8', Vector3.new(0.6, 18, 9.4), CFrame.new(129.7, 9.0, 40.7), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	makePart(arch, 'Lintel_9', Vector3.new(0.6, 4.0, 12.0), CFrame.new(129.7, 16.0, 30.0), Color3.fromRGB(74,58,52), Enum.Material.Brick)
	addTunnelRibs(arch, 86, 130, 14, 46, 18, 'X')
	addLight(lights, Vector3.new(108.0, 17.84, 30.0), Color3.fromRGB(240,88,72), 1.4, 34, true, false)
	addRoomPlaque(arch, 108.0, 30.0, 18, false, 'R13', "Dinding Beton Segel Lama")
end

-- === R14: Kuil Shinto Pinggir Hutan (SectorD, 52x44x24) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R14'
	rm:SetAttribute('RoomId', 'R14')
	rm:SetAttribute('RoomName', "Kuil Shinto Pinggir Hutan")
	rm:SetAttribute('Sector', 'SectorD')
	rm:SetAttribute('Outdoor', true)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R14'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorD')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R14', Vector3.new(52, 2, 44), CFrame.new(156.0, -1, 30.0), Color3.fromRGB(46,54,38), Enum.Material.Ground)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(156.0, 0.5, 30.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'OuterBorder_0', Vector3.new(52, 14.0, 1.2), CFrame.new(156.0, 7.0, 7.4), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	makePart(arch, 'OuterBorder_1', Vector3.new(1.2, 14.0, 44), CFrame.new(182.6, 7.0, 30.0), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	addLight(lights, Vector3.new(156.0, 14, 30.0), Color3.fromRGB(255,195,118), 1.3, 38, false, true)
	addRoomPlaque(arch, 156.0, 30.0, 24, true, 'R14', "Kuil Shinto Pinggir Hutan")
end

-- === R15: Ruang Gardu Listrik Bawah Tanah (SectorD, 46x36x18) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R15'
	rm:SetAttribute('RoomId', 'R15')
	rm:SetAttribute('RoomName', "Ruang Gardu Listrik Bawah Tanah")
	rm:SetAttribute('Sector', 'SectorD')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R15'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorD')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R15', Vector3.new(46, 2, 36), CFrame.new(127.0, -1, 82.0), Color3.fromRGB(50,54,58), Enum.Material.Concrete)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(127.0, 0.5, 82.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R15', Vector3.new(46, 1.5, 36), CFrame.new(127.0, 18.75, 82.0), Color3.fromRGB(52,56,60), Enum.Material.DiamondPlate, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(28.0, 18, 0.6), CFrame.new(118.0, 9.0, 64.3), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	makePart(arch, 'Lintel_1', Vector3.new(18.0, 4.0, 0.6), CFrame.new(141.0, 16.0, 64.3), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_2', Vector3.new(17.0, 18, 0.6), CFrame.new(112.5, 9.0, 99.7), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_3', Vector3.new(17.0, 18, 0.6), CFrame.new(141.5, 9.0, 99.7), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	makePart(arch, 'Lintel_4', Vector3.new(12.0, 6.0, 0.6), CFrame.new(127.0, 15.0, 99.7), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_5', Vector3.new(0.6, 18, 8.4), CFrame.new(104.3, 9.0, 68.8), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_6', Vector3.new(0.6, 18, 8.4), CFrame.new(104.3, 9.0, 95.2), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	makePart(arch, 'Lintel_7', Vector3.new(0.6, 4.0, 18.0), CFrame.new(104.3, 16.0, 82.0), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	makePart(arch, 'Wall_8', Vector3.new(0.6, 18, 34.8), CFrame.new(149.7, 9.0, 82.0), Color3.fromRGB(64,68,72), Enum.Material.Concrete)
	addLight(lights, Vector3.new(127.0, 17.84, 82.0), Color3.fromRGB(165,215,255), 1.4, 32, true, false)
	addRoomPlaque(arch, 127.0, 82.0, 18, false, 'R15', "Ruang Gardu Listrik Bawah Tanah")
end

-- === R16: Kamar Mayat Darurat / Bunker Isolasi (SectorD, 34x26x14) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R16'
	rm:SetAttribute('RoomId', 'R16')
	rm:SetAttribute('RoomName', "Kamar Mayat Darurat / Bunker Isolasi")
	rm:SetAttribute('Sector', 'SectorD')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R16'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorD')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R16', Vector3.new(34, 2, 26), CFrame.new(127.0, -1, 113.0), Color3.fromRGB(74,92,82), Enum.Material.CeramicTiles)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(127.0, 0.5, 113.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R16', Vector3.new(34, 1.5, 26), CFrame.new(127.0, 14.75, 113.0), Color3.fromRGB(64,76,70), Enum.Material.Concrete, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(11.0, 14, 0.6), CFrame.new(115.5, 7.0, 100.3), Color3.fromRGB(82,104,92), Enum.Material.CeramicTiles)
	makePart(arch, 'Wall_1', Vector3.new(11.0, 14, 0.6), CFrame.new(138.5, 7.0, 100.3), Color3.fromRGB(82,104,92), Enum.Material.CeramicTiles)
	makePart(arch, 'Lintel_2', Vector3.new(12.0, 2.0, 0.6), CFrame.new(127.0, 13.0, 100.3), Color3.fromRGB(82,104,92), Enum.Material.CeramicTiles)
	makePart(arch, 'Wall_3', Vector3.new(34, 14, 0.6), CFrame.new(127.0, 7.0, 125.7), Color3.fromRGB(82,104,92), Enum.Material.CeramicTiles)
	makePart(arch, 'Wall_4', Vector3.new(0.6, 14, 24.8), CFrame.new(110.3, 7.0, 113.0), Color3.fromRGB(82,104,92), Enum.Material.CeramicTiles)
	makePart(arch, 'Wall_5', Vector3.new(0.6, 14, 24.8), CFrame.new(143.7, 7.0, 113.0), Color3.fromRGB(82,104,92), Enum.Material.CeramicTiles)
	addLight(lights, Vector3.new(127.0, 13.84, 113.0), Color3.fromRGB(155,235,185), 1.4, 26, true, false)
	addRoomPlaque(arch, 127.0, 113.0, 14, false, 'R16', "Kamar Mayat Darurat / Bunker Isolasi")
end

-- === R17: Gerbang Kayu Desa Inunaki (SectorE, 54x38x24) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R17'
	rm:SetAttribute('RoomId', 'R17')
	rm:SetAttribute('RoomName', "Gerbang Kayu Desa Inunaki")
	rm:SetAttribute('Sector', 'SectorE')
	rm:SetAttribute('Outdoor', true)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R17'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorE')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R17', Vector3.new(54, 2, 38), CFrame.new(113.0, -1, -21.0), Color3.fromRGB(54,44,38), Enum.Material.Mud)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(113.0, 0.5, -21.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	addLight(lights, Vector3.new(113.0, 14, -21.0), Color3.fromRGB(220,62,58), 1.4, 40, false, true)
	addRoomPlaque(arch, 113.0, -21.0, 24, true, 'R17', "Gerbang Kayu Desa Inunaki")
end

-- === R18: Rumah Kepala Desa Tua (SectorE, 40x34x16) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R18'
	rm:SetAttribute('RoomId', 'R18')
	rm:SetAttribute('RoomName', "Rumah Kepala Desa Tua")
	rm:SetAttribute('Sector', 'SectorE')
	rm:SetAttribute('Outdoor', false)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R18'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorE')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R18', Vector3.new(40, 2, 34), CFrame.new(178.0, -1, -41.0), Color3.fromRGB(82,64,44), Enum.Material.WoodPlanks)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(178.0, 0.5, -41.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'Ceiling_R18', Vector3.new(40, 1.5, 34), CFrame.new(178.0, 16.75, -41.0), Color3.fromRGB(64,48,34), Enum.Material.WoodPlanks, { CastShadow = false })
	makePart(arch, 'Wall_0', Vector3.new(40, 16, 0.6), CFrame.new(178.0, 8.0, -57.7), Color3.fromRGB(102,94,78), Enum.Material.Plaster)
	makePart(arch, 'Wall_1', Vector3.new(40, 16, 0.6), CFrame.new(178.0, 8.0, -24.3), Color3.fromRGB(102,94,78), Enum.Material.Plaster)
	makePart(arch, 'Wall_2', Vector3.new(0.6, 16, 2.4), CFrame.new(158.3, 8.0, -56.2), Color3.fromRGB(102,94,78), Enum.Material.Plaster)
	makePart(arch, 'Wall_3', Vector3.new(0.6, 16, 3.0), CFrame.new(158.3, 8.0, -41.5), Color3.fromRGB(102,94,78), Enum.Material.Plaster)
	makePart(arch, 'Lintel_4', Vector3.new(0.6, 2.0, 12.0), CFrame.new(158.3, 15.0, -49.0), Color3.fromRGB(102,94,78), Enum.Material.Plaster)
	makePart(arch, 'Lintel_5', Vector3.new(0.6, 2.0, 16.0), CFrame.new(158.3, 15.0, -32.0), Color3.fromRGB(102,94,78), Enum.Material.Plaster)
	makePart(arch, 'Wall_6', Vector3.new(0.6, 16, 32.8), CFrame.new(197.7, 8.0, -41.0), Color3.fromRGB(102,94,78), Enum.Material.Plaster)
	addLight(lights, Vector3.new(178.0, 15.84, -41.0), Color3.fromRGB(255,172,98), 1.3, 28, true, false)
	addRoomPlaque(arch, 178.0, -41.0, 16, false, 'R18', "Rumah Kepala Desa Tua")
end

-- === R19: Sumur Batu & Lapangan Ritual (SectorE, 72x64x26) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R19'
	rm:SetAttribute('RoomId', 'R19')
	rm:SetAttribute('RoomName', "Sumur Batu & Lapangan Ritual")
	rm:SetAttribute('Sector', 'SectorE')
	rm:SetAttribute('Outdoor', true)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R19'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorE')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R19', Vector3.new(72, 2, 64), CFrame.new(122.0, -1, -72.0), Color3.fromRGB(58,60,56), Enum.Material.Cobblestone)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(122.0, 0.5, -72.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	addLight(lights, Vector3.new(122.0, 14, -72.0), Color3.fromRGB(235,58,52), 1.6, 48, false, true)
	addRoomPlaque(arch, 122.0, -72.0, 26, true, 'R19', "Sumur Batu & Lapangan Ritual")
end

-- === R20: Jalur Keluar Darurat Tebing Utara (SectorE, 58x40x24) ===
do
	local rm = Instance.new('Model')
	rm.Name = 'R20'
	rm:SetAttribute('RoomId', 'R20')
	rm:SetAttribute('RoomName', "Jalur Keluar Darurat Tebing Utara")
	rm:SetAttribute('Sector', 'SectorE')
	rm:SetAttribute('Outdoor', true)
	rm.Parent = roomsFolder
	local ref = Instance.new('ObjectValue'); ref.Name = 'R20'; ref.Value = rm; ref.Parent = sectorsFolder:WaitForChild('SectorE')
	local arch = Instance.new('Folder'); arch.Name = 'Architecture'; arch.Parent = rm
	local props = Instance.new('Folder'); props.Name = 'Props'; props.Parent = rm
	local lights = Instance.new('Folder'); lights.Name = 'Lighting'; lights.Parent = rm
	local hides = Instance.new('Folder'); hides.Name = 'HidingSpots'; hides.Parent = rm
	local clues = Instance.new('Folder'); clues.Name = 'Clues'; clues.Parent = rm
	local floor = makePart(arch, 'Floor_R20', Vector3.new(58, 2, 40), CFrame.new(129.0, -1, -124.0), Color3.fromRGB(52,54,56), Enum.Material.Asphalt)
	rm.PrimaryPart = floor
	makePart(rm, 'RoomAnchor', Vector3.new(2, 1, 2), CFrame.new(129.0, 0.5, -124.0), Color3.fromRGB(255,255,255), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	makePart(arch, 'OuterBorder_0', Vector3.new(58, 3.5, 1.2), CFrame.new(129.0, 1.75, -144.6), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	makePart(arch, 'OuterBorder_1', Vector3.new(1.2, 14.0, 40), CFrame.new(99.4, 7.0, -124.0), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	makePart(arch, 'OuterBorder_2', Vector3.new(1.2, 14.0, 40), CFrame.new(158.6, 7.0, -124.0), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	addLight(lights, Vector3.new(129.0, 14, -124.0), Color3.fromRGB(255,214,148), 1.8, 46, false, true)
	addRoomPlaque(arch, 129.0, -124.0, 24, true, 'R20', "Jalur Keluar Darurat Tebing Utara")
end

-- === Corridor_WestLoop (width 20, 20x191x16) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_WestLoop'; cm:SetAttribute('CorridorWidth', 20); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_WestLoop', Vector3.new(20, 2, 191), CFrame.new(-28.0, -1, 41.5), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_WestLoop', Vector3.new(20, 1.5, 191), CFrame.new(-28.0, 16.75, 41.5), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(20, 16, 1.0), CFrame.new(-28.0, 8.0, -54.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(20, 16, 1.0), CFrame.new(-28.0, 8.0, 137.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(0.6, 16, 72.0), CFrame.new(-37.7, 8.0, -18.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(0.6, 16, 7.0), CFrame.new(-37.7, 8.0, 45.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_4', Vector3.new(0.6, 16, 70.0), CFrame.new(-37.7, 8.0, 102.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_5', Vector3.new(0.6, 2.0, 24.0), CFrame.new(-37.7, 15.0, 30.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_6', Vector3.new(0.6, 4.0, 18.0), CFrame.new(-37.7, 14.0, 58.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_7', Vector3.new(0.6, 16, 56.0), CFrame.new(-18.3, 8.0, -8.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_8', Vector3.new(0.6, 16, 9.0), CFrame.new(-18.3, 8.0, 44.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_9', Vector3.new(0.6, 16, 36.0), CFrame.new(-18.3, 8.0, 85.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_10', Vector3.new(0.6, 16, 14.0), CFrame.new(-18.3, 8.0, 130.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_11', Vector3.new(0.6, 4.0, 18.0), CFrame.new(-18.3, 14.0, -45.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_12', Vector3.new(0.6, 2.0, 20.0), CFrame.new(-18.3, 15.0, 30.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_13', Vector3.new(0.6, 4.0, 18.0), CFrame.new(-18.3, 14.0, 58.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_14', Vector3.new(0.6, 2.0, 20.0), CFrame.new(-18.3, 15.0, 113.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addTunnelRibs(cm, -38, -18, -54, 137, 16, 'Z')
	addLight(cm, Vector3.new(-28.0, 15.84, -34.9), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(-28.0, 15.84, 3.3), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(-28.0, 15.84, 41.5), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(-28.0, 15.84, 79.7), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(-28.0, 15.84, 117.9), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_EastLoop (width 20, 20x191x16) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_EastLoop'; cm:SetAttribute('CorridorWidth', 20); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_EastLoop', Vector3.new(20, 2, 191), CFrame.new(76.0, -1, 41.5), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_EastLoop', Vector3.new(20, 1.5, 191), CFrame.new(76.0, 16.75, 41.5), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(20, 16, 1.0), CFrame.new(76.0, 8.0, -54.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(20, 16, 1.0), CFrame.new(76.0, 8.0, 137.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(0.6, 16, 56.0), CFrame.new(66.3, 8.0, -8.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(0.6, 16, 63.0), CFrame.new(66.3, 8.0, 71.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_4', Vector3.new(0.6, 16, 14.0), CFrame.new(66.3, 8.0, 130.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_5', Vector3.new(0.6, 4.0, 18.0), CFrame.new(66.3, 14.0, -45.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_6', Vector3.new(0.6, 2.0, 20.0), CFrame.new(66.3, 15.0, 30.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_7', Vector3.new(0.6, 2.0, 20.0), CFrame.new(66.3, 15.0, 113.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_8', Vector3.new(0.6, 16, 72.0), CFrame.new(85.7, 8.0, -18.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_9', Vector3.new(0.6, 16, 31.0), CFrame.new(85.7, 8.0, 57.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_10', Vector3.new(0.6, 16, 46.0), CFrame.new(85.7, 8.0, 114.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_11', Vector3.new(0.6, 2.0, 24.0), CFrame.new(85.7, 15.0, 30.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_12', Vector3.new(0.6, 2.0, 18.0), CFrame.new(85.7, 15.0, 82.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addTunnelRibs(cm, 66, 86, -54, 137, 16, 'Z')
	addLight(cm, Vector3.new(76.0, 15.84, -34.9), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(76.0, 15.84, 3.3), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(76.0, 15.84, 41.5), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(76.0, 15.84, 79.7), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(76.0, 15.84, 117.9), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_CenterSpine (width 22, 84x22x18) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_CenterSpine'; cm:SetAttribute('CorridorWidth', 22); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_CenterSpine', Vector3.new(84, 2, 22), CFrame.new(24.0, -1, 30.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_CenterSpine', Vector3.new(84, 1.5, 22), CFrame.new(24.0, 18.75, 30.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(33.0, 18, 0.6), CFrame.new(-1.5, 9.0, 19.3), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(33.0, 18, 0.6), CFrame.new(49.5, 9.0, 19.3), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(18.0, 6.0, 0.6), CFrame.new(24.0, 15.0, 19.3), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(30.0, 18, 0.6), CFrame.new(-3.0, 9.0, 40.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_4', Vector3.new(30.0, 18, 0.6), CFrame.new(51.0, 9.0, 40.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_5', Vector3.new(24.0, 6.0, 0.6), CFrame.new(24.0, 15.0, 40.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_6', Vector3.new(0.6, 18, 0.4), CFrame.new(-17.7, 9.0, 19.8), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_7', Vector3.new(0.6, 18, 0.4), CFrame.new(-17.7, 9.0, 40.2), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_8', Vector3.new(0.6, 4.0, 20.0), CFrame.new(-17.7, 16.0, 30.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_9', Vector3.new(0.6, 18, 0.4), CFrame.new(65.7, 9.0, 19.8), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_10', Vector3.new(0.6, 18, 0.4), CFrame.new(65.7, 9.0, 40.2), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_11', Vector3.new(0.6, 4.0, 20.0), CFrame.new(65.7, 16.0, 30.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addTunnelRibs(cm, -18, 66, 19, 41, 18, 'X')
	addLight(cm, Vector3.new(3.0, 17.84, 30.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
	addLight(cm, Vector3.new(45.0, 17.84, 30.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_R09_R10 (width 18, 18x18x14) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R09_R10'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R09_R10', Vector3.new(18, 2, 18), CFrame.new(24.0, -1, -27.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_R09_R10', Vector3.new(18, 1.5, 18), CFrame.new(24.0, 14.75, -27.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(18.0, 2.0, 0.6), CFrame.new(24.0, 13.0, -35.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(18.0, 2.0, 0.6), CFrame.new(24.0, 13.0, -18.3), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(1.0, 14, 16.8), CFrame.new(14.5, 7.0, -27.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(1.0, 14, 16.8), CFrame.new(33.5, 7.0, -27.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addLight(cm, Vector3.new(24.0, 13.84, -27.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_R10_Spine (width 18, 18x11x14) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R10_Spine'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R10_Spine', Vector3.new(18, 2, 11), CFrame.new(24.0, -1, 13.5), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_R10_Spine', Vector3.new(18, 1.5, 11), CFrame.new(24.0, 14.75, 13.5), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(18.0, 2.0, 0.6), CFrame.new(24.0, 13.0, 8.3), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(18.0, 2.0, 0.6), CFrame.new(24.0, 13.0, 18.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(1.0, 14, 9.8), CFrame.new(14.5, 7.0, 13.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(1.0, 14, 9.8), CFrame.new(33.5, 7.0, 13.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addLight(cm, Vector3.new(24.0, 13.84, 13.5), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_R08_WestLoop (width 18, 10x18x14) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R08_WestLoop'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R08_WestLoop', Vector3.new(10, 2, 18), CFrame.new(-43.0, -1, 58.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_R08_WestLoop', Vector3.new(10, 1.5, 18), CFrame.new(-43.0, 14.75, 58.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(10, 14, 1.0), CFrame.new(-43.0, 7.0, 48.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(10, 14, 1.0), CFrame.new(-43.0, 7.0, 67.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(0.6, 2.0, 18.0), CFrame.new(-47.7, 13.0, 58.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(0.6, 2.0, 18.0), CFrame.new(-38.3, 13.0, 58.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addLight(cm, Vector3.new(-43.0, 13.84, 58.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_WestLoop_R11 (width 18, 25x18x14) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_WestLoop_R11'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_WestLoop_R11', Vector3.new(25, 2, 18), CFrame.new(-5.5, -1, 58.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_WestLoop_R11', Vector3.new(25, 1.5, 18), CFrame.new(-5.5, 14.75, 58.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(25, 14, 1.0), CFrame.new(-5.5, 7.0, 48.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(25, 14, 1.0), CFrame.new(-5.5, 7.0, 67.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(0.6, 2.0, 18.0), CFrame.new(-17.7, 13.0, 58.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(0.6, 2.0, 18.0), CFrame.new(6.7, 13.0, 58.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addTunnelRibs(cm, -18, 7, 49, 67, 14, 'X')
	addLight(cm, Vector3.new(-5.5, 13.84, 58.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_R11_R12 (width 18, 18x20x14) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R11_R12'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R11_R12', Vector3.new(18, 2, 20), CFrame.new(24.0, -1, 79.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_R11_R12', Vector3.new(18, 1.5, 20), CFrame.new(24.0, 14.75, 79.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(18.0, 2.0, 0.6), CFrame.new(24.0, 13.0, 69.3), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(18.0, 2.0, 0.6), CFrame.new(24.0, 13.0, 88.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(1.0, 14, 18.8), CFrame.new(14.5, 7.0, 79.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(1.0, 14, 18.8), CFrame.new(33.5, 7.0, 79.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addLight(cm, Vector3.new(24.0, 13.84, 79.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_WestLoop_R12 (width 22, 8x22x18) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_WestLoop_R12'; cm:SetAttribute('CorridorWidth', 22); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_WestLoop_R12', Vector3.new(8, 2, 22), CFrame.new(-14.0, -1, 113.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_WestLoop_R12', Vector3.new(8, 1.5, 22), CFrame.new(-14.0, 18.75, 113.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(8, 18, 0.6), CFrame.new(-14.0, 9.0, 102.3), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(8, 18, 0.6), CFrame.new(-14.0, 9.0, 123.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(0.6, 18, 0.4), CFrame.new(-17.7, 9.0, 102.8), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(0.6, 18, 0.4), CFrame.new(-17.7, 9.0, 123.2), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_4', Vector3.new(0.6, 4.0, 20.0), CFrame.new(-17.7, 16.0, 113.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_5', Vector3.new(0.6, 18, 0.4), CFrame.new(-10.3, 9.0, 102.8), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_6', Vector3.new(0.6, 18, 0.4), CFrame.new(-10.3, 9.0, 123.2), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_7', Vector3.new(0.6, 4.0, 20.0), CFrame.new(-10.3, 16.0, 113.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addLight(cm, Vector3.new(-14.0, 17.84, 113.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_R12_EastLoop (width 22, 8x22x18) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R12_EastLoop'; cm:SetAttribute('CorridorWidth', 22); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R12_EastLoop', Vector3.new(8, 2, 22), CFrame.new(62.0, -1, 113.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_R12_EastLoop', Vector3.new(8, 1.5, 22), CFrame.new(62.0, 18.75, 113.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(8, 18, 0.6), CFrame.new(62.0, 9.0, 102.3), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(8, 18, 0.6), CFrame.new(62.0, 9.0, 123.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(0.6, 18, 0.4), CFrame.new(58.3, 9.0, 102.8), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(0.6, 18, 0.4), CFrame.new(58.3, 9.0, 123.2), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_4', Vector3.new(0.6, 4.0, 20.0), CFrame.new(58.3, 16.0, 113.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_5', Vector3.new(0.6, 18, 0.4), CFrame.new(65.7, 9.0, 102.8), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_6', Vector3.new(0.6, 18, 0.4), CFrame.new(65.7, 9.0, 123.2), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_7', Vector3.new(0.6, 4.0, 20.0), CFrame.new(65.7, 16.0, 113.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addLight(cm, Vector3.new(62.0, 17.84, 113.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_EastLoop_R15 (width 18, 18x18x16) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_EastLoop_R15'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_EastLoop_R15', Vector3.new(18, 2, 18), CFrame.new(95.0, -1, 82.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_EastLoop_R15', Vector3.new(18, 1.5, 18), CFrame.new(95.0, 16.75, 82.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(18, 16, 1.0), CFrame.new(95.0, 8.0, 72.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(18, 16, 1.0), CFrame.new(95.0, 8.0, 91.5), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(0.6, 2.0, 18.0), CFrame.new(86.3, 15.0, 82.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(0.6, 2.0, 18.0), CFrame.new(103.7, 15.0, 82.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addLight(cm, Vector3.new(95.0, 15.84, 82.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_R14_R15 (width 18, 18x12x18) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R14_R15'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R14_R15', Vector3.new(18, 2, 12), CFrame.new(141.0, -1, 58.0), Color3.fromRGB(48,50,44), Enum.Material.Ground)
	cm.PrimaryPart = fl
	makePart(cm, 'Wall_0', Vector3.new(1.2, 14.0, 12), CFrame.new(131.4, 7.0, 58.0), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	makePart(cm, 'Wall_1', Vector3.new(1.2, 14.0, 12), CFrame.new(150.6, 7.0, 58.0), Color3.fromRGB(44,48,44), Enum.Material.Slate)
end

-- === Corridor_Breach_R13_R17 (width 22, 22x16x18) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_Breach_R13_R17'; cm:SetAttribute('CorridorWidth', 22); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_Breach_R13_R17', Vector3.new(22, 2, 16), CFrame.new(108.0, -1, 6.0), Color3.fromRGB(44,46,48), Enum.Material.Asphalt)
	cm.PrimaryPart = fl
	makePart(cm, 'Ceiling_Corridor_Breach_R13_R17', Vector3.new(22, 1.5, 16), CFrame.new(108.0, 18.75, 6.0), Color3.fromRGB(52,54,52), Enum.Material.Concrete, { CastShadow = false })
	makePart(cm, 'Wall_0', Vector3.new(1.0, 18, 0.6), CFrame.new(97.5, 9.0, -1.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_1', Vector3.new(1.0, 18, 0.6), CFrame.new(118.5, 9.0, -1.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_2', Vector3.new(20.0, 4.0, 0.6), CFrame.new(108.0, 16.0, -1.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_3', Vector3.new(1.0, 18, 0.6), CFrame.new(97.5, 9.0, 13.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_4', Vector3.new(1.0, 18, 0.6), CFrame.new(118.5, 9.0, 13.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_5', Vector3.new(20.0, 4.0, 0.6), CFrame.new(108.0, 16.0, 13.7), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_6', Vector3.new(0.6, 18, 14.8), CFrame.new(97.3, 9.0, 6.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	makePart(cm, 'Wall_7', Vector3.new(0.6, 18, 14.8), CFrame.new(118.7, 9.0, 6.0), Color3.fromRGB(68,70,68), Enum.Material.Concrete)
	addLight(cm, Vector3.new(108.0, 17.84, 6.0), Color3.fromRGB(245,178,104), 1.0, 28, false, false)
end

-- === Corridor_R17_R18 (width 18, 18x18x20) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R17_R18'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R17_R18', Vector3.new(18, 2, 18), CFrame.new(149.0, -1, -31.0), Color3.fromRGB(48,50,44), Enum.Material.Ground)
	cm.PrimaryPart = fl
	makePart(cm, 'Wall_0', Vector3.new(18, 14.0, 1.2), CFrame.new(149.0, 7.0, -21.4), Color3.fromRGB(44,48,44), Enum.Material.Slate)
end

-- === Corridor_R04_R05 (width 18, 18x86x20) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R04_R05'; cm:SetAttribute('CorridorWidth', 18); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R04_R05', Vector3.new(18, 2, 86), CFrame.new(-209.0, -1, 73.0), Color3.fromRGB(48,50,44), Enum.Material.Ground)
	cm.PrimaryPart = fl
	makePart(cm, 'Wall_0', Vector3.new(18, 14.0, 1.2), CFrame.new(-209.0, 7.0, 29.4), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	makePart(cm, 'Wall_1', Vector3.new(18, 14.0, 1.2), CFrame.new(-209.0, 7.0, 116.6), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	makePart(cm, 'Wall_2', Vector3.new(1.2, 14.0, 86), CFrame.new(-218.6, 7.0, 73.0), Color3.fromRGB(44,48,44), Enum.Material.Slate)
end

-- === Corridor_R04_R05_North (width 22, 8x22x20) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R04_R05_North'; cm:SetAttribute('CorridorWidth', 22); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R04_R05_North', Vector3.new(8, 2, 22), CFrame.new(-196.0, -1, 41.0), Color3.fromRGB(48,50,44), Enum.Material.Ground)
	cm.PrimaryPart = fl
	makePart(cm, 'Wall_0', Vector3.new(8, 14.0, 1.2), CFrame.new(-196.0, 7.0, 29.4), Color3.fromRGB(44,48,44), Enum.Material.Slate)
end

-- === Corridor_R04_R05_South (width 20, 12x20x20) ===
do
	local cm = Instance.new('Model'); cm.Name = 'Corridor_R04_R05_South'; cm:SetAttribute('CorridorWidth', 20); cm.Parent = corridorsFolder
	local fl = makePart(cm, 'Floor_Corridor_R04_R05_South', Vector3.new(12, 2, 20), CFrame.new(-194.0, -1, 106.0), Color3.fromRGB(48,50,44), Enum.Material.Ground)
	cm.PrimaryPart = fl
	makePart(cm, 'Wall_0', Vector3.new(12, 14.0, 1.2), CFrame.new(-194.0, 7.0, 95.4), Color3.fromRGB(44,48,44), Enum.Material.Slate)
	makePart(cm, 'Wall_1', Vector3.new(12, 14.0, 1.2), CFrame.new(-194.0, 7.0, 116.6), Color3.fromRGB(44,48,44), Enum.Material.Slate)
end

return '02_BuildShellAndCorridors OK - parts=' .. tostring(partCount) .. ', rooms=' .. tostring(#roomsFolder:GetChildren()) .. ', corridors=' .. tostring(#corridorsFolder:GetChildren())