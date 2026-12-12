-- Client effects: the hidden camera (peeking out of a wardrobe, under a bed, behind a
-- curtain), the capture jumpscare (8.2: only when actually caught), fades and title cards,
-- the hunt (lights die, then pulse red, a low gong), the camera flash, pings, teammate
-- markers from the HT, flickering lamps when the house is restless.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)
local UI = require(script.Parent.UI)
local Hud = require(script.Parent.Hud)
local Audio = require(script.Parent.Audio)
local Lang = require(script.Parent.Lang)

local Fx = {}

local player = Players.LocalPlayer
local gui: ScreenGui
local fade: Frame
local fadeText: TextLabel
local flashFrame: Frame
local grade: ColorCorrectionEffect
local hideYaw, hidePitch = 0, 0
local shake = 0
local huntPulse = false
local chasedUntil = 0
local ghostOverride: any = nil

function Fx.build()
	gui = UI.gui("RSFx", 50)
	fade = UI.frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 10 })
	fadeText = UI.text(fade, "", { Size = UDim2.fromScale(0.7, 0.12), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Font = UI.TITLE_FONT, TextTransparency = 1, ZIndex = 11, MaxText = 44 })
	flashFrame = UI.frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, ZIndex = 9 })
	grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "RSFxGrade"
	grade.Parent = Lighting
	RunService.RenderStepped:Connect(Fx.step)
end

function Fx.fadeOut(text: string?, seconds: number?)
	fadeText.Text = Lang.t(text or "")
	UI.tween(fade, seconds or 0.8, { BackgroundTransparency = 0 })
	UI.tween(fadeText, seconds or 0.8, { TextTransparency = 0 })
end

function Fx.fadeIn(seconds: number?)
	UI.tween(fade, seconds or 1.2, { BackgroundTransparency = 1 })
	UI.tween(fadeText, seconds or 1.2, { TextTransparency = 1 })
end

-- Title card when a night starts: house name and the time.
function Fx.title(name: string, sub: string)
	fade.BackgroundTransparency = 0
	fadeText.TextTransparency = 0
	fadeText.Text = Lang.t(name) .. "\n<font size=\"22\">" .. sub .. "</font>"
	task.delay(2.4, function()
		Fx.fadeIn(1.6)
	end)
end

function Fx.flash(strength: number?)
	flashFrame.BackgroundTransparency = 1 - (strength or 0.9)
	UI.tween(flashFrame, 0.6, { BackgroundTransparency = 1 })
end

-------------------------------------------------------------------------------------------
-- Hiding camera
-------------------------------------------------------------------------------------------
local hiddenCurtains: { BasePart } = {}

function Fx.hide(data: any)
	State.set("hide", data)
	hideYaw, hidePitch = 0, 0
	local cam = Workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = data.cam
	-- behind a curtain the fabric becomes see-through for you
	hiddenCurtains = {}
	if data.model then
		for _, p in data.model:GetDescendants() do
			if p:IsA("BasePart") and p:GetAttribute("Curtain") then
				p.LocalTransparencyModifier = 0.6
				table.insert(hiddenCurtains, p)
			end
		end
	end
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
end

function Fx.unhide()
	State.set("hide", nil)
	for _, p in hiddenCurtains do
		p.LocalTransparencyModifier = 0
	end
	hiddenCurtains = {}
	local cam = Workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		cam.CameraSubject = hum
	end
end

-------------------------------------------------------------------------------------------
-- Capture
-------------------------------------------------------------------------------------------
function Fx.caught(data: any)
	local cam = Workspace.CurrentCamera
	local ghostModel = nil
	for _, g in CollectionService:GetTagged("Ghost") do
		if g.Name == data.ghost then
			ghostModel = g
		end
	end
	Audio.play2D("stinger")
	if ghostModel and ghostModel:FindFirstChild("Head") then
		local head = ghostModel.Head :: BasePart
		cam.CameraType = Enum.CameraType.Scriptable
		local face = head.CFrame * CFrame.new(0, 0.1, -2.2) * CFrame.Angles(0, math.pi, 0)
		ghostOverride = { cf = face, untilT = os.clock() + 1.1 }
		shake = 1
	else
		shake = 1
		Fx.flash(0.6)
	end
	task.delay(1.1, function()
		ghostOverride = nil
		Fx.fadeOut(data.cause or "", 0.4)
		task.delay(3.2, function()
			if State.mode == "Night" then
				local c = Workspace.CurrentCamera
				c.CameraType = Enum.CameraType.Custom
				local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					c.CameraSubject = hum
				end
				Fx.fadeIn(1)
			end
		end)
	end)
