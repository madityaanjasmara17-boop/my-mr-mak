-- 06_BuildInteractablesWaypointsAndProps.luau
-- Completes Place 2 (Kompleks Terowongan Lama Inunaki) Studio world deployment:
--   1. Anti-swap Workspace attribute ExpectedPlaceRole = "PLAY" + Streaming verification
--   2. All 13 server-authoritative interactive world objects (Workspace.InunakiComplex.Interactables, ModelStreamingMode=Atomic)
--   3. All 6 physical zero-guessing Clues (Rooms.<R>.Clues) + uploaded 2D Decal boards from AssetIds.Images
--   4. All 27 Hiding Spots across R01-R20 (Rooms.<R>.HidingSpots, CollectionService tag "HidingSpot")
--   5. SpecialProps interaction polish (CCTV_01 ground box, Panel_B1_R06, Door_ServiceR09, SealWall/SealGate prompts, Atomic streaming)
--   6. Checkpoints (SpawnLocation Spawn_R01 + CP_1..CP_7) & Waypoints (EntitySpawns, CutsceneCams, PatrolWaypoints)
--   7. Non-colliding decorative parts set CanQuery=false / CanTouch=false for crisp Pathfinding & LOS raycasts
-- 100% Roblox Studio native, idempotent on re-runs.

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

-- 1. Anti-Swap Lock 2 & Streaming Safeguard
Workspace:SetAttribute("ExpectedPlaceRole", "PLAY")
Workspace.StreamingEnabled = true
Workspace.StreamingMinRadius = 96
Workspace.StreamingTargetRadius = 256
Workspace.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic

local root = Workspace:WaitForChild("InunakiComplex")
local roomsFolder = root:WaitForChild("Rooms")
local interactablesFolder = root:WaitForChild("Interactables")
local checkpointsFolder = root:WaitForChild("Checkpoints")
local waypointsFolder = root:WaitForChild("Waypoints")

local function ensureFolder(parent, name)
	local f = parent:FindFirstChild(name)
	if f and f:IsA("Folder") then
		return f
	end
	if f then f:Destroy() end
	local nf = Instance.new("Folder")
	nf.Name = name
	nf.Parent = parent
	return nf
end

local entitySpawnsFolder = ensureFolder(waypointsFolder, "EntitySpawns")
local cutsceneCamsFolder = ensureFolder(waypointsFolder, "CutsceneCams")
local patrolWaypointsFolder = ensureFolder(waypointsFolder, "PatrolWaypoints")

-- Clear idempotent target folders
local function clearChildren(folder)
	for _, c in ipairs(folder:GetChildren()) do
		c:Destroy()
	end
end

clearChildren(interactablesFolder)
clearChildren(checkpointsFolder)
clearChildren(entitySpawnsFolder)
clearChildren(cutsceneCamsFolder)
clearChildren(patrolWaypointsFolder)

for _, rm in ipairs(roomsFolder:GetChildren()) do
	local hs = rm:FindFirstChild("HidingSpots")
	if hs then clearChildren(hs) end
	local cl = rm:FindFirstChild("Clues")
	if cl then clearChildren(cl) end
end

-- Verified Uploaded Image IDs (from p2/AssetIds.luau, Experience Use granted to Universe 10782067917)
local IMAGES = {
	MegaMasterMap = "rbxassetid://75397111936298",
	WarningTunnelEntrance = "rbxassetid://113487489657250",
	Archive1988Evidence = "rbxassetid://86804964358073",
	PropsLoreSheet = "rbxassetid://77689808971964",
}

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
		for k, v in pairs(props) do
			p[k] = v
		end
	end
	p.Parent = parent
	partCount += 1
	return p
end

local function makeSurfaceText(parent, face, bgCol, borderCol, text, textCol, pps)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = pps or 48
	sg.Parent = parent
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = bgCol
	f.BorderSizePixel = 3
	f.BorderColor3 = borderCol
	f.Parent = sg
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(0.92, 0.88)
	t.Position = UDim2.fromScale(0.04, 0.06)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextColor3 = textCol or Color3.fromRGB(242, 236, 218)
	t.TextScaled = true
	t.TextWrapped = true
	t.Font = Enum.Font.GothamBold
	t.Parent = f
	return sg
end

local function addPrompt(parentPart, name, actionText, objectText, holdDur, maxDist)
	local existing = parentPart:FindFirstChild(name)
	if existing then existing:Destroy() end
	local pr = Instance.new("ProximityPrompt")
	pr.Name = name or "InteractPrompt"
	pr.ActionText = actionText
	pr.ObjectText = objectText
	pr.HoldDuration = holdDur or 0
	pr.MaxActivationDistance = maxDist or 8
	pr.KeyboardKeyCode = Enum.KeyCode.E
	pr.GamepadKeyCode = Enum.KeyCode.ButtonX
	pr.RequiresLineOfSight = false
	pr.Parent = parentPart
	return pr
end

local function makeAtomicModel(parent, name, attrs)
	local m = Instance.new("Model")
	m.Name = name
	pcall(function()
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	end)
	if attrs then
		for k, v in pairs(attrs) do
			m:SetAttribute(k, v)
		end
	end
	m.Parent = parent
	return m
end

local function addGlowLight(part, col, brightness, range)
	local pl = Instance.new("PointLight")
	pl.Color = col
	pl.Brightness = brightness or 1.4
	pl.Range = range or 14
	pl.Shadows = false
	pl.Parent = part
	return pl
end

-- ============================================================================
-- 2. ALL 13 SERVER-AUTHORITATIVE INTERACTIVE WORLD OBJECTS
-- ============================================================================

