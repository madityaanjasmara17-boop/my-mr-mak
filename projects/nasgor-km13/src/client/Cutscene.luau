-- Cutscene player (prologue + 7 endings). Shots come from CutsceneData; each `event` is
-- staged here with client-only actors cloned from ReplicatedStorage.CutsceneActors and
-- small sets built far from the play area. Letterbox 2.39:1, typewriter subtitles, skip
-- (hold Space / hold the button) only for endings already seen, gentle mode skips the
-- jumpscare shots, and an end card with Main Lagi / Ke Lobi.

local ContextActionService = game:GetService("ContextActionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CutsceneData = require(Shared:WaitForChild("CutsceneData"))

local Audio = require(script.Parent.Audio)
local UI = require(script.Parent.UI)
local World = require(script.Parent.World)

local Cutscene = {}

local C, F = UI.C, UI.F
local V = Vector3.new
local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local gui: ScreenGui
local refs: { [string]: any } = {}
local playing = false
local playToken = 0 -- bumped by stop(), so a running play() loop knows to abort
local skipRequested = false
local startedAt = 0
local finished: (string, string?) -> () = function() end
local send: (string, ...any) -> () = function() end

function Cutscene.setSender(fn)
	send = fn
end

function Cutscene.onFinished(fn)
	finished = fn
end

function Cutscene.playing(): boolean
	return playing
end

local uiScale = 1
function Cutscene.setScale(s: number)
	uiScale = s
	if refs.scale then
		refs.scale.Scale = s
	end
end

-------------------------------------------------------------------------------------------
-- Stage
-------------------------------------------------------------------------------------------
local stage = {}
local stageFolder: Folder? = nil
local hidden: { { inst: Instance, prop: string, value: any } } = {}
local lightingBackup: { [string]: any } = {}
local atmosphereBackup: { [string]: any } = {}
local threads: { thread } = {}
local context: any = {}

local function folder(): Folder
	if not stageFolder or not stageFolder.Parent then
		local f = Instance.new("Folder")
		f.Name = "CutsceneLocal"
		f.Parent = Workspace
		stageFolder = f
	end
	return stageFolder :: Folder
end

local function km(path: string): Instance?
	local node: Instance? = Workspace:FindFirstChild("KM13")
	for _, name in string.split(path, ".") do
		if not node then
			return nil
		end
		node = node:FindFirstChild(name)
	end
	return node
end

local function go(fn: () -> ())
	table.insert(threads, task.spawn(function()
		local ok, err = pcall(fn)
		if not ok then
			warn("[KM13] cutscene:", err)
		end
	end))
end

local function point(name: string): CFrame?
	local pair = Config.CAMERA[name]
	if pair then
		return CFrame.lookAt(pair[1], pair[2])
	end
	return nil
end

function stage.cam(cf: CFrame)
	camera.CFrame = cf
end

function stage.look(from: Vector3, to: Vector3)
	camera.CFrame = CFrame.lookAt(from, to)
end

function stage.camTween(cf: CFrame, seconds: number)
	TweenService:Create(camera, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = cf }):Play()
end

function stage.part(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		if k ~= "Parent" then
			(p :: any)[k] = v
		end
	end
	p.Parent = props.Parent or folder()
	return p
end

function stage.sign(part: BasePart, text: string, color: Color3?, face: Enum.NormalId?)
	local g = Instance.new("SurfaceGui")
	g.Face = face or Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 50
	g.Parent = part
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextScaled = true
	t.Text = text
	t.FontFace = F.heavy
	t.TextColor3 = color or Color3.fromRGB(30, 30, 30)
	t.Parent = g
end

local function isHumanoid(m: Model): boolean
	return m:FindFirstChildOfClass("Humanoid") ~= nil
end

local function liftFor(m: Model): number
	if isHumanoid(m) then
		return 3 * (m:GetAttribute("Scale") or 1)
	end
	return 0
end

-- An actor to clone: the local player's own copy first (Dimas and the kembaran wear each
-- player's avatar, in CutsceneActors.U<UserId>), then the shared one, then anyone's.
local function actorSource(name: string): Instance?
	local actors = ReplicatedStorage:FindFirstChild("CutsceneActors")
	if not actors then
		return nil
	end
	local own = actors:FindFirstChild("U" .. player.UserId)
	local found = (own and own:FindFirstChild(name)) or actors:FindFirstChild(name)
	if not found then
		for _, f in actors:GetChildren() do
			if f:IsA("Folder") and f:FindFirstChild(name) then
				return f:FindFirstChild(name)
			end
		end
	end
	return found
end

-- Clones an actor and stands it at a ground CFrame, optionally scaled.
function stage.actor(name: string, cf: CFrame, scale: number?): Model?
	local src = actorSource(name)
	if not src then
		warn("[KM13] missing actor", name)
		return nil
	end
	local m = src:Clone() :: Model
	if scale then
		-- before World.trackLocal caches the joints, which it re-applies every frame (as
		-- Night7.rise does on the server)
		m:ScaleTo(scale)
		for _, motor in m:GetDescendants() do
			local pivot = motor:GetAttribute("Pivot")
			if typeof(pivot) == "Vector3" then
				motor:SetAttribute("Pivot", pivot * scale)
			end
		end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = d.Name == "HumanoidRootPart" or d.Name == "Root"
			d.CanCollide = false
		elseif d:IsA("BillboardGui") then
			d:Destroy()
		end
	end
	m:PivotTo(cf + V(0, liftFor(m), 0))
	m.Parent = folder()
	if m:GetAttribute("Motion") then
		World.trackLocal(m)
	end
	return m
end

-- Unfinished walks, so a later place() or walk() of the same actor wins (matters when the
-- `cut` review aid stages earlier shots instantly and their walks are still running).
local walks: { [Model]: Tween } = setmetatable({}, { __mode = "k" }) :: any

local function stopWalk(m: Model)
	local tween = walks[m]
	if tween then
		walks[m] = nil
		tween:Cancel()
	end
end

function stage.place(m: Model, cf: CFrame)
	stopWalk(m)
	m:PivotTo(cf + V(0, liftFor(m), 0))
end

local animCache: { [Model]: { [string]: AnimationTrack } } = setmetatable({}, { __mode = "k" }) :: any

function stage.anim(m: Model?, name: string, speed: number?): AnimationTrack?
	if not m then
		return nil
	end
	local humanoid = m:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end
	local cache = animCache[m] or {}
	animCache[m] = cache
	local track = cache[name]
	if not track then
		local a = Instance.new("Animation")
		a.AnimationId = (Config.ANIM :: any)[name]
		local ok, loaded = pcall(function()
			return animator:LoadAnimation(a)
		end)
		if not ok then
			return nil
		end
		track = loaded
		track.Looped = name == "walk" or name == "idle" or name == "sit"
		cache[name] = track
	end
	for other, t in cache do
		if other ~= name and t.IsPlaying and (name == "walk" or name == "idle" or name == "sit") then
			t:Stop(0.2)
		end
	end
	track:Play(0.2, 1, speed or 1)
	return track
end

-- Moves an actor in a straight line over `seconds` (walk animation for R6 actors).
function stage.walk(m: Model?, to: CFrame, seconds: number, animSpeed: number?)
	if not m then
		return
	end
	stopWalk(m)
	local from = m:GetPivot()
	local target = to + V(0, liftFor(m), 0)
	stage.anim(m, "walk", animSpeed or 0.9)
	m:SetAttribute("Moving", true)
	local value = Instance.new("NumberValue")
	value.Changed:Connect(function(t)
		if m.Parent then
			m:PivotTo(from:Lerp(target, t))
		end
	end)
	local tween = TweenService:Create(value, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Value = 1 })
	walks[m] = tween
	tween:Play()
	tween.Completed:Once(function()
		if walks[m] == tween then
			walks[m] = nil
		end
		value:Destroy()
		if m.Parent then
			m:SetAttribute("Moving", false)
			stage.anim(m, "idle")
		end
	end)
end

function stage.fade(m: Model?, seconds: number, to: number?)
	if not m then
		return
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			TweenService:Create(d, TweenInfo.new(seconds), { Transparency = to or 1 }):Play()
		elseif d:IsA("Decal") then
			TweenService:Create(d, TweenInfo.new(seconds), { Transparency = to or 1 }):Play()
		end
	end
end

function stage.paint(m: Model?, color: Color3, transparency: number?, material: Enum.Material?)
	if not m then
		return
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Name ~= "Root" and d.Transparency < 1 then
			d.Color = color
			d.Material = material or Enum.Material.SmoothPlastic
			if transparency then
				d.Transparency = transparency
			end
			-- textured meshes (avatar head, hair) would keep their own colours
			if d:IsA("MeshPart") then
				d.TextureID = ""
			end
		elseif d:IsA("Decal") then
			d.Transparency = 1
		elseif d:IsA("SurfaceAppearance") then
			d:Destroy()
		elseif d:IsA("SpecialMesh") and not (d.Parent and d.Parent.Name == "Head") then
			-- (a head keeps its texture: the face decal only renders over it)
			d.TextureId = ""
		end
	end
end

-- Locally hides part of the level (restored after the cutscene).
function stage.hide(path: string)
	local node = km(path)
	if not node then
		return
	end
	local list = if node:IsA("BasePart") then { node } else node:GetDescendants()
	for _, d in list do
		if d:IsA("BasePart") then
			table.insert(hidden, { inst = d, prop = "Transparency", value = d.Transparency })
			d.Transparency = 1
		elseif d:IsA("SurfaceGui") or d:IsA("Light") then
			table.insert(hidden, { inst = d, prop = "Enabled", value = d.Enabled })
			d.Enabled = false
		end
	end
end

function stage.setProp(inst: Instance?, prop: string, value: any)
	if not inst then
		return
	end
	table.insert(hidden, { inst = inst, prop = prop, value = (inst :: any)[prop] })
	;(inst :: any)[prop] = value
end

function stage.light(clock: number, brightness: number?, atmosphere: Color3?, density: number?)
	Lighting.ClockTime = clock
	Lighting.Brightness = brightness or (if clock > 5.5 and clock < 18.5 then 1.6 else Config.LIGHTING.Brightness)
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	if atm then
		atm.Color = atmosphere or (if clock > 5.5 and clock < 18.5 then Color3.fromRGB(170, 170, 180) else Config.ATMOSPHERE.Color)
		atm.Density = density or (if clock > 5.5 and clock < 18.5 then 0.3 else Config.ATMOSPHERE.Density)
	end
end

function stage.night()
	stage.light(0)
end

function stage.bulb(on: boolean)
	local bulb = km("Warung.Bohlam")
	if bulb then
		local l = bulb:FindFirstChildOfClass("PointLight")
		stage.setProp(l, "Enabled", on)
		stage.setProp(bulb, "Material", if on then Enum.Material.Neon else Enum.Material.Glass)
	end
end

