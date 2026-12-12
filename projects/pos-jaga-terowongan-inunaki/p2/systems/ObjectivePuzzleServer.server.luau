--!strict
-- ServerScriptService/InunakiServer/ObjectivePuzzleServer.server.luau
-- Complete Server-Authoritative Gameplay Engine for "Pos Jaga: Terowongan Inunaki" Place 2:
--   • Remotes creation (8 production remotes + Studio-only AdminAction)
--   • ServerStorage.InunakiBindables.GameSignal bus (coordinated with EntityManager)
--   • All 28 Chained Objectives (OBJ-01..OBJ-28) across Days 1–7 & 7 Checkpoints (CP-1..CP-7)
--   • All 13 Core Puzzles with 100% server validation + auxiliary objective interactables
--   • Free [H] 3D Golden Compass corridor waypoint resolver (10s duration, 12s cooldown)
--   • Solo (Kakek Genji auto-revive H4–H6) vs Co-Op (Downed 35s bleedout, 3s [F] revive)
--   • Hiding spots & noise propagation to EntityManager
--   • 4 Cutscenes (CS-01..CS-04) & 4 Endings (Normal, True, Bad, Secret) + DataStore + Teleport

local BadgeService = game:GetService("BadgeService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local IS_STUDIO = RunService:IsStudio()

local SharedFolder = ReplicatedStorage:WaitForChild("InunakiShared")
local ServerFolder = ServerScriptService:WaitForChild("InunakiServer")

local GameData = require(SharedFolder:WaitForChild("GameData"))
local SessionDataStore = require(ServerFolder:WaitForChild("SessionDataStore"))
local PrivatePlayTeleport = require(ServerFolder:WaitForChild("PrivatePlayTeleport"))

-- ============================================================================
-- 1. ENSURE REMOTES & BINDABLES (ZERO RACE CONDITIONS)
-- ============================================================================
local function ensureFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function ensureRemoteEvent(parent: Instance, name: string): RemoteEvent
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = parent
	return remote
end

local function ensureRemoteFunction(parent: Instance, name: string): RemoteFunction
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("RemoteFunction") then
		return existing
	end
	local remote = Instance.new("RemoteFunction")
	remote.Name = name
	remote.Parent = parent
	return remote
end

local function ensureBindableEvent(parent: Instance, name: string): BindableEvent
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("BindableEvent") then
		return existing
	end
	local bindable = Instance.new("BindableEvent")
	bindable.Name = name
	bindable.Parent = parent
	return bindable
end

local function ensureBindableFunction(parent: Instance, name: string): BindableFunction
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("BindableFunction") then
		return existing
	end
	local bindable = Instance.new("BindableFunction")
	bindable.Name = name
	bindable.Parent = parent
	return bindable
end

local RemotesFolder = ensureFolder(SharedFolder, "Remotes")
local StateSyncRemote = ensureRemoteEvent(RemotesFolder, "StateSync")
local ObjectiveHintRemote = ensureRemoteEvent(RemotesFolder, "ObjectiveHintRequest")
local PuzzleActionRemote = ensureRemoteEvent(RemotesFolder, "PuzzleAction")
local SubtitleRemote = ensureRemoteEvent(RemotesFolder, "SubtitleEvent")
local CutsceneRemote = ensureRemoteEvent(RemotesFolder, "CutsceneEvent")
local EndingRemote = ensureRemoteEvent(RemotesFolder, "EndingEvent")
local PlayerActionRemote = ensureRemoteEvent(RemotesFolder, "PlayerAction")
local GetInitialStateRemote = ensureRemoteFunction(RemotesFolder, "GetInitialState")

if IS_STUDIO then
	local adminRemote = ensureRemoteEvent(RemotesFolder, "AdminAction")
	CollectionService:AddTag(adminRemote, "StudioOnly")
else
	local staleAdmin = RemotesFolder:FindFirstChild("AdminAction")
	if staleAdmin then
		staleAdmin:Destroy()
	end
end

local BindablesFolder = ensureFolder(ServerStorage, "InunakiBindables")
local GameSignal = ensureBindableEvent(BindablesFolder, "GameSignal")

local AdminBridge: BindableFunction? = nil
if IS_STUDIO then
	local bridge = ensureBindableFunction(BindablesFolder, "AdminBridge")
	CollectionService:AddTag(bridge, "StudioOnly")
	AdminBridge = bridge
else
	local staleBridge = BindablesFolder:FindFirstChild("AdminBridge")
	if staleBridge then
		staleBridge:Destroy()
	end
end

-- ============================================================================
-- 2. AUTHORITATIVE SESSION & PLAYER STATE
-- ============================================================================
type PlayerRuntimeState = {
	userId: number,
	name: string,
	composure: number,
	isDowned: boolean,
	bleedoutRemaining: number,
	revivedBy: number?,
	reviveStartedAt: number?,
	reviveProgress: number,
	isHidden: boolean,
	isHideTransitioning: boolean,
	activeHideSpot: Instance?,
	hidingSpotName: string?,
	preHideCFrame: CFrame?,
	equippedSlot: number,
	flashlightOn: boolean,
	isSprinting: boolean,
	isCrouching: boolean,
	compassCooldownUntil: number,
	currentRoom: string,
	rateLimits: { [string]: number },
}

local PartyState = {
	day = 1,
	checkpoint = "CP-1",
	objectiveId = "OBJ-01",
	objectiveProgress = 0,
	objectiveSteps = {} :: { [string]: boolean },
	items = {} :: { [string]: boolean },
	lore = {} :: { [string]: boolean },
	solvedPuzzles = {} :: { [string]: boolean },
	unlockedDoors = {} :: { [string]: boolean },
	rinaRescued = false,
	rinaEscortingBy = nil :: number?,
	genjiInvited = false,
	bellRung = false,
	r13Breached = false,
	r13Sealed = false,
	pedestalsPlaced = 0,
	activatedPedestals = {} :: { [string]: boolean },
	bossPhase = 1,
	bossSealed = false,
	entitiesEnabled = true,
	soloReviveUsed = false,
	endingTriggered = nil :: string?,
	activeCutscene = nil :: string?,
	startedFromDay1 = true,
	runStartClock = os.clock(),
	sessionInitialized = false,
	cs01Played = false,
}

local PlayerStates: { [number]: PlayerRuntimeState } = {}
local InteractableRegistry: { [string]: Instance } = {}
local RoomAnchorRegistry: { [string]: Vector3 } = {}
local ConnectedPrompts: { [ProximityPrompt]: boolean } = {}
local EndingDecisionInProgress = false
local CutsceneToken = 0
local ActiveCutsceneOnDone: (() -> ())? = nil
local LastSOSTrapHitClock: { [number]: number } = {}

-- ============================================================================
-- 3. UTILITY HELPERS
-- ============================================================================
local function fireSignal(payload: { [string]: any })
	GameSignal:Fire(payload)
end

local function getActivePlayerCount(): number
	return #Players:GetPlayers()
end

local function isSoloMode(): boolean
	return getActivePlayerCount() <= 1
end

local function countOfuda(): number
	local n = 0
	if PartyState.items["Item_Ofuda_1"] then n += 1 end
	if PartyState.items["Item_Ofuda_2"] then n += 1 end
	if PartyState.items["Item_Ofuda_3"] then n += 1 end
	return n
end

local function countLore(): number
	local n = 0
	for _, flag in PartyState.lore do
		if flag then
			n += 1
		end
	end
	return n
end

local function checkRateLimit(player: Player, key: string, minInterval: number?): boolean
	local st = PlayerStates[player.UserId]
	if not st then
		return false
	end
	local now = os.clock()
	local interval = minInterval or GameData.CONSTANTS.RATE_LIMIT_SEC
	local last = st.rateLimits[key] or 0
	if (now - last) < interval then
		return false
	end
	st.rateLimits[key] = now
	return true
end

local function getCharacterRoot(player: Player): BasePart?
	local char = player.Character
	if not char then
		return nil
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		return hrp
	end
	return nil
end

local function getCharacterHumanoid(player: Player): Humanoid?
	local char = player.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum
end

local function getInstanceWorldPosition(inst: Instance?): Vector3?
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst.Position
	elseif inst:IsA("Model") then
		return inst:GetPivot().Position
	elseif inst:IsA("Attachment") then
		return inst.WorldPosition
	end
	local part = inst:FindFirstChildWhichIsA("BasePart", true)
	if part then
		return part.Position
	end
	return nil
end

local function getRoomPosition(roomId: string): Vector3
	local cached = RoomAnchorRegistry[roomId]
	if cached then
		return cached
	end

	local complex = Workspace:FindFirstChild("InunakiComplex")
	local roomsFolder = if complex then complex:FindFirstChild("Rooms") else nil
	local roomObj = if roomsFolder then roomsFolder:FindFirstChild(roomId) else nil
	if roomObj then
		local anchor = roomObj:FindFirstChild("RoomAnchor", true)
		local pos = getInstanceWorldPosition(anchor) or getInstanceWorldPosition(roomObj)
		if pos then
			RoomAnchorRegistry[roomId] = pos
			return pos
		end
	end

	local roomDef = GameData.ROOMS[roomId]
	if roomDef then
		return roomDef.fallbackPos
	end
	return Vector3.new(0, 4, 0)
end

local function findNearestRoomId(position: Vector3): string
	local bestRoom = "R01"
	local bestDistSq = math.huge
	for roomId in GameData.ROOMS do
		local rPos = getRoomPosition(roomId)
		local delta = position - rPos
		local distSq = delta.X * delta.X + delta.Z * delta.Z
		if distSq < bestDistSq then
			bestDistSq = distSq
			bestRoom = roomId
		end
	end
	return bestRoom
end

local function isPlayerWithinDistance(player: Player, targetInst: Instance?, maxDist: number?): boolean
	local hrp = getCharacterRoot(player)
	if not hrp then
		return false
	end
	local targetPos = getInstanceWorldPosition(targetInst)
	if not targetPos then
		return true
	end
	local limit = maxDist or GameData.CONSTANTS.MAX_INTERACT_DISTANCE
	return (hrp.Position - targetPos).Magnitude <= limit
end

-- ============================================================================
-- 4. BROADCASTING & SERIALIZATION (CLIENT UI CONTRACT)
-- ============================================================================
local function buildPartyPlayersSnapshot(): { { [string]: any } }
	local list: { { [string]: any } } = {}
	for _, player in Players:GetPlayers() do
		local st = PlayerStates[player.UserId]
		local hum = getCharacterHumanoid(player)
		table.insert(list, {
			userId = player.UserId,
			name = player.Name,
			displayName = player.DisplayName,
			health = if hum then math.floor(hum.Health) else 100,
			maxHealth = if hum then math.floor(hum.MaxHealth) else 100,
			composure = if st then math.floor(st.composure) else 100,
			isDowned = if st then st.isDowned else false,
			bleedoutRemaining = if st then math.ceil(st.bleedoutRemaining) else 0,
			reviveProgress = if st then st.reviveProgress else 0,
			isHidden = if st then st.isHidden else false,
			flashlightOn = if st then st.flashlightOn else false,
			currentRoom = if st then st.currentRoom else "R01",
		})
	end
	return list
end

local function getActiveTargetForCurrentObjective(): (string, string, string)
	local obj = GameData.getObjective(PartyState.objectiveId)
	if not obj then
		return "R01", "Radio_ShiftDesk", "Ikuti instruksi Pos Jaga."
	end

	-- Multi-step objectives that move between two interactables/rooms (order-independent)
	if obj.id == "OBJ-03" then
		if not PartyState.objectiveSteps["CCTV_PanelR05"] then
			return "R05", "CCTV_PanelR05", obj.hintText
		else
			return "R06", "Panel_B1_R06", "Periksa Panel Listrik B1 di dinding utara Koridor Barat R06 untuk mencatat anomali."
		end
	end

	if obj.id == "OBJ-07" then
		if not PartyState.objectiveSteps["Debris_R06"] then
			for _, rName in { "Rubble_1", "Rubble_2", "Rubble_3" } do
				if not PartyState.objectiveSteps[rName] and InteractableRegistry[rName] then
					return "R06", rName, "Singkirkan 3 tumpukan batu longsor di Koridor Barat R06."
				end
			end
			return "R06", "Debris_R06", obj.hintText
		else
			for _, vName in { "Valve_1", "Valve_2" } do
				if not PartyState.objectiveSteps[vName] and InteractableRegistry[vName] then
					return "R08", vName, "Putar 2 katup tekanan pompa drainase di Ruang Pompa R08."
				end
			end
			return "R08", "Valves_R08", obj.hintText
		end
	end

	if obj.id == "OBJ-10" then
		if PartyState.objectiveSteps["Clue_Substation213"] and not PartyState.objectiveSteps["Clue_Photo1988"] and InteractableRegistry["Clue_Photo1988"] then
			return "R11", "Clue_Photo1988", "Periksa Foto Pekerja Hilang 1988 di meja arsip R11."
		elseif not PartyState.objectiveSteps["Clue_Substation213"] and InteractableRegistry["Clue_Substation213"] then
			return "R11", "Clue_Substation213", obj.hintText
		end
	end

	if obj.maxProgress >= 2 and obj.secondaryInteractId then
		if obj.id == "OBJ-24" then
			if PartyState.rinaEscortingBy then
				return "R02", "NPC_KakekGenji", "Antar Turis Rina ke Kakek Genji di Pos Pom Bensin R02!"
			elseif PartyState.rinaRescued then
				return "R03", "Bed_AdvanceDay", "Rina selamat! Tidur di ranjang Mess R03 untuk lanjut ke Hari 7."
			else
				return "R12", "NPC_TurisRina", obj.hintText
			end
		elseif PartyState.objectiveProgress >= 1 then
			local secRoom = obj.secondaryRoom or obj.targetRoom
			return secRoom, obj.secondaryInteractId, obj.hintText
		end
	end

	if obj.id == "OBJ-26" and PartyState.r13Sealed then
		return "R02", "NPC_KakekGenji", "Gerbang R13 sudah disegel! Lari ke Gerbang R02 untuk Normal Ending."
	end

	if obj.id == "OBJ-28" and PartyState.unlockedDoors["Gate_CliffR20"] then
		if PartyState.rinaRescued and not PartyState.genjiInvited then
			return "R20", "Truck_EvacR20", "Gerbang R20 terbuka! Ajak Kakek Genji & naik Truk Evakuasi untuk Secret Ending."
		end
		return "R20", "Truck_EvacR20", "Gerbang R20 terbuka! Naik Truk Evakuasi untuk memicu Ending CS-04."
	end

	return obj.targetRoom, obj.targetInteractId, obj.hintText
end

local function resolveLiveInteractTarget(interactId: string?): Instance?
	if not interactId or interactId == "" then
		return nil
	end
	local complex = Workspace:FindFirstChild("InunakiComplex")
	local entities = if complex then complex:FindFirstChild("Entities") else nil
	if entities then
		local liveEnt = entities:FindFirstChild(interactId)
		if liveEnt then
			return liveEnt
		end
	end
	local reg = InteractableRegistry[interactId]
	if reg and reg.Parent ~= nil then
		return reg
	end
	return nil
end

local function buildStateSnapshot(): { [string]: any }
	local dayInfo = GameData.getDayInfo(PartyState.day)
	local obj = GameData.getObjective(PartyState.objectiveId)
	local activeRoom, activeInteractId, activeHint = getActiveTargetForCurrentObjective()
	local targetInst = resolveLiveInteractTarget(activeInteractId)
	local activeTargetPos = getInstanceWorldPosition(targetInst) or getRoomPosition(activeRoom)

	local activeStepLabel: string? = nil
	if obj and obj.stepLabels then
		local stepIdx = math.clamp(PartyState.objectiveProgress + 1, 1, #obj.stepLabels)
		activeStepLabel = obj.stepLabels[stepIdx]
	end

	local itemList: { string } = {}
	for itemId, owned in PartyState.items do
		if owned then
			table.insert(itemList, itemId)
		end
	end
	table.sort(itemList)

	local loreList: { string } = {}
	for loreId, owned in PartyState.lore do
		if owned then
			table.insert(loreList, loreId)
		end
	end
	table.sort(loreList)

	return {
		day = PartyState.day,
		dayTitle = dayInfo.title,
		clock = dayInfo.shiftClock,
		shiftClock = dayInfo.shiftClock,
		bgmVolume = dayInfo.bgmVolume,
		fearLevel = dayInfo.fearLevel,
		cp = PartyState.day,
		checkpoint = PartyState.day,
		checkpointId = PartyState.checkpoint,
		objectiveId = PartyState.objectiveId,
		objectiveIndex = if obj then obj.index else 1,
		objectiveTitle = if obj then obj.title else "",
		objectiveInstruction = activeStepLabel or (if obj then obj.shortInstruction else ""),
		objectiveProgress = PartyState.objectiveProgress,
		objectiveMax = if obj then obj.maxProgress else 1,
		objectiveMaxProgress = if obj then obj.maxProgress else 1,
		steps = if obj and obj.stepLabels then obj.stepLabels else nil,
		objectiveHint = activeHint,
		targetRoom = activeRoom,
		targetInteractId = activeInteractId,
		targetPosition = activeTargetPos,
		items = itemList,
		inventory = table.clone(PartyState.items),
		itemsMap = table.clone(PartyState.items),
		ofudaCount = countOfuda(),
		lore = loreList,
		loreCount = #loreList,
		solvedPuzzles = table.clone(PartyState.solvedPuzzles),
		rinaRescued = PartyState.rinaRescued,
		rinaEscorting = PartyState.rinaEscortingBy ~= nil,
		genjiInvited = PartyState.genjiInvited,
		r13Breached = PartyState.r13Breached,
		r13Sealed = PartyState.r13Sealed,
		pedestalsPlaced = PartyState.pedestalsPlaced,
		bossPhase = PartyState.bossPhase,
		bossSealed = PartyState.bossSealed,
		entitiesEnabled = PartyState.entitiesEnabled,
		soloMode = isSoloMode(),
		soloReviveUsed = PartyState.soloReviveUsed,
		activeCutscene = PartyState.activeCutscene,
		endingTriggered = PartyState.endingTriggered,
		players = buildPartyPlayersSnapshot(),
		isStudio = IS_STUDIO,
	}
end

local function broadcastState()
	local snapshot = buildStateSnapshot()
	StateSyncRemote:FireAllClients(snapshot)
end

local function sendSubtitle(
	speaker: string,
	text: string,
	duration: number?,
	voiceKey: string?,
	sfxKey: string?,
	targetPlayer: Player?,
	priority: string?
)
	local payload = {
		speaker = speaker,
		text = text,
		duration = duration or 5.0,
		voiceKey = voiceKey,
		sfxKey = sfxKey,
		priority = priority or "normal",
	}
	if targetPlayer then
		SubtitleRemote:FireClient(targetPlayer, payload)
	else
		SubtitleRemote:FireAllClients(payload)
	end
end

local function playVoiceSubtitle(voiceKey: string, targetPlayer: Player?)
	local def = GameData.VOICES[voiceKey]
	if def then
		sendSubtitle(def.speaker, def.text, def.duration, def.voiceKey, nil, targetPlayer, "normal")
	end
end

local function notifyPlayer(player: Player?, text: string, kind: string?, sfxKey: string?)
	local payload = {
		action = "Notification",
		text = text,
		kind = kind or "info",
		sfxKey = sfxKey,
	}
	if player then
		PlayerActionRemote:FireClient(player, payload)
	else
		PlayerActionRemote:FireAllClients(payload)
	end
end

-- ============================================================================
-- 5. CUTSCENE CONTROLLER (CS-01..CS-04)
-- ============================================================================
local BRANCH_LETTER_TO_ENDING: { [string]: string } = {
	A = "Normal",
	B = "True",
	C = "Bad",
	D = "Secret",
}

local ENDING_TO_BRANCH_LETTER: { [string]: string } = {
	Normal = "A",
	normal = "A",
	A = "A",
	True = "B",
	["true"] = "B",
	B = "B",
	Bad = "C",
	bad = "C",
	C = "C",
	Secret = "D",
	secret = "D",
	D = "D",
}

local CS04_BRANCH_DURATIONS: { [string]: number } = {
	Normal = 18.5,
	True = 21.5,
	Bad = 18.0,
	Secret = 21.5,
}

local function setPlayersInCutscene(inCutscene: boolean)
	for _, p in Players:GetPlayers() do
		p:SetAttribute("Inunaki_InCutscene", inCutscene)
	end
end

local function finishActiveCutscene(expectedToken: number?)
	if expectedToken ~= nil and CutsceneToken ~= expectedToken then
		return
	end
	if PartyState.activeCutscene == nil and ActiveCutsceneOnDone == nil then
		return
	end

	local callback = ActiveCutsceneOnDone
	ActiveCutsceneOnDone = nil
	PartyState.activeCutscene = nil
	setPlayersInCutscene(false)
	fireSignal({ type = "CutsceneState", active = false })
	broadcastState()

	if callback then
		task.spawn(callback)
	end
end

local function playCutscene(cutsceneId: string, variant: string?, endingId: string?, onDone: (() -> ())?)
	local def = GameData.CUTSCENES[cutsceneId]
	if not def then
		if onDone then
			onDone()
		end
		return
	end

	-- Resolve canonical ending name ("Normal"|"True"|"Bad"|"Secret") AND branch letter ("A"|"B"|"C"|"D")
	local resolvedEndingName: string? = endingId
	if not resolvedEndingName and variant then
		resolvedEndingName = BRANCH_LETTER_TO_ENDING[variant] or variant
	end
	local branchLetter: string? = nil
	if resolvedEndingName and ENDING_TO_BRANCH_LETTER[resolvedEndingName] then
		branchLetter = ENDING_TO_BRANCH_LETTER[resolvedEndingName]
	elseif variant and ENDING_TO_BRANCH_LETTER[variant] then
		branchLetter = ENDING_TO_BRANCH_LETTER[variant]
	end
	if branchLetter and not resolvedEndingName then
		resolvedEndingName = BRANCH_LETTER_TO_ENDING[branchLetter]
	end

	CutsceneToken += 1
	local myToken = CutsceneToken
	ActiveCutsceneOnDone = onDone
	PartyState.activeCutscene = cutsceneId
	setPlayersInCutscene(true)
	fireSignal({ type = "CutsceneState", active = true, cutsceneId = cutsceneId })
	broadcastState()

	local subtitles = def.subtitles
	if branchLetter and def.variants and def.variants[branchLetter] then
		subtitles = def.variants[branchLetter].subtitles
	end

	local waitDuration = def.durationSec + 0.8
	if cutsceneId == "CS-04" and resolvedEndingName and CS04_BRANCH_DURATIONS[resolvedEndingName] then
		waitDuration = CS04_BRANCH_DURATIONS[resolvedEndingName]
	end

	-- Send canonical ending name in `variant`, `endingId`, `endingType` AND letter in `branch`
	-- so CutsceneAudioController selects the exact CS-04 branch (Normal/True/Bad/Secret)!
	CutsceneRemote:FireAllClients({
		action = "Play",
		cutsceneId = cutsceneId,
		title = def.title,
		variant = resolvedEndingName or variant,
		branch = branchLetter,
		endingId = resolvedEndingName or endingId,
		endingType = resolvedEndingName or endingId,
		duration = waitDuration,
		camStartName = def.camStartName,
		camEndName = def.camEndName,
		fallbackStartCF = def.fallbackStartCF,
		fallbackEndCF = def.fallbackEndCF,
		voiceKey = def.voiceKey,
		sfxKey = def.sfxKey,
		subtitles = subtitles,
	})

	task.delay(waitDuration, function()
		finishActiveCutscene(myToken)
	end)
end

-- ============================================================================
-- 6. ENDING EVALUATOR, BADGES, DATASTORE SAVE & TELEPORT
-- ============================================================================
local function awardBadgeSafe(player: Player, badgeKey: string)
	local badgeId = (GameData.BADGE_IDS :: { [string]: number })[badgeKey]
	if not badgeId or badgeId <= 0 or IS_STUDIO then
		return
	end
	task.spawn(function()
		local okHas, hasBadge = pcall(function()
			return BadgeService:UserHasBadgeAsync(player.UserId, badgeId)
		end)
		if okHas and not hasBadge then
			pcall(function()
				BadgeService:AwardBadge(player.UserId, badgeId)
			end)
		end
	end)
end

local function triggerEnding(endingId: string, skipCutscene: boolean?)
	if PartyState.endingTriggered ~= nil or EndingDecisionInProgress then
		return
	end
	local endingDef = GameData.ENDINGS[endingId]
	if not endingDef then
		warn(`[ObjectivePuzzleServer] Unknown endingId: {tostring(endingId)}`)
		return
	end

	EndingDecisionInProgress = true
	PartyState.endingTriggered = endingDef.id
	fireSignal({ type = "EndingTriggered", endingId = endingDef.id })

	local allPlayers = Players:GetPlayers()
	local elapsedSec = math.max(1, math.floor(os.clock() - PartyState.runStartClock))
	local yenTotals = SessionDataStore.recordEnding(allPlayers, endingDef, elapsedSec, PartyState.startedFromDay1)

	for _, player in allPlayers do
		awardBadgeSafe(player, endingDef.badgeKey)
	end

	local function dispatchEndingOverlay()
		EndingDecisionInProgress = false
		broadcastState()
		for _, player in Players:GetPlayers() do
			local profile = SessionDataStore.getProfile(player)
			EndingRemote:FireClient(player, {
				action = "ShowEnding",
				endingId = endingDef.id,
				endingType = endingDef.id,
				ending = endingDef.id,
				title = endingDef.title,
				subtitle = endingDef.subtitle,
				epilogue = endingDef.epilogue,
				yen = endingDef.yenReward,
				rewardYen = endingDef.yenReward,
				yenReward = endingDef.yenReward,
				totalYen = yenTotals[player.UserId] or profile.Yen,
				badge = endingDef.badgeName,
				badgeName = endingDef.badgeName,
				cosmeticReward = endingDef.cosmeticReward,
				plaqueId = endingDef.plaqueId,
				day = PartyState.day,
				daysCompleted = PartyState.day,
				ofudaCount = countOfuda(),
				elapsedSeconds = elapsedSec,
				stats = {
					elapsedSec = elapsedSec,
					day = PartyState.day,
					loreCount = countLore(),
					ofudaCount = countOfuda(),
					rinaRescued = PartyState.rinaRescued,
					genjiInvited = PartyState.genjiInvited,
					partySize = getActivePlayerCount(),
				},
				isStudio = IS_STUDIO,
			})
		end
	end

	if skipCutscene then
		dispatchEndingOverlay()
	else
		playCutscene("CS-04", endingDef.id, endingDef.id, dispatchEndingOverlay)
	end
end

-- ============================================================================
-- 7. DAY & OBJECTIVE PROGRESSION ENGINE (OBJ-01..OBJ-28)
-- ============================================================================
local function grantItemsAndLore(items: { string }?, loreIds: { string }?, triggerPlayer: Player?)
	if items then
		for _, itemId in items do
			if not PartyState.items[itemId] then
				PartyState.items[itemId] = true
				local itemDef = GameData.ITEMS[itemId]
				if itemDef then
					notifyPlayer(nil, `Diperoleh: {itemDef.name}`, "item", "sfx_lore_pickup")
				end
			end
		end
	end

	if loreIds then
		local firstLoreToDisplay: string? = nil
		for _, loreId in loreIds do
			if not PartyState.lore[loreId] then
				PartyState.lore[loreId] = true
				SessionDataStore.recordLoreForParty(loreId)
				if not firstLoreToDisplay then
					firstLoreToDisplay = loreId
				end
			end
		end
		if firstLoreToDisplay then
			local loreDef = GameData.LORE[firstLoreToDisplay]
			if loreDef then
				local payload = {
					action = "OpenLore",
					puzzleType = "Lore",
					interactId = firstLoreToDisplay,
					targetId = firstLoreToDisplay,
					loreId = loreDef.id,
					title = loreDef.title,
					date = loreDef.dateLabel,
					dateLabel = loreDef.dateLabel,
					body = loreDef.bodyText,
					bodyText = loreDef.bodyText,
					text = loreDef.bodyText,
					soundKey = "sfx_lore_pickup",
				}
				if triggerPlayer then
					PuzzleActionRemote:FireClient(triggerPlayer, payload)
				else
					PuzzleActionRemote:FireAllClients(payload)
				end
			end
		end
	end
end

local function grantPriorPrerequisitesForDay(day: number)
	-- Ensures jumping directly to Day 2..7 (via Lobby Checkpoint or Studio Admin) grants all prior key items!
	if day >= 3 then
		PartyState.lore["Lore_OldMap1988"] = true
	end
	if day >= 4 then
		PartyState.items["Key_ArchiveR11"] = true
		PartyState.solvedPuzzles["Safe_PumpRoom"] = true
		PartyState.lore["Lore_Blueprint1988"] = true
		PartyState.lore["Lore_Photo1988"] = true
	end
	if day >= 5 then
		PartyState.items["Card_SOSVerify"] = true
		PartyState.solvedPuzzles["Safe_Archive1988"] = true
		PartyState.solvedPuzzles["Phone_SOSBooth"] = true
		PartyState.lore["Lore_ShrineMapR14"] = true
	end
	if day >= 6 then
		PartyState.items["Key_BunkerR16"] = true
		PartyState.items["Item_Ofuda_1"] = true
		PartyState.items["Item_Ofuda_2"] = true
		PartyState.items["Item_Ofuda_3"] = true
		PartyState.solvedPuzzles["Levers_RailSignal"] = true
		PartyState.solvedPuzzles["Box_ShrineOffering"] = true
		PartyState.solvedPuzzles["Tray_MedicalCassette"] = true
		PartyState.solvedPuzzles["Trunk_OldSedan"] = true
		PartyState.lore["Lore_DoctorCassette1988"] = true
		PartyState.unlockedDoors["SectorD_Gate"] = true
	end
	if day >= 7 then
		PartyState.r13Breached = true
		PartyState.items["Key_CliffGateR20"] = true
		PartyState.lore["Lore_Doc1988"] = true
		PartyState.solvedPuzzles["Box_HeadmanAltar"] = true
	end
end

local function setDoorOpenByName(doorName: string, open: boolean)
	local complex = Workspace:FindFirstChild("InunakiComplex")
	if not complex then
		return
	end
	for _, desc in complex:GetDescendants() do
		if desc.Name == doorName then
			if desc:IsA("BasePart") then
				desc.CanCollide = not open
				desc.Transparency = if open then 0.85 else 0
			elseif desc:IsA("Model") then
				desc:SetAttribute("IsOpen", open)
				desc:SetAttribute("Locked", not open)
				for _, part in desc:GetDescendants() do
					if part:IsA("BasePart") then
						part.CanCollide = not open
						part.Transparency = if open then 0.85 else 0
					elseif part:IsA("ProximityPrompt") and (doorName == "Door_R11" or doorName == "Door_R15" or doorName == "Door_R16") then
						part.Enabled = not open
					end
				end
			end
		end
	end
end

local function setR13WallBreached(breached: boolean)
	PartyState.r13Breached = breached
	setDoorOpenByName("SealWall_Breakable", breached)
	local complex = Workspace:FindFirstChild("InunakiComplex")
	local roomsFolder = if complex then complex:FindFirstChild("Rooms") else nil
	local r13 = if roomsFolder then roomsFolder:FindFirstChild("R13") else nil
	if r13 then
		for _, desc in r13:GetDescendants() do
			if desc.Name == "SealWall_Breakable" and desc:IsA("Model") then
				desc:SetAttribute("Breached", breached)
			elseif desc:IsA("BasePart") and (string.find(desc.Name, "SealWall") or string.find(desc.Name, "BreachBarrier")) then
				desc.CanCollide = not breached
				desc.Transparency = if breached then 0.85 else 0
			end
		end
	end
end

local R02BarrierOriginalCFrames: { [BasePart]: CFrame } = {}
local function setR02BarrierLowered(lowered: boolean)
	local complex = Workspace:FindFirstChild("InunakiComplex")
	local rooms = if complex then complex:FindFirstChild("Rooms") else nil
	local r02 = if rooms then rooms:FindFirstChild("R02") else nil
	local props = if r02 then r02:FindFirstChild("Props") else nil
	if not props then
		return
	end
	local pivotPos = Vector3.new(-155, 4.1, 60)
	local pivot = CFrame.new(pivotPos)
	for _, d in props:GetDescendants() do
		if d:IsA("BasePart") and string.sub(d.Name, 1, 11) == "BarrierArm_" then
			if not R02BarrierOriginalCFrames[d] then
				R02BarrierOriginalCFrames[d] = d.CFrame
			end
			local origCF = R02BarrierOriginalCFrames[d]
			local targetCF = if lowered
				then pivot * CFrame.Angles(0, 0, math.rad(25)) * pivot:Inverse() * origCF
				else origCF
			TweenService:Create(d, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = targetCF }):Play()
		end
	end
end

local function setPedestalLitState(pedestalName: string?, lit: boolean)
	local complex = Workspace:FindFirstChild("InunakiComplex")
	local inter = if complex then complex:FindFirstChild("Interactables") else nil
	local peds = if inter then inter:FindFirstChild("Pedestals_WellR19") else nil
	if not peds then
		return
	end
	for _, child in peds:GetChildren() do
		if child:IsA("BasePart") and string.sub(child.Name, 1, 9) == "Pedestal_" then
			if pedestalName == nil or child.Name == pedestalName then
				if lit then
					child.Color = Color3.fromRGB(255, 212, 92)
					child.Material = Enum.Material.Neon
					local light = child:FindFirstChild("SealGoldLight")
					if not light then
						local pl = Instance.new("PointLight")
						pl.Name = "SealGoldLight"
						pl.Color = Color3.fromRGB(255, 214, 110)
						pl.Brightness = 3.5
						pl.Range = 20
						pl.Parent = child
					end
				else
					child.Color = Color3.fromRGB(82, 74, 72)
					child.Material = Enum.Material.Slate
					local light = child:FindFirstChild("SealGoldLight")
					if light then
						light:Destroy()
					end
				end
				local pr = child:FindFirstChildWhichIsA("ProximityPrompt")
				if pr then
					pr.Enabled = not lit
				end
			end
		end
	end
end

local function applyWorldDoorsForState()
	local r11Open = PartyState.day >= 4 or PartyState.unlockedDoors["Door_R11"] == true or PartyState.solvedPuzzles["Safe_PumpRoom"] == true
	local r15Open = PartyState.day >= 5 or PartyState.unlockedDoors["Door_R15"] == true or PartyState.unlockedDoors["SectorD_Gate"] == true or PartyState.solvedPuzzles["Levers_RailSignal"] == true
	local r16Open = PartyState.day >= 6 or PartyState.unlockedDoors["Door_R16"] == true
	local r20Open = PartyState.unlockedDoors["Gate_CliffR20"] == true
	setDoorOpenByName("Door_R11", r11Open)
	setDoorOpenByName("Door_R15", r15Open)
	setDoorOpenByName("Door_R16", r16Open)
	setDoorOpenByName("CliffGate_R20", r20Open)
	setDoorOpenByName("SealGate_NormalEnding", not PartyState.r13Sealed)
	setR13WallBreached(PartyState.day >= 6 or PartyState.r13Breached)
end

local function restoreAllPlayersForCheckpoint(targetDay: number, teleportPlayers: boolean)
	local spawnCF = SessionDataStore.resolveCheckpointCFrame(targetDay)
	local idx = 0
	for _, player in Players:GetPlayers() do
		local st = PlayerStates[player.UserId]
		if st then
			if st.activeHideSpot then
				local spot = st.activeHideSpot
				local pr = spot:FindFirstChild("HidePrompt", true)
				if pr and pr:IsA("ProximityPrompt") then
					pr.Enabled = true
				end
				local pivot = spot:FindFirstChild("DoorPivot")
				local closedCF = spot:GetAttribute("ClosedDoorCFrame")
				if pivot and pivot:IsA("BasePart") and typeof(closedCF) == "CFrame" then
					pivot.CFrame = closedCF
				end
				local dL, dR = spot:FindFirstChild("FusumaDoorL"), spot:FindFirstChild("FusumaDoorR")
				local cL, cR = spot:GetAttribute("ClosedLeftCF"), spot:GetAttribute("ClosedRightCF")
				if dL and dL:IsA("BasePart") and typeof(cL) == "CFrame" then dL.CFrame = cL end
				if dR and dR:IsA("BasePart") and typeof(cR) == "CFrame" then dR.CFrame = cR end
				st.activeHideSpot = nil
			end
			st.isDowned = false
			st.bleedoutRemaining = 0
			st.revivedBy = nil
			st.reviveStartedAt = nil
			st.reviveProgress = 0
			st.isHidden = false
			st.isHideTransitioning = false
			st.hidingSpotName = nil
			st.composure = 100
			st.currentRoom = if targetDay == 1 then "R01" else "R03"
		end
		PlayerActionRemote:FireClient(player, { action = "HideSequence", phase = "Reset" })
		player:SetAttribute("IsHidden", false)
		player:SetAttribute("IsDowned", false)
		player:SetAttribute("Inunaki_IsHiding", false)
		player:SetAttribute("Inunaki_IsDowned", false)
		player:SetAttribute("Inunaki_DownedTimer", 0)
		player:SetAttribute("Inunaki_Composure", 100)
		player:SetAttribute("Inunaki_InCutscene", PartyState.activeCutscene ~= nil)
		fireSignal({ type = "PlayerHidden", player = player, hidden = false })

		local hum = getCharacterHumanoid(player)
		if hum then
			hum.Health = hum.MaxHealth
			hum.WalkSpeed = GameData.CONSTANTS.DEFAULT_WALKSPEED
			hum.JumpPower = 50
		end
		local hrp = getCharacterRoot(player)
		if hrp then
			local oldRevive = hrp:FindFirstChild("RevivePrompt")
			if oldRevive then
				oldRevive:Destroy()
			end
		end
		if teleportPlayers then
			SessionDataStore.teleportPlayerToCFrame(player, spawnCF, idx)
			idx += 1
		end
	end
end

local function setObjective(objectiveId: string, progress: number?)
	local obj = GameData.getObjective(objectiveId)
	if not obj then
		return
	end
	local previousDay = PartyState.day
	PartyState.objectiveId = obj.id
	PartyState.objectiveProgress = math.clamp(progress or 0, 0, obj.maxProgress)
	PartyState.objectiveSteps = {}

	if obj.day ~= previousDay then
		PartyState.day = obj.day
		PartyState.checkpoint = GameData.getCheckpointIdForDay(obj.day)
		fireSignal({ type = "DayChanged", day = PartyState.day })
	end

	if obj.day >= 6 then
		setR13WallBreached(true)
	end

	fireSignal({
		type = "ObjectiveChanged",
		objectiveId = PartyState.objectiveId,
		day = PartyState.day,
	})
	broadcastState()
end

local function advanceToDay(newDay: number, saveCheckpoint: boolean, teleportPlayers: boolean)
	local clamped = math.clamp(math.floor(newDay), 1, 7)
	PartyState.day = clamped
	PartyState.checkpoint = GameData.getCheckpointIdForDay(clamped)
	PartyState.objectiveProgress = 0
	PartyState.objectiveSteps = {}
	PartyState.objectiveId = GameData.getFirstObjectiveForDay(clamped)
	PartyState.rinaEscortingBy = nil

	grantPriorPrerequisitesForDay(clamped)
	if clamped >= 6 then
		PartyState.r13Breached = true
	else
		PartyState.r13Breached = false
	end
	applyWorldDoorsForState()

	if saveCheckpoint then
		SessionDataStore.recordCheckpoint(clamped)
		notifyPlayer(nil, `Checkpoint {PartyState.checkpoint} tersimpan otomatis!`, "checkpoint", "sfx_hint_ping")
	end

	restoreAllPlayersForCheckpoint(clamped, teleportPlayers)

	local dayInfo = GameData.getDayInfo(clamped)
	sendSubtitle("SHIFT BARU", `{dayInfo.title} — {dayInfo.subtitle}`, 5.5, nil, "sfx_walkie_static", nil, "normal")

	fireSignal({ type = "DayChanged", day = clamped })
	fireSignal({ type = "ObjectiveChanged", objectiveId = PartyState.objectiveId, day = clamped })
	broadcastState()
end

local function completeCurrentObjective(triggerPlayer: Player?, customNextObjId: string?)
	local obj = GameData.getObjective(PartyState.objectiveId)
	if not obj then
		return
	end

	grantItemsAndLore(obj.grantsItems, obj.grantsLore, triggerPlayer)

	-- Avoid double voice playback when the objective triggers a cutscene that already plays the same voice (CS-02/CS-03)
	if obj.voiceOnComplete and not obj.cutsceneOnComplete then
		playVoiceSubtitle(obj.voiceOnComplete, nil)
	end

	local function proceed()
		if obj.advancesDayTo then
			advanceToDay(obj.advancesDayTo, true, true)
		else
			local nextId = customNextObjId or obj.nextObjectiveId
			if nextId then
				setObjective(nextId, 0)
				local nextObj = GameData.OBJECTIVES[nextId]
				if nextObj then
					notifyPlayer(nil, `Objektif selesai! Lanjut: {nextObj.title}`, "objective", "sfx_hint_ping")
				end
			end
		end
	end

	if obj.cutsceneOnComplete then
		playCutscene(obj.cutsceneOnComplete, nil, nil, proceed)
	else
		proceed()
	end
end

-- ============================================================================
-- 8. DAMAGE, SOLO AUTO-REVIVE & CO-OP DOWNED / 3s [F] REVIVE
-- ============================================================================
local function animateHideSpotDoor(spot: Instance?, open: boolean, dur: number)
	if not spot then
		return
	end
	local kind = tostring(spot:GetAttribute("Kind") or "")
	if kind == "Locker" or kind == "Kiosk" then
		local pivot = spot:FindFirstChild("DoorPivot")
		if pivot and pivot:IsA("BasePart") then
			local target = if open then spot:GetAttribute("OpenDoorCFrame") else spot:GetAttribute("ClosedDoorCFrame")
			if typeof(target) == "CFrame" then
				TweenService:Create(pivot, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = target }):Play()
			end
		end
	elseif kind == "Closet" then
		local doorL = spot:FindFirstChild("FusumaDoorL")
		local doorR = spot:FindFirstChild("FusumaDoorR")
		local tL = if open then spot:GetAttribute("OpenLeftCF") else spot:GetAttribute("ClosedLeftCF")
		local tR = if open then spot:GetAttribute("OpenRightCF") else spot:GetAttribute("ClosedRightCF")
		if doorL and doorL:IsA("BasePart") and typeof(tL) == "CFrame" then
			TweenService:Create(doorL, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = tL }):Play()
		end
		if doorR and doorR:IsA("BasePart") and typeof(tR) == "CFrame" then
			TweenService:Create(doorR, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = tR }):Play()
		end
	end
