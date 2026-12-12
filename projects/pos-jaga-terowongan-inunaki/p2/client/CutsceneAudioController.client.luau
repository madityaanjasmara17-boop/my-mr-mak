--!strict
--[[
	CutsceneAudioController.client.luau
	Target: StarterPlayer.StarterPlayerScripts.InunakiClient.CutsceneAudioController
	Place 2: Pos Jaga: Terowongan Inunaki — Kompleks Terowongan Lama Inunaki

	1. All 4 Cinematic Cutscenes (CS-01..CS-04, including 4 CS-04 Ending branches):
	   - Uses Workspace.CurrentCamera (Scriptable) + TweenService along Workspace.InunakiComplex.Waypoints.CutsceneCams
	   - Graceful fallback CFrames derived from Workspace.InunakiComplex.Rooms (R01..R20) if any anchor is absent
	   - Animated cinematic letterbox bars, chapter title card, en-US voice + synchronized Indonesian subtitles
	   - Replayable [SPASI] LEWATI CUTSCENE button + Comfort Mode safety (no harsh strobes / capped shake)
	2. Dynamic Audio Controller wired to ReplicatedStorage.InunakiShared.AssetIds.Audio:
	   - Strict SoundId validation guard (never assigns/plays empty or rbxassetid://0)
	   - Dynamic BGM volume scaling: 0.25 (Days 1-3) -> 0.50 (Days 4-7), multiplied by MasterVol * BgmVol
	   - Automatic Indonesian subtitle dispatch for all 4 en-US voice lines
	   - Proximity heartbeat / horror tension layer + Comfort-Mode-safe jumpscare flash/sting
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local function getClientBus(): BindableEvent
	local existing = localPlayer:FindFirstChild("InunakiClientBus")
	if existing and existing:IsA("BindableEvent") then
		return existing
	end
	local bus = Instance.new("BindableEvent")
	bus.Name = "InunakiClientBus"
	bus.Parent = localPlayer
	return bus
end

local clientBus = getClientBus()

-- Shared AssetIds & Remotes (WaitForChild guarantees zero startup race conditions)
local sharedFolder = ReplicatedStorage:WaitForChild("InunakiShared", 12)
local remotesFolder = if sharedFolder then sharedFolder:WaitForChild("Remotes", 12) else nil

local cutsceneRemote = if remotesFolder then remotesFolder:WaitForChild("CutsceneEvent", 10) :: RemoteEvent? else nil
local stateSyncRemote = if remotesFolder then remotesFolder:WaitForChild("StateSync", 10) :: RemoteEvent? else nil

local audioIds: { [string]: string } = {}
if sharedFolder then
	local mod = sharedFolder:WaitForChild("AssetIds", 8)
	if mod and mod:IsA("ModuleScript") then
		local ok, tbl = pcall(require, mod)
		if ok and type(tbl) == "table" and type(tbl.Audio) == "table" then
			audioIds = tbl.Audio
		end
	end
end

local function isValidSoundId(id: any): boolean
	if type(id) ~= "string" then
		return false
	end
	if id == "" or id == "rbxassetid://0" then
		return false
	end
	return string.match(id, "^rbxassetid://%d+$") ~= nil
end

local function getAudioId(key: string): string?
	local id = audioIds[key]
	if isValidSoundId(id) then
		return id
	end
	return nil
end

-- =========================================================================
-- 1. DYNAMIC AUDIO CONTROLLER (BGM, Voices + Auto ID Subtitles, SFX, Tension)
-- =========================================================================
local audioFolder = SoundService:FindFirstChild("InunakiAudioRuntime") :: Folder?
if not audioFolder then
	audioFolder = Instance.new("Folder")
	audioFolder.Name = "InunakiAudioRuntime"
	audioFolder.Parent = SoundService
end

local bgmSound = Instance.new("Sound")
bgmSound.Name = "BGM_TunnelHorror"
bgmSound.Looped = true
bgmSound.Volume = 0
bgmSound.Parent = audioFolder

local voiceSound = Instance.new("Sound")
voiceSound.Name = "ActiveVoiceChannel"
voiceSound.Looped = false
voiceSound.Volume = 0.9
voiceSound.Parent = audioFolder

-- Default Indonesian translations paired with each en-US voice file (guarantees Subtitle ID always shows!)
local VOICE_SUBTITLES: { [string]: { speaker: string, lines: { { delay: number, duration: number, text: string } } } } = {
	voice_mandor_kenji_briefing = {
		speaker = "MANDOR KENJI • RADIO CH-4",
		lines = {
			{ delay = 0.0, duration = 4.5, text = "\"Tes, tes — Saluran 4 masuk? Selamat datang di shift malam pertamamu di Pos Jaga Terowongan Lama Inunaki.\"" },
			{ delay = 4.6, duration = 4.8, text = "\"Tugasmu sederhana untuk 7 hari ke depan: jaga palang gerbang, pantau CCTV, dan jangan pernah melangkah melewati Dinding Beton R13.\"" },
			{ delay = 9.6, duration = 4.5, text = "\"Temui Kakek Genji di pos pom bensin tua R02 sebelum patroli awal. Tetap nyalakan walkie-talkie ini.\"" },
		},
	},
	voice_kakek_genji_warning = {
		speaker = "KAKEK GENJI • POS POM BENSIN R02",
		lines = {
			{ delay = 0.0, duration = 4.6, text = "\"Kabut gunung sudah turun terlalu rendah malam ini... Dengar baik-baik tiga aturan lama Terowongan Inunaki, Nak.\"" },
			{ delay = 4.7, duration = 5.0, text = "\"Pertama: begitu mendengar langkah berat, matikan senter dan sembunyi. Kedua: jangan angkat telepon SOS R07 tanpa Kartu Verifikasi dari Ruang Arsip R11.\"" },
			{ delay = 9.9, duration = 4.8, text = "\"Ketiga: jika radio memanggilmu dengan suara Mandor Kenji di Hari 5... abaikan saja. Yang di balik dinding itu pintar meniru suara.\"" },
		},
	},
	voice_sos_phone_whisper = {
		speaker = "TELEPON DARURAT SOS • R07",
		lines = {
			{ delay = 0.0, duration = 4.5, text = "\"...tolong... kabelnya sudah mereka potong sejak tahun delapan puluh delapan... tapi kami masih terjebak di balik beton R13...\"" },
			{ delay = 4.6, duration = 5.0, text = "\"Kumpulkan tiga Jimat Ofuda... buka kebenaran di Rumah Kepala Desa... sebelum Sesepuh Inunaki meruntuhkan dinding segel...\"" },
		},
	},
	voice_sesepuh_inunaki_boss = {
		speaker = "SESEPUH INUNAKI • DESA TERLARANG",
		lines = {
			{ delay = 0.0, duration = 4.8, text = "\"Tembok beton proyekmu tidak akan pernah mampu menahan dosa tahun 1988... Hukum dunia luar tidak berlaku di Desa Inunaki!\"" },
			{ delay = 4.9, duration = 5.2, text = "\"Melangkahlah masuk ke dalam kabut merah... atau bawa keempat segel ke Sumur Batu jika kau berani menghentikan kami!\"" },
		},
	},
}

local currentDay = tonumber(localPlayer:GetAttribute("Inunaki_CurrentDay")) or 1
local isDucked = false

local function computeTargetBgmVolume(): number
	local master = math.clamp(tonumber(localPlayer:GetAttribute("Inunaki_MasterVol")) or 0.85, 0, 1)
	local bgmSetting = math.clamp(tonumber(localPlayer:GetAttribute("Inunaki_BgmVol")) or 1.0, 0, 1)
	-- Exact GDD dynamic scaling: 0.25 on Days 1-3 -> 0.50 on Days 4-7
	local dayBase = if currentDay >= 4 then 0.50 else 0.25
	local duckMul = if isDucked then 0.52 else 1.0
	return dayBase * master * bgmSetting * duckMul
end

local function updateBgmVolume(tweenDur: number?)
	local target = computeTargetBgmVolume()
	TweenService:Create(
		bgmSound,
		TweenInfo.new(tweenDur or 1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		{ Volume = target }
	):Play()
end

-- Start BGM safely if SoundId is valid
task.spawn(function()
	local bgmId = getAudioId("bgm_place2_tunnel_horror")
	if bgmId then
		bgmSound.SoundId = bgmId
		bgmSound:Play()
		updateBgmVolume(2.0)
	end
end)

-- Keep dynamic BGM volume synced even if attributes change via GetInitialState before/after connect
localPlayer:GetAttributeChangedSignal("Inunaki_CurrentDay"):Connect(function()
	local d = tonumber(localPlayer:GetAttribute("Inunaki_CurrentDay"))
	if d and math.clamp(math.floor(d), 1, 7) ~= currentDay then
		currentDay = math.clamp(math.floor(d), 1, 7)
		updateBgmVolume(1.5)
	end
end)
localPlayer:GetAttributeChangedSignal("Inunaki_MasterVol"):Connect(function()
	updateBgmVolume(0.3)
end)
localPlayer:GetAttributeChangedSignal("Inunaki_BgmVol"):Connect(function()
	updateBgmVolume(0.3)
end)

local function playSFX(key: string, volumeScale: number?, worldPos: Vector3?)
	local id = getAudioId(key)
	if not id then
		return
	end
	local master = math.clamp(tonumber(localPlayer:GetAttribute("Inunaki_MasterVol")) or 0.85, 0, 1)
	local comfort = localPlayer:GetAttribute("Inunaki_ComfortMode") == true
	local vol = (volumeScale or 0.85) * master
	if key == "sfx_jumpscare_sting" and comfort then
		vol *= 0.35
	end

	local snd = Instance.new("Sound")
	snd.Name = "SFX_" .. key
	snd.SoundId = id
	snd.Volume = math.clamp(vol, 0, 1.2)
	snd.RollOffMinDistance = 10
	snd.RollOffMaxDistance = 85

	if typeof(worldPos) == "Vector3" then
		local emitter = Instance.new("Part")
		emitter.Name = "SpatialAudioNode"
		emitter.Anchored = true
		emitter.CanCollide = false
		emitter.CanQuery = false
		emitter.Transparency = 1
		emitter.Size = Vector3.new(0.5, 0.5, 0.5)
		emitter.Position = worldPos
		emitter.Parent = workspace
		snd.Parent = emitter
		snd:Play()
		snd.Ended:Once(function()
			emitter:Destroy()
		end)
		task.delay(14, function()
			if emitter.Parent then
				emitter:Destroy()
			end
		end)
	else
		snd.Parent = audioFolder
		snd:Play()
		snd.Ended:Once(function()
			snd:Destroy()
		end)
		task.delay(14, function()
			if snd.Parent then
				snd:Destroy()
			end
		end)
	end
end

local voiceSessionId = 0
local function playVoice(key: string, suppressAutoSubtitles: boolean?)
	voiceSessionId += 1
	local mySession = voiceSessionId

	local id = getAudioId(key)
	local master = math.clamp(tonumber(localPlayer:GetAttribute("Inunaki_MasterVol")) or 0.85, 0, 1)
	if id then
		voiceSound:Stop()
		voiceSound.SoundId = id
		voiceSound.Volume = math.clamp(0.95 * master, 0, 1.2)
		isDucked = true
		updateBgmVolume(0.4)
		voiceSound:Play()
		voiceSound.Ended:Once(function()
			if voiceSessionId == mySession then
				isDucked = false
				updateBgmVolume(1.0)
			end
		end)
	end

	if string.find(key, "mandor_kenji") then
		playSFX("sfx_walkie_static", 0.55)
		clientBus:Fire("RadioActive", { duration = 12 })
	end

	if not suppressAutoSubtitles then
		local subInfo = VOICE_SUBTITLES[key]
		if subInfo then
			for _, beat in ipairs(subInfo.lines) do
				task.delay(beat.delay, function()
					if voiceSessionId ~= mySession then
						return
					end
					clientBus:Fire("ShowSubtitle", {
						speaker = subInfo.speaker,
						text = beat.text,
						duration = beat.duration,
					})
				end)
			end
		end
	end
end

-- =========================================================================
-- 2. CINEMATIC OVERLAY GUI (Letterbox Bars, Fade Curtain, Title Card, Skip, Threat Vignette)
-- =========================================================================
local cineGui = Instance.new("ScreenGui")
cineGui.Name = "InunakiCinematicOverlay"
cineGui.IgnoreGuiInset = true
cineGui.ResetOnSpawn = false
cineGui.DisplayOrder = 25
cineGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
cineGui.Parent = playerGui

-- Soft Proximity / Jumpscare Vignette Overlay (Respects Comfort Mode!)
local scareFlash = Instance.new("Frame")
scareFlash.Name = "ScareVignetteFlash"
scareFlash.Size = UDim2.fromScale(1, 1)
scareFlash.BackgroundColor3 = Color3.fromRGB(165, 22, 22)
scareFlash.BackgroundTransparency = 1
scareFlash.BorderSizePixel = 0
scareFlash.ZIndex = 1
scareFlash.Parent = cineGui

-- Black Fade Curtain
local curtain = Instance.new("Frame")
curtain.Name = "FadeCurtain"
curtain.Size = UDim2.fromScale(1, 1)
curtain.BackgroundColor3 = Color3.fromRGB(6, 7, 9)
curtain.BackgroundTransparency = 1
curtain.BorderSizePixel = 0
curtain.ZIndex = 5
curtain.Parent = cineGui

-- Top & Bottom Letterbox Bars
local topBar = Instance.new("Frame")
topBar.Name = "LetterboxTop"
topBar.Position = UDim2.new(0, 0, 0, -96)
topBar.Size = UDim2.new(1, 0, 0, 84)
topBar.BackgroundColor3 = Color3.fromRGB(7, 8, 10)
topBar.BorderSizePixel = 0
topBar.ZIndex = 10
topBar.Parent = cineGui

local botBar = Instance.new("Frame")
botBar.Name = "LetterboxBottom"
botBar.AnchorPoint = Vector2.new(0, 1)
botBar.Position = UDim2.new(0, 0, 1, 96)
botBar.Size = UDim2.new(1, 0, 0, 84)
botBar.BackgroundColor3 = Color3.fromRGB(7, 8, 10)
botBar.BorderSizePixel = 0
botBar.ZIndex = 10
botBar.Parent = cineGui

-- Cutscene Title Card inside top bar
local chapterLabel = Instance.new("TextLabel")
chapterLabel.BackgroundTransparency = 1
chapterLabel.Position = UDim2.new(0, 28, 0, 0)
chapterLabel.Size = UDim2.new(0.7, 0, 1, 0)
chapterLabel.Font = Enum.Font.Oswald
chapterLabel.Text = ""
chapterLabel.TextColor3 = Color3.fromRGB(234, 174, 72)
chapterLabel.TextSize = 22
chapterLabel.TextXAlignment = Enum.TextXAlignment.Left
chapterLabel.ZIndex = 12
chapterLabel.Parent = topBar

-- Skip Cutscene Button inside top bar
local skipBtn = Instance.new("TextButton")
skipBtn.Name = "SkipCutsceneButton"
skipBtn.AnchorPoint = Vector2.new(1, 0.5)
skipBtn.Position = UDim2.new(1, -24, 0.5, 0)
skipBtn.Size = UDim2.fromOffset(176, 34)
skipBtn.BackgroundColor3 = Color3.fromRGB(26, 28, 32)
skipBtn.Font = Enum.Font.RobotoMono
skipBtn.Text = "[SPASI] LEWATI"
skipBtn.TextColor3 = Color3.fromRGB(242, 236, 222)
skipBtn.TextSize = 12
skipBtn.Visible = false
skipBtn.ZIndex = 14
skipBtn.Parent = topBar

local skipCorner = Instance.new("UICorner")
skipCorner.CornerRadius = UDim.new(0, 5)
skipCorner.Parent = skipBtn
local skipStroke = Instance.new("UIStroke")
skipStroke.Color = Color3.fromRGB(234, 174, 72)
skipStroke.Thickness = 1.3
skipStroke.Parent = skipBtn

local softScareUntil = 0

local function triggerSoftScareVisual(intensity: number?)
	local comfort = localPlayer:GetAttribute("Inunaki_ComfortMode") == true
	softScareUntil = os.clock() + 0.9
	playSFX("sfx_jumpscare_sting", 0.95)
	if comfort then
		-- Comfort Mode: gentle dark crimson dim, ZERO bright strobe!
		scareFlash.BackgroundColor3 = Color3.fromRGB(40, 10, 12)
		scareFlash.BackgroundTransparency = 0.68
		TweenService:Create(scareFlash, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
	else
		scareFlash.BackgroundColor3 = Color3.fromRGB(168, 24, 24)
		scareFlash.BackgroundTransparency = math.clamp(1 - (intensity or 0.62), 0.35, 0.78)
		TweenService:Create(scareFlash, TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
		clientBus:Fire("CameraShake", { magnitude = 0.55, duration = 0.45 })
	end
end

-- =========================================================================
-- 3. ALL 4 CINEMATIC CUTSCENES (CS-01, CS-02, CS-03, CS-04 A/B/C/D)
-- =========================================================================
local activeCutsceneId: string? = nil
local cutsceneSkipRequested = false
local cutsceneRunCounter = 0

local function findRoomCenter(roomCode: string, fallbackPos: Vector3): Vector3
	local complex = workspace:FindFirstChild("InunakiComplex")
	if complex then
		local rooms = complex:FindFirstChild("Rooms")
		if rooms then
			local target = rooms:FindFirstChild(roomCode)
			if not target then
				for _, child in ipairs(rooms:GetChildren()) do
					if string.sub(child.Name, 1, #roomCode) == roomCode then
						target = child
						break
					end
				end
			end
			if target then
				if target:IsA("Model") then
					return target:GetPivot().Position
				elseif target:IsA("BasePart") then
					return target.Position
				else
					local part = target:FindFirstChildWhichIsA("BasePart", true)
					if part then
						return part.Position
					end
				end
			end
		end
	end
	return fallbackPos
end

local function getCutsceneCam(camName: string, fallbackCF: CFrame): CFrame
	local complex = workspace:FindFirstChild("InunakiComplex")
	if complex then
		local waypoints = complex:FindFirstChild("Waypoints")
		if waypoints then
			local cams = waypoints:FindFirstChild("CutsceneCams")
			if cams then
				local node = cams:FindFirstChild(camName)
				if node and node:IsA("BasePart") then
					return node.CFrame
				end
			end
		end
	end
	return fallbackCF
end

local function waitCutscene(seconds: number, runId: number): boolean
	local elapsed = 0
	while elapsed < seconds do
		if cutsceneSkipRequested or cutsceneRunCounter ~= runId then
			return false
		end
		elapsed += RunService.RenderStepped:Wait()
	end
	return true
end

local function tweenCameraShot(cam: Camera, fromCF: CFrame, toCF: CFrame, duration: number, runId: number, easing: Enum.EasingStyle?): boolean
	cam.CFrame = fromCF
	local tw = TweenService:Create(
		cam,
		TweenInfo.new(duration, easing or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ CFrame = toCF }
	)
	tw:Play()
	local ok = waitCutscene(duration, runId)
	if not ok then
		tw:Cancel()
	end
	return ok
end

local function setLetterbox(open: boolean)
	TweenService:Create(topBar, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = if open then UDim2.new(0, 0, 0, 0) else UDim2.new(0, 0, 0, -96),
	}):Play()
	TweenService:Create(botBar, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = if open then UDim2.new(0, 0, 1, 0) else UDim2.new(0, 0, 1, 96),
	}):Play()
	skipBtn.Visible = open
end

local function fadeCurtain(alpha: number, duration: number)
	TweenService:Create(curtain, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		BackgroundTransparency = alpha,
	}):Play()
end

local function normalizeEndingVariant(raw: any): string
	local v = string.lower(tostring(raw or "Normal"))
	if v == "d" or string.find(v, "secret") then
		return "Secret"
	elseif v == "b" or string.find(v, "true") then
		return "True"
	elseif v == "c" or string.find(v, "bad") then
		return "Bad"
	end
	return "Normal"
end

local function playCutscene(cutsceneId: string, variant: string?, pendingEndingPayload: any?, serverDuration: number?)
	cutsceneRunCounter += 1
	local myRun = cutsceneRunCounter
	cutsceneSkipRequested = false
	activeCutsceneId = cutsceneId

	-- Stop any pre-cutscene voice line so cutscene audio & subtitles never double-overlap
	voiceSessionId += 1
	voiceSound:Stop()
	isDucked = false
	updateBgmVolume(0.4)

	local cam = workspace.CurrentCamera
	if not cam then
		return
	end

	local prevCamType = cam.CameraType
	local prevFov = cam.FieldOfView

	-- Freeze character movement safely during cutscene
	local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	local savedWalkSpeed = if hum and hum.WalkSpeed > 0 then hum.WalkSpeed else 14
	local savedJumpPower = if hum then hum.JumpPower else 50
	if hum then
		hum.WalkSpeed = 0
		hum.JumpPower = 0
	end

	clientBus:Fire("CutsceneState", { active = true, cutsceneId = cutsceneId })
	setLetterbox(true)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 58

	-- Exact WorldManifest.luau Room fallback coordinates
	local r01 = findRoomCenter("R01", Vector3.new(-130, 5, 64))
	local r02 = findRoomCenter("R02", Vector3.new(-172, 5, 72))
	local r05 = findRoomCenter("R05", Vector3.new(-160, 5, 30))
	local r07 = findRoomCenter("R07", Vector3.new(-73, 5, 7))
	local r13 = findRoomCenter("R13", Vector3.new(108, 5, 30))
	local r17 = findRoomCenter("R17", Vector3.new(113, 5, -21))
	local r19 = findRoomCenter("R19", Vector3.new(122, 5, -72))
	local r20 = findRoomCenter("R20", Vector3.new(129, 5, -124))

	-- Sync shot pacing with server GameData.CUTSCENES.durationSec (fallback to GDD durations if omitted)
	local defaultDurations: { [string]: number } = {
		["CS-01"] = 18,
		["CS-02"] = 16,
		["CS-03"] = 20,
		["CS-04"] = 22,
	}
	local targetDur = serverDuration or defaultDurations[cutsceneId] or 14
	local budget = math.clamp(targetDur - 0.6, 8.0, 24.0)

	local okSuccess = pcall(function()
		if cutsceneId == "CS-01" then
			-- CS-01: Truck dolly through fog toward R02 & R05 -> fade-in to R01 radio
			chapterLabel.Text = "CS-01 • HARI 1: KEDATANGAN DI TEROWONGAN LAMA INUNAKI"
			fadeCurtain(0, 0.25)
			if not waitCutscene(0.3, myRun) then
				return
			end
			fadeCurtain(1, 1.0)

			local shot1Dur = budget * 0.42
			local shot2Dur = budget * 0.42
			local tailDur = math.max(1.2, budget - shot1Dur - shot2Dur - 0.3)

			local shot1Start = getCutsceneCam("CS01_Start", CFrame.lookAt(r02 + Vector3.new(-22, 10, 12), r05 + Vector3.new(0, 5, 0)))
			local shot1End = getCutsceneCam("CS01_Mid", CFrame.lookAt(r05 + Vector3.new(-22, 6, 14), r05 + Vector3.new(8, 5, -4)))
			clientBus:Fire("ShowSubtitle", {
				speaker = "NARASI • HARI 1 (22:00 WIB)",
				text = "Truk proyek menembus kabut pegunungan Fukuoka menuju gerbang Terowongan Lama Inunaki...",
				duration = shot1Dur,
			})
			if not tweenCameraShot(cam, shot1Start, shot1End, shot1Dur, myRun) then
				return
			end

			local shot2Start = getCutsceneCam("CS01_Sign", CFrame.lookAt(r05 + Vector3.new(-10, 5, 6), r05 + Vector3.new(4, 6, -4)))
			local shot2End = getCutsceneCam("CS01_End", CFrame.lookAt(r01 + Vector3.new(-18, 6, -16), r01 + Vector3.new(0, 4, 0)))
			playSFX("sfx_walkie_static", 0.65)
			clientBus:Fire("ShowSubtitle", {
				speaker = "POS JAGA UTAMA R01",
				text = "Papan peringatan berkarat berdiri di mulut terowongan. Di meja Pos Jaga R01, Walkie-Talkie Saluran 4 mulai berkedip hijau...",
				duration = shot2Dur,
			})
			if not tweenCameraShot(cam, shot2Start, shot2End, shot2Dur, myRun) then
				return
			end

			playVoice("voice_mandor_kenji_briefing", false)
			waitCutscene(tailDur, myRun)

		elseif cutsceneId == "CS-02" then
			-- CS-02: Slow-zoom along R06/R07 SOS phone -> clean cut to cracking concrete wall R13 (zero wall clipping!)
			chapterLabel.Text = "CS-02 • HARI 4 (02:00 WIB): PANGGILAN DARI KABEL PUTUS"
			local shot1Dur = budget * 0.54
			local shot2Dur = budget - shot1Dur

			playSFX("sfx_sos_phone_ring", 0.9, r07)
			local pStart = getCutsceneCam("CS02_Start", CFrame.lookAt(r07 + Vector3.new(-10, 5, 9), r07 + Vector3.new(0, 4, 0)))
			local pEnd = getCutsceneCam("CS02_End", CFrame.lookAt(r07 + Vector3.new(-4, 4.5, 4), r07 + Vector3.new(0, 4, 0)))
			playVoice("voice_sos_phone_whisper", false)
			if not tweenCameraShot(cam, pStart, pEnd, shot1Dur, myRun, Enum.EasingStyle.Quad) then
				return
			end

			-- Dramatic cut to R13 cracking concrete seal wall (both cameras stay inside R13 bounds!)
			triggerSoftScareVisual(0.45)
			local wStart = getCutsceneCam("CS02_WallStart", CFrame.lookAt(r13 + Vector3.new(-12, 6, 10), r13 + Vector3.new(0, 6, -14)))
			local wEnd = getCutsceneCam("CS02_WallEnd", CFrame.lookAt(r13 + Vector3.new(-4, 6.5, 2), r13 + Vector3.new(0, 6, -16)))
			clientBus:Fire("ShowSubtitle", {
				speaker = "DINDING BETON SEGEL R13",
				text = "Gemuruh rendah mengguncang lorong... Retakan hitam mulai menjalar dan mengeluarkan asap gelap di Dinding Beton R13!",
				duration = shot2Dur,
			})
			tweenCameraShot(cam, wStart, wEnd, shot2Dur, myRun)

		elseif cutsceneId == "CS-03" then
			-- CS-03: R13 wall breaches in red fog -> smooth push through breach corridor into R17 revealing Boss Sesepuh Inunaki
			chapterLabel.Text = "CS-03 • HARI 6: RUNTUHNYA DINDING SEGEL & SESEPUH INUNAKI"
			local shot1Dur = budget * 0.45
			local shot2Dur = budget - shot1Dur

			triggerSoftScareVisual(0.55)
			local bStart = getCutsceneCam("CS03_Start", CFrame.lookAt(r13 + Vector3.new(-4, 7, 10), r13 + Vector3.new(0, 6, -16)))
			local bEnd = getCutsceneCam("CS03_End", CFrame.lookAt(Vector3.new(108, 9, 8), Vector3.new(113, 8, -26)))
			clientBus:Fire("ShowSubtitle", {
				speaker = "SEKTOR D -> SEKTOR E",
				text = "Tembok beton R13 akhirnya jebol! Kabut merah menyapu keluar dari celah menuju Desa Terlarang Inunaki...",
				duration = shot1Dur,
			})
			if not tweenCameraShot(cam, bStart, bEnd, shot1Dur, myRun) then
				return
			end

			playVoice("voice_sesepuh_inunaki_boss", false)
			local gStart = getCutsceneCam("CS03_Gate", CFrame.lookAt(r17 + Vector3.new(0, 7, 13), r17 + Vector3.new(0, 6.5, -14)))
			local gEnd = getCutsceneCam("CS03_GateClose", CFrame.lookAt(r17 + Vector3.new(0, 7, 2), r17 + Vector3.new(0, 7, -18)))
			tweenCameraShot(cam, gStart, gEnd, shot2Dur, myRun)

		elseif cutsceneId == "CS-04" then
			-- CS-04: All 4 Ending Branches (A=Normal / B=True / C=Bad / D=Secret) — zero wall-clipping cuts!
			local endingKind = normalizeEndingVariant(variant)
			local shot1Dur = budget * 0.48
			local shot2Dur = budget - shot1Dur
			playSFX("sfx_ending_chime", 0.95)

			if endingKind == "Secret" then
				chapterLabel.Text = "CS-04 (SECRET ENDING) • TAK ADA YANG TERTINGGAL"
				local s1 = getCutsceneCam("CS04_Start", CFrame.lookAt(r19 + Vector3.new(-18, 10, 18), r19 + Vector3.new(0, 5, 0)))
				local s1End = getCutsceneCam("CS04_SecretMid", CFrame.lookAt(r19 + Vector3.new(0, 18, 22), r19 + Vector3.new(0, 4, 0)))
				clientBus:Fire("ShowSubtitle", {
					speaker = "ENDING RAHASIA • FAJAR HARI 7",
					text = "Keempat pilar cahaya emas menyegel sumur R19. Di Tebing Utara R20, Kakek Genji dan Turis Rina naik bersamamu ke truk evakuasi...",
					duration = shot1Dur,
				})
				if not tweenCameraShot(cam, s1, s1End, shot1Dur, myRun) then
					return
				end
				-- Clean cut to R20 cliff exit (never flies through R19-R20 gate wall)
				local s2Start = getCutsceneCam("CS04_SecretR20", CFrame.lookAt(r20 + Vector3.new(-12, 9, 12), r20 + Vector3.new(0, 5, -4)))
				local s2End = getCutsceneCam("CS04_End", CFrame.lookAt(r20 + Vector3.new(17, 12, -12), r20 + Vector3.new(-9, 6, 6)))
				clientBus:Fire("ShowSubtitle", {
					speaker = "KAKEK GENJI",
					text = "\"Terima kasih, Nak. Akhirnya semua arwah tahun 1988 bisa beristirahat... dan kita semua pulang bersama.\"",
					duration = shot2Dur,
				})
				tweenCameraShot(cam, s2Start, s2End, shot2Dur, myRun)

			elseif endingKind == "True" then
				chapterLabel.Text = "CS-04 (TRUE ENDING) • KEBENARAN 1988"
				local t1 = getCutsceneCam("CS04_Start", CFrame.lookAt(r19 + Vector3.new(-18, 10, 18), r19 + Vector3.new(0, 5, 0)))
				local t1End = getCutsceneCam("CS04_TrueMid", CFrame.lookAt(r19 + Vector3.new(0, 18, 22), r19 + Vector3.new(0, 4, 0)))
				clientBus:Fire("ShowSubtitle", {
					speaker = "TRUE ENDING • SUMUR RITUAL R19",
					text = "Empat cahaya emas mengunci Sesepuh Inunaki kembali ke dasar sumur untuk selamanya!",
					duration = shot1Dur,
				})
				if not tweenCameraShot(cam, t1, t1End, shot1Dur, myRun) then
					return
				end
				-- Clean cut to R20 cliff dawn
				local t2Start = getCutsceneCam("CS04_TrueR20", CFrame.lookAt(r20 + Vector3.new(-10, 9, 12), r20 + Vector3.new(0, 5, -4)))
				local t2End = getCutsceneCam("CS04_End", CFrame.lookAt(r20 + Vector3.new(17, 12, -12), r20 + Vector3.new(-9, 6, 6)))
				clientBus:Fire("ShowSubtitle", {
					speaker = "TEBING UTARA R20 • FAJAR HARI 7",
					text = "Sinar matahari pagi menyinari gerbang baja R20. Dokumen Tragedi 1988 kini aman di tanganmu untuk diungkap ke publik.",
					duration = shot2Dur,
				})
				tweenCameraShot(cam, t2Start, t2End, shot2Dur, myRun)

			elseif endingKind == "Bad" then
				chapterLabel.Text = "CS-04 (BAD ENDING) • WARGA BARU INUNAKI"
				triggerSoftScareVisual(0.55)
				local bd1 = getCutsceneCam("CS04_BadStart", CFrame.lookAt(r17 + Vector3.new(-14, 7, 11), r17 + Vector3.new(0, 6, -4)))
				local bd2 = getCutsceneCam("CS04_BadEnd", CFrame.lookAt(r17 + Vector3.new(2, 6.5, 4), r17 + Vector3.new(10, 6, -10)))
				clientBus:Fire("ShowSubtitle", {
					speaker = "BAD ENDING • DESA TERLARANG",
					text = "Gerbang kayu R17 membanting tertutup di belakangmu. Kabut merah menyelimuti segalanya...",
					duration = shot1Dur,
				})
				if not tweenCameraShot(cam, bd1, bd2, shot1Dur, myRun) then
					return
				end
				clientBus:Fire("ShowSubtitle", {
					speaker = "PAPAN KAYU DESA INUNAKI",
					text = "Di papan tua bertuliskan 'Hukum Tidak Berlaku', kini terukir satu nama baru milikmu.",
					duration = shot2Dur,
				})
				waitCutscene(shot2Dur, myRun)

			else
				chapterLabel.Text = "CS-04 (NORMAL ENDING) • TEROWONGAN DISEGEL"
				local n1Start = getCutsceneCam("CS04_NormalStart", CFrame.lookAt(r13 + Vector3.new(-12, 7, 10), r13 + Vector3.new(0, 6, -13)))
				local n1End = getCutsceneCam("CS04_NormalGate", CFrame.lookAt(r13 + Vector3.new(0, 7, 4), r13 + Vector3.new(0, 6, -14)))
				clientBus:Fire("ShowSubtitle", {
					speaker = "NORMAL ENDING • FAJAR HARI 7",
					text = "Gerbang segel baja R13 tertutup rapat dan shift 7 harimu selesai. Kamu berhasil keluar selamat lewat Gerbang R02...",
					duration = shot1Dur,
				})
				if not tweenCameraShot(cam, n1Start, n1End, shot1Dur, myRun) then
					return
				end
				-- Clean cut to outdoor R02/R05 dawn (never flies through 284 studs of solid mountain!)
				playSFX("sfx_sos_phone_ring", 0.45)
				local n2Start = getCutsceneCam("CS04_NormalR02", CFrame.lookAt(r02 + Vector3.new(-16, 9, 14), r05 + Vector3.new(0, 5, 0)))
				local n2End = getCutsceneCam("CS04_NormalEnd", CFrame.lookAt(r02 + Vector3.new(-2, 8, 4), r05 + Vector3.new(0, 5, 0)))
				clientBus:Fire("ShowSubtitle", {
					speaker = "DARI BALIK BETON TEROWONGAN...",
					text = "...namun sayup-sayup di kejauhan, dering telepon darurat SOS terdengar kembali berbunyi.",
					duration = shot2Dur,
				})
				tweenCameraShot(cam, n2Start, n2End, shot2Dur, myRun)
			end
		end
	end)

	-- Clean guaranteed restoration even if skipped, interrupted, or player respawned mid-cutscene
	fadeCurtain(0, 0.22)
	task.wait(0.24)
	setLetterbox(false)

	local curCam = workspace.CurrentCamera
	local curHum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if curCam then
		curCam.CameraType = if prevCamType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else prevCamType
		curCam.FieldOfView = prevFov
		if curHum then
			curCam.CameraSubject = curHum
		end
	end
	local restoreHum = curHum or (if hum and hum.Parent then hum else nil)
	if restoreHum and restoreHum.Parent then
		local isHiding = localPlayer:GetAttribute("Inunaki_IsHiding") == true or localPlayer:GetAttribute("IsHidden") == true
		local isDowned = localPlayer:GetAttribute("Inunaki_IsDowned") == true or localPlayer:GetAttribute("IsDowned") == true
		if isHiding then
			restoreHum.WalkSpeed = 0
			restoreHum.JumpPower = 0
		elseif isDowned then
			restoreHum.WalkSpeed = 2
			restoreHum.JumpPower = 0
		else
			restoreHum.WalkSpeed = if savedWalkSpeed > 0 then savedWalkSpeed else 14
			restoreHum.JumpPower = if savedJumpPower > 0 then savedJumpPower else 50
		end
	end
	activeCutsceneId = nil
	clientBus:Fire("CutsceneState", { active = false, cutsceneId = cutsceneId })
	fadeCurtain(1, 0.35)

	if not okSuccess then
		warn("[CutsceneAudioController] Cutscene playback recovered cleanly for:", cutsceneId)
	end

	-- Notice: EndingRemote ("ShowEnding") is dispatched by server after CS-04; only fall back locally if caller passed pendingEndingPayload!
	if cutsceneId == "CS-04" and pendingEndingPayload ~= nil then
		clientBus:Fire("ShowEndingOverlay", pendingEndingPayload)
	end
end

local function requestSkip()
	if activeCutsceneId then
		cutsceneSkipRequested = true
		voiceSound:Stop()
		isDucked = false
		updateBgmVolume(0.6)
		if cutsceneRemote then
			cutsceneRemote:FireServer({ action = "Skip" })
		end
	end
end

skipBtn.MouseButton1Click:Connect(requestSkip)
UserInputService.InputBegan:Connect(function(input: InputObject, gp: boolean)
	if activeCutsceneId and not gp and (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonB) then
		requestSkip()
	end
end)

-- =========================================================================
-- 4. PROXIMITY TENSION LAYER (Soft edge vignette when hostile entity is close)
-- =========================================================================
local heartbeatAccum = 0
local serverNearestDist = 999
local serverChasing = false
local serverProxExpire = 0

RunService.RenderStepped:Connect(function(dt: number)
	if activeCutsceneId or os.clock() < softScareUntil then
		return
	end
	local char = localPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return
	end

	local serverProxFresh = os.clock() < serverProxExpire
	local nearestDist = if serverProxFresh then serverNearestDist else 999
	local isChased = serverProxFresh and serverChasing
	local complex = workspace:FindFirstChild("InunakiComplex")
	local entitiesFolder = complex and complex:FindFirstChild("Entities")
	if entitiesFolder then
		for _, ent in ipairs(entitiesFolder:GetChildren()) do
			if ent:IsA("Model") and ent:GetAttribute("IsHostile") ~= false then
				local nameLower = string.lower(ent.Name)
				-- Skip friendly NPCs (Kakek Genji / Turis Rina)
				if not string.find(nameLower, "genji") and not string.find(nameLower, "rina") then
					local pos = ent:GetPivot().Position
					local d = (pos - hrp.Position).Magnitude
					if d < nearestDist then
						nearestDist = d
					end
				end
			end
		end
	end

	if nearestDist < 42 or isChased then
		local closeness = math.clamp(1 - (nearestDist / 42), 0, 1)
		if isChased then
			closeness = math.max(closeness, 0.72)
		end
		local comfort = localPlayer:GetAttribute("Inunaki_ComfortMode") == true
		local pulseSpeed = 2.5 + closeness * 5.0
		heartbeatAccum += dt * pulseSpeed
		local pulse = (math.sin(heartbeatAccum) + 1) * 0.5
		local maxAlpha = if comfort then 0.88 else (0.92 - closeness * 0.28)
		scareFlash.BackgroundColor3 = Color3.fromRGB(92, 14, 18)
		scareFlash.BackgroundTransparency = math.clamp(1 - ((1 - maxAlpha) * (0.4 + 0.6 * pulse)), 0.64, 1)
	elseif scareFlash.BackgroundTransparency < 0.99 then
		scareFlash.BackgroundTransparency = math.min(1, scareFlash.BackgroundTransparency + dt * 1.4)
	end
end)

-- =========================================================================
-- 5. REMOTE & CLIENTBUS BINDINGS
-- =========================================================================
if cutsceneRemote then
	cutsceneRemote.OnClientEvent:Connect(function(payload: any)
		if type(payload) == "string" then
			task.spawn(playCutscene, payload, nil, nil, nil)
		elseif type(payload) == "table" then
			local csId = tostring(payload.cutsceneId or payload.id or payload.cutscene or "CS-01")
			local variant = payload.endingId or payload.variant or payload.endingType or payload.branch
			local dur = tonumber(payload.duration or payload.durationSec)
			task.spawn(playCutscene, csId, if variant ~= nil then tostring(variant) else nil, payload.endingPayload, dur)
		end
	end)
end

if stateSyncRemote then
	stateSyncRemote.OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" then
			return
		end
		local d = payload.day or payload.Day or payload.currentDay
		if type(d) == "number" and d ~= currentDay then
			currentDay = math.clamp(math.floor(d), 1, 7)
			updateBgmVolume(1.5)
		end
		if type(payload.playVoice) == "string" then
			playVoice(payload.playVoice, payload.suppressSubtitle == true)
		end
		if type(payload.playSfx) == "string" then
			playSFX(payload.playSfx, tonumber(payload.sfxVolume), payload.sfxPosition)
		end
		if payload.softScare == true or payload.jumpscare == true then
			triggerSoftScareVisual(tonumber(payload.intensity))
		end
	end)
end

-- Note: ObjectivePuzzleServer sends CutsceneEvent ("CS-04") first and then fires EndingRemote ("ShowEnding") on completion,
-- so CutsceneAudioController does NOT re-trigger CS-04 on EndingRemote (prevents double playback).

clientBus.Event:Connect(function(eventType: string, payload: any)
	if eventType == "SettingsChanged" and type(payload) == "table" then
		if payload.key == "Inunaki_MasterVol" or payload.key == "Inunaki_BgmVol" then
			updateBgmVolume(0.3)
		end
	elseif eventType == "DayChanged" and type(payload) == "table" then
		currentDay = math.clamp(tonumber(payload.day) or currentDay, 1, 7)
		updateBgmVolume(1.5)
	elseif eventType == "PlaySFX" and type(payload) == "table" then
		playSFX(tostring(payload.key or ""), tonumber(payload.volumeScale), payload.worldPos)
	elseif eventType == "PlayVoice" and type(payload) == "table" then
		playVoice(tostring(payload.key or ""), payload.suppressSubtitle == true)
	elseif eventType == "PlayCutscene" and type(payload) == "table" then
		local variant = payload.endingId or payload.variant or payload.endingType
		task.spawn(
			playCutscene,
			tostring(payload.cutsceneId or "CS-01"),
			if variant ~= nil then tostring(variant) else nil,
			payload.endingPayload,
			tonumber(payload.duration)
		)
	elseif eventType == "SoftScare" then
		triggerSoftScareVisual(type(payload) == "table" and tonumber(payload.intensity) or 0.55)
	elseif eventType == "ServerEntityProximity" and type(payload) == "table" then
		serverNearestDist = tonumber(payload.distance) or 999
		serverChasing = payload.chasing == true
		serverProxExpire = os.clock() + 1.5
	end
end)