function stage.lamp(on: boolean)
	local head = km("LampuJalan.KepalaLampu")
	local light = head and head:FindFirstChildOfClass("SpotLight")
	if light then
		stage.setProp(light, "Enabled", on)
	end
	stage.setProp(km("LampuJalan.Bohlam"), "Material", if on then Enum.Material.Neon else Enum.Material.Glass)
end

function stage.emit(parent: Instance, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = parent
	return e
end

-- Head-space x of the default face decal's eyes (measured in play: the decal sits off
-- centre on the R6 head mesh), at y 0.24 on the front (z -0.6).
local DEFAULT_EYES = { -0.08, 0.18 }

local function headOf(m: Model?): BasePart?
	if not m then
		return nil
	end
	return (m:FindFirstChild("Head") or m:FindFirstChild("Kepala") or m:FindFirstChild("Wajah")) :: BasePart?
end

-- Close-up on an actor's face from `dist` studs in front.
function stage.face(m: Model?, dist: number?, side: number?)
	local head = headOf(m)
	if not head or not m then
		return
	end
	local pivot = m:GetPivot()
	local from = head.Position + pivot.LookVector * (dist or 2.6) + pivot.RightVector * (side or 0.4) + V(0, 0.2, 0)
	stage.look(from, head.Position)
end

local function rice(at: Vector3)
	stage.part({ Shape = Enum.PartType.Cylinder, Size = V(0.12, 1.2, 1.2), CFrame = CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(245, 245, 240) })
	stage.part({ Size = V(0.7, 0.35, 0.7), CFrame = CFrame.new(at + V(0, 0.2, 0)), Color = Color3.fromRGB(176, 110, 52), Material = Enum.Material.Sand })
end

-- Copy of the cart taken when a cutscene starts, before any shot hides the real one
-- (cloning the hidden cart would give an invisible copy).
local cartTemplate: Instance? = nil

local function cartClone(): Model?
	local cart = cartTemplate or km("Warung.Gerobak")
	if not cart then
		return nil
	end
	local c = cart:Clone()
	for _, d in c:GetDescendants() do
		if d:IsA("ProximityPrompt") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		end
	end
	c.Parent = folder()
	return c :: Model
end

-- Small sets far from the play area.
local sets: { [string]: boolean } = {}
function stage.set(name: string)
	if sets[name] then
		return
	end
	sets[name] = true
	if name == "house" then
		local x = 1000
		stage.part({ Size = V(60, 1, 60), CFrame = CFrame.new(x, -0.5, 0), Color = Color3.fromRGB(70, 80, 60), Material = Enum.Material.Grass })
		stage.part({ Size = V(18, 10, 12), CFrame = CFrame.new(x, 5, 8), Color = Color3.fromRGB(220, 210, 180), Material = Enum.Material.Concrete })
		stage.part({ Size = V(20, 1, 14), CFrame = CFrame.new(x, 10.5, 8) * CFrame.Angles(0, 0, 0), Color = Color3.fromRGB(150, 60, 40), Material = Enum.Material.Slate })
		local door = stage.part({ Size = V(3, 6, 0.3), CFrame = CFrame.new(x, 3, 1.9), Color = Color3.fromRGB(110, 70, 40), Material = Enum.Material.Wood })
		door.Name = "Pintu"
		local lamp = stage.part({ Size = V(0.6, 0.6, 0.6), Shape = Enum.PartType.Ball, CFrame = CFrame.new(x + 2.4, 6.5, 1.6), Color = Color3.fromRGB(255, 220, 160), Material = Enum.Material.Neon })
		local l = Instance.new("PointLight")
		l.Range = 14
		l.Brightness = 1.5
		l.Color = Color3.fromRGB(255, 214, 160)
		l.Parent = lamp
		stage.part({ Size = V(2.4, 2, 0.2), CFrame = CFrame.new(x - 5, 5, 1.9), Color = Color3.fromRGB(255, 220, 150), Material = Enum.Material.Neon, Transparency = 0.3 })
	elseif name == "warehouse" then
		local x = 1100
		stage.part({ Size = V(40, 1, 40), CFrame = CFrame.new(x, -0.5, 0), Color = Color3.fromRGB(40, 38, 36), Material = Enum.Material.Concrete })
		stage.part({ Size = V(30, 12, 1), CFrame = CFrame.new(x, 6, 8), Color = Color3.fromRGB(70, 60, 50), Material = Enum.Material.CorrodedMetal })
		for i = 1, 8 do
			stage.part({ Size = V(math.random(2, 4), math.random(1, 3), math.random(2, 4)), CFrame = CFrame.new(x + math.random(-12, 12), 1, math.random(-2, 7)) * CFrame.Angles(0, math.random() * 3, 0), Color = Color3.fromRGB(math.random(50, 90), math.random(45, 70), 40), Material = Enum.Material.CorrodedMetal })
		end
	elseif name == "restaurant" then
		local x = 1200
		stage.part({ Size = V(60, 1, 60), CFrame = CFrame.new(x, -0.5, 0), Color = Color3.fromRGB(60, 60, 64), Material = Enum.Material.Concrete })
		stage.part({ Size = V(34, 14, 14), CFrame = CFrame.new(x, 7, 10), Color = Color3.fromRGB(200, 60, 40), Material = Enum.Material.SmoothPlastic })
		local sign = stage.part({ Size = V(22, 3, 0.4), CFrame = CFrame.new(x, 12, 2.8), Color = Color3.fromRGB(255, 230, 120), Material = Enum.Material.Neon })
		stage.sign(sign, "NASGOR KM 13 — RESTO", Color3.fromRGB(160, 20, 20))
		for i = -6, 6 do
			local bulb = stage.part({ Size = V(0.6, 0.6, 0.6), Shape = Enum.PartType.Ball, CFrame = CFrame.new(x + i * 2.6, 14.6, 2.7), Color = Color3.fromHSV((i + 6) / 13, 0.8, 1), Material = Enum.Material.Neon })
			if i % 2 == 0 then
				local l = Instance.new("PointLight")
				l.Range = 12
				l.Brightness = 1.2
				l.Color = bulb.Color
				l.Parent = bulb
			end
		end
		-- lit windows, an open door and a warm flood on the serving table, so the front reads
		-- at night instead of as a black wall under the sign
		for _, wx in { -10.5, 10.5 } do
			stage.part({ Size = V(8, 4.5, 0.2), CFrame = CFrame.new(x + wx, 5, 2.95), Color = Color3.fromRGB(255, 214, 150), Material = Enum.Material.Neon, Transparency = 0.25 })
		end
		stage.part({ Size = V(4, 7, 0.2), CFrame = CFrame.new(x - 5, 3.5, 2.95), Color = Color3.fromRGB(255, 200, 130), Material = Enum.Material.Neon, Transparency = 0.15 })
		local flood = stage.part({ Size = V(0.2, 0.2, 0.2), CFrame = CFrame.new(x, 8, -4), Transparency = 1 })
		local l = Instance.new("PointLight")
		l.Range = 16
		l.Brightness = 1.6
		l.Color = Color3.fromRGB(255, 220, 170)
		l.Parent = flood
	end
end

local function clearStage()
	for _, t in threads do
		if coroutine.status(t) ~= "dead" then
			pcall(task.cancel, t)
		end
	end
	threads = {}
	if stageFolder then
		stageFolder:Destroy()
		stageFolder = nil
	end
	sets = {}
	for i = #hidden, 1, -1 do
		local h = hidden[i]
		if h.inst.Parent then
			pcall(function()
				(h.inst :: any)[h.prop] = h.value
			end)
		end
	end
	hidden = {}
	for k, v in lightingBackup do
		(Lighting :: any)[k] = v
	end
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	if atm then
		for k, v in atmosphereBackup do
			(atm :: any)[k] = v
		end
	end
end

-- No player's character may appear in cutscenes: they stand behind the cart, where the
-- actors play Dimas.
local function hideCharacters()
	for _, p in Players:GetPlayers() do
		local char = p.Character
		if char then
			for _, d in char:GetDescendants() do
				if d:IsA("BasePart") or d:IsA("Decal") then
					stage.setProp(d, "Transparency", 1)
				end
			end
		end
	end
end

local function backupLighting()
	lightingBackup = { ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness }
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	atmosphereBackup = if atm then { Color = atm.Color, Density = atm.Density, Decay = atm.Decay } else {}
end

-------------------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------------------
local cast: { [string]: Model? } = {}
local PLAYER_SPOT = CFrame.lookAt(Config.POS.player, Config.POS.player + V(0, 0, -1))
local COUNTER = CFrame.lookAt(Config.POS.counter, Config.POS.counter + V(0, 0, 1))

local GHOST_ACTOR = {
	pocong = "pocong", kuntilanak = "kuntilanak", tuyul = "tuyul", genderuwo = "genderuwo",
	ojol = "ojol", nenek = "nenek", sari_palsu = "sari_palsu", kembaran = "kembaran",
	penumpang98 = "Penumpang1", bapak_palsu = "BapakPalsu",
}

local Events: { [string]: (shot: any) -> () } = {}

-- Prologue
function Events.PrologSetup()
	stage.night()
	cast.karto = stage.actor("PakKarto", PLAYER_SPOT)
	stage.anim(cast.karto, "idle")
	Audio.ambience({ crickets = true, radio = "music" })
end
function Events.TarpGlow() end
function Events.KartoCook()
	Audio.play("sizzle", Config.POS.wok, { duration = 5 })
	go(function()
		task.wait(1.5)
		for _ = 1, 3 do
			Audio.play("tek", Config.POS.wok, { silentCaption = true })
			task.wait(0.35)
		end
	end)
end
function Events.KartoWrite()
	local paper = stage.part({ Size = V(0.9, 0.04, 1.2), CFrame = CFrame.new(0.2, 2.63, 0.3) * CFrame.Angles(0, 0.3, 0), Color = Color3.fromRGB(236, 226, 196) })
	Audio.play("paper", paper.Position)
	go(function()
		task.wait(3)
		Audio.play("paper", paper.Position, { silentCaption = true })
		paper.Size = V(0.45, 0.04, 0.6)
	end)
end
function Events.BanyanEyes()
	Audio.play("leaves", Config.POS.banyan + V(0, 10, 0), { duration = 6 })
	local tree = km("Beringin")
	go(function()
		task.wait(2)
		for _, p in (tree and tree:GetChildren() or {}) do
			if p.Name == "Mata" then
				stage.setProp(p, "Transparency", 0)
			end
		end
		task.wait(1.5)
		for _, p in (tree and tree:GetChildren() or {}) do
			if p.Name == "Mata" then
				(p :: BasePart).Transparency = 1
			end
		end
	end)
end
function Events.LampFlicker3()
	go(function()
		task.wait(1)
		for _ = 1, 3 do
			stage.lamp(false)
			Audio.play("lampBuzz", Config.POS.lamp + V(0, 13, -4), { silentCaption = true })
			task.wait(0.35)
			stage.lamp(true)
			task.wait(0.6)
		end
	end)
