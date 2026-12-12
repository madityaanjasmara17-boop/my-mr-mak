--!strict
-- EntityManager.server.luau
-- Target: ServerScriptService.InunakiServer.EntityManager
-- Place 2: Pos Jaga: Terowongan Inunaki
--
-- Server-authoritative AI, PathfindingService navigation, Day 1-7 lifecycle,
-- Anti-Gliding R6Animator orchestration, Boss Phase 1/2 shockwave escalation,
-- Kakek Genji Solo H4-6 Auto-Revive, Turis Rina H6 R12->R02 Escort,
-- SOS Booth 180-deg Soft-Scare, and GameSignal / StateSync integration.

local PathfindingService = game:GetService("PathfindingService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local R6Animator = require(script.Parent:WaitForChild("R6Animator"))

-- Register non-blocking collision group for Day 6 Turis Rina escort (GDD: CanCollide=false saat follow)
local CG_PLAYER = "InunakiPlayer"
local CG_FRIENDLY_FOLLOW = "InunakiFriendlyFollow"
pcall(function()
	PhysicsService:RegisterCollisionGroup(CG_PLAYER)
end)
pcall(function()
	PhysicsService:RegisterCollisionGroup(CG_FRIENDLY_FOLLOW)
end)
pcall(function()
	PhysicsService:CollisionGroupSetCollidable(CG_PLAYER, CG_FRIENDLY_FOLLOW, false)
end)

local function setModelCollisionGroup(model: Model, groupName: string)
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			pcall(function()
				desc.CollisionGroup = groupName
			end)
		end
	end
end

local function tagPlayerCharacterCollision(player: Player)
	local function apply(char: Model)
		setModelCollisionGroup(char, CG_PLAYER)
		char.DescendantAdded:Connect(function(desc: Instance)
			if desc:IsA("BasePart") then
				pcall(function()
					desc.CollisionGroup = CG_PLAYER
				end)
			end
		end)
	end
	if player.Character then
		apply(player.Character)
	end
	player.CharacterAdded:Connect(apply)
end

Players.PlayerAdded:Connect(tagPlayerCharacterCollision)
for _, existingPlayer in ipairs(Players:GetPlayers()) do
	tagPlayerCharacterCollision(existingPlayer)
end

-- ============================================================================
-- VERIFIED AUDIO IDS (from AssetIds.luau, UniverseId 10782067917)
-- ============================================================================
local AUDIO_IDS = {
	voice_kakek_genji_warning = "rbxassetid://133712330153685",
	voice_sesepuh_inunaki_boss = "rbxassetid://126947222460985",
	voice_sos_phone_whisper = "rbxassetid://81726061139935",
	sfx_jumpscare_sting = "rbxassetid://88547422954496",
	sfx_sos_phone_ring = "rbxassetid://134079364472602",
	sfx_walkie_static = "rbxassetid://111282137315737",
	sfx_hint_ping = "rbxassetid://72393938588317",
}

-- Optionally override from ReplicatedStorage.InunakiShared.AssetIds if already installed
task.spawn(function()
	local shared = ReplicatedStorage:WaitForChild("InunakiShared", 10)
	if not shared then
		return
	end
	local assetMod = shared:FindFirstChild("AssetIds")
	if assetMod and assetMod:IsA("ModuleScript") then
		local ok, data = pcall(require, assetMod)
		if ok and type(data) == "table" and type(data.Audio) == "table" then
			for k, v in pairs(data.Audio) do
				if type(v) == "string" then
					AUDIO_IDS[k] = v
				end
			end
		end
	end
end)

-- ============================================================================
-- SHARED FOLDERS, BINDABLES & REMOTES
-- ============================================================================
local function ensureFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local complexFolder = Workspace:WaitForChild("InunakiComplex", 15) or ensureFolder(Workspace, "InunakiComplex")
local entitiesFolder = ensureFolder(complexFolder, "Entities")
local templatesFolder = ensureFolder(ServerStorage, "InunakiEntities")
local parkFolder = ensureFolder(ServerStorage, "InunakiEntityPark")

local bindablesFolder = ensureFolder(ServerStorage, "InunakiBindables")
local gameSignal = bindablesFolder:FindFirstChild("GameSignal") :: BindableEvent?
if not gameSignal then
	local ev = Instance.new("BindableEvent")
	ev.Name = "GameSignal"
	ev.Parent = bindablesFolder
	gameSignal = ev
end

local subtitleRemote: RemoteEvent? = nil
task.spawn(function()
	local shared = ReplicatedStorage:WaitForChild("InunakiShared", 20)
	if not shared then
		return
	end
	local remotes = shared:WaitForChild("Remotes", 20)
	if not remotes then
		return
	end
	local sub = remotes:WaitForChild("SubtitleEvent", 20)
	if sub and sub:IsA("RemoteEvent") then
		subtitleRemote = sub
	end
end)

local function emitGameSignal(payload: { [string]: any })
	if gameSignal then
		gameSignal:Fire(payload)
	end
end

local function sendSubtitle(speaker: string, text: string, duration: number?, targetPlayer: Player?)
	if not subtitleRemote then
		return
	end
	local payload = {
		speaker = speaker,
		text = text,
		duration = duration or 4.0,
	}
	if targetPlayer then
		subtitleRemote:FireClient(targetPlayer, payload)
	else
		subtitleRemote:FireAllClients(payload)
	end
end

-- ============================================================================
-- WORLD COORDINATES & PATROL WAYPOINTS (WorldManifest.luau canonical fallback)
-- ============================================================================
local FALLBACK_SPAWNS: { [string]: CFrame } = {
	NPC_KakekGenji = CFrame.lookAt(Vector3.new(-164, 3, 68), Vector3.new(-144, 3, 64)),
	NPC_TurisRina = CFrame.lookAt(Vector3.new(-178, 3, 76), Vector3.new(-164, 3, 68)),
	NPC_TurisRina_Day6 = CFrame.lookAt(Vector3.new(28, 3, 116), Vector3.new(24, 3, 104)),
	Ent_PenjagaBayangan = CFrame.lookAt(Vector3.new(-58, 3, 30), Vector3.new(-112, 3, 30)),
	Ent_WargaBerkabut = CFrame.lookAt(Vector3.new(16, 3, 112), Vector3.new(38, 3, 112)),
	Ent_ManifestasiSOS = CFrame.lookAt(Vector3.new(-73, 3, 6), Vector3.new(-73, 3, 20)),
	Boss_SesepuhInunaki = CFrame.lookAt(Vector3.new(122, 3.75, -88), Vector3.new(122, 3.75, -60)),
}

local SPAWN_MARKER_MAP: { [string]: string } = {
	NPC_KakekGenji = "Spawn_KakekGenji",
	NPC_TurisRina = "Spawn_TurisRina",
	Ent_PenjagaBayangan = "Spawn_PenjagaBayangan",
	Ent_WargaBerkabut = "Spawn_WargaBerkabut",
	Ent_ManifestasiSOS = "Spawn_ManifestasiSOS",
	Boss_SesepuhInunaki = "Spawn_SesepuhInunaki",
}

local FALLBACK_PATROL_COORDS: { [string]: Vector3 } = {
	Patrol_B_R06_West = Vector3.new(-114, 2, 30),
	Patrol_B_R06_Mid = Vector3.new(-73, 2, 30),
	Patrol_B_R06_East = Vector3.new(-46, 2, 30),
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
}

local PATROL_ROUTES: { [string]: { string } } = {
	Ent_PenjagaBayangan = {
		"Patrol_B_R06_East",
		"Patrol_B_R06_Mid",
		"Patrol_B_R06_West",
		"Patrol_B_R06_Mid",
		"Patrol_C_WestLoop_Mid",
		"Patrol_C_WestLoop_N",
		"Patrol_C_R09_West",
		"Patrol_C_R09_Mid",
		"Patrol_C_R09_East",
		"Patrol_C_EastLoop_N",
		"Patrol_C_EastLoop_Mid",
		"Patrol_C_Spine_Mid",
		"Patrol_C_WestLoop_Mid",
		"Patrol_C_WestLoop_S",
		"Patrol_C_R12_Center",
		"Patrol_C_WestLoop_S",
	},
	Ent_WargaBerkabut = {
		"Patrol_C_R12_Center",
		"Patrol_C_R12_East",
		"Patrol_C_EastLoop_S",
		"Patrol_D_R15_Sub",
		"Patrol_D_R16_Bunker",
		"Patrol_D_R15_Sub",
		"Patrol_D_R14_Shrine",
		"Patrol_D_R13_Seal",
		"Patrol_C_EastLoop_Mid",
		"Patrol_C_Spine_Mid",
		"Patrol_C_R11_Archive",
		"Patrol_C_R12_Center",
	},
	Boss_SesepuhInunaki = {
		"Patrol_E_R19_North",
		"Patrol_E_R19_East",
		"Patrol_E_R19_South",
		"Patrol_E_R17_Gate",
		"Patrol_E_R18_House",
		"Patrol_E_R17_Gate",
		"Patrol_E_R19_South",
		"Patrol_E_R19_West",
	},
}

-- Exact GDD Section 8.1 Combat & Detection Specs
type EntitySpec = {
	Hostile: boolean,
	MinDay: number,
	MaxDay: number,
	WalkSpeed: number,
	ChaseSpeed: number,
	Phase2ChaseSpeed: number?,
	Damage: number,
	ComposureLoss: number,
	AttackRange: number,
	AttackCooldown: number,
	VisionRange: number,
	HearRange: number,
	FovCos: number,
	LoseAggroTime: number,
	RespawnLostTime: number?,
	HitEffect: string,
	LeashCenter: Vector3,
	LeashRadius: number,
	AgentRadius: number,
	AgentHeight: number,
}

local ENTITY_SPECS: { [string]: EntitySpec } = {
	Ent_PenjagaBayangan = {
		Hostile = true,
		MinDay = 4,
		MaxDay = 7,
		WalkSpeed = 11,
		ChaseSpeed = 17.5,
		Damage = 35,
		ComposureLoss = 25,
		AttackRange = 5.5,
		AttackCooldown = 2.2,
		VisionRange = 42,
		HearRange = 28,
		FovCos = math.cos(math.rad(68)),
		LoseAggroTime = 7.0,
		HitEffect = "ShadowSlash",
		LeashCenter = Vector3.new(-15, 0, 30),
		LeashRadius = 165,
		AgentRadius = 2.4,
		AgentHeight = 5.5,
	},
	Ent_WargaBerkabut = {
		Hostile = true,
		MinDay = 5,
		MaxDay = 7,
		WalkSpeed = 10,
		ChaseSpeed = 19,
		Damage = 40,
		ComposureLoss = 20,
		AttackRange = 5.0,
		AttackCooldown = 1.8,
		VisionRange = 22,
		HearRange = 55,
		FovCos = math.cos(math.rad(62)),
		LoseAggroTime = 6.5,
		RespawnLostTime = 25.0,
		HitEffect = "FogGrab",
		LeashCenter = Vector3.new(85, 0, 72),
		LeashRadius = 165,
		AgentRadius = 2.4,
		AgentHeight = 5.5,
	},
	Boss_SesepuhInunaki = {
		Hostile = true,
		MinDay = 6,
		MaxDay = 7,
		WalkSpeed = 12,
		ChaseSpeed = 18.5,
		Phase2ChaseSpeed = 20.5,
		Damage = 50,
		ComposureLoss = 30,
		AttackRange = 7.0,
		AttackCooldown = 2.0,
		VisionRange = 55,
		HearRange = 45,
		FovCos = math.cos(math.rad(75)),
		LoseAggroTime = 9.0,
		HitEffect = "BossSlam",
		LeashCenter = Vector3.new(130, 0, -55),
		LeashRadius = 140,
		AgentRadius = 3.0,
		AgentHeight = 6.5,
	},
}

local DEFAULT_PATH_PARAMS = {
	AgentRadius = 2.4,
	AgentHeight = 5.5,
	AgentCanJump = false,
	WaypointSpacing = 5,
}

-- Safe R02 bounds for Turis Rina escort rescue check & R19 Well focus
local R02_SAFE_CENTER = Vector3.new(-164, 3, 68)
local R02_RESCUE_RADIUS = 24
local R19_WELL_CENTER = Vector3.new(122, 3, -72)

-- ============================================================================
-- RUNTIME STATE
-- ============================================================================
local currentDay = 1
local currentObjective = "OBJ-01"
local adminEntitiesEnabled = true
local endingPaused = false
local cutsceneActive = false
local bossPhase = 1
local bossSealed = false
local bossSealToken = 0
local rinaRescued = false
local rinaEscortPlayer: Player? = nil
local lastSOSScareTime = -999
local lastGenjiVoiceTime = -999
local lastBossVoiceTime = -999

local function areHostilesAllowed(): boolean
	return adminEntitiesEnabled and not endingPaused
end

local function isInSectorASafeZone(pos: Vector3): boolean
	-- Protects R01 Guardhouse, R02 Gas Station, R03 Mess Checkpoints (CP-1..7), R04 Generator from hostile spawn-camping
	return pos.X <= -114 and pos.Z >= 50
end

local function isDoorClosed(doorName: string): boolean
	for _, desc in ipairs(complexFolder:GetDescendants()) do
		if desc.Name == doorName then
			if desc:IsA("BasePart") then
				return desc.CanCollide
			elseif desc:IsA("Model") then
				for _, p in ipairs(desc:GetDescendants()) do
					if p:IsA("BasePart") and p.CanCollide then
						return true
					end
				end
				return false
			end
		end
	end
	return false
end

local hiddenPlayers: { [Player]: boolean } = {}
local soloReviveUsedByPlayer: { [number]: number } = {} -- userId -> count used in H4-6

type AgentRuntime = {
	name: string,
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	head: BasePart,
	spec: EntitySpec?,
	active: boolean,
	state: string, -- Idle | Patrol | Investigate | Chase | Attack | Stunned | Follow | SoftScare | Defeat
	targetPlayer: Player?,
	investigatePos: Vector3?,
	lastSeenPos: Vector3?,
	lastSeenTime: number,
	lostTrailTime: number,
	stunUntil: number,
	lastAttackTime: number,
	patrolIndex: number,
	patrolPoints: { Vector3 },
	waypoints: { PathWaypoint },
	wpIndex: number,
	path: Path?,
	pathBlockedConn: RBXScriptConnection?,
	pathVersion: number,
	pathComputing: boolean,
	lastPathCompute: number,
	stuckAnchorPos: Vector3,
	stuckTimer: number,
	searchTimer: number,
}

local agents: { [string]: AgentRuntime } = {}

-- ============================================================================
-- AUDIO & VFX HELPERS
-- ============================================================================
local function playSpatialSound(parent: Instance, soundName: string, assetId: string, volume: number?, maxDist: number?)
	if not parent or assetId == "" then
		return
	end
	local existing = parent:FindFirstChild(soundName)
	local snd: Sound
	if existing and existing:IsA("Sound") then
		snd = existing
	else
		snd = Instance.new("Sound")
		snd.Name = soundName
		snd.RollOffMode = Enum.RollOffMode.InverseTapered
		snd.RollOffMinDistance = 8
		snd.RollOffMaxDistance = maxDist or 65
		snd.Parent = parent
	end
	snd.SoundId = assetId
	snd.Volume = volume or 0.85
	snd:Play()
end

local function spawnBossShockwaveVFX(centerPos: Vector3, radius: number, color: Color3)
	local ring = Instance.new("Part")
	ring.Name = "BossShockwaveRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.25
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanTouch = false
	ring.CanQuery = false
	ring.CastShadow = false
	ring.Size = Vector3.new(0.25, 3, 3)
	ring.CFrame = CFrame.new(centerPos.X, 0.25, centerPos.Z) * CFrame.Angles(0, 0, math.pi / 2)
	ring.Parent = Workspace

	local tween = TweenService:Create(
		ring,
		TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{
			Size = Vector3.new(0.15, radius * 2, radius * 2),
			Transparency = 1,
		}
	)
	tween:Play()
	tween.Completed:Connect(function()
		ring:Destroy()
	end)
end

-- ============================================================================
-- WAYPOINT & SPAWN RESOLUTION
-- ============================================================================
local function getSpawnCFrame(entityName: string, overrideKey: string?): CFrame
	if overrideKey and FALLBACK_SPAWNS[overrideKey] then
		return FALLBACK_SPAWNS[overrideKey]
	end
	local waypointsFolder = complexFolder:FindFirstChild("Waypoints")
	local entitySpawns = if waypointsFolder then waypointsFolder:FindFirstChild("EntitySpawns") else nil
	local markerName = SPAWN_MARKER_MAP[entityName]
	if entitySpawns and markerName then
		local marker = entitySpawns:FindFirstChild(markerName)
		if marker and marker:IsA("BasePart") then
			return marker.CFrame
		end
	end
	return FALLBACK_SPAWNS[entityName] or CFrame.new(0, 3, 0)
end

local function buildPatrolList(entityName: string): { Vector3 }
	local routeNames = PATROL_ROUTES[entityName]
	if not routeNames then
		return {}
	end
	local waypointsFolder = complexFolder:FindFirstChild("Waypoints")
	local list: { Vector3 } = {}
	for _, wpName in ipairs(routeNames) do
		local found: Vector3? = nil
		if waypointsFolder then
			local inst = waypointsFolder:FindFirstChild(wpName, true)
			if inst and inst:IsA("BasePart") then
				found = inst.Position
			end
		end
		if not found then
			found = FALLBACK_PATROL_COORDS[wpName]
		end
		if found then
			table.insert(list, found)
		end
	end
	return list
end

local function groundModelAt(model: Model, targetCF: CFrame)
	local s = (model:GetAttribute("RigScale") :: number?) or 1.0
	local rootOffset = 3.0 * s
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { entitiesFolder }
	local wp = complexFolder:FindFirstChild("Waypoints")
	if wp then
		table.insert(ignore, wp)
	end
	params.FilterDescendantsInstances = ignore

	local res = Workspace:Raycast(targetCF.Position + Vector3.new(0, 8, 0), Vector3.new(0, -30, 0), params)
	local pos: Vector3
	if res then
		pos = Vector3.new(targetCF.Position.X, res.Position.Y + rootOffset, targetCF.Position.Z)
	else
		pos = Vector3.new(targetCF.Position.X, rootOffset, targetCF.Position.Z)
	end
	local rot = targetCF - targetCF.Position
	model:PivotTo(CFrame.new(pos) * rot)
end

local function setServerNetworkAuthority(model: Model, anchored: boolean)
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	root.Anchored = anchored
	if not anchored then
		pcall(function()
			root:SetNetworkOwner(nil)
		end)
	end
end

-- ============================================================================
-- PLAYER SENSORY HELPERS
-- ============================================================================
local function isPlayerHidden(player: Player): boolean
	if hiddenPlayers[player] == true then
		return true
	end
	if player:GetAttribute("IsHidden") == true or player:GetAttribute("Inunaki_IsHiding") == true then
		return true
	end
	return false
end

local function isPlayerFlashlightOn(player: Player): boolean
	return player:GetAttribute("FlashlightOn") == true or player:GetAttribute("Inunaki_FlashlightOn") == true
end

local function isPlayerSafelyHidden(player: Player): boolean
	-- GDD Rule 1: Hiding spot grants stealth immunity ONLY when flashlight is OFF!
	return isPlayerHidden(player) and not isPlayerFlashlightOn(player)
end

local function isPlayerTargetable(player: Player): (boolean, BasePart?)
	if cutsceneActive then
		return false, nil
	end
	if player:GetAttribute("IsDowned") == true or player:GetAttribute("Inunaki_IsDowned") == true then
		return false, nil
	end
	if player:GetAttribute("InCutscene") == true or player:GetAttribute("Inunaki_InCutscene") == true then
		return false, nil
	end
	local char = player.Character
	if not char then
		return false, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not hrp or not hrp:IsA("BasePart") then
		return false, nil
	end
	return true, hrp
end

local function hasLineOfSight(agent: AgentRuntime, targetPart: BasePart): boolean
	local origin = agent.head.Position
	local dest = targetPart.Position + Vector3.new(0, 1.2, 0)
	local diff = dest - origin
	if diff.Magnitude < 0.5 then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { entitiesFolder }
	if targetPart.Parent then
		table.insert(ignore, targetPart.Parent)
	end
	local wp = complexFolder:FindFirstChild("Waypoints")
	if wp then
		table.insert(ignore, wp)
	end
	params.FilterDescendantsInstances = ignore

	local res = Workspace:Raycast(origin, diff, params)
	return res == nil
end

local function detectBestPlayer(agent: AgentRuntime): (Player?, BasePart?, number)
	local spec = agent.spec
	if not spec then
		return nil, nil, math.huge
	end
	local bestPlayer: Player? = nil
	local bestPart: BasePart? = nil
	local bestDist = math.huge
	local forward = agent.root.CFrame.LookVector

	for _, player in ipairs(Players:GetPlayers()) do
		local ok, hrp = isPlayerTargetable(player)
		if not ok or not hrp then
			continue
		end
		-- Never spawn-camp Sector A checkpoint rooms (R01-R04)
		if isInSectorASafeZone(hrp.Position) then
			continue
		end
		-- GDD Rule 1: Hidden + Flashlight OFF = 100% undetectable
		if isPlayerSafelyHidden(player) then
			continue
		end

		local delta = hrp.Position - agent.root.Position
		local dist = delta.Magnitude
		local flashOn = isPlayerFlashlightOn(player)

		-- Hidden + Flashlight ON betrays position within 22 studs; unhidden + Flashlight ON gives +25% vision range
		local effectiveVision: number
		if isPlayerHidden(player) and flashOn then
			effectiveVision = math.min(spec.VisionRange, 22)
		else
			effectiveVision = spec.VisionRange * (if flashOn then 1.25 else 1.0)
		end

		if dist > effectiveVision then
			continue
		end

		-- Close awareness (10 studs 360 deg) or FOV cone
		local inCone = dist <= 10
		if not inCone and dist > 0.1 then
			local dir = delta / dist
			if forward:Dot(dir) >= spec.FovCos then
				inCone = true
			end
		end

		if inCone and dist < bestDist and hasLineOfSight(agent, hrp) then
			bestDist = dist
			bestPlayer = player
			bestPart = hrp
		end
	end

	return bestPlayer, bestPart, bestDist
end

-- ============================================================================
-- PATHFINDING HELPERS (Global Budget + Async Compute + XZ Reach + Stuck Recovery)
-- ============================================================================
local pathBudgetThisTick = 0
local MAX_PATH_COMPUTES_PER_TICK = 2

local function clearPath(agent: AgentRuntime)
	if agent.pathBlockedConn then
		agent.pathBlockedConn:Disconnect()
		agent.pathBlockedConn = nil
	end
	agent.waypoints = {}
	agent.wpIndex = 1
	agent.pathVersion += 1
end

local function requestPath(agent: AgentRuntime, goalPos: Vector3, forceRecompute: boolean?)
	local now = os.clock()
	if agent.pathComputing then
		return
	end
	if not forceRecompute and (now - agent.lastPathCompute) < 0.75 then
		return
	end
	if pathBudgetThisTick >= MAX_PATH_COMPUTES_PER_TICK then
		return
	end

	pathBudgetThisTick += 1
	agent.pathComputing = true
	agent.lastPathCompute = now
	agent.pathVersion += 1
	local myVersion = agent.pathVersion
	local startPos = agent.root.Position

	local agentParams = if agent.spec then {
		AgentRadius = agent.spec.AgentRadius,
		AgentHeight = agent.spec.AgentHeight,
		AgentCanJump = false,
		WaypointSpacing = 5,
	} else DEFAULT_PATH_PARAMS

	task.spawn(function()
		local path = PathfindingService:CreatePath(agentParams)
		local ok = pcall(function()
			path:ComputeAsync(startPos, goalPos)
		end)
		agent.pathComputing = false

		if myVersion ~= agent.pathVersion or not agent.active or not agent.model.Parent then
			return
		end

		if ok and path.Status == Enum.PathStatus.Success then
			local wps = path:GetWaypoints()
			if #wps >= 2 then
				if agent.pathBlockedConn then
					agent.pathBlockedConn:Disconnect()
				end
				agent.path = path
				agent.waypoints = wps
				agent.wpIndex = 2
				agent.pathBlockedConn = path.Blocked:Connect(function(blockedIdx: number)
					if blockedIdx >= agent.wpIndex then
						clearPath(agent)
					end
				end)
				agent.humanoid:MoveTo(wps[2].Position)
				return
			end
		end

		-- Fallback: move directly toward goal if corridor is open
		agent.waypoints = {}
		agent.wpIndex = 1
		agent.humanoid:MoveTo(goalPos)
	end)
end

local function followCurrentPath(agent: AgentRuntime, goalPos: Vector3, directChase: boolean)
	-- Direct MoveTo when chasing in clear close sight for zero path jitter
	if directChase then
		local distXZ = Vector3.new(goalPos.X - agent.root.Position.X, 0, goalPos.Z - agent.root.Position.Z).Magnitude
		if distXZ <= 24 then
			agent.humanoid:MoveTo(goalPos)
			return
		end
	end

	if #agent.waypoints > 0 and agent.wpIndex <= #agent.waypoints then
		local wp = agent.waypoints[agent.wpIndex]
		local distXZ = Vector3.new(wp.Position.X - agent.root.Position.X, 0, wp.Position.Z - agent.root.Position.Z).Magnitude
		if distXZ < 3.8 then
			agent.wpIndex += 1
			if agent.wpIndex <= #agent.waypoints then
				agent.humanoid:MoveTo(agent.waypoints[agent.wpIndex].Position)
			else
				clearPath(agent)
			end
		else
			agent.humanoid:MoveTo(wp.Position)
		end
	else
		requestPath(agent, goalPos, false)
	end
end

local function setAgentState(agent: AgentRuntime, newState: string)
	if agent.state == newState then
		return
	end
	agent.state = newState
	agent.model:SetAttribute("EntityState", newState)

	if newState == "Patrol" or newState == "Investigate" then
		R6Animator.setState(agent.model, "Walk")
	elseif newState == "Chase" then
		R6Animator.setState(agent.model, "Chase", agent.name == "Boss_SesepuhInunaki" and bossPhase >= 2)
	elseif newState == "Follow" then
		R6Animator.setState(agent.model, "Walk")
	elseif newState == "Stunned" then
		R6Animator.setState(agent.model, "Stunned")
	elseif newState == "Defeat" then
		R6Animator.setState(agent.model, "Defeat")
	elseif newState == "SoftScare" then
		R6Animator.setState(agent.model, "SoftScare")
	else
		R6Animator.setState(agent.model, "Idle")
	end
end

-- ============================================================================
-- BOSS PHASE 1 / PHASE 2 VISUAL & COMBAT TRANSITIONS
-- ============================================================================
local function applyBossPhaseVisuals(phase: number)
	bossPhase = phase
	local agent = agents["Boss_SesepuhInunaki"]
	if not agent then
		return
	end
	agent.model:SetAttribute("BossPhase", phase)
	R6Animator.setPhase2(agent.model, phase >= 2)

	local details = agent.model:FindFirstChild("Details")
	local torso = agent.model:FindFirstChild("Torso")
	local head = agent.model:FindFirstChild("Head")
	local isP2 = phase >= 2

	if details then
		local core = details:FindFirstChild("Phase2StaffCore")
		if core and core:IsA("BasePart") then
			core.Transparency = if isP2 then 0.1 else 1
			local p2Light = core:FindFirstChild("Phase2Light")
			if p2Light and p2Light:IsA("PointLight") then
				p2Light.Enabled = isP2
			end
		end
	end
	if torso then
		local embers = torso:FindFirstChild("Phase2Embers")
		if embers and embers:IsA("ParticleEmitter") then
			embers.Enabled = isP2
		end
		local mist = torso:FindFirstChild("BossMistEmitter")
		if mist and mist:IsA("ParticleEmitter") then
			mist.Rate = if isP2 then 28 else 14
		end
	end
	if head then
		local eyeLight = head:FindFirstChild("BossEyeLight")
		if eyeLight and eyeLight:IsA("PointLight") then
			eyeLight.Brightness = if isP2 then 2.6 else 1.5
			eyeLight.Range = if isP2 then 16 else 11
		end
	end

	if isP2 and agent.active and not bossSealed then
		agent.humanoid:MoveTo(agent.root.Position)
		R6Animator.triggerOneShot(agent.model, "Phase2", 1.35, { phase2 = true })
		-- Note: ObjectivePuzzleServer owns Phase 2 voice & urgent subtitle (prevents double voice/subtitle overwrite)
		spawnBossShockwaveVFX(agent.root.Position, 20, Color3.fromRGB(255, 36, 36))
		if agent.state ~= "Chase" then
			agent.investigatePos = R19_WELL_CENTER
			agent.searchTimer = 6.0
			clearPath(agent)
			setAgentState(agent, "Investigate")
		end
	end
end

local function triggerBossSealed()
	bossSealed = true
	bossSealToken += 1
	local myToken = bossSealToken
	local agent = agents["Boss_SesepuhInunaki"]
	if not agent then
		return
	end
	clearPath(agent)
	agent.targetPlayer = nil
	agent.humanoid.WalkSpeed = 0
	agent.humanoid:MoveTo(agent.root.Position)
	setAgentState(agent, "Defeat")
	R6Animator.triggerOneShot(agent.model, "Defeat", 3.0)
	spawnBossShockwaveVFX(agent.root.Position, 24, Color3.fromRGB(245, 212, 118))

	task.delay(3.5, function()
		if bossSealToken == myToken and bossSealed and agent.model and agent.model.Parent then
			agent.active = false
			R6Animator.resetPose(agent.model)
			agent.model.Parent = parkFolder
		end
	end)
end

-- ============================================================================
-- ENTITY ACTIVATION & PARKING PER DAY
-- ============================================================================
local function setEntityActive(entityName: string, shouldBeActive: boolean, overrideSpawnKey: string?)
	local agent = agents[entityName]
	if not agent then
		return
	end

	if shouldBeActive then
		if agent.model.Parent ~= entitiesFolder then
			agent.model.Parent = entitiesFolder
		end
		local spawnCF = getSpawnCFrame(entityName, overrideSpawnKey)
		groundModelAt(agent.model, spawnCF)
		agent.active = true
		clearPath(agent)
		agent.targetPlayer = nil
		agent.investigatePos = nil
		agent.stuckTimer = 0
		agent.stuckAnchorPos = agent.root.Position

		if agent.spec and agent.spec.Hostile then
			setServerNetworkAuthority(agent.model, false)
			agent.humanoid.WalkSpeed = agent.spec.WalkSpeed
			setAgentState(agent, "Patrol")
		elseif entityName == "NPC_KakekGenji" then
			setServerNetworkAuthority(agent.model, true)
			setAgentState(agent, "Idle")
		elseif entityName == "NPC_TurisRina" then
			if currentDay == 6 and not rinaRescued then
				setServerNetworkAuthority(agent.model, true)
				local torso = agent.model:FindFirstChild("Torso")
				local prompt = if torso then torso:FindFirstChild("TalkPrompt") else nil
				if prompt and prompt:IsA("ProximityPrompt") then
					prompt.ActionText = "Ajak Evakuasi ke R02"
					prompt.ObjectText = "Rina (Bersembunyi)"
					prompt.Enabled = true
				end
			else
				setServerNetworkAuthority(agent.model, true)
				local torso = agent.model:FindFirstChild("Torso")
				local prompt = if torso then torso:FindFirstChild("TalkPrompt") else nil
				if prompt and prompt:IsA("ProximityPrompt") then
					prompt.ActionText = "Bicara"
					prompt.ObjectText = "Rina (Turis)"
					prompt.Enabled = true
				end
			end
			setAgentState(agent, "Idle")
		elseif entityName == "Ent_ManifestasiSOS" then
			setServerNetworkAuthority(agent.model, true)
			setAgentState(agent, "Idle")
		end
	else
		agent.active = false
		clearPath(agent)
		agent.targetPlayer = nil
		agent.investigatePos = nil
		R6Animator.resetPose(agent.model)
		if agent.model.Parent ~= parkFolder then
			agent.model.Parent = parkFolder
		end
	end
end

local function refreshDayEntities(day: number)
	currentDay = math.clamp(day, 1, 7)

	-- Kakek Genji is always stationed at R02 (Days 1-7)
	setEntityActive("NPC_KakekGenji", true)

	-- Turis Rina: Day 2 at R02; Day 6 behind sedan at R12 (or stays at R02 if already rescued)
	if currentDay == 2 then
		setEntityActive("NPC_TurisRina", true)
	elseif currentDay == 6 then
		if rinaRescued then
			setEntityActive("NPC_TurisRina", true)
		else
			rinaEscortPlayer = nil
			setEntityActive("NPC_TurisRina", true, "NPC_TurisRina_Day6")
		end
	elseif currentDay == 7 and rinaRescued then
		setEntityActive("NPC_TurisRina", true)
	else
		setEntityActive("NPC_TurisRina", false)
	end

	-- Ent_ManifestasiSOS stays parked until triggered on Days 4-7 (prevents standing openly in R07)
	setEntityActive("Ent_ManifestasiSOS", false)

	-- Hostile patrolling entities gated strictly by GDD Day, Ending Pause & AdminToggleEntities
	if not areHostilesAllowed() then
		setEntityActive("Ent_PenjagaBayangan", false)
		setEntityActive("Ent_WargaBerkabut", false)
		setEntityActive("Boss_SesepuhInunaki", false)
		return
	end

	setEntityActive("Ent_PenjagaBayangan", currentDay >= 4)
	setEntityActive("Ent_WargaBerkabut", currentDay >= 5)
	setEntityActive("Boss_SesepuhInunaki", currentDay >= 6 and not bossSealed)

	if currentDay < 7 and bossPhase ~= 1 then
		applyBossPhaseVisuals(1)
	end
end

-- ============================================================================
-- SPECIAL INTERACTIONS: SOS TRAP, SOLO REVIVE, SHRINE STUN, RINA ESCORT
-- ============================================================================
local function triggerSOSScare(targetPlayer: Player?, customPos: Vector3?, applyDamage: boolean?)
	if not areHostilesAllowed() then
		return
	end
	local now = os.clock()
	if (now - lastSOSScareTime) < 45 then
		return
	end
	local agent = agents["Ent_ManifestasiSOS"]
	if not agent then
		return
	end
	lastSOSScareTime = now

	-- Position Manifestasi SOS at R07 booth glass (never clipping inside player body!)
	local spawnCF = getSpawnCFrame("Ent_ManifestasiSOS")
	local phrp = if targetPlayer and targetPlayer.Character then targetPlayer.Character:FindFirstChild("HumanoidRootPart") else nil
	if customPos then
		local tooCloseToPlayer = phrp and phrp:IsA("BasePart") and (customPos - phrp.Position).Magnitude < 2.5
		if tooCloseToPlayer and phrp and phrp:IsA("BasePart") then
			-- Place at canonical R07 booth marker if player is in R07, else 4.5 studs in front of player
			if (phrp.Position - spawnCF.Position).Magnitude > 16 then
				spawnCF = CFrame.new(phrp.Position + phrp.CFrame.LookVector * 4.5)
			end
		else
			spawnCF = CFrame.new(customPos)
		end
	end
	if phrp and phrp:IsA("BasePart") then
		local lookPos = Vector3.new(phrp.Position.X, spawnCF.Position.Y, phrp.Position.Z)
		if (lookPos - spawnCF.Position).Magnitude > 0.5 then
			spawnCF = CFrame.lookAt(spawnCF.Position, lookPos)
		end
	end

	agent.model.Parent = entitiesFolder
	groundModelAt(agent.model, spawnCF)
	setServerNetworkAuthority(agent.model, true)
	agent.active = true
	setAgentState(agent, "SoftScare")

	R6Animator.triggerOneShot(agent.model, "SoftScare", 1.25)
	playSpatialSound(agent.head, "SOSSting", AUDIO_IDS.sfx_jumpscare_sting, 0.65, 55)

	-- Note: ObjectivePuzzleServer owns phone-trap damage (20 HP / -40 Composure), voice & urgent subtitle
	-- to guarantee zero double-damage; emit EntityHitPlayer only if explicitly requested by another caller.
	if applyDamage == true and targetPlayer then
		playSpatialSound(agent.head, "SOSWhisper", AUDIO_IDS.voice_sos_phone_whisper, 0.9, 55)
		sendSubtitle("Telepon Darurat SOS", "...jangan angkat... jangan menoleh ke kaca...", 2.6, targetPlayer)
		emitGameSignal({
			type = "EntityHitPlayer",
			entity = "Ent_ManifestasiSOS",
			player = targetPlayer,
			damage = 20,
			composureDamage = 40,
			composureLoss = 40,
			effect = "SOSScare",
		})
	end

	task.delay(1.35, function()
		if agent.model then
			agent.active = false
			R6Animator.resetPose(agent.model)
			agent.model.Parent = parkFolder
			setAgentState(agent, "Idle")
		end
	end)
end

local function triggerShrineBellStun(duration: number?, specificEntity: string?)
	local dur = duration or 8.0
	local now = os.clock()

	for name, agent in pairs(agents) do
		if not agent.active or not agent.spec or not agent.spec.Hostile then
			continue
		end
		if specificEntity and name ~= specificEntity then
			continue
		end
		local entityDur = dur
		if name == "Boss_SesepuhInunaki" and not specificEntity then
			entityDur = math.min(dur, 3.0)
		elseif name == "Ent_WargaBerkabut" and not specificEntity then
			entityDur = math.min(dur, 4.5)
		end

		clearPath(agent)
		agent.targetPlayer = nil
		agent.investigatePos = nil
		agent.stunUntil = math.max(agent.stunUntil, now + entityDur)
		agent.humanoid.WalkSpeed = 0
		agent.humanoid:MoveTo(agent.root.Position)
		setAgentState(agent, "Stunned")
	end
end

local function triggerSoloRevive(player: Player)
	if not player or not player.Parent then
		return
	end
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil

	-- Record solo revive usage (GDD: Days 4-6 Solo 1P Kakek Genji rescue)
	-- Note: ObjectivePuzzleServer handles player HP restore, checkpoint teleport to R03 & subtitle.
	-- EntityManager clears all hostile aggro, pushes nearby threats back to spawn, and animates Kakek Genji.
	soloReviveUsedByPlayer[player.UserId] = (soloReviveUsedByPlayer[player.UserId] or 0) + 1

	for _, agent in pairs(agents) do
		if agent.active and agent.spec and agent.spec.Hostile then
			if agent.targetPlayer == player then
				agent.targetPlayer = nil
				clearPath(agent)
				setAgentState(agent, "Patrol")
			end
			if hrp and hrp:IsA("BasePart") and (agent.root.Position - hrp.Position).Magnitude < 65 then
				groundModelAt(agent.model, getSpawnCFrame(agent.name))
				clearPath(agent)
			end
		end
	end

	local genji = agents["NPC_KakekGenji"]
	if genji and genji.active then
		if hrp and hrp:IsA("BasePart") then
			R6Animator.setLookTarget(genji.model, hrp.Position)
		end
		R6Animator.triggerOneShot(genji.model, "Interact", 4.0)
	end

	emitGameSignal({
		type = "SoloReviveCompleted",
		player = player,
		rescuer = "NPC_KakekGenji",
		day = currentDay,
	})
end

local function setRinaPassThrough(model: Model, passThrough: boolean)
	-- GDD: Turis Rina uses CanCollide=false saat follow (via non-player CollisionGroup + limb CanCollide=false)
	-- so she walks cleanly on floors without ever body-blocking players in corridors/doorways.
	setModelCollisionGroup(model, if passThrough then CG_FRIENDLY_FOLLOW else "Default")
	for _, partName in ipairs({ "Torso", "Head", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }) do
		local p = model:FindFirstChild(partName)
		if p and p:IsA("BasePart") then
			if passThrough then
				p.CanCollide = false
			elseif partName == "Torso" or partName == "Head" then
				p.CanCollide = true
			end
		end
	end
end

local function completeRinaEscort()
	local rina = agents["NPC_TurisRina"]
	rinaRescued = true
	rinaEscortPlayer = nil
	if not rina then
		return
	end
	clearPath(rina)
	rina.humanoid:MoveTo(rina.root.Position)
	setRinaPassThrough(rina.model, false)
	groundModelAt(rina.model, getSpawnCFrame("NPC_TurisRina"))
	setServerNetworkAuthority(rina.model, true)
	setAgentState(rina, "Idle")
	R6Animator.triggerOneShot(rina.model, "Interact", 3.5)

	local torso = rina.model:FindFirstChild("Torso")
	local prompt = if torso then torso:FindFirstChild("TalkPrompt") else nil
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.ActionText = "Bicara"
		prompt.ObjectText = "Rina (Aman di R02)"
		prompt.Enabled = true
	end
end

local function startRinaEscort(player: Player)
	local rina = agents["NPC_TurisRina"]
	if not rina or not rina.active or rinaRescued or rinaEscortPlayer ~= nil then
		return
	end
	rinaEscortPlayer = player
	setServerNetworkAuthority(rina.model, false)
	setRinaPassThrough(rina.model, true)
	rina.humanoid.WalkSpeed = 14
	setAgentState(rina, "Follow")

	local torso = rina.model:FindFirstChild("Torso")
	local prompt = if torso then torso:FindFirstChild("TalkPrompt") else nil
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.Enabled = false
	end
end

-- ============================================================================
-- AGENT INITIALIZATION & PROMPT WIRING
-- ============================================================================
local function ensureEntityModel(entityName: string): Model?
	local existing = entitiesFolder:FindFirstChild(entityName)
	if existing and existing:IsA("Model") then
		return existing
	end
	local parked = parkFolder:FindFirstChild(entityName)
	if parked and parked:IsA("Model") then
		parked.Parent = entitiesFolder
		return parked
	end
	local tpl = templatesFolder:FindFirstChild(entityName)
	if tpl and tpl:IsA("Model") then
		local clone = tpl:Clone()
		clone.Parent = entitiesFolder
		return clone
	end
	warn("[EntityManager] Missing entity model:", entityName)
	return nil
end

local function wireFriendlyPrompts(entityName: string, agent: AgentRuntime)
	local torso = agent.model:FindFirstChild("Torso")
	if not torso then
		return
	end
	local prompt = torso:FindFirstChild("TalkPrompt")
	if not prompt or not prompt:IsA("ProximityPrompt") then
		return
	end

	prompt.Triggered:Connect(function(player: Player)
		local phrp = if player.Character then player.Character:FindFirstChild("HumanoidRootPart") else nil
		if phrp and phrp:IsA("BasePart") then
			R6Animator.setLookTarget(agent.model, phrp.Position)
		end
		R6Animator.triggerOneShot(agent.model, "Interact", 3.2)

		if entityName == "NPC_KakekGenji" then
			local now = os.clock()
			-- On OBJ-13, ObjectivePuzzleServer owns 2D voice_kakek_genji_warning + subtitles (prevents audio echo!)
			if currentDay >= 4 and currentObjective ~= "OBJ-13" and (now - lastGenjiVoiceTime) > 18 then
				lastGenjiVoiceTime = now
				playSpatialSound(agent.head, "GenjiWarning", AUDIO_IDS.voice_kakek_genji_warning, 0.8, 50)
			end
			emitGameSignal({
				type = "NPCInteracted",
				npc = "NPC_KakekGenji",
				player = player,
				day = currentDay,
			})
		elseif entityName == "NPC_TurisRina" then
			-- ObjectivePuzzleServer is sole authority to trigger Day 6 escort via StartRinaEscort GameSignal on OBJ-24
			emitGameSignal({
				type = "NPCInteracted",
				npc = "NPC_TurisRina",
				player = player,
				day = currentDay,
			})
		end
	end)
end

local function onAnimatorEvent(eventName: string, model: Model)
	if model.Name ~= "Boss_SesepuhInunaki" then
		return
	end
	local agent = agents["Boss_SesepuhInunaki"]
	if not agent or not agent.active then
		return
	end

	if eventName == "StaffTap" then
		-- Subtle eerie iron ring resonance every 3.0s during Boss Idle
		playSpatialSound(agent.root, "StaffTapSFX", AUDIO_IDS.sfx_hint_ping, 0.35, 55)
	elseif eventName == "StaffSlam" then
		-- Overhead Shakujo slam impact VFX (enhanced AoE shockwave in Phase 2)
		local slamRadius = if bossPhase >= 2 then 16 else 8
		local slamColor = if bossPhase >= 2 then Color3.fromRGB(255, 32, 32) else Color3.fromRGB(165, 32, 36)
		spawnBossShockwaveVFX(agent.root.Position + agent.root.CFrame.LookVector * 3.5, slamRadius, slamColor)
		playSpatialSound(agent.root, "StaffSlamSFX", AUDIO_IDS.sfx_jumpscare_sting, 0.45, 75)

		-- Phase 2 Shockwave AoE check (respects hiding stealth & wall line-of-sight)
		if bossPhase >= 2 then
			for _, player in ipairs(Players:GetPlayers()) do
				if player == agent.targetPlayer then
					continue
				end
				local ok, phrp = isPlayerTargetable(player)
				if ok and phrp and not isPlayerSafelyHidden(player) then
					if (phrp.Position - agent.root.Position).Magnitude <= 12 and hasLineOfSight(agent, phrp) then
						emitGameSignal({
							type = "EntityHitPlayer",
							entity = "Boss_SesepuhInunaki",
							player = player,
							damage = 30,
							composureDamage = 20,
							composureLoss = 20,
							effect = "BossPhase2Shockwave",
						})
					end
				end
			end
		end
	end
end

local function registerAllEntities()
	local names = {
		"NPC_KakekGenji",
		"NPC_TurisRina",
		"Ent_PenjagaBayangan",
		"Ent_WargaBerkabut",
		"Ent_ManifestasiSOS",
		"Boss_SesepuhInunaki",
	}

	for _, name in ipairs(names) do
		local model = ensureEntityModel(name)
		if not model then
			continue
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart")
		local head = model:FindFirstChild("Head")
		if not hum or not root or not root:IsA("BasePart") or not head or not head:IsA("BasePart") then
			warn("[EntityManager] Malformed R6 model:", name)
			continue
		end

		-- Enforce runtime-only Humanoid states (SetStateEnabled does not serialize across Studio save/clone)
		hum.HipHeight = 0
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Flying, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)

		local scale = (model:GetAttribute("RigScale") :: number?) or 1.0
		R6Animator.register(model, name, {
			scale = scale,
			onEvent = onAnimatorEvent,
		})

		local runtime: AgentRuntime = {
			name = name,
			model = model,
			humanoid = hum,
			root = root,
			head = head,
			spec = ENTITY_SPECS[name],
			active = true,
			state = "Idle",
			targetPlayer = nil,
			investigatePos = nil,
			lastSeenPos = nil,
			lastSeenTime = 0,
			lostTrailTime = 0,
			stunUntil = 0,
			lastAttackTime = -10,
			patrolIndex = 1,
			patrolPoints = buildPatrolList(name),
			waypoints = {},
			wpIndex = 1,
			path = nil,
			pathBlockedConn = nil,
			pathVersion = 0,
			pathComputing = false,
			lastPathCompute = -10,
			stuckAnchorPos = root.Position,
			stuckTimer = 0,
			searchTimer = 0,
		}

		agents[name] = runtime

		if name == "NPC_KakekGenji" or name == "NPC_TurisRina" then
			wireFriendlyPrompts(name, runtime)
		end
	end