end

local function setHideSpotPromptEnabled(spot: Instance?, enabled: boolean)
	if not spot then
		return
	end
	local pr = spot:FindFirstChild("HidePrompt", true)
	if pr and pr:IsA("ProximityPrompt") then
		pr.Enabled = enabled
	end
end

local function computeHideCFrames(spot: Instance?, fallbackCF: CFrame): (CFrame, CFrame, CFrame, CFrame, string)
	local kind = if spot then tostring(spot:GetAttribute("Kind") or "Cover") else "Cover"
	local anchor = if spot then spot:FindFirstChild("HideAnchor") else nil
	local anchorCF = if anchor and anchor:IsA("BasePart") then anchor.CFrame else fallbackCF
	-- Outward direction of HideAnchor (+Z local = front of locker/closet/kiosk facing room)
	local outDir = -anchorCF.LookVector
	local exitAttr = if spot then spot:GetAttribute("ExitPosition") else nil
	local exitPos = if typeof(exitAttr) == "Vector3" then exitAttr else (anchorCF.Position + outDir * 4.5)
	exitPos = Vector3.new(exitPos.X, math.max(3.0, exitPos.Y), exitPos.Z)

	local flatOut = Vector3.new(exitPos.X - anchorCF.Position.X, 0, exitPos.Z - anchorCF.Position.Z)
	if flatOut.Magnitude < 0.1 then
		flatOut = Vector3.new(outDir.X, 0, outDir.Z)
	end
	if flatOut.Magnitude < 0.1 then
		flatOut = Vector3.new(0, 0, 1)
	end
	flatOut = flatOut.Unit

	local frontPos = Vector3.new(anchorCF.Position.X, 3.0, anchorCF.Position.Z) + flatOut * 3.8
	local entryFrontCF = CFrame.lookAt(frontPos, Vector3.new(anchorCF.Position.X, 3.0, anchorCF.Position.Z))

	local insideY = 3.0
	if kind == "UnderBed" or kind == "Desk" then
		insideY = 1.95
	elseif kind ~= "Locker" and kind ~= "Closet" and kind ~= "Kiosk" then
		insideY = 2.35
	end
	local insidePos = Vector3.new(anchorCF.Position.X, insideY, anchorCF.Position.Z)
	local insideCF = CFrame.lookAt(insidePos, insidePos + flatOut)

	-- Eye-level peek CFrame inside locker/closet/kiosk looking out through vents/glass
	local peekPos = Vector3.new(anchorCF.Position.X, 5.45, anchorCF.Position.Z) + flatOut * 0.45
	local peekCF = CFrame.lookAt(peekPos, peekPos + flatOut * 12)
	local exitCF = CFrame.lookAt(exitPos, exitPos + flatOut)

	return entryFrontCF, insideCF, exitCF, peekCF, kind
