-- 05_DetailSectorE.luau
-- Rich Classic-Roblox architectural props & landmarks for Sector E (R17-R20):
-- Forbidden Inunaki Village Gate, Headman Tatami House, Ritual Stone Well Plaza, and North Cliff Escape!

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

local function makeSign(parent, name, size, cf, bgCol, borderCol, text, textCol, emissive)
	local b = P(parent, name, size, cf, bgCol, emissive and Enum.Material.Neon or Enum.Material.Wood, { CanCollide = false, CastShadow = false })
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

local function makeVillageHutFacade(parent, name, center, rotY)
	local m = Instance.new("Model"); m.Name = name; m.Parent = parent
	local baseCF = CFrame.new(center) * CFrame.Angles(0, math.rad(rotY), 0)
	local woodDark = Color3.fromRGB(48, 36, 28)
	local roofCol = Color3.fromRGB(36, 38, 42)
	-- Grounded traditional wooden village wall facade + porch eaves + glowing crimson paper lantern
	P(m, "WallBody", Vector3.new(14, 10, 6), baseCF * CFrame.new(0, 5, 0), woodDark, Enum.Material.WoodPlanks)
	P(m, "ShojiWindow", Vector3.new(5.5, 4.8, 0.2), baseCF * CFrame.new(0, 4.6, 3.08), Color3.fromRGB(168, 152, 126), Enum.Material.Fabric, { CanCollide = false, CastShadow = false })
	P(m, "PorchEave", Vector3.new(16, 1.2, 9), baseCF * CFrame.new(0, 10.6, 1.2), roofCol, Enum.Material.Slate)
	P(m, "RoofPeak", Vector3.new(15, 3.2, 6.5), baseCF * CFrame.new(0, 12.6, 0), roofCol, Enum.Material.Slate, { CastShadow = false })
	-- Porch pillars
	P(m, "PorchPillarL", Vector3.new(0.8, 10, 0.8), baseCF * CFrame.new(-6.6, 5, 4.6), woodDark, Enum.Material.Wood)
	P(m, "PorchPillarR", Vector3.new(0.8, 10, 0.8), baseCF * CFrame.new(6.6, 5, 4.6), woodDark, Enum.Material.Wood)
	-- Glowing Red Village Lantern hanging under eave
	local lantern = P(m, "RedLantern", Vector3.new(1.1, 1.8, 1.1), baseCF * CFrame.new(5.2, 8.8, 4.6), Color3.fromRGB(235, 42, 36), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local pl = Instance.new("PointLight"); pl.Color = Color3.fromRGB(235, 46, 38); pl.Brightness = 1.8; pl.Range = 22; pl.Parent = lantern
	return m
end

-- ============================================================================
-- R17: GERBANG KAYU DESA INUNAKI (X=[86,140], Z=[-40,-2], H=24)
-- ============================================================================
do
	local pf = clearProps("R17")
	-- Jagged Breached Concrete Wall Edges framing South arrival from R13 (Z=-3.5, leaving X=[98,118] 20-stud wide opening!)
	P(pf, "BreachWallL", Vector3.new(11, 11.5, 2.2), CFrame.new(92.5, 5.75, -3.5), Color3.fromRGB(72, 74, 70), Enum.Material.Concrete)
	P(pf, "BreachWallR", Vector3.new(19, 11.5, 2.2), CFrame.new(128.5, 5.75, -3.5), Color3.fromRGB(72, 74, 70), Enum.Material.Concrete)
	-- Protruding rusty rebar rods from jagged edges
	for i, ry in ipairs({ 3.2, 6.0, 8.8 }) do
		P(pf, "RebarL_" .. i, Vector3.new(2.2, 0.22, 0.22), CFrame.new(98.6, ry, -3.5) * CFrame.Angles(0, 0, math.rad(i * 7 - 10)), Color3.fromRGB(115, 62, 46), Enum.Material.CorrodedMetal, { CanCollide = false, CastShadow = false })
		P(pf, "RebarR_" .. i, Vector3.new(2.2, 0.22, 0.22), CFrame.new(118.4, ry, -3.5) * CFrame.Angles(0, 0, math.rad(10 - i * 7)), Color3.fromRGB(115, 62, 46), Enum.Material.CorrodedMetal, { CanCollide = false, CastShadow = false })
	end

	-- Iconic Dark Weathered Wooden Village Torii Gate (centered at X=108, Z=-16, wide 18-stud inner opening!)
	local darkWood = Color3.fromRGB(52, 38, 28)
	P(pf, "VillageToriiL", Vector3.new(2.0, 17.5, 2.0), CFrame.new(98, 8.75, -16), darkWood, Enum.Material.Wood)
	P(pf, "VillageToriiR", Vector3.new(2.0, 17.5, 2.0), CFrame.new(118, 8.75, -16), darkWood, Enum.Material.Wood)
	P(pf, "VillageToriiNuki", Vector3.new(25.0, 1.5, 1.4), CFrame.new(108, 14.2, -16), darkWood, Enum.Material.Wood)
	P(pf, "VillageToriiKasagi", Vector3.new(28.5, 2.0, 2.4), CFrame.new(108, 17.8, -16), Color3.fromRGB(40, 28, 22), Enum.Material.Wood)
	P(pf, "VillageShimenawa", Vector3.new(19.0, 0.9, 0.9), CFrame.new(108, 13.0, -15.2), Color3.fromRGB(142, 118, 78), Enum.Material.Fabric, { CanCollide = false, CastShadow = false })
	-- Red cursed ofuda strips hanging from village Torii
	for i, ox in ipairs({ 102, 105, 108, 111, 114 }) do
		P(pf, "RedOfuda_" .. i, Vector3.new(0.85, 2.2, 0.08), CFrame.new(ox, 11.4, -15.0), Color3.fromRGB(168, 32, 28), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	end

	-- Iconic Village Sign matching R17_gerbang_desa_inunaki.jpg: DESA INUNAKI — HUKUM TIDAK BERLAKU
	P(pf, "InunakiSignPost", Vector3.new(0.6, 7.2, 0.6), CFrame.new(121, 3.6, -12), darkWood, Enum.Material.Wood)
	makeSign(pf, "InunakiSignBoard", Vector3.new(8.2, 3.6, 0.35), CFrame.new(121, 6.2, -12) * CFrame.Angles(0, math.rad(165), math.rad(-3)),
		Color3.fromRGB(36, 26, 20), Color3.fromRGB(142, 52, 42),
		"DESA INUNAKI —\nHUKUM TIDAK BERLAKU", Color3.fromRGB(242, 232, 208), false)

	-- Cobblestone Village Street running North into R19
	P(pf, "VillageStreet", Vector3.new(18, 0.08, 36), CFrame.new(108, 0.04, -21), Color3.fromRGB(64, 62, 58), Enum.Material.Cobblestone, { CanCollide = false, CastShadow = false })

	-- Leaning Wooden Utility Poles & Red Ground Mist Emitter
	for i, up in ipairs({ {91, -24, 4}, {132, -28, -5} }) do
		P(pf, "UtilityPole_" .. i, Vector3.new(0.8, 18, 0.8), CFrame.new(up[1], 9, up[2]) * CFrame.Angles(0, 0, math.rad(up[3])), Color3.fromRGB(48, 38, 30), Enum.Material.Wood)
		P(pf, "UtilityCross_" .. i, Vector3.new(4.5, 0.35, 0.35), CFrame.new(up[1], 16.5, up[2]), Color3.fromRGB(48, 38, 30), Enum.Material.Wood, { CanCollide = false, CastShadow = false })
	end
	local mistNode = P(pf, "RedMistEmitter", Vector3.new(26, 0.5, 18), CFrame.new(108, 1.0, -24), Color3.fromRGB(180, 32, 32), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false })
	local mist = Instance.new("ParticleEmitter")
	mist.Color = ColorSequence.new(Color3.fromRGB(175, 42, 46))
	mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.5, 0.72), NumberSequenceKeypoint.new(1, 1) })
	mist.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 8), NumberSequenceKeypoint.new(1, 16) })
	mist.Lifetime = NumberRange.new(4, 7)
	mist.Rate = 4
	mist.Speed = NumberRange.new(0.6, 1.8)
	mist.Parent = mistNode
