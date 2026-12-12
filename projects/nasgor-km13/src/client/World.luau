-- Client-side world effects: ghost motion, the cart mirror (true forms), the flashlight,
-- watchers (banyan stare, creeping pocong, laughter when you turn), Tanda handprints on
-- the display glass, shadows on the tarp, wok visuals, the double shadow and jumpscares.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local STYLES = require(Shared:WaitForChild("GhostMotion"))

local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local UI = require(script.Parent.UI)

local World = {}

local player = Players.LocalPlayer
local V = Vector3.new
local send: (string, ...any) -> () = function() end
local settings: any = { gentle = false, reduceFlash = false }
local snapshot: any = nil

function World.setSender(fn)
	send = fn
end

function World.setSettings(s)
	settings = s
end

function World.setState(s)
	snapshot = s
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

local function camera(): Camera
	return Workspace.CurrentCamera
end

local function effects(): Instance
	local f = camera():FindFirstChild("KM13Fx")
	if not f then
		f = Instance.new("Folder")
		f.Name = "KM13Fx"
		f.Parent = camera()
	end
	return f :: Instance
end

local function localPart(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = props.Parent or effects()
	return p
end

-------------------------------------------------------------------------------------------
-- Ghost motion
-------------------------------------------------------------------------------------------
type Rig = { motors: { any }, style: any, neck: Motor6D?, neckBase: CFrame?, started: number, model: Model, head: any }
local rigs: { [Model]: Rig } = {}

local function track(model: Instance)
	if not model:IsA("Model") or rigs[model] then
		return
	end
	local motors = {}
	for _, motor in model:GetDescendants() do
		if motor:IsA("Motor6D") and motor:GetAttribute("Group") then
			table.insert(motors, {
				motor = motor,
				base = motor.C0,
				group = motor:GetAttribute("Group"),
				pivot = CFrame.new(motor:GetAttribute("Pivot") or Vector3.zero),
				body = motor.Part0 ~= nil and motor.Part0.Name == "Root",
			})
		end
	end
	local torso = model:FindFirstChild("Torso")
	local neck = torso and torso:FindFirstChild("Neck") :: Motor6D?
	rigs[model] = {
		motors = motors,
		style = STYLES[model:GetAttribute("Motion") or ""],
		neck = neck,
		neckBase = neck and neck.C0,
		started = os.clock() + math.random() * 3,
		model = model,
		head = nil,
	}
end

CollectionService:GetInstanceAddedSignal("Ghost"):Connect(function(m)
	task.defer(track, m)
end)
CollectionService:GetInstanceRemovedSignal("Ghost"):Connect(function(m)
	rigs[m] = nil
end)
for _, m in CollectionService:GetTagged("Ghost") do
	track(m)
end

function World.trackLocal(model: Model)
	track(model)
end

local function yawTo(model: Model, target: Vector3): number
	local cf = model:GetPivot()
	local localDir = cf:PointToObjectSpace(target)
	return math.atan2(-localDir.X, -localDir.Z)
end

local function cameraYaw(): number
	local look = camera().CFrame.LookVector
	return math.atan2(-look.X, -look.Z)
end

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	local camPos = camera().CFrame.Position
	for model, rig in rigs do
		if not model.Parent then
			rigs[model] = nil
			continue
		end
		local moving = model:GetAttribute("Moving") == true
		local body, pose = CFrame.identity, {}
		if rig.style then
			body, pose = rig.style(now - rig.started, moving)
		end
		local watch = model:GetAttribute("WatchPlayer") == true
		local headYaw = 0
		if watch and (camPos - model:GetPivot().Position).Magnitude < 30 then
			headYaw = math.clamp(yawTo(model, camPos), -1.2, 1.2)
			if model.Name == "kembaran" then
				-- the twin copies the player's head turn like a mirror
				headYaw = math.clamp(-cameraYaw(), -1.2, 1.2)
			end
		end
		for _, m in rig.motors do
			local c0 = m.base
			local groupPose = pose[m.group]
			if m.group == "head" and headYaw ~= 0 then
				groupPose = (groupPose or CFrame.identity) * CFrame.Angles(0, headYaw, 0)
			end
			if groupPose then
				c0 = m.pivot * groupPose * m.pivot:Inverse() * c0
			end
			if m.body then
				c0 = body * c0
			end
			m.motor.C0 = c0
		end
		if rig.neck and rig.neckBase then
			local yaw = (pose.neckYaw or 0) + headYaw
			rig.neck.C0 = rig.neckBase * CFrame.Angles(0, 0, -yaw)
		end
	end
end)