-- 2.1 Radio_ShiftDesk (R01, [-130, 3.3, 57] resting cleanly on ShiftDeskTop Y=3.2)
do
	local m = makeAtomicModel(interactablesFolder, "Radio_ShiftDesk", {
		InteractId = "Radio_ShiftDesk",
		Room = "R01",
	})
	local dock = P(m, "ChargerDock", Vector3.new(1.5, 0.28, 1.2), CFrame.new(-130, 3.34, 57), Color3.fromRGB(36, 38, 42), Enum.Material.Metal)
	local body = P(m, "RadioBody", Vector3.new(1.1, 1.35, 0.55), CFrame.new(-130, 4.05, 57) * CFrame.Angles(math.rad(-10), 0, 0), Color3.fromRGB(46, 50, 54), Enum.Material.Plastic)
	m.PrimaryPart = body
	P(m, "Antenna", Vector3.new(0.1, 1.4, 0.1), CFrame.new(-129.65, 5.15, 56.92), Color3.fromRGB(28, 30, 32), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	local led = P(m, "Channel4LED", Vector3.new(0.22, 0.22, 0.12), CFrame.new(-130.3, 4.45, 57.28), Color3.fromRGB(72, 245, 118), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(led, Color3.fromRGB(72, 245, 118), 1.4, 10)
	makeSurfaceText(body, Enum.NormalId.Back, Color3.fromRGB(24, 34, 28), Color3.fromRGB(78, 224, 118), "RADIO CH-4\nSHIFT MALAM", Color3.fromRGB(165, 255, 185), 60)
	addPrompt(body, "InteractPrompt", "Gunakan Radio", "Radio Meja Shift", 0.0, 7)
	local _ = dock
end

-- 2.2 Bed_AdvanceDay (R03, [-122, 2.2, 88] grounded Y=0 with open under-bed clearance)
do
	local m = makeAtomicModel(interactablesFolder, "Bed_AdvanceDay", {
		InteractId = "Bed_AdvanceDay",
		Room = "R03",
	})
	local frame = P(m, "BedFrame", Vector3.new(4.6, 0.35, 7.6), CFrame.new(-122, 1.4, 88), Color3.fromRGB(64, 68, 72), Enum.Material.Metal)
	local mattress = P(m, "Mattress", Vector3.new(4.2, 0.75, 7.2), CFrame.new(-122, 1.95, 88), Color3.fromRGB(192, 188, 174), Enum.Material.Fabric)
	m.PrimaryPart = mattress
	P(m, "Pillow", Vector3.new(2.8, 0.45, 1.5), CFrame.new(-122, 2.48, 85.1), Color3.fromRGB(224, 220, 208), Enum.Material.Fabric, { CastShadow = false })
	P(m, "Blanket", Vector3.new(4.25, 0.32, 4.6), CFrame.new(-122, 2.38, 89.2), Color3.fromRGB(66, 82, 68), Enum.Material.Fabric, { CastShadow = false })
	-- 4 grounded iron posts + headboard/footboard
	for _, off in ipairs({ {-2.15, -3.65}, {2.15, -3.65}, {-2.15, 3.65}, {2.15, 3.65} }) do
		local h = off[2] < 0 and 3.8 or 2.8
		P(m, "BedPost", Vector3.new(0.28, h, 0.28), CFrame.new(-122 + off[1], h / 2, 88 + off[2]), Color3.fromRGB(54, 58, 62), Enum.Material.Metal)
	end
	P(m, "Headboard", Vector3.new(4.5, 1.8, 0.22), CFrame.new(-122, 2.7, 84.35), Color3.fromRGB(58, 62, 66), Enum.Material.Metal)
	P(m, "Footboard", Vector3.new(4.5, 1.1, 0.22), CFrame.new(-122, 2.0, 91.65), Color3.fromRGB(58, 62, 66), Enum.Material.Metal)
	addPrompt(mattress, "InteractPrompt", "Istirahat & Simpan Hari", "Ranjang Petugas", 1.5, 8)
	local _ = frame
end

-- 2.3 Gen_MainDiesel (R04, [-172, 3.0, 108] heavy yellow-black 3-phase diesel generator)
do
	local m = makeAtomicModel(interactablesFolder, "Gen_MainDiesel", {
		InteractId = "Gen_MainDiesel",
		Room = "R04",
	})
	P(m, "SkidBase", Vector3.new(8.4, 0.6, 4.8), CFrame.new(-172, 0.3, 108), Color3.fromRGB(34, 36, 38), Enum.Material.DiamondPlate)
	local hull = P(m, "EngineBody", Vector3.new(7.4, 3.8, 4.0), CFrame.new(-172, 2.5, 108), Color3.fromRGB(204, 152, 36), Enum.Material.Metal)
	m.PrimaryPart = hull
	P(m, "TopCowl", Vector3.new(7.6, 0.45, 4.2), CFrame.new(-172, 4.6, 108), Color3.fromRGB(48, 50, 54), Enum.Material.CorrodedMetal)
	local exhaust = P(m, "ExhaustPipe", Vector3.new(0.65, 3.4, 0.65), CFrame.new(-174.6, 6.2, 108), Color3.fromRGB(68, 62, 58), Enum.Material.CorrodedMetal)
	exhaust.Shape = Enum.PartType.Cylinder
	exhaust.CFrame = CFrame.new(-174.6, 6.2, 108) * CFrame.Angles(0, 0, math.rad(90))
	P(m, "FuelCap", Vector3.new(0.8, 0.35, 0.8), CFrame.new(-169.4, 4.95, 107.2), Color3.fromRGB(185, 42, 36), Enum.Material.Metal)
	local ctrl = P(m, "ControlPanel", Vector3.new(2.2, 2.0, 0.35), CFrame.new(-170.5, 2.9, 105.9), Color3.fromRGB(38, 42, 46), Enum.Material.Metal)
	makeSurfaceText(ctrl, Enum.NormalId.Front, Color3.fromRGB(24, 28, 30), Color3.fromRGB(224, 174, 48), "GENSET DIESEL 3-FASA\nSTATUS: SIAGA", Color3.fromRGB(245, 210, 95), 44)
	local led = P(m, "StatusLED", Vector3.new(0.35, 0.35, 0.2), CFrame.new(-169.8, 4.1, 105.9), Color3.fromRGB(255, 178, 42), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(led, Color3.fromRGB(255, 178, 42), 1.4, 14)
	addPrompt(hull, "InteractPrompt", "Isi BBM / Pasang Sekering", "Generator Diesel Utama", 2.0, 9)
end

-- 2.4 Safe_PumpRoom (R08, [-54, 3.2, 67] resting on SafeTableTop top Y=2.175, code 0417)
do
	local m = makeAtomicModel(interactablesFolder, "Safe_PumpRoom", {
		InteractId = "Safe_PumpRoom",
		Room = "R08",
		Code = "0417",
		ClueRoom = "R03",
	})
	local body = P(m, "SafeBody", Vector3.new(2.8, 2.05, 2.4), CFrame.new(-54, 3.2, 67), Color3.fromRGB(48, 54, 56), Enum.Material.Metal)
	m.PrimaryPart = body
	local door = P(m, "SafeDoor", Vector3.new(2.4, 1.75, 0.22), CFrame.new(-54, 3.2, 65.72), Color3.fromRGB(62, 68, 70), Enum.Material.Metal)
	P(m, "Handle", Vector3.new(0.22, 0.75, 0.28), CFrame.new(-54.85, 3.2, 65.52), Color3.fromRGB(168, 172, 176), Enum.Material.Metal)
	local kp = P(m, "KeypadFace", Vector3.new(0.95, 1.15, 0.14), CFrame.new(-53.45, 3.25, 65.58), Color3.fromRGB(22, 26, 28), Enum.Material.Plastic)
	makeSurfaceText(kp, Enum.NormalId.Front, Color3.fromRGB(18, 24, 22), Color3.fromRGB(215, 165, 48), "KEYPAD\n[ _ _ _ _ ]", Color3.fromRGB(245, 198, 78), 64)
	local led = P(m, "LockLED", Vector3.new(0.2, 0.2, 0.12), CFrame.new(-53.45, 3.92, 65.58), Color3.fromRGB(255, 68, 52), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(led, Color3.fromRGB(255, 90, 62), 1.1, 10)
	addPrompt(body, "InteractPrompt", "Buka Keypad Brankas", "Brankas Ruang Pompa", 0.0, 7)
	local _ = door
end

-- 2.5 Safe_Archive1988 (R11, [36, 3.0, 66] resting on ArchiveSafePlinth top Y=1.4, code 1988)
do
	local m = makeAtomicModel(interactablesFolder, "Safe_Archive1988", {
		InteractId = "Safe_Archive1988",
		Room = "R11",
		Code = "1988",
		ClueRoom = "R11",
	})
	local body = P(m, "VaultSafeBody", Vector3.new(3.4, 3.2, 3.2), CFrame.new(36, 3.0, 66), Color3.fromRGB(44, 48, 52), Enum.Material.CorrodedMetal)
	m.PrimaryPart = body
	P(m, "VaultDoor", Vector3.new(3.0, 2.8, 0.24), CFrame.new(36, 3.0, 64.32), Color3.fromRGB(58, 62, 66), Enum.Material.Metal)
	local wheel = P(m, "VaultWheel", Vector3.new(0.25, 1.0, 1.0), CFrame.new(35.2, 2.8, 64.1) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(178, 146, 72), Enum.Material.Metal)
	wheel.Shape = Enum.PartType.Cylinder
	local kp = P(m, "Keypad1988", Vector3.new(1.15, 1.35, 0.16), CFrame.new(36.75, 3.15, 64.16), Color3.fromRGB(20, 24, 26), Enum.Material.Plastic)
	makeSurfaceText(kp, Enum.NormalId.Front, Color3.fromRGB(18, 22, 26), Color3.fromRGB(230, 174, 62), "BRANKAS\nARSIP 1988", Color3.fromRGB(252, 212, 108), 56)
	local led = P(m, "LockLED", Vector3.new(0.24, 0.24, 0.14), CFrame.new(36.75, 3.98, 64.16), Color3.fromRGB(255, 72, 54), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(led, Color3.fromRGB(255, 92, 62), 1.2, 12)
	addPrompt(body, "InteractPrompt", "Buka Brankas Arsip", "Brankas Arsip 1988", 0.0, 7)
end

-- 2.6 Phone_SOSBooth (R07, [-73, 4.2, 1] grounded red SOS emergency telephone pedestal)
do
	local m = makeAtomicModel(interactablesFolder, "Phone_SOSBooth", {
		InteractId = "Phone_SOSBooth",
		Room = "R07",
	})
	P(m, "SOSPedestal", Vector3.new(1.1, 4.2, 0.9), CFrame.new(-73, 2.1, 0.65), Color3.fromRGB(142, 34, 30), Enum.Material.Metal)
	local box = P(m, "PhoneBox", Vector3.new(1.6, 2.0, 0.9), CFrame.new(-73, 4.2, 1.0), Color3.fromRGB(186, 36, 32), Enum.Material.Metal)
	m.PrimaryPart = box
	P(m, "Handset", Vector3.new(0.32, 1.45, 0.36), CFrame.new(-73.95, 4.35, 1.05), Color3.fromRGB(26, 26, 28), Enum.Material.Plastic)
	P(m, "CutCord", Vector3.new(0.12, 1.5, 0.12), CFrame.new(-73.9, 2.85, 1.15) * CFrame.Angles(0.15, 0, -0.2), Color3.fromRGB(22, 22, 24), Enum.Material.Rubber, { CanCollide = false, CastShadow = false })
	makeSurfaceText(box, Enum.NormalId.Back, Color3.fromRGB(142, 24, 22), Color3.fromRGB(245, 224, 175), "DARURAT\nSOS\n[KARTU]", Color3.fromRGB(255, 248, 228), 58)
	local beacon = P(m, "SOSLight", Vector3.new(0.65, 0.45, 0.65), CFrame.new(-73, 5.45, 1.0), Color3.fromRGB(255, 62, 48), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(beacon, Color3.fromRGB(255, 62, 48), 1.8, 16)
	addPrompt(box, "InteractPrompt", "Verifikasi & Angkat SOS", "Telepon Darurat SOS", 1.0, 7)
end

-- 2.7 Levers_RailSignal (R10, [13, 3.5, -5] 3-lever rail signal console, ATAS-BAWAH-ATAS)
do
	local m = makeAtomicModel(interactablesFolder, "Levers_RailSignal", {
		InteractId = "Levers_RailSignal",
		Room = "R10",
		Code = "ATAS-BAWAH-ATAS",
		ClueRoom = "R10",
	})
	local console = P(m, "SignalConsole", Vector3.new(2.4, 3.0, 6.8), CFrame.new(13, 1.5, -5), Color3.fromRGB(58, 62, 64), Enum.Material.CorrodedMetal)
	m.PrimaryPart = console
	local header = P(m, "ConsoleHeader", Vector3.new(0.35, 1.6, 6.4), CFrame.new(12.2, 4.6, -5), Color3.fromRGB(36, 40, 42), Enum.Material.Metal)
	makeSurfaceText(header, Enum.NormalId.Right, Color3.fromRGB(26, 30, 32), Color3.fromRGB(218, 172, 54), "PANEL WESEL REL R10\nTUAS 1  •  TUAS 2  •  TUAS 3", Color3.fromRGB(242, 232, 200), 46)
	local leverSpecs = {
		{ name = "Lever_1", z = -7.0, col = Color3.fromRGB(205, 52, 46), tilt = 22 },
		{ name = "Lever_2", z = -5.0, col = Color3.fromRGB(224, 178, 42), tilt = -22 },
		{ name = "Lever_3", z = -3.0, col = Color3.fromRGB(68, 148, 215), tilt = 22 },
	}
	for _, lv in ipairs(leverSpecs) do
		P(m, lv.name .. "_Slot", Vector3.new(1.4, 0.25, 0.6), CFrame.new(13.2, 3.05, lv.z), Color3.fromRGB(26, 28, 30), Enum.Material.Metal)
		P(m, lv.name .. "_Shaft", Vector3.new(0.22, 2.2, 0.22), CFrame.new(13.35, 3.85, lv.z) * CFrame.Angles(0, 0, math.rad(lv.tilt)), Color3.fromRGB(142, 146, 150), Enum.Material.Metal)
		local knob = P(m, lv.name .. "_Knob", Vector3.new(0.55, 0.55, 0.55), CFrame.new(13.35 + (lv.tilt > 0 and -0.4 or 0.4), 4.8, lv.z), lv.col, Enum.Material.SmoothPlastic)
		knob.Shape = Enum.PartType.Ball
	end
	addPrompt(console, "InteractPrompt", "Tarik Tuas", "Panel 3 Tuas Sinyal Rel", 0.5, 8)
end

-- 2.8 Trunk_OldSedan (R12, [38, 2.5, 122] rear trunk lock & keypad on AbandonedSedan1980s, code 7392)
do
	local m = makeAtomicModel(interactablesFolder, "Trunk_OldSedan", {
		InteractId = "Trunk_OldSedan",
		Room = "R12",
		Code = "7392",
		ClueRoom = "R10",
	})
	local lockPlate = P(m, "TrunkLockPlate", Vector3.new(0.4, 1.35, 2.4), CFrame.new(38.1, 2.5, 122), Color3.fromRGB(48, 52, 56), Enum.Material.Metal)
	m.PrimaryPart = lockPlate
	makeSurfaceText(lockPlate, Enum.NormalId.Left, Color3.fromRGB(22, 26, 28), Color3.fromRGB(235, 168, 44), "KUNCI BAGASI\nKEYPAD 4-DIGIT", Color3.fromRGB(255, 224, 130), 56)
	local led = P(m, "TrunkLED", Vector3.new(0.25, 0.25, 0.25), CFrame.new(37.88, 3.0, 122), Color3.fromRGB(255, 168, 42), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(led, Color3.fromRGB(255, 168, 42), 1.3, 12)
	addPrompt(lockPlate, "InteractPrompt", "Buka Kunci Bagasi", "Bagasi Mobil Sedan Tua", 0.0, 8)
end

-- 2.9 Box_ShrineOffering (R14, [170, 2.4, 30] traditional wooden Saisenbako on ShrineDeck Y=1.0)
do
	local m = makeAtomicModel(interactablesFolder, "Box_ShrineOffering", {
		InteractId = "Box_ShrineOffering",
		Room = "R14",
		ClueRoom = "R14",
	})
	local box = P(m, "Saisenbako", Vector3.new(2.8, 2.6, 5.2), CFrame.new(170, 2.3, 30), Color3.fromRGB(92, 56, 36), Enum.Material.WoodPlanks)
	m.PrimaryPart = box
	-- Slatted offering grille on top
	for iz = -2.0, 2.0, 0.8 do
		P(m, "Slat", Vector3.new(2.4, 0.18, 0.28), CFrame.new(170, 3.68, 30 + iz), Color3.fromRGB(68, 42, 26), Enum.Material.Wood, { CastShadow = false })
	end
	P(m, "BrassClasp", Vector3.new(0.22, 0.7, 0.9), CFrame.new(168.55, 2.5, 30), Color3.fromRGB(215, 176, 72), Enum.Material.Metal)
	local glow = P(m, "OfudaGlow", Vector3.new(0.3, 0.4, 1.4), CFrame.new(168.6, 3.25, 30), Color3.fromRGB(255, 218, 128), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(glow, Color3.fromRGB(255, 204, 108), 1.4, 14)
	addPrompt(box, "InteractPrompt", "Ambil Jimat & Kunci", "Kotak Persembahan Kuil", 1.0, 8)
end

-- 2.10 Tray_MedicalCassette (R16, [127, 3.2, 118] stainless-steel hospital cart + 1988 cassette + Ofuda #3)
do
	local m = makeAtomicModel(interactablesFolder, "Tray_MedicalCassette", {
		InteractId = "Tray_MedicalCassette",
		Room = "R16",
	})
	local topTray = P(m, "SteelTrayTop", Vector3.new(3.8, 0.22, 2.4), CFrame.new(127, 2.9, 118), Color3.fromRGB(178, 186, 182), Enum.Material.Metal)
	m.PrimaryPart = topTray
	P(m, "SteelTrayBot", Vector3.new(3.6, 0.18, 2.2), CFrame.new(127, 0.9, 118), Color3.fromRGB(148, 156, 152), Enum.Material.Metal)
	for _, off in ipairs({ {-1.7, -1.0}, {1.7, -1.0}, {-1.7, 1.0}, {1.7, 1.0} }) do
		P(m, "CartLeg", Vector3.new(0.18, 2.85, 0.18), CFrame.new(127 + off[1], 1.425, 118 + off[2]), Color3.fromRGB(132, 138, 136), Enum.Material.Metal)
	end
	local deck = P(m, "CassetteDeck", Vector3.new(1.5, 0.55, 1.1), CFrame.new(126.2, 3.28, 118), Color3.fromRGB(36, 38, 42), Enum.Material.Plastic)
	makeSurfaceText(deck, Enum.NormalId.Top, Color3.fromRGB(28, 30, 34), Color3.fromRGB(168, 215, 182), "KASET DOKTER\n1988", Color3.fromRGB(224, 248, 232), 68)
	local ofuda = P(m, "Ofuda3Prop", Vector3.new(0.75, 0.08, 1.45), CFrame.new(128.0, 3.06, 118), Color3.fromRGB(238, 212, 146), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(ofuda, Color3.fromRGB(255, 212, 128), 1.3, 12)
	addPrompt(topTray, "InteractPrompt", "Putar Kaset & Ambil Jimat", "Troli Kaset & Jimat Medis", 1.0, 8)
end

-- 2.11 Breakers_VaultR15 (R15, [146, 4.5, 82] 3-breaker power vault cabinet, sequence 2-1-3)
do
	local m = makeAtomicModel(interactablesFolder, "Breakers_VaultR15", {
		InteractId = "Breakers_VaultR15",
		Room = "R15",
		Code = "2-1-3",
		ClueRoom = "R11",
	})
	local cab = P(m, "BreakerCabinet", Vector3.new(2.2, 8.2, 9.2), CFrame.new(148.0, 4.1, 82), Color3.fromRGB(54, 60, 66), Enum.Material.Metal)
	m.PrimaryPart = cab
	local header = P(m, "BreakerHeader", Vector3.new(0.25, 1.4, 8.4), CFrame.new(146.8, 7.2, 82), Color3.fromRGB(208, 166, 36), Enum.Material.Metal)
	makeSurfaceText(header, Enum.NormalId.Left, Color3.fromRGB(28, 32, 36), Color3.fromRGB(228, 182, 42), "PANEL 3 SAKELAR GARDU R15\nDAYA 1  |  DAYA 2  |  DAYA 3", Color3.fromRGB(252, 234, 156), 44)
	for i, bz in ipairs({ 79.2, 82.0, 84.8 }) do
		local plate = P(m, "Breaker_" .. i, Vector3.new(0.45, 2.6, 1.9), CFrame.new(146.75, 4.4, bz), Color3.fromRGB(36, 40, 44), Enum.Material.Metal)
		makeSurfaceText(plate, Enum.NormalId.Left, Color3.fromRGB(22, 26, 30), Color3.fromRGB(110, 185, 245), "DAYA " .. i, Color3.fromRGB(175, 232, 255), 54)
		P(m, "BreakerLever_" .. i, Vector3.new(0.9, 0.35, 1.1), CFrame.new(146.2, 3.7, bz), Color3.fromRGB(196, 44, 38), Enum.Material.Metal)
		local led = P(m, "BreakerLED_" .. i, Vector3.new(0.22, 0.32, 0.32), CFrame.new(146.5, 5.9, bz), Color3.fromRGB(255, 78, 56), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		if i == 2 then addGlowLight(led, Color3.fromRGB(125, 205, 255), 1.5, 16) end
	end
	addPrompt(cab, "InteractPrompt", "Tarik Sakelar Daya", "Panel 3 Sakelar Gardu", 1.5, 8)
end

-- 2.12 Box_HeadmanAltar (R18, [190, 2.8, -41] lacquered ancestral box resting on AltarTable Y=2.2)
do
	local m = makeAtomicModel(interactablesFolder, "Box_HeadmanAltar", {
		InteractId = "Box_HeadmanAltar",
		Room = "R18",
	})
	local box = P(m, "LacqueredBox", Vector3.new(2.2, 1.2, 3.2), CFrame.new(190, 2.8, -41), Color3.fromRGB(78, 22, 20), Enum.Material.Wood)
	m.PrimaryPart = box
	P(m, "LidTrim", Vector3.new(2.3, 0.18, 3.3), CFrame.new(190, 3.38, -41), Color3.fromRGB(196, 156, 62), Enum.Material.Metal)
	local clasp = P(m, "GoldClasp", Vector3.new(0.2, 0.55, 0.55), CFrame.new(188.85, 2.85, -41), Color3.fromRGB(238, 194, 82), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	addGlowLight(clasp, Color3.fromRGB(255, 198, 96), 1.4, 14)
	addPrompt(box, "InteractPrompt", "Ambil Dokumen & Kunci", "Kotak Altar Kepala Desa", 1.5, 8)
end

-- 2.13 Pedestals_WellR19 (R19, [122, 3.0, -72] 4 stone seal pedestals ringing Well_Center)
do
	local m = makeAtomicModel(interactablesFolder, "Pedestals_WellR19", {
		InteractId = "Pedestals_WellR19",
		Room = "R19",
	})
	local centerAnchor = P(m, "WellRitualAnchor", Vector3.new(1.5, 1.5, 1.5), CFrame.new(122, 3.0, -72), Color3.fromRGB(255, 205, 88), Enum.Material.Neon, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	m.PrimaryPart = centerAnchor
	local pCoords = {
		{ idx = 1, pos = Vector3.new(122, 0, -81.5), label = "SEGEL #1 (UTARA)" },
		{ idx = 2, pos = Vector3.new(131.5, 0, -72), label = "SEGEL #2 (TIMUR)" },
		{ idx = 3, pos = Vector3.new(122, 0, -62.5), label = "SEGEL #3 (SELATAN)" },
		{ idx = 4, pos = Vector3.new(112.5, 0, -72), label = "SEGEL #4 (BARAT)" },
	}
	for _, pc in ipairs(pCoords) do
		P(m, "PedestalBase_" .. pc.idx, Vector3.new(3.2, 0.8, 3.2), CFrame.new(pc.pos + Vector3.new(0, 0.4, 0)), Color3.fromRGB(64, 68, 62), Enum.Material.Rock)
		local col = P(m, "Pedestal_" .. pc.idx, Vector3.new(2.2, 3.0, 2.2), CFrame.new(pc.pos + Vector3.new(0, 2.3, 0)), Color3.fromRGB(78, 82, 76), Enum.Material.Cobblestone)
		local rune = P(m, "SealRune_" .. pc.idx, Vector3.new(1.6, 0.22, 1.6), CFrame.new(pc.pos + Vector3.new(0, 3.9, 0)), Color3.fromRGB(235, 52, 46), Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		addGlowLight(rune, Color3.fromRGB(240, 68, 56), 1.8, 18)
		addPrompt(col, "PedestalPrompt_" .. pc.idx, "Pasang Segel Ritual", pc.label .. " • Sumur R19", 2.0, 9)
	end
end

-- ============================================================================
-- 3. ALL 6 PHYSICAL ZERO-GUESSING CLUES + MOUNTED UPLOADED 2D ART BOARDS
-- ============================================================================
local clueSpecs = {
	{
		id = "Clue_Diary0417",
		room = "R03",
		pos = Vector3.new(-135, 2.7, 82),
		kind = "Book",
		action = "Baca Buku Harian",
		obj = "Buku Harian Petugas R03",
		text = "BUKU HARIAN PETUGAS\n17 April (04/17)\nKode Brankas R08:\n[ 0417 ]",
	},
	{
		id = "Clue_RailSchedule",
		room = "R10",
		pos = Vector3.new(34.5, 3.12, -5),
		kind = "Book",
		action = "Baca Jadwal Rel",
		obj = "Buku Jadwal Rel Mati R10",
		text = "TUAS REL: 1-ATAS 2-BAWAH 3-ATAS\nGERBONG TERAKHIR: [ 7392 ]\n(Kode Bagasi Sedan R12)",
	},
	{
		id = "Clue_Photo1988",
		room = "R11",
		pos = Vector3.new(16, 3.25, 57),
		kind = "Photo",
		action = "Periksa Foto 1988",
		obj = "Foto Proyek Insiden 1988",
		text = "INSIDEN TEROWONGAN INUNAKI\nTAHUN PENUTUPAN:\n[ 1988 ]",
		image = IMAGES.Archive1988Evidence,
	},
	{
		id = "Clue_Substation213",
		room = "R11",
		pos = Vector3.new(22, 3.14, 57),
		kind = "Blueprint",
		action = "Baca Cetak Biru",
		obj = "Cetak Biru Gardu Listrik R15",
		text = "GARDU LISTRIK R15\nURUTAN SAKELAR DAYA:\n[ 2  ->  1  ->  3 ]",
	},
	{
		id = "Clue_ShrineTorii",
		room = "R14",
		pos = Vector3.new(144, 0, 20),
		kind = "WoodenBoard",
		action = "Baca Prasasti Kuil",
		obj = "Prasasti Kuil Shinto R14",
		text = "PRASASTI KUIL SHINTO\nBunyikan Lonceng 1x\nuntuk membuka Kotak Altar.",
	},
	{
		id = "Clue_WellRitual",
		room = "R19",
		pos = Vector3.new(102, 0, -46),
		kind = "StoneStele",
		action = "Baca Prasasti Sumur",
		obj = "Prasasti Ritual Sumur R19",
		text = "RITUAL SUMUR INUNAKI\nPasang 4 Segel Ofuda (#1-#4)\ndi 4 Alas Batu Sumur.",
	},
}

for _, cl in ipairs(clueSpecs) do
	local rm = roomsFolder:WaitForChild(cl.room)
	local cluesFolder = ensureFolder(rm, "Clues")
	local m = makeAtomicModel(cluesFolder, cl.id, {
		InteractId = cl.id,
		Room = cl.room,
	})
	local host
	if cl.kind == "Book" then
		host = P(m, "OpenBook", Vector3.new(1.8, 0.22, 1.4), CFrame.new(cl.pos), Color3.fromRGB(224, 212, 182), Enum.Material.SmoothPlastic, { CastShadow = false })
		P(m, "BookCover", Vector3.new(1.95, 0.1, 1.55), CFrame.new(cl.pos - Vector3.new(0, 0.08, 0)), Color3.fromRGB(92, 48, 34), Enum.Material.Leather, { CastShadow = false })
		makeSurfaceText(host, Enum.NormalId.Top, Color3.fromRGB(234, 224, 198), Color3.fromRGB(115, 76, 48), cl.text, Color3.fromRGB(36, 28, 22), 72)
	elseif cl.kind == "Photo" then
		host = P(m, "PhotoFrame", Vector3.new(2.0, 0.2, 1.6), CFrame.new(cl.pos) * CFrame.Angles(math.rad(-18), 0, 0), Color3.fromRGB(48, 36, 28), Enum.Material.Wood, { CastShadow = false })
		local dec = Instance.new("Decal")
		dec.Name = "ArchivePhotoDecal"
		dec.Face = Enum.NormalId.Top
		dec.Texture = cl.image
		dec.Parent = host
		local tag = P(m, "PhotoCaption", Vector3.new(1.8, 0.08, 0.55), CFrame.new(cl.pos + Vector3.new(0, -0.15, 1.05)), Color3.fromRGB(230, 218, 190), Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false })
		makeSurfaceText(tag, Enum.NormalId.Top, Color3.fromRGB(230, 218, 190), Color3.fromRGB(145, 42, 36), cl.text, Color3.fromRGB(34, 24, 20), 68)
	elseif cl.kind == "Blueprint" then
		host = P(m, "BlueprintSheet", Vector3.new(2.8, 0.08, 2.0), CFrame.new(cl.pos), Color3.fromRGB(36, 72, 128), Enum.Material.SmoothPlastic, { CastShadow = false })
		makeSurfaceText(host, Enum.NormalId.Top, Color3.fromRGB(28, 62, 114), Color3.fromRGB(190, 224, 255), cl.text, Color3.fromRGB(236, 246, 255), 64)
	elseif cl.kind == "WoodenBoard" then
		P(m, "PostL", Vector3.new(0.35, 5.2, 0.35), CFrame.new(cl.pos + Vector3.new(-1.8, 2.6, 0)), Color3.fromRGB(62, 42, 28), Enum.Material.Wood)
		P(m, "PostR", Vector3.new(0.35, 5.2, 0.35), CFrame.new(cl.pos + Vector3.new(1.8, 2.6, 0)), Color3.fromRGB(62, 42, 28), Enum.Material.Wood)
		host = P(m, "Tablet", Vector3.new(4.2, 2.6, 0.3), CFrame.new(cl.pos + Vector3.new(0, 4.3, 0)), Color3.fromRGB(74, 52, 34), Enum.Material.WoodPlanks)
		makeSurfaceText(host, Enum.NormalId.Back, Color3.fromRGB(48, 34, 24), Color3.fromRGB(198, 152, 72), cl.text, Color3.fromRGB(246, 236, 210), 50)
		makeSurfaceText(host, Enum.NormalId.Front, Color3.fromRGB(48, 34, 24), Color3.fromRGB(198, 152, 72), cl.text, Color3.fromRGB(246, 236, 210), 50)
	else
		-- StoneStele
		P(m, "SteleBase", Vector3.new(3.6, 1.0, 2.0), CFrame.new(cl.pos + Vector3.new(0, 0.5, 0)), Color3.fromRGB(66, 70, 64), Enum.Material.Rock)
		host = P(m, "SteleBody", Vector3.new(3.0, 4.8, 1.1), CFrame.new(cl.pos + Vector3.new(0, 3.4, 0)), Color3.fromRGB(78, 82, 76), Enum.Material.Cobblestone)
		makeSurfaceText(host, Enum.NormalId.Back, Color3.fromRGB(44, 46, 44), Color3.fromRGB(210, 68, 56), cl.text, Color3.fromRGB(242, 232, 212), 48)
		makeSurfaceText(host, Enum.NormalId.Front, Color3.fromRGB(44, 46, 44), Color3.fromRGB(210, 68, 56), cl.text, Color3.fromRGB(242, 232, 212), 48)
	end
	m.PrimaryPart = host
	addPrompt(host, "CluePrompt", cl.action, cl.obj, 0.0, 8)
end

-- Mount Uploaded 2D Visual Boards (AssetIds.Images — zero placeholder IDs!)
do
	local function mountArtBoard(roomId, name, size, cf, face, imageId)
		local pf = roomsFolder:WaitForChild(roomId):WaitForChild("Props")
		local old = pf:FindFirstChild(name)
		if old then old:Destroy() end
		local board = P(pf, name, size, cf, Color3.fromRGB(32, 34, 38), Enum.Material.Wood, { CanCollide = false, CastShadow = false })
		local dec = Instance.new("Decal")
		dec.Name = "ArtDecal"
		dec.Face = face
		dec.Texture = imageId
		dec.Parent = board
		return board
	end
	-- R01 Guardhouse Official Mega Master Map on South wall (completely unobstructed by Locker!)
	mountArtBoard("R01", "WallBoard_MegaMasterMap", Vector3.new(5.4, 5.0, 0.25), CFrame.new(-136.5, 6.2, 75.25), Enum.NormalId.Front, IMAGES.MegaMasterMap)
	-- R05 Tunnel Entrance Official Warning Reference Board (grounded on dual steel posts!)
	local r05pf = roomsFolder:WaitForChild("R05"):WaitForChild("Props")
	for _, pn in ipairs({ "Board_TunnelWarningArt_PostL", "Board_TunnelWarningArt_PostR" }) do
		local oldP = r05pf:FindFirstChild(pn); if oldP then oldP:Destroy() end
	end
	P(r05pf, "Board_TunnelWarningArt_PostL", Vector3.new(0.35, 7.2, 0.35), CFrame.new(-157.9, 3.6, 15.2), Color3.fromRGB(58, 60, 62), Enum.Material.Metal, { CastShadow = false })
	P(r05pf, "Board_TunnelWarningArt_PostR", Vector3.new(0.35, 7.2, 0.35), CFrame.new(-152.1, 3.6, 15.2), Color3.fromRGB(58, 60, 62), Enum.Material.Metal, { CastShadow = false })
	mountArtBoard("R05", "Board_TunnelWarningArt", Vector3.new(5.6, 3.6, 0.25), CFrame.new(-155, 5.4, 15.2), Enum.NormalId.Back, IMAGES.WarningTunnelEntrance)
	-- R11 Archive 1988 Evidence & Lore Sheet Boards on East Wall
	mountArtBoard("R11", "WallBoard_Archive1988Art", Vector3.new(0.25, 4.4, 6.4), CFrame.new(40.25, 6.2, 50.5), Enum.NormalId.Left, IMAGES.Archive1988Evidence)
	mountArtBoard("R11", "WallBoard_PropsLoreArt", Vector3.new(0.25, 4.4, 6.4), CFrame.new(40.25, 6.2, 59.5), Enum.NormalId.Left, IMAGES.PropsLoreSheet)
end

-- ============================================================================
-- 4. SPECIAL PROPS INTERACTION POLISH & ATOMIC STREAMING
-- ============================================================================
do
	-- R05 CCTV_01 ground inspection box so player at Y=3 can easily reach it
	local cctv = roomsFolder:WaitForChild("R05"):WaitForChild("Props"):FindFirstChild("CCTV_01")
	if cctv then
		cctv:SetAttribute("InteractId", "CCTV_01")
		local oldBox = cctv:FindFirstChild("CCTV_ControlBox")
		if oldBox then oldBox:Destroy() end
		local ctrlBox = P(cctv, "CCTV_ControlBox", Vector3.new(1.4, 2.0, 0.8), CFrame.new(-142, 4.0, 44.6), Color3.fromRGB(54, 58, 62), Enum.Material.Metal)
		makeSurfaceText(ctrlBox, Enum.NormalId.Back, Color3.fromRGB(20, 28, 24), Color3.fromRGB(235, 68, 56), "CCTV-01\nMULUT R05", Color3.fromRGB(165, 245, 185), 56)
		addPrompt(ctrlBox, "CCTVPrompt", "Inspeksi CCTV-01", "Kamera Mulut Terowongan", 0.5, 9)
	end

	-- R06 Panel_B1 -> bind directly to Panel_B1_R06
	local panelB1 = roomsFolder:WaitForChild("R06"):WaitForChild("Props"):FindFirstChild("Panel_B1")
	if panelB1 then
		panelB1:SetAttribute("InteractId", "Panel_B1_R06")
		addPrompt(panelB1, "PanelB1Prompt", "Catat Plat Kendaraan", "Panel B1 Koridor R06", 0.5, 9)
	end

	-- R09 Door_ServiceR09 bulkhead intercom panel on South-West entry wall (zero corridor obstruction!)
	local r09Props = roomsFolder:WaitForChild("R09"):WaitForChild("Props")
	local oldSvc = r09Props:FindFirstChild("Door_ServiceR09")
	if oldSvc then oldSvc:Destroy() end
	local svcDoor = makeAtomicModel(r09Props, "Door_ServiceR09", { InteractId = "Door_ServiceR09", Room = "R09" })
	local svcBox = P(svcDoor, "ServiceBulkheadPanel", Vector3.new(2.2, 3.0, 0.6), CFrame.new(-13.5, 4.4, -36.9), Color3.fromRGB(72, 48, 42), Enum.Material.CorrodedMetal)
	svcDoor.PrimaryPart = svcBox
	makeSurfaceText(svcBox, Enum.NormalId.Front, Color3.fromRGB(58, 22, 20), Color3.fromRGB(238, 174, 54), "PINTU SERVIS R09\nCEK SUARA LANGKAH", Color3.fromRGB(252, 232, 198), 48)
	addPrompt(svcBox, "ServicePrompt", "Selidiki Pintu SERVIS", "Pintu Terowongan Servis R09", 0.5, 9)

	-- R13 SealWall_Breakable & SealGate_NormalEnding reachable prompts
	local r13Props = roomsFolder:WaitForChild("R13"):WaitForChild("Props")
	local sealWall = r13Props:FindFirstChild("SealWall_Breakable")
	if sealWall then
		sealWall:SetAttribute("InteractId", "SealWall_Breakable")
		local oldNode = sealWall:FindFirstChild("SealInspectNode")
		if oldNode then oldNode:Destroy() end
		local node = P(sealWall, "SealInspectNode", Vector3.new(2.4, 2.4, 0.4), CFrame.new(108, 4.2, 15.8), Color3.fromRGB(185, 32, 28), Enum.Material.Neon, { Transparency = 1, CanCollide = false, CastShadow = false })
		addPrompt(node, "SealInspectPrompt", "Periksa Dinding Segel", "Dinding Beton Segel R13", 0.5, 10)
	end
	local sealGate = r13Props:FindFirstChild("SealGate_NormalEnding")
	if sealGate then
		sealGate:SetAttribute("InteractId", "SealGate_NormalEnding")
		local oldCtrl = sealGate:FindFirstChild("SealGate_ControlBox")
		if oldCtrl then oldCtrl:Destroy() end
		local ctrl = P(sealGate, "SealGate_ControlBox", Vector3.new(1.8, 4.4, 1.2), CFrame.new(119.5, 2.2, 16.8), Color3.fromRGB(64, 68, 72), Enum.Material.Metal)
		makeSurfaceText(ctrl, Enum.NormalId.Back, Color3.fromRGB(36, 20, 20), Color3.fromRGB(235, 176, 48), "PANEL SEGEL\nGERBANG BAJA\nR13", Color3.fromRGB(255, 224, 145), 50)
		addPrompt(ctrl, "SealGatePrompt", "Segel Gerbang Baja", "Panel Segel R13 (Normal Ending)", 1.0, 9)
	end

	-- Clean Indonesian ProximityPrompts + full 24-stud span on Door_R11 (zero side gaps)
	local d11 = roomsFolder:WaitForChild("R11"):WaitForChild("Props"):FindFirstChild("Door_R11")
	if d11 and d11:IsA("Model") and d11.PrimaryPart then
		d11.PrimaryPart.Size = Vector3.new(24.0, 12.0, 0.6)
		d11.PrimaryPart.CFrame = CFrame.new(24, 6.0, 41.3)
		local dp = d11:FindFirstChildWhichIsA("ProximityPrompt", true)
		if dp then
			dp.ActionText = "Buka Pintu Arsip"
			dp.ObjectText = "Pintu Ruang Arsip 1988"
		end
	end
	local d15 = roomsFolder:WaitForChild("R15"):WaitForChild("Props"):FindFirstChild("Door_R15")
	if d15 then
		local dp = d15:FindFirstChildWhichIsA("ProximityPrompt", true)
		if dp then
			dp.ActionText = "Buka Gerbang Gardu"
			dp.ObjectText = "Gerbang Gardu Listrik R15"
		end
	end
	local d16 = roomsFolder:WaitForChild("R16"):WaitForChild("Props"):FindFirstChild("Door_R16")
	if d16 then
		local dp = d16:FindFirstChildWhichIsA("ProximityPrompt", true)
		if dp then
			dp.ActionText = "Buka Bunker Isolasi"
			dp.ObjectText = "Pintu Bunker Medis R16"
		end
	end
	local cg20 = roomsFolder:WaitForChild("R20"):WaitForChild("Props"):FindFirstChild("CliffGate_R20")
	if cg20 then
		local gp = cg20:FindFirstChildWhichIsA("ProximityPrompt", true)
		if gp then
			gp.ActionText = "Buka Gerbang Tebing Utara"
			gp.ObjectText = "Gerbang Baja Tebing R20"
		end
	end

	-- Enforce ModelStreamingMode = Atomic on all 15 SpecialProps
	for _, spName in ipairs({
		"CCTV_01", "Rubble_1", "Rubble_2", "Rubble_3", "Valve_1", "Valve_2",
		"Door_R11", "SealWall_Breakable", "SealGate_NormalEnding", "Bell_ShrineR14",
		"Door_R15", "Door_R16", "Well_Center", "CliffGate_R20", "EvacTruck_R20"
	}) do
		local sp = root:FindFirstChild(spName, true)
		if sp and sp:IsA("Model") then
			pcall(function()
				sp.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
			end)
		end
	end
end

-- ============================================================================
-- 5. ALL 27 HIDING SPOTS ACROSS R01-R20 (CollectionService tag "HidingSpot")
-- ============================================================================
local hidingSpots = {
	{ id = "Hide_R01_Locker", room = "R01", kind = "Locker", pos = Vector3.new(-119, 0, 72), exit = Vector3.new(-123, 3, 72), label = "Loker Besi R01", rotY = -90 },
	{ id = "Hide_R02_Kiosk", room = "R02", kind = "Kiosk", pos = Vector3.new(-188, 0.5, 82), exit = Vector3.new(-180, 3, 82), label = "Kios Pom Bensin R02", rotY = 90 },
	{ id = "Hide_R03_UnderBed", room = "R03", kind = "UnderBed", pos = Vector3.new(-122, 0, 95), exit = Vector3.new(-128, 3, 95), label = "Kolong Ranjang R03", rotY = 0 },
	{ id = "Hide_R04_CableRack", room = "R04", kind = "Rack", pos = Vector3.new(-160, 0, 114), exit = Vector3.new(-165, 3, 114), label = "Balik Rak Kabel R04", rotY = -90 },
	{ id = "Hide_R05_Barrier", room = "R05", kind = "Barrier", pos = Vector3.new(-148, 0, 14), exit = Vector3.new(-148, 3, 19), label = "Balik Penghalang Beton R05", rotY = 0 },
	{ id = "Hide_R06_AlcoveB1", room = "R06", kind = "Alcove", pos = Vector3.new(-92, 0, 20), exit = Vector3.new(-92, 3, 24), label = "Celah Dinding B1 R06", rotY = 0 },
	{ id = "Hide_R07_Corner", room = "R07", kind = "Alcove", pos = Vector3.new(-65, 0, 1), exit = Vector3.new(-69, 3, 5), label = "Pojok Gelap Bilik R07", rotY = -45 },
	{ id = "Hide_R08_BehindPump", room = "R08", kind = "Machinery", pos = Vector3.new(-78, 0, 67), exit = Vector3.new(-73, 3, 63), label = "Balik Pompa Hijau R08", rotY = 45 },
	{ id = "Hide_R09_Locker1", room = "R09", kind = "Locker", pos = Vector3.new(-6, 0, -52.2), exit = Vector3.new(-6, 3, -46), label = "Loker Servis #1 R09", rotY = 0 },
	{ id = "Hide_R09_Locker2", room = "R09", kind = "Locker", pos = Vector3.new(14, 0, -52.2), exit = Vector3.new(14, 3, -46), label = "Loker Servis #2 R09", rotY = 0 },
	{ id = "Hide_R09_Locker3", room = "R09", kind = "Locker", pos = Vector3.new(38, 0, -52.2), exit = Vector3.new(38, 3, -46), label = "Loker Servis #3 R09", rotY = 0 },
	{ id = "Hide_R09_Locker4", room = "R09", kind = "Locker", pos = Vector3.new(56, 0, -52.2), exit = Vector3.new(56, 3, -46), label = "Loker Servis #4 R09", rotY = 0 },
	{ id = "Hide_R10_UnderDesk", room = "R10", kind = "Desk", pos = Vector3.new(35, 0, -13), exit = Vector3.new(30, 3, -10), label = "Bawah Meja Besi R10", rotY = -90 },
	{ id = "Hide_R11_FileCabinet", room = "R11", kind = "Cabinet", pos = Vector3.new(11, 0, 66), exit = Vector3.new(16, 3, 66), label = "Balik Lemari Arsip R11", rotY = 90 },
	{ id = "Hide_R12_BehindSedan", room = "R12", kind = "Vehicle", pos = Vector3.new(46, 0, 127), exit = Vector3.new(46, 3, 119), label = "Belakang Mobil Sedan R12", rotY = 0 },
	{ id = "Hide_R13_Scaffolding", room = "R13", kind = "Scaffold", pos = Vector3.new(92, 0, 19), exit = Vector3.new(97, 3, 22), label = "Balik Perancah Besi R13", rotY = 0 },
	{ id = "Hide_R14_ToriiPillar", room = "R14", kind = "Pillar", pos = Vector3.new(152, 0, 15), exit = Vector3.new(152, 3, 20), label = "Balik Tiang Torii R14", rotY = 0 },
	{ id = "Hide_R15_Transformer", room = "R15", kind = "Machinery", pos = Vector3.new(110, 0, 94), exit = Vector3.new(116, 3, 90), label = "Balik Trafo Baja R15", rotY = 45 },
	{ id = "Hide_R16_MedCurtain", room = "R16", kind = "Curtain", pos = Vector3.new(114, 0, 121), exit = Vector3.new(119, 3, 117), label = "Balik Tirai Medis R16", rotY = 45 },
	{ id = "Hide_R17_WoodPillar", room = "R17", kind = "Pillar", pos = Vector3.new(93, 0, -22), exit = Vector3.new(98, 3, -22), label = "Balik Pilar Kayu R17", rotY = 90 },
	{ id = "Hide_R18_Closet1", room = "R18", kind = "Closet", pos = Vector3.new(168, 0, -55.2), exit = Vector3.new(168, 3, -50), label = "Lemari Tatami #1 R18", rotY = 0 },
	{ id = "Hide_R18_Closet2", room = "R18", kind = "Closet", pos = Vector3.new(182, 0, -55.2), exit = Vector3.new(182, 3, -50), label = "Lemari Tatami #2 R18", rotY = 0 },
	{ id = "Hide_R18_Closet3", room = "R18", kind = "Closet", pos = Vector3.new(174, 0, -26.8), exit = Vector3.new(174, 3, -32), label = "Lemari Tatami #3 R18", rotY = 180 },
	{ id = "Hide_R19_EaveNW", room = "R19", kind = "Eave", pos = Vector3.new(92, 0, -98), exit = Vector3.new(98, 3, -92), label = "Pilar Teras Barat Laut R19", rotY = 0 },
	{ id = "Hide_R19_EaveNE", room = "R19", kind = "Eave", pos = Vector3.new(152, 0, -98), exit = Vector3.new(146, 3, -92), label = "Pilar Teras Timur Laut R19", rotY = 0 },
	{ id = "Hide_R19_EaveSW", room = "R19", kind = "Eave", pos = Vector3.new(92, 0, -46), exit = Vector3.new(98, 3, -52), label = "Pilar Teras Barat Daya R19", rotY = 0 },
	{ id = "Hide_R19_EaveSE", room = "R19", kind = "Eave", pos = Vector3.new(152, 0, -46), exit = Vector3.new(146, 3, -52), label = "Pilar Teras Timur Daya R19", rotY = 0 },
	{ id = "Hide_R20_EvacTruck", room = "R20", kind = "Vehicle", pos = Vector3.new(114, 0, -129), exit = Vector3.new(114, 3, -122), label = "Balik Truk Evakuasi R20", rotY = 0 },
}

for _, hs in ipairs(hidingSpots) do
	local rm = roomsFolder:WaitForChild(hs.room)
	local hsFolder = ensureFolder(rm, "HidingSpots")
	local m = makeAtomicModel(hsFolder, hs.id, {
		HideId = hs.id,
		Room = hs.room,
		Kind = hs.kind,
		ExitPosition = hs.exit,
	})
	CollectionService:AddTag(m, "HidingSpot")
	local cf = CFrame.new(hs.pos) * CFrame.Angles(0, math.rad(hs.rotY), 0)
	local host
	if hs.kind == "Locker" then
		-- Hollow 5-wall industrial steel locker with hinged slatted door (player truly steps inside & peeks through vents!)
		local w, h, d, t = 3.6, 7.6, 3.2, 0.22
		local bodyCol = Color3.fromRGB(62, 70, 66)
		local trimCol = Color3.fromRGB(48, 54, 52)
		P(m, "LockerBack", Vector3.new(w, h, t), cf * CFrame.new(0, h * 0.5, -d * 0.5 + t * 0.5), bodyCol, Enum.Material.CorrodedMetal)
		P(m, "LockerLeft", Vector3.new(t, h, d), cf * CFrame.new(-w * 0.5 + t * 0.5, h * 0.5, 0), bodyCol, Enum.Material.CorrodedMetal)
		P(m, "LockerRight", Vector3.new(t, h, d), cf * CFrame.new(w * 0.5 - t * 0.5, h * 0.5, 0), bodyCol, Enum.Material.CorrodedMetal)
		P(m, "LockerTop", Vector3.new(w, t, d), cf * CFrame.new(0, h - t * 0.5, 0), trimCol, Enum.Material.CorrodedMetal)
		P(m, "LockerFloor", Vector3.new(w, t, d), cf * CFrame.new(0, t * 0.5, 0), trimCol, Enum.Material.CorrodedMetal)
		-- Interior HideAnchor facing outward (+Z local)
		host = P(m, "HideAnchor", Vector3.new(2.2, 5.4, 2.0), cf * CFrame.new(0, 3.0, 0), trimCol, Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false })
		-- Hinged Door Assembly pivoted on the left front edge
		local hingeCF = cf * CFrame.new(-w * 0.5 + t, h * 0.5, d * 0.5 - 0.1)
		local doorPivot = P(m, "DoorPivot", Vector3.new(0.18, h - 0.3, 0.18), hingeCF, trimCol, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		local doorW = w - t * 2
		-- Lower door panel (below peek slats)
		local lowerH = 4.6
		local lowerPanel = P(m, "LockerDoorLower", Vector3.new(doorW, lowerH, 0.16), hingeCF * CFrame.new(doorW * 0.5, -(h * 0.5) + 0.25 + lowerH * 0.5, 0), Color3.fromRGB(78, 88, 82), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		-- Upper door cap (above peek slats)
		local upperH = 1.2
		local upperPanel = P(m, "LockerDoorUpper", Vector3.new(doorW, upperH, 0.16), hingeCF * CFrame.new(doorW * 0.5, (h * 0.5) - 0.2 - upperH * 0.5, 0), Color3.fromRGB(78, 88, 82), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		-- Side stiles around peek vent window + 2 thin louver slats (leaves clear horizontal peek slots!)
		local stileL = P(m, "LockerDoorStileL", Vector3.new(0.45, 1.5, 0.16), hingeCF * CFrame.new(0.225, 1.85, 0), Color3.fromRGB(72, 82, 76), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		local stileR = P(m, "LockerDoorStileR", Vector3.new(0.45, 1.5, 0.16), hingeCF * CFrame.new(doorW - 0.225, 1.85, 0), Color3.fromRGB(72, 82, 76), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		local slat1 = P(m, "LockerVentSlat1", Vector3.new(doorW - 0.9, 0.16, 0.18), hingeCF * CFrame.new(doorW * 0.5, 2.22, 0), Color3.fromRGB(40, 46, 44), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		local slat2 = P(m, "LockerVentSlat2", Vector3.new(doorW - 0.9, 0.16, 0.18), hingeCF * CFrame.new(doorW * 0.5, 1.48, 0), Color3.fromRGB(40, 46, 44), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		local handle = P(m, "LockerHandle", Vector3.new(0.14, 0.7, 0.24), hingeCF * CFrame.new(doorW - 0.35, 0.2, 0.14), Color3.fromRGB(168, 152, 118), Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		for _, dp in ipairs({ lowerPanel, upperPanel, stileL, stileR, slat1, slat2, handle }) do
			dp.Anchored = false
			local wld = Instance.new("WeldConstraint")
			wld.Part0 = doorPivot
			wld.Part1 = dp
			wld.Parent = doorPivot
		end
		m:SetAttribute("ClosedDoorCFrame", hingeCF)
		m:SetAttribute("OpenDoorCFrame", hingeCF * CFrame.Angles(0, math.rad(-102), 0))
	elseif hs.kind == "Closet" then
		-- Hollow traditional Japanese Oshiire tatami closet with real sliding Fusuma doors
		local w, h, d, t = 5.4, 7.6, 3.4, 0.22
		local woodCol = Color3.fromRGB(64, 46, 32)
		P(m, "OshiireBack", Vector3.new(w, h, t), cf * CFrame.new(0, h * 0.5, -d * 0.5 + t * 0.5), woodCol, Enum.Material.Wood)
		P(m, "OshiireLeft", Vector3.new(t, h, d), cf * CFrame.new(-w * 0.5 + t * 0.5, h * 0.5, 0), woodCol, Enum.Material.Wood)
		P(m, "OshiireRight", Vector3.new(t, h, d), cf * CFrame.new(w * 0.5 - t * 0.5, h * 0.5, 0), woodCol, Enum.Material.Wood)
		P(m, "OshiireTop", Vector3.new(w, t, d), cf * CFrame.new(0, h - t * 0.5, 0), woodCol, Enum.Material.Wood)
		P(m, "OshiireFloor", Vector3.new(w, t, d), cf * CFrame.new(0, t * 0.5, 0), Color3.fromRGB(142, 134, 96), Enum.Material.Fabric)
		host = P(m, "HideAnchor", Vector3.new(3.2, 5.4, 2.2), cf * CFrame.new(0, 3.0, 0), woodCol, Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false })
		local leftCF = cf * CFrame.new(-1.32, h * 0.5, d * 0.5 - 0.14)
		local rightCF = cf * CFrame.new(1.32, h * 0.5, d * 0.5 - 0.28)
		local doorL = P(m, "FusumaDoorL", Vector3.new(2.38, h - 0.5, 0.12), leftCF, Color3.fromRGB(196, 184, 152), Enum.Material.Fabric, { CanCollide = false, CastShadow = false })
		local doorR = P(m, "FusumaDoorR", Vector3.new(2.38, h - 0.5, 0.12), rightCF, Color3.fromRGB(196, 184, 152), Enum.Material.Fabric, { CanCollide = false, CastShadow = false })
		m:SetAttribute("ClosedLeftCF", leftCF)
		m:SetAttribute("OpenLeftCF", leftCF * CFrame.new(-1.45, 0, 0))
		m:SetAttribute("ClosedRightCF", rightCF)
		m:SetAttribute("OpenRightCF", rightCF * CFrame.new(1.45, 0, 0))
		local _ = doorL; local _ = doorR
	elseif hs.kind == "Kiosk" then
		-- Hollow gas station attendant kiosk with front glass peek window & hinged door
		local w, h, d, t = 4.8, 7.6, 4.8, 0.25
		local wallCol = Color3.fromRGB(82, 86, 82)
		P(m, "KioskBack", Vector3.new(w, h, t), cf * CFrame.new(0, h * 0.5, -d * 0.5 + t * 0.5), wallCol, Enum.Material.Metal)
		P(m, "KioskLeft", Vector3.new(t, h, d), cf * CFrame.new(-w * 0.5 + t * 0.5, h * 0.5, 0), wallCol, Enum.Material.Metal)
		P(m, "KioskRight", Vector3.new(t, h, d), cf * CFrame.new(w * 0.5 - t * 0.5, h * 0.5, 0), wallCol, Enum.Material.Metal)
		P(m, "KioskRoof", Vector3.new(w + 0.5, 0.4, d + 0.5), cf * CFrame.new(0, h + 0.1, 0), Color3.fromRGB(54, 58, 56), Enum.Material.Metal)
		P(m, "KioskFloor", Vector3.new(w, t, d), cf * CFrame.new(0, t * 0.5, 0), Color3.fromRGB(68, 70, 68), Enum.Material.Concrete)
		host = P(m, "HideAnchor", Vector3.new(3.0, 5.4, 3.0), cf * CFrame.new(0, 3.0, 0), wallCol, Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false })
		local hingeCF = cf * CFrame.new(-w * 0.5 + t, h * 0.5, d * 0.5 - 0.12)
		local doorPivot = P(m, "DoorPivot", Vector3.new(0.18, h - 0.3, 0.18), hingeCF, wallCol, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		local doorW = w - t * 2
		local lowerD = P(m, "KioskDoorLower", Vector3.new(doorW, 3.6, 0.18), hingeCF * CFrame.new(doorW * 0.5, -1.8, 0), wallCol, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		local glassD = P(m, "KioskGlass", Vector3.new(doorW - 0.5, 2.8, 0.12), hingeCF * CFrame.new(doorW * 0.5, 1.4, 0), Color3.fromRGB(160, 205, 212), Enum.Material.Glass, { Transparency = 0.65, CanCollide = false, CastShadow = false })
		local topD = P(m, "KioskDoorTop", Vector3.new(doorW, 0.7, 0.18), hingeCF * CFrame.new(doorW * 0.5, 3.15, 0), wallCol, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		for _, dp in ipairs({ lowerD, glassD, topD }) do
			dp.Anchored = false
			local wld = Instance.new("WeldConstraint")
			wld.Part0 = doorPivot
			wld.Part1 = dp
			wld.Parent = doorPivot
		end
		m:SetAttribute("ClosedDoorCFrame", hingeCF)
		m:SetAttribute("OpenDoorCFrame", hingeCF * CFrame.Angles(0, math.rad(-100), 0))
	elseif hs.kind == "Rack" or hs.kind == "Cabinet" then
		P(m, "CoverCabinet", Vector3.new(3.4, 6.2, 2.2), cf * CFrame.new(0, 3.1, -0.6), Color3.fromRGB(72, 76, 74), Enum.Material.CorrodedMetal)
		host = P(m, "HideAnchor", Vector3.new(2.6, 2.8, 2.6), cf * CFrame.new(0, 1.8, 1.2), Color3.fromRGB(48, 52, 56), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false })
	else
		-- Non-obstructive hiding cover marker (under bed, behind barrier/pump/sedan/scaffold/torii/curtain/eaves)
		host = P(m, "HideAnchor", Vector3.new(2.6, 2.8, 2.6), cf * CFrame.new(0, 1.6, 0), Color3.fromRGB(48, 52, 56), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false })
		-- Subtle dark floor shadow mat cue
		P(m, "HideFloorCue", Vector3.new(2.8, 0.05, 2.8), cf * CFrame.new(0, 0.03, 0), Color3.fromRGB(22, 26, 30), Enum.Material.SmoothPlastic, { Transparency = 0.55, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	end
	m.PrimaryPart = host
	local hp = addPrompt(host, "HidePrompt", "Sembunyi", hs.label, 0.0, 6.5)
	hp.UIOffset = Vector2.new(0, 68)
end

-- ============================================================================
-- 6. CHECKPOINTS (SpawnLocation Spawn_R01 + CP_1..CP_7) & WAYPOINTS
-- ============================================================================
do
	-- Real SpawnLocation inside R01 facing North (-Z) toward Shift Desk & R05 window
	local spawnLoc = Instance.new("SpawnLocation")
	spawnLoc.Name = "Spawn_R01"
	spawnLoc.Anchored = true
	spawnLoc.CanCollide = false
	spawnLoc.CanQuery = false
	spawnLoc.CanTouch = false
	spawnLoc.CastShadow = false
	spawnLoc.Transparency = 1
	spawnLoc.Duration = 0
	spawnLoc.Neutral = true
	spawnLoc.Enabled = true
	spawnLoc.Size = Vector3.new(6, 1, 6)
	spawnLoc.CFrame = CFrame.lookAt(Vector3.new(-130, 0.5, 66), Vector3.new(-130, 0.5, 57))
	spawnLoc:SetAttribute("Room", "R01")
	spawnLoc:SetAttribute("Day", 1)
	spawnLoc.Parent = checkpointsFolder

	local cpSpecs = {
		{ name = "CP_1", room = "R01", day = 1, pos = Vector3.new(-130, 0.5, 66), look = Vector3.new(-130, 0.5, 57) },
		{ name = "CP_2", room = "R03", day = 2, pos = Vector3.new(-130, 0.5, 86), look = Vector3.new(-128, 0.5, 76) },
		{ name = "CP_3", room = "R03", day = 3, pos = Vector3.new(-128, 0.5, 86), look = Vector3.new(-128, 0.5, 76) },
		{ name = "CP_4", room = "R03", day = 4, pos = Vector3.new(-126, 0.5, 86), look = Vector3.new(-128, 0.5, 76) },
		{ name = "CP_5", room = "R03", day = 5, pos = Vector3.new(-130, 0.5, 84), look = Vector3.new(-128, 0.5, 76) },
		{ name = "CP_6", room = "R03", day = 6, pos = Vector3.new(-128, 0.5, 84), look = Vector3.new(-128, 0.5, 76) },
		{ name = "CP_7", room = "R03", day = 7, pos = Vector3.new(-126, 0.5, 84), look = Vector3.new(-128, 0.5, 76) },
	}
	for _, cp in ipairs(cpSpecs) do
		local p = P(checkpointsFolder, cp.name, Vector3.new(2, 1, 2), CFrame.lookAt(cp.pos, cp.look), Color3.fromRGB(95, 220, 145), Enum.Material.Neon, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
		p:SetAttribute("Room", cp.room)
		p:SetAttribute("Day", cp.day)
	end
end

-- EntitySpawns (6 canonical + Turis Rina Day 6 position)
do
	local spawns = {
		{ name = "Spawn_KakekGenji", room = "R02", pos = Vector3.new(-164, 3, 68), look = Vector3.new(-144, 3, 64) },
		{ name = "Spawn_TurisRina", room = "R02", pos = Vector3.new(-178, 3, 76), look = Vector3.new(-164, 3, 68) },
		{ name = "Spawn_TurisRina_Day6", room = "R12", pos = Vector3.new(28, 3, 116), look = Vector3.new(24, 3, 104) },
		{ name = "Spawn_PenjagaBayangan", room = "R06", pos = Vector3.new(-58, 3, 30), look = Vector3.new(-112, 3, 30) },
		{ name = "Spawn_WargaBerkabut", room = "R12", pos = Vector3.new(24, 3, 112), look = Vector3.new(38, 3, 112) },
		{ name = "Spawn_ManifestasiSOS", room = "R07", pos = Vector3.new(-73, 3, 6), look = Vector3.new(-73, 3, 20) },
		{ name = "Spawn_SesepuhInunaki", room = "R19", pos = Vector3.new(122, 3.75, -88), look = Vector3.new(122, 3.75, -60) },
	}
	for _, sp in ipairs(spawns) do
		local p = P(entitySpawnsFolder, sp.name, Vector3.new(2, 1, 2), CFrame.lookAt(sp.pos, sp.look), Color3.fromRGB(220, 75, 210), Enum.Material.Neon, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
		p:SetAttribute("Room", sp.room)
	end
end

-- CutsceneCams (8 canonical WorldManifest + 16 CutsceneAudioController branch/mid cams)
do
	local cams = {
		-- Canonical WorldManifest 8
		{ name = "CS01_Start", pos = Vector3.new(-194, 12, 84), look = Vector3.new(-160, 6, 34) },
		{ name = "CS01_Mid", pos = Vector3.new(-174, 8, 48), look = Vector3.new(-135, 6, 30) },
		{ name = "CS01_Sign", pos = Vector3.new(-158, 6.5, 42), look = Vector3.new(-144, 6, 40) },
		{ name = "CS01_End", pos = Vector3.new(-148, 8, 48), look = Vector3.new(-130, 5, 64) },
		{ name = "CS02_Start", pos = Vector3.new(-120, 7, 32), look = Vector3.new(-67, 5, 30) },
		{ name = "CS02_Mid", pos = Vector3.new(-73, 5.2, 10), look = Vector3.new(-73, 4.2, 1) },
		{ name = "CS02_WallStart", pos = Vector3.new(96, 7, 36), look = Vector3.new(108, 6, 15) },
		{ name = "CS02_End", pos = Vector3.new(108, 6.5, 26), look = Vector3.new(108, 6, 14) },
		{ name = "CS03_Start", pos = Vector3.new(104, 7, 40), look = Vector3.new(108, 6, 14) },
		{ name = "CS03_Mid", pos = Vector3.new(108, 7.5, 18), look = Vector3.new(108, 7, -16) },
		{ name = "CS03_Gate", pos = Vector3.new(108, 8.5, -4), look = Vector3.new(108, 7.5, -24) },
		{ name = "CS03_End", pos = Vector3.new(108, 9, 8), look = Vector3.new(113, 8, -26) },
		{ name = "CS04_Start", pos = Vector3.new(104, 10, -54), look = Vector3.new(122, 5, -72) },
		{ name = "CS04_End", pos = Vector3.new(146, 12, -136), look = Vector3.new(120, 6, -118) },
		-- CS-04 Branch cameras for CutsceneAudioController
		{ name = "CS04_NormalStart", pos = Vector3.new(98, 7, 36), look = Vector3.new(108, 6, 15) },
		{ name = "CS04_NormalEnd", pos = Vector3.new(-188, 10, 82), look = Vector3.new(-160, 5, 56) },
		{ name = "CS04_TrueStart", pos = Vector3.new(102, 11, -54), look = Vector3.new(122, 4, -72) },
		{ name = "CS04_TrueMid", pos = Vector3.new(122, 20, -46), look = Vector3.new(122, 3, -72) },
		{ name = "CS04_TrueEnd", pos = Vector3.new(144, 10, -134), look = Vector3.new(124, 5, -124) },
		{ name = "CS04_BadStart", pos = Vector3.new(108, 7, -4), look = Vector3.new(108, 7, -18) },
		{ name = "CS04_BadEnd", pos = Vector3.new(116, 6.5, -6), look = Vector3.new(121, 6.2, -12) },
		{ name = "CS04_SecretStart", pos = Vector3.new(100, 12, -52), look = Vector3.new(122, 4, -72) },
		{ name = "CS04_SecretMid", pos = Vector3.new(144, 9, -112), look = Vector3.new(124, 5, -126) },
		{ name = "CS04_SecretEnd", pos = Vector3.new(148, 14, -138), look = Vector3.new(122, 5, -126) },
	}
	for _, cm in ipairs(cams) do
		P(cutsceneCamsFolder, cm.name, Vector3.new(1.5, 1.5, 2.2), CFrame.lookAt(cm.pos, cm.look), Color3.fromRGB(65, 195, 255), Enum.Material.Neon, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	end
end

-- All 34 PatrolWaypoints (from WorldManifest.PatrolWaypoints)
do
	local patrols = {
		Patrol_A_R02_Gate = Vector3.new(-170, 2, 70),
		Patrol_A_R05_Yard = Vector3.new(-160, 2, 30),
		Patrol_A_R04_Lane = Vector3.new(-209, 2, 74),
		Patrol_B_R06_West = Vector3.new(-114, 2, 30),
		Patrol_B_R06_Mid = Vector3.new(-73, 2, 30),
		Patrol_B_R06_East = Vector3.new(-46, 2, 30),
		Patrol_B_R07_SOS = Vector3.new(-73, 2, 9),
		Patrol_B_R08_Pump = Vector3.new(-66, 2, 58),
		Patrol_C_WestLoop_N = Vector3.new(-28, 2, -45),
		Patrol_C_WestLoop_Mid = Vector3.new(-28, 2, 30),
		Patrol_C_WestLoop_S = Vector3.new(-28, 2, 113),
		Patrol_C_R09_West = Vector3.new(-2, 2, -45),
		Patrol_C_R09_Mid = Vector3.new(24, 2, -45),
		Patrol_C_R09_East = Vector3.new(52, 2, -45),
		Patrol_C_EastLoop_N = Vector3.new(76, 2, -45),
		Patrol_C_EastLoop_Mid = Vector3.new(76, 2, 30),
		Patrol_C_EastLoop_S = Vector3.new(76, 2, 113),
		Patrol_C_Spine_Mid = Vector3.new(24, 2, 30),
		Patrol_C_R10_Rail = Vector3.new(24, 2, -5),
		Patrol_C_R11_Archive = Vector3.new(24, 2, 57),
		Patrol_C_R12_West = Vector3.new(6, 2, 113),
		Patrol_C_R12_Center = Vector3.new(24, 2, 104),
		Patrol_C_R12_East = Vector3.new(46, 2, 108),
		Patrol_D_R13_Seal = Vector3.new(108, 2, 30),
		Patrol_D_R14_Shrine = Vector3.new(152, 2, 30),
		Patrol_D_R15_Sub = Vector3.new(127, 2, 82),
		Patrol_D_R16_Bunker = Vector3.new(127, 2, 110),
		Patrol_E_R17_Gate = Vector3.new(113, 2, -21),
		Patrol_E_R18_House = Vector3.new(176, 2, -41),
		Patrol_E_R19_South = Vector3.new(122, 2, -50),
		Patrol_E_R19_West = Vector3.new(102, 2, -72),
		Patrol_E_R19_East = Vector3.new(142, 2, -72),
		Patrol_E_R19_North = Vector3.new(122, 2, -94),
		Patrol_E_R20_Cliff = Vector3.new(129, 2, -120),
	}
	for name, pos in pairs(patrols) do
		P(patrolWaypointsFolder, name, Vector3.new(1.5, 1.5, 1.5), CFrame.new(pos), Color3.fromRGB(255, 195, 72), Enum.Material.Neon, { Transparency = 1, CanCollide = false, CastShadow = false, CanQuery = false, CanTouch = false })
	end
end

-- ============================================================================
-- 7. CALIBRATE BALANCED HORROR LIGHTING, FIX OUTDOOR SIGNPOST WIDTH & CANQUERY
-- ============================================================================
-- Widen outdoor room signpost legs slightly so they never clip SurfaceGui text
for _, rm in ipairs(roomsFolder:GetChildren()) do
	local arch = rm:FindFirstChild("Architecture")
	if arch then
		local board = arch:FindFirstChild("Sign_" .. rm.Name)
		local pL = arch:FindFirstChild("SignPostL_" .. rm.Name)
		local pR = arch:FindFirstChild("SignPostR_" .. rm.Name)
		if board and pL and pR then
			pL.CFrame = CFrame.new(board.Position.X - 2.95, 2.75, board.Position.Z)
			pR.CFrame = CFrame.new(board.Position.X + 2.95, 2.75, board.Position.Z)
		end
	end
end

local Lighting = game:GetService("Lighting")
Lighting.ClockTime = 0.75
Lighting.GeographicLatitude = 33.6
Lighting.Brightness = 1.35
Lighting.Ambient = Color3.fromRGB(44, 52, 66)
Lighting.OutdoorAmbient = Color3.fromRGB(56, 68, 90)
Lighting.ColorShift_Top = Color3.fromRGB(70, 94, 134)
Lighting.ColorShift_Bottom = Color3.fromRGB(28, 34, 44)
Lighting.EnvironmentDiffuseScale = 0.56
Lighting.EnvironmentSpecularScale = 0.60
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.35
Lighting.ExposureCompensation = 0.32

local fog = Lighting:FindFirstChild("InunakiFog")
if fog and fog:IsA("Atmosphere") then
	fog.Density = 0.30
	fog.Offset = 0.21
	fog.Color = Color3.fromRGB(58, 72, 96)
	fog.Decay = Color3.fromRGB(28, 36, 52)
	fog.Glare = 0.15
	fog.Haze = 1.65
end
local grade = Lighting:FindFirstChild("InunakiGrade")
if grade and grade:IsA("ColorCorrectionEffect") then
	grade.Brightness = 0.02
	grade.Contrast = 0.08
	grade.Saturation = -0.16
	grade.TintColor = Color3.fromRGB(230, 238, 250)
end
local bloom = Lighting:FindFirstChild("InunakiBloom")
if bloom and bloom:IsA("BloomEffect") then
	bloom.Intensity = 0.35
	bloom.Threshold = 1.15
end

-- Calibrate room/corridor PointLights idempotently for moody atmospheric horror pools
for _, desc in ipairs(root:GetDescendants()) do
	if desc:IsA("PointLight") then
		if desc:GetAttribute("OrigBrightness") == nil then
			desc:SetAttribute("OrigBrightness", desc.Brightness)
			desc:SetAttribute("OrigRange", desc.Range)
		end
		local ob = desc:GetAttribute("OrigBrightness")
		local orng = desc:GetAttribute("OrigRange")
		desc.Brightness = math.clamp(ob * 1.65, 1.6, 2.9)
		desc.Range = math.clamp(orng * 1.28, 18, 48)
	end
end

local cleanedDeco = 0
for _, desc in ipairs(root:GetDescendants()) do
	if desc:IsA("BasePart") and not desc.CanCollide and not desc:IsA("SpawnLocation") then
		if not desc:FindFirstChildOfClass("ProximityPrompt") then
			if desc.CanQuery or desc.CanTouch then
				desc.CanQuery = false
				desc.CanTouch = false
				cleanedDeco += 1
			end
		end
	end
end

return string.format(
	"06_BuildInteractablesWaypointsAndProps OK - parts=%d, interactables=%d, checkpoints=%d, entitySpawns=%d, cutsceneCams=%d, patrolWPs=%d, hidingSpots=%d, clues=%d, cleanedDeco=%d",
	partCount,
	#interactablesFolder:GetChildren(),
	#checkpointsFolder:GetChildren(),
	#entitySpawnsFolder:GetChildren(),
	#cutsceneCamsFolder:GetChildren(),
	#patrolWaypointsFolder:GetChildren(),
	#CollectionService:GetTagged("HidingSpot"),
	#clueSpecs,
	cleanedDeco
)
