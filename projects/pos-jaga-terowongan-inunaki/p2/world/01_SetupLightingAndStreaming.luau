-- 01_SetupLightingAndStreaming.luau
-- Configures Workspace Streaming, removes default Baseplate/SpawnLocation,
-- configures Future horror Lighting + Atmosphere, and builds canonical Workspace.InunakiComplex hierarchy.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

-- 1. Configure Workspace Streaming (GDD & Canonical Spec) + Anti-Swap Place Identity (Lock 2)
Workspace:SetAttribute("ExpectedPlaceRole", "PLAY")
Workspace.StreamingEnabled = true
Workspace.StreamingMinRadius = 96
Workspace.StreamingTargetRadius = 256
Workspace.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic

-- 2. Cleanly remove default Baseplate, SpawnLocation, and any prior InunakiComplex rebuild
for _, name in ipairs({ "Baseplate", "SpawnLocation", "InunakiComplex" }) do
	local existing = Workspace:FindFirstChild(name)
	if existing then
		existing:Destroy()
	end
end

-- Clear any leftover Terrain voxels so world starts clean
if Workspace.Terrain then
	Workspace.Terrain:Clear()
end

-- 3. Configure Horror Atmosphere Lighting (Balanced Moonlit Mountain Night + Warm/Cold Tunnel Contrast)
pcall(function()
	Lighting.Technology = Enum.Technology.Future
end)
Lighting.ClockTime = 0.75 -- Deep post-midnight mountain shift
Lighting.GeographicLatitude = 33.6 -- Fukuoka / Inunaki Mountain latitude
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

-- Clear default Lighting effects & install tailored horror effects
for _, child in ipairs(Lighting:GetChildren()) do
	child:Destroy()
end

local sky = Instance.new("Sky")
sky.Name = "InunakiNightSky"
sky.CelestialBodiesShown = true
sky.StarCount = 2600
sky.MoonAngularSize = 14
sky.SunAngularSize = 6
sky.Parent = Lighting

local atmosphere = Instance.new("Atmosphere")
atmosphere.Name = "InunakiFog"
atmosphere.Density = 0.30
atmosphere.Offset = 0.21
atmosphere.Color = Color3.fromRGB(58, 72, 96)
atmosphere.Decay = Color3.fromRGB(28, 36, 52)
atmosphere.Glare = 0.15
atmosphere.Haze = 1.65
atmosphere.Parent = Lighting

local colorCorr = Instance.new("ColorCorrectionEffect")
colorCorr.Name = "InunakiGrade"
colorCorr.Brightness = 0.02
colorCorr.Contrast = 0.08
colorCorr.Saturation = -0.16
colorCorr.TintColor = Color3.fromRGB(230, 238, 250)
colorCorr.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name = "InunakiBloom"
bloom.Enabled = true
bloom.Intensity = 0.35
bloom.Size = 24
bloom.Threshold = 1.15
bloom.Parent = Lighting

-- 4. Build Canonical Workspace.InunakiComplex Folder Hierarchy
local root = Instance.new("Folder")
root.Name = "InunakiComplex"
root.Parent = Workspace

local sectors = Instance.new("Folder")
sectors.Name = "Sectors"
sectors.Parent = root
for _, secName in ipairs({ "SectorA", "SectorB", "SectorC", "SectorD", "SectorE" }) do
	local sec = Instance.new("Folder")
	sec.Name = secName
	sec.Parent = sectors
end

local rooms = Instance.new("Folder")
rooms.Name = "Rooms"
rooms.Parent = root

local corridors = Instance.new("Folder")
corridors.Name = "Corridors"
corridors.Parent = root

local environment = Instance.new("Folder")
environment.Name = "Environment"
environment.Parent = root

local interactables = Instance.new("Folder")
interactables.Name = "Interactables"
interactables.Parent = root

local checkpoints = Instance.new("Folder")
checkpoints.Name = "Checkpoints"
checkpoints.Parent = root

local waypoints = Instance.new("Folder")
waypoints.Name = "Waypoints"
waypoints.Parent = root

local entitySpawns = Instance.new("Folder")
entitySpawns.Name = "EntitySpawns"
entitySpawns.Parent = waypoints

local cutsceneCams = Instance.new("Folder")
cutsceneCams.Name = "CutsceneCams"
cutsceneCams.Parent = waypoints

local patrolWaypoints = Instance.new("Folder")
patrolWaypoints.Name = "PatrolWaypoints"
patrolWaypoints.Parent = waypoints

local entities = Instance.new("Folder")
entities.Name = "Entities"
entities.Parent = root

print("[01_SetupLightingAndStreaming] OK - StreamingEnabled=" .. tostring(Workspace.StreamingEnabled) .. ", Min=" .. Workspace.StreamingMinRadius .. ", Target=" .. Workspace.StreamingTargetRadius .. ", Hierarchy initialized.")