end
function Events.KartoTurn()
	Audio.ambience({ crickets = false })
	Audio.caption("[jangkrik berhenti]", "warn")
	go(function()
		task.wait(1.6)
		if cast.karto then
			stage.place(cast.karto, CFrame.lookAt(Config.POS.player, Config.POS.player + V(0, 0, 1)))
		end
	end)
end
function Events.MorningEmpty()
	if cast.karto then
		cast.karto:Destroy()
		cast.karto = nil
	end
	stage.light(6.4, 1.1, Color3.fromRGB(150, 150, 160), 0.4)
	stage.bulb(false)
	rice(V(-1.2, 2.66, 0.2))
	stage.part({ Size = V(1.2, 0.45, 1.2), CFrame = CFrame.new(-1.5, 0.22, 4.6) * CFrame.Angles(0, 0, math.rad(80)), Color = Color3.fromRGB(25, 25, 28), Material = Enum.Material.Fabric })
	local smoke = stage.part({ Size = V(0.5, 0.5, 0.5), CFrame = CFrame.new(Config.POS.wok + V(0, 0.4, 0)), Transparency = 1 })
	stage.emit(smoke, { Rate = 6, Lifetime = NumberRange.new(2), Speed = NumberRange.new(1), Size = NumberSequence.new(0.4, 1.4), Transparency = NumberSequence.new(0.6, 1), Color = ColorSequence.new(Color3.fromRGB(220, 220, 220)) })
	Audio.ambience({ crickets = false, dawn = true })
	Audio.play("rooster", nil, { volume = 0.5 })
end
function Events.DimasArrives()
	stage.night()
	stage.bulb(true)
	Audio.ambience({ crickets = true, dawn = false })
	cast.dimas = stage.actor("Dimas", CFrame.lookAt(V(-30, 0, -8), V(0, 0, -8)))
	stage.walk(cast.dimas, CFrame.lookAt(V(-4, 0, -6.5), V(10, 0, -6.5)), 7.5)
end
function Events.DimasDrawer()
	if cast.dimas then
		stage.place(cast.dimas, PLAYER_SPOT)
		stage.anim(cast.dimas, "idle")
	end
	local book = stage.part({ Size = V(0.8, 0.15, 1.1), CFrame = CFrame.new(-1.4, 2.7, 0.9), Color = Color3.fromRGB(120, 80, 50), Material = Enum.Material.Fabric })
	stage.sign(book, "Untuk Le", Color3.fromRGB(240, 220, 180), Enum.NormalId.Top)
	Audio.play("paper", book.Position)
end
function Events.Title()
	if cast.dimas then
		cast.dimas:Destroy()
		cast.dimas = nil
	end
	refs.title.Visible = true
	refs.title.TextTransparency = 1
	UI.tween(refs.title, 1.5, { TextTransparency = 0 })
	Audio.play("tekTek", Config.POS.wok)
end

-- E1
function Events.LightsOut()
	stage.bulb(false)
	stage.lamp(false)
	Audio.play("switch")
end
function Events.TurnAround(shot)
	local name = GHOST_ACTOR[context.lastKind or ""] or "pocong"
	-- five studs back, so the letterboxed frame holds a tall ghost's head and shoulders
	cast.ghost = stage.actor(name, CFrame.lookAt(V(0, 0, 8.6), V(0, 0, 0)))
	-- a thin cold mist puts the tree line behind it instead of a black void
	stage.light(0, nil, Color3.fromRGB(60, 72, 100), 0.42)
	-- end the turn on the face, whether the ghost is a tuyul or a genderuwo; aiming a
	-- little below the head keeps the face in the upper third with the shoulders in view
	local head = headOf(cast.ghost)
	if head then
		local eye = Config.CAMERA.Behind[1]
		stage.camTween(CFrame.lookAt(eye, head.Position - V(0, 0.6, 0)), shot.dur)
		-- the body shadows the root glow, so the face gets its own cold fill
		local key = Instance.new("Attachment")
		key.Parent = head
		key.WorldPosition = head.Position + (eye - head.Position).Unit * 1.6
		local fill = Instance.new("PointLight")
		fill.Range = 6
		fill.Brightness = 1.2
		fill.Color = Color3.fromRGB(150, 175, 220)
		fill.Parent = key
	end
	-- a faint cold light so the figure reads in the dark stall
	local root = cast.ghost and (cast.ghost:FindFirstChild("HumanoidRootPart") or cast.ghost.PrimaryPart)
	if root then
		local glow = Instance.new("PointLight")
		glow.Range = 9
		glow.Brightness = 0.7
		glow.Color = Color3.fromRGB(150, 175, 220)
		glow.Parent = root
	end
	Audio.play("breath", Config.POS.player + V(0, 4, 1.5))
end
function Events.DawnEmptyCart()
	if cast.ghost then
		cast.ghost:Destroy()
	end
	stage.light(6.4, 1.1, Color3.fromRGB(150, 150, 160), 0.4)
	rice(V(-1.2, 2.66, 0.2))
	stage.part({ Size = V(1.7, 0.08, 2.1), CFrame = CFrame.new(0.5, 0.05, 4.4) * CFrame.Angles(0, 0.4, 0), Color = Color3.fromRGB(30, 80, 50), Material = Enum.Material.Fabric })
	Audio.ambience({ crickets = false, dawn = true })
	Audio.play("rooster", nil, { volume = 0.4 })
end
function Events.PhoneBuzz()
	local phone = stage.part({ Size = V(0.5, 0.06, 0.95), CFrame = CFrame.new(0.6, 0.05, -3.2) * CFrame.Angles(0, 0.5, 0), Color = Color3.fromRGB(20, 20, 24) })
	stage.sign(phone, "IBU\nmemanggil", Color3.fromRGB(120, 220, 140), Enum.NormalId.Top)
	go(function()
		for _ = 1, 3 do
			Audio.play("phoneBuzz", phone.Position, { silentCaption = true })
			task.wait(1.4)
		end
	end)
end
function Events.NewSeller()
	stage.night()
	-- the new seller opens up: bulb and street lamp are back on
	stage.bulb(true)
	stage.lamp(true)
	Audio.ambience({ crickets = true, dawn = false })
	cast.seller = stage.actor("Seller", PLAYER_SPOT)
	stage.anim(cast.seller, "idle")
	Audio.play("tekTek", Config.POS.wok)
end
function Events.PlayerGhostWalks()
	cast.pale = stage.actor("DimasPucat", CFrame.lookAt(V(0, 0, -26), V(0, 0, 0)))
	stage.walk(cast.pale, COUNTER, 9, 0.6)
end
function Events.AvatarFace()
	if cast.pale then
		stage.place(cast.pale, COUNTER)
		stage.anim(cast.pale, "idle")
		stage.face(cast.pale, 2.4, 0)
	end
end

-- E2
function Events.PickupArrives()
	stage.light(6.8, 1.3)
	Audio.ambience({ crickets = false, dawn = true })
	cast.dimas = stage.actor("Dimas", PLAYER_SPOT)
	cast.pickup = stage.actor("Pikap", CFrame.lookAt(V(-60, 0, -16), V(0, 0, -16)))
	if cast.pickup then
		local m = cast.pickup
		local from = m:GetPivot()
		local to = CFrame.lookAt(V(-4, 0, -16), V(10, 0, -16))
		local v = Instance.new("NumberValue")
		v.Changed:Connect(function(t)
			m:PivotTo(from:Lerp(to, t))
		end)
		TweenService:Create(v, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = 1 }):Play()
	end
	go(function()
		task.wait(4)
		Audio.play("airBrake", V(-4, 2, -16), { caption = "[pintu mobil dibanting]" })
		cast.jago = stage.actor("BangJago", CFrame.lookAt(V(-2, 0, -12), V(0, 0, 0)))
		cast.a1 = stage.actor("AnakBuah", CFrame.lookAt(V(-5, 0, -12), V(0, 0, 0)))
		cast.a2 = stage.actor("AnakBuah", CFrame.lookAt(V(1, 0, -12), V(0, 0, 0)))
		stage.walk(cast.jago, COUNTER, 3)
		stage.walk(cast.a1, CFrame.lookAt(V(-3, 0, -5.5), V(0, 0, 0)), 3)
		stage.walk(cast.a2, CFrame.lookAt(V(3, 0, -5.5), V(0, 0, 0)), 3)
	end)
end
function Events.JagoPoints()
	if cast.jago then
		stage.place(cast.jago, COUNTER)
		stage.anim(cast.jago, "point")
	end
end
function Events.DimasHugsBook()
	if cast.dimas then
		stage.face(cast.dimas, 2.8, 0.6)
		local torso = cast.dimas:FindFirstChild("Torso") :: BasePart?
		if torso then
			stage.part({ Size = V(1.0, 1.3, 0.25), CFrame = torso.CFrame * CFrame.new(0, 0, -0.7), Color = Color3.fromRGB(120, 80, 50), Material = Enum.Material.Fabric })
		end
	end
end
function Events.CartTaken()
	stage.hide("Warung.Gerobak")
	local c = cartClone()
	if c and cast.pickup then
		local from = c:GetPivot()
		local to = CFrame.new(-4, 3.3, -15.4)
		local v = Instance.new("NumberValue")
		v.Changed:Connect(function(t)
			c:PivotTo(from:Lerp(to, t) + V(0, math.sin(t * math.pi) * 3, 0))
		end)
		TweenService:Create(v, TweenInfo.new(4), { Value = 1 }):Play()
		cast.cart = c
	end
	local board = stage.part({ Size = V(2, 0.1, 1.5), CFrame = CFrame.new(3.3, 0.1, -2.4) * CFrame.Angles(0, 0.4, 0), Color = Color3.fromRGB(245, 240, 225) })
	stage.sign(board, "NASI GORENG", Color3.fromRGB(150, 30, 30), Enum.NormalId.Top)
	Audio.play("thudTarp", V(3, 1, -2), { caption = "[logam berderak... papan menu jatuh]" })
end
function Events.DimasSitsPatok()
	for _, k in { "jago", "a1", "a2" } do
		if cast[k] then
			(cast[k] :: Model):Destroy()
			cast[k] = nil
		end
	end
	if cast.dimas then
		stage.place(cast.dimas, CFrame.lookAt(V(18.6, -1.5, -9.4), V(18.6, -1.5, -20)))
		stage.anim(cast.dimas, "sit")
	end
	local p, c = cast.pickup, cast.cart
	if p then
		local from = p:GetPivot()
		local cf = c and c:GetPivot()
		local v = Instance.new("NumberValue")
		v.Changed:Connect(function(t)
			local offset = V(t * 110, 0, 0)
			p:PivotTo(from + offset)
			if c and cf then
				c:PivotTo(cf + offset)
			end
		end)
		TweenService:Create(v, TweenInfo.new(8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Value = 1 }):Play()
	end
	Audio.caption("[mesin pikap menjauh]")
