-- Client audio: ambience loops, positional cues with subtitles, NPC footsteps by type
-- (sandal, hop, heavy, small, drag, drip, silent) and the breathing at two Tanda.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sounds = require(Shared:WaitForChild("Sounds"))

local Audio = {}

local master = Instance.new("SoundGroup")
master.Name = "KM13Master"
master.Volume = 1
master.Parent = SoundService

local captionFn: ((string, string?) -> ())? = nil
local subtitles = true
local failed: { [string]: boolean } = {}

function Audio.setCaptionHandler(fn: (string, string?) -> ())
	captionFn = fn
end

function Audio.setSubtitles(on: boolean)
	subtitles = on
end

function Audio.setVolume(v: number)
	master.Volume = v
end

function Audio.caption(text: string?, kind: string?)
	if text and captionFn and subtitles then
		captionFn(text, kind)
	end
end

local function anchorAt(pos: Vector3): BasePart
	local p = Instance.new("Part")
	p.Name = "SoundAnchor"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.CFrame = CFrame.new(pos)
	p.Parent = Workspace.CurrentCamera
	return p
end

local function make(name: string, parent: Instance, opts: { [string]: any }?): Sound?
	local def = Sounds[name]
	if not def or def.id == "" then
		return nil
	end
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = if failed[def.id] and def.fallback then def.fallback else def.id
	s.Volume = (def.volume or 0.5) * ((opts and opts.volume) or 1)
	s.PlaybackSpeed = (def.speed or 1) * ((opts and opts.speed) or 1)
	s.Looped = def.looped == true
	s.SoundGroup = master
	s.RollOffMaxDistance = def.rolloff or 80
	s.RollOffMinDistance = 6
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.Parent = parent
	return s
end

-- Plays a one-shot cue. pos = world position (3D) or nil (2D). opts.ear = "left" puts it
-- just left of the camera. opts.duration stops looped sounds.
function Audio.play(name: string, pos: Vector3?, opts: { [string]: any }?): Sound?
	local def = Sounds[name]
	if not def then
		return nil
	end
	local o = opts or {}
	if not o.silentCaption then
		Audio.caption(o.caption or def.caption, o.kind or "sfx")
	end
	local parent: Instance = SoundService
	local anchor: BasePart? = nil
	local camera = Workspace.CurrentCamera
	if o.ear == "left" and camera then
		anchor = anchorAt((camera.CFrame * CFrame.new(-2.5, 0, 0.5)).Position)
		parent = anchor :: BasePart
	elseif pos then
		anchor = anchorAt(pos)
		parent = anchor :: BasePart
	end
	local s = make(name, parent, o)
	if not s then
		if anchor then
			anchor:Destroy()
		end
		return nil
	end
	s:Play()
	local life = o.duration or (if def.looped then 6 else 8)
	task.delay(life, function()
		if s.Parent then
			s:Stop()
		end
		if anchor then
			anchor:Destroy()
		else
			s:Destroy()
		end
	end)
	return s
end

-------------------------------------------------------------------------------------------
-- Ambience
-------------------------------------------------------------------------------------------
local loops: { [string]: Sound } = {}

local function loopSound(name: string, parent: Instance?): Sound?
	local s = loops[name]
	if s and s.Parent then
		return s
	end
	local made = make(name, parent or SoundService)
	if made then
		made.Looped = true
		loops[name] = made
	end
	return made
end

local function fade(s: Sound?, on: boolean, target: number?)
	if not s then
		return
	end
	local def = Sounds[s.Name]
	local vol = target or (def and def.volume) or 0.5
	if on then
		if not s.IsPlaying then
			s.Volume = 0
			s:Play()
		end
		game:GetService("TweenService"):Create(s, TweenInfo.new(1.2), { Volume = vol }):Play()
	else
		local t = game:GetService("TweenService"):Create(s, TweenInfo.new(0.6), { Volume = 0 })
		t:Play()
		t.Completed:Once(function()
			if s.Volume <= 0.01 then
				s:Stop()
			end
		end)
	end
end

local function radioPart(): BasePart?
	local km = Workspace:FindFirstChild("KM13")
	local r = km and km:FindFirstChild("Radio", true)
	return if r and r:IsA("BasePart") then r else nil
end

local state = { crickets = false, radio = "off", rain = false, drone = false, dawn = false }