-------------------------------------------------------------------------------------------
-- Cart mirror (true forms)
-------------------------------------------------------------------------------------------
local mirrorFor: number? = nil
local mirrorWorld: WorldModel? = nil

local function buildMirror(customer: any)
	local frame, view = Hud.mirrorFrame()
	_ = frame
	if mirrorWorld then
		mirrorWorld:Destroy()
		mirrorWorld = nil
	end
	mirrorFor = customer and customer.id
	if not customer or not customer.model or not customer.model.Parent then
		return
	end
	local world = Instance.new("WorldModel")
	world.Parent = view
	mirrorWorld = world
	local cam = view:FindFirstChildOfClass("Camera") or Instance.new("Camera")
	cam.FieldOfView = 45
	cam.Parent = view
	view.CurrentCamera = cam
	local source: Instance = customer.model
	local formName = customer.model:GetAttribute("MirrorForm")
	local flip = false
	if formName then
		local forms = ReplicatedStorage:FindFirstChild("MirrorForms")
		-- a kembaran's true form is the faceless copy of the player it copies
		local of = customer.model:GetAttribute("AvatarOf")
		local own = forms and of and forms:FindFirstChild("U" .. tostring(of))
		local form = (own and own:FindFirstChild(formName)) or (forms and forms:FindFirstChild(formName))
		if form then
			source = form
			flip = form:GetAttribute("Flip") == true
		end
	end
	source.Archivable = true
	local ok, clone = pcall(function()
		return source:Clone()
	end)
	if not ok or not clone then
		return
	end
	for _, d in clone:GetDescendants() do
		if d:IsA("BaseScript") or d:IsA("BillboardGui") or d:IsA("Sound") or d:IsA("ParticleEmitter") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	local pivot = customer.model:GetPivot()
	if flip then
		pivot *= CFrame.Angles(0, math.pi, 0)
	end
	if source ~= customer.model and clone:FindFirstChildOfClass("Humanoid") and customer.model:FindFirstChildOfClass("Humanoid") == nil then
		pivot += V(0, 3, 0)
	end
	(clone :: Model):PivotTo(pivot)
	clone.Parent = world
	-- Frame the whole figure (a 3-stud tuyul or an 8-stud genderuwo) as seen from the
	-- mirror's side of the cart. An empty form leaves the mirror showing nobody.
	local boxCf, size = (clone :: Model):GetBoundingBox()
	local center = boxCf.Position
	if size.Magnitude < 2 then
		center = Config.POS.counter + V(0, 3, 0)
		size = V(2, 5, 1)
	end
	local fromMirror = (Config.POS.mirror - center) * V(1, 0, 1)
	local dir = if fromMirror.Magnitude > 0.1 then fromMirror.Unit else V(-0.6, 0, 0.8)
	cam.FieldOfView = 50
	local span = math.max(size.Y, size.X * 1.3)
	local dist = (span / 2) / math.tan(math.rad(cam.FieldOfView / 2)) * 1.15
	cam.CFrame = CFrame.lookAt(center + dir * dist + V(0, 0.4, 0), center)
end

local function updateMirror()
	local frame = Hud.mirrorFrame()
	local s = snapshot
	local customer = s and s.customer
	if not s or s.phase ~= "Play" or not customer or customer.side or s.tarp ~= "open" then
		frame.Visible = false
		if mirrorFor then
			buildMirror(nil)
		end
		return
	end
	if mirrorFor ~= customer.id then
		buildMirror(customer)
	end
	local cf = camera().CFrame
	local toMirror = Config.POS.mirror - cf.Position
	local looking = toMirror.Magnitude < 14 and cf.LookVector:Dot(toMirror.Unit) > 0.8
	frame.Visible = looking
end

-------------------------------------------------------------------------------------------
-- Flashlight
-------------------------------------------------------------------------------------------
local torch: Part? = nil
local torchOn = false
local flashed: { [number]: boolean } = {}
local torchAim = CFrame.identity