end
function Events.BanyanNods()
	Audio.play("leaves", Config.POS.banyan + V(0, 10, 0), { duration = 6 })
	local tree = km("Beringin")
	if tree then
		for _, p in tree:GetChildren() do
			if p.Name == "Daun" and p:IsA("BasePart") then
				stage.setProp(p, "CFrame", p.CFrame)
				TweenService:Create(p, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 3, true), { CFrame = p.CFrame * CFrame.Angles(math.rad(4), 0, 0) }):Play()
			end
		end
	end
end
function Events.WarehouseCart()
	stage.night()
	stage.set("warehouse")
	local c = cartClone()
	if c then
		c:PivotTo(CFrame.new(1100, c:GetPivot().Position.Y, 0))
		cast.wcart = c
		local bulb = stage.part({ Size = V(0.45, 0.6, 0.45), Shape = Enum.PartType.Ball, CFrame = CFrame.new(1100, 6.5, 0.4), Color = Color3.fromRGB(255, 226, 170), Material = Enum.Material.Neon })
		local l = Instance.new("PointLight")
		l.Range = 16
		l.Brightness = 2
		l.Color = Config.STALL_LIGHT.Color
		l.Parent = bulb
	end
	Audio.ambience({ crickets = true, dawn = false })
	Audio.play("tekTek", V(1100, 3, 0))
end
function Events.WarehouseWok()
	rice(V(1101.6, 3.1, 0))
	Audio.play("sizzle", V(1100, 3, 0), { duration = 4 })
	for i = 1, 3 do
		local p = stage.actor("pocong", CFrame.lookAt(V(1097 - i * 2.2, 0, 4 + i * 1.4), V(1100, 0, 0)))
		stage.paint(p, Color3.fromRGB(12, 12, 14))
	end
end

-- E3
local function stallCopies()
	local warung = km("Warung")
	if not warung then
		return
	end
	for _, x in { -300, 300, -600, 600, -60 } do
		local c = warung:Clone()
		for _, d in c:GetDescendants() do
			if d:IsA("ProximityPrompt") or d:IsA("Light") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
			end
		end
		c:PivotTo(c:GetPivot() + V(x, 0, 0))
		c.Parent = folder()
	end
end
function Events.DimasPassesPatok()
	stage.night()
	cast.dimas = stage.actor("Dimas", CFrame.lookAt(V(12, 0, -8.5), V(40, 0, -8.5)))
	stage.walk(cast.dimas, CFrame.lookAt(V(30, 0, -8.5), V(60, 0, -8.5)), 6)
end
function Events.DimasRunsFog()
	if not cast.dimas then
		return
	end
	stage.place(cast.dimas, CFrame.lookAt(V(30, 0, -8.5), V(60, 0, -8.5)))
	stage.walk(cast.dimas, CFrame.lookAt(V(110, 0, -8.5), V(160, 0, -8.5)), 8, 1.8)
	Audio.play("breathHeavy", nil, { duration = 6 })
	go(function()
		local start = os.clock()
		while os.clock() - start < 8 and cast.dimas and cast.dimas.Parent do
			local p = cast.dimas:GetPivot().Position
			camera.CFrame = CFrame.lookAt(p + V(-2, 1.5, -9), p + V(2, 0, 0))
			RunService.RenderStepped:Wait()
		end
	end)
end
function Events.DoubleCooks()
	if cast.dimas then
		cast.dimas:Destroy()
	end
	cast.double = stage.actor("Dimas", PLAYER_SPOT)
	if cast.double then
		cast.double:SetAttribute("WatchPlayer", true)
		World.trackLocal(cast.double)
	end
	Audio.play("tekTek", Config.POS.wok)
end
function Events.DimasLooksBack()
	stallCopies()
	cast.dimas = stage.actor("Dimas", CFrame.lookAt(V(-10, 0, -8.5), V(0, 0, -8.5)))
	if cast.dimas then
		stage.face(cast.dimas, 3, 0)
		go(function()
			task.wait(3)
			local head = headOf(cast.dimas)
			if head then
				stage.camTween(CFrame.lookAt(head.Position + V(1.5, 0.5, 0), head.Position + V(-40, -1, 0)), 1.2)
			end
			Audio.play("drone", nil, { duration = 5 })
		end)
	end
end
function Events.RibbonRoad()
	if cast.dimas then
		cast.dimas:Destroy()
		cast.dimas = nil
	end
	stage.light(0, 0.6, Config.ATMOSPHERE.Color, 0.25)
	Audio.play("wind", nil, { duration = 10 })
end
function Events.UcupWatches()
	stage.light(0)
	cast.ucup = stage.actor("Ucup", CFrame.lookAt(V(-29.5, 0, -6), V(-29.5, 0, -12)))
	go(function()
		for _ = 1, 3 do
			local d = stage.actor("Dimas", CFrame.lookAt(V(-44, 0, -9), V(0, 0, -9)))
			stage.walk(d, CFrame.lookAt(V(-14, 0, -9), V(0, 0, -9)), 3.2)
			task.wait(3.3)
			if d then
				d:Destroy()
			end
		end
	end)
end
function Events.TinyDimas()
	cast.dimas = stage.actor("Dimas", CFrame.lookAt(V(-40, 0, -9), V(0, 0, -9)))
	stage.walk(cast.dimas, CFrame.lookAt(V(60, 0, -9), V(100, 0, -9)), 12)
end
function Events.PatokNumbers()
	Audio.play("heartbeat", nil, { duration = 8 })
end

-- E4
function Events.PlateToBapak()
	stage.night()
	cast.bapak = stage.actor("BapakPalsu", COUNTER)
	cast.dimas = stage.actor("Dimas", PLAYER_SPOT)
	rice(V(0, 2.66, -1.2))
	Audio.play("plate", V(0, 2.7, -1.2))
end
function Events.BapakWood()
	if not cast.bapak then
		return
	end
	stage.face(cast.bapak, 2.4, 0)
	local head = headOf(cast.bapak)
	if head then
		TweenService:Create(head, TweenInfo.new(3), { Color = Color3.fromRGB(96, 70, 44) }):Play()
		task.delay(1.5, function()
			head.Material = Enum.Material.Wood
		end)
	end
	Audio.play("creak", head and head.Position)
end
function Events.RootsWrap()
	local roots = Instance.new("Folder")
	roots.Name = "AkarLilit" -- removed in DimasSmiles: "Dimas" walks out of them
	roots.Parent = folder()
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		local root = stage.part({ Size = V(0.18, 0.2, 0.18), CFrame = CFrame.new(math.cos(a) * 1.1, 8, 3.4 + math.sin(a) * 1.1), Color = Color3.fromRGB(90, 70, 50), Material = Enum.Material.Wood, Parent = roots })
		TweenService:Create(root, TweenInfo.new(2 + i * 0.1), { Size = V(0.18, 8, 0.18), CFrame = CFrame.new(math.cos(a) * 0.8, 4, 3.4 + math.sin(a) * 0.8) }):Play()
	end
	Audio.play("leaves", V(0, 6, 3), { duration = 5 })
	Audio.play("breath", V(0, 4, 3))
	go(function()
		task.wait(3)
		UI.tween(refs.black, 2.5, { BackgroundTransparency = 0 })
	end)
end
function Events.DimasSmiles()
	refs.black.BackgroundTransparency = 1
	for _, k in { "bapak" } do
		if cast[k] then
			(cast[k] :: Model):Destroy()
		end
	end
	local roots = folder():FindFirstChild("AkarLilit")
	if roots then
		roots:Destroy()
	end
	stage.light(6.5, 1.3)
	if cast.dimas then
		stage.place(cast.dimas, CFrame.lookAt(V(0, 0, -4.2), V(0, 0, -17)))
		local head = headOf(cast.dimas)
		if head then
			stage.part({ Size = V(1.0, 0.1, 0.05), CFrame = head.CFrame * CFrame.new(0, -0.32, -0.62), Color = Color3.fromRGB(20, 10, 10) })
		end
	end
	Audio.ambience({ crickets = false, dawn = true })
	Audio.play("rooster", nil, { volume = 0.4 })
end
-- Ibu stands at z 0.6 in front of the door (z 1.75); Dimas stops far enough away that a
-- camera over her right shoulder sees his face past her 1.5-stud kerudung.
local HOUSE_DIMAS = CFrame.lookAt(V(1000, 0, -1.7), V(1000, 0, 0))
function Events.IbuHugs()
	stage.light(9, 1.4)
	stage.set("house")
	cast.ibu = stage.actor("Ibu", CFrame.lookAt(V(1000, 0, 0.6), V(1000, 0, -10)))
	if cast.dimas then
		stage.place(cast.dimas, CFrame.lookAt(V(1000, 0, -8), V(1000, 0, 0)))
		stage.walk(cast.dimas, HOUSE_DIMAS, 4)
	end
end
function Events.YellowEyes()
	if not cast.dimas then
		return
	end
	stage.place(cast.dimas, HOUSE_DIMAS)
	local head = headOf(cast.dimas)
	if head then
		-- from above her right shoulder: the sight line clears the kerudung by 0.8 studs and
		-- she fills the lower left of the frame
		stage.look(V(1002.9, 5.6, 1.3), head.Position)
		go(function()
			task.wait(2)
			-- over the eyes of the default face
			for _, x in DEFAULT_EYES do
				local eye = stage.part({ Size = V(0.14, 0.12, 0.04), CFrame = head.CFrame * CFrame.new(x, 0.24, -0.6), Color = Color3.fromRGB(255, 210, 40), Material = Enum.Material.Neon })
				task.delay(1.2, function()
					eye:Destroy()
				end)
			end
			Audio.play("drone", nil, { duration = 3 })
		end)
	end
end
function Events.FaceInTrunk()
	stage.night()
	Audio.ambience({ crickets = true, dawn = false })
	local d = actorSource("Dimas")
	local head = d and d:FindFirstChild("Head")
	local cf = CFrame.lookAt(V(-4, 6.5, 21.7), V(-4, 6.5, 0))
	if head and head:IsA("BasePart") then
		local h = head:Clone()
		for _, c in h:GetChildren() do
			if not c:IsA("SpecialMesh") and not c:IsA("Decal") then
				c:Destroy()
			end
		end
		h.Anchored = true
		h.CFrame = cf
		h.Color = Color3.fromRGB(110, 84, 58)
		h.Material = Enum.Material.Wood
		h.Size = h.Size * 1.6
		local mesh = h:FindFirstChildOfClass("SpecialMesh")
		if mesh then
			mesh.Scale = mesh.Scale * 1.6
			mesh.TextureId = "" -- the avatar head's skin texture would hide the bark colour
		end
		h.Parent = folder()
	end
	stage.part({ Size = V(0.7, 0.45, 0.1), CFrame = cf * CFrame.new(0, -0.6, -1.0), Color = Color3.fromRGB(10, 6, 4) })
	Audio.play("whisper", V(-4, 6, 21))
