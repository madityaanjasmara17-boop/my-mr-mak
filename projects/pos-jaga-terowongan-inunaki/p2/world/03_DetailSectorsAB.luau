-- 03_DetailSectorsAB.luau
-- Rich Classic-Roblox architectural props & landmarks for Sector A (R01-R04) and Sector B (R05-R08)

local Workspace = game:GetService("Workspace")
local rooms = Workspace:WaitForChild("InunakiComplex"):WaitForChild("Rooms")

local partCount = 0
local function P(parent, name, size, cf, col, mat, props)
	local p = Instance.new("Part")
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

local function makeSign(parent, name, size, cf, bgCol, borderCol, text, textCol)
	local b = P(parent, name, size, cf, bgCol, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 42
	sg.Parent = b
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = bgCol
	f.BorderSizePixel = 3
	f.BorderColor3 = borderCol
	f.Parent = sg
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(0.94, 0.9)
	t.Position = UDim2.fromScale(0.03, 0.05)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextColor3 = textCol or Color3.fromRGB(240, 232, 208)
	t.TextScaled = true
	t.Font = Enum.Font.GothamBold
	t.Parent = f
	return b
end

local function clearProps(rid)
	local pf = rooms:WaitForChild(rid):WaitForChild("Props")
	for _, c in ipairs(pf:GetChildren()) do c:Destroy() end
	return pf
end

-- ============================================================================
-- R01: POS JAGA UTAMA (X=[-144,-116], Z=[52,76], H=14)
-- ============================================================================
do
	local pf = clearProps("R01")
	-- Panoramic guardhouse observation window on North wall (X=[-128,-118], Z=52.3, Y=[3.5,9.5])
	P(pf, "GuardWindowGlass", Vector3.new(9.8, 5.8, 0.2), CFrame.new(-123, 6.5, 52.3), Color3.fromRGB(165, 200, 215), Enum.Material.Glass, { Transparency = 0.72, CastShadow = false })
	P(pf, "GuardWindowMullion", Vector3.new(0.3, 6.0, 0.45), CFrame.new(-123, 6.5, 52.3), Color3.fromRGB(45, 48, 50), Enum.Material.Metal, { CastShadow = false })
	P(pf, "GuardWindowSill", Vector3.new(10.2, 0.35, 1.0), CFrame.new(-123, 3.55, 52.6), Color3.fromRGB(64, 52, 42), Enum.Material.Wood)

	-- Main L-shaped Shift Control Desk under window / North wall (Radio_ShiftDesk sits at [-130, 3.3, 57])
	P(pf, "ShiftDeskTop", Vector3.new(12, 0.4, 4.2), CFrame.new(-127, 3.0, 56.8), Color3.fromRGB(78, 56, 40), Enum.Material.WoodPlanks)
	P(pf, "ShiftDeskLegL", Vector3.new(0.5, 2.8, 3.8), CFrame.new(-132.5, 1.4, 56.8), Color3.fromRGB(48, 44, 42), Enum.Material.Metal)
	P(pf, "ShiftDeskLegR", Vector3.new(0.5, 2.8, 3.8), CFrame.new(-121.5, 1.4, 56.8), Color3.fromRGB(48, 44, 42), Enum.Material.Metal)
	P(pf, "ShiftDeskDrawer", Vector3.new(3.2, 2.6, 3.6), CFrame.new(-123.3, 1.3, 56.8), Color3.fromRGB(62, 46, 34), Enum.Material.Wood)
	-- Swivel guard chair (grounded at Y=0)
	P(pf, "GuardChairBase", Vector3.new(1.8, 0.25, 1.8), CFrame.new(-128, 0.125, 60.5), Color3.fromRGB(36, 38, 40), Enum.Material.Metal, { CastShadow = false })
	P(pf, "GuardChairStem", Vector3.new(0.35, 1.5, 0.35), CFrame.new(-128, 1.0, 60.5), Color3.fromRGB(48, 50, 54), Enum.Material.Metal, { CastShadow = false })
	P(pf, "GuardChairSeat", Vector3.new(2.0, 0.3, 2.0), CFrame.new(-128, 1.85, 60.5), Color3.fromRGB(52, 44, 38), Enum.Material.Fabric, { CastShadow = false })
	P(pf, "GuardChairBack", Vector3.new(2.0, 2.1, 0.3), CFrame.new(-128, 3.0, 61.4), Color3.fromRGB(52, 44, 38), Enum.Material.Fabric, { CastShadow = false })

	-- 4-Channel CRT CCTV Monitor Bank (matching R01 reference!)
	local cctvLabels = { "CAM-01\nMULUT R05", "CAM-02\nKORIDOR R06", "CAM-03\nSIMPANG R12", "CAM-04\nSEGEL R13" }
	for i = 1, 4 do
		local mx = -126.2 + (i - 1) * 1.95
		P(pf, "CCTV_Housing_" .. i, Vector3.new(1.75, 1.45, 1.35), CFrame.new(mx, 3.95, 55.6), Color3.fromRGB(44, 46, 48), Enum.Material.Plastic, { CastShadow = false })
		local scr = makeSign(pf, "CCTV_Screen_" .. i, Vector3.new(1.5, 1.15, 0.08), CFrame.new(mx, 3.95, 56.31) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(18, 36, 26), Color3.fromRGB(68, 125, 86), cctvLabels[i], Color3.fromRGB(130, 245, 165))
		scr.Material = Enum.Material.Neon
	end

	-- Warm Desk Lamp
	P(pf, "DeskLampBase", Vector3.new(0.9, 0.2, 0.9), CFrame.new(-131.6, 3.3, 55.8), Color3.fromRGB(58, 72, 62), Enum.Material.Metal, { CastShadow = false })
	P(pf, "DeskLampArm", Vector3.new(0.18, 1.4, 0.18), CFrame.new(-131.6, 4.1, 55.8), Color3.fromRGB(58, 72, 62), Enum.Material.Metal, { CastShadow = false })
	local lampHead = P(pf, "DeskLampShade", Vector3.new(0.9, 0.55, 0.9), CFrame.new(-131.3, 4.7, 56.1), Color3.fromRGB(255, 220, 150), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local dpl = Instance.new("PointLight"); dpl.Color = Color3.fromRGB(255, 210, 145); dpl.Brightness = 1.4; dpl.Range = 16; dpl.Parent = lampHead

	-- Wall Task & Rules Board on East wall (X = -116.8)
	makeSign(pf, "ShiftTaskBoard", Vector3.new(7.5, 4.2, 0.25), CFrame.new(-116.8, 6.2, 64) * CFrame.Angles(0, math.rad(90), 0),
		Color3.fromRGB(36, 46, 38), Color3.fromRGB(130, 96, 56),
		"PAPAN TUGAS SHIFT MALAM\n1. Cek Radio Meja & CCTV-01 (R05)\n2. Jaga Genset (R04) tetap menyala\n3. JANGAN dekati Dinding Segel R13!\n4. Tidur di Mess R03 setelah tugas selesai.",
		Color3.fromRGB(238, 242, 225))
end

-- ============================================================================
-- R02: GERBANG PALANG & POS POM BENSIN TUA (X=[-200,-144], Z=[52,92], H=20)
-- ============================================================================
do
	local pf = clearProps("R02")
	-- White painted road lane dashes running North-South from R02 straight into R05
	for z = 55, 89, 7 do
		P(pf, "RoadDash_" .. z, Vector3.new(0.45, 0.04, 3.6), CFrame.new(-168, 0.02, z), Color3.fromRGB(195, 195, 185), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	end

	-- Iconic Red-White Barrier Gate (X=-168, Z=60 — arm raised slightly high or clearable to side so players walk freely!)
	P(pf, "BarrierPostL", Vector3.new(1.8, 4.2, 1.8), CFrame.new(-155, 2.1, 60), Color3.fromRGB(115, 74, 52), Enum.Material.CorrodedMetal)
	local beacon = P(pf, "BarrierBeacon", Vector3.new(0.9, 0.9, 0.9), CFrame.new(-155, 4.65, 60), Color3.fromRGB(255, 48, 42), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local bpl = Instance.new("PointLight"); bpl.Color = Color3.fromRGB(255, 50, 40); bpl.Brightness = 2.0; bpl.Range = 20; bpl.Parent = beacon
	P(pf, "BarrierPostR", Vector3.new(1.0, 3.4, 1.0), CFrame.new(-179, 1.7, 60), Color3.fromRGB(115, 74, 52), Enum.Material.CorrodedMetal)
	-- Raised angled barrier arm (32 deg up so players & NPCs pass underneath effortlessly without snagging!)
	local armAnchor = CFrame.new(-155.5, 3.6, 60) * CFrame.Angles(0, 0, math.rad(-26))
	for seg = 0, 9 do
		local col = (seg % 2 == 0) and Color3.fromRGB(210, 48, 42) or Color3.fromRGB(228, 228, 224)
		P(pf, "BarrierArm_" .. seg, Vector3.new(2.2, 0.45, 0.35), armAnchor * CFrame.new(-1.2 - seg * 2.2, 0, 0), col, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	end

	-- Vintage Japanese Gas Station Canopy + Kiosk (West side of R02: X=[-196,-178], Z=[68,88])
	P(pf, "GasIslandSlab", Vector3.new(16, 0.5, 18), CFrame.new(-188, 0.25, 78), Color3.fromRGB(76, 78, 76), Enum.Material.Concrete)
	-- 4 rusted canopy steel pillars
	for _, cp in ipairs({ {-195, 70}, {-181, 70}, {-195, 86}, {-181, 86} }) do
		P(pf, "CanopyPillar", Vector3.new(1.0, 12.0, 1.0), CFrame.new(cp[1], 6.5, cp[2]), Color3.fromRGB(98, 62, 48), Enum.Material.CorrodedMetal)
	end
	-- Corrugated canopy roof + fascia
	P(pf, "CanopyRoof", Vector3.new(18, 1.6, 20), CFrame.new(-188, 13.0, 78), Color3.fromRGB(96, 66, 52), Enum.Material.CorrodedMetal)
	local tube = P(pf, "CanopyCyanTube", Vector3.new(0.6, 0.4, 9.0), CFrame.new(-187, 12.0, 78), Color3.fromRGB(165, 245, 255), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local tpl = Instance.new("PointLight"); tpl.Color = Color3.fromRGB(165, 238, 255); tpl.Brightness = 2.0; tpl.Range = 30; tpl.Parent = tube

	-- Vintage Gas Pump
	P(pf, "GasPumpBody", Vector3.new(2.2, 5.2, 1.8), CFrame.new(-182.5, 3.1, 74), Color3.fromRGB(156, 146, 132), Enum.Material.CorrodedMetal)
	makeSign(pf, "GasPumpMeter", Vector3.new(1.6, 1.4, 0.12), CFrame.new(-181.35, 4.4, 74) * CFrame.Angles(0, math.rad(-90), 0), Color3.fromRGB(28, 32, 30), Color3.fromRGB(95, 95, 90), "0088 ¥\nREGULER", Color3.fromRGB(230, 215, 165))
	-- Rusty Oil Drums beside kiosk
	for i, dp in ipairs({ {-182.5, 84.5, Color3.fromRGB(132, 48, 42)}, {-185.0, 85.2, Color3.fromRGB(48, 72, 118)} }) do
		local drum = P(pf, "OilDrum_" .. i, Vector3.new(2.2, 3.2, 2.2), CFrame.new(dp[1], 2.1, dp[2]), dp[3], Enum.Material.CorrodedMetal)
		drum.Shape = Enum.PartType.Cylinder
		drum.CFrame = CFrame.new(dp[1], 2.1, dp[2]) * CFrame.Angles(0, 0, math.rad(90))
	end

	-- Tall Mountain Streetlamp with warm fog cone
	P(pf, "StreetLampPole", Vector3.new(0.7, 16, 0.7), CFrame.new(-152, 8, 76), Color3.fromRGB(58, 60, 62), Enum.Material.Metal)
	P(pf, "StreetLampArm", Vector3.new(4.2, 0.4, 0.4), CFrame.new(-154, 15.8, 76), Color3.fromRGB(58, 60, 62), Enum.Material.Metal, { CastShadow = false })
	local sl = P(pf, "StreetLampBulb", Vector3.new(1.4, 0.4, 0.8), CFrame.new(-156, 15.5, 76), Color3.fromRGB(255, 205, 130), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local spl = Instance.new("SpotLight"); spl.Face = Enum.NormalId.Bottom; spl.Angle = 72; spl.Brightness = 3.2; spl.Range = 36; spl.Color = Color3.fromRGB(255, 200, 128); spl.Parent = sl
end

-- ============================================================================
-- R03: RUANG ISTIRAHAT & MESS PETUGAS (X=[-140,-116], Z=[76,96], H=12)
-- ============================================================================
do
	local pf = clearProps("R03")
	-- Nightstand on West wall supporting Clue_Diary0417 (at [-135, 2.8, 82])
	P(pf, "Nightstand", Vector3.new(3.2, 2.5, 2.8), CFrame.new(-135, 1.25, 82), Color3.fromRGB(78, 56, 40), Enum.Material.Wood)
	-- Mini Fridge in SW corner
	P(pf, "MiniFridge", Vector3.new(2.8, 4.2, 2.6), CFrame.new(-137.5, 2.1, 93.5), Color3.fromRGB(168, 174, 170), Enum.Material.Metal)
	-- Wall First-Aid Cabinet on East wall
	makeSign(pf, "FirstAidCabinet", Vector3.new(2.6, 3.0, 0.9), CFrame.new(-117.1, 5.5, 81) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(220, 224, 220), Color3.fromRGB(185, 42, 42), "+\nP3K", Color3.fromRGB(195, 38, 38))
	-- Small rug in center
	P(pf, "MessRug", Vector3.new(7.5, 0.06, 5.5), CFrame.new(-128, 0.03, 86), Color3.fromRGB(84, 54, 46), Enum.Material.Fabric, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
end

-- ============================================================================
-- R04: GUDANG GENSET & BENGKEL PERALATAN (X=[-188,-156], Z=[92,120], H=16)
-- ============================================================================
do
	local pf = clearProps("R04")
	-- Workbench along East wall (X=-158.5, Z=102)
	P(pf, "WorkbenchTop", Vector3.new(3.4, 0.4, 10.0), CFrame.new(-158.8, 3.0, 102), Color3.fromRGB(86, 62, 42), Enum.Material.WoodPlanks)
	for _, lz in ipairs({ 97.6, 106.4 }) do
		P(pf, "BenchLeg", Vector3.new(3.0, 2.8, 0.45), CFrame.new(-158.8, 1.4, lz), Color3.fromRGB(52, 54, 56), Enum.Material.Metal)
	end
	-- Spare Fuse box prop on workbench
	P(pf, "SpareFuseCase", Vector3.new(1.4, 0.6, 1.8), CFrame.new(-158.8, 3.5, 100.5), Color3.fromRGB(180, 145, 55), Enum.Material.Metal, { CastShadow = false })
	-- Wall Main Fuse Box on North wall
	makeSign(pf, "WallFusePanel", Vector3.new(2.8, 3.6, 0.7), CFrame.new(-164, 5.8, 93.1) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(68, 72, 74), Color3.fromRGB(205, 165, 45), "PANEL SEKERING\n220V / 3-FASA", Color3.fromRGB(245, 205, 70))
	-- Red Fuel Jerrycans near generator
	for i, jp in ipairs({ {-181, 103}, {-181, 106.2}, {-178.5, 104.5} }) do
		P(pf, "Jerrycan_" .. i, Vector3.new(1.2, 2.1, 1.7), CFrame.new(jp[1], 1.05, jp[2]) * CFrame.Angles(0, math.rad(i * 18), 0), Color3.fromRGB(178, 36, 32), Enum.Material.Metal, { CastShadow = false })
	end
	-- Wooden Cable Spools in SE corner
	for i, sp in ipairs({ {-161, 115}, {-165, 116} }) do
		local c = P(pf, "CableSpool_" .. i, Vector3.new(2.8, 3.4, 3.4), CFrame.new(sp[1], 1.4, sp[2]) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(112, 82, 52), Enum.Material.Wood)
		c.Shape = Enum.PartType.Cylinder
	end
end

-- ============================================================================
-- R05: PELATARAN MULUT TEROWONGAN & RAMBU LARANGAN (X=[-192,-128], Z=[8,52], H=24)
-- ============================================================================
do
	local pf = clearProps("R05")
	-- Iconic Mossy Concrete Tunnel Portal Facade on East edge (X = -129, framing opening Z=[18,42])
	P(pf, "PortalWallN", Vector3.new(3.2, 20, 10), CFrame.new(-129.6, 10, 13), Color3.fromRGB(68, 72, 66), Enum.Material.Concrete)
	P(pf, "PortalWallS", Vector3.new(3.2, 20, 10), CFrame.new(-129.6, 10, 47), Color3.fromRGB(68, 72, 66), Enum.Material.Concrete)
	P(pf, "PortalHeader", Vector3.new(3.6, 6.5, 44), CFrame.new(-129.6, 17.25, 30), Color3.fromRGB(62, 68, 60), Enum.Material.Concrete)
	-- Moss accents on portal cornice
	P(pf, "PortalMoss1", Vector3.new(3.9, 1.4, 18), CFrame.new(-129.6, 20.6, 24), Color3.fromRGB(48, 68, 42), Enum.Material.Grass, { CanCollide = false, CastShadow = false })
	P(pf, "PortalMoss2", Vector3.new(3.9, 1.2, 14), CFrame.new(-129.6, 20.5, 40), Color3.fromRGB(46, 64, 38), Enum.Material.Grass, { CanCollide = false, CastShadow = false })
	-- Iconic Header Plaque: OLD INUNAKI TUNNEL
	makeSign(pf, "TunnelPortalPlaque", Vector3.new(16, 3.2, 0.35), CFrame.new(-131.5, 16.5, 30) * CFrame.Angles(0, math.rad(90), 0),
		Color3.fromRGB(44, 46, 44), Color3.fromRGB(130, 130, 120),
		"OLD INUNAKI TUNNEL\n旧犬鳴トンネル", Color3.fromRGB(224, 222, 210))

	-- Yellow-Black Chevron Concrete Barriers (angled neatly to sides leaving 16-stud center lane clear!)
	for i, bp in ipairs({ {-148, 16, 12}, {-148, 44, -12}, {-166, 16, 6} }) do
		local bar = P(pf, "ConcreteBarrier_" .. i, Vector3.new(2.2, 3.2, 7.2), CFrame.new(bp[1], 1.6, bp[2]) * CFrame.Angles(0, math.rad(bp[3]), 0), Color3.fromRGB(98, 100, 96), Enum.Material.Concrete)
		P(pf, "BarrierStripe_" .. i, Vector3.new(2.3, 0.7, 7.0), bar.CFrame * CFrame.new(0, 0.7, 0), Color3.fromRGB(210, 168, 36), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	end

	-- Iconic Rusty Warning Sign: DILARANG MASUK — BATAS DESA LAMA
	P(pf, "WarnSignPost", Vector3.new(0.45, 7.5, 0.45), CFrame.new(-144, 3.75, 40), Color3.fromRGB(82, 54, 42), Enum.Material.CorrodedMetal)
	makeSign(pf, "WarnSignBoard", Vector3.new(6.5, 3.4, 0.25), CFrame.new(-144, 6.2, 40) * CFrame.Angles(0, math.rad(115), 0),
		Color3.fromRGB(168, 38, 32), Color3.fromRGB(230, 215, 180),
		"PERINGATAN!\nDILARANG MASUK\nBATAS DESA LAMA", Color3.fromRGB(252, 245, 225))

	-- Special Prop: CCTV_01 Pole Camera (exact manifest coord [-142, 12, 44])
	local cctvModel = Instance.new("Model"); cctvModel.Name = "CCTV_01"; cctvModel.Parent = pf
	P(cctvModel, "Pole", Vector3.new(0.55, 12.2, 0.55), CFrame.new(-142, 6.1, 44), Color3.fromRGB(58, 62, 64), Enum.Material.Metal)
	local camHead = P(cctvModel, "CameraHead", Vector3.new(1.1, 0.9, 1.8), CFrame.lookAt(Vector3.new(-142, 12, 44), Vector3.new(-132, 6, 30)), Color3.fromRGB(185, 188, 185), Enum.Material.Metal)
	cctvModel.PrimaryPart = camHead
	local led = P(cctvModel, "RecLED", Vector3.new(0.25, 0.25, 0.25), camHead.CFrame * CFrame.new(0.3, 0.2, -0.92), Color3.fromRGB(255, 40, 40), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local lpl = Instance.new("PointLight"); lpl.Color = Color3.fromRGB(255, 45, 45); lpl.Brightness = 1.2; lpl.Range = 8; lpl.Parent = led
end

-- ============================================================================
-- R06: KORIDOR TEROWONGAN BARAT — SEGMEN 1 (X=[-128,-38], Z=[17,43], H=18)
-- ============================================================================
do
	local pf = clearProps("R06")
	-- Yellow Electrical Panel "B1" on North wall (X=-104, Z=17.9)
	makeSign(pf, "Panel_B1", Vector3.new(3.2, 4.0, 0.7), CFrame.new(-104, 5.2, 18.0) * CFrame.Angles(0, math.rad(180), 0),
		Color3.fromRGB(198, 158, 36), Color3.fromRGB(40, 40, 36),
		"PANEL B1\nTEGANGAN TINGGI", Color3.fromRGB(28, 28, 26))

	-- Damp Tunnel Water Puddles (thin glossy non-colliding puddles)
	for i, pp in ipairs({ {-116, 30, 8, 5}, {-88, 28, 10, 6}, {-54, 31, 9, 5} }) do
		P(pf, "Puddle_" .. i, Vector3.new(pp[3], 0.04, pp[4]), CFrame.new(pp[1], 0.02, pp[2]), Color3.fromRGB(26, 34, 40), Enum.Material.Glass, { Transparency = 0.35, Reflectance = 0.45, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	end

	-- 3 Clearable Rockslide Rubble Piles (OBJ-07) — offset to walls so center 18+ stud path stays 100% passable!
	local rubbles = {
		{ name = "Rubble_1", pos = Vector3.new(-110, 0, 37) },
		{ name = "Rubble_2", pos = Vector3.new(-84, 0, 23) },
		{ name = "Rubble_3", pos = Vector3.new(-56, 0, 37) },
	}
	for _, r in ipairs(rubbles) do
		local m = Instance.new("Model"); m.Name = r.name; m:SetAttribute("ClearableRubble", true); m.Parent = pf
		local main = P(m, "RockCore", Vector3.new(4.2, 2.4, 3.6), CFrame.new(r.pos + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, math.rad(18), 0), Color3.fromRGB(74, 72, 68), Enum.Material.Rock)
		m.PrimaryPart = main
		P(m, "RockSub1", Vector3.new(2.8, 1.8, 2.4), CFrame.new(r.pos + Vector3.new(-1.8, 0.9, 0.8)) * CFrame.Angles(0.1, 0.5, 0.2), Color3.fromRGB(64, 64, 62), Enum.Material.Slate, { CastShadow = false })
		P(m, "RockSub2", Vector3.new(2.4, 1.6, 2.6), CFrame.new(r.pos + Vector3.new(1.9, 0.8, -0.6)) * CFrame.Angles(-0.15, -0.4, 0.1), Color3.fromRGB(80, 76, 70), Enum.Material.Rock, { CastShadow = false })
		local pr = Instance.new("ProximityPrompt")
		pr.Name = "ClearPrompt"
		pr.ActionText = "Singkirkan Batu Longsor"
		pr.ObjectText = "Tumpukan Batu Terowongan"
		pr.HoldDuration = 1.5
		pr.MaxActivationDistance = 8
		pr.RequiresLineOfSight = false
		pr.Parent = main
	end
end

-- ============================================================================
-- R07: BILIK TELEPON DARURAT SOS (X=[-84,-62], Z=[-3,17], H=14)
-- ============================================================================
do
	local pf = clearProps("R07")
	-- Glass-fronted Emergency SOS Telephone Booth Enclosure framing Phone_SOSBooth at [-73, 4.2, 1]
	P(pf, "BoothBack", Vector3.new(5.2, 8.6, 0.4), CFrame.new(-73, 4.3, -1.6), Color3.fromRGB(58, 66, 62), Enum.Material.Concrete)
	P(pf, "BoothSideL", Vector3.new(0.25, 8.6, 4.2), CFrame.new(-75.5, 4.3, 0.5), Color3.fromRGB(165, 200, 195), Enum.Material.Glass, { Transparency = 0.65, CastShadow = false })
	P(pf, "BoothSideR", Vector3.new(0.25, 8.6, 4.2), CFrame.new(-70.5, 4.3, 0.5), Color3.fromRGB(165, 200, 195), Enum.Material.Glass, { Transparency = 0.65, CastShadow = false })
	P(pf, "BoothRoof", Vector3.new(5.4, 0.5, 4.6), CFrame.new(-73, 8.85, 0.5), Color3.fromRGB(150, 38, 34), Enum.Material.Metal)
	makeSign(pf, "SOSHeader", Vector3.new(4.8, 1.3, 0.2), CFrame.new(-73, 9.75, 2.75) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(178, 32, 32), Color3.fromRGB(240, 236, 220), "DARURAT — SOS", Color3.fromRGB(255, 250, 240))
	-- Severed hanging cable on right inner wall
	P(pf, "SeveredCable", Vector3.new(0.16, 2.6, 0.16), CFrame.new(-71.4, 2.3, -0.6) * CFrame.Angles(0.18, 0, -0.22), Color3.fromRGB(24, 24, 26), Enum.Material.Rubber, { CanCollide = false, CastShadow = false })
end

-- ============================================================================
-- R08: RUANG PANEL KONTROL & POMPA DRAINASE (X=[-84,-48], Z=[43,73], H=16)
-- ============================================================================
do
	local pf = clearProps("R08")
	-- Heavy Green Industrial Drainage Pump Unit (center-west, leaving clear path to Safe_PumpRoom at [-54, 3.2, 67])
	P(pf, "PumpPlinth", Vector3.new(12, 0.8, 6.5), CFrame.new(-68, 0.4, 58), Color3.fromRGB(64, 68, 66), Enum.Material.Concrete)
	local cyl = P(pf, "PumpDrum", Vector3.new(7.5, 4.2, 4.2), CFrame.new(-68, 3.0, 58), Color3.fromRGB(48, 96, 68), Enum.Material.Metal)
	cyl.Shape = Enum.PartType.Cylinder
	P(pf, "PumpPipeUpL", Vector3.new(1.2, 10, 1.2), CFrame.new(-72, 9.5, 58), Color3.fromRGB(64, 88, 72), Enum.Material.CorrodedMetal)
	P(pf, "PumpPipeUpR", Vector3.new(1.2, 10, 1.2), CFrame.new(-64, 9.5, 58), Color3.fromRGB(64, 88, 72), Enum.Material.CorrodedMetal)

	-- 2 Interactive Pressure Valves (Valve_1 & Valve_2, OBJ-07)
	for i, vx in ipairs({ -72, -64 }) do
		local vm = Instance.new("Model"); vm.Name = "Valve_" .. i; vm:SetAttribute("PumpValve", i); vm.Parent = pf
		local stem = P(vm, "Stem", Vector3.new(0.5, 0.5, 1.6), CFrame.new(vx, 4.0, 54.8), Color3.fromRGB(74, 78, 76), Enum.Material.Metal)
		local wheel = P(vm, "Wheel", Vector3.new(0.35, 2.0, 2.0), CFrame.new(vx, 4.0, 54.0) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(188, 42, 36), Enum.Material.Metal)
		wheel.Shape = Enum.PartType.Cylinder
		vm.PrimaryPart = wheel
		local pr = Instance.new("ProximityPrompt")
		pr.Name = "ValvePrompt"
		pr.ActionText = "Putar Katup Pompa #" .. i
		pr.ObjectText = "Katup Drainase"
		pr.HoldDuration = 1.5
		pr.MaxActivationDistance = 7
		pr.RequiresLineOfSight = false
		pr.Parent = wheel
	end

	-- Metal Desk supporting Safe_PumpRoom at [-54, 3.2, 67]
	P(pf, "SafeTableTop", Vector3.new(4.8, 0.35, 4.2), CFrame.new(-54, 2.0, 67), Color3.fromRGB(66, 70, 74), Enum.Material.Metal)
	for _, off in ipairs({ {-2.0, -1.7}, {2.0, -1.7}, {-2.0, 1.7}, {2.0, 1.7} }) do
		P(pf, "SafeTableLeg", Vector3.new(0.3, 1.85, 0.3), CFrame.new(-54 + off[1], 0.925, 67 + off[2]), Color3.fromRGB(52, 56, 58), Enum.Material.Metal, { CastShadow = false })
	end
end

return "03_DetailSectorsAB OK - parts=" .. tostring(partCount)