function World.toggleTorch(on: boolean?)
	local wanted = if on == nil then not torchOn else on
	if wanted == torchOn and on ~= nil then
		return torchOn -- nothing to change (night reset), so no click
	end
	torchOn = wanted
	if torchOn and not torch then
		local p = localPart({ Name = "Senter", Size = V(0.2, 0.2, 0.2), Transparency = 1 })
		local light = Instance.new("SpotLight")
		light.Name = "Cahaya"
		light.Range = 45
		light.Angle = 38
		light.Brightness = 2.6
		light.Color = Color3.fromRGB(255, 244, 220)
		light.Shadows = true
		light.Face = Enum.NormalId.Front
		light.Parent = p
		torch = p
		torchAim = camera().CFrame
	end
	if torch then
		(torch:FindFirstChild("Cahaya") :: SpotLight).Enabled = torchOn
	end
	Audio.play("switch", nil, { silentCaption = true, volume = 0.5 })
	return torchOn
end

function World.torchOn(): boolean
	return torchOn
end

local raycast = RaycastParams.new()
raycast.FilterType = Enum.RaycastFilterType.Include

local function checkFlash()
	if not torchOn then
		return
	end
	local customers = Workspace:FindFirstChild("Customers")
	if not customers then
		return
	end
	raycast.FilterDescendantsInstances = { customers }
	local cf = camera().CFrame
	-- three rays inside the beam cone
	for _, offset in { V(0, 0, 0), V(0.08, 0.04, 0), V(-0.08, -0.04, 0) } do
		local dir = (cf.LookVector + cf:VectorToWorldSpace(offset)).Unit * 26
		local hit = Workspace:Raycast(cf.Position, dir, raycast)
		if hit then
			local model = hit.Instance:FindFirstAncestorOfClass("Model")
			while model and model.Parent ~= customers do
				model = model:FindFirstAncestorOfClass("Model")
			end
			local id = model and model:GetAttribute("CustomerId")
			if model and id and not flashed[id] then
				local head = model:FindFirstChild("Head") or model:FindFirstChild("Kepala")
				local nearHead = head and head:IsA("BasePart") and (hit.Position - head.Position).Magnitude < 1.6
				if nearHead or model.Name == "tuyul" then
					flashed[id] = true
					send("Flash", id)
				end
			end
		end
	end
end

-------------------------------------------------------------------------------------------
-- Watchers
-------------------------------------------------------------------------------------------
local stare = 0
local eyesShown = false
local lastYaw = 0
local giggleCooldown = 0
local watched: { [number]: boolean } = {}

local function setBanyanEyes(transparency: number)
	local tree = km("Beringin")
	if not tree then
		return
	end
	for _, p in tree:GetChildren() do
		if p.Name == "Mata" and p:IsA("BasePart") then
			p.LocalTransparencyModifier = 0
			p.Transparency = transparency
		end
	end
end

local function updateWatchers(dt: number)
	local s = snapshot
	if not s or s.phase ~= "Play" or s.paused then
		if eyesShown then
			eyesShown = false
			setBanyanEyes(1)
		end
		stare = 0
		return
	end
	local cf = camera().CFrame
	-- Banyan stare (nights 2-6 after 02:00)
	if s.mode == "Story" and s.night >= 2 and s.night <= 6 and s.clock >= Config.STARE_HOUR then
		local eyes = Config.POS.banyanEyes
		local dir = eyes - cf.Position
		local trunk = (Config.POS.banyan + V(0, 6, 0)) - cf.Position
		local looking = math.max(cf.LookVector:Dot(dir.Unit), cf.LookVector:Dot(trunk.Unit)) > Config.STARE_CONE and dir.Magnitude < 70
		if looking then
			stare += dt
			if stare > Config.STARE_WARN and not eyesShown then
				eyesShown = true
				setBanyanEyes(0.55)
				Audio.play("leaves", Config.POS.banyan + V(0, 10, 0), { duration = 3 })
			end
			if stare >= Config.STARE_SECONDS then
				stare = -3
				send("Stare")
			end
		else
			stare = math.min(stare, 0) + dt
			if stare > 0 then
				stare = 0
			end
			if eyesShown then
				eyesShown = false
				setBanyanEyes(1)
			end
		end
	end
	-- Creeping pocong: it only moves while you are not looking at it.
	local customers = Workspace:FindFirstChild("Customers")
	if customers then
		for _, model in customers:GetChildren() do
			local id = model:GetAttribute("CustomerId")
			if id and model:GetAttribute("Creep") then
				local pos = model:GetPivot().Position + V(0, 3, 0)
				local screen, onScreen = camera():WorldToViewportPoint(pos)
				local seen = onScreen and screen.Z > 0 and (pos - cf.Position).Magnitude < 90
				if seen ~= (watched[id] == true) then
					watched[id] = seen
					send("Look", id, seen)
				end
			end
		end
	end
	-- Kuntilanak laughs whenever you turn your head away.
	giggleCooldown = math.max(0, giggleCooldown - dt)
	local yaw = cameraYaw()
	local turnRate = math.abs((yaw - lastYaw + math.pi) % (2 * math.pi) - math.pi) / math.max(dt, 1 / 240)
	lastYaw = yaw
	local c = s.customer
	if c and c.model and c.model.Parent and c.model.Name == "kuntilanak" and turnRate > 2.2 and giggleCooldown <= 0 then
		giggleCooldown = 4
		Audio.play("giggle", c.model:GetPivot().Position + V(0, 6, 0))
	end