end

-- ============================================================================
-- PER-AGENT AI UPDATE (10 Hz)
-- ============================================================================
local function stepFriendlyNPC(agent: AgentRuntime, _dt: number)
	-- Ambient look-at closest player within 18 studs
	local closestPos: Vector3? = nil
	local closestDist = 18
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hrp and hrp:IsA("BasePart") then
			local d = (hrp.Position - agent.root.Position).Magnitude
			if d < closestDist then
				closestDist = d
				closestPos = hrp.Position
			end
		end
	end
	R6Animator.setLookTarget(agent.model, closestPos)

	-- Day 6 Turis Rina Escort Follow (R12 -> R02)
	if agent.name == "NPC_TurisRina" and agent.state == "Follow" and not rinaRescued then
		-- Check if Rina reached R02 safe zone near Kakek Genji!
		local distToSafe = (Vector3.new(agent.root.Position.X, 0, agent.root.Position.Z) - Vector3.new(R02_SAFE_CENTER.X, 0, R02_SAFE_CENTER.Z)).Magnitude
		if distToSafe <= R02_RESCUE_RADIUS then
			local rescuer = rinaEscortPlayer
			completeRinaEscort()
			emitGameSignal({
				type = "RinaRescued",
				player = rescuer,
				day = currentDay,
			})
			return
		end

		-- Follow escort player smoothly
		if rinaEscortPlayer and rinaEscortPlayer.Parent then
			local ok, phrp = isPlayerTargetable(rinaEscortPlayer)
			if ok and phrp then
				local dist = (phrp.Position - agent.root.Position).Magnitude
				if dist > 6.5 then
					agent.humanoid.WalkSpeed = if dist > 16 then 16 else 14
					followCurrentPath(agent, phrp.Position, dist < 22 and hasLineOfSight(agent, phrp))
				else
					agent.humanoid:MoveTo(agent.root.Position)
				end
				return
			end
		end

		-- Escort player left or downed: pick any nearby alive player within 24 studs
		for _, p in ipairs(Players:GetPlayers()) do
			local ok, phrp = isPlayerTargetable(p)
			if ok and phrp and (phrp.Position - agent.root.Position).Magnitude <= 24 then
				rinaEscortPlayer = p
				break
			end
		end
	end