end

-------------------------------------------------------------------------------------------
-- House lamps flicker / die (client side only, the server owns the real state)
-------------------------------------------------------------------------------------------
local lampState: { [BasePart]: boolean } = {}

local function lamps(): { BasePart }
	return CollectionService:GetTagged("HouseLamp")
end

local function setLampsLocal(on: boolean?)
	for _, bulb in lamps() do
		local light = bulb:FindFirstChildOfClass("PointLight")
		if light then
			if on == nil then
				if lampState[bulb] ~= nil then
					light.Enabled = lampState[bulb]
					lampState[bulb] = nil
				end
			else
				if lampState[bulb] == nil then
					lampState[bulb] = light.Enabled
				end
				light.Enabled = on and lampState[bulb]
			end
		end
	end
end

-------------------------------------------------------------------------------------------
-- Server events
-------------------------------------------------------------------------------------------
function Fx.event(data: any)
	local kind = data.kind
	if kind == "huntWarn" then
		setLampsLocal(false)
		huntPulse = true
		shake = 0.3
	elseif kind == "hunt" then
		huntPulse = true
	elseif kind == "huntEnd" then
		huntPulse = false
		setLampsLocal(nil)
	elseif kind == "phase" then
		if data.phase > (data.from or 1) then
			shake = 0.25
		end
	elseif kind == "chased" then
		chasedUntil = os.clock() + 2.5
		Audio.play2D("chaseSting")
	elseif kind == "found" then
		chasedUntil = os.clock() + 2
		Audio.play2D("chaseSting")
		shake = 0.6
	elseif kind == "charm" then
		Fx.flash(0.8)
		Hud.toast("Jimat Cadangan hangus — kamu lolos!", "good")
	elseif kind == "flash" then
		local cam = Workspace.CurrentCamera
		if data.pos and cam and (cam.CFrame.Position - data.pos).Magnitude < 40 then
			Fx.flash(if data.from == player.Name then 0.9 else 0.5)
		end
	elseif kind == "beam" then
		Fx.flash(0.15)
	elseif kind == "fadeOut" then
		Fx.fadeOut(data.text)
	elseif kind == "fadeIn" then
		Fx.fadeIn(0.8)
	elseif kind == "closing" then
		shake = 0.5
		Hud.toast("Rumah menutup! " .. tostring(data.seconds) .. " detik untuk keluar.", "bad")
	elseif kind == "arwah" then
		Hud.toast("Kamu menjadi Arwah sampai malam selesai. Ketuk (E) untuk memberi tanda.", "warn")
		local c = Workspace.CurrentCamera
		c.CameraType = Enum.CameraType.Custom
		Fx.fadeIn(0.6)
	elseif kind == "ping" then
		Fx.ping(data)
	elseif kind == "fuse" then
		lampState = {}
	elseif kind == "section" then
		if data.dark then
			Hud.subtitle("[lampu bagian " .. tostring(data.room) .. " padam]")
		end
	elseif kind == "dust" then
		Fx.dust(data.pos)
	elseif kind == "cold" then
		Fx.breathFog(5)
	elseif kind == "cab" then
		local _ = data.on
	end
end