end

-------------------------------------------------------------------------------------------
-- Handprints on the display glass
-------------------------------------------------------------------------------------------
local prints: { Frame } = {}
local function buildHandprints()
	local glass = km("Warung.Gerobak.Etalase") :: BasePart?
	if not glass or glass:FindFirstChild("TandaGui") then
		return
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "TandaGui"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0.6
	gui.Parent = glass
	local spots = { { 0.2, 0.25, -12 }, { 0.62, 0.15, 10 }, { 0.42, 0.5, -4 } }
	for i, spot in spots do
		local hp = Hud.handprint(gui, 54, Color3.fromRGB(8, 6, 6))
		hp.Position = UDim2.fromScale(spot[1], spot[2])
		hp.Rotation = spot[3]
		hp.Visible = false
		prints[i] = hp
	end
end

function World.setMarks(n: number)
	buildHandprints()
	for i, hp in prints do
		hp.Visible = n >= i
	end
end

-------------------------------------------------------------------------------------------
-- Tarp shadows, plate effects, wok visuals
-------------------------------------------------------------------------------------------
function World.tarpShadow(kind: string)
	if kind == "roof" then
		local roof = km("Warung.Atap") :: BasePart?
		if not roof then
			return
		end
		local p = localPart({ Size = V(3, 0.05, 2), CFrame = roof.CFrame * CFrame.new(1, -0.15, 0), Color = Color3.new(0, 0, 0), Transparency = 0.3 })
		TweenService:Create(p, TweenInfo.new(0.25, Enum.EasingStyle.Bounce), { Size = V(3.6, 0.05, 2.6) }):Play()
		task.delay(3, function()
			p:Destroy()
		end)
		return
	end
	local tarp = km("Warung.Terpal.Depan") :: BasePart?
	if not tarp then
		return
	end
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0
	gui.Parent = tarp
	local big = kind == "big"
	local shadow = UI.new("Frame", {
		Size = if big then UDim2.fromOffset(160, 260) else UDim2.fromOffset(70, 170),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(if big then 0.5 else -0.1, 0, 1, if big then 0 else -30),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Parent = gui,
	})
	UI.corner(if big then 50 else 30).Parent = shadow
	UI.new("Frame", { Size = UDim2.fromScale(0.6, 0.25), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.05), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0, Parent = shadow })
	if big then
		local base = tarp.CFrame
		TweenService:Create(tarp, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3, true), { CFrame = base * CFrame.new(0, 0, 0.6) }):Play()
		UI.tween(shadow, 3, { BackgroundTransparency = 1 })
	else
		UI.tween(shadow, 3.5, { Position = UDim2.new(1.1, 0, 1, -30) }, Enum.EasingStyle.Linear)
	end
	task.delay(4, function()
		gui:Destroy()
	end)
end

function World.plateFx(kind: string)
	if kind ~= "petals" then
		return
	end
	local at = Config.POS.counter + V(0, 2.68, 2.3)
	for i = 1, 7 do
		local p = localPart({
			Size = V(0.2, 0.05, 0.2),
			Color = if i % 2 == 0 then Color3.fromRGB(250, 246, 230) else Color3.fromRGB(245, 215, 120),
			CFrame = CFrame.new(at + V(math.random() - 0.5, 0, math.random() - 0.5)) * CFrame.Angles(0, math.random() * 6, 0),
		})
		task.delay(8, function()
			p:Destroy()
		end)
	end
end

local wokParts: { [string]: Instance } = {}
local function clearWok()
	for _, p in wokParts do
		p:Destroy()
	end
	wokParts = {}
end