end

local function exitHiding(player: Player, instant: boolean?)
	local st = PlayerStates[player.UserId]
	if not st then
		return
	end
	if not st.isHidden and not st.isHideTransitioning then
		return
	end
	if not instant and st.isHideTransitioning then
		return
	end

	local spot = st.activeHideSpot
	local hrp = getCharacterRoot(player)
	local hum = getCharacterHumanoid(player)

	if instant or not hrp or not spot then
		st.isHidden = false
		st.isHideTransitioning = false
		st.activeHideSpot = nil
		st.hidingSpotName = nil
		animateHideSpotDoor(spot, false, 0.15)
		setHideSpotPromptEnabled(spot, true)
		player:SetAttribute("IsHidden", false)
		player:SetAttribute("Inunaki_IsHiding", false)
		if hum then
			hum.WalkSpeed = if st.isDowned then GameData.CONSTANTS.DOWNED_WALKSPEED else GameData.CONSTANTS.DEFAULT_WALKSPEED
			hum.JumpPower = if st.isDowned then 0 else 50
		end
		if hrp then
			hrp.Anchored = false
			if st.preHideCFrame then
				hrp.CFrame = st.preHideCFrame
			end
		end
		st.preHideCFrame = nil
		PlayerActionRemote:FireClient(player, { action = "HideSequence", phase = "Reset" })
		fireSignal({ type = "PlayerHidden", player = player, hidden = false })
		broadcastState()
		return
	end

	st.isHideTransitioning = true
	local _, _, exitCF, _, kind = computeHideCFrames(spot, st.preHideCFrame or hrp.CFrame)
	local isEnclosed = (kind == "Locker" or kind == "Closet" or kind == "Kiosk")

	PlayerActionRemote:FireClient(player, {
		action = "HideSequence",
		phase = "Exit",
		kind = kind,
		duration = if isEnclosed then 0.72 else 0.48,
	})

	task.spawn(function()
		if isEnclosed then
			animateHideSpotDoor(spot, true, 0.24)
			task.wait(0.20)
		end

		if hrp.Parent then
			local outTween = TweenService:Create(
				hrp,
				TweenInfo.new(0.38, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ CFrame = exitCF }
			)
			outTween:Play()
			outTween.Completed:Wait()
		end

		if isEnclosed then
			animateHideSpotDoor(spot, false, 0.26)
		end

		st.isHidden = false
		st.isHideTransitioning = false
		st.activeHideSpot = nil
		st.hidingSpotName = nil
		st.preHideCFrame = nil
		setHideSpotPromptEnabled(spot, true)

		if player.Parent then
			player:SetAttribute("IsHidden", false)
			player:SetAttribute("Inunaki_IsHiding", false)
			if hrp.Parent then
				hrp.Anchored = false
			end
			if hum and hum.Parent then
				hum.WalkSpeed = if st.isDowned then GameData.CONSTANTS.DOWNED_WALKSPEED else GameData.CONSTANTS.DEFAULT_WALKSPEED
				hum.JumpPower = if st.isDowned then 0 else 50
			end
			fireSignal({ type = "PlayerHidden", player = player, hidden = false })
			broadcastState()
		end
	end)
end

local function toggleHiding(player: Player, spotInstance: Instance?)
	local st = PlayerStates[player.UserId]
	if not st or st.isDowned or PartyState.endingTriggered or st.isHideTransitioning then
		return
	end

	if st.isHidden then
		exitHiding(player, false)
		notifyPlayer(player, "Keluar dari tempat sembunyi.", "info", nil)
		return
	end

	local hrp = getCharacterRoot(player)
	local hum = getCharacterHumanoid(player)
	if not hrp or not hum or not spotInstance then
		return
	end

	-- Prevent two players stacking inside the same locker/spot
	for _, other in PlayerStates do
		if other.activeHideSpot == spotInstance and (other.isHidden or other.isHideTransitioning) then
			notifyPlayer(player, "Tempat sembunyi ini sedang dipakai rekanmu!", "warn", nil)
			return
		end
	end

	st.isHideTransitioning = true
	st.activeHideSpot = spotInstance
	st.preHideCFrame = hrp.CFrame
	st.isSprinting = false
	st.isCrouching = false
	st.hidingSpotName = spotInstance.Name
	setHideSpotPromptEnabled(spotInstance, false)

	hum.WalkSpeed = 0
	hum.JumpPower = 0
	hrp.Anchored = true

	local entryFrontCF, insideCF, _, peekCF, kind = computeHideCFrames(spotInstance, hrp.CFrame)
	local isEnclosed = (kind == "Locker" or kind == "Closet" or kind == "Kiosk")

	PlayerActionRemote:FireClient(player, {
		action = "HideSequence",
		phase = "Enter",
		kind = kind,
		insideCF = insideCF,
		peekCF = peekCF,
		duration = if isEnclosed then 0.92 else 0.62,
	})

	task.spawn(function()
		if isEnclosed then
			-- 1. Swing locker/kiosk door or slide fusuma closet open while stepping in front
			animateHideSpotDoor(spotInstance, true, 0.28)
			if hrp.Parent then
				local stepFront = TweenService:Create(
					hrp,
					TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ CFrame = entryFrontCF }
				)
				stepFront:Play()
				stepFront.Completed:Wait()
			end
			-- 2. Walk cleanly INSIDE the locker/closet/kiosk & turn around facing vents/door
			if hrp.Parent then
				local stepIn = TweenService:Create(
					hrp,
					TweenInfo.new(0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ CFrame = insideCF }
				)
				stepIn:Play()
				stepIn.Completed:Wait()
			end
			-- 3. Pull the door shut behind you!
			animateHideSpotDoor(spotInstance, false, 0.26)
			task.wait(0.22)
		else
			-- Smooth crouch-in glide directly into cover/under-bed/under-desk (no instant teleport!)
			if hrp.Parent then
				local tuckIn = TweenService:Create(
					hrp,
					TweenInfo.new(0.50, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ CFrame = insideCF }
				)
				tuckIn:Play()
				tuckIn.Completed:Wait()
			end
		end

		if not player.Parent or not hrp.Parent then
			setHideSpotPromptEnabled(spotInstance, true)
			animateHideSpotDoor(spotInstance, false, 0.15)
			st.isHideTransitioning = false
			st.activeHideSpot = nil
			return
		end

		st.isHidden = true
		st.isHideTransitioning = false
		player:SetAttribute("IsHidden", true)
		player:SetAttribute("Inunaki_IsHiding", true)

		if st.flashlightOn then
			notifyPlayer(player, "PERINGATAN: Matikan senter [F] saat sembunyi agar Penjaga Bayangan tidak mendeteksimu!", "warn", nil)
		else
			notifyPlayer(player, "Bersembunyi di dalam. Tekan [E] atau [C] untuk keluar.", "info", nil)
		end

		fireSignal({ type = "PlayerHidden", player = player, hidden = true })
		broadcastState()
	end)
end

local function clearDownedState(player: Player, newHealth: number)
	local st = PlayerStates[player.UserId]
	if not st then
		return
	end
	st.isDowned = false
	st.bleedoutRemaining = 0
	st.revivedBy = nil
	st.reviveStartedAt = nil
	st.reviveProgress = 0
	player:SetAttribute("IsDowned", false)
	player:SetAttribute("Inunaki_IsDowned", false)
	player:SetAttribute("Inunaki_DownedTimer", 0)

	local hum = getCharacterHumanoid(player)
	if hum then
		hum.Health = math.clamp(newHealth, 1, hum.MaxHealth)
		hum.WalkSpeed = GameData.CONSTANTS.DEFAULT_WALKSPEED
		hum.JumpPower = 50
	end
	local hrp = getCharacterRoot(player)
	if hrp then
		local prompt = hrp:FindFirstChild("RevivePrompt")
		if prompt then
			prompt:Destroy()
		end
	end
	PlayerActionRemote:FireClient(player, { action = "DownedState", isDowned = false })
	broadcastState()
end

local function checkPartyWipe()
	if PartyState.endingTriggered then
		return
	end
	local allPlayers = Players:GetPlayers()
	if #allPlayers == 0 then
		return
	end

	local allDown = true
	for _, p in allPlayers do
		local st = PlayerStates[p.UserId]
		local hum = getCharacterHumanoid(p)
		if st and not st.isDowned and hum and hum.Health > 0 then
			allDown = false
			break
		end
	end

	if allDown then
		if PartyState.day >= 7 then
			sendSubtitle("SISTEM", "Seluruh tim tumbang di Malam Klimaks Hari 7...", 4.5, nil, "sfx_jumpscare_sting", nil, "urgent")
			triggerEnding("Bad", false)
		else
			sendSubtitle("CHECKPOINT", `Seluruh tim tumbang! Mengulang dari Checkpoint {PartyState.checkpoint}...`, 4.5, nil, "sfx_walkie_static", nil, "urgent")
			task.delay(2.0, function()
				if not PartyState.endingTriggered then
					restoreAllPlayersForCheckpoint(PartyState.day, true)
					broadcastState()
				end
			end)
		end
	end
end

local function triggerSoloGenjiRevive(player: Player)
	PartyState.soloReviveUsed = true
	exitHiding(player)
	clearDownedState(player, 75)

	local safeCF = SessionDataStore.resolveCheckpointCFrame(math.max(2, PartyState.day))
	SessionDataStore.teleportPlayerToCFrame(player, safeCF, 0)

	fireSignal({ type = "TriggerSoloRevive", player = player })
	PlayerActionRemote:FireClient(player, {
		action = "SoloReviveEvent",
		message = "Kakek Genji menarikmu keluar dari kabut dan membawamu kembali ke Mess R03! (1× Penyelamatan Darurat Hari 4–6 terpakai)",
	})
	sendSubtitle(
		"Kakek Genji",
		"Bangun, Nak! Aku menarikmu tepat sebelum bayangan itu menghabiskanmu. Jangan ulangi lagi—aku tidak bisa menyelamatkanmu kedua kalinya!",
		6.5,
		"voice_kakek_genji_warning",
		"sfx_walkie_static",
		player,
		"urgent"
	)
	broadcastState()
end

local function enterCoOpDownedState(player: Player)
	local st = PlayerStates[player.UserId]
	if not st or st.isDowned then
		return
	end
	exitHiding(player)

	st.isDowned = true
	st.bleedoutRemaining = GameData.CONSTANTS.COOP_BLEEDOUT_SEC
	st.revivedBy = nil
	st.reviveStartedAt = nil
	st.reviveProgress = 0
	player:SetAttribute("IsDowned", true)
	player:SetAttribute("Inunaki_IsDowned", true)
	player:SetAttribute("Inunaki_DownedTimer", st.bleedoutRemaining)

	local hum = getCharacterHumanoid(player)
	if hum then
		hum.Health = 1
		hum.WalkSpeed = GameData.CONSTANTS.DOWNED_WALKSPEED
		hum.JumpPower = 0
	end

	local hrp = getCharacterRoot(player)
	if hrp then
		local existing = hrp:FindFirstChild("RevivePrompt")
		if existing then
			existing:Destroy()
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "RevivePrompt"
		prompt.ActionText = "Tolong Rekan [F]"
		prompt.ObjectText = player.DisplayName
		prompt.HoldDuration = GameData.CONSTANTS.COOP_REVIVE_HOLD_SEC
		prompt.MaxActivationDistance = GameData.CONSTANTS.COOP_REVIVE_RANGE
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
		prompt.RequiresLineOfSight = false
		prompt.Parent = hrp

		prompt.Triggered:Connect(function(rescuer: Player)
			if rescuer == player then
				return
			end
			local rescuerSt = PlayerStates[rescuer.UserId]
			if not rescuerSt or rescuerSt.isDowned then
				return
			end
			if st.isDowned then
				clearDownedState(player, 55)
				notifyPlayer(nil, `{rescuer.DisplayName} berhasil menolong {player.DisplayName}!`, "info", "sfx_hint_ping")
			end
		end)
	end

	PlayerActionRemote:FireClient(player, {
		action = "DownedState",
		isDowned = true,
		bleedoutRemaining = st.bleedoutRemaining,
	})
	notifyPlayer(nil, `{player.DisplayName} tumbang! Rekan harus menahan [F] selama 3 detik dalam 35 detik!`, "urgent", "sfx_jumpscare_sting")
	broadcastState()
	checkPartyWipe()
end

local function applyPlayerDamage(player: Player, damage: number, composureDamage: number?, sourceEntity: string?)
	if PartyState.endingTriggered or PartyState.activeCutscene then
		return
	end
	local st = PlayerStates[player.UserId]
	local hum = getCharacterHumanoid(player)
	if not st or not hum or st.isDowned then
		return
	end

	-- Hidden with flashlight OFF grants stealth immunity except Manifestasi SOS phone trap
	if st.isHidden and not st.flashlightOn and sourceEntity ~= "Ent_ManifestasiSOS" then
		return
	end

	-- Deduplicate Manifestasi SOS trap damage so server + EntityManager can never double-hit (exact GDD: 20 HP / -40 Composure)
	if sourceEntity == "Ent_ManifestasiSOS" then
		local now = os.clock()
		if (now - (LastSOSTrapHitClock[player.UserId] or -999)) < 3.0 then
			return
		end
		LastSOSTrapHitClock[player.UserId] = now
	end

	local dmg = math.max(0, damage)
	local compDmg = math.max(0, composureDamage or math.floor(dmg * 0.5))
	st.composure = math.clamp(st.composure - compDmg, 0, 100)
	player:SetAttribute("Inunaki_Composure", st.composure)

	PlayerActionRemote:FireClient(player, {
		action = "DamageFlash",
		damage = dmg,
		composure = st.composure,
		sourceEntity = sourceEntity or "Entity",
	})

	local nextHealth = hum.Health - dmg
	if nextHealth > 0 then
		hum.Health = nextHealth
		broadcastState()
		return
	end

	-- Fatal hit resolution: Solo vs Co-Op rules per GDD
	if isSoloMode() then
		if PartyState.day >= 4 and PartyState.day <= 6 and not PartyState.soloReviveUsed then
			triggerSoloGenjiRevive(player)
		elseif PartyState.day >= 7 then
			hum.Health = 0
			triggerEnding("Bad", false)
		else
			sendSubtitle("CHECKPOINT", `Kau tumbang! Mengulang dari Checkpoint {PartyState.checkpoint}...`, 4.0, nil, "sfx_jumpscare_sting", player, "urgent")
			restoreAllPlayersForCheckpoint(PartyState.day, true)
			broadcastState()
		end
	else
		enterCoOpDownedState(player)
	end
end

-- ============================================================================
-- 9. CORE PUZZLE & INTERACTABLE HANDLERS (ALL 13 PUZZLES + 28 OBJECTIVES)
-- ============================================================================
local function openPuzzleUI(player: Player, payload: { [string]: any })
	PuzzleActionRemote:FireClient(player, payload)
end

local INTERACT_CANONICAL_ALIAS: { [string]: string } = {
	CCTV_01 = "CCTV_PanelR05",
	Panel_B1 = "Panel_B1_R06",
	SealWall_Breakable = "Crack_SealR13",
	SealGate_NormalEnding = "SealGate_R13",
	Well_Center = "Pedestals_WellR19",
	CliffGate_R20 = "Gate_CliffR20",
	EvacTruck_R20 = "Truck_EvacR20",
}

