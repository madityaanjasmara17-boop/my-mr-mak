-- 04_DetailSectorsCD.luau
-- Rich Classic-Roblox architectural props & landmarks for Sector C (R09-R12) and Sector D (R13-R16)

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

local function makeLockedDoor(parent, name, pos, size, rotY, reqKey, labelText, actionText)
	local dm = Instance.new("Model")
	dm.Name = name
	pcall(function() dm.ModelStreamingMode = Enum.ModelStreamingMode.Atomic end)
	dm:SetAttribute("Locked", true)
	dm:SetAttribute("RequiredKey", reqKey)
	dm:SetAttribute("IsOpen", false)
	dm.Parent = parent
	local leaf = P(dm, "DoorLeaf", size, CFrame.new(pos) * CFrame.Angles(0, math.rad(rotY), 0), Color3.fromRGB(72, 76, 78), Enum.Material.CorrodedMetal)
	dm.PrimaryPart = leaf
	makeSign(dm, "DoorSign", Vector3.new(math.min(size.X - 1, 5.5), 1.4, 0.15),
		leaf.CFrame * CFrame.new(0, 1.5, -size.Z / 2 - 0.1),
		Color3.fromRGB(132, 34, 30), Color3.fromRGB(220, 185, 70), labelText, Color3.fromRGB(250, 244, 225))
	local pr = Instance.new("ProximityPrompt")
	pr.Name = "DoorPrompt"
	pr.ActionText = actionText or "Buka Pintu"
	pr.ObjectText = labelText
	pr.HoldDuration = 0.5
	pr.MaxActivationDistance = 8
	pr.RequiresLineOfSight = false
	pr.Parent = leaf
	return dm
end

local function clearProps(rid)
	local pf = rooms:WaitForChild(rid):WaitForChild("Props")
	for _, c in ipairs(pf:GetChildren()) do c:Destroy() end
	return pf
end

-- ============================================================================
-- R09: TEROWONGAN SERVIS SAMPING (X=[-18,66], Z=[-54,-36], H=14)
-- ============================================================================
do
	local pf = clearProps("R09")
	-- Continuous rusty upper steam pipes running along South upper wall (zero floor obstruction!)
	for i, py in ipairs({ 9.6, 11.2 }) do
		local pipe = P(pf, "SteamPipe_" .. i, Vector3.new(82, 0.9, 0.9), CFrame.new(24, py, -36.8), Color3.fromRGB(118, 68, 48), Enum.Material.CorrodedMetal, { CanCollide = false, CastShadow = false })
		pipe.Shape = Enum.PartType.Cylinder
	end
	-- Steam vents with subtle atmospheric steam particles
	for i, vx in ipairs({ -4, 24, 50 }) do
		local vent = P(pf, "SteamVent_" .. i, Vector3.new(0.8, 0.8, 0.8), CFrame.new(vx, 9.5, -37.3), Color3.fromRGB(72, 56, 48), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		local em = Instance.new("ParticleEmitter")
		em.Color = ColorSequence.new(Color3.fromRGB(205, 210, 215))
		em.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
		em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 3.5) })
		em.Lifetime = NumberRange.new(1.2, 2.4)
		em.Rate = 6
		em.Speed = NumberRange.new(2, 4)
		em.EmissionDirection = Enum.NormalId.Front
		em.Parent = vent
	end
	-- Glowing Red "SERVIS" Emergency Exit Signs at West & East ends
	makeSign(pf, "ExitSign_W", Vector3.new(3.6, 1.2, 0.25), CFrame.new(-14, 11.4, -45) * CFrame.Angles(0, math.rad(-90), 0), Color3.fromRGB(168, 28, 28), Color3.fromRGB(255, 190, 190), "JALUR SERVIS R09", Color3.fromRGB(255, 235, 235))
	makeSign(pf, "ExitSign_E", Vector3.new(3.6, 1.2, 0.25), CFrame.new(62, 11.4, -45) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(168, 28, 28), Color3.fromRGB(255, 190, 190), "JALUR SERVIS R09", Color3.fromRGB(255, 235, 235))
end