-- stage: "oil", "rice", "stir" (t 0..1), "petals", "plate", "clear"
function World.wok(stage: string, t: number?)
	local wok = Config.POS.wok + V(0, 0.32, 0)
	if stage == "clear" then
		clearWok()
	elseif stage == "oil" then
		clearWok()
		wokParts.oil = localPart({ Shape = Enum.PartType.Cylinder, Size = V(0.05, 1.5, 1.5), CFrame = CFrame.new(wok) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(230, 190, 60), Material = Enum.Material.Glass, Transparency = 0.35 })
		local steam = Instance.new("ParticleEmitter")
		steam.Texture = "rbxasset://textures/particles/smoke_main.dds"
		steam.Color = ColorSequence.new(Color3.fromRGB(230, 230, 230))
		steam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1) })
		steam.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1.4) })
		steam.Rate = 10
		steam.Lifetime = NumberRange.new(1.2)
		steam.Speed = NumberRange.new(1.5)
		steam.SpreadAngle = Vector2.new(15, 15)
		steam.EmissionDirection = Enum.NormalId.Right
		steam.Parent = wokParts.oil
	elseif stage == "rice" then
		wokParts.rice = localPart({ Shape = Enum.PartType.Cylinder, Size = V(0.3, 1.25, 1.25), CFrame = CFrame.new(wok + V(0, 0.08, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(240, 232, 210), Material = Enum.Material.Sand })
	elseif stage == "stir" then
		local rice = wokParts.rice :: BasePart?
		if rice then
			rice.Color = Color3.fromRGB(240, 232, 210):Lerp(Color3.fromRGB(176, 110, 52), t or 0)
			rice.CFrame = CFrame.new(wok + V(0, 0.08 + (math.random() - 0.5) * 0.06, 0)) * CFrame.Angles(math.random() * 0.2, math.random() * 6, math.rad(90))
		end
	elseif stage == "petals" then
		local rice = wokParts.rice :: BasePart?
		if rice then
			rice.Color = Color3.fromRGB(250, 246, 230)
			rice.Material = Enum.Material.SmoothPlastic
		end
		for i = 1, 6 do
			wokParts["petal" .. i] = localPart({ Size = V(0.25, 0.08, 0.25), Color = if i % 2 == 0 then Color3.fromRGB(250, 246, 230) else Color3.fromRGB(245, 215, 120), CFrame = CFrame.new(wok + V(math.random() - 0.5, 0.25, math.random() - 0.5)) * CFrame.Angles(0, math.random() * 6, 0) })
		end
	elseif stage == "plate" then
		clearWok()
		local plate = localPart({ Shape = Enum.PartType.Cylinder, Size = V(0.12, 1.2, 1.2), CFrame = CFrame.new(wok + V(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(245, 245, 240) })
		local food = localPart({ Size = V(0.7, 0.35, 0.7), CFrame = CFrame.new(wok + V(0, 0.4, 0)), Color = Color3.fromRGB(176, 110, 52), Material = Enum.Material.Sand })
		-- slides to the counter, where the server's plate (Director FOOD_SPOT) takes over and
		-- the customer picks it up
		local target = V(1.1, 2.68, -1.2)
		TweenService:Create(plate, TweenInfo.new(0.5), { CFrame = CFrame.new(target) * CFrame.Angles(0, 0, math.rad(90)) }):Play()
		TweenService:Create(food, TweenInfo.new(0.5), { CFrame = CFrame.new(target + V(0, 0.23, 0)) }):Play()
		task.delay(0.65, function()
			plate:Destroy()
			food:Destroy()
		end)
	end
end

-------------------------------------------------------------------------------------------
-- L12 double shadow
-------------------------------------------------------------------------------------------
local double: Part? = nil
local history: { { t: number, cf: CFrame } } = {}

function World.envFx(id: string, on: boolean)
	if id == "L12" then
		if on and not double then
			double = localPart({ Name = "BayanganKedua", Size = V(1.6, 0.05, 5.2), Color = Color3.new(0, 0, 0), Transparency = 0.3, Material = Enum.Material.SmoothPlastic })
		elseif not on and double then
			double:Destroy()
			double = nil
		end
	elseif id == "L05" then
		if on then
			World.wok("petals")
			Audio.caption("[nasi di wajan berubah jadi kelopak kamboja!]", "warn")
		end
	end
end

local function updateDouble()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not double or not root then
		return
	end
	local now = os.clock()
	table.insert(history, { t = now, cf = root.CFrame })
	while #history > 2 and now - history[2].t > 0.7 do
		table.remove(history, 1)
	end
	local old = history[1].cf
	-- lies on the ground, pointing away from the stall bulb
	local feet = V(old.Position.X, 0.06, old.Position.Z)
	local away = (feet - V(0, 0, 0.6)) * V(1, 0, 1)
	local dir = if away.Magnitude > 0.1 then away.Unit else V(0, 0, 1)
	double.CFrame = CFrame.lookAt(feet + dir * 2.6 + V(1.2, 0, 0), feet + dir * 6 + V(1.2, 0, 0))
end

-------------------------------------------------------------------------------------------
-- Jumpscares (respecting gentle mode and reduced flashing)
-------------------------------------------------------------------------------------------
local function shake(seconds: number, strength: number)
	if settings.gentle then
		return
	end
	local start = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - start
		if t > seconds then
			conn:Disconnect()
			return
		end
		local s = strength * (1 - t / seconds)
		camera().CFrame *= CFrame.Angles((math.random() - 0.5) * s, (math.random() - 0.5) * s, 0)
	end)
end

local function sting(strong: boolean)
	if settings.gentle or not strong then
		Audio.play("stingerSoft", nil, { silentCaption = true })
		Hud.pulse(Color3.new(0, 0, 0), if settings.reduceFlash then 0.3 else 0.55)
	else
		Audio.play("stinger", nil, { silentCaption = true })
		Hud.pulse(Color3.fromRGB(80, 0, 0), if settings.reduceFlash then 0.25 else 0.6)
		shake(0.5, 0.04)
	end
end

local function actorClone(name: string): Model?
	local actors = ReplicatedStorage:FindFirstChild("CutsceneActors")
	local src = actors and actors:FindFirstChild(name)
	if not src then
		return nil
	end
	local m = src:Clone() :: Model
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		end
	end
	m.Parent = effects()
	return m
end

function World.jumpscare(p: any)
	local kind = p.kind
	if kind == "KuntiLamp" then
		local m = actorClone("kuntilanak")
		if m then
			local lamp = Config.POS.lamp
			m:PivotTo(CFrame.new(lamp.X, 20.5, lamp.Z - 4) * CFrame.Angles(math.pi, 0, 0) * CFrame.Angles(0, math.rad(180), 0))
			task.delay(3, function()
				m:Destroy()
			end)
		end
		sting(true)
	elseif kind == "Lunge" then
		local model = p.model
		if model and model.Parent and not settings.gentle then
			local clone = model:Clone()
			for _, d in clone:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
				elseif d:IsA("BillboardGui") or d:IsA("Sound") then
					d:Destroy()
				end
			end
			clone.Parent = effects()
			local cf = camera().CFrame
			clone:PivotTo(CFrame.lookAt(cf.Position + cf.LookVector * 2.4 - V(0, 4, 0), cf.Position - V(0, 4, 0)))
			task.delay(0.6, function()
				clone:Destroy()
			end)
		end
		sting(true)
	elseif kind == "Early" or kind == "Roots" or kind == "Twin" or kind == "Behind" then
		sting(true)
	elseif kind == "SariBack" then
		sting(false)
	else
		sting(false)
	end
end

function World.glimpse()
	setBanyanEyes(0)
	local tree = km("Beringin")
	if tree then
		for _, p in tree:GetChildren() do
			if p.Name == "Mata" and p:IsA("BasePart") then
				local light = p:FindFirstChildOfClass("PointLight") or Instance.new("PointLight")
				light.Range = 6
				light.Color = Color3.fromRGB(255, 210, 40)
				light.Parent = p
				task.delay(1.6, function()
					light:Destroy()
				end)
			end
		end
	end
	sting(false)
	task.delay(1.6, function()
		setBanyanEyes(1)
	end)
end

-------------------------------------------------------------------------------------------
-- Per-frame update
-------------------------------------------------------------------------------------------
local flashTimer = 0
RunService.RenderStepped:Connect(function(dt)
	if torch then
		local target = camera().CFrame
		torchAim = torchAim:Lerp(target, math.clamp(dt * 14, 0, 1))
		torch.CFrame = torchAim * CFrame.new(0.6, -0.5, -0.5)
	end
	flashTimer -= dt
	if flashTimer <= 0 then
		flashTimer = 0.2
		checkFlash()
	end
	updateMirror()
	updateWatchers(dt)
	updateDouble()
end)

function World.resetNight()
	flashed = {}
	watched = {}
	stare = 0
	clearWok()
	World.envFx("L12", false)
	World.toggleTorch(false)
	setBanyanEyes(1)
	buildMirror(nil)
end

return World