local function handleInteractable(player: Player, interactId: string, sourceInst: Instance?)
	if PartyState.endingTriggered or PartyState.activeCutscene then
		return
	end
	local st = PlayerStates[player.UserId]
	if not st or st.isDowned then
		return
	end
	interactId = INTERACT_CANONICAL_ALIAS[interactId] or interactId
	if not checkRateLimit(player, `interact_{interactId}`, 0.35) then
		return
	end
	if sourceInst and not isPlayerWithinDistance(player, sourceInst, GameData.CONSTANTS.MAX_INTERACT_DISTANCE + 4) then
		return
	end

	local objId = PartyState.objectiveId

	-- 1. RADIO MEJA POS JAGA R01
	if interactId == "Radio_ShiftDesk" then
		if objId == "OBJ-01" then
			completeCurrentObjective(player)
		elseif objId == "OBJ-04" and PartyState.objectiveProgress == 0 then
			PartyState.objectiveProgress = 1
			sendSubtitle("Mandor Kenji (Radio)", "Laporan shift Hari 1 diterima. Istirahatlah di ranjang Mess Petugas R03.", 5.5, nil, "sfx_walkie_static")
			broadcastState()
		elseif objId == "OBJ-12" and PartyState.objectiveProgress == 0 then
			PartyState.objectiveProgress = 1
			sendSubtitle("Mandor Kenji (Radio)", "Arsip 1988?! Jangan sentuh Dinding Segel R13! Tutup shift sekarang dan tidur di R03!", 6.0, nil, "sfx_walkie_static", nil, "urgent")
			broadcastState()
		elseif PartyState.day == 5 then
			-- Day 5 Radio Channel 4 Fake Mandor Kenji Hijack!
			sendSubtitle("Radio Ch-4 (Suara Palsu Kenji)", "...Krrrk... cepat datang ke Dinding R13 sendirian... matikan jimatmu... krrrk...", 5.5, nil, "sfx_walkie_static", nil, "urgent")
			notifyPlayer(player, "JEBAKAN RADIO PALSU CH-4! Suara itu memancing Warga Berkabut ke posisimu!", "warn", "sfx_jumpscare_sting")
			local hrp = getCharacterRoot(player)
			if hrp then
				fireSignal({ type = "PlayerNoise", player = player, position = hrp.Position, radius = 65 })
			end
		else
			sendSubtitle("Radio Pos Jaga R01", "Hanya suara desis statis... cek papan objektif kanan atas.", 3.5, nil, "sfx_walkie_static", player)
		end
		return
	end

	-- 2. RANJANG MESS PETUGAS R03 (CHECKPOINT ADVANCE CP-2..CP-7)
	if interactId == "Bed_AdvanceDay" then
		if objId == "OBJ-04" or objId == "OBJ-08" or objId == "OBJ-12" or objId == "OBJ-16" or objId == "OBJ-20" then
			if PartyState.objectiveProgress >= 1 then
				completeCurrentObjective(player)
			else
				notifyPlayer(player, "Selesaikan langkah pertama sebelum tidur untuk menutup shift hari ini!", "warn", nil)
			end
		elseif objId == "OBJ-24" then
			-- Rina escort is OPTIONAL for Secret Ending; sleeping here always closes Day 6 -> Day 7 (CP-7)!
			completeCurrentObjective(player)
		else
			notifyPlayer(player, "Shift malam belum selesai. Selesaikan semua tugas hari ini sebelum istirahat.", "info", nil)
		end
		return
	end

	-- 3. NPC KAKEK GENJI (R02)
	if interactId == "NPC_KakekGenji" then
		if objId == "OBJ-02" then
			setR02BarrierLowered(true)
			sendSubtitle("Kakek Genji", "Palang gerbang sudah kuturunkan. Cek CCTV di mulut terowongan R05 dan panel B1 di R06, Nak.", 5.5)
			completeCurrentObjective(player)
		elseif objId == "OBJ-13" then
			completeCurrentObjective(player)
		elseif objId == "OBJ-24" and PartyState.rinaEscortingBy ~= nil and not PartyState.rinaRescued then
			PartyState.rinaEscortingBy = nil
			PartyState.rinaRescued = true
			PartyState.objectiveProgress = math.max(PartyState.objectiveProgress, 1)
			fireSignal({ type = "CompleteRinaEscort" })
			sendSubtitle("Kakek Genji", "Syukurlah Rina selamat sampai R02! Aku akan menjaganya di kios. Kembalilah tidur di R03 untuk bersiap menghadapi Hari 7.", 6.0, nil, "sfx_hint_ping")
			notifyPlayer(nil, "Turis Rina berhasil dievakuasi ke R02! (Syarat Secret Ending 1/2 terpenuhi)", "objective", "sfx_hint_ping")
			broadcastState()
		elseif objId == "OBJ-26" and PartyState.r13Sealed then
			sendSubtitle("Kakek Genji", "Gerbang R13 sudah terkunci! Ayo cepat keluar dari pos sebelum kabut menembus palang!", 4.5)
			triggerEnding("Normal", false)
		elseif PartyState.day == 7 and PartyState.rinaRescued and not PartyState.genjiInvited then
			PartyState.genjiInvited = true
			sendSubtitle("Kakek Genji", "Kau mengajakku dan Rina ikut ke Truk Evakuasi R20? Aku segera menyusul ke Tebing Utara!", 5.5, nil, "sfx_hint_ping")
			notifyPlayer(nil, "Kakek Genji & Rina siap naik Truk Evakuasi R20! (Syarat Secret Ending lengkap!)", "objective", "sfx_hint_ping")
			broadcastState()
		else
			sendSubtitle("Kakek Genji", "Ingat 3 aturanku: matikan senter saat sembunyi, jangan lari dekat Warga Berkabut, dan jangan angkat telepon SOS tanpa kartu!", 5.0, nil, nil, player)
		end
		return
	end

	-- 4. NPC TURIS RINA (R02 on Day 2, R12 on Day 6)
	if interactId == "NPC_TurisRina" then
		if objId == "OBJ-06" then
			sendSubtitle("Turis Rina", "Terima kasih sudah membantuku! Aku menemukan peta tua 1988 ini dekat semak—tolong simpan baik-baik.", 5.5)
			completeCurrentObjective(player)
		elseif objId == "OBJ-24" and not PartyState.rinaRescued then
			if PartyState.rinaEscortingBy == nil then
				PartyState.rinaEscortingBy = player.UserId
				fireSignal({ type = "StartRinaEscort", player = player })
				sendSubtitle("Turis Rina", "Aku terjebak sejak dinding R13 runtuh! Tolong antar aku kembali ke Kakek Genji di Pos Pom Bensin R02!", 5.5, nil, "sfx_hint_ping")
				notifyPlayer(nil, "Mengawal Turis Rina — Bawa Rina menuju Kakek Genji di R02!", "objective", nil)
				broadcastState()
			else
				notifyPlayer(player, "Rina sudah mengikutimu! Segera antar ke Kakek Genji di R02.", "info", nil)
			end
		elseif PartyState.day == 6 and not PartyState.rinaRescued then
			sendSubtitle("Turis Rina", "Aku bersembunyi di balik mobil ini! Ambil dulu Dokumen 1988 di Rumah Kepala Desa R18, lalu antar aku kembali ke R02!", 5.0, nil, nil, player)
		elseif PartyState.rinaRescued then
			sendSubtitle("Turis Rina", "Aku aman bersama Kakek Genji di sini. Berhati-hatilah di dalam terowongan!", 4.5, nil, nil, player)
		else
			sendSubtitle("Turis Rina", "Suasana di terowongan ini benar-benar menyeramkan...", 3.5, nil, nil, player)
		end
		return
	end

	-- 5. GENSET DIESEL UTAMA R04
	if interactId == "Gen_MainDiesel" then
		if objId == "OBJ-05" then
			if PartyState.objectiveProgress == 0 then
				PartyState.objectiveProgress = 1
				notifyPlayer(nil, "Solar dituang ke Genset R04 (1/2). Tekan [E] lagi untuk memasang sekering cadangan.", "objective", "sfx_hint_ping")
				broadcastState()
			else
				PartyState.solvedPuzzles["Gen_MainDiesel"] = true
				sendSubtitle("SISTEM", "Genset Diesel R04 menyala stabil! Penerangan Sektor A & B kembali normal.", 4.5, nil, "sfx_hint_ping")
				completeCurrentObjective(player)
			end
		else
			notifyPlayer(player, "Genset Diesel R04 beroperasi normal.", "info", nil)
		end
		return
	end

	-- 6. BRANKAS RUANG POMPA R08 (KEYPAD 0417)
	if interactId == "Safe_PumpRoom" then
		if PartyState.solvedPuzzles["Safe_PumpRoom"] then
			if objId == "OBJ-09" then
				completeCurrentObjective(player)
			else
				notifyPlayer(player, "Brankas Ruang Pompa R08 sudah terbuka (Kunci Arsip R11 telah diambil).", "info", nil)
			end
			return
		end
		local puz = GameData.PUZZLES.Safe_PumpRoom
		openPuzzleUI(player, {
			action = "OpenKeypad",
			puzzleType = "Keypad",
			interactId = "Safe_PumpRoom",
			targetId = "Safe_PumpRoom",
			puzzleId = "Safe_PumpRoom",
			title = puz.title,
			codeLength = puz.codeLength,
			hint = puz.clue,
			clue = puz.clue,
		})
		return
	end

	-- 7. BRANKAS UTAMA ARSIP 1988 R11 (KEYPAD 1988)
	if interactId == "Safe_Archive1988" then
		if PartyState.solvedPuzzles["Safe_Archive1988"] then
			if objId == "OBJ-14" then
				completeCurrentObjective(player)
			else
				notifyPlayer(player, "Brankas Utama 1988 sudah terbuka (Kartu Verifikasi SOS telah diambil).", "info", nil)
			end
			return
		end
		if PartyState.day < 4 then
			notifyPlayer(player, "Brankas Utama R11 terkunci mekanisme shift Hari 4.", "info", nil)
			return
		end
		local puz = GameData.PUZZLES.Safe_Archive1988
		openPuzzleUI(player, {
			action = "OpenKeypad",
			puzzleType = "Keypad",
			interactId = "Safe_Archive1988",
			targetId = "Safe_Archive1988",
			puzzleId = "Safe_Archive1988",
			title = puz.title,
			codeLength = puz.codeLength,
			hint = puz.clue,
			clue = puz.clue,
		})
		return
	end

	-- 8. TELEPON DARURAT SOS R07
	if interactId == "Phone_SOSBooth" then
		if PartyState.solvedPuzzles["Phone_SOSBooth"] then
			if objId == "OBJ-15" then
				completeCurrentObjective(player)
			else
				notifyPlayer(player, "Gagang telepon SOS R07 sudah hening.", "info", nil)
			end
			return
		end
		if PartyState.day < 4 then
			notifyPlayer(player, "Telepon darurat SOS tidak ada nada sambung malam ini.", "info", nil)
			return
		end
		if PartyState.items["Card_SOSVerify"] then
			PartyState.solvedPuzzles["Phone_SOSBooth"] = true
			if objId == "OBJ-15" then
				completeCurrentObjective(player)
			else
				playCutscene("CS-02")
			end
		else
			-- TRAP: Answering SOS phone without Card_SOSVerify spawns Manifestasi SOS shock!
			-- Respects GDD 45s trap cooldown (4s in Studio for rapid QA testing)
			local trapCooldown = if IS_STUDIO then 4.0 else 45.0
			if not checkRateLimit(player, "sos_phone_trap", trapCooldown) then
				notifyPlayer(player, "Ambil Kartu Verifikasi SOS dari Brankas Utama R11 (kode 1988) terlebih dahulu!", "warn", nil)
				return
			end
			local puz = GameData.PUZZLES.Phone_SOSBooth
			local hrp = getCharacterRoot(player)
			if hrp then
				fireSignal({ type = "TriggerManifestasiSOS", player = player, position = hrp.Position })
			end
			sendSubtitle("MANIFESTASI SOS", "KAU MENJAWAB TANPA KARTU VERIFIKASI! JANGAN DENGARKAN SUARA ITU!", 5.0, "voice_sos_phone_whisper", "sfx_jumpscare_sting", player, "urgent")
			applyPlayerDamage(player, puz.trapDamage, puz.trapComposure, "Ent_ManifestasiSOS")
			notifyPlayer(player, "Ambil Kartu Verifikasi SOS dari Brankas Utama R11 (kode 1988) terlebih dahulu!", "warn", nil)
		end
		return
	end

	-- 9. PANEL TUAS WESEL REL R10 (ATAS-BAWAH-ATAS)
	if interactId == "Levers_RailSignal" then
		if PartyState.solvedPuzzles["Levers_RailSignal"] then
			if objId == "OBJ-17" then
				completeCurrentObjective(player)
			else
				notifyPlayer(player, "Wesel Rel R10 sudah terkunci pada posisi ATAS-BAWAH-ATAS (Gerbang Sektor D terbuka).", "info", nil)
			end
			return
		end
		local puz = GameData.PUZZLES.Levers_RailSignal
		openPuzzleUI(player, {
			action = "OpenLevers",
			puzzleType = "Levers",
			interactId = "Levers_RailSignal",
			targetId = "Levers_RailSignal",
			puzzleId = "Levers_RailSignal",
			title = puz.title,
			hint = puz.clue,
			clue = puz.clue,
		})
		return
	end

	-- 10. BAGASI MOBIL SEDAN TUA R12 (H3 Inspect / H5 Keypad 7392 -> Ofuda #1)
	if interactId == "Trunk_OldSedan" then
		if objId == "OBJ-11" then
			sendSubtitle("SISTEM", "Bayangan tinggi melintas cepat di kaca spion sedan putih R12! Segera lapor ke Mandor Kenji di R01!", 5.5, nil, "sfx_jumpscare_sting", nil, "urgent")
			completeCurrentObjective(player)
			return
		end
		if PartyState.solvedPuzzles["Trunk_OldSedan"] then
			if objId == "OBJ-20" and PartyState.objectiveProgress == 0 then
				PartyState.objectiveProgress = 1
				sendSubtitle("SISTEM", "Jimat Ofuda #1 sudah diamankan! Abaikan panggilan radio palsu Ch-4 dan tidur di Mess R03 (CP-6).", 5.5, nil, "sfx_hint_ping")
				broadcastState()
			else
				notifyPlayer(player, "Bagasi sedan putih R12 sudah dibuka (Jimat Ofuda #1 telah diamankan).", "info", nil)
			end
			return
		end
		if PartyState.day >= 5 then
			local puz = GameData.PUZZLES.Trunk_OldSedan
			openPuzzleUI(player, {
				action = "OpenKeypad",
				puzzleType = "Keypad",
				interactId = "Trunk_OldSedan",
				targetId = "Trunk_OldSedan",
				puzzleId = "Trunk_OldSedan",
				title = puz.title,
				codeLength = puz.codeLength,
				hint = puz.clue,
				clue = puz.clue,
			})
		else
			notifyPlayer(player, "Bagasi mobil sedan putih terkunci dengan keypad 4 digit.", "info", nil)
		end
		return
	end

	-- 11. KOTAK PERSEMBAHAN & LONCENG KUIL SHINTO R14 (Ofuda #2 + Key_BunkerR16)
	if interactId == "Box_ShrineOffering" or interactId == "Bell_ShrineR14" then
		if not PartyState.bellRung then
			PartyState.bellRung = true
			local hrp = getCharacterRoot(player)
			fireSignal({
				type = "StunPenjagaBayangan",
				duration = GameData.CONSTANTS.BELL_STUN_DURATION_SEC,
				position = if hrp then hrp.Position else getRoomPosition("R14"),
			})
			sendSubtitle("Kuil Shinto R14", "Dentang lonceng suci menggema — Penjaga Bayangan terhenti selama 8 detik! Tekan [E] lagi untuk membuka Kotak Persembahan.", 5.5, nil, "sfx_ending_chime")
			if objId == "OBJ-18" and PartyState.objectiveProgress == 0 then
				PartyState.objectiveProgress = 1
				broadcastState()
			end
			return
		end
		if PartyState.solvedPuzzles["Box_ShrineOffering"] then
			if objId == "OBJ-18" then
				completeCurrentObjective(player)
				return
			end
			-- Allow re-ringing bell with cooldown to stun Penjaga Bayangan!
			if checkRateLimit(player, "shrine_bell_stun", 18) then
				local hrp = getCharacterRoot(player)
				fireSignal({
					type = "StunPenjagaBayangan",
					duration = GameData.CONSTANTS.BELL_STUN_DURATION_SEC,
					position = if hrp then hrp.Position else getRoomPosition("R14"),
				})
				notifyPlayer(nil, "Lonceng Kuil R14 dibunyikan! Penjaga Bayangan mundur selama 8 detik.", "info", "sfx_ending_chime")
			end
			return
		end
		PartyState.solvedPuzzles["Box_ShrineOffering"] = true
		if objId == "OBJ-18" then
			completeCurrentObjective(player)
		else
			grantItemsAndLore({ "Item_Ofuda_2", "Key_BunkerR16" }, nil, player)
			broadcastState()
		end
		return
	end

	-- 12. NAMPAN MEDIS & KASET 1988 R16 (requires Key_BunkerR16 -> Lore + Ofuda #3)
	if interactId == "Tray_MedicalCassette" then
		if not PartyState.items["Key_BunkerR16"] then
			notifyPlayer(player, "Pintu Bunker R16 terkunci! Ambil Kunci Bunker R16 dari Kuil Shinto R14 dahulu.", "warn", nil)
			return
		end
		if PartyState.solvedPuzzles["Tray_MedicalCassette"] then
			if objId == "OBJ-19" then
				completeCurrentObjective(player)
				return
			end
			-- Replay cassette lore cleanly
			local loreDef = GameData.LORE.Lore_DoctorCassette1988
			openPuzzleUI(player, {
				action = "OpenLore",
				puzzleType = "Lore",
				interactId = "Lore_DoctorCassette1988",
				targetId = "Lore_DoctorCassette1988",
				loreId = loreDef.id,
				title = loreDef.title,
				date = loreDef.dateLabel,
				dateLabel = loreDef.dateLabel,
				body = loreDef.bodyText,
				bodyText = loreDef.bodyText,
				text = loreDef.bodyText,
			})
			return
		end
		if objId == "OBJ-19" and PartyState.objectiveProgress == 0 then
			PartyState.objectiveProgress = 1
			grantItemsAndLore(nil, { "Lore_DoctorCassette1988" }, player)
			notifyPlayer(player, "Kaset Dokter 1988 diputar (1/2). Tekan [E] lagi untuk mengambil Jimat Ofuda #3.", "objective", "sfx_lore_pickup")
			broadcastState()
		else
			PartyState.solvedPuzzles["Tray_MedicalCassette"] = true
			if objId == "OBJ-19" then
				completeCurrentObjective(player)
			else
				grantItemsAndLore({ "Item_Ofuda_3" }, { "Lore_DoctorCassette1988" }, player)
				broadcastState()
			end
		end
		return
	end

	-- 13. PANEL SAKELAR GARDU LISTRIK R15 (URUTAN 2-1-3)
	if interactId == "Breakers_VaultR15" then
		if PartyState.solvedPuzzles["Breakers_VaultR15"] then
			if objId == "OBJ-25" then
				completeCurrentObjective(player)
			else
				notifyPlayer(player, "Gardu Listrik R15 sudah aktif penuh (Urutan 2-1-3 tersinkronisasi).", "info", nil)
			end
			return
		end
		if PartyState.day < 7 then
			notifyPlayer(player, "Panel Daya Utama Gardu R15 baru dapat diaktifkan saat protokol darurat Hari 7.", "info", nil)
			return
		end
		local puz = GameData.PUZZLES.Breakers_VaultR15
		openPuzzleUI(player, {
			action = "OpenBreakers",
			puzzleType = "Breakers",
			interactId = "Breakers_VaultR15",
			targetId = "Breakers_VaultR15",
			puzzleId = "Breakers_VaultR15",
			title = puz.title,
			hint = puz.clue,
			clue = puz.clue,
		})
		return
	end

	-- 14. KOTAK ALTAR RUMAH KEPALA DESA R18 (Lore_Doc1988 + Key_CliffGateR20)
	if interactId == "Box_HeadmanAltar" then
		if PartyState.day < 6 then
			notifyPlayer(player, "Rumah Kepala Desa R18 baru bisa diakses setelah Dinding Segel R13 runtuh di Hari 6.", "info", nil)
			return
		end
		if objId == "OBJ-22" then
			setObjective("OBJ-23", 0)
			objId = "OBJ-23"
		end
		if PartyState.solvedPuzzles["Box_HeadmanAltar"] then
			if objId == "OBJ-23" then
				completeCurrentObjective(player)
				return
			end
			local loreDef = GameData.LORE.Lore_Doc1988
			openPuzzleUI(player, {
				action = "OpenLore",
				puzzleType = "Lore",
				interactId = "Lore_Doc1988",
				targetId = "Lore_Doc1988",
				loreId = loreDef.id,
				title = loreDef.title,
				date = loreDef.dateLabel,
				dateLabel = loreDef.dateLabel,
				body = loreDef.bodyText,
				bodyText = loreDef.bodyText,
				text = loreDef.bodyText,
			})
			return
		end
		if objId == "OBJ-23" and PartyState.objectiveProgress == 0 then
			PartyState.objectiveProgress = 1
			grantItemsAndLore(nil, { "Lore_Doc1988" }, player)
			notifyPlayer(nil, "Dokumen Tragedi 1988 diamankan (1/2)! Tekan [E] lagi untuk mengambil Kunci Gerbang Tebing R20.", "objective", "sfx_lore_pickup")
			broadcastState()
		else
			PartyState.solvedPuzzles["Box_HeadmanAltar"] = true
			if objId == "OBJ-23" then
				completeCurrentObjective(player)
			else
				grantItemsAndLore({ "Key_CliffGateR20" }, { "Lore_Doc1988" }, player)
				broadcastState()
			end
		end
		return
	end

	-- 15. 4 PEDESTAL BATU SEGEL SUMUR R19 (BOSS CLIMAX / BAD ENDING IF 0 OFUDA)
	if interactId == "Pedestals_WellR19" then
		if PartyState.day < 7 then
			notifyPlayer(player, "Sumur Batu R19 diselimuti kabut pekat. Aktifkan daya Gardu R15 di Hari 7 terlebih dahulu!", "warn", nil)
			return
		end
		if not PartyState.solvedPuzzles["Breakers_VaultR15"] and objId == "OBJ-25" then
			notifyPlayer(player, "Aktifkan 3 Sakelar Gardu Listrik R15 (2-1-3) terlebih dahulu!", "warn", nil)
			return
		end

		local ofudaTotal = countOfuda()
		if ofudaTotal == 0 then
			-- GDD RULE: Approaching/entering R19 Well ritual with ZERO Ofuda triggers BAD ENDING!
			sendSubtitle("Sesepuh Inunaki", "Kau berani menyentuh Sumur Inunaki tanpa satu pun Jimat Ofuda?! Kabut ini milikmu sekarang!", 5.0, "voice_sesepuh_inunaki_boss", "sfx_jumpscare_sting", nil, "urgent")
			triggerEnding("Bad", false)
			return
		end

		if objId == "OBJ-26" then
			setObjective("OBJ-27", 0)
			objId = "OBJ-27"
			sendSubtitle("SISTEM", "Jalur True/Secret dipilih! Pasang 4 Batu Segel mengelilingi Sumur R19!", 5.0, nil, "sfx_hint_ping", nil, "urgent")
		end

		if objId == "OBJ-27" then
			if PartyState.pedestalsPlaced < 3 and PartyState.pedestalsPlaced >= ofudaTotal then
				notifyPlayer(player, `Kamu baru memiliki {ofudaTotal}/3 Jimat Ofuda! Kumpulkan sisa Ofuda (R12, R14, R16) untuk menyegel Sumur.`, "warn", nil)
				return
			end

			-- Enforce distinct pedestal activation (Pedestal_1..4) and visually light each placed seal gold
			local pedName: string? = nil
			if sourceInst and string.sub(sourceInst.Name, 1, 9) == "Pedestal_" then
				pedName = sourceInst.Name
			else
				for idx = 1, 4 do
					local candidate = `Pedestal_{idx}`
					if not PartyState.activatedPedestals[candidate] then
						pedName = candidate
						break
					end
				end
			end
			if pedName and PartyState.activatedPedestals[pedName] then
				notifyPlayer(player, "Batu Segel pada pedestal ini sudah aktif! Menuju pedestal lain mengelilingi sumur.", "info", nil)
				return
			end
			if pedName then
				PartyState.activatedPedestals[pedName] = true
				setPedestalLitState(pedName, true)
			end

			PartyState.pedestalsPlaced = math.clamp(PartyState.pedestalsPlaced + 1, 1, 4)
			PartyState.objectiveProgress = PartyState.pedestalsPlaced

			if PartyState.pedestalsPlaced == 2 then
				PartyState.bossPhase = 2
				fireSignal({ type = "BossPhase", phase = 2 })
				sendSubtitle("Sesepuh Inunaki", "HENTIKAN RITUAL ITU!!", 4.5, "voice_sesepuh_inunaki_boss", "sfx_jumpscare_sting", nil, "urgent")
				notifyPlayer(nil, "Batu Segel 2/4 aktif! BOSS SESEPUH INUNAKI MEMASUKI FASE 2!", "urgent", "sfx_jumpscare_sting")
			elseif PartyState.pedestalsPlaced == 4 then
				PartyState.bossSealed = true
				PartyState.solvedPuzzles["Pedestals_WellR19"] = true
				fireSignal({ type = "BossDefeated" })
				sendSubtitle("SISTEM", "4/4 Batu Segel menyala emas! Sesepuh Inunaki tersegel permanen! Segera menuju Gerbang Tebing Utara R20!", 6.0, nil, "sfx_ending_chime", nil, "urgent")
				completeCurrentObjective(player)
				return
			else
				notifyPlayer(nil, `Batu Segel Sumur R19 terpasang ({PartyState.pedestalsPlaced}/4)!`, "objective", "sfx_hint_ping")
			end
			broadcastState()
		end
		return
	end

	-- 16. WORLDMANIFEST SPECIALPROPS, CLUES & AUXILIARY OBJECTIVE INTERACTABLES
	-- (Canonical aliases already normalized via INTERACT_CANONICAL_ALIAS at top of handleInteractable)

	-- Locked Sector Doors (Door_R11, Door_R15, Door_R16)
	if interactId == "Door_R11" then
		if PartyState.items["Key_ArchiveR11"] then
			PartyState.unlockedDoors["Door_R11"] = true
			setDoorOpenByName("Door_R11", true)
			notifyPlayer(nil, "Pintu Ruang Arsip R11 dibuka dengan Kunci Arsip R11!", "objective", "sfx_hint_ping")
			broadcastState()
		else
			notifyPlayer(player, "Pintu Ruang Arsip R11 terkunci! Buka Brankas Ruang Pompa R08 (kode 0417) dahulu.", "warn", nil)
		end
		return
	end
	if interactId == "Door_R15" then
		if PartyState.solvedPuzzles["Levers_RailSignal"] or PartyState.unlockedDoors["SectorD_Gate"] then
			PartyState.unlockedDoors["Door_R15"] = true
			setDoorOpenByName("Door_R15", true)
			notifyPlayer(nil, "Gerbang Gardu Listrik R15 terbuka!", "objective", "sfx_hint_ping")
			broadcastState()
		else
			notifyPlayer(player, "Gerbang R15 terkunci! Atur 3 tuas Pos Sinyal R10 (ATAS-BAWAH-ATAS) dahulu.", "warn", nil)
		end
		return
	end
	if interactId == "Door_R16" then
		if PartyState.items["Key_BunkerR16"] then
			PartyState.unlockedDoors["Door_R16"] = true
			setDoorOpenByName("Door_R16", true)
			notifyPlayer(nil, "Pintu Bunker Isolasi R16 dibuka dengan Kunci R16!", "objective", "sfx_hint_ping")
			broadcastState()
		else
			notifyPlayer(player, "Bunker Isolasi R16 terkunci! Ambil Kunci R16 dari Kotak Persembahan Kuil R14.", "warn", nil)
		end
		return
	end

	-- WorldManifest Clues -> Weathered Archive Lore Reader + organic OBJ-10 progress in R11!
	local CLUE_TO_LORE: { [string]: { loreId: string, title: string, date: string, body: string } } = {
		Clue_Diary0417 = {
			loreId = "Lore_DiaryR03",
			title = GameData.LORE.Lore_DiaryR03.title,
			date = GameData.LORE.Lore_DiaryR03.dateLabel,
			body = GameData.LORE.Lore_DiaryR03.bodyText,
		},
		Clue_RailSchedule = {
			loreId = "Lore_ShrineMapR14",
			title = "BUKU JADWAL REL MATI (R10)",
			date = "Desember 1988",
			body = "URUTAN TUAS SINYAL REL:\nJalur 1: ATAS · Jalur 2: BAWAH · Jalur 3: ATAS\nNomor Gerbong Terakhir (dilingkari merah): 7392 — Kode bagasi mobil sedan tua di Simpang R12!",
		},
		Clue_Photo1988 = {
			loreId = "Lore_Photo1988",
			title = GameData.LORE.Lore_Photo1988.title,
			date = GameData.LORE.Lore_Photo1988.dateLabel,
			body = GameData.LORE.Lore_Photo1988.bodyText,
		},
		Clue_Substation213 = {
			loreId = "Lore_Blueprint1988",
			title = GameData.LORE.Lore_Blueprint1988.title,
			date = GameData.LORE.Lore_Blueprint1988.dateLabel,
			body = GameData.LORE.Lore_Blueprint1988.bodyText,
		},
		Clue_ShrineTorii = {
			loreId = "Lore_ShrineMapR14",
			title = "PRASASTI KUIL SHINTO (R14)",
			date = "Arsip Kuil Hutan",
			body = "TATA CARA PENGHORMATAN:\nBunyikan Lonceng Suci Kuil 1× di depan altar untuk melumpuhkan Penjaga Bayangan 8 detik dan membuka Kotak Persembahan.",
		},
		Clue_WellRitual = {
			loreId = "Lore_Doc1988",
			title = "PRASASTI SUMUR INUNAKI (R19)",
			date = "Ritual Penyegelan",
			body = "RITUAL PENYEGELAN DESA:\nPasang 3 Jimat Ofuda (#1 R12, #2 R14, #3 R16) dan 1 Segel Pusat pada 4 Pedestal Sumur Batu R19. Jangan menyentuh sumur tanpa Ofuda!",
		},
	}
	if CLUE_TO_LORE[interactId] then
		local c = CLUE_TO_LORE[interactId]
		PartyState.lore[c.loreId] = true
		SessionDataStore.recordLoreForParty(c.loreId)
		openPuzzleUI(player, {
			action = "OpenLore",
			puzzleType = "Lore",
			interactId = interactId,
			targetId = interactId,
			loreId = c.loreId,
			title = c.title,
			date = c.date,
			dateLabel = c.date,
			body = c.body,
			bodyText = c.body,
			text = c.body,
			soundKey = "sfx_lore_pickup",
		})
		if objId == "OBJ-10" and (interactId == "Clue_Substation213" or interactId == "Clue_Photo1988") then
			if not PartyState.objectiveSteps[interactId] then
				PartyState.objectiveSteps[interactId] = true
				PartyState.objectiveProgress = math.min(2, PartyState.objectiveProgress + 1)
				if PartyState.objectiveProgress >= 2 then
					completeCurrentObjective(player)
				else
					broadcastState()
				end
			end
		else
			broadcastState()
		end
		return
	end

	-- Individual Rubble_1..3 in R06 (WorldManifest.SpecialProps) for OBJ-07
	if interactId == "Rubble_1" or interactId == "Rubble_2" or interactId == "Rubble_3" then
		if objId == "OBJ-07" and not PartyState.objectiveSteps["Debris_R06"] then
			PartyState.objectiveSteps[interactId] = true
			if sourceInst then
				setDoorOpenByName(interactId, true)
			end
			local cleared = 0
			for _, rName in { "Rubble_1", "Rubble_2", "Rubble_3" } do
				if PartyState.objectiveSteps[rName] then
					cleared += 1
				end
			end
			if cleared >= 3 then
				PartyState.objectiveSteps["Debris_R06"] = true
				PartyState.objectiveProgress += 1
				notifyPlayer(nil, `Semua 3 puing batu R06 dibersihkan ({PartyState.objectiveProgress}/2)!`, "objective", "sfx_hint_ping")
				if PartyState.objectiveProgress >= 2 then
					completeCurrentObjective(player)
				else
					broadcastState()
				end
			else
				notifyPlayer(nil, `Puing batu disingkirkan ({cleared}/3). Bersihkan sisa batu di Koridor R06!`, "info", "sfx_hint_ping")
			end
		end
		return
	end

	-- Individual Valve_1..2 in R08 (WorldManifest.SpecialProps) for OBJ-07
	if interactId == "Valve_1" or interactId == "Valve_2" then
		if objId == "OBJ-07" and not PartyState.objectiveSteps["Valves_R08"] then
			PartyState.objectiveSteps[interactId] = true
			local turned = 0
			for _, vName in { "Valve_1", "Valve_2" } do
				if PartyState.objectiveSteps[vName] then
					turned += 1
				end
			end
			if turned >= 2 then
				PartyState.objectiveSteps["Valves_R08"] = true
				PartyState.objectiveProgress += 1
				notifyPlayer(nil, `Kedua katup tekanan Pompa R08 stabil ({PartyState.objectiveProgress}/2)!`, "objective", "sfx_hint_ping")
				if PartyState.objectiveProgress >= 2 then
					completeCurrentObjective(player)
				else
					broadcastState()
				end
			else
				notifyPlayer(nil, `Katup pompa diputar ({turned}/2). Putar katup satu lagi di R08!`, "info", "sfx_hint_ping")
			end
		end
		return
	end

	if interactId == "CCTV_PanelR05" and objId == "OBJ-03" then
		if not PartyState.objectiveSteps["CCTV_PanelR05"] then
			PartyState.objectiveSteps["CCTV_PanelR05"] = true
			PartyState.objectiveProgress += 1
			notifyPlayer(nil, `CCTV-01 Mulut Terowongan R05 diperiksa ({PartyState.objectiveProgress}/2).`, "objective", "sfx_hint_ping")
			if PartyState.objectiveProgress >= 2 then
				completeCurrentObjective(player)
			else
				broadcastState()
			end
		end
		return
	end

	if interactId == "Panel_B1_R06" and objId == "OBJ-03" then
		if not PartyState.objectiveSteps["Panel_B1_R06"] then
			PartyState.objectiveSteps["Panel_B1_R06"] = true
			PartyState.objectiveProgress += 1
			sendSubtitle("SISTEM", "Plat kendaraan tak terdaftar dicatat di Panel B1 R06.", 4.0, nil, "sfx_lore_pickup")
			if PartyState.objectiveProgress >= 2 then
				completeCurrentObjective(player)
			else
				broadcastState()
			end
		end
		return
	end

	if interactId == "Debris_R06" and objId == "OBJ-07" then
		if not PartyState.objectiveSteps["Debris_R06"] then
			PartyState.objectiveSteps["Debris_R06"] = true
			PartyState.objectiveProgress += 1
			notifyPlayer(nil, `Puing batu Koridor R06 dibersihkan ({PartyState.objectiveProgress}/2).`, "objective", "sfx_hint_ping")
			if PartyState.objectiveProgress >= 2 then
				completeCurrentObjective(player)
			else
				broadcastState()
			end
		end
		return
	end

	if interactId == "Valves_R08" and objId == "OBJ-07" then
		if not PartyState.objectiveSteps["Valves_R08"] then
			PartyState.objectiveSteps["Valves_R08"] = true
			PartyState.objectiveProgress += 1
			notifyPlayer(nil, `Katup tekanan Pompa Drainase R08 stabil ({PartyState.objectiveProgress}/2).`, "objective", "sfx_hint_ping")
			if PartyState.objectiveProgress >= 2 then
				completeCurrentObjective(player)
			else
				broadcastState()
			end
		end
		return
	end

	if interactId == "Door_ServiceR09" and objId == "OBJ-08" then
		if PartyState.objectiveProgress == 0 then
			PartyState.objectiveProgress = 1
			sendSubtitle("SISTEM", "Langkah kaki berat menjauh di kegelapan Terowongan Servis R09... Kembali ke Mess R03 dan tutup Hari 2!", 5.5, nil, "sfx_jumpscare_sting", nil, "urgent")
			broadcastState()
		end
		return
	end

	if interactId == "Blueprint_R11" and objId == "OBJ-10" then
		if not PartyState.items["Key_ArchiveR11"] then
			notifyPlayer(player, "Ruang Arsip R11 terkunci! Buka Brankas R08 (kode 0417) untuk Kunci R11.", "warn", nil)
			return
		end
		if PartyState.objectiveProgress == 0 then
			PartyState.objectiveProgress = 1
			grantItemsAndLore(nil, { "Lore_Blueprint1988" }, player)
			notifyPlayer(nil, "Cetak Biru 1988 diambil (1/2). Tekan [E] lagi untuk memeriksa Foto Pekerja 1988.", "objective", "sfx_lore_pickup")
			broadcastState()
		else
			completeCurrentObjective(player)
		end
		return
	end

	if interactId == "Crack_SealR13" then
		if objId == "OBJ-16" and PartyState.objectiveProgress == 0 then
			PartyState.objectiveProgress = 1
			sendSubtitle("SISTEM", "Asap hitam mengepul dari retakan Dinding Segel R13! Hindari Penjaga Bayangan dan kembali ke Mess R03!", 5.5, nil, "sfx_jumpscare_sting", nil, "urgent")
			broadcastState()
		elseif objId == "OBJ-21" then
			setR13WallBreached(true)
			completeCurrentObjective(player)
		elseif objId == "OBJ-26" then
			-- Seamless two-press confirm for Normal Ending via SealGate_R13
			interactId = "SealGate_R13"
		else
			notifyPlayer(player, "Dinding beton Segel R13 terasa dingin dan bergetar pelan.", "info", nil)
			return
		end
	end

	if interactId == "SealGate_R13" then
		if objId == "OBJ-26" and not PartyState.r13Sealed then
			if not PartyState.objectiveSteps["ConfirmSealR13"] then
				PartyState.objectiveSteps["ConfirmSealR13"] = true
				openPuzzleUI(player, {
					action = "OpenUI",
					puzzleType = "Choice",
					interactId = "SealGate_R13",
					targetId = "SealGate_R13",
					title = "SEGEL GERBANG R13 (NORMAL ENDING)?",
					promptText = "Menutup Gerbang Baja R13 akan mengunci jalur ke Desa Inunaki dan mengarahkanmu ke NORMAL ENDING (+300 Yen). Pilih BATAL jika ingin membawa 3 Ofuda ke Sumur R19 untuk TRUE / SECRET ENDING.",
					confirmLabel = "SEGEL R13 (NORMAL)",
					cancelLabel = "BATAL (KE SUMUR R19)",
				})
				sendSubtitle("KONFIRMASI NORMAL ENDING", "Pilih konfirmasi pada panel atau tekan [E] sekali lagi untuk menyegel Gerbang R13 (Normal Ending).", 5.5, nil, "sfx_ui_click", player, "urgent")
			else
				PartyState.r13Sealed = true
				setDoorOpenByName("SealGate_NormalEnding", false)
				sendSubtitle("SISTEM", "Gerbang Baja R13 berhasil disegel permanen! Lari ke Kakek Genji di Gerbang R02 untuk melarikan diri!", 6.0, nil, "sfx_ending_chime", nil, "urgent")
				broadcastState()
			end
		end
		return
	end

	if interactId == "Gate_CliffR20" then
		if PartyState.day < 7 or (objId ~= "OBJ-28" and not PartyState.bossSealed) then
			notifyPlayer(player, "Gerbang Tebing Utara R20 terkunci rapat hingga ritual Sumur R19 di Hari 7 selesai.", "warn", nil)
			return
		end
		if not PartyState.items["Key_CliffGateR20"] then
			notifyPlayer(player, "Butuh Kunci Gerbang Tebing R20 dari Kotak Altar Rumah Kepala Desa R18!", "warn", nil)
			return
		end
		if not PartyState.unlockedDoors["Gate_CliffR20"] then
			PartyState.unlockedDoors["Gate_CliffR20"] = true
			setDoorOpenByName("CliffGate_R20", true)
			notifyPlayer(nil, "Gerbang Tebing Utara R20 terbuka! Segera naik Truk Evakuasi!", "objective", "sfx_ending_chime")
			broadcastState()
		else
			-- If player interacts again on gate when already open, also allow boarding truck
			interactId = "Truck_EvacR20"
		end
	end

	if interactId == "Truck_EvacR20" then
		if PartyState.day < 7 or (objId ~= "OBJ-28" and not PartyState.bossSealed) then
			notifyPlayer(player, "Truk Evakuasi Tebing Utara baru siap berangkat setelah ritual Hari 7 selesai!", "warn", nil)
			return
		end
		if not PartyState.unlockedDoors["Gate_CliffR20"] and not PartyState.items["Key_CliffGateR20"] then
			notifyPlayer(player, "Buka Gerbang Tebing Utara R20 dengan Kunci R20 terlebih dahulu!", "warn", nil)
			return
		end
		PartyState.unlockedDoors["Gate_CliffR20"] = true
		setDoorOpenByName("CliffGate_R20", true)

		-- If Rina was rescued and Genji wasn't invited yet, Press 1 invites Kakek Genji + Rina via radio for Secret Ending!
		if PartyState.rinaRescued and not PartyState.genjiInvited then
			PartyState.genjiInvited = true
			sendSubtitle("Kakek Genji (Radio)", "Aku dan Rina sudah naik ke bak Truk Evakuasi! Tekan [E] sekali lagi untuk berangkat menuju fajar (Secret Ending)!", 6.0, nil, "sfx_ending_chime", nil, "urgent")
			notifyPlayer(nil, "Kakek Genji & Rina bergabung di Truk R20! Tekan [E] lagi untuk Secret Ending!", "objective", "sfx_hint_ping")
			broadcastState()
			return
		end

		if PartyState.lore["Lore_Doc1988"] and PartyState.bossSealed and PartyState.rinaRescued and PartyState.genjiInvited then
			triggerEnding("Secret", false)
		elseif PartyState.lore["Lore_Doc1988"] and PartyState.bossSealed then
			triggerEnding("True", false)
		else
			triggerEnding("Normal", false)
		end
		return
	end
end

-- ============================================================================
-- 10. PUZZLE SUBMISSION VALIDATOR (100% SERVER-AUTHORITATIVE)
-- ============================================================================
PuzzleActionRemote.OnServerEvent:Connect(function(player: Player, payload: any)
	if type(payload) ~= "table" or PartyState.endingTriggered then
		return
	end
	if not checkRateLimit(player, "puzzle_submit", 0.3) then
		return
	end

	local action = payload.action
	local interactId = payload.interactId or payload.targetId or payload.puzzleId
	if type(action) ~= "string" or type(interactId) ~= "string" then
		return
	end

	-- Validate proximity to target interactable (unless reading collected Lore or Studio QA test)
	if action ~= "ReadLore" and action ~= "CloseUI" and not IS_STUDIO then
		local targetInst = InteractableRegistry[interactId]
		if targetInst and not isPlayerWithinDistance(player, targetInst, GameData.CONSTANTS.MAX_INTERACT_DISTANCE + 6) then
			PuzzleActionRemote:FireClient(player, {
				action = "Result",
				interactId = interactId,
				targetId = interactId,
				success = false,
				message = "Terlalu jauh dari objek!",
			})
			return
		end
	end

	if action == "SubmitKeypad" then
		local code = tostring(payload.code or "")
		local puz = GameData.PUZZLES[interactId]
		if not puz or puz.type ~= "Keypad" then
			return
		end
		if PartyState.solvedPuzzles[interactId] then
			return
		end

		if code == puz.code then
			PartyState.solvedPuzzles[interactId] = true
			PuzzleActionRemote:FireClient(player, {
				action = "Result",
				interactId = interactId,
				targetId = interactId,
				success = true,
				solved = true,
				message = "KODE BENAR! Kunci terbuka.",
				soundKey = "sfx_hint_ping",
			})

			if interactId == "Safe_PumpRoom" then
				setDoorOpenByName("Door_R11", true)
				if PartyState.objectiveId == "OBJ-09" then
					completeCurrentObjective(player)
				else
					grantItemsAndLore({ "Key_ArchiveR11" }, nil, player)
					broadcastState()
				end
			elseif interactId == "Safe_Archive1988" then
				if PartyState.objectiveId == "OBJ-14" then
					completeCurrentObjective(player)
				else
					grantItemsAndLore({ "Card_SOSVerify" }, { "Lore_ShrineMapR14" }, player)
					broadcastState()
				end
			elseif interactId == "Trunk_OldSedan" then
				grantItemsAndLore({ "Item_Ofuda_1" }, nil, player)
				if PartyState.objectiveId == "OBJ-20" and PartyState.objectiveProgress == 0 then
					PartyState.objectiveProgress = 1
					sendSubtitle("SISTEM", "Jimat Ofuda #1 diamankan! Abaikan panggilan radio palsu Ch-4 dan tidur di Mess R03 (CP-6).", 6.0, nil, "sfx_walkie_static")
				end
				broadcastState()
			end
		else
			PuzzleActionRemote:FireClient(player, {
				action = "Result",
				interactId = interactId,
				targetId = interactId,
				success = false,
				message = "KODE SALAH! Periksa catatan arsip & coba lagi.",
				soundKey = "sfx_ui_click",
			})
		end

	elseif action == "SubmitLevers" and interactId == "Levers_RailSignal" then
		if PartyState.solvedPuzzles["Levers_RailSignal"] then
			return
		end
		local seq = payload.sequence or payload.states
		if type(seq) ~= "table" or #seq ~= 3 then
			return
		end

		local function normalizeLever(v: any): string
			if v == true or v == 1 then
				return "ATAS"
			elseif v == false or v == 0 then
				return "BAWAH"
			end
			local s = string.upper(tostring(v))
			if s == "UP" or s == "ATAS" then
				return "ATAS"
			end
			return "BAWAH"
		end

		local s1, s2, s3 = normalizeLever(seq[1]), normalizeLever(seq[2]), normalizeLever(seq[3])
		if s1 == "ATAS" and s2 == "BAWAH" and s3 == "ATAS" then
			PartyState.solvedPuzzles["Levers_RailSignal"] = true
			PartyState.unlockedDoors["SectorD_Gate"] = true
			setDoorOpenByName("Door_R15", true)
			PuzzleActionRemote:FireClient(player, {
				action = "Result",
				interactId = interactId,
				targetId = interactId,
				success = true,
				solved = true,
				message = "WESEL AKTIF! Gerbang baja menuju Sektor D terbuka.",
				soundKey = "sfx_hint_ping",
			})
			if PartyState.objectiveId == "OBJ-17" then
				completeCurrentObjective(player)
			else
				broadcastState()
			end
		else
			PuzzleActionRemote:FireClient(player, {
				action = "Result",
				interactId = interactId,
				targetId = interactId,
				success = false,
				message = "Kombinasi tuas salah! Coba urutan: ATAS - BAWAH - ATAS.",
				soundKey = "sfx_ui_click",
			})
		end

	elseif action == "SubmitBreakers" and interactId == "Breakers_VaultR15" then
		if PartyState.solvedPuzzles["Breakers_VaultR15"] then
			return
		end
		local seq = payload.sequence or payload.order
		if type(seq) ~= "table" or #seq ~= 3 then
			return
		end

		local n1, n2, n3 = tonumber(seq[1]), tonumber(seq[2]), tonumber(seq[3])
		if n1 == 2 and n2 == 1 and n3 == 3 then
			PartyState.solvedPuzzles["Breakers_VaultR15"] = true
			if PartyState.objectiveId == "OBJ-25" then
				PartyState.objectiveProgress = 3
			end
			PuzzleActionRemote:FireClient(player, {
				action = "Result",
				interactId = interactId,
				targetId = interactId,
				success = true,
				solved = true,
				message = "DAYA GARDU R15 PULIH! (Urutan 2-1-3 terverifikasi)",
				soundKey = "sfx_ending_chime",
			})
			sendSubtitle("SISTEM", "Listrik darurat aktif! Pilih jalur akhirmu: Segel R13 (Normal) atau Ritual Sumur R19 (True/Secret)!", 6.0, nil, "sfx_hint_ping", nil, "urgent")
			if PartyState.objectiveId == "OBJ-25" then
				completeCurrentObjective(player)
			else
				broadcastState()
			end
		else
			-- Wrong sequence resets panel & triggers loud alarm attracting nearby entities!
			local hrp = getCharacterRoot(player)
			if hrp then
				fireSignal({ type = "PlayerNoise", player = player, position = hrp.Position, radius = 65 })
			end
			PuzzleActionRemote:FireClient(player, {
				action = "Result",
				interactId = interactId,
				targetId = interactId,
				success = false,
				message = "URUTAN SALAH! Alarm gardu berbunyi — panel direset (Ikuti Cetak Biru: 2 → 1 → 3).",
				soundKey = "sfx_jumpscare_sting",
			})
		end

	elseif action == "ChooseEndingBranch" then
		local choice = string.lower(tostring(payload.choice or ""))
		if interactId == "SealGate_R13" and PartyState.objectiveId == "OBJ-26" and not PartyState.r13Sealed then
			if choice == "confirm" then
				PartyState.r13Sealed = true
				setDoorOpenByName("SealGate_NormalEnding", false)
				sendSubtitle("SISTEM", "Gerbang Baja R13 berhasil disegel permanen! Lari ke Kakek Genji di Gerbang R02 untuk melarikan diri!", 6.0, nil, "sfx_ending_chime", nil, "urgent")
				broadcastState()
			else
				PartyState.objectiveSteps["ConfirmSealR13"] = nil
				notifyPlayer(player, "Penyegelan R13 dibatalkan. Lanjut ke Sumur R19 dengan 3 Ofuda untuk True/Secret Ending!", "info", nil)
			end
		end

	elseif action == "ReadLore" then
		local loreId = tostring(payload.loreId or interactId)
		local loreDef = GameData.LORE[loreId]
		if loreDef and PartyState.lore[loreId] then
			openPuzzleUI(player, {
				action = "OpenLore",
				puzzleType = "Lore",
				interactId = loreId,
				targetId = loreId,
				loreId = loreDef.id,
				title = loreDef.title,
				date = loreDef.dateLabel,
				dateLabel = loreDef.dateLabel,
				body = loreDef.bodyText,
				bodyText = loreDef.bodyText,
				text = loreDef.bodyText,
			})
		end
	end
end)

-- ============================================================================
-- 11. FREE [H] 3D GOLDEN COMPASS HELPER (10s DURATION, 12s COOLDOWN)
-- ============================================================================
ObjectiveHintRemote.OnServerEvent:Connect(function(player: Player)
	local st = PlayerStates[player.UserId]
	if not st then
		return
	end
	local now = os.clock()
	if now < st.compassCooldownUntil then
		ObjectiveHintRemote:FireClient(player, {
			ok = false,
			cooldownRemaining = math.ceil(st.compassCooldownUntil - now),
		})
		return
	end

	st.compassCooldownUntil = now + GameData.CONSTANTS.COMPASS_COOLDOWN_SEC

	local targetRoom, targetInteractId, hintText = getActiveTargetForCurrentObjective()
	local targetInst = resolveLiveInteractTarget(targetInteractId)
	local targetPos = getInstanceWorldPosition(targetInst) or getRoomPosition(targetRoom)

	local hrp = getCharacterRoot(player)
	local startRoom = if hrp then findNearestRoomId(hrp.Position) else st.currentRoom
	local roomPath = GameData.findRoomPath(startRoom, targetRoom)

	local waypoints: { Vector3 } = {}
	for i, rId in roomPath do
		if i > 1 and i < #roomPath then
			table.insert(waypoints, getRoomPosition(rId) + Vector3.new(0, 2.5, 0))
		end
	end
	table.insert(waypoints, targetPos + Vector3.new(0, 2.5, 0))

	ObjectiveHintRemote:FireClient(player, {
		ok = true,
		objectiveId = PartyState.objectiveId,
		targetRoom = targetRoom,
		targetRoomName = if GameData.ROOMS[targetRoom] then GameData.ROOMS[targetRoom].name else targetRoom,
		targetInteractId = targetInteractId,
		targetPosition = targetPos,
		waypoints = waypoints,
		hintText = hintText,
		duration = GameData.CONSTANTS.COMPASS_DURATION_SEC,
		cooldown = GameData.CONSTANTS.COMPASS_COOLDOWN_SEC,
	})
end)

-- ============================================================================
-- 12. PLAYER ACTIONS, CUTSCENE SKIP & ENDING TELEPORT HANDLERS
-- ============================================================================
local function resetSessionToDay1()
	CutsceneToken += 1
	ActiveCutsceneOnDone = nil
	EndingDecisionInProgress = false
	PartyState.endingTriggered = nil
	PartyState.activeCutscene = nil
	setPlayersInCutscene(false)
	fireSignal({ type = "CutsceneState", active = false })
	PartyState.items = {}
	PartyState.lore = {}
	PartyState.solvedPuzzles = {}
	PartyState.unlockedDoors = {}
	PartyState.rinaRescued = false
	PartyState.rinaEscortingBy = nil
	PartyState.genjiInvited = false
	PartyState.bellRung = false
	PartyState.r13Breached = false
	PartyState.r13Sealed = false
	PartyState.pedestalsPlaced = 0
	PartyState.activatedPedestals = {}
	setPedestalLitState(nil, false)
	setR02BarrierLowered(false)
	PartyState.bossPhase = 1
	PartyState.bossSealed = false
	PartyState.soloReviveUsed = false
	PartyState.startedFromDay1 = true
	PartyState.runStartClock = os.clock()
	EndingRemote:FireAllClients({ action = "HideEnding" })
	advanceToDay(1, false, true)
end

local function executeReturnToLobby()
	notifyPlayer(nil, "Menyimpan progres & kembali ke Lobby Pos Induk...", "info", nil)
	EndingRemote:FireAllClients({
		action = "TeleportStatus",
		status = "Teleporting",
		message = "Menyimpan data & menghubungkan ke Lobby Pos Induk...",
	})
	SessionDataStore.saveAllPlayers(true)
	local ok, err = PrivatePlayTeleport.teleportBackToLobby(Players:GetPlayers(), {
		summary = {
			endingId = PartyState.endingTriggered,
			day = PartyState.day,
			loreCount = countLore(),
		},
	})
	if IS_STUDIO then
		local simMsg = "[Studio Sim] Return-to-Lobby diverifikasi (P1 Public Lobby tanpa ReservedServerId). Data tersimpan."
		notifyPlayer(nil, simMsg, "info", nil)
		EndingRemote:FireAllClients({
			action = "TeleportStatus",
			status = "StudioSim",
			message = simMsg,
		})
	elseif not ok then
		local errMsg = `Gagal teleport ke Lobby: {tostring(err)}. Coba klik lagi.`
		notifyPlayer(nil, errMsg, "warn", nil)
		EndingRemote:FireAllClients({
			action = "TeleportStatus",
			status = "Failed",
			message = errMsg,
		})
	end
end

local function executePlayAgain(leaderPlayer: Player)
	SessionDataStore.saveAllPlayers(false)
	if IS_STUDIO then
		resetSessionToDay1()
		notifyPlayer(nil, "[Studio] Sesi direset ke Hari 1 (OBJ-01).", "info", "sfx_hint_ping")
	else
		notifyPlayer(nil, "Menyiapkan server privat baru untuk shift berikutnya...", "info", nil)
		EndingRemote:FireAllClients({
			action = "TeleportStatus",
			status = "Teleporting",
			message = "Menyiapkan server privat baru untuk shift berikutnya...",
		})
		local ok, err = PrivatePlayTeleport.teleportPartyToPrivatePlay(Players:GetPlayers(), {
			allowStageAdvance = true,
			partyLeaderUserId = leaderPlayer.UserId,
			matchConfig = { startDay = 1 },
		})
		if not ok then
			local errMsg = `Gagal membuka sesi baru: {tostring(err)}`
			notifyPlayer(nil, errMsg, "warn", nil)
			EndingRemote:FireAllClients({
				action = "TeleportStatus",
				status = "Failed",
				message = errMsg,
			})
		end
	end
end

PrivatePlayTeleport.onTeleportInitFailed(function(player: Player, teleportResult: Enum.TeleportResult, errorMessage: string)
	local msg = `Teleport gagal ({teleportResult.Name}): {errorMessage}. Silakan coba lagi.`
	notifyPlayer(player, msg, "warn", nil)
	EndingRemote:FireClient(player, {
		action = "TeleportStatus",
		status = "Failed",
		message = msg,
	})
end)

-- ============================================================================
-- 12A. SERVER-REPLICATED 3D HELD EQUIPMENT PROPS IN CLASSIC R6 RIGHT HAND
-- ============================================================================
local function updateHeldFlashlightVisual(character: Model?, lit: boolean)
	if not character then
		return
	end
	local held = character:FindFirstChild("InunakiHeldItem")
	if not held or held:GetAttribute("Slot") ~= 1 then
		return
	end
	local lens = held:FindFirstChild("FlashlightLens")
	if lens and lens:IsA("BasePart") then
		lens.Material = if lit then Enum.Material.Neon else Enum.Material.Glass
		lens.Color = if lit then Color3.fromRGB(255, 236, 178) else Color3.fromRGB(58, 64, 70)
		local sp = lens:FindFirstChild("HeldSpotLight")
		if sp and sp:IsA("SpotLight") then
			sp.Enabled = lit
		end
		local pl = lens:FindFirstChild("HeldPointLight")
		if pl and pl:IsA("PointLight") then
			pl.Enabled = lit
		end
	end
end

local function clearHeldItem(character: Model?)
	if not character then
		return
	end
	local old = character:FindFirstChild("InunakiHeldItem")
	if old then
		old:Destroy()
	end
end

local function getActiveKeyKindForHand(): (string, string)
	if PartyState.items["Key_CliffGateR20"] then
		return "key", "Kunci Gerbang Tebing R20"
	elseif PartyState.lore["Lore_Doc1988"] then
		return "doc", "Dokumen Tragedi 1988"
	elseif PartyState.items["Key_BunkerR16"] then
		return "key", "Kunci Bunker Isolasi R16"
	elseif PartyState.items["Card_SOSVerify"] then
		return "card", "Kartu Verifikasi SOS R07"
	elseif PartyState.items["Key_ArchiveR11"] then
		return "key", "Kunci Ruang Arsip R11"
	end
	return "none", ""
end

local function equipSlotForPlayer(player: Player, requestedSlot: number)
	local st = PlayerStates[player.UserId]
	if not st then
		return
	end
	local char = player.Character
	local rightArm = if char then (char:FindFirstChild("Right Arm") or char:FindFirstChild("RightHand")) else nil
	local slot = math.clamp(math.floor(requestedSlot), 0, 4)

	-- Validate item ownership for Slot 3 (Ofuda) and Slot 4 (Key/Card/Lore)
	if slot == 3 and countOfuda() <= 0 then
		notifyPlayer(player, "Kamu belum memiliki Jimat Ofuda (cari di R12, R14, R16).", "info", "sfx_ui_click")
		return
	elseif slot == 4 then
		local kKind = getActiveKeyKindForHand()
		if kKind == "none" then
			notifyPlayer(player, "Belum ada item kunci / dokumen yang terkumpul di slot 4.", "info", "sfx_ui_click")
			return
		end
	end

	clearHeldItem(char)
	st.equippedSlot = slot
	player:SetAttribute("Inunaki_EquippedSlot", slot)

	-- Putting Senter away turns beam off cleanly
	if slot ~= 1 and st.flashlightOn then
		st.flashlightOn = false
		player:SetAttribute("FlashlightOn", false)
		player:SetAttribute("Inunaki_FlashlightOn", false)
	end

	if slot == 0 or not char or not rightArm or not rightArm:IsA("BasePart") then
		broadcastState()
		return
	end

	local model = Instance.new("Model")
	model.Name = "InunakiHeldItem"
	model:SetAttribute("Slot", slot)
	model.Parent = char

	local function addPart(name: string, size: Vector3, localCF: CFrame, col: Color3, mat: Enum.Material, shape: Enum.PartType?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = col
		p.Material = mat
		if shape then
			p.Shape = shape
		end
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		p.CFrame = rightArm.CFrame * localCF
		p.Parent = model
		local w = Instance.new("WeldConstraint")
		w.Part0 = rightArm
		w.Part1 = p
		w.Parent = p
		return p
	end

	if slot == 1 then
		-- When R6 Right Shoulder is raised +82° forward, Right Arm local -Y points STRAIGHT FORWARD and -Z points UP!
		addPart("FlashlightBody", Vector3.new(1.35, 0.34, 0.34), CFrame.new(0, -1.25, -0.14) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(218, 158, 36), Enum.Material.Metal, Enum.PartType.Cylinder)
		addPart("FlashlightGrip", Vector3.new(0.46, 0.38, 0.38), CFrame.new(0, -0.95, -0.14) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(28, 30, 34), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		addPart("FlashlightBezel", Vector3.new(0.32, 0.50, 0.50), CFrame.new(0, -1.80, -0.14) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(36, 38, 42), Enum.Material.Metal, Enum.PartType.Cylinder)
		local lens = addPart("FlashlightLens", Vector3.new(0.10, 0.42, 0.42), CFrame.new(0, -1.96, -0.14) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(58, 64, 70), Enum.Material.Glass, Enum.PartType.Cylinder)
		local sp = Instance.new("SpotLight")
		sp.Name = "HeldSpotLight"
		sp.Face = Enum.NormalId.Left
		sp.Color = Color3.fromRGB(255, 232, 186)
		sp.Range = 54
		sp.Angle = 56
		sp.Brightness = 2.6
		sp.Shadows = true
		sp.Enabled = false
		sp.Parent = lens
		local pl = Instance.new("PointLight")
		pl.Name = "HeldPointLight"
		pl.Color = Color3.fromRGB(255, 214, 152)
		pl.Range = 10
		pl.Brightness = 0.5
		pl.Enabled = false
		pl.Parent = lens
		updateHeldFlashlightVisual(char, st.flashlightOn)
	elseif slot == 2 then
		-- 1988 Guard Walkie-Talkie Ch-4 held upright in raised R6 Right Hand (rot -82° X aligns local Y upright!)
		local up = CFrame.new(0, -1.15, -0.22) * CFrame.Angles(math.rad(-82), 0, 0)
		addPart("WalkieBody", Vector3.new(0.42, 0.92, 0.28), up, Color3.fromRGB(40, 44, 48), Enum.Material.Plastic)
		addPart("WalkieAntenna", Vector3.new(0.06, 0.95, 0.06), up * CFrame.new(0.14, 0.85, 0), Color3.fromRGB(24, 24, 28), Enum.Material.Metal)
		addPart("WalkieLED", Vector3.new(0.10, 0.10, 0.06), up * CFrame.new(-0.10, 0.30, -0.14), Color3.fromRGB(76, 232, 118), Enum.Material.Neon)
		addPart("WalkieGrille", Vector3.new(0.32, 0.30, 0.04), up * CFrame.new(0, -0.12, -0.14), Color3.fromRGB(24, 26, 28), Enum.Material.Metal)
	elseif slot == 3 then
		-- Shinto Ofuda Talisman held upright facing forward
		local up = CFrame.new(0, -1.25, -0.24) * CFrame.Angles(math.rad(-76), 0, 0)
		local paper = addPart("OfudaPaper", Vector3.new(0.48, 1.05, 0.04), up, Color3.fromRGB(238, 222, 182), Enum.Material.SmoothPlastic)
		addPart("OfudaInk", Vector3.new(0.12, 0.62, 0.05), up * CFrame.new(0, 0.05, -0.01), Color3.fromRGB(36, 28, 24), Enum.Material.SmoothPlastic)
		addPart("OfudaSeal", Vector3.new(0.20, 0.20, 0.055), up * CFrame.new(0, -0.32, -0.01), Color3.fromRGB(214, 46, 40), Enum.Material.Neon)
		local glow = Instance.new("PointLight")
		glow.Color = Color3.fromRGB(255, 210, 115)
		glow.Range = 8
		glow.Brightness = 0.85
		glow.Parent = paper
	elseif slot == 4 then
		local kKind = getActiveKeyKindForHand()
		local up = CFrame.new(0, -1.18, -0.20) * CFrame.Angles(math.rad(-82), 0, 0)
		if kKind == "card" then
			addPart("SOSCard", Vector3.new(0.75, 0.50, 0.04), up, Color3.fromRGB(228, 222, 206), Enum.Material.SmoothPlastic)
			addPart("SOSStripe", Vector3.new(0.75, 0.14, 0.045), up * CFrame.new(0, 0.16, -0.01), Color3.fromRGB(196, 44, 40), Enum.Material.SmoothPlastic)
		elseif kKind == "doc" then
			addPart("DocFolder", Vector3.new(0.76, 0.96, 0.10), up, Color3.fromRGB(182, 148, 96), Enum.Material.Fabric)
			addPart("DocStamp", Vector3.new(0.42, 0.14, 0.11), up * CFrame.new(0, 0.08, -0.01) * CFrame.Angles(0, 0, math.rad(12)), Color3.fromRGB(192, 42, 38), Enum.Material.SmoothPlastic)
		else
			-- Heavy Brass Key pointing straight forward out of raised hand
			addPart("KeyBow", Vector3.new(0.36, 0.36, 0.08), up * CFrame.new(0, 0, 0.18), Color3.fromRGB(224, 176, 74), Enum.Material.Metal)
			addPart("KeyBlade", Vector3.new(0.10, 0.12, 0.72), up * CFrame.new(0, 0, -0.32), Color3.fromRGB(224, 176, 74), Enum.Material.Metal)
			addPart("KeyBit1", Vector3.new(0.10, 0.22, 0.09), up * CFrame.new(0, -0.14, -0.56), Color3.fromRGB(204, 154, 58), Enum.Material.Metal)
			addPart("KeyBit2", Vector3.new(0.10, 0.16, 0.09), up * CFrame.new(0, -0.11, -0.40), Color3.fromRGB(204, 154, 58), Enum.Material.Metal)
		end
	end

	broadcastState()
end

PlayerActionRemote.OnServerEvent:Connect(function(player: Player, payload: any)
	if type(payload) ~= "table" then
		return
	end
	local st = PlayerStates[player.UserId]
	if not st then
		return
	end

	local action = payload.action
	if action == "EquipSlot" then
		if st.isDowned or PartyState.endingTriggered then
			return
		end
		if not checkRateLimit(player, "equip_slot", 0.12) then
			return
		end
		local slot = tonumber(payload.slot) or 0
		equipSlotForPlayer(player, slot)

	elseif action == "UseEquippedItem" then
		if st.isDowned or PartyState.endingTriggered or PartyState.activeCutscene then
			return
		end
		if not checkRateLimit(player, "use_item", 0.5) then
			return
		end
		local slot = st.equippedSlot
		if slot == 2 then
			-- Walkie-Talkie Ch-4 quick shift status check
			local obj = GameData.getObjective(PartyState.objectiveId)
			local msg = if obj then obj.hintText else "Saluran 4 aktif. Tetap waspada di Terowongan Inunaki."
			sendSubtitle("Mandor Kenji (Walkie Ch-4)", msg, 5.0, nil, "sfx_walkie_static", player)
		elseif slot == 3 then
			if countOfuda() <= 0 then
				notifyPlayer(player, "Kamu belum memiliki Jimat Ofuda.", "info", nil)
				return
			end
			if not checkRateLimit(player, "ofuda_ward", 20.0) then
				notifyPlayer(player, "Energi Jimat Ofuda sedang mengisi ulang (cooldown 20 dtk)...", "info", "sfx_ui_click")
				return
			end
			local hrp = getCharacterRoot(player)
			fireSignal({
				type = "StunPenjagaBayangan",
				duration = 6.0,
				position = if hrp then hrp.Position else Vector3.zero,
			})
			sendSubtitle("JIMAT OFUDA", "Cahaya emas Jimat Ofuda memancar! Penjaga Bayangan terhenti sementara!", 4.5, nil, "sfx_ending_chime", player)
			notifyPlayer(player, "Jimat Ofuda diaktifkan! (Stun 6 dtk · Cooldown 20 dtk)", "objective", "sfx_ending_chime")
		elseif slot == 4 then
			local kKind, kLabel = getActiveKeyKindForHand()
			if kKind == "doc" and GameData.LORE.Lore_Doc1988 then
				local loreDef = GameData.LORE.Lore_Doc1988
				openPuzzleUI(player, {
					action = "OpenLore",
					puzzleType = "Lore",
					interactId = "Lore_Doc1988",
					targetId = "Lore_Doc1988",
					loreId = loreDef.id,
					title = loreDef.title,
					date = loreDef.dateLabel,
					dateLabel = loreDef.dateLabel,
					body = loreDef.bodyText,
					bodyText = loreDef.bodyText,
					text = loreDef.bodyText,
				})
			elseif kKind ~= "none" then
				notifyPlayer(player, `Memegang: {kLabel}. Dekati pintu/objek terkait lalu tekan [E].`, "info", "sfx_ui_click")
			end
		end

	elseif action == "FlashlightToggle" then
		if not checkRateLimit(player, "flashlight", 0.15) then
			return
		end
		st.flashlightOn = payload.enabled == true
		-- Auto-equip Senter into hand if player turns flashlight ON via [F] while empty-handed or holding another item
		if st.flashlightOn and st.equippedSlot ~= 1 then
			equipSlotForPlayer(player, 1)
		end
		player:SetAttribute("FlashlightOn", st.flashlightOn)
		player:SetAttribute("Inunaki_FlashlightOn", st.flashlightOn)
		updateHeldFlashlightVisual(player.Character, st.flashlightOn)
		if st.flashlightOn then
			local hrp = getCharacterRoot(player)
			if hrp then
				fireSignal({
					type = "PlayerNoise",
					player = player,
					position = hrp.Position,
					radius = GameData.CONSTANTS.FLASHLIGHT_NOISE_RADIUS,
				})
			end
		end
		broadcastState()

	elseif action == "SprintState" then
		if st.isDowned or st.isHidden then
			return
		end
		local sprinting = payload.sprinting == true
		st.isSprinting = sprinting
		local hum = getCharacterHumanoid(player)
		if hum then
			hum.WalkSpeed = if sprinting
				then GameData.CONSTANTS.SPRINT_WALKSPEED
				elseif st.isCrouching then GameData.CONSTANTS.CROUCH_WALKSPEED
				else GameData.CONSTANTS.DEFAULT_WALKSPEED
		end
		if sprinting and checkRateLimit(player, "sprint_noise", 0.75) then
			local hrp = getCharacterRoot(player)
			if hrp then
				fireSignal({
					type = "PlayerNoise",
					player = player,
					position = hrp.Position,
					radius = GameData.CONSTANTS.SPRINT_NOISE_RADIUS,
				})
			end
		end

	elseif action == "CrouchState" then
		if st.isDowned then
			return
		end
		if st.isHidden then
			exitHiding(player)
			return
		end
		st.isCrouching = payload.crouching == true
		local hum = getCharacterHumanoid(player)
		if hum then
			hum.WalkSpeed = if st.isCrouching then GameData.CONSTANTS.CROUCH_WALKSPEED else GameData.CONSTANTS.DEFAULT_WALKSPEED
		end

	elseif action == "Noise" then
		if not checkRateLimit(player, "noise_emit", 0.6) then
			return
		end
		local radius = math.clamp(tonumber(payload.radius) or 28, 8, 70)
		local hrp = getCharacterRoot(player)
		if hrp then
			fireSignal({
				type = "PlayerNoise",
				player = player,
				position = hrp.Position,
				radius = radius,
			})
		end

	elseif action == "ToggleHide" then
		if not checkRateLimit(player, "toggle_hide", 0.35) then
			return
		end
		if st.isHidden then
			exitHiding(player)
		else
			-- Find nearest tagged HidingSpot within 10 studs
			local hrp = getCharacterRoot(player)
			if hrp then
				local bestSpot: Instance? = nil
				local bestDist = 11
				for _, spot in CollectionService:GetTagged("HidingSpot") do
					local pos = getInstanceWorldPosition(spot)
					if pos then
						local d = (hrp.Position - pos).Magnitude
						if d < bestDist then
							bestDist = d
							bestSpot = spot
						end
					end
				end
				if bestSpot then
					toggleHiding(player, bestSpot)
				end
			end
		end

	elseif action == "ReviveStart" then
		if st.isDowned or st.isHidden or PartyState.endingTriggered then
			return
		end
		local targetUid = tonumber(payload.targetUserId)
		if not targetUid or targetUid == player.UserId then
			return
		end
		local targetPlayer = Players:GetPlayerByUserId(targetUid)
		local targetSt = PlayerStates[targetUid]
		if not targetPlayer or not targetSt or not targetSt.isDowned then
			return
		end
		local rHrp = getCharacterRoot(player)
		local tHrp = getCharacterRoot(targetPlayer)
		if not rHrp or not tHrp or (rHrp.Position - tHrp.Position).Magnitude > (GameData.CONSTANTS.COOP_REVIVE_RANGE + 2) then
			return
		end
		targetSt.revivedBy = player.UserId
		targetSt.reviveStartedAt = os.clock()
		targetSt.reviveProgress = 0
		broadcastState()

	elseif action == "ReviveCancel" then
		local targetUid = tonumber(payload.targetUserId)
		for uid, otherSt in PlayerStates do
			if otherSt.revivedBy == player.UserId and (not targetUid or uid == targetUid) then
				otherSt.revivedBy = nil
				otherSt.reviveStartedAt = nil
				otherSt.reviveProgress = 0
			end
		end
		broadcastState()

	elseif action == "ReviveComplete" then
		if st.isDowned or st.isHidden or PartyState.endingTriggered then
			return
		end
		local targetUid = tonumber(payload.targetUserId)
		if not targetUid or targetUid == player.UserId then
			return
		end
		local targetPlayer = Players:GetPlayerByUserId(targetUid)
		local targetSt = PlayerStates[targetUid]
		if not targetPlayer or not targetSt or not targetSt.isDowned then
			return
		end
		if targetSt.revivedBy ~= player.UserId or not targetSt.reviveStartedAt then
			return
		end
		if (os.clock() - targetSt.reviveStartedAt) < (GameData.CONSTANTS.COOP_REVIVE_HOLD_SEC - 0.35) then
			return
		end
		local rHrp = getCharacterRoot(player)
		local tHrp = getCharacterRoot(targetPlayer)
		if not rHrp or not tHrp or (rHrp.Position - tHrp.Position).Magnitude > (GameData.CONSTANTS.COOP_REVIVE_RANGE + 2) then
			return
		end
		clearDownedState(targetPlayer, 55)
		notifyPlayer(nil, `{player.DisplayName} berhasil menolong {targetPlayer.DisplayName}!`, "info", "sfx_hint_ping")

	elseif action == "UpdateSettings" then
		local patch = if type(payload.settings) == "table" then payload.settings else payload
		SessionDataStore.updateSettings(player, patch)

	elseif action == "ReturnToLobby" or action == "ReturnLobby" or action == "PlayAgain" then
		-- Forwarded cleanly if client uses PlayerAction as fallback alongside EndingEvent
		if checkRateLimit(player, "ending_action", 1.5) then
			if action == "PlayAgain" then
				executePlayAgain(player)
			else
				executeReturnToLobby()
			end
		end
	end
end)

CutsceneRemote.OnServerEvent:Connect(function(_player: Player, payload: any)
	if type(payload) ~= "table" then
		return
	end
	if (payload.action == "Skip" or payload.action == "Finished") and PartyState.activeCutscene then
		-- Invoke ActiveCutsceneOnDone cleanly so skipping CS-02/CS-03/CS-04 NEVER soft-locks progression or Ending overlay!
		finishActiveCutscene(nil)
	end
end)

EndingRemote.OnServerEvent:Connect(function(player: Player, payload: any)
	if type(payload) ~= "table" then
		return
	end
	if not checkRateLimit(player, "ending_action", 1.5) then
		return
	end

	local action = payload.action
	if action == "ReturnLobby" or action == "ReturnToLobby" then
		executeReturnToLobby()
	elseif action == "PlayAgain" then
		executePlayAgain(player)
	end
end)

GetInitialStateRemote.OnServerInvoke = function(player: Player)
	local profile = SessionDataStore.getClientProfileSnapshot(player)
	local snap = buildStateSnapshot()
	-- Return flat snapshot fields at top level (HUDController) PLUS nested `state` & `profile`
	local result: { [string]: any } = table.clone(snap)
	result.state = snap
	result.profile = profile
	result.isStudio = IS_STUDIO
	result.placeRole = "PLAY"
	result.gameDataSummary = {
		totalObjectives = #GameData.OBJECTIVE_ORDER,
		totalDays = 7,
		compassDuration = GameData.CONSTANTS.COMPASS_DURATION_SEC,
		compassCooldown = GameData.CONSTANTS.COMPASS_COOLDOWN_SEC,
	}
	return result
end

-- ============================================================================
-- 13. WORLD DISCOVERY, PROMPT WIRING & AUXILIARY ANCHOR ENSURE
-- ============================================================================
local KNOWN_INTERACT_IDS: { [string]: boolean } = {
	Radio_ShiftDesk = true,
	Bed_AdvanceDay = true,
	Gen_MainDiesel = true,
	Safe_PumpRoom = true,
	Safe_Archive1988 = true,
	Phone_SOSBooth = true,
	Levers_RailSignal = true,
	Trunk_OldSedan = true,
	Box_ShrineOffering = true,
	Tray_MedicalCassette = true,
	Breakers_VaultR15 = true,
	Box_HeadmanAltar = true,
	Pedestals_WellR19 = true,
	NPC_KakekGenji = true,
	NPC_TurisRina = true,
	-- WorldManifest.SpecialProps exact names
	CCTV_01 = true,
	Panel_B1 = true,
	Rubble_1 = true,
	Rubble_2 = true,
	Rubble_3 = true,
	Valve_1 = true,
	Valve_2 = true,
	Door_R11 = true,
	Door_R15 = true,
	Door_R16 = true,
	SealWall_Breakable = true,
	SealGate_NormalEnding = true,
	Bell_ShrineR14 = true,
	Well_Center = true,
	CliffGate_R20 = true,
	EvacTruck_R20 = true,
	-- WorldManifest.Clues exact names
	Clue_Diary0417 = true,
	Clue_RailSchedule = true,
	Clue_Photo1988 = true,
	Clue_Substation213 = true,
	Clue_ShrineTorii = true,
	Clue_WellRitual = true,
	-- Canonical aliases / missing auxiliary interactables
	CCTV_PanelR05 = true,
	Panel_B1_R06 = true,
	Debris_R06 = true,
	Valves_R08 = true,
	Door_ServiceR09 = true,
	Blueprint_R11 = true,
	Crack_SealR13 = true,
	SealGate_R13 = true,
	Gate_CliffR20 = true,
	Truck_EvacR20 = true,
}

local SPECIAL_PROP_ALIASES: { [string]: string } = {
	CCTV_01 = "CCTV_PanelR05",
	Panel_B1 = "Panel_B1_R06",
	Rubble_1 = "Debris_R06",
	Valve_1 = "Valves_R08",
	Clue_Substation213 = "Blueprint_R11",
	SealWall_Breakable = "Crack_SealR13",
	SealGate_NormalEnding = "SealGate_R13",
	Well_Center = "Pedestals_WellR19",
	CliffGate_R20 = "Gate_CliffR20",
	EvacTruck_R20 = "Truck_EvacR20",
}

local PROMPT_LABELS: { [string]: { action: string, object: string } } = {
	Radio_ShiftDesk = { action = "Gunakan Radio", object = "Radio Meja Shift" },
	Bed_AdvanceDay = { action = "Istirahat & Simpan Hari", object = "Ranjang Petugas" },
	Gen_MainDiesel = { action = "Isi BBM / Pasang Sekering", object = "Generator Diesel Utama" },
	Safe_PumpRoom = { action = "Buka Keypad Brankas", object = "Brankas Ruang Pompa" },
	Safe_Archive1988 = { action = "Buka Brankas Arsip", object = "Brankas Arsip 1988" },
	Phone_SOSBooth = { action = "Verifikasi & Angkat SOS", object = "Telepon Darurat SOS" },
	Levers_RailSignal = { action = "Tarik Tuas", object = "Panel 3 Tuas Sinyal Rel" },
	Trunk_OldSedan = { action = "Buka Kunci Bagasi", object = "Bagasi Mobil Sedan Tua" },
	Box_ShrineOffering = { action = "Ambil Jimat & Kunci", object = "Kotak Persembahan Kuil" },
	Tray_MedicalCassette = { action = "Putar Kaset & Ambil Jimat", object = "Troli Kaset & Jimat Medis" },
	Breakers_VaultR15 = { action = "Tarik Sakelar Daya", object = "Panel 3 Sakelar Gardu" },
	Box_HeadmanAltar = { action = "Ambil Dokumen & Kunci", object = "Kotak Altar Kepala Desa" },
	Pedestals_WellR19 = { action = "Pasang Segel Ritual", object = "4 Alas Segel Sumur Inunaki" },
	CCTV_01 = { action = "Inspeksi CCTV-01", object = "Kamera Mulut Terowongan" },
	Panel_B1 = { action = "Catat Plat Kendaraan", object = "Panel Listrik B1 (R06)" },
	Rubble_1 = { action = "Singkirkan Puing", object = "Longsoran Batu R06" },
	Rubble_2 = { action = "Singkirkan Puing", object = "Longsoran Batu R06" },
	Rubble_3 = { action = "Singkirkan Puing", object = "Longsoran Batu R06" },
	Valve_1 = { action = "Putar Katup", object = "Katup Drainase #1" },
	Valve_2 = { action = "Putar Katup", object = "Katup Drainase #2" },
	Door_R11 = { action = "Buka Pintu Arsip", object = "Pintu Ruang Arsip 1988" },
	Door_R15 = { action = "Buka Gerbang Gardu", object = "Gerbang Gardu Listrik R15" },
	Door_R16 = { action = "Buka Bunker Isolasi", object = "Pintu Bunker Medis R16" },
	SealWall_Breakable = { action = "Periksa Dinding Segel", object = "Dinding Beton Segel R13" },
	SealGate_NormalEnding = { action = "Segel Gerbang Baja", object = "Panel Segel R13 (Normal Ending)" },
	Bell_ShrineR14 = { action = "Bunyikan Lonceng Suci", object = "Lonceng Kuil Shinto R14" },
	Well_Center = { action = "Lakukan Ritual Segel", object = "Sumur Batu Inunaki R19" },
	CliffGate_R20 = { action = "Buka Gerbang Tebing", object = "Gerbang Tebing Utara R20" },
	EvacTruck_R20 = { action = "Naik Truk Evakuasi", object = "Truk Evakuasi Fajar R20" },
	Clue_Diary0417 = { action = "Baca Buku Harian", object = "Buku Harian Petugas R03" },
	Clue_RailSchedule = { action = "Baca Jadwal Rel", object = "Buku Jadwal Pos Sinyal R10" },
	Clue_Photo1988 = { action = "Periksa Foto 1988", object = "Foto Pekerja Hilang 1988" },
	Clue_Substation213 = { action = "Baca Cetak Biru", object = "Cetak Biru Gardu Listrik R15" },
	Clue_ShrineTorii = { action = "Baca Prasasti Kuil", object = "Prasasti Kuil Shinto R14" },
	Clue_WellRitual = { action = "Baca Prasasti Sumur", object = "Prasasti Ritual Sumur R19" },
	NPC_KakekGenji = { action = "Bicara", object = "Kakek Genji" },
	NPC_TurisRina = { action = "Bicara", object = "Turis Rina" },
}

local AUXILIARY_SPECS = {
	{ id = "CCTV_PanelR05", room = "R05", label = "Inspeksi CCTV-01", objText = "Panel CCTV R05", offset = Vector3.new(6, 2, 0) },
	{ id = "Panel_B1_R06", room = "R06", label = "Catat Plat Kendaraan", objText = "Panel B1 Koridor R06", offset = Vector3.new(-6, 2, 0) },
	{ id = "Debris_R06", room = "R06", label = "Bersihkan Puing Batu", objText = "Longsoran Puing R06", offset = Vector3.new(6, 1.5, -8) },
	{ id = "Valves_R08", room = "R08", label = "Putar Katup Drainase", objText = "Katup Pompa R08", offset = Vector3.new(-6, 2, 4) },
	{ id = "Door_ServiceR09", room = "R09", label = "Selidiki Pintu SERVIS", objText = "Pintu Terowongan Servis R09", offset = Vector3.new(0, 2.5, 6) },
	{ id = "Blueprint_R11", room = "R11", label = "Periksa Arsip 1988", objText = "Meja Cetak Biru & Foto 1988", offset = Vector3.new(-6, 2, 0) },
	{ id = "Crack_SealR13", room = "R13", label = "Periksa Retakan Segel", objText = "Dinding Beton Segel R13", offset = Vector3.new(0, 2.5, -6) },
	{ id = "SealGate_R13", room = "R13", label = "Segel Gerbang Baja R13", objText = "Panel Segel Normal Ending", offset = Vector3.new(8, 2.5, -4) },
	{ id = "Gate_CliffR20", room = "R20", label = "Buka Gerbang Tebing R20", objText = "Gerbang Baja Tebing Utara", offset = Vector3.new(0, 3, 8) },
	{ id = "Truck_EvacR20", room = "R20", label = "Naik Truk Evakuasi", objText = "Truk Evakuasi Tebing Utara", offset = Vector3.new(0, 3, -8) },
}

local function resolveInteractId(inst: Instance): string?
	local cursor: Instance? = inst
	while cursor and cursor ~= Workspace do
		local attr = cursor:GetAttribute("InteractId")
		if type(attr) == "string" and attr ~= "" then
			return attr
		end
		if KNOWN_INTERACT_IDS[cursor.Name] then
			return cursor.Name
		end
		cursor = cursor.Parent
	end
	return nil
end

local function wireProximityPrompt(prompt: ProximityPrompt)
	if ConnectedPrompts[prompt] then
		return
	end
	if prompt.Name == "RevivePrompt" then
		return
	end

	-- Check if HidingSpot
	local cursor: Instance? = prompt.Parent
	local hidingSpot: Instance? = nil
	while cursor and cursor ~= Workspace do
		if CollectionService:HasTag(cursor, "HidingSpot") or (cursor.Parent and cursor.Parent.Name == "HidingSpots") then
			hidingSpot = cursor
			break
		end
		cursor = cursor.Parent
	end

	if hidingSpot then
		ConnectedPrompts[prompt] = true
		prompt.Triggered:Connect(function(player: Player)
			toggleHiding(player, hidingSpot)
		end)
		return
	end

	local interactId = resolveInteractId(prompt)
	if interactId then
		ConnectedPrompts[prompt] = true
		if not InteractableRegistry[interactId] then
			InteractableRegistry[interactId] = prompt.Parent or prompt
		end
		local alias = SPECIAL_PROP_ALIASES[interactId]
		if alias and not InteractableRegistry[alias] then
			InteractableRegistry[alias] = prompt.Parent or prompt
		end
		prompt.Triggered:Connect(function(player: Player)
			handleInteractable(player, interactId, prompt.Parent)
		end)
	end
end

local function findReachablePromptHost(inst: Instance): BasePart?
	if inst:IsA("BasePart") then
		return inst
	end
	local bestPart: BasePart? = nil
	local bestScore = math.huge
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then
			-- Prefer parts near player torso height (Y ~= 3..6) so tall models like CCTV_01 pole remain effortlessly reachable
			local score = math.abs(d.Position.Y - 4.0)
			if score < bestScore then
				bestScore = score
				bestPart = d
			end
		end
	end
	return bestPart
end

local function ensurePromptOnInstance(inst: Instance, actionText: string, objectText: string, interactId: string)
	if not InteractableRegistry[interactId] then
		InteractableRegistry[interactId] = inst
	end
	local alias = SPECIAL_PROP_ALIASES[interactId]
	if alias and not InteractableRegistry[alias] then
		InteractableRegistry[alias] = inst
	end
	inst:SetAttribute("InteractId", interactId)
	local labelDef = PROMPT_LABELS[interactId]
	local cleanAction = if labelDef then labelDef.action else actionText
	local cleanObject = if labelDef then labelDef.object else objectText

	local existingPrompt = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
	if existingPrompt then
		-- Clean up any raw snake_case key names inside pre-placed world door prompts
		if labelDef and (string.find(existingPrompt.ActionText, "Key_") or string.find(existingPrompt.ActionText, "(None)")) then
			existingPrompt.ActionText = cleanAction
			existingPrompt.ObjectText = cleanObject
		end
		wireProximityPrompt(existingPrompt)
		return
	end

	local hostPart = findReachablePromptHost(inst)
	if not hostPart then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "InteractPrompt"
	prompt.ActionText = cleanAction
	prompt.ObjectText = cleanObject
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.RequiresLineOfSight = false
	prompt.Parent = hostPart
	wireProximityPrompt(prompt)
end

local function scanAndWireWorld()
	local complex = Workspace:FindFirstChild("InunakiComplex")
	if not complex then
		return
	end

	-- Cache RoomAnchors & tag all HidingSpots inside every room
	local roomsFolder = complex:FindFirstChild("Rooms")
	if roomsFolder then
		for _, roomObj in roomsFolder:GetChildren() do
			if GameData.ROOMS[roomObj.Name] then
				local anchor = roomObj:FindFirstChild("RoomAnchor", true)
				local pos = getInstanceWorldPosition(anchor) or getInstanceWorldPosition(roomObj)
				if pos then
					RoomAnchorRegistry[roomObj.Name] = pos
				end
			end
			local hidesFolder = roomObj:FindFirstChild("HidingSpots")
			if hidesFolder then
				for _, spot in hidesFolder:GetChildren() do
					if not CollectionService:HasTag(spot, "HidingSpot") then
						CollectionService:AddTag(spot, "HidingSpot")
					end
				end
			end
		end
	end

	-- Wire all existing ProximityPrompts & tagged HidingSpots
	for _, desc in complex:GetDescendants() do
		if desc:IsA("ProximityPrompt") then
			wireProximityPrompt(desc)
		elseif desc:IsA("Model") or desc:IsA("BasePart") then
			local attrId = desc:GetAttribute("InteractId")
			if type(attrId) == "string" and attrId ~= "" then
				InteractableRegistry[attrId] = desc
				local lbl = PROMPT_LABELS[attrId]
				ensurePromptOnInstance(
					desc,
					if lbl then lbl.action else "Interaksi",
					if lbl then lbl.object else desc.Name,
					attrId
				)
			elseif KNOWN_INTERACT_IDS[desc.Name] then
				InteractableRegistry[desc.Name] = desc
				local lbl = PROMPT_LABELS[desc.Name]
				ensurePromptOnInstance(
					desc,
					if lbl then lbl.action else "Interaksi",
					if lbl then lbl.object else desc.Name,
					desc.Name
				)
			end
		end
	end

	for _, spot in CollectionService:GetTagged("HidingSpot") do
		local prompt = spot:FindFirstChildWhichIsA("ProximityPrompt", true)
		if prompt then
			wireProximityPrompt(prompt)
		else
			local part = if spot:IsA("BasePart") then spot else spot:FindFirstChildWhichIsA("BasePart", true)
			if part then
				local p = Instance.new("ProximityPrompt")
				p.Name = "HidePrompt"
				p.ActionText = "Sembunyi"
				p.ObjectText = spot.Name
				p.HoldDuration = 0
				p.MaxActivationDistance = 9
				p.KeyboardKeyCode = Enum.KeyCode.E
				p.RequiresLineOfSight = false
				p.Parent = part
				wireProximityPrompt(p)
			end
		end
	end

	-- Ensure every auxiliary objective interactable exists so ZERO objectives can ever soft-lock
	local auxFolder = ensureFolder(complex, "ServerObjectiveAnchors")
	for _, spec in AUXILIARY_SPECS do
		if not InteractableRegistry[spec.id] then
			local existing = auxFolder:FindFirstChild(spec.id)
			if existing and existing:IsA("BasePart") then
				ensurePromptOnInstance(existing, spec.label, spec.objText, spec.id)
			else
				local basePos = getRoomPosition(spec.room)
				local marker = Instance.new("Part")
				marker.Name = spec.id
				marker.Size = Vector3.new(2.2, 2.2, 2.2)
				marker.Anchored = true
				marker.CanCollide = false
				marker.Material = Enum.Material.Neon
				marker.Color = Color3.fromRGB(230, 170, 55)
				marker.Transparency = 0.65
				marker.CFrame = CFrame.new(basePos + spec.offset)
				marker:SetAttribute("InteractId", spec.id)
				marker.Parent = auxFolder
				ensurePromptOnInstance(marker, spec.label, spec.objText, spec.id)
			end
		end
	end
end

-- Watch for late-spawned NPCs/Entities/Interactables
Workspace.DescendantAdded:Connect(function(desc: Instance)
	if desc:IsA("ProximityPrompt") then
		task.defer(wireProximityPrompt, desc)
	elseif desc.Name == "NPC_KakekGenji" or desc.Name == "NPC_TurisRina" then
		task.defer(function()
			local lbl = PROMPT_LABELS[desc.Name]
			ensurePromptOnInstance(
				desc,
				if lbl then lbl.action else "Bicara",
				if lbl then lbl.object else desc.Name,
				desc.Name
			)
		end)
	end
end)

-- ============================================================================
-- 14. GAMESIGNAL LISTENER (FROM ENTITYMANAGER)
-- ============================================================================
GameSignal.Event:Connect(function(payload: any)
	if type(payload) ~= "table" then
		return
	end
	if payload.type == "EntityHitPlayer" then
		local player = payload.player
		local damage = tonumber(payload.damage) or 25
		local composureDamage = tonumber(payload.composureDamage or payload.composureLoss)
		local entityName = tostring(payload.entity or "Entity")
		if typeof(player) == "Instance" and player:IsA("Player") then
			applyPlayerDamage(player, damage, composureDamage, entityName)
		end
	elseif payload.type == "EntityProximity" then
		local player = payload.player
		if typeof(player) == "Instance" and player:IsA("Player") then
			PlayerActionRemote:FireClient(player, {
				action = "EntityProximity",
				entity = tostring(payload.entity or ""),
				distance = tonumber(payload.distance) or 99,
				tension = tonumber(payload.tension) or 0,
				chasing = payload.chasing == true,
				bossPhase = tonumber(payload.bossPhase) or PartyState.bossPhase,
			})
		end
	elseif payload.type == "RinaRescued" then
		if not PartyState.rinaRescued then
			PartyState.rinaEscortingBy = nil
			PartyState.rinaRescued = true
			if PartyState.objectiveId == "OBJ-24" then
				PartyState.objectiveProgress = math.max(PartyState.objectiveProgress, 1)
			end
			sendSubtitle(
				"Kakek Genji",
				"Syukurlah Rina selamat sampai R02! Aku akan menjaganya di kios. Kembalilah tidur di R03 untuk bersiap menghadapi Hari 7.",
				6.0,
				nil,
				"sfx_hint_ping"
			)
			notifyPlayer(nil, "Turis Rina berhasil dievakuasi ke R02! (Syarat Secret Ending 1/2 terpenuhi)", "objective", "sfx_hint_ping")
			broadcastState()
		end
	end
end)

-- ============================================================================
-- 15. STUDIO ADMIN BRIDGE (ONLY IN STUDIO)
-- ============================================================================
if IS_STUDIO and AdminBridge then
	local VARIANT_TO_ENDING_NAME: { [string]: string } = {
		A = "Normal", Normal = "Normal", normal = "Normal",
		B = "True", True = "True", ["true"] = "True",
		C = "Bad", Bad = "Bad", bad = "Bad",
		D = "Secret", Secret = "Secret", secret = "Secret",
	}

	AdminBridge.OnInvoke = function(adminPlayer: Player, cmd: string, args: any): (boolean, string)
		args = if type(args) == "table" then args else {}

		if cmd == "JumpDay" or cmd == "SetDay" then
			local targetDay = math.clamp(math.floor(tonumber(args.day) or 1), 1, 7)
			CutsceneToken += 1
			ActiveCutsceneOnDone = nil
			EndingDecisionInProgress = false
			PartyState.endingTriggered = nil
			PartyState.activeCutscene = nil
			PartyState.items = {}
			PartyState.lore = {}
			PartyState.solvedPuzzles = {}
			PartyState.unlockedDoors = {}
			PartyState.rinaRescued = false
			PartyState.rinaEscortingBy = nil
			PartyState.genjiInvited = false
			PartyState.bellRung = false
			PartyState.r13Sealed = false
			PartyState.pedestalsPlaced = 0
			PartyState.activatedPedestals = {}
			setPedestalLitState(nil, false)
			PartyState.bossPhase = 1
			PartyState.bossSealed = false
			PartyState.soloReviveUsed = false
			setPlayersInCutscene(false)
			fireSignal({ type = "CutsceneState", active = false })
			EndingRemote:FireAllClients({ action = "HideEnding" })
			advanceToDay(targetDay, false, true)
			return true, `Melompat ke Hari {targetDay} ({PartyState.checkpoint}, {PartyState.objectiveId})`

		elseif cmd == "JumpObjective" or cmd == "SetObjective" then
			local objId = tostring(args.objectiveId or "OBJ-01")
			local obj = GameData.getObjective(objId)
			if not obj then
				return false, `Objektif tidak dikenal: {objId}`
			end
			CutsceneToken += 1
			ActiveCutsceneOnDone = nil
			EndingDecisionInProgress = false
			PartyState.endingTriggered = nil
			PartyState.activeCutscene = nil
			setPlayersInCutscene(false)
			fireSignal({ type = "CutsceneState", active = false })
			EndingRemote:FireAllClients({ action = "HideEnding" })
			grantPriorPrerequisitesForDay(obj.day)
			setObjective(obj.id, 0)
			applyWorldDoorsForState()
			-- Teleport admin near target room for immediate testing
			local targetPos = getRoomPosition(obj.targetRoom)
			SessionDataStore.teleportPlayerToCFrame(adminPlayer, CFrame.new(targetPos + Vector3.new(0, 3, 4)), 0)
			return true, `Melompat ke {obj.id} (Hari {obj.day}, target {obj.targetRoom})`

		elseif cmd == "SkipPuzzle" then
			local obj = GameData.getObjective(PartyState.objectiveId)
			if not obj then
				return false, "Tidak ada objektif aktif."
			end
			if obj.targetInteractId and GameData.PUZZLES[obj.targetInteractId] then
				PartyState.solvedPuzzles[obj.targetInteractId] = true
			end
			if obj.id == "OBJ-09" then
				PartyState.unlockedDoors["Door_R11"] = true
				setDoorOpenByName("Door_R11", true)
			elseif obj.id == "OBJ-17" then
				PartyState.unlockedDoors["SectorD_Gate"] = true
				PartyState.unlockedDoors["Door_R15"] = true
				setDoorOpenByName("Door_R15", true)
			elseif obj.id == "OBJ-18" then
				PartyState.bellRung = true
				PartyState.unlockedDoors["Door_R16"] = true
				setDoorOpenByName("Door_R16", true)
			elseif obj.id == "OBJ-21" then
				setR13WallBreached(true)
			elseif obj.id == "OBJ-27" then
				PartyState.pedestalsPlaced = 4
				PartyState.bossSealed = true
				fireSignal({ type = "BossDefeated" })
			elseif obj.id == "OBJ-28" then
				PartyState.unlockedDoors["Gate_CliffR20"] = true
				setDoorOpenByName("CliffGate_R20", true)
				if PartyState.lore["Lore_Doc1988"] and PartyState.bossSealed and PartyState.rinaRescued and PartyState.genjiInvited then
					triggerEnding("Secret", false)
				elseif PartyState.lore["Lore_Doc1988"] and PartyState.bossSealed then
					triggerEnding("True", false)
				else
					triggerEnding("Normal", false)
				end
				return true, `Objektif akhir {obj.id} diselesaikan -> memicu Ending ({tostring(PartyState.endingTriggered)})`
			end
			completeCurrentObjective(adminPlayer)
			return true, `Objektif/Puzzle {obj.id} diselesaikan -> sekarang {PartyState.objectiveId}`

		elseif cmd == "TeleportRoom" then
			local roomId = string.upper(tostring(args.roomId or args.room or args.roomCode or "R01"))
			if not GameData.ROOMS[roomId] then
				return false, `Ruangan tidak dikenal: {roomId}`
			end
			local pos = getRoomPosition(roomId)
			SessionDataStore.teleportPlayerToCFrame(adminPlayer, CFrame.new(pos + Vector3.new(0, 3.5, 0)), 0)
			return true, `Teleport ke {roomId} ({GameData.ROOMS[roomId].name})`

		elseif cmd == "ToggleEntities" then
			local nextEnabled = if type(args.enabled) == "boolean" then args.enabled else not PartyState.entitiesEnabled
			PartyState.entitiesEnabled = nextEnabled
			fireSignal({ type = "AdminToggleEntities", enabled = nextEnabled })
			broadcastState()
			return true, `Entitas horor: {if nextEnabled then "AKTIF (ON)" else "NONAKTIF (OFF)"}`

		elseif cmd == "TriggerCutscene" then
			local csId = tostring(args.cutsceneId or "CS-01")
			local rawVar = if type(args.variant) == "string" then args.variant else nil
			local endingName = if rawVar then (VARIANT_TO_ENDING_NAME[rawVar] or rawVar) else nil
			if not GameData.CUTSCENES[csId] then
				return false, `Cutscene tidak dikenal: {csId}`
			end
			playCutscene(csId, endingName, endingName, nil)
			return true, `Memutar Cutscene {csId}`

		elseif cmd == "TriggerEnding" then
			local endingId = tostring(args.endingId or args.endingType or "Normal")
			if not GameData.ENDINGS[endingId] then
				return false, `Ending tidak dikenal: {endingId}`
			end
			PartyState.endingTriggered = nil
			EndingDecisionInProgress = false
			triggerEnding(endingId, args.skipCutscene == true)
			return true, `Memicu {endingId} Ending`

		elseif cmd == "SimulateRevive" or cmd == "TestRevive" then
			local mode = tostring(args.mode or (if isSoloMode() then "Solo" else "CoOp"))
			if mode == "CoOp" then
				enterCoOpDownedState(adminPlayer)
				return true, "Simulasi Co-Op Downed aktif (35s bleedout, RevivePrompt 3s [F] terpasang)."
			else
				PartyState.soloReviveUsed = false
				triggerSoloGenjiRevive(adminPlayer)
				return true, "Simulasi Solo Auto-Revive Kakek Genji dijalankan."
			end

		elseif cmd == "SimulateReturnLobby" or cmd == "ReturnToLobby" then
			executeReturnToLobby()
			return true, "Simulasi Return-to-Lobby dijalankan."

		elseif cmd == "RestoreStats" then
			clearDownedState(adminPlayer, 100)
			local st = PlayerStates[adminPlayer.UserId]
			if st then
				st.composure = 100
			end
			adminPlayer:SetAttribute("Inunaki_Composure", 100)
			adminPlayer:SetAttribute("Inunaki_Stamina", 100)
			adminPlayer:SetAttribute("Inunaki_Battery", 100)
			broadcastState()
			return true, "Status HP, Composure, Stamina, Baterai & Downed dipulihkan 100%."

		elseif cmd == "GrantAllItems" then
			grantPriorPrerequisitesForDay(7)
			PartyState.rinaRescued = true
			PartyState.genjiInvited = true
			PartyState.bossSealed = true
			applyWorldDoorsForState()
			broadcastState()
			return true, "Semua Kunci, Kartu SOS, 3 Ofuda, Lore 1988, Rina & Genji diaktifkan."

		elseif cmd == "ResetSession" then
			resetSessionToDay1()
			return true, "Sesi direset ke Hari 1 OBJ-01."
		end

		return false, `Perintah admin tidak dikenal: {cmd}`
	end
end

-- ============================================================================
-- 16. PLAYER LIFECYCLE & HEARTBEAT LOOP (BLEEDOUT + REVIVE + ROOM TRACKING)
-- ============================================================================
local function onPlayerAdded(player: Player)
	if not IS_STUDIO and player:GetAttribute("RejectedPublicPlayJoin") == true then
		return
	end

	local profile, parsedTd = SessionDataStore.loadPlayer(player)

	PlayerStates[player.UserId] = {
		userId = player.UserId,
		name = player.Name,
		composure = 100,
		isDowned = false,
		bleedoutRemaining = 0,
		revivedBy = nil,
		reviveStartedAt = nil,
		reviveProgress = 0,
		isHidden = false,
		isHideTransitioning = false,
		activeHideSpot = nil,
		hidingSpotName = nil,
		preHideCFrame = nil,
		equippedSlot = 0,
		flashlightOn = false,
		isSprinting = false,
		isCrouching = false,
		compassCooldownUntil = 0,
		currentRoom = "R01",
		rateLimits = {},
	}

	player:SetAttribute("FlashlightOn", false)
	player:SetAttribute("Inunaki_FlashlightOn", false)
	player:SetAttribute("Inunaki_EquippedSlot", 0)
	player:SetAttribute("Inunaki_InCutscene", PartyState.activeCutscene ~= nil)
	player:SetAttribute("IsHidden", false)
	player:SetAttribute("Inunaki_IsHiding", false)
	player:SetAttribute("IsDowned", false)
	player:SetAttribute("Inunaki_IsDowned", false)
	player:SetAttribute("Inunaki_DownedTimer", 0)
	player:SetAttribute("Inunaki_Composure", 100)

	-- First joining player determines starting Day Checkpoint from validated TeleportData
	if not PartyState.sessionInitialized then
		PartyState.sessionInitialized = true
		local validDay = SessionDataStore.validateRequestedStartDay(player, parsedTd.startDay)
		PartyState.day = validDay
		PartyState.checkpoint = GameData.getCheckpointIdForDay(validDay)
		PartyState.objectiveId = GameData.getFirstObjectiveForDay(validDay)
		PartyState.startedFromDay1 = (validDay == 1)
		grantPriorPrerequisitesForDay(validDay)
		if validDay >= 6 then
			PartyState.r13Breached = true
		end
		applyWorldDoorsForState()
		fireSignal({ type = "DayChanged", day = PartyState.day })
		fireSignal({ type = "ObjectiveChanged", objectiveId = PartyState.objectiveId, day = PartyState.day })
	end

	local function onCharacterAdded(character: Model)
		local hum = character:WaitForChild("Humanoid", 10) :: Humanoid?
		if hum then
			hum.WalkSpeed = GameData.CONSTANTS.DEFAULT_WALKSPEED
			-- Preserve player's own Roblox avatar cosmetics strictly on the Classic R6 StarterCharacter rig
			if player.UserId > 0 and hum.RigType == Enum.HumanoidRigType.R6 then
				task.spawn(function()
					local okDesc, desc = pcall(function()
						return Players:GetHumanoidDescriptionFromUserId(player.UserId)
					end)
					if okDesc and desc and hum.Parent then
						pcall(function()
							hum:ApplyDescription(desc)
						end)
					end
				end)
			end
		end
		task.defer(function()
			local spawnCF = SessionDataStore.resolveCheckpointCFrame(PartyState.day)
			SessionDataStore.teleportPlayerToCFrame(player, spawnCF, (#Players:GetPlayers() - 1) % 4)
		end)
		if PartyState.day == 1 and not PartyState.cs01Played and not IS_STUDIO then
			PartyState.cs01Played = true
			task.delay(3.5, function()
				if PartyState.objectiveId == "OBJ-01" and not PartyState.activeCutscene then
					playCutscene("CS-01")
				end
			end)
		end
	end

	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end

	-- Sync state to all clients
	broadcastState()
	local _ = profile
end

local function onPlayerRemoving(player: Player)
	local leavingSt = PlayerStates[player.UserId]
	if leavingSt and leavingSt.activeHideSpot then
		animateHideSpotDoor(leavingSt.activeHideSpot, false, 0.15)
		setHideSpotPromptEnabled(leavingSt.activeHideSpot, true)
	end
	if PartyState.rinaEscortingBy == player.UserId then
		PartyState.rinaEscortingBy = nil
	end
	for _, otherSt in PlayerStates do
		if otherSt.revivedBy == player.UserId then
			otherSt.revivedBy = nil
			otherSt.reviveStartedAt = nil
			otherSt.reviveProgress = 0
		end
	end
	LastSOSTrapHitClock[player.UserId] = nil
	PlayerStates[player.UserId] = nil
	SessionDataStore.savePlayer(player, true)
	task.defer(broadcastState)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayerAdded, p)
end

-- 4Hz Heartbeat loop: Co-Op bleedout/revive hold, Room tracking, OBJ-21/22 entry triggers, & R19 0-Ofuda Bad Ending check
local accumulator = 0
RunService.Heartbeat:Connect(function(dt: number)
	accumulator += dt
	if accumulator < 0.25 then
		return
	end
	local step = accumulator
	accumulator = 0
	local now = os.clock()

	local dirty = false
	for _, player in Players:GetPlayers() do
		local st = PlayerStates[player.UserId]
		if st then
			-- Track current room, OBJ-21 breach entry into R17, OBJ-22 reach R18, & Day 7 R19 0-Ofuda Bad Ending
			local hrp = getCharacterRoot(player)
			if hrp then
				local room = findNearestRoomId(hrp.Position)
				if room ~= st.currentRoom then
					st.currentRoom = room
					dirty = true
					if PartyState.objectiveId == "OBJ-21" and room == "R17" and not PartyState.activeCutscene then
						setR13WallBreached(true)
						completeCurrentObjective(player)
					elseif PartyState.objectiveId == "OBJ-22" and room == "R18" then
						completeCurrentObjective(player)
					end
				end

				-- GDD Rule: Stepping into Well R19 on Day 7 (after R15 power) with 0 Ofuda triggers Bad Ending
				if PartyState.day == 7
					and PartyState.solvedPuzzles["Breakers_VaultR15"]
					and not PartyState.endingTriggered
					and not PartyState.activeCutscene
					and room == "R19"
					and countOfuda() == 0
				then
					local wellPos = getInstanceWorldPosition(InteractableRegistry["Pedestals_WellR19"]) or getRoomPosition("R19")
					if (hrp.Position - wellPos).Magnitude <= 9.0 then
						sendSubtitle("Sesepuh Inunaki", "Kau berani melangkah ke Sumur Inunaki tanpa satu pun Jimat Ofuda?! Kabut ini milikmu sekarang!", 5.0, "voice_sesepuh_inunaki_boss", "sfx_jumpscare_sting", nil, "urgent")
						triggerEnding("Bad", false)
					end
				end
			end

			-- Co-Op downed bleedout + server-authoritative fallback revive hold progression
			if st.isDowned and not PartyState.endingTriggered then
				local activelyReviving = false
				if st.revivedBy and st.reviveStartedAt then
					local rescuer = Players:GetPlayerByUserId(st.revivedBy)
					local rescuerSt = if rescuer then PlayerStates[rescuer.UserId] else nil
					local rHrp = if rescuer then getCharacterRoot(rescuer) else nil
					if rescuer and rescuerSt and not rescuerSt.isDowned and rHrp and hrp
						and (rHrp.Position - hrp.Position).Magnitude <= (GameData.CONSTANTS.COOP_REVIVE_RANGE + 2)
					then
						activelyReviving = true
						st.reviveProgress = math.clamp((now - st.reviveStartedAt) / GameData.CONSTANTS.COOP_REVIVE_HOLD_SEC, 0, 1)
						dirty = true
						if st.reviveProgress >= 1 then
							clearDownedState(player, 55)
							notifyPlayer(nil, `{rescuer.DisplayName} berhasil menolong {player.DisplayName}!`, "info", "sfx_hint_ping")
						end
					else
						st.revivedBy = nil
						st.reviveStartedAt = nil
						st.reviveProgress = 0
						dirty = true
					end
				end

				if st.isDowned and not activelyReviving then
					st.bleedoutRemaining = math.max(0, st.bleedoutRemaining - step)
					player:SetAttribute("Inunaki_DownedTimer", math.ceil(st.bleedoutRemaining))
					dirty = true
					if st.bleedoutRemaining <= 0 then
						local hum = getCharacterHumanoid(player)
						if hum then
							hum.Health = 0
						end
						checkPartyWipe()
					end
				end
			end
		end
	end

	if dirty then
		broadcastState()
	end
end)

-- Initial world wiring scan (plus delayed re-scan in case world/entities finish loading shortly after)
scanAndWireWorld()
task.delay(2.0, scanAndWireWorld)
print("[ObjectivePuzzleServer] Place 2 Gameplay Engine online (28 Objectives, 13 Puzzles, 7 Checkpoints, 4 Endings).")