-- Dust falling from the ceiling (Anak di Plafon, an opening hatch).
function Fx.dust(pos: Vector3)
	local holder = Instance.new("Part")
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.Transparency = 1
	holder.Size = Vector3.new(2, 0.2, 2)
	holder.CFrame = CFrame.new(pos - Vector3.new(0, 0.6, 0))
	holder.Parent = Workspace.CurrentCamera
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(Color3.fromRGB(190, 180, 160))
	e.Size = NumberSequence.new(0.15, 0.05)
	e.Transparency = NumberSequence.new(0.2, 1)
	e.Lifetime = NumberRange.new(1.5, 2.5)
	e.Speed = NumberRange.new(0.5, 2)
	e.Acceleration = Vector3.new(0, -6, 0)
	e.EmissionDirection = Enum.NormalId.Bottom
	e.SpreadAngle = Vector2.new(25, 25)
	e.Rate = 0
	e.Parent = holder
	e:Emit(40)
	task.delay(3, function()
		holder:Destroy()
	end)
end

-- Your breath fogs in sudden cold (Si Hitam is near).
function Fx.breathFog(seconds: number)
	local cam = Workspace.CurrentCamera
	local holder = Instance.new("Part")
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.Transparency = 1
	holder.Size = Vector3.new(0.2, 0.2, 0.2)
	holder.Parent = cam
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(Color3.fromRGB(230, 236, 240))
	e.Size = NumberSequence.new(0.3, 1.2)
	e.Transparency = NumberSequence.new(0.6, 1)
	e.Lifetime = NumberRange.new(0.8, 1.2)
	e.Speed = NumberRange.new(1, 2)
	e.Rate = 6
	e.EmissionDirection = Enum.NormalId.Front
	e.Parent = holder
	local conn
	conn = RunService.RenderStepped:Connect(function()
		holder.CFrame = cam.CFrame * CFrame.new(0, -0.4, -1.2)
	end)
	Audio.play2D("cold")
	task.delay(seconds, function()
		e.Enabled = false
		task.wait(1.5)
		conn:Disconnect()
		holder:Destroy()
	end)
end

function Fx.ping(data: any)
	local holder = Instance.new("Part")
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.Transparency = 1
	holder.Size = Vector3.new(0.2, 0.2, 0.2)
	holder.CFrame = CFrame.new(data.pos)
	holder.Parent = Workspace.CurrentCamera
	local bb = Instance.new("BillboardGui")
	bb.AlwaysOnTop = true
	bb.Size = UDim2.fromOffset(120, 56)
	bb.LightInfluence = 0
	bb.Parent = holder
	local diamond = Instance.new("Frame")
	diamond.Size = UDim2.fromOffset(18, 18)
	diamond.Position = UDim2.new(0.5, 0, 0, 4)
	diamond.AnchorPoint = Vector2.new(0.5, 0)
	diamond.Rotation = 45
	diamond.BackgroundColor3 = if data.fake then Color3.new(1, 1, 1) else (data.color or Color3.new(1, 1, 1))
	diamond.Parent = bb
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 20)
	label.Position = UDim2.new(0, 0, 0, 28)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	local shapes = { "◆", "●", "▲", "■" }
	local shape = if data.fake then "?" else (shapes[((data.slot or 1) - 1) % 4 + 1])
	label.Text = shape .. " " .. (data.from or "") .. (if data.radio then " 📻" else "")
	label.Parent = bb
	Audio.cue({ n = "uiOpen", global = true })
	task.delay(6, function()
		holder:Destroy()
	end)
end

-------------------------------------------------------------------------------------------
-- Teammate markers (HT), every frame effects
-------------------------------------------------------------------------------------------
local markers: { [Player]: BillboardGui } = {}

local function hasHT(): boolean
	local me = State.self or {}
	for _, t in me.tools or {} do
		if t.id == "HT" then
			return true
		end
	end
	return false
end

local function updateMarkers()
	local show = State.mode == "Night" and hasHT()
	for _, other in Players:GetPlayers() do
		if other ~= player then
			local head = other.Character and other.Character:FindFirstChild("Head")
			local bb = markers[other]
			if show and head then
				if not bb or bb.Parent ~= head then
					if bb then
						bb:Destroy()
					end
					local b = Instance.new("BillboardGui")
					b.Name = "RSMarker"
					b.AlwaysOnTop = true
					b.Size = UDim2.fromOffset(90, 30)
					b.StudsOffset = Vector3.new(0, 2.2, 0)
					b.LightInfluence = 0
					local t = Instance.new("TextLabel")
					t.Size = UDim2.fromScale(1, 1)
					t.BackgroundTransparency = 1
					t.Font = Enum.Font.GothamBold
					t.TextSize = 13
					t.TextStrokeTransparency = 0.3
					local slot = other:GetAttribute("Slot") or 1
					t.TextColor3 = Config.CREW_COLORS[((slot - 1) % 4) + 1]
					t.Text = "▼ " .. other.DisplayName
					t.Parent = b
					b.Parent = head
					markers[other] = b
				end
			elseif bb then
				bb:Destroy()
				markers[other] = nil
			end
		end
	end