function Audio.ambience(opts: { [string]: any })
	if opts.crickets ~= nil and opts.crickets ~= state.crickets then
		state.crickets = opts.crickets
		fade(loopSound("crickets"), opts.crickets)
	end
	if opts.radio ~= nil and opts.radio ~= state.radio then
		state.radio = opts.radio
		local part = radioPart()
		fade(loopSound("radioMusic", part), opts.radio == "music")
		fade(loopSound("radioNews", part), opts.radio == "news")
		fade(loopSound("radioStatic", part), opts.radio == "news", 0.15)
	end
	if opts.rain ~= nil and opts.rain ~= state.rain then
		state.rain = opts.rain
		fade(loopSound("rain"), opts.rain)
	end
	if opts.drone ~= nil and opts.drone ~= state.drone then
		state.drone = opts.drone
		fade(loopSound("drone"), opts.drone)
		fade(loopSound("whisperLoop"), opts.drone, 0.2)
	end
	if opts.dawn ~= nil and opts.dawn ~= state.dawn then
		state.dawn = opts.dawn
		fade(loopSound("birds"), opts.dawn)
	end
	fade(loopSound("wind"), true)
end

function Audio.stopAll()
	for _, s in loops do
		s:Stop()
	end
	state = { crickets = false, radio = "off", rain = false, drone = false, dawn = false }
end

-------------------------------------------------------------------------------------------
-- Footsteps and creature sounds
-------------------------------------------------------------------------------------------
local STEP = {
	step = { sound = "step", every = 0.45, caption = "[langkah sandal di kerikil]" },
	hop = { sound = "hop", every = 0.67, caption = "[duk... duk...]" },
	heavy = { sound = "stepHeavy", every = 0.85, caption = "[langkah berat... tanah bergetar pelan]" },
	small = { sound = "stepSmall", every = 0.22, caption = "[langkah kecil cepat]" },
	drag = { sound = "drag", every = 0.7, caption = "[sandal diseret]" },
	drip = { sound = "step", every = 0.5, caption = "[tetes air... langkah serempak]" },
	silent = { sound = nil, every = 1, caption = "[hening... tidak ada langkah]" },
}

type Walker = { last: Vector3?, timer: number, captioned: boolean, drip: Sound?, breath: Sound?, coin: number }
local walkers: { [Model]: Walker } = setmetatable({}, { __mode = "k" }) :: any

local function rootOf(model: Model): BasePart?
	return (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart) :: BasePart?
end

local breathTimer = 6
local marks = 0

function Audio.setMarks(n: number)
	marks = n
end

RunService.Heartbeat:Connect(function(dt)
	local camera = Workspace.CurrentCamera
	local camPos = camera and camera.CFrame.Position or Vector3.zero
	for _, folderName in { "Customers", "Effects" } do
		local folder = Workspace:FindFirstChild(folderName)
		if not folder then
			continue
		end
		for _, model in folder:GetChildren() do
			if not model:IsA("Model") then
				continue
			end
			local stepKind = model:GetAttribute("Step")
			local breath = model:GetAttribute("Breath")
			if not stepKind and not breath then
				continue
			end
			local root = rootOf(model)
			if not root then
				continue
			end
			local w = walkers[model]
			if not w then
				w = { last = root.Position, timer = 0, captioned = false, coin = 0 }
				walkers[model] = w
			end
			local pos = root.Position
			local moved = ((pos - (w.last :: Vector3)) * Vector3.new(1, 0, 1)).Magnitude
			w.last = pos
			local moving = moved > 0.02
			local dist = (pos - camPos).Magnitude
			local def = STEP[stepKind or ""]
			if def and moving then
				w.timer -= dt
				if not w.captioned and dist < 34 then
					w.captioned = true
					Audio.caption(def.caption, "sfx")
				end
				if def.sound and w.timer <= 0 and dist < 70 then
					w.timer = def.every
					Audio.play(def.sound, pos - Vector3.new(0, 2.5, 0), { silentCaption = true })
					if model.Name == "tuyul" then
						w.coin += 1
						if w.coin % 4 == 0 then
							Audio.play("coins", pos, { silentCaption = true, volume = 0.5 })
						end
					end
				end
			end
			if stepKind == "drip" and not w.drip then
				w.drip = make("drip", root)
				if w.drip then
					w.drip:Play()
				end
			end
			if breath and not w.breath then
				w.breath = make("breathHeavy", root)
				if w.breath then
					w.breath.Looped = true
					w.breath:Play()
				end
			end
		end
	end
	-- Two Tanda: breathing just behind the player.
	if marks >= 2 and camera then
		breathTimer -= dt
		if breathTimer <= 0 then
			breathTimer = math.random(7, 13)
			local behind = (camera.CFrame * CFrame.new(0.6, -0.4, 2.2)).Position
			Audio.play("breath", behind, { volume = 0.7 })
		end
	end
end)

-- Checks which sound ids fail to load and switches them to their fallback.
function Audio.preload()
	task.spawn(function()
		local list = {}
		for _, def in Sounds do
			if def.id ~= "" and not def.id:find("^rbxasset://") then
				local s = Instance.new("Sound")
				s.SoundId = def.id
				table.insert(list, s)
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(list, function(id, status)
				if status ~= Enum.AssetFetchStatus.Success then
					failed[id] = true
				end
			end)
		end)
	end)
end

return Audio
