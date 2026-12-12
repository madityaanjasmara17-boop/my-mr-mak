-- Sound on the client: cues the server announces (positional, attached to an instance or
-- flat), their directional subtitles (11.3), and the ambience that follows the mode and
-- the house phase (crickets stop at Murka, breathing in the walls, heartbeat near a ghost).

local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Sounds = require(ReplicatedStorage.Shared.Sounds)
local Util = require(ReplicatedStorage.Shared.Util)
local State = require(script.Parent.State)

local Audio = {}

Audio.onCaption = function(_text: string) end

local player = Players.LocalPlayer
local failed: { [string]: boolean } = {}
local loops: { [string]: Sound } = {}
local attachedLoops: { Sound } = {}
local emitterFolder: Folder? = nil

local function folder(): Folder
	if emitterFolder and emitterFolder.Parent then
		return emitterFolder
	end
	local f = Instance.new("Folder")
	f.Name = "RSCueEmitters"
	f.Parent = Workspace
	emitterFolder = f
	return f
end

local function idFor(name: string): string?
	local def = Sounds[name]
	if not def or def.id == "" then
		return nil
	end
	if failed[def.id] and def.fallback then
		return def.fallback
	end
	return def.id
end

local function makeSound(name: string, parent: Instance): Sound?
	local def = Sounds[name]
	local id = idFor(name)
	if not def or not id then
		return nil
	end
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = id
	s.Volume = (def.volume or 0.5) * (State.settings.volume or 1)
	s.PlaybackSpeed = def.speed or 1
	s.Looped = def.looped == true
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 4
	s.RollOffMaxDistance = def.rolloff or 60
	s.Parent = parent
	return s
end

local function caption(name: string, pos: Vector3?)
	local def = Sounds[name]
	if not def or not def.caption or State.settings.subtitles == false then
		return
	end
	local text = def.caption
	if pos then
		local cam = Workspace.CurrentCamera
		if cam then
			local dist = (cam.CFrame.Position - pos).Magnitude
			if dist > (def.rolloff or 60) * 0.85 then
				return
			end
			text = text:sub(1, 1) == "[" and (text:sub(1, -2) .. ", " .. Util.side(cam.CFrame, pos) .. "]") or (text .. "  [" .. Util.side(cam.CFrame, pos) .. "]")
		end
	end
	Audio.onCaption(text)
end

-- A subtitle without a sound (the sound itself plays from a replicated object).
function Audio.captionText(text: string, pos: Vector3?)
	if State.settings.subtitles == false then
		return
	end
	local cam = Workspace.CurrentCamera
	if pos and cam then
		if (cam.CFrame.Position - pos).Magnitude > 110 then
			return
		end
		text = text:sub(1, -2) .. ", " .. Util.side(cam.CFrame, pos) .. "]"
	end
	Audio.onCaption(text)
end

-- data: { n = name, p = Vector3?, i = Instance?, loop = bool?, global = bool? }
function Audio.cue(data: any)
	local name = data.n
	if name == "stop" then
		for _, s in attachedLoops do
			s:Destroy()
		end
		attachedLoops = {}
		return
	end
	local def = Sounds[name]
	if not def then
		return
	end
	local pos: Vector3? = data.p
	local parent: Instance = SoundService
	if data.i and data.i.Parent then
		local inst = data.i
		if inst:IsA("Model") then
			inst = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart") or inst
		end
		parent = inst
		if inst:IsA("BasePart") then
			pos = inst.Position
		end
	elseif pos then
		local a = Instance.new("Part")
		a.Name = "Cue"
		a.Anchored = true
		a.CanCollide = false
		a.CanQuery = false
		a.CanTouch = false
		a.Transparency = 1
		a.Size = Vector3.new(0.2, 0.2, 0.2)
		a.CFrame = CFrame.new(pos)
		a.Parent = folder()
		parent = a
	end
	caption(name, if data.global then nil else pos)
	local s = makeSound(name, parent)
	if not s then
		if parent ~= SoundService and parent.Name == "Cue" then
			parent:Destroy()
		end
		return
	end
	if data.loop then
		s.Looped = true
		table.insert(attachedLoops, s)
	end
	s:Play()
	if not s.Looped then
		local holder = parent
		task.delay(12, function()
			s:Destroy()
			if holder.Name == "Cue" and holder.Parent then
				holder:Destroy()
			end
		end)
	end