end

local nextThunder = 0
local fogged = false

local function weather()
	local night = State.night
	local inNight = State.mode == "Night" and night ~= nil
	if inNight and night.rain then
		if nextThunder == 0 then
			nextThunder = os.clock() + math.random(10, 25)
		elseif os.clock() > nextThunder then
			nextThunder = os.clock() + math.random(15, 35)
			Fx.flash(0.35)
			task.delay(0.8 + math.random() * 1.5, function()
				Audio.play2D("thunder")
			end)
		end
	else
		nextThunder = 0
	end
	local wantFog = inNight and night.fog == true
	if wantFog ~= fogged then
		fogged = wantFog
		Lighting.FogStart = if wantFog then 4 else 20
		Lighting.FogEnd = if wantFog then 70 else 260
		local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmo then
			atmo.Density = if wantFog then 0.55 else 0.36
		end
	end
end

function Fx.step(dt: number)
	weather()
	local cam = Workspace.CurrentCamera
	-- hidden: a little look-around from the peek point
	local hide = State.hide
	if ghostOverride then
		cam.CameraType = Enum.CameraType.Scriptable
		local s = shake * 0.15
		cam.CFrame = ghostOverride.cf * CFrame.Angles(math.random() * s - s / 2, math.random() * s - s / 2, 0)
	elseif hide and hide.cam then
		cam.CameraType = Enum.CameraType.Scriptable
		local delta = UserInputService:GetMouseDelta()
		local touchScale = 0.004
		hideYaw = math.clamp(hideYaw - delta.X * touchScale, -0.7, 0.7)
		hidePitch = math.clamp(hidePitch - delta.Y * touchScale, -0.35, 0.3)
		local base: CFrame = hide.cam
		cam.CFrame = base * CFrame.Angles(0, hideYaw, 0) * CFrame.Angles(hidePitch, 0, 0)
		cam.FieldOfView = 62
	else
		if cam.FieldOfView ~= 70 then
			cam.FieldOfView = 70
		end
	end
	-- shake
	if shake > 0 and not hide and not ghostOverride then
		local s = shake * 0.02
		cam.CFrame *= CFrame.Angles(math.random() * s - s / 2, math.random() * s - s / 2, 0)
	end
	shake = math.max(0, shake - dt * 1.5)
	-- hunt pulse and chase vignette
	local night = State.night
	local hunting = huntPulse or (night and (night.hunt or night.huntWarn))
	if hunting and State.mode == "Night" then
		local p = (math.sin(os.clock() * 3.2) + 1) / 2
		grade.TintColor = Color3.fromRGB(255, 200 - p * 90, 200 - p * 90)
		grade.Saturation = -0.2
		Hud.red(0.08 + p * 0.1)
	elseif os.clock() < chasedUntil then
		grade.TintColor = Color3.fromRGB(255, 210, 210)
		Hud.red(0.12)
	else
		grade.TintColor = Color3.new(1, 1, 1)
		grade.Saturation = 0
		Hud.red(0)
	end
	if State.mode ~= "Night" and huntPulse then
		huntPulse = false
		setLampsLocal(nil)
	end
	-- restless house: lamps flicker now and then
	if night and State.mode == "Night" and (night.phase or 1) >= 2 and not hunting and night.fuse then
		if math.random() < dt * 0.6 then
			setLampsLocal(false)
			task.delay(0.08 + math.random() * 0.2, function()
				if not huntPulse then
					setLampsLocal(nil)
				end
			end)
		end
	end
	updateMarkers()
end

return Fx