end

-- ============================================================================
-- R18: RUMAH KEPALA DESA TUA (X=[158,198], Z=[-58,-24], H=16)
-- ============================================================================
do
	local pf = clearProps("R18")
	-- Traditional Tatami Floor Mat Grid (thin 0.06 mats neatly tiled on top of wooden floorboards)
	for ix = 0, 2 do
		for iz = 0, 1 do
			local tx = 166 + ix * 9.2
			local tz = -47 + iz * 11.5
			P(pf, "TatamiBorder_" .. ix .. "_" .. iz, Vector3.new(8.8, 0.05, 10.6), CFrame.new(tx, 0.025, tz), Color3.fromRGB(36, 44, 34), Enum.Material.Fabric, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
			P(pf, "TatamiMat_" .. ix .. "_" .. iz, Vector3.new(8.2, 0.08, 10.0), CFrame.new(tx, 0.04, tz), Color3.fromRGB(142, 134, 96), Enum.Material.Fabric, { CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
		end
	end
	-- Decorative Shoji Sliding Screen Partitions on North/South walls
	for i, sx in ipairs({ 166, 178, 190 }) do
		P(pf, "ShojiPanelN_" .. i, Vector3.new(6.8, 8.6, 0.25), CFrame.new(sx, 4.3, -57.1), Color3.fromRGB(205, 194, 166), Enum.Material.Fabric, { CanCollide = false, CastShadow = false })
	end
	-- Ancestral Village Altar on East Wall (Box_HeadmanAltar sits at [190, 2.8, -41])
	P(pf, "AltarTable", Vector3.new(4.2, 2.2, 10.0), CFrame.new(190.5, 1.1, -41), Color3.fromRGB(48, 28, 22), Enum.Material.Wood)
	P(pf, "AltarBackdrop", Vector3.new(0.4, 9.5, 9.0), CFrame.new(196.8, 5.2, -41), Color3.fromRGB(64, 34, 26), Enum.Material.Wood)
	makeSign(pf, "AncestralScroll", Vector3.new(3.2, 6.2, 0.12), CFrame.new(196.45, 6.4, -41) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(214, 196, 152), Color3.fromRGB(92, 42, 28), "犬鳴村\nKEPALA DESA\n1988", Color3.fromRGB(38, 24, 22), false)
	-- Red Ritual Candles on Altar
	for i, cz in ipairs({ -44.5, -37.5 }) do
		P(pf, "RedCandle_" .. i, Vector3.new(0.35, 1.2, 0.35), CFrame.new(190.5, 2.8, cz), Color3.fromRGB(185, 34, 30), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
		local fl = P(pf, "CandleFlame_" .. i, Vector3.new(0.28, 0.45, 0.28), CFrame.new(190.5, 3.6, cz), Color3.fromRGB(255, 168, 62), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		local cpl = Instance.new("PointLight"); cpl.Color = Color3.fromRGB(255, 148, 56); cpl.Brightness = 1.6; cpl.Range = 18; cpl.Parent = fl
	end
end

-- ============================================================================
-- R19: SUMUR BATU & LAPANGAN RITUAL (X=[86,158], Z=[-104,-40], H=26)
-- ============================================================================
do
	local pf = clearProps("R19")
	local wx, wz = 122, -72
	-- Concentric Stone Ritual Plaza Ring around central stone well (matching R19_sumur_lapangan_ritual.jpg!)
	local outerDisk = P(pf, "RitualPlazaOuter", Vector3.new(0.18, 42, 42), CFrame.new(wx, 0.09, wz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(68, 72, 66), Enum.Material.Cobblestone, { CanCollide = false, CastShadow = false })
	outerDisk.Shape = Enum.PartType.Cylinder
	local innerDisk = P(pf, "RitualPlazaInner", Vector3.new(0.24, 24, 24), CFrame.new(wx, 0.12, wz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(54, 58, 54), Enum.Material.Slate, { CanCollide = false, CastShadow = false })
	innerDisk.Shape = Enum.PartType.Cylinder

	-- Central Chained Stone Well: Well_Center (exact manifest coord [122, 2.5, -72])
	local well = Instance.new("Model"); well.Name = "Well_Center"; well.Parent = pf
	local plinth = P(well, "WellBase", Vector3.new(0.8, 11.2, 11.2), CFrame.new(wx, 0.4, wz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(64, 68, 62), Enum.Material.Rock)
	plinth.Shape = Enum.PartType.Cylinder
	local rim = P(well, "WellRim", Vector3.new(4.2, 9.2, 9.2), CFrame.new(wx, 2.5, wz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(74, 78, 70), Enum.Material.Cobblestone)
	rim.Shape = Enum.PartType.Cylinder
	well.PrimaryPart = rim
	-- Dark abyss core inside well top
	local abyss = P(well, "WellAbyss", Vector3.new(0.3, 6.8, 6.8), CFrame.new(wx, 4.55, wz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(12, 8, 12), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	abyss.Shape = Enum.PartType.Cylinder
	-- Rusty Iron Chains wrapped around well rim
	for _, cy in ipairs({ 1.8, 3.3 }) do
		local chain = P(well, "WellChain", Vector3.new(0.55, 9.6, 9.6), CFrame.new(wx, cy, wz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(108, 56, 38), Enum.Material.CorrodedMetal, { CanCollide = false, CastShadow = false })
		chain.Shape = Enum.PartType.Cylinder
	end
	-- Dark Cursed Spirit Embers rising from the well
	local ember = Instance.new("ParticleEmitter")
	ember.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 42, 36)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(24, 18, 24)), ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 10, 14)) })
	ember.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0.15) })
	ember.Lifetime = NumberRange.new(2.2, 4.2)
	ember.Rate = 14
	ember.Speed = NumberRange.new(2.0, 4.5)
	ember.EmissionDirection = Enum.NormalId.Top
	ember.Parent = abyss

	-- 4 Traditional Dark-Wood Village House Facades framing the 4 corners (creating the 4 Pilar Eaves hiding landmarks!)
	-- VillageHouse_SE placed at (142, 0, -44) angled along South edge so R18->R19 doorway (X=158, Z=[-55..-43]) stays 100% unobstructed!
	makeVillageHutFacade(pf, "VillageHouse_NW", Vector3.new(95, 0, -96), -45)
	makeVillageHutFacade(pf, "VillageHouse_NE", Vector3.new(149, 0, -96), 45)
	makeVillageHutFacade(pf, "VillageHouse_SW", Vector3.new(95, 0, -48), -135)
	makeVillageHutFacade(pf, "VillageHouse_SE", Vector3.new(140, 0, -44), 165)
end

-- ============================================================================
-- R20: JALUR KELUAR DARURAT TEBING UTARA (X=[100,158], Z=[-144,-104], H=24)
-- ============================================================================
do
	local pf = clearProps("R20")
	-- Massive Industrial Steel North Cliff Exit Gate (CliffGate_R20 at [129, 8, -104], flanked by rock cliff walls!)
	P(pf, "CliffFlankW", Vector3.new(17, 24, 4.5), CFrame.new(108.5, 12, -104), Color3.fromRGB(52, 54, 52), Enum.Material.Rock)
	P(pf, "CliffFlankE", Vector3.new(17, 24, 4.5), CFrame.new(149.5, 12, -104), Color3.fromRGB(52, 54, 52), Enum.Material.Rock)
	-- Giant Steel Portal Frame around 24-stud opening (X=[117,141])
	P(pf, "GateFrameL", Vector3.new(3.2, 22, 4.8), CFrame.new(117.5, 11, -104), Color3.fromRGB(54, 60, 66), Enum.Material.CorrodedMetal)
	P(pf, "GateFrameR", Vector3.new(3.2, 22, 4.8), CFrame.new(140.5, 11, -104), Color3.fromRGB(54, 60, 66), Enum.Material.CorrodedMetal)
	P(pf, "GateHeader", Vector3.new(28, 8.5, 5.0), CFrame.new(129, 17.75, -104), Color3.fromRGB(48, 54, 60), Enum.Material.Metal)
	-- Hydraulic Side Pistons
	for _, px in ipairs({ 115.2, 142.8 }) do
		local pist = P(pf, "HydraulicPiston", Vector3.new(1.4, 16, 1.4), CFrame.new(px, 9.5, -106.5), Color3.fromRGB(132, 138, 142), Enum.Material.Metal, { CastShadow = false })
		pist.Shape = Enum.PartType.Cylinder
		pist.CFrame = CFrame.new(px, 9.5, -106.5) * CFrame.Angles(0, 0, math.rad(90))
	end
	-- Glowing Cyan R20 Emergency Sign matching R20_jalur_keluar_tebing.jpg!
	makeSign(pf, "R20_CyanHeaderSign", Vector3.new(16.5, 5.2, 0.3), CFrame.new(129, 17.8, -106.6), Color3.fromRGB(22, 34, 42), Color3.fromRGB(95, 220, 235), "R20\nJALUR KELUAR DARURAT\nTEBING UTARA", Color3.fromRGB(145, 245, 255), false)
	makeSign(pf, "R20_CyanHeaderSignS", Vector3.new(16.5, 5.2, 0.3), CFrame.new(129, 17.8, -101.4) * CFrame.Angles(0, math.rad(180), 0), Color3.fromRGB(22, 34, 42), Color3.fromRGB(95, 220, 235), "R20\nJALUR KELUAR DARURAT\nTEBING UTARA", Color3.fromRGB(145, 245, 255), false)

	-- Lockable Massive Steel Cliff Gate Door Leaf (opened by Key_CliffGateR20 on Day 7!)
	local gate = Instance.new("Model")
	gate.Name = "CliffGate_R20"
	gate:SetAttribute("Locked", true)
	gate:SetAttribute("RequiredKey", "Key_CliffGateR20")
	gate:SetAttribute("IsOpen", false)
	gate.Parent = pf
	local gateLeaf = P(gate, "GateDoorLeaf", Vector3.new(20.0, 13.5, 1.2), CFrame.new(129, 6.75, -104), Color3.fromRGB(62, 68, 72), Enum.Material.DiamondPlate)
	gate.PrimaryPart = gateLeaf
	P(gate, "GateHazardStrip", Vector3.new(19.6, 1.0, 1.35), CFrame.new(129, 1.4, -104), Color3.fromRGB(215, 172, 34), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	local gpr = Instance.new("ProximityPrompt")
	gpr.Name = "CliffGatePrompt"
	gpr.ActionText = "Buka Gerbang Tebing Utara"
	gpr.ObjectText = "Gerbang Baja Tebing R20"
	gpr.HoldDuration = 1.5
	gpr.MaxActivationDistance = 10
	gpr.RequiresLineOfSight = false
	gpr.Parent = gateLeaf

	-- North Cliff Steel Highway Guardrail along Z = -142.8 (so players look out over the deep pine canyon safely!)
	for x = 103, 155, 6.5 do
		P(pf, "GuardrailPost_" .. x, Vector3.new(0.45, 3.8, 0.45), CFrame.new(x, 1.9, -142.8), Color3.fromRGB(96, 102, 106), Enum.Material.Metal)
	end
	P(pf, "GuardrailBeamTop", Vector3.new(56, 0.6, 0.35), CFrame.new(129, 3.2, -142.8), Color3.fromRGB(118, 124, 128), Enum.Material.Metal)
	P(pf, "GuardrailBeamMid", Vector3.new(56, 0.45, 0.35), CFrame.new(129, 1.9, -142.8), Color3.fromRGB(118, 124, 128), Enum.Material.Metal)

	-- Waiting Rescue Evacuation Truck: EvacTruck_R20 (exact manifest coord [124, 3, -126])
	local truck = Instance.new("Model"); truck.Name = "EvacTruck_R20"; truck.Parent = pf
	local tCF = CFrame.new(124, 0, -126) * CFrame.Angles(0, math.rad(14), 0)
	local body = P(truck, "TruckChassis", Vector3.new(15.5, 2.4, 7.2), tCF * CFrame.new(0, 2.4, 0), Color3.fromRGB(82, 92, 74), Enum.Material.Metal)
	truck.PrimaryPart = body
	P(truck, "TruckCab", Vector3.new(6.2, 3.4, 6.8), tCF * CFrame.new(3.8, 5.2, 0), Color3.fromRGB(92, 102, 82), Enum.Material.Metal)
	P(truck, "TruckBed", Vector3.new(8.2, 2.4, 6.8), tCF * CFrame.new(-3.6, 4.7, 0), Color3.fromRGB(72, 78, 66), Enum.Material.DiamondPlate)
	P(truck, "TruckStripe", Vector3.new(15.6, 0.55, 7.3), tCF * CFrame.new(0, 2.8, 0), Color3.fromRGB(224, 186, 42), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	P(truck, "TruckWindshield", Vector3.new(0.25, 2.1, 6.2), tCF * CFrame.new(6.95, 5.3, 0), Color3.fromRGB(52, 72, 82), Enum.Material.Glass, { Transparency = 0.4, CastShadow = false })
	-- Roof Amber Lightbar
	local lbar = P(truck, "AmberLightbar", Vector3.new(1.0, 0.65, 3.8), tCF * CFrame.new(4.2, 7.2, 0), Color3.fromRGB(255, 168, 38), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local lpl = Instance.new("PointLight"); lpl.Color = Color3.fromRGB(255, 172, 48); lpl.Brightness = 2.4; lpl.Range = 28; lpl.Parent = lbar
	-- Bright Headlights shining toward Gate
	for _, hz in ipairs({ -2.4, 2.4 }) do
		local hl = P(truck, "Headlight", Vector3.new(0.3, 0.9, 1.2), tCF * CFrame.new(7.8, 2.8, hz), Color3.fromRGB(255, 242, 200), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		local sl = Instance.new("SpotLight"); sl.Face = Enum.NormalId.Right; sl.Angle = 55; sl.Brightness = 4.0; sl.Range = 48; sl.Color = Color3.fromRGB(255, 238, 190); sl.Parent = hl
	end
	-- 4 grounded heavy truck tires
	for _, tw in ipairs({ {-5.2, -3.5}, {-5.2, 3.5}, {5.0, -3.5}, {5.0, 3.5} }) do
		local w = P(truck, "TruckWheel", Vector3.new(1.1, 2.8, 2.8), tCF * CFrame.new(tw[1], 1.4, tw[2]) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(26, 26, 28), Enum.Material.Rubber)
		w.Shape = Enum.PartType.Cylinder
	end
	-- CS-04 Evac Trigger Prompt on Truck
	local epr = Instance.new("ProximityPrompt")
	epr.Name = "EvacuatePrompt"
	epr.ActionText = "Naik Truk Evakuasi (Tamat!)"
	epr.ObjectText = "Truk Evakuasi Tebing Utara"
	epr.HoldDuration = 1.5
	epr.MaxActivationDistance = 12
	epr.RequiresLineOfSight = false
	epr.Parent = body

	-- Golden Dawn Horizon Glow over the North Cliff Valley (dramatic warm-vs-cold contrast!)
	local dawnGlow = P(pf, "DawnHorizonGlow", Vector3.new(1, 1, 1), CFrame.new(129, 18, -158), Color3.fromRGB(255, 198, 120), Enum.Material.Neon, { Transparency = 1, CanCollide = false, CastShadow = false })
	local dpl = Instance.new("PointLight"); dpl.Color = Color3.fromRGB(255, 192, 112); dpl.Brightness = 2.8; dpl.Range = 60; dpl.Parent = dawnGlow
end

return "05_DetailSectorE OK - parts=" .. tostring(partCount)