end
function Events.GhostQueue()
	cast.dimas = cast.dimas or stage.actor("Dimas", PLAYER_SPOT)
	if cast.dimas then
		stage.place(cast.dimas, PLAYER_SPOT)
	end
	for i, name in { "pocong", "kuntilanak", "tuyul", "genderuwo", "nenek" } do
		stage.actor(name, CFrame.lookAt(V(-3 - i * 3.2, 0, -7.5), V(0, 0, -7.5)))
	end
	Audio.play("tekTek", Config.POS.wok)
end

-- E5
local function mbah(cf: CFrame): Model?
	local m = stage.actor("mbah_beringin", cf, 1.5)
	if m then
		World.trackLocal(m)
	end
	return m
end
function Events.MbahOffersPlate()
	stage.night()
	cast.mbah = mbah(CFrame.lookAt(V(-4, 0, 17), V(-4, 0, 0)))
	cast.dimas = stage.actor("Dimas", CFrame.lookAt(V(-5, 0, 11.4), V(-4, 0, 17)))
	-- Mbah's trunk ends at z 15.2 and his arms hang down, so two roots hold the plate out
	-- toward Dimas, tilted so the rice and frangipani show
	local offering = Instance.new("Model")
	offering.Name = "PiringMbah" -- fades with Mbah in KartoFalls
	offering.Parent = folder()
	local plateCF = CFrame.new(-4.2, 4.4, 13.6) * CFrame.Angles(math.rad(-35), 0, 0)
	stage.part({ Shape = Enum.PartType.Cylinder, Size = V(0.12, 1.3, 1.3), CFrame = plateCF * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(245, 245, 240), Parent = offering })
	stage.part({ Size = V(0.7, 0.3, 0.7), CFrame = plateCF * CFrame.new(0, 0.2, 0), Color = Color3.fromRGB(176, 110, 52), Material = Enum.Material.Sand, Parent = offering })
	for _, x in { -0.3, 0.32 } do
		stage.part({ Size = V(0.26, 0.05, 0.26), CFrame = plateCF * CFrame.new(x, 0.37, -0.1) * CFrame.Angles(0, math.rad(45), 0), Color = Color3.fromRGB(252, 250, 244), Parent = offering })
		stage.part({ Size = V(0.1, 0.06, 0.1), CFrame = plateCF * CFrame.new(x, 0.39, -0.1), Color = Color3.fromRGB(250, 200, 60), Parent = offering })
	end
	for _, pair in { { V(-4.9, 5.6, 15.3), V(-4.45, 4.25, 13.7) }, { V(-3.4, 5.6, 15.3), V(-3.95, 4.25, 13.7) } } do
		local from, to = pair[1], pair[2]
		stage.part({ Size = V(0.22, 0.22, (to - from).Magnitude), CFrame = CFrame.lookAt((from + to) / 2, to), Color = Color3.fromRGB(90, 70, 50), Material = Enum.Material.Wood, Parent = offering })
	end
	-- low and to the east (outside the tent), so Mbah (15 studs tall) towers over Dimas,
	-- with his face, the plate and Dimas's head all in frame
	stage.look(V(0.2, 3.4, 7.6), V(-4.2, 7.4, 14.6))
	Audio.play("drone", nil, { duration = 8 })
end
function Events.DimasEats()
	local head = headOf(cast.dimas)
	if cast.dimas and head then
		stage.face(cast.dimas, 2.6, 0.8)
		-- a spoonful from Mbah's plate comes in from the right of the close-up
		local from = V(-4.2, 4.6, 13.6)
		local mouth = (head.CFrame * CFrame.new(0, -0.2, -0.75)).Position
		local reach = CFrame.lookAt(mouth + (from - mouth).Unit * 0.35, mouth)
		-- part of Mbah's offering, so it fades with the plate in KartoFalls
		local offering = folder():FindFirstChild("PiringMbah") or folder()
		local spoon = stage.part({ Size = V(0.14, 0.05, 0.7), CFrame = CFrame.lookAt(from, mouth), Color = Color3.fromRGB(200, 200, 205), Material = Enum.Material.Metal, Parent = offering })
		local bite = stage.part({ Size = V(0.2, 0.1, 0.2), CFrame = spoon.CFrame * CFrame.new(0, 0.07, -0.25), Color = Color3.fromRGB(176, 110, 52), Material = Enum.Material.Sand, Parent = offering })
		go(function()
			task.wait(0.8)
			local info = TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			TweenService:Create(spoon, info, { CFrame = reach }):Play()
			TweenService:Create(bite, info, { CFrame = reach * CFrame.new(0, 0.07, -0.25) }):Play()
			task.wait(1.6)
			bite:Destroy()
			TweenService:Create(spoon, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { CFrame = CFrame.lookAt(from, mouth) }):Play()
		end)
	end
	Audio.caption("[Dimas menyuap]")
end
function Events.KartoFalls()
	-- the deal is struck: Mbah and his offering withdraw, the trunk opens and lets Pak Karto go
	stage.fade(cast.mbah, 1.5)
	local offering = folder():FindFirstChild("PiringMbah")
	if offering and offering:IsA("Model") then
		stage.fade(offering, 1.5)
	end
	stage.part({ Size = V(2.6, 4, 0.6), CFrame = CFrame.new(-4, 2.2, 21.6), Color = Color3.fromRGB(8, 6, 4) })
	Audio.play("woodCrack", V(-4, 3, 21))
	-- face down with his feet still at the opening; y -2.4 cancels the standing lift of 3
	cast.karto = stage.actor("PakKarto", CFrame.new(-3.3, -2.4, 18.9) * CFrame.Angles(math.rad(-80), 0, 0))
	-- cold moonlight, so the fallen body reads against the dark ground
	local moon = stage.part({ Size = V(0.2, 0.2, 0.2), CFrame = CFrame.new(-1.5, 7, 16), Transparency = 1 })
	local light = Instance.new("PointLight")
	light.Range = 14
	light.Brightness = 1.2
	light.Color = Color3.fromRGB(150, 170, 220)
	light.Parent = moon
	-- three-quarter view from the east: Dimas on the right, Pak Karto and the opening centre left
	stage.look(V(4.5, 5, 12.5), V(-4.5, 2, 16.5))
end
function Events.BusyMontage()
	if cast.mbah then
		cast.mbah:Destroy()
	end
	if cast.karto then
		cast.karto:Destroy()
	end
	stage.light(0, 0.8)
	stage.bulb(true)
	if cast.dimas then
		stage.place(cast.dimas, PLAYER_SPOT)
	end
	local montage = Instance.new("Folder")
	montage.Name = "Montase" -- removed when the story jumps 21 years ahead
	montage.Parent = folder()
	for i = 1, 6 do
		local m = stage.actor("Seller", CFrame.lookAt(V(-4 - i * 2.4, 0, -7.5), V(0, 0, -7.5)))
		if m then
			m.Parent = montage
			for _, d in m:GetChildren() do
				if d:IsA("BasePart") and d.Name == "Torso" then
					d.Color = Color3.fromHSV(i / 7, 0.5, 0.7)
				end
			end
		end
	end
	local banner = stage.part({ Size = V(12, 1.8, 0.2), CFrame = CFrame.new(0, 9.8, -5.3), Color = Color3.fromRGB(240, 200, 60), Parent = montage })
	stage.sign(banner, "NASGOR KM 13 — CABANG 7", Color3.fromRGB(160, 30, 30))
	Audio.play("crowd", nil, { duration = 14 })
	Audio.play("coins", V(0, 3.5, -1))
	go(function()
		task.wait(5)
		local c = point("C3")
		if c then
			stage.cam(c)
		end
		task.wait(5)
		local c5 = point("C5")
		if c5 then
			stage.cam(c5)
		end
	end)
end
function Events.KartoSilent()
	-- on the east chairs, away from the montage queue that stands right in front of the
	-- west bench; silent father on the left, Dimas smiling behind "PAK KARTO" on the right
	cast.karto = stage.actor("PakKarto", CFrame.lookAt(V(5.4, -0.5, -3.6), V(5.4, -1.3, -12)))
	stage.anim(cast.karto, "sit")
	stage.look(V(0.2, 3.7, -9.8), V(4.6, 2.8, -3.6))
end
function Events.Restaurant()
	-- twenty-one years later: nobody from the montage is left at the stall
	for _, k in { "dimas", "karto" } do
		if cast[k] then
			(cast[k] :: Model):Destroy()
			cast[k] = nil
		end
	end
	local montage = folder():FindFirstChild("Montase")
	if montage then
		montage:Destroy()
	end
	stage.set("restaurant")
	cast.old = stage.actor("DimasTua", CFrame.lookAt(V(1200, 0, 1.5), V(1200, 0, -10)))
	stage.part({ Size = V(6, 1.2, 2), CFrame = CFrame.new(1200, 0.6, -0.4), Color = Color3.fromRGB(150, 100, 60), Material = Enum.Material.Wood })
	for i, dx in { -4.6, -2.6, 2.6, 4.6 } do
		local m = stage.actor("Seller", CFrame.lookAt(V(1200 + dx, 0, -3), V(1200, 0, 1.5)))
		if m then
			for _, d in m:GetChildren() do
				if d:IsA("BasePart") and d.Name == "Torso" then
					d.Color = Color3.fromHSV(i / 5, 0.5, 0.75)
				end
			end
		end
	end
	Audio.play("crowd", nil, { duration = 12 })
end
function Events.BimaRuns()
	cast.old2 = stage.actor("DimasTua", PLAYER_SPOT)
	cast.bima = stage.actor("Bima", CFrame.lookAt(V(2, 0, 5), V(-4, 0, 20)))
	stage.walk(cast.bima, CFrame.lookAt(V(-4, 0, 19), V(-4, 0, 25)), 7, 1.6)
	-- C3 faces the road; this looks past old Dimas toward the banyan Bima runs to
	stage.look(V(5.5, 5, -0.5), V(-3, 2.5, 16))
	Audio.play("childGiggle", V(-2, 2, 12))
end
function Events.OldDimas()
	-- he turns to the tree his son ran to; the close-up then has the lit stall behind him
	if cast.old2 then
		stage.place(cast.old2, CFrame.lookAt(Config.POS.player, V(-4, 0, 20)))
	end
	stage.face(cast.old2, 2.4, 0.3)
	-- then he closes his eyes and does not follow: a skin-coloured band over the default
	-- face's eyes with two closed-lid lines (other faces are left alone)
	local head = headOf(cast.old2)
	local face = head and head:FindFirstChildOfClass("Decal")
	if head and face and face.Texture == "rbxasset://textures/face.png" then
		go(function()
			task.wait(4)
			stage.part({ Size = V(0.5, 0.17, 0.03), CFrame = head.CFrame * CFrame.new(0.05, 0.24, -0.6), Color = head.Color })
			for _, x in DEFAULT_EYES do
				stage.part({ Size = V(0.13, 0.025, 0.035), CFrame = head.CFrame * CFrame.new(x, 0.21, -0.61), Color = Color3.fromRGB(30, 25, 25) })
			end
		end)
	end
	Audio.play("whisper", nil, { duration = 6 })