end

local function stepHostileAgent(agent: AgentRuntime, dt: number, now: number)
	local spec = agent.spec
	if not spec or agent.state == "Defeat" then
		return
	end

	-- Pause hostile pursuit cleanly while a cinematic cutscene is active
	if cutsceneActive then
		agent.humanoid:MoveTo(agent.root.Position)
		if agent.state == "Chase" then
			agent.targetPlayer = nil
			clearPath(agent)
			setAgentState(agent, "Idle")
		end
		return
	end

	-- 1. Stunned state (8s Shrine Bell / Ofuda)
	if agent.state == "Stunned" then
		agent.humanoid.WalkSpeed = 0
		agent.humanoid:MoveTo(agent.root.Position)
		if now >= agent.stunUntil then
			agent.humanoid.WalkSpeed = spec.WalkSpeed
			setAgentState(agent, "Patrol")
		end
		return
	end

	-- 2. Sensory scan for visible, targetable players (respects hiding + flashlight rule)
	local seenPlayer, seenPart, _seenDist = detectBestPlayer(agent)
	if seenPlayer and seenPart then
		local wasPatrolling = agent.state ~= "Chase"
		agent.targetPlayer = seenPlayer
		agent.lastSeenPos = seenPart.Position
		agent.lastSeenTime = now
		agent.lostTrailTime = 0
		R6Animator.setLookTarget(agent.model, seenPart.Position)

		if wasPatrolling then
			clearPath(agent)
			if agent.name == "Boss_SesepuhInunaki" and (now - lastBossVoiceTime) > 18 then
				lastBossVoiceTime = now
				playSpatialSound(agent.head, "BossVoice", AUDIO_IDS.voice_sesepuh_inunaki_boss, 0.95, 85)
			end
		end
		setAgentState(agent, "Chase")
	end

	-- 3. State execution
	if agent.state == "Chase" then
		local chaseSpeed = if (agent.name == "Boss_SesepuhInunaki" and bossPhase >= 2 and spec.Phase2ChaseSpeed)
			then spec.Phase2ChaseSpeed
			else spec.ChaseSpeed
		agent.humanoid.WalkSpeed = chaseSpeed

		local target = agent.targetPlayer
		local validTarget = false
		local targetHRP: BasePart? = nil
		if target and target.Parent then
			local ok, hrp = isPlayerTargetable(target)
			if ok and hrp and not isPlayerSafelyHidden(target) and not isInSectorASafeZone(hrp.Position) then
				validTarget = true
				targetHRP = hrp
			end
		end

		-- Territory leash check (prevent dragging Boss out of Sector E or hostiles into Sector A checkpoints)
		local leashDist = (Vector3.new(agent.root.Position.X, 0, agent.root.Position.Z) - Vector3.new(spec.LeashCenter.X, 0, spec.LeashCenter.Z)).Magnitude
		if leashDist > spec.LeashRadius and (now - agent.lastSeenTime) > 2.5 then
			agent.targetPlayer = nil
			agent.investigatePos = nil
			clearPath(agent)
			setAgentState(agent, "Patrol")
			return
		end

		if validTarget and targetHRP then
			local dist = (targetHRP.Position - agent.root.Position).Magnitude
			local los = hasLineOfSight(agent, targetHRP)
			if los then
				agent.lastSeenPos = targetHRP.Position
				agent.lastSeenTime = now
				R6Animator.setLookTarget(agent.model, targetHRP.Position)
			end

			-- Attack check (requires clear line-of-sight so entities NEVER hit through solid walls!)
			if dist <= spec.AttackRange and los and (now - agent.lastAttackTime) >= spec.AttackCooldown then
				agent.lastAttackTime = now
				agent.humanoid:MoveTo(agent.root.Position)
				R6Animator.triggerOneShot(agent.model, "Attack", 0.72)

				emitGameSignal({
					type = "EntityHitPlayer",
					entity = agent.name,
					player = target,
					damage = spec.Damage,
					composureDamage = spec.ComposureLoss,
					composureLoss = spec.ComposureLoss,
					effect = spec.HitEffect,
				})
				return
			end

			if (now - agent.lastSeenTime) <= spec.LoseAggroTime then
				local goal = if los then targetHRP.Position else (agent.lastSeenPos or targetHRP.Position)
				followCurrentPath(agent, goal, los)
			else
				-- Lost visual trail -> investigate last seen position
				agent.targetPlayer = nil
				agent.investigatePos = agent.lastSeenPos
				agent.searchTimer = 4.0
				clearPath(agent)
				setAgentState(agent, "Investigate")
			end
		else
			-- Player hid safely or became untargetable -> respect hiding spot, search last seen pos briefly
			agent.targetPlayer = nil
			agent.investigatePos = agent.lastSeenPos
			agent.searchTimer = 3.5
			clearPath(agent)
			setAgentState(agent, "Investigate")
		end
	elseif agent.state == "Investigate" then
		agent.humanoid.WalkSpeed = spec.WalkSpeed + 2.5
		local goal = agent.investigatePos
		if not goal or isInSectorASafeZone(goal) then
			agent.investigatePos = nil
			setAgentState(agent, "Patrol")
			return
		end
		local distXZ = Vector3.new(goal.X - agent.root.Position.X, 0, goal.Z - agent.root.Position.Z).Magnitude
		if distXZ <= 4.5 then
			agent.humanoid:MoveTo(agent.root.Position)
			agent.searchTimer -= dt
			if agent.searchTimer <= 0 then
				agent.investigatePos = nil
				clearPath(agent)
				setAgentState(agent, "Patrol")
			end
		else
			followCurrentPath(agent, goal, false)
		end
	else
		-- Patrol state
		agent.humanoid.WalkSpeed = spec.WalkSpeed
		R6Animator.setLookTarget(agent.model, nil)

		-- Warga Berkabut 25s trail-lost repositioning (GDD Section 8.1; never teleports into locked R15/R16!)
		if spec.RespawnLostTime then
			agent.lostTrailTime += dt
			if agent.lostTrailTime >= spec.RespawnLostTime and #agent.patrolPoints > 0 then
				agent.lostTrailTime = 0
				local anyNear = false
				for _, p in ipairs(Players:GetPlayers()) do
					local ok, hrp = isPlayerTargetable(p)
					if ok and hrp and (hrp.Position - agent.root.Position).Magnitude < 32 then
						anyNear = true
						break
					end
				end
				if not anyNear then
					local r15Closed = isDoorClosed("Door_R15")
					local r16Closed = isDoorClosed("Door_R16")
					local candidates: { Vector3 } = {}
					for _, pt in ipairs(agent.patrolPoints) do
						local inR16 = pt.X >= 108 and pt.X <= 146 and pt.Z >= 98 and pt.Z <= 128
						local inR15 = pt.X >= 102 and pt.X <= 152 and pt.Z >= 62 and pt.Z <= 102
						if (inR16 and r16Closed) or (inR15 and r15Closed) then
							continue
						end
						table.insert(candidates, pt)
					end
					if #candidates > 0 then
						local pick = candidates[math.random(1, #candidates)]
						groundModelAt(agent.model, CFrame.new(pick))
						clearPath(agent)
					end
				end
			end
		end

		if #agent.patrolPoints > 0 then
			local wpGoal = agent.patrolPoints[agent.patrolIndex]
			local distXZ = Vector3.new(wpGoal.X - agent.root.Position.X, 0, wpGoal.Z - agent.root.Position.Z).Magnitude
			if distXZ <= 5.0 then
				agent.patrolIndex = (agent.patrolIndex % #agent.patrolPoints) + 1
				clearPath(agent)
			else
				followCurrentPath(agent, wpGoal, false)
			end
		end
	end

	-- 4. Stuck recovery (ONLY while actively trying to locomote)
	if agent.state == "Patrol" or agent.state == "Chase" or agent.state == "Investigate" then
		local movedXZ = Vector3.new(
			agent.root.Position.X - agent.stuckAnchorPos.X,
			0,
			agent.root.Position.Z - agent.stuckAnchorPos.Z
		).Magnitude
		if movedXZ < 0.75 then
			agent.stuckTimer += dt
			if agent.stuckTimer >= 2.4 then
				agent.stuckTimer = 0
				agent.stuckAnchorPos = agent.root.Position
				clearPath(agent)
				if agent.state == "Patrol" and #agent.patrolPoints > 0 then
					agent.patrolIndex = (agent.patrolIndex % #agent.patrolPoints) + 1
				elseif agent.state == "Investigate" then
					agent.investigatePos = nil
					setAgentState(agent, "Patrol")
				end
			end
		else
			agent.stuckTimer = 0
			agent.stuckAnchorPos = agent.root.Position
		end
	else
		agent.stuckTimer = 0
		agent.stuckAnchorPos = agent.root.Position
	end
end

-- ============================================================================
-- PROXIMITY TENSION BROADCAST (via GameSignal -> ObjectivePuzzleServer -> PlayerAction)
-- ============================================================================
local function broadcastProximityTension()
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if not hrp or not hrp:IsA("BasePart") then
			continue
		end

		local nearestName = ""
		local nearestDist = math.huge
		local anyChasing = false

		for name, agent in pairs(agents) do
			if agent.active and agent.spec and agent.spec.Hostile then
				local d = (agent.root.Position - hrp.Position).Magnitude
				if d < nearestDist then
					nearestDist = d
					nearestName = name
				end
				if agent.state == "Chase" and agent.targetPlayer == player then
					anyChasing = true
				end
			end
		end

		if nearestDist < 75 then
			local tension = math.clamp(1 - (nearestDist / 60), 0, 1)
			if anyChasing then
				tension = math.max(tension, 0.85)
			end
			emitGameSignal({
				type = "EntityProximity",
				player = player,
				entity = nearestName,
				distance = math.floor(nearestDist * 10) / 10,
				tension = math.floor(tension * 100) / 100,
				chasing = anyChasing,
				bossPhase = bossPhase,
			})
		end
	end
end

-- ============================================================================
-- GAMESIGNAL LISTENER (Contract with systems-dev)
-- ============================================================================
local function handleGameSignal(payload: any)
	if type(payload) ~= "table" then
		return
	end
	local sigType = payload.type
	if type(sigType) ~= "string" then
		return
	end

	if sigType == "DayChanged" then
		local day = tonumber(payload.day) or 1
		endingPaused = false
		if day == 1 then
			-- Clean run reset (preserves adminEntitiesEnabled so it stays synced with PartyState.entitiesEnabled)
			bossSealed = false
			bossSealToken += 1
			bossPhase = 1
			rinaRescued = false
			rinaEscortPlayer = nil
			soloReviveUsedByPlayer = {}
			local boss = agents["Boss_SesepuhInunaki"]
			if boss then
				R6Animator.clearOneShot(boss.model)
			end
		elseif day <= 6 and bossSealed then
			bossSealed = false
			bossSealToken += 1
			bossPhase = 1
			local boss = agents["Boss_SesepuhInunaki"]
			if boss then
				R6Animator.clearOneShot(boss.model)
			end
		end
		refreshDayEntities(day)
	elseif sigType == "ObjectiveChanged" then
		endingPaused = false
		if type(payload.objectiveId) == "string" then
			currentObjective = payload.objectiveId
			if currentObjective == "OBJ-01" and bossSealed then
				bossSealed = false
				bossSealToken += 1
				bossPhase = 1
				local boss = agents["Boss_SesepuhInunaki"]
				if boss then
					R6Animator.clearOneShot(boss.model)
				end
			elseif currentObjective == "OBJ-21" and currentDay < 6 then
				refreshDayEntities(6)
			end
		end
	elseif sigType == "CutsceneState" then
		cutsceneActive = payload.active == true
		if cutsceneActive then
			for _, agent in pairs(agents) do
				if agent.active and agent.spec and agent.spec.Hostile then
					agent.targetPlayer = nil
					clearPath(agent)
					agent.humanoid:MoveTo(agent.root.Position)
					setAgentState(agent, "Idle")
				end
			end
		else
			for _, agent in pairs(agents) do
				if agent.active and agent.spec and agent.spec.Hostile and agent.state == "Idle" then
					setAgentState(agent, "Patrol")
				end
			end
		end
	elseif sigType == "PlayerNoise" then
		if not areHostilesAllowed() or cutsceneActive then
			return
		end
		local pos = payload.position
		local radius = tonumber(payload.radius) or 25
		local sourcePlayer = if typeof(payload.player) == "Instance" and payload.player:IsA("Player") then payload.player else nil
		if typeof(pos) == "Vector3" then
			if isInSectorASafeZone(pos) then
				return
			end
			if sourcePlayer and isPlayerSafelyHidden(sourcePlayer) and radius < 50 then
				return
			end
			for _, agent in pairs(agents) do
				if not agent.active or not agent.spec or not agent.spec.Hostile then
					continue
				end
				if agent.state == "Chase" or agent.state == "Stunned" or agent.state == "Defeat" then
					continue
				end
				-- Calibrated hearing distance by sound loudness (GDD: Warga Berkabut 55-stud sprint hunter, quiet cues stay short)
				local effectiveHear: number
				if radius >= 50 then
					effectiveHear = math.max(agent.spec.HearRange, radius)
				elseif radius >= 28 then
					effectiveHear = agent.spec.HearRange
				elseif radius >= 19 then
					effectiveHear = math.min(agent.spec.HearRange, if agent.name == "Ent_WargaBerkabut" then 28 else 22)
				else
					effectiveHear = math.min(agent.spec.HearRange, radius)
				end

				if (agent.root.Position - pos).Magnitude <= effectiveHear then
					-- Anti-thrash: do not reset pathfinding when already investigating near the same point
					local alreadyClose = agent.state == "Investigate"
						and agent.investigatePos ~= nil
						and (agent.investigatePos - pos).Magnitude <= 6.5
					agent.investigatePos = pos
					agent.searchTimer = 4.5
					if not alreadyClose then
						clearPath(agent)
						setAgentState(agent, "Investigate")
					end
				end
			end
		end
	elseif sigType == "PlayerHidden" then
		local player = payload.player
		local hidden = payload.hidden == true
		if typeof(player) == "Instance" and player:IsA("Player") then
			hiddenPlayers[player] = hidden
			if hidden and not isPlayerFlashlightOn(player) then
				-- Immediately disengage chasing entities if player hid with flashlight OFF (GDD Rule 1)
				for _, agent in pairs(agents) do
					if agent.active and agent.targetPlayer == player then
						local char = player.Character
						local phrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
						local tooClose = phrp and phrp:IsA("BasePart") and (phrp.Position - agent.root.Position).Magnitude < 7.5
						if not tooClose then
							agent.targetPlayer = nil
							agent.investigatePos = agent.lastSeenPos
							agent.searchTimer = 3.5
							clearPath(agent)
							setAgentState(agent, "Investigate")
						end
					end
				end
			end
		end
	elseif sigType == "BossPhase" then
		local phase = tonumber(payload.phase) or 1
		if phase >= 2 and currentDay >= 6 then
			setEntityActive("Boss_SesepuhInunaki", true)
		end
		applyBossPhaseVisuals(phase)
	elseif sigType == "BossSealed" or sigType == "BossDefeated" then
		triggerBossSealed()
	elseif sigType == "AdminToggleEntities" then
		adminEntitiesEnabled = payload.enabled ~= false
		refreshDayEntities(currentDay)
	elseif sigType == "TriggerSoloRevive" then
		local player = payload.player
		if typeof(player) == "Instance" and player:IsA("Player") then
			triggerSoloRevive(player)
		end
	elseif sigType == "StunPenjagaBayangan" then
		triggerShrineBellStun(tonumber(payload.duration) or 8.0, "Ent_PenjagaBayangan")
	elseif sigType == "ShrineBellStun" or sigType == "StunEntity" then
		triggerShrineBellStun(tonumber(payload.duration), if type(payload.entity) == "string" then payload.entity else nil)
	elseif sigType == "TriggerManifestasiSOS" or sigType == "TriggerSOSScare" then
		local player = if typeof(payload.player) == "Instance" and payload.player:IsA("Player") then payload.player else nil
		local pos = if typeof(payload.position) == "Vector3" then payload.position else nil
		triggerSOSScare(player, pos, payload.applyDamage == true)
	elseif sigType == "StartRinaEscort" then
		local player = payload.player
		if typeof(player) == "Instance" and player:IsA("Player") then
			startRinaEscort(player)
		end
	elseif sigType == "CompleteRinaEscort" then
		completeRinaEscort()
	elseif sigType == "EndingTriggered" then
		-- Pause all hostile entities cleanly once an ending triggers (without overwriting admin toggle)
		endingPaused = true
		refreshDayEntities(currentDay)
	elseif sigType == "SpawnEntity" and type(payload.entity) == "string" then
		setEntityActive(payload.entity, true)
	end
end

if gameSignal then
	gameSignal.Event:Connect(handleGameSignal)
end

Players.PlayerRemoving:Connect(function(player: Player)
	hiddenPlayers[player] = nil
	if rinaEscortPlayer == player then
		rinaEscortPlayer = nil
	end
	for _, agent in pairs(agents) do
		if agent.targetPlayer == player then
			agent.targetPlayer = nil
			setAgentState(agent, "Patrol")
		end
	end
end)

-- ============================================================================
-- BOOT & MAIN SINGLE SHARED LOOP
-- ============================================================================
registerAllEntities()
R6Animator.start()
refreshDayEntities(1)

local aiAccum = 0
local tensionAccum = 0
local AI_TICK = 0.10 -- 10 Hz server AI brain
local TENSION_TICK = 0.35

RunService.Heartbeat:Connect(function(dt: number)
	aiAccum += dt
	tensionAccum += dt

	if aiAccum >= AI_TICK then
		local stepDt = aiAccum
		aiAccum = 0
		pathBudgetThisTick = 0
		local now = os.clock()

		for _, agent in pairs(agents) do
			if not agent.active or not agent.model.Parent then
				continue
			end
			if agent.spec and agent.spec.Hostile then
				stepHostileAgent(agent, stepDt, now)
			elseif agent.name == "NPC_KakekGenji" or agent.name == "NPC_TurisRina" then
				stepFriendlyNPC(agent, stepDt)
			end
		end
	end

	if tensionAccum >= TENSION_TICK then
		tensionAccum = 0
		broadcastProximityTension()
	end
end)

print("[EntityManager] Place 2 Classic R6 EntityManager + R6Animator online (6 entities registered, Day 1 active).")