-- ============================================================================
-- R10: POS SINYAL REL KERETA MATI (X=[8,40], Z=[-18,8], H=16)
-- ============================================================================
do
	local pf = clearProps("R10")
	-- Iron Desk on East side holding Clue_RailSchedule (at [34, 3.2, -5])
	P(pf, "SignalDeskTop", Vector3.new(4.2, 0.35, 8.0), CFrame.new(34.5, 2.8, -5), Color3.fromRGB(64, 68, 66), Enum.Material.Metal)
	P(pf, "SignalDeskLegN", Vector3.new(3.8, 2.6, 0.45), CFrame.new(34.5, 1.3, -8.5), Color3.fromRGB(48, 50, 52), Enum.Material.Metal)
	P(pf, "SignalDeskLegS", Vector3.new(3.8, 2.6, 0.45), CFrame.new(34.5, 1.3, -1.5), Color3.fromRGB(48, 50, 52), Enum.Material.Metal)
	-- Warm Railroad Lantern on desk
	local lan = P(pf, "RailLantern", Vector3.new(0.8, 1.3, 0.8), CFrame.new(34.5, 3.65, -7.8), Color3.fromRGB(255, 196, 108), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local lpl = Instance.new("PointLight"); lpl.Color = Color3.fromRGB(255, 185, 95); lpl.Brightness = 1.6; lpl.Range = 18; lpl.Parent = lan

	-- Dead Railway Track Diorama along East wall alcove floor (decorative tracks + sleepers)
	for rz = -15, 5, 3.2 do
		P(pf, "RailSleeper_" .. rz, Vector3.new(4.0, 0.2, 0.65), CFrame.new(37.6, 0.1, rz), Color3.fromRGB(64, 46, 34), Enum.Material.Wood, { CanCollide = false, CastShadow = false })
	end
	P(pf, "DeadRailL", Vector3.new(0.25, 0.25, 22), CFrame.new(36.4, 0.28, -5), Color3.fromRGB(115, 76, 56), Enum.Material.CorrodedMetal, { CanCollide = false, CastShadow = false })
	P(pf, "DeadRailR", Vector3.new(0.25, 0.25, 22), CFrame.new(38.8, 0.28, -5), Color3.fromRGB(115, 76, 56), Enum.Material.CorrodedMetal, { CanCollide = false, CastShadow = false })
end

-- ============================================================================
-- R11: RUANG ARSIP PROYEK 1988 (X=[7,41], Z=[41,69], H=14)
-- ============================================================================
do
	local pf = clearProps("R11")
	-- Lockable Archive Door (North entry from Corridor_CenterSpine at [24, 6, 41.3], full 24-stud span!)
	makeLockedDoor(pf, "Door_R11", Vector3.new(24, 6.0, 41.3), Vector3.new(24.0, 12.0, 0.6), 0, "Key_ArchiveR11", "Pintu Ruang Arsip 1988", "Buka Pintu Arsip")

	-- Drafting & Archive Clue Desk in center-west holding Clue_Photo1988 ([16, 3.2, 57]) & Clue_Substation213 ([22, 3.2, 57])
	P(pf, "ArchiveDeskTop", Vector3.new(11.0, 0.4, 4.4), CFrame.new(19, 2.8, 57), Color3.fromRGB(88, 66, 46), Enum.Material.WoodPlanks)
	P(pf, "ArchiveDeskLegL", Vector3.new(0.5, 2.6, 4.0), CFrame.new(14, 1.3, 57), Color3.fromRGB(58, 44, 34), Enum.Material.Wood)
	P(pf, "ArchiveDeskLegR", Vector3.new(0.5, 2.6, 4.0), CFrame.new(24, 1.3, 57), Color3.fromRGB(58, 44, 34), Enum.Material.Wood)

	-- Rows of rusty metal filing cabinets along East & South-West walls
	for i, fx in ipairs({ 14, 18, 22 }) do
		P(pf, "FileCabinet_" .. i, Vector3.new(2.8, 6.2, 2.4), CFrame.new(fx, 3.1, 67.2), Color3.fromRGB(76, 82, 78), Enum.Material.CorrodedMetal)
	end
	for i, bp in ipairs({ {38, 46}, {38, 50}, {38, 54} }) do
		P(pf, "ArchiveBox_" .. i, Vector3.new(2.2, 2.0, 2.4), CFrame.new(bp[1], 1.0, bp[2]), Color3.fromRGB(132, 108, 78), Enum.Material.Cardboard, { CastShadow = false })
	end
	-- Stand under Safe_Archive1988 at [36, 3.0, 66]
	P(pf, "ArchiveSafePlinth", Vector3.new(4.0, 1.4, 4.0), CFrame.new(36, 0.7, 66), Color3.fromRGB(54, 56, 58), Enum.Material.Concrete)
end

-- ============================================================================
-- R12: SIMPANG TIGA TEROWONGAN & MOBIL TERBENGKALAI (X=[-10,58], Z=[89,137], H=20)
-- ============================================================================
do
	local pf = clearProps("R12")
	-- Iconic Central Tunnel Divider Pier ("R12" directional signage matching R12_simpang_mobil_tua.jpg!)
	-- Placed cleanly at X=14, Z=111 (compact 6x8 footprint leaving >= 20 studs clear loop ALL around!)
	P(pf, "R12_CenterPier", Vector3.new(6.5, 19.8, 8.0), CFrame.new(14, 9.9, 111), Color3.fromRGB(72, 74, 70), Enum.Material.Concrete)
	P(pf, "R12_PierCurb", Vector3.new(8.2, 0.6, 9.8), CFrame.new(14, 0.3, 111), Color3.fromRGB(88, 90, 86), Enum.Material.Concrete)
	makeSign(pf, "R12_SignW", Vector3.new(5.6, 4.2, 0.2), CFrame.new(10.65, 7.2, 111) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(64, 68, 64), Color3.fromRGB(40, 42, 40), "<- SEKTOR B / R06\nR12\nSEKTOR D ->", Color3.fromRGB(232, 232, 224))
	makeSign(pf, "R12_SignE", Vector3.new(5.6, 4.2, 0.2), CFrame.new(17.35, 7.2, 111) * CFrame.Angles(0, math.rad(-90), 0), Color3.fromRGB(64, 68, 64), Color3.fromRGB(40, 42, 40), "<- R11 ARSIP\nR12\nR13 SEGEL ->", Color3.fromRGB(232, 232, 224))

	-- Abandoned 1980s Dirty-White Sedan (body positioned around X=44, Z=122 so Trunk_OldSedan sits at rear X=38, Z=122!)
	local car = Instance.new("Model"); car.Name = "AbandonedSedan1980s"; car.Parent = pf
	local bodyCol = Color3.fromRGB(164, 160, 146)
	local chassis = P(car, "Chassis", Vector3.new(12.5, 2.1, 6.2), CFrame.new(44.5, 2.05, 122), bodyCol, Enum.Material.Metal)
	car.PrimaryPart = chassis
	P(car, "Cabin", Vector3.new(6.2, 1.8, 5.6), CFrame.new(44.2, 3.9, 122), bodyCol, Enum.Material.Metal)
	P(car, "Windshield", Vector3.new(0.25, 1.5, 5.2), CFrame.new(47.4, 3.85, 122) * CFrame.Angles(0, 0, math.rad(22)), Color3.fromRGB(45, 58, 66), Enum.Material.Glass, { Transparency = 0.45, CastShadow = false })
	P(car, "RearWindow", Vector3.new(0.25, 1.5, 5.2), CFrame.new(41.0, 3.85, 122) * CFrame.Angles(0, 0, math.rad(-22)), Color3.fromRGB(45, 58, 66), Enum.Material.Glass, { Transparency = 0.45, CastShadow = false })
	-- Popped open front hood matching reference render!
	P(car, "PoppedHood", Vector3.new(3.6, 0.25, 5.6), CFrame.new(49.2, 4.1, 122) * CFrame.Angles(0, 0, math.rad(-32)), bodyCol, Enum.Material.Metal, { CastShadow = false })
	-- 4 grounded wheels
	for _, wp in ipairs({ {40.4, 119.0}, {40.4, 125.0}, {48.6, 119.0}, {48.6, 125.0} }) do
		local w = P(car, "Wheel", Vector3.new(0.8, 2.1, 2.1), CFrame.new(wp[1], 1.05, wp[2]) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(28, 28, 30), Enum.Material.Rubber)
		w.Shape = Enum.PartType.Cylinder
	end
	-- Glowing Amber Hazard Lights (Front & Rear!)
	for _, hp in ipairs({ {38.15, 119.8}, {38.15, 124.2}, {50.85, 119.8}, {50.85, 124.2} }) do
		local hl = P(car, "HazardLight", Vector3.new(0.25, 0.65, 1.0), CFrame.new(hp[1], 2.2, hp[2]), Color3.fromRGB(255, 152, 32), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		if hp[1] < 40 and hp[2] < 122 then
			local hpl = Instance.new("PointLight"); hpl.Color = Color3.fromRGB(255, 148, 36); hpl.Brightness = 2.0; hpl.Range = 22; hpl.Parent = hl
		end
	end
	-- Scattered abandoned luggage near car (perimeter only)
	P(pf, "Suitcase_1", Vector3.new(2.2, 1.4, 1.2), CFrame.new(35.5, 0.7, 126.5) * CFrame.Angles(0, 0.4, 0), Color3.fromRGB(82, 54, 42), Enum.Material.Leather, { CastShadow = false })
	P(pf, "Crate_1", Vector3.new(2.4, 1.8, 2.4), CFrame.new(54, 0.9, 132), Color3.fromRGB(98, 76, 52), Enum.Material.WoodPlanks, { CastShadow = false })
end

-- ============================================================================
-- R13: DINDING BETON SEGEL LAMA (X=[86,130], Z=[14,46], H=18)
-- ============================================================================
do
	local pf = clearProps("R13")
	-- Iconic SealWall_Breakable blocking ONLY North breach opening (X=[98,118], Z=14) until Day 6 CS-03!
	local sealWall = Instance.new("Model")
	sealWall.Name = "SealWall_Breakable"
	sealWall:SetAttribute("Breached", false)
	sealWall:SetAttribute("DayToBreach", 6)
	sealWall.Parent = pf
	local slab = P(sealWall, "ConcreteSealSlab", Vector3.new(20.0, 14.0, 2.4), CFrame.new(108, 7.0, 14.2), Color3.fromRGB(84, 80, 76), Enum.Material.Concrete)
	sealWall.PrimaryPart = slab
	-- Glowing jagged crimson breach crack down center (Day 4 crack visual!)
	local crack = P(sealWall, "CrimsonCrack", Vector3.new(1.1, 10.5, 2.55), CFrame.new(108, 6.2, 14.2) * CFrame.Angles(0, 0, math.rad(8)), Color3.fromRGB(165, 22, 22), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local cpl = Instance.new("PointLight"); cpl.Color = Color3.fromRGB(220, 36, 32); cpl.Brightness = 2.0; cpl.Range = 22; cpl.Parent = crack
	-- Yellow-Black Hazard Tape crisscrossed across the seal wall
	P(sealWall, "HazardTape1", Vector3.new(19.0, 0.45, 0.08), CFrame.new(108, 3.8, 15.5) * CFrame.Angles(0, 0, math.rad(7)), Color3.fromRGB(215, 172, 32), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	P(sealWall, "HazardTape2", Vector3.new(19.0, 0.45, 0.08), CFrame.new(108, 3.6, 15.5) * CFrame.Angles(0, 0, math.rad(-7)), Color3.fromRGB(215, 172, 32), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	-- Yellow Paper Ofuda Talismans pasted across concrete face
	for i, op in ipairs({ {102.5, 8.8}, {104.2, 7.4}, {105.6, 9.5}, {111.5, 8.6}, {113.2, 6.8}, {114.6, 9.2}, {103.4, 5.6}, {112.4, 5.2} }) do
		P(sealWall, "OfudaPaper_" .. i, Vector3.new(0.85, 2.0, 0.06), CFrame.new(op[1], op[2], 15.46) * CFrame.Angles(0, 0, math.rad((i % 3 - 1) * 6)), Color3.fromRGB(226, 198, 128), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	end

	-- Normal Ending Steel Seal Gate (retracted to side wall until Day 7 Normal Ending closes it!)
	local gate = Instance.new("Model")
	gate.Name = "SealGate_NormalEnding"
	gate:SetAttribute("Closed", false)
	gate.Parent = pf
	local gSlab = P(gate, "SteelGateLeaf", Vector3.new(19.6, 13.5, 0.8), CFrame.new(108, 6.75, 16.5), Color3.fromRGB(68, 72, 76), Enum.Material.DiamondPlate, { Transparency = 0.85, CanCollide = false })
	gate.PrimaryPart = gSlab

	-- Steel Scaffolding on West side of Seal Wall (X=92, Z=19)
	P(pf, "ScaffoldDeck", Vector3.new(7.5, 0.35, 3.2), CFrame.new(92.5, 4.8, 19), Color3.fromRGB(115, 86, 58), Enum.Material.WoodPlanks)
	for _, sp in ipairs({ {89.2, 17.6}, {95.8, 17.6}, {89.2, 20.4}, {95.8, 20.4} }) do
		P(pf, "ScaffoldPole", Vector3.new(0.28, 7.2, 0.28), CFrame.new(sp[1], 3.6, sp[2]), Color3.fromRGB(110, 68, 52), Enum.Material.CorrodedMetal, { CastShadow = false })
	end
	-- Red Warning Beacon Pedestal on East side (X=122, Z=19)
	P(pf, "BeaconStand", Vector3.new(1.8, 5.2, 1.8), CFrame.new(122, 2.6, 19), Color3.fromRGB(72, 74, 76), Enum.Material.Metal)
	local rBeacon = P(pf, "SealRedBeacon", Vector3.new(1.1, 1.3, 1.1), CFrame.new(122, 5.85, 19), Color3.fromRGB(255, 36, 32), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local rpl = Instance.new("PointLight"); rpl.Color = Color3.fromRGB(255, 42, 36); rpl.Brightness = 2.6; rpl.Range = 24; rpl.Parent = rBeacon
end

-- ============================================================================
-- R14: KUIL SHINTO PINGGIR HUTAN (X=[130,182], Z=[8,52], H=24)
-- ============================================================================
do
	local pf = clearProps("R14")
	-- Mossy Stone Stepping Path from R13 exit (X=132) straight to Shinto Shrine Altar (X=170)
	for x = 134, 166, 4.5 do
		P(pf, "ShrineStone_" .. x, Vector3.new(3.6, 0.14, 6.2), CFrame.new(x, 0.07, 30), Color3.fromRGB(92, 96, 86), Enum.Material.Cobblestone, { CanCollide = false, CastShadow = false })
	end
	-- Weathered Vermilion Torii Gate straddling the path (X=150, Z=30)
	local toriiCol = Color3.fromRGB(168, 44, 34)
	P(pf, "ToriiBaseL", Vector3.new(2.0, 2.2, 2.0), CFrame.new(150, 1.1, 22), Color3.fromRGB(64, 68, 60), Enum.Material.Rock)
	P(pf, "ToriiBaseR", Vector3.new(2.0, 2.2, 2.0), CFrame.new(150, 1.1, 38), Color3.fromRGB(64, 68, 60), Enum.Material.Rock)
	P(pf, "ToriiPillarL", Vector3.new(1.5, 14.0, 1.5), CFrame.new(150, 9.2, 22), toriiCol, Enum.Material.Wood)
	P(pf, "ToriiPillarR", Vector3.new(1.5, 14.0, 1.5), CFrame.new(150, 9.2, 38), toriiCol, Enum.Material.Wood)
	P(pf, "ToriiNuki", Vector3.new(1.2, 1.2, 21.0), CFrame.new(150, 13.6, 30), toriiCol, Enum.Material.Wood)
	P(pf, "ToriiKasagi", Vector3.new(2.2, 1.4, 24.0), CFrame.new(150, 16.4, 30), Color3.fromRGB(48, 32, 28), Enum.Material.Wood)
	-- Shimenawa rope + white shide paper zigzags
	P(pf, "ShimenawaRope", Vector3.new(0.7, 0.7, 15.0), CFrame.new(149.2, 12.6, 30), Color3.fromRGB(168, 146, 98), Enum.Material.Fabric, { CanCollide = false, CastShadow = false })
	for i, sz in ipairs({ 25, 28, 32, 35 }) do
		P(pf, "Shide_" .. i, Vector3.new(0.1, 1.4, 0.55), CFrame.new(149.1, 11.7, sz), Color3.fromRGB(238, 236, 228), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
	end

	-- 4 Glowing Stone Lanterns (Tōrō) lining the shrine approach
	for i, lp in ipairs({ {142, 23}, {142, 37}, {158, 23}, {158, 37} }) do
		P(pf, "ToroBase_" .. i, Vector3.new(1.6, 3.6, 1.6), CFrame.new(lp[1], 1.8, lp[2]), Color3.fromRGB(92, 96, 86), Enum.Material.Rock)
		local glow = P(pf, "ToroFlame_" .. i, Vector3.new(1.0, 1.1, 1.0), CFrame.new(lp[1], 4.15, lp[2]), Color3.fromRGB(255, 198, 108), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		P(pf, "ToroCap_" .. i, Vector3.new(2.2, 0.8, 2.2), CFrame.new(lp[1], 5.1, lp[2]), Color3.fromRGB(82, 86, 78), Enum.Material.Rock, { CastShadow = false })
		if i <= 2 then
			local lpl = Instance.new("PointLight"); lpl.Color = Color3.fromRGB(255, 188, 98); lpl.Brightness = 1.6; lpl.Range = 22; lpl.Parent = glow
		end
	end

	-- Wooden Shinto Shrine Pavilion (X=[166,179], Z=[21,39]) enclosing Box_ShrineOffering at [170, 2.4, 30]
	P(pf, "ShrineDeck", Vector3.new(12, 1.0, 16), CFrame.new(172.5, 0.5, 30), Color3.fromRGB(84, 62, 42), Enum.Material.WoodPlanks)
	P(pf, "ShrineWallBack", Vector3.new(1.2, 10, 15), CFrame.new(178, 6.0, 30), Color3.fromRGB(76, 54, 38), Enum.Material.Wood)
	P(pf, "ShrineColL", Vector3.new(1.0, 10, 1.0), CFrame.new(167, 6.0, 23), Color3.fromRGB(92, 64, 44), Enum.Material.Wood)
	P(pf, "ShrineColR", Vector3.new(1.0, 10, 1.0), CFrame.new(167, 6.0, 37), Color3.fromRGB(92, 64, 44), Enum.Material.Wood)
	-- Sweeping Dark Shrine Roof
	P(pf, "ShrineRoof", Vector3.new(15, 2.2, 20), CFrame.new(172.5, 12.1, 30), Color3.fromRGB(44, 48, 52), Enum.Material.Slate)

	-- Interactive Shrine Bell: Bell_ShrineR14 (bell at [167, 8.5, 30], reachable pull rope at chest height Y=3.4..8.4)
	local bellModel = Instance.new("Model"); bellModel.Name = "Bell_ShrineR14"; bellModel:SetAttribute("Rung", false); bellModel.Parent = pf
	local bellRope = P(bellModel, "BellRope", Vector3.new(0.4, 5.0, 0.4), CFrame.new(167, 5.9, 30), Color3.fromRGB(186, 156, 104), Enum.Material.Fabric, { CanCollide = false, CastShadow = false })
	local bellBody = P(bellModel, "BrassBell", Vector3.new(1.6, 1.6, 1.6), CFrame.new(167, 8.5, 30), Color3.fromRGB(198, 162, 72), Enum.Material.Metal)
	bellBody.Shape = Enum.PartType.Ball
	bellModel.PrimaryPart = bellRope
	local bpr = Instance.new("ProximityPrompt")
	bpr.Name = "BellPrompt"
	bpr.ActionText = "Bunyikan Lonceng Kuil"
	bpr.ObjectText = "Lonceng Suzu Kuil Shinto"
	bpr.HoldDuration = 0.5
	bpr.MaxActivationDistance = 10
	bpr.RequiresLineOfSight = false
	bpr.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow
	bpr.Parent = bellRope
end

-- ============================================================================
-- R15: RUANG GARDU LISTRIK BAWAH TANAH (X=[104,150], Z=[64,100], H=18)
-- ============================================================================
do
	local pf = clearProps("R15")
	makeLockedDoor(pf, "Door_R15", Vector3.new(104.3, 5.5, 82), Vector3.new(0.6, 11, 15.6), 0, "None", "Gerbang Gardu Listrik R15", "Buka Gerbang Gardu")
	-- Start Door_R15 unlocked/openable cleanly on Day 5
	local d15 = pf:FindFirstChild("Door_R15")
	if d15 then
		d15:SetAttribute("Locked", false)
		d15.PrimaryPart.CanCollide = false
		d15.PrimaryPart.Transparency = 0.75
	end

	-- 2 Massive Caged High-Voltage Transformers on West-South & West-North (clear center & right wall for Breakers_VaultR15 at [146, 4.5, 82])
	for i, tz in ipairs({ 72, 92 }) do
		P(pf, "TransformerCore_" .. i, Vector3.new(8.5, 8.2, 6.4), CFrame.new(122, 4.1, tz), Color3.fromRGB(68, 76, 82), Enum.Material.Metal)
		P(pf, "TransformerCoil_" .. i, Vector3.new(6.8, 1.8, 4.8), CFrame.new(122, 9.1, tz), Color3.fromRGB(142, 96, 52), Enum.Material.CorrodedMetal, { CastShadow = false })
		makeSign(pf, "HVWarn_" .. i, Vector3.new(3.6, 2.2, 0.15), CFrame.new(126.35, 5.2, tz) * CFrame.Angles(0, math.rad(-90), 0), Color3.fromRGB(218, 178, 32), Color3.fromRGB(24, 24, 24), "AWAS!\nTEGANGAN TINGGI", Color3.fromRGB(24, 24, 24))
		-- Subtle electric blue spark emitter
		local spk = P(pf, "SparkNode_" .. i, Vector3.new(0.4, 0.4, 0.4), CFrame.new(122, 10.2, tz), Color3.fromRGB(120, 210, 255), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		local em = Instance.new("ParticleEmitter")
		em.Color = ColorSequence.new(Color3.fromRGB(125, 220, 255))
		em.Size = NumberSequence.new(0.25)
		em.Lifetime = NumberRange.new(0.2, 0.45)
		em.Rate = 5
		em.Speed = NumberRange.new(4, 9)
		em.SpreadAngle = Vector2.new(180, 180)
		em.Parent = spk
	end
	-- Heavy black power cables across floor to Breakers_VaultR15
	for _, cz in ipairs({ 79, 82, 85 }) do
		P(pf, "FloorCable_" .. cz, Vector3.new(20, 0.25, 0.45), CFrame.new(136, 0.125, cz), Color3.fromRGB(26, 28, 30), Enum.Material.Rubber, { CanCollide = false, CastShadow = false })
	end
end

-- ============================================================================
-- R16: KAMAR MAYAT DARURAT / BUNKER ISOLASI (X=[110,144], Z=[100,126], H=14)
-- ============================================================================
do
	local pf = clearProps("R16")
	-- Lockable Bunker Door (North wall shared with R15 at [127, 5, 100])
	makeLockedDoor(pf, "Door_R16", Vector3.new(127, 5.5, 100.3), Vector3.new(11.6, 11, 0.6), 0, "Key_BunkerR16", "Pintu Bunker Medis R16", "Buka Bunker Isolasi")

	-- Rusted Steel Hospital Isolation Beds on West & East sides
	for i, bx in ipairs({ 115, 139 }) do
		P(pf, "HospitalBedFrame_" .. i, Vector3.new(4.2, 1.8, 7.6), CFrame.new(bx, 0.9, 113), Color3.fromRGB(108, 114, 110), Enum.Material.CorrodedMetal)
		P(pf, "HospitalMattress_" .. i, Vector3.new(3.8, 0.65, 7.2), CFrame.new(bx, 2.1, 113), Color3.fromRGB(156, 166, 154), Enum.Material.Fabric, { CastShadow = false })
		P(pf, "BedHeadboard_" .. i, Vector3.new(4.2, 3.6, 0.35), CFrame.new(bx, 1.8, 116.8), Color3.fromRGB(98, 104, 100), Enum.Material.Metal)
	end
	-- Hanging pale-green translucent medical privacy curtain near Hide_R16_MedCurtain
	P(pf, "CurtainRail", Vector3.new(0.2, 0.2, 8.5), CFrame.new(118.5, 9.2, 119), Color3.fromRGB(145, 150, 148), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	P(pf, "MedicalCurtain", Vector3.new(0.18, 8.0, 8.2), CFrame.new(118.5, 5.2, 119), Color3.fromRGB(132, 178, 156), Enum.Material.Fabric, { Transparency = 0.25, CanCollide = false, CastShadow = false })
end

return "04_DetailSectorsCD OK - parts=" .. tostring(partCount)