end

-- E6
function Events.DimasToTree()
	stage.light(4.8, 0.6, Color3.fromRGB(70, 70, 90), 0.45)
	cast.dimas = stage.actor("Dimas", CFrame.lookAt(V(0, 0, 6.5), V(-4, 0, 20)))
	stage.walk(cast.dimas, CFrame.lookAt(V(-4, 0, 18.4), V(-4, 0, 25)), 7)
	-- three-quarter view from the east: he walks into frame and stops before the banyan
	stage.look(V(6.5, 4.2, 9.5), V(-4, 4.5, 20))
end
function Events.TrunkOpens()
	stage.part({ Size = V(2.6, 4, 0.6), CFrame = CFrame.new(-4, 2.2, 21.6), Color = Color3.fromRGB(8, 6, 4) })
	Audio.play("woodCrack", V(-4, 3, 21))
	-- sitting in the mouth of the opening, 2.5 studs from Dimas, so his face clears Dimas's head
	cast.karto = stage.actor("PakKarto", CFrame.lookAt(V(-4, -1.4, 20.9), V(-4, -1.4, 10)))
	stage.anim(cast.karto, "sit")
	local dawn = stage.part({ Size = V(0.2, 0.2, 0.2), CFrame = CFrame.new(-1.5, 6, 17), Transparency = 1 })
	local light = Instance.new("PointLight")
	light.Range = 12
	light.Brightness = 1.2
	light.Color = Color3.fromRGB(160, 175, 215)
	light.Parent = dawn
	-- high over Dimas's left shoulder, down at his father's face
	stage.look(V(1.2, 6, 15.5), V(-4, 3, 20.9))
end
function Events.ApronSlips()
	-- side close-up at waist height: Pak Karto's reaching hands and Dimas's apron
	stage.look(V(2.6, 3, 18.4), V(-3.4, 2, 19.4))
	local worn = cast.dimas and cast.dimas:FindFirstChild("Celemek")
	local hand = cast.karto and cast.karto:FindFirstChild("Right Arm")
	if not (worn and worn:IsA("BasePart") and hand and hand:IsA("BasePart")) then
		return
	end
	go(function()
		task.wait(2)
		-- the apron comes off in his hand
		local held = Instance.new("Model")
		held.Name = "CelemekBapak"
		held.Parent = folder()
		local cloth = stage.part({ Size = worn.Size, CFrame = worn.CFrame, Color = worn.Color, Material = Enum.Material.Fabric, Parent = held })
		held.PrimaryPart = cloth
		cast.apron = held
		for _, name in { "Celemek", "TaliCelemek" } do
			local p = (cast.dimas :: Model):FindFirstChild(name)
			if p and p:IsA("BasePart") then
				p.Transparency = 1
			end
		end
		-- hanging from his fist, turned toward the side camera
		local grip = hand.CFrame * CFrame.new(0, -1, 0)
		TweenService:Create(cloth, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(grip.Position + V(0, -0.9, 0)) * CFrame.Angles(0, math.rad(70), math.rad(10)),
		}):Play()
		Audio.play("tarp", nil, { caption = "[kain terlepas]" })
	end)
end
function Events.DimasEnters()
	-- Pak Karto crawls aside, still holding the apron, so Dimas walks past him into the tree
	if cast.karto then
		stage.place(cast.karto, CFrame.lookAt(V(-6.4, -1.4, 19.6), V(-4, -1.4, 21.5)))
		local hand = cast.karto:FindFirstChild("Right Arm")
		if cast.apron and hand and hand:IsA("BasePart") then
			cast.apron:PivotTo(CFrame.new((hand.CFrame * CFrame.new(0, -1, 0)).Position + V(0, -0.9, 0)) * CFrame.Angles(0, math.rad(70), math.rad(10)))
		end
	end
	if cast.dimas then
		stage.walk(cast.dimas, CFrame.lookAt(V(-4, 0, 22.2), V(-4, 0, 30)), 4, 0.6)
		go(function()
			task.wait(3)
			stage.fade(cast.dimas, 2)
		end)
	end
	stage.light(5.4, 0.9, Color3.fromRGB(110, 100, 120), 0.4)
	Audio.play("rooster", nil, { volume = 0.4 })
end
function Events.KartoHugsApron()
	stage.light(5.9, 1.1, Config.DAWN_ATMOSPHERE, 0.35)
	if cast.apron then
		cast.apron:Destroy() -- he now hugs it at the cart (the part below)
		cast.apron = nil
	end
	if cast.karto then
		stage.place(cast.karto, CFrame.lookAt(V(0, -1.2, -3.2), V(0, -1.2, -12)))
		stage.anim(cast.karto, "sit")
	end
	stage.part({ Size = V(1.2, 1.0, 0.1), CFrame = CFrame.new(0, 2.8, -3.9), Color = Color3.fromRGB(30, 80, 50), Material = Enum.Material.Fabric })
	Audio.ambience({ crickets = false, dawn = true })
end
function Events.DaySale()
	stage.light(13, 2)
	if cast.karto then
		stage.place(cast.karto, PLAYER_SPOT)
		stage.anim(cast.karto, "idle")
	end
	local sign = stage.part({ Size = V(4.5, 1.6, 0.15), CFrame = CFrame.new(-6, 4.5, -4.9), Color = Color3.fromRGB(250, 245, 230) })
	stage.sign(sign, "BUKA SIANG.\nMALAM TUTUP.", Color3.fromRGB(150, 30, 30))
	cast.ucup = stage.actor("Ucup", CFrame.lookAt(V(-5.6, 0.2, -4.6), V(-5.6, 0, -12)))
	stage.bulb(false)
	-- from the road, so the new sign reads (C3 sees its blank back past his head)
	stage.look(V(-3, 4.4, -12), V(-2.8, 3.6, -2))
	Audio.play("crowd", nil, { duration = 10, volume = 0.5 })
end
function Events.SpiritStall()
	stage.night()
	Audio.ambience({ crickets = true, dawn = false })
	-- the stall is closed at night now, and Dimas went into the tree in shot 4
	for _, k in { "karto", "ucup", "dimas" } do
		if cast[k] then
			(cast[k] :: Model):Destroy()
			cast[k] = nil
		end
	end
	stage.bulb(false)
	-- same orientation as the real cart: seller side toward the tree, buyers toward the road
	local c = cartClone()
	if c then
		c:PivotTo(CFrame.new(-4, c:GetPivot().Position.Y, 13.5))
		stage.paint(c, Color3.fromRGB(120, 190, 255), 0.55, Enum.Material.Neon)
	end
	-- the glow lights the passengers and Dimas, not only the cart itself
	local glow = stage.part({ Size = V(0.2, 0.2, 0.2), CFrame = CFrame.new(-4, 4.5, 13.5), Transparency = 1 })
	local light = Instance.new("PointLight")
	light.Range = 11
	light.Brightness = 1.6
	light.Color = Color3.fromRGB(120, 190, 255)
	light.Parent = glow
	cast.spirit = stage.actor("Dimas", CFrame.lookAt(V(-4, 0, 16.9), V(-4, 0, 8)))
	stage.paint(cast.spirit, Color3.fromRGB(140, 200, 255), 0.5, Enum.Material.Neon)
	-- keep his face, which paint hides; a transparent avatar head renders blank, so the
	-- head stays opaque: he smiles at the camera in shot 9
	local head = headOf(cast.spirit)
	local face = head and head:FindFirstChildOfClass("Decal")
	if head and face then
		head.Transparency = 0
		head.Material = Enum.Material.SmoothPlastic
		face.Transparency = 0.2
	end
	cast.passengers = {}
	for i = 1, 3 do
		local p = stage.actor("Penumpang" .. i, CFrame.lookAt(V(-6.5 + i * 1.6, 0, 10), V(-4, 0, 16)))
		table.insert(cast.passengers :: any, p)
	end
	-- diagonal from the south-west, inside the tent's corner pole: passengers at the counter
	-- on the left, the glowing cart and Dimas serving behind it, the banyan beyond (C4 sat
	-- inside the cart, and views from the road put the passengers in front of everything)
	stage.look(V(-9.5, 5.6, 8.2), V(-3.5, 3, 14.2))
	Audio.play("tekTek", V(-4, 3, 13.5), { volume = 0.5 })
end
function Events.PassengersRise()
	for _, p in (cast.passengers or {}) :: any do
		if p then
			local torso = p:FindFirstChild("Torso")
			if torso then
				stage.emit(torso, { Rate = 25, Lifetime = NumberRange.new(2), Speed = NumberRange.new(2), Color = ColorSequence.new(Color3.fromRGB(255, 240, 200)), LightEmission = 1, Size = NumberSequence.new(0.2), Acceleration = V(0, 3, 0) })
			end
			stage.walk(p, p:GetPivot() - V(0, 3, 0) + V(0, 6, 0), 8, 0)
			stage.fade(p, 7)
		end
	end
	Audio.play("chimes", nil, { duration = 10 })
end
function Events.SpiritSmile()
	-- he has stepped out beside the cart to face the road (a close-up from behind it would
	-- put the lens inside the glowing cart)
	if cast.spirit then
		stage.place(cast.spirit, CFrame.lookAt(V(1.6, 0, 14.6), V(1.6, 0, 0)))
	end
	stage.face(cast.spirit, 2.6, 0.2)
end

-- E7
function Events.PenebusCook()
	stage.light(4.9, 0.6, Color3.fromRGB(70, 70, 90), 0.45)
	cast.dimas = stage.actor("Dimas", PLAYER_SPOT)
	stage.part({ Size = V(16, 0.06, 0.25), CFrame = CFrame.new(0, 0.04, -5.6), Color = Color3.fromRGB(245, 245, 245), Material = Enum.Material.Sand })
	Audio.play("sizzle", Config.POS.wok, { duration = 7 })
	go(function()
		task.wait(2)
		for _ = 1, 3 do
			Audio.play("tek", Config.POS.wok, { silentCaption = true, volume = 0.6 })
			task.wait(0.5)
		end
	end)
end
function Events.PassengersWait()
	cast.passengers = {}
	for i = 1, 6 do
		local p = stage.actor("Penumpang" .. ((i - 1) % 3 + 1), CFrame.lookAt(V(-9 + i * 2.6, 0, -8.5), V(-9 + i * 2.6, 0, 0)))
		table.insert(cast.passengers :: any, p)
	end
	Audio.play("drip", V(0, 1, -8), { duration = 8 })