end

function Audio.play2D(name: string)
	Audio.cue({ n = name, global = true })
end

-------------------------------------------------------------------------------------------
-- Ambience
-------------------------------------------------------------------------------------------
local AMBIENCE = { "crickets", "wind", "drone", "eerie", "rain", "heartbeat", "wallBreath", "warehouse" }

local function loop(name: string): Sound?
	local s = loops[name]
	if s and s.Parent then
		return s
	end
	local made = makeSound(name, SoundService)
	if made then
		made.Looped = true
		made.Volume = 0
		made:Play()
		loops[name] = made
	end
	return made
end

local lastPhase = 1
local clockSounds: { [Instance]: Sound } = {}

local function ghostNear(): number
	local cam = Workspace.CurrentCamera
	if not cam then
		return math.huge
	end
	local best = math.huge
	for _, g in CollectionService:GetTagged("Ghost") do
		if g:IsA("Model") and g.Parent then
			local root = g:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root and root.Transparency < 1 then
				best = math.min(best, (root.Position - cam.CFrame.Position).Magnitude)
			end
		end
	end
	return best
end
Audio.ghostNear = ghostNear

function Audio.start()
	-- learn which ids fail so the fallbacks are used
	task.spawn(function()
		local list = {}
		for _, def in Sounds do
			if def.id ~= "" and def.id:find("rbxassetid") then
				local s = Instance.new("Sound")
				s.SoundId = def.id
				table.insert(list, s)
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(list, function(contentId, status)
				if status == Enum.AssetFetchStatus.Failure then
					failed[contentId] = true
				end
			end)
		end)
	end)
	for _, name in AMBIENCE do
		loop(name)
	end
	RunService.Heartbeat:Connect(function(dt)
		local want: { [string]: number } = {}
		local night = State.night
		local mode = State.mode
		if mode == "Night" and night then
			local phase = night.phase or 1
			want.crickets = if phase <= 2 then 0.4 else 0
			want.wind = 0.22
			want.drone = if phase >= 3 then 0.32 else 0.08
			want.eerie = if phase >= 4 then 0.3 else 0
			want.wallBreath = if phase >= 3 then 0.35 else 0
			want.rain = if night.rain then 0.6 else 0
			local near = ghostNear()
			local hb = 0
			if near < 24 then
				hb = (24 - near) / 24 * 0.8
			end
			if night.hunt then
				hb = math.max(hb, 0.5)
			end
			want.heartbeat = hb
			if phase ~= lastPhase then
				if phase >= 3 and lastPhase < 3 then
					caption("cricketsStop", nil)
				end
				lastPhase = phase
			end
		elseif mode == "Gudang" or mode == "Taksir" or mode == "Setor" or mode == "Waiting" then
			want.warehouse = 0.12
			want.crickets = 0.12
			want.wind = 0.08
			lastPhase = 1
		else
			want.wind = 0.1
		end
		local master = State.settings.volume or 1
		for _, name in AMBIENCE do
			local s = loops[name]
			if s then
				local def = Sounds[name]
				local target = (want[name] or 0) * master * ((def.volume or 0.5) / math.max(def.volume or 0.5, 0.01))
				s.Volume += (target - s.Volume) * math.clamp(dt * 1.5, 0, 1)
				if name == "heartbeat" then
					s.PlaybackSpeed = 0.9 + (want.heartbeat or 0) * 0.6
				end
			end
		end
		-- wall clocks tick (and stop for a moment when the house is restless)
		for _, c in CollectionService:GetTagged("WallClock") do
			if not clockSounds[c] and c:IsA("Model") and c.PrimaryPart then
				local s = makeSound("clockTick", c.PrimaryPart)
				if s then
					s.Looped = true
					s:Play()
					clockSounds[c] = s
				end
			end
		end
		for c, s in clockSounds do
			if not c.Parent then
				s:Destroy()
				clockSounds[c] = nil
			else
				local stopped = mode == "Night" and night and (night.phase or 1) >= 3
				s.Volume = if stopped or mode ~= "Night" then 0 else (Sounds.clockTick.volume or 0.25) * master
			end
		end
	end)
end

local _ = player
return Audio