end
function Events.PassengersEat()
	local seats = { V(-6.6, -0.4, -4.2), V(-5.0, -0.4, -4.2), V(4.5, -0.5, -3.6), V(6.3, -0.5, -3.6), V(-2, 0, -5), V(2, 0, -5) }
	for i, p in (cast.passengers or {}) :: any do
		if p and seats[i] then
			stage.place(p, CFrame.lookAt(seats[i], seats[i] + V(0, 0, 1)))
			if i <= 4 then
				stage.anim(p, "sit")
			end
			rice(seats[i] + V(0, 2.9, 0.9))
		end
	end
	-- from the road shoulder: the passengers eating at the benches and the salt line Dimas
	-- laid (the wide C2 kept them small at the far edge of the frame)
	stage.look(V(-9, 4.2, -11), V(-1, 2.8, -3.5))
end
function Events.MbahRages()
	cast.mbah = mbah(CFrame.lookAt(V(-4, 0, 16), V(-4, 0, 0)))
	local roots = Instance.new("Folder")
	roots.Name = "AkarAmuk" -- cleared for the morning in BreakfastTogether
	roots.Parent = folder()
	for i = -3, 3 do
		local root = stage.part({ Size = V(0.5, 0.5, 2), CFrame = CFrame.new(i * 2.2, 14, -12), Color = Color3.fromRGB(80, 60, 40), Material = Enum.Material.Wood, Parent = roots })
		TweenService:Create(root, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = CFrame.new(i * 2.2, 0.6, -6.6) }):Play()
	end
	Audio.play("woodCrack", V(0, 2, -6))
	go(function()
		task.wait(0.5)
		Audio.play("thudTarp", V(0, 1, -6), { caption = "[akar berhenti tepat di garis garam]" })
	end)
	-- wide from the road: Mbah towering over the stall, the roots landing at the salt line in
	-- front of the eating passengers (C4 sat 3 studs from his trunk, the roots behind it)
	stage.look(V(2, 8, -22), V(-2, 4.5, 2))
end
function Events.BurnLetter()
	local letter = stage.part({ Size = V(0.9, 0.05, 1.2), CFrame = CFrame.new(Config.POS.stove + V(0, 0.9, 0)), Color = Color3.fromRGB(226, 210, 170) })
	stage.emit(letter, { Rate = 30, Lifetime = NumberRange.new(0.8), Speed = NumberRange.new(2), Color = ColorSequence.new(Color3.fromRGB(255, 160, 60)), LightEmission = 1, Size = NumberSequence.new(0.3, 0) })
	-- the black handprint on the contract evaporates first
	local print = stage.part({ Size = V(0.34, 0.02, 0.42), CFrame = letter.CFrame * CFrame.new(0.12, 0.035, 0.12), Color = Color3.fromRGB(14, 12, 12) })
	go(function()
		task.wait(1.2)
		local smoke = stage.emit(print, { Rate = 14, Lifetime = NumberRange.new(1.6), Speed = NumberRange.new(1.2), Color = ColorSequence.new(Color3.fromRGB(20, 20, 20)), Transparency = NumberSequence.new(0.2, 1), Size = NumberSequence.new(0.25, 0.9) })
		TweenService:Create(print, TweenInfo.new(1.6), { Transparency = 1 }):Play()
		task.wait(1.8)
		smoke.Enabled = false
	end)
	go(function()
		task.wait(3)
		TweenService:Create(letter, TweenInfo.new(3), { Transparency = 1, Size = V(0.2, 0.05, 0.2) }):Play()
		stage.emit(letter, { Rate = 10, Lifetime = NumberRange.new(2), Speed = NumberRange.new(1.5), Color = ColorSequence.new(Color3.fromRGB(30, 30, 30)), Transparency = NumberSequence.new(0.3, 1), Size = NumberSequence.new(0.3, 1.2) })
		-- burnt out: no smoke left over the stove in the morning shots
		task.wait(4)
		for _, e in letter:GetChildren() do
			if e:IsA("ParticleEmitter") then
				e.Enabled = false
			end
		end
	end)
	Audio.caption("[surat perjanjian terbakar — cap tangan hitam menguap]")
end
function Events.PassengersAscend()
	stage.light(5.7, 1.0, Config.DAWN_ATMOSPHERE, 0.35)
	for _, p in (cast.passengers or {}) :: any do
		if p then
			local torso = p:FindFirstChild("Torso")
			if torso then
				stage.emit(torso, { Rate = 25, Lifetime = NumberRange.new(2), Speed = NumberRange.new(2), Color = ColorSequence.new(Color3.fromRGB(255, 230, 170)), LightEmission = 1, Size = NumberSequence.new(0.25), Acceleration = V(0, 4, 0) })
			end
			stage.fade(p, 6)
		end
	end
	Audio.play("rooster", nil, { volume = 0.5 })
	Audio.ambience({ crickets = false, dawn = true })
end
function Events.MbahCollapses()
	if cast.mbah then
		for _, d in cast.mbah:GetDescendants() do
			if d:IsA("BasePart") and d.Name ~= "Root" then
				d.Anchored = true
				local target = d.CFrame * CFrame.new(0, -d.Position.Y + 0.3, 0) * CFrame.Angles(math.random() - 0.5, 0, math.random() - 0.5)
				TweenService:Create(d, TweenInfo.new(1 + math.random(), Enum.EasingStyle.Bounce), { CFrame = target }):Play()
			elseif d:IsA("Motor6D") then
				d.Enabled = false
			end
		end
	end
	-- back and above, so the heap reads (C4 is 5 studs from him and fills with one slab)
	stage.look(V(-0.5, 6.5, 5), V(-4, 2, 16))
	Audio.play("woodCrack", V(-4, 3, 16), { caption = "[Mbah Beringin runtuh menjadi kayu dan daun]" })
end
function Events.KartoReturns()
	-- what is left of Mbah crumbles away (the heap filled this close-up); father and son
	-- face each other on a diagonal, so Dimas's head does not hide his father's face
	stage.fade(cast.mbah, 0.8)
	cast.karto = stage.actor("PakKarto", CFrame.lookAt(V(-4.6, 0, 19.6), V(-3.2, 0, 17.8)))
	if cast.dimas then
		stage.place(cast.dimas, CFrame.lookAt(V(-3.2, 0, 17.8), V(-4.6, 0, 19.6)))
	end
	-- three-quarter close-up of Pak Karto, Dimas's hair soft at the right edge
	stage.look(V(-1.4, 4.8, 18.9), V(-4.6, 4.4, 19.6))
end
function Events.BreakfastTogether()
	stage.light(6.6, 1.8, Color3.fromRGB(190, 185, 200), 0.25)
	Audio.ambience({ crickets = false, dawn = true })
	if cast.mbah then
		cast.mbah:Destroy()
	end
	local roots = folder():FindFirstChild("AkarAmuk")
	if roots then
		roots:Destroy()
	end
	for _, p in (cast.passengers or {}) :: any do
		if p then
			p:Destroy()
		end
	end
	local seats = {
		{ "Dimas", V(-6.6, -0.4, -4.2) },
		{ "PakKarto", V(-5.0, -0.4, -4.2) },
		{ "Ucup", V(4.5, 0, -3.6) },
		{ "PakMin", V(6.3, -0.5, -3.6) },
	}
	for k, v in { dimas = 1, karto = 2 } do
		if cast[k] then
			(cast[k] :: Model):Destroy()
		end
		_ = v
	end
	for _, s in seats do
		local m = stage.actor(s[1], CFrame.lookAt(s[2], s[2] + V(0, 0, -1)))
		if s[1] ~= "Ucup" then
			stage.anim(m, "sit")
		end
	end
end
function Events.Plaque()
	-- on the halte wall left of the old news clipping (which covered it at x -27), with the
	-- plate and a flower on the floor below; C6 saw the road and missed the wall entirely
	local plaque = stage.part({ Size = V(3.2, 1.4, 0.15), CFrame = CFrame.new(-30.5, 4.6, -4.32), Color = Color3.fromRGB(70, 60, 40), Material = Enum.Material.Metal })
	stage.sign(plaque, "Mengenang 23 penumpang\nSinar Kemuning, 1998", Color3.fromRGB(240, 220, 160), Enum.NormalId.Front)
	rice(V(-30.5, 0.42, -6))
	stage.part({ Size = V(0.4, 0.2, 0.4), Shape = Enum.PartType.Ball, CFrame = CFrame.new(-29.6, 0.45, -6), Color = Color3.fromRGB(250, 246, 230) })
	stage.look(V(-28.6, 3.4, -11.5), V(-30.3, 2.6, -4.6))
end
function Events.HomeTogether()
	stage.set("house")
	stage.light(8, 1.6)
	cast.ibu = stage.actor("Ibu", CFrame.lookAt(V(1000, 0, 1.2), V(1000, 0, -10)))
	local d = stage.actor("Dimas", CFrame.lookAt(V(998.6, 0, -12), V(1000, 0, 0)))
	local k = stage.actor("PakKarto", CFrame.lookAt(V(1001.4, 0, -12), V(1000, 0, 0)))
	-- they stop 4.6 studs apart, so Ibu at the door shows between them
	stage.walk(d, CFrame.lookAt(V(997.7, 0, -2.8), V(1000, 0, 0)), 6)
	stage.walk(k, CFrame.lookAt(V(1002.3, 0, -2.8), V(1000, 0, 0)), 6)
	-- a little higher than the House preset, over their shoulders to her face
	stage.look(V(1000, 6.2, -13), V(1000, 4, 0))
end
function Events.CatBlink()
	stage.light(6.6, 1.8)
	-- in front of si Belang's face (the sitting pose faces north-east; the old angle saw the
	-- back of its head), so it looks into the lens and blinks slowly
	local cat = km("Kucing.Duduk")
	local head = cat and cat:FindFirstChild("Kepala")
	if not (cat and head and head:IsA("BasePart")) then
		stage.look(Config.POS.cat + V(-1.6, 1.4, -1.6), Config.POS.cat + V(0, 1.1, 0))
		return
	end
	stage.look(head.Position + head.CFrame.LookVector * 1.9 + V(0, 0.25, 0), head.Position + V(0, 0.05, 0))
	go(function()
		task.wait(1.4)
		for _, name in { "MataKanan", "MataKiri" } do
			local eye = cat:FindFirstChild(name)
			if eye and eye:IsA("BasePart") then
				local size = eye.Size
				stage.setProp(eye, "Size", size) -- restored with the stage
				local shut = TweenService:Create(eye, TweenInfo.new(0.35), { Size = V(size.X, 0.02, size.Z) })
				shut.Completed:Once(function()
					task.wait(0.35)
					TweenService:Create(eye, TweenInfo.new(0.4), { Size = size }):Play()
				end)
				shut:Play()
			end
		end
	end)
end

-------------------------------------------------------------------------------------------
-- UI
-------------------------------------------------------------------------------------------
function Cutscene.build()
	gui = UI.new("ScreenGui", {
		Name = "KM13Cutscene",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 30,
		Enabled = false,
		Parent = player:WaitForChild("PlayerGui"),
	})
	refs.scale = UI.new("UIScale", { Scale = uiScale, Parent = gui })
	refs.black = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = gui })
	refs.top = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2, Parent = gui })
	refs.bottom = UI.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2, Parent = gui })
	refs.caption = UI.text({
		Text = "",
		FontFace = F.body,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -28),
		Size = UDim2.new(0.8, 0, 0, 70),
		ZIndex = 3,
		Parent = gui,
	})
	refs.title = UI.text({
		Text = "NASI GORENG KM 13\n<font size=\"22\">Malam 1 · 22:00</font>",
		FontFace = F.heavy,
		TextSize = 54,
		TextColor3 = C.warm,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(800, 140),
		Visible = false,
		ZIndex = 4,
		Parent = gui,
	})
	refs.skip = UI.new("TextButton", {
		Text = "Tahan untuk lewati",
		FontFace = F.body,
		TextSize = 14,
		TextColor3 = C.muted,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.4,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 60),
		Size = UDim2.fromOffset(190, 34),
		Visible = false,
		ZIndex = 5,
		Parent = gui,
	})
	UI.corner(8).Parent = refs.skip
	refs.skipFill = UI.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.warm, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 4, Parent = refs.skip })
	UI.corner(8).Parent = refs.skipFill
	local holding = false
	local holdStart = 0
	local function begin()
		holding = true
		holdStart = os.clock()
		task.spawn(function()
			while holding and refs.skip.Visible do
				local t = (os.clock() - holdStart) / 1
				refs.skipFill.Size = UDim2.fromScale(math.clamp(t, 0, 1), 1)
				if t >= 1 then
					skipRequested = true
					holding = false
				end
				task.wait()
			end
			refs.skipFill.Size = UDim2.fromScale(0, 1)
		end)
	end
	refs.skip.MouseButton1Down:Connect(begin)
	refs.skip.MouseButton1Up:Connect(function()
		holding = false
	end)
	ContextActionService:BindActionAtPriority("KM13Skip", function(_, state, input)
		if not playing or not refs.skip.Visible then
			return Enum.ContextActionResult.Pass
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			-- PC: the cursor is hidden in first person, so a left click skips; not in the
			-- first second, so the click that set the scene off cannot skip it too
			if state == Enum.UserInputState.Begin and not UI.isTouch() and os.clock() - startedAt > 1 then
				skipRequested = true
			end
			return Enum.ContextActionResult.Sink
		end
		if state == Enum.UserInputState.Begin then
			begin()
		elseif state == Enum.UserInputState.End then
			holding = false
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.Space, Enum.KeyCode.ButtonA, Enum.UserInputType.MouseButton1)

	-- End card
	local card = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Visible = false, ZIndex = 10, Parent = gui })
	local body = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(760, 340), BackgroundTransparency = 1, ZIndex = 10, Parent = card })
	UI.list(nil, 12, Enum.HorizontalAlignment.Center).Parent = body
	refs.cardTitle = UI.text({ Text = "", FontFace = F.heavy, TextSize = 36, TextColor3 = C.warm, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 48), LayoutOrder = 1, ZIndex = 10, Parent = body })
	refs.cardTag = UI.text({ Text = "", FontFace = F.serif, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 60), LayoutOrder = 2, ZIndex = 10, Parent = body })
	refs.cardBadge = UI.text({ Text = "", TextSize = 16, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 3, ZIndex = 10, Parent = body })
	local row = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, LayoutOrder = 4, ZIndex = 10, Parent = body })
	UI.list(Enum.FillDirection.Horizontal, 12, Enum.HorizontalAlignment.Center).Parent = row
	refs.cardButtons = row
	refs.card = card
end

local function setButtons(onPick: (string) -> ())
	for _, c in refs.cardButtons:GetChildren() do
		if c:IsA("GuiButton") then
			c:Destroy()
		end
	end
	-- MAIN LAGI plays the night of the ending again; KE LOBI goes back to the lobby place.
	for i, pair in { { "MAIN LAGI", "again" }, { "KE LOBI", "lobby" } } do
		local b = UI.button({ Text = pair[1], Size = UDim2.fromOffset(220, 50), LayoutOrder = i, ZIndex = 11, Parent = refs.cardButtons }, function()
			onPick(pair[2])
		end, if i == 1 then "primary" else "ghost")
		b.ZIndex = 11
	end
end

local function typeCaption(text: string)
	local label = refs.caption :: TextLabel
	label.Text = text
	label.MaxVisibleGraphemes = 0
	local token = (label:GetAttribute("Token") or 0) + 1
	label:SetAttribute("Token", token)
	task.spawn(function()
		local n = utf8.len(text) or #text
		for i = 1, n do
			if label:GetAttribute("Token") ~= token then
				return
			end
			label.MaxVisibleGraphemes = i
			task.wait(1 / 40)
		end
		label.MaxVisibleGraphemes = -1
	end)
end

local function lineText(line: { string }): string
	return `<font color="#FFD696"><b>{line[1]}:</b></font> {line[2]}`
end

-- Plays a cutscene. data: { id, canSkip, gentle, lastKind, replay }
function Cutscene.play(data: any)
	if playing then
		return
	end
	local scene = CutsceneData[data.id]
	if not scene then
		warn("[KM13] unknown cutscene", data.id)
		return
	end
	playing = true
	playToken += 1
	local token = playToken
	local function stopped(): boolean
		return token ~= playToken
	end
	skipRequested = false
	context = data
	cast = {}
	backupLighting()
	local realCart = km("Warung.Gerobak")
	cartTemplate = realCart and realCart:Clone()
	hideCharacters()
	gui.Enabled = true
	refs.card.Visible = false
	refs.title.Visible = false
	refs.caption.Text = ""
	refs.black.BackgroundTransparency = 1
	refs.skip.Visible = data.canSkip == true
	refs.skip.Text = if UI.isTouch() or UI.isGamepad() then "Tahan untuk lewati" else "Klik kiri untuk lewati"
	startedAt = os.clock()
	UI.setModal("cutscene", false)
	camera.CameraType = Enum.CameraType.Scriptable
	-- 2.39:1 letterbox in screen pixels, converted to the scaled UI's units
	local bar = math.floor(camera.ViewportSize.Y * (1 - (camera.ViewportSize.X / 2.39) / camera.ViewportSize.Y) / 2)
	local barUnits = math.max(bar, 40) / uiScale
	UI.tween(refs.top, 0.4, { Size = UDim2.new(1, 0, 0, barUnits) })
	UI.tween(refs.bottom, 0.4, { Size = UDim2.new(1, 0, 0, barUnits) })

	if data.hold then
		gui:SetAttribute("ReviewShot", 0)
		gui:SetAttribute("ReviewNext", 0)
	end
	for index, shot in scene.shots do
		if skipRequested or stopped() then
			break
		end
		if shot.endCard or shot.postCredit then
			continue
		end
		-- Studio review aid (KM13Debug "cut"): earlier shots only stage their actors
		if data.fromShot and index < data.fromShot then
			if shot.event and Events[shot.event] then
				pcall(Events[shot.event], shot)
			end
			-- keep the staged actors but not their delayed effects (fades, flashes, cuts)
			for _, th in threads do
				if coroutine.status(th) ~= "dead" then
					pcall(task.cancel, th)
				end
			end
			threads = {}
			continue
		end
		if data.gentle and shot.scary then
			refs.black.BackgroundTransparency = 0
			task.wait(1)
			continue
		end
		refs.black.BackgroundTransparency = if shot.cam == "Black" then 0 else 1
		local from = point(shot.cam)
		if from then
			camera.CFrame = from
		end
		if shot.to then
			local to = point(shot.to)
			if to then
				stage.camTween(to, shot.dur)
			end
		end
		if shot.event and Events[shot.event] then
			local fn = Events[shot.event]
			go(function()
				fn(shot)
			end)
		end
		if shot.sfx then
			if shot.sfx == "crickets" then
				Audio.ambience({ crickets = true })
			else
				Audio.play(shot.sfx, nil, { silentCaption = shot.sfx == "stinger" and data.gentle })
			end
		end
		if shot.caption then
			typeCaption(shot.caption)
		elseif shot.line then
			typeCaption(lineText(shot.line))
		elseif shot.lines then
			go(function()
				for _, l in shot.lines do
					typeCaption(lineText(l))
					task.wait(shot.dur / #shot.lines)
				end
			end)
		else
			refs.caption.Text = ""
		end
		local t = 0
		while t < shot.dur and not skipRequested and not stopped() do
			t += task.wait()
		end
		-- Studio review aid (KM13Debug "cut" with hold): keep the shot's last frame up until
		-- the hold runs out or the reviewer sets ReviewNext to this shot's number
		if data.hold then
			gui:SetAttribute("ReviewShot", index)
			t = 0
			while t < data.hold and gui:GetAttribute("ReviewNext") ~= index and not skipRequested and not stopped() do
				t += task.wait()
			end
		end
	end
	if stopped() then
		return -- stop() already cleaned up; do not stage anything else
	end
	refs.caption.Text = ""
	refs.title.Visible = false

	if data.id == "Prolog" then
		Cutscene.stop()
		send("CutsceneDone", "Prolog")
		finished("Prolog")
		return
	end

	-- End card
	refs.black.BackgroundTransparency = 0
	refs.card.Visible = true
	refs.cardTitle.Text = scene.title
	refs.cardTag.Text = `“{scene.tagline}”`
	refs.cardBadge.Text = `Badge: {scene.badge}`
	refs.skip.Visible = false
	UI.setModal("cutscene", true)
	-- Post-credit beat (E7): the cat blinks.
	for _, shot in scene.shots do
		if shot.postCredit then
			task.delay(1.5, function()
				if playing and Events[shot.event] then
					-- the card steps aside for the beat (its title and buttons covered the cat)
					refs.card.Visible = false
					refs.black.BackgroundTransparency = 1
					Events[shot.event](shot)
					Audio.play("meow", Config.POS.cat)
					task.wait(shot.dur)
					if playing then
						refs.card.Visible = true
					end
				end
			end)
		end
	end
	setButtons(function(choice)
		Cutscene.stop()
		finished(data.id, choice)
	end)
end

function Cutscene.stop()
	playing = false
	playToken += 1
	clearStage()
	cast = {}
	refs.card.Visible = false
	refs.skip.Visible = false
	UI.tween(refs.top, 0.3, { Size = UDim2.new(1, 0, 0, 0) })
	UI.tween(refs.bottom, 0.3, { Size = UDim2.new(1, 0, 0, 0) })
	gui.Enabled = false
	UI.setModal("cutscene", false)
	camera.CameraType = Enum.CameraType.Custom
end

return Cutscene
