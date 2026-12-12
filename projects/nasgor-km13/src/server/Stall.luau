-- The stall itself: tarps (TUTUP WARUNG), the bulb, the safe cue (cat + crickets), the
-- cooking request, the gas cylinder and the night-7 stove fire.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local State = require(script.Parent.State)

local Stall = {}

local ctx: any = nil
local closedAt = 0
local lastThreatGone = 0
local fireOut = 0
local props: { Instance } = {}

local function warung(): Model?
	local km = Workspace:FindFirstChild("KM13")
	return km and km:FindFirstChild("Warung") :: Model?
end

local function find(path: string): Instance?
	local node: Instance? = warung()
	for _, name in string.split(path, ".") do
		if not node then
			return nil
		end
		node = node:FindFirstChild(name)
	end
	return node
end

function Stall.init(context)
	ctx = context
	local gas = find("TabungGas.Prompt") :: ProximityPrompt?
	if gas then
		gas.Triggered:Connect(function(player)
			if State.isMember(player) then
				Stall.refillGas()
			end
		end)
	end
	local stove = find("Gerobak.Kompor.Prompt") :: ProximityPrompt?
	if stove then
		stove.Triggered:Connect(function(player)
			if State.isMember(player) and State.siege then
				Stall.tendFire()
			end
		end)
	end
end

-------------------------------------------------------------------------------------------
-- Lights
-------------------------------------------------------------------------------------------
function Stall.setBulb(on: boolean, dim: boolean?)
	local bulb = find("Bohlam") :: BasePart?
	if not bulb then
		return
	end
	local light = bulb:FindFirstChild("Cahaya") :: PointLight?
	if light then
		light.Enabled = on
		light.Brightness = if dim then 0.9 else Config.STALL_LIGHT.Brightness
	end
	bulb.Color = if not on then Color3.fromRGB(60, 50, 40) elseif dim then Color3.fromRGB(190, 150, 100) else Color3.fromRGB(255, 226, 170)
	bulb.Material = if on then Enum.Material.Neon else Enum.Material.Glass
end

function Stall.applyMarks()
	Stall.setBulb(State.tarp == "open" or State.tarp == "opening", State.marks >= 2)
end

local function setFlame(on: boolean)
	local flame = find("Gerobak.Api") :: BasePart?
	if not flame then
		return
	end
	flame.Transparency = if on then 0.15 else 1
	local light = flame:FindFirstChild("Cahaya") :: PointLight?
	if light then
		light.Enabled = on
	end
end

-------------------------------------------------------------------------------------------
-- Tarps
-------------------------------------------------------------------------------------------
local function tweenTarps(down: boolean, instant: boolean?)
	local folder = find("Terpal")
	if not folder then
		return
	end
	for _, part in folder:GetChildren() do
		if part:IsA("BasePart") and part:GetAttribute("UpSize") then
			local size = part:GetAttribute(if down then "DownSize" else "UpSize") :: Vector3
			local pos = part:GetAttribute(if down then "DownPos" else "UpPos") :: Vector3
			if instant then
				part.Size = size
				part.CFrame = CFrame.new(pos)
			else
				TweenService:Create(part, TweenInfo.new(Config.TARP_TWEEN, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = size,
					CFrame = CFrame.new(pos),
				}):Play()
			end
		end
	end
	local blocker = folder:FindFirstChild("PenghalangDepan") :: BasePart?
	if blocker then
		blocker.CanCollide = down
	end
end

function Stall.reset()
	tweenTarps(false, true)
	State.tarp = "open"
	State.safe = true
	State.threats = {}
	State.cooking = nil
	State.gas = true
	State.fire = 1
	fireOut = 0
	setFlame(true)
	Stall.setBulb(true, false)
	for _, p in props do
		if p.Parent then
			p:Destroy()
		end
	end
	props = {}
	local gas = find("TabungGas.Prompt") :: ProximityPrompt?
	if gas then
		gas.Enabled = false
	end
	local stove = find("Gerobak.Kompor.Prompt") :: ProximityPrompt?
	if stove then
		stove.Enabled = false
	end
	State.dirty()
end

function Stall.addThreat(key: any)
	State.threats[key] = true
end

function Stall.removeThreat(key: any)
	if State.threats[key] then
		State.threats[key] = nil
		lastThreatGone = os.clock()
	end
end

function Stall.hasThreats(): boolean
	return next(State.threats) ~= nil
end

-- Called by the client intent (hold F) or by scripted events (siege).
function Stall.setTarp(closed: boolean, scripted: boolean?)
	if closed then
		if State.tarp == "closed" or State.tarp == "closing" then
			return
		end
		if State.cooking then
			Stall.cancelCook("Masakan dibatalkan — warung ditutup.")
		end
		State.tarp = "closing"
		State.safe = false
		closedAt = os.clock()
		tweenTarps(true)
		State.sfx("tarp", Vector3.new(0, 6, -2))
		task.delay(0.25, function()
			State.sfx("switch", Vector3.new(0, 7, 0.6))
			Stall.setBulb(false)
		end)
		task.delay(Config.TARP_TWEEN, function()
			if State.tarp == "closing" then
				State.tarp = "closed"
				State.dirty()
			end
		end)
		ctx.Director.onTarp(true)
		ctx.Env.onTarp(true)
		State.dirty()
	else
		if State.tarp == "open" or State.tarp == "opening" then
			return
		end
		if State.siege and not scripted then
			-- night 7: opening during the siege lets them in
			ctx.Game.mark(1, "siege", "Kamu membuka terpal saat pengepungan!")
			State.push("Jumpscare", { kind = "Roots" })
			return
		end
		if Stall.hasThreats() and not scripted then
			ctx.Game.mark(1, "early", "Terlalu cepat membuka terpal!")
			State.push("Jumpscare", { kind = "Early" })
		end
		State.tarp = "opening"
		-- an open stall never waits for the safe cue (spawning and anomalies check this)
		State.safe = true
		tweenTarps(false)
		State.sfx("tarpUp", Vector3.new(0, 6, -2))
		task.delay(Config.TARP_TWEEN, function()
			if State.tarp == "opening" then
				State.tarp = "open"
				Stall.applyMarks()
				State.dirty()
			end
		end)
		Stall.setBulb(true, State.marks >= 2)
		ctx.Env.onTarp(false)
		State.dirty()
	end
end

function Stall.update(dt: number)
	-- Safe cue: the cat meows and the crickets come back once every threat has gone.
	if (State.tarp == "closed" or State.tarp == "closing") and not State.safe and not State.siege then
		local since = os.clock() - closedAt
		if not Stall.hasThreats() and since >= Config.EMPTY_SAFE and os.clock() - lastThreatGone > 1.2 then
			State.safe = true
			State.sfx("meow", Config.POS.cat)
			State.push("Ambience", { crickets = true })
			State.caption("[meong... jangkrik kembali berbunyi — aman]", "safe")
			State.dirty()
		end
	end
	-- Night-7 stove: tend every 15 s; every 5 s without fire costs a Tanda.
	if State.siege and State.phase == "Play" then
		local before = State.fire
		State.fire = math.max(0, State.fire - dt / Config.FIRE_SECONDS)
		if State.fire <= 0 then
			if before > 0 then
				setFlame(false)
				State.caption("[api kompor padam!]", "warn")
			end
			fireOut += dt
			if fireOut >= Config.FIRE_OUT_GRACE then
				fireOut = 0
				ctx.Game.mark(1, "fire", "Api padam terlalu lama...")
			end
		end
		if math.floor(before * 20) ~= math.floor(State.fire * 20) then
			State.dirty()
		end
	end
end

-------------------------------------------------------------------------------------------
-- Cooking
-------------------------------------------------------------------------------------------
function Stall.startCook()
	if State.phase ~= "Play" or State.paused then
		return
	end
	local cust = ctx.Director.current()
	if not cust then
		return State.hint("Belum ada pembeli di depan gerobak.", 3)
	end
	if State.tarp ~= "open" then
		return State.hint("Warung sedang tutup.", 3)
	end
	if State.cooking then
		if State.cooking.player ~= State.actor then
			return State.hint("Temanmu sedang memasak pesanan ini.", 3)
		end
		return
	end
	if not State.gas then
		return State.hint("Gas habis! Ganti tabung di belakang gerobak (tahan E).", 5)
	end
	local pos = State.playerPos()
	if not pos or not Config.atCart(pos) then
		return State.hint("Berdiri di belakang gerobak untuk memasak.", 3)
	end
	-- only the player who started cooking gets the cooking mini-game
	local cook = State.actor or State.players[1]
	State.cooking = { cust = cust, started = os.clock(), player = cook }
	State.pushTo(cook, "Cook", { state = "start", order = cust.order, free = cust.order.free == true, id = cust.id })
	ctx.Env.onCookStart()
	State.dirty()
end

function Stall.finishCook(extras: any)
	local cooking = State.cooking
	if not cooking then
		return
	end
	local cust = cooking.cust
	local seconds = os.clock() - cooking.started
	if seconds < Config.MIN_COOK_SECONDS then
		-- a very quick cook still finishes, just not faster than the minimum
		if not cooking.pending then
			cooking.pending = true
			task.delay(Config.MIN_COOK_SECONDS - seconds + 0.05, function()
				if State.cooking == cooking then
					cooking.pending = false
					Stall.finishCook(extras)
				end
			end)
		end
		return
	end
	State.cooking = nil
	State.pushTo(cooking.player, "Cook", { state = "done" })
	if not cust.alive or cust.state ~= "Counter" or State.tarp ~= "open" then
		State.dirty()
		return
	end
	if type(extras) ~= "table" then
		extras = {}
	end
	local clean = {}
	for _, key in { "telur", "pedas", "sayur", "garam" } do
		clean[key] = extras[key] == true or nil
	end
	if State.flags.flowerWok then
		ctx.Env.flowerServed()
		ctx.Director.failServe(cust)
		return
	end
	State.sfx("plate", Config.POS.counter + Vector3.new(0, 2.7, 2.3))
	ctx.Director.serve(cust, clean, seconds)
	State.dirty()
end

function Stall.cancelCook(reason: string?)
	local cooking = State.cooking
	if not cooking then
		return
	end
	State.cooking = nil
	State.pushTo(cooking.player, "Cook", { state = "cancel", reason = reason })
	if State.flags.flowerWok then
		ctx.Env.flowerCancelled()
	end
	State.dirty()
end

-------------------------------------------------------------------------------------------
-- Gas and fire
-------------------------------------------------------------------------------------------
function Stall.gasOut()
	if not State.gas then
		return
	end
	State.gas = false
	setFlame(false)
	local prompt = find("TabungGas.Prompt") :: ProximityPrompt?
	if prompt then
		prompt.Enabled = true
	end
	State.sfx("gasHiss", Config.POS.stove)
	State.caption("[api kompor mengecil... lalu padam. Gas habis.]", "warn")
	State.hint("Gas habis. Ganti tabung 3 kg di belakang gerobak (tahan E).", 7)
	State.dirty()
end

function Stall.refillGas()
	if State.gas then
		return
	end
	State.gas = true
	setFlame(true)
	local prompt = find("TabungGas.Prompt") :: ProximityPrompt?
	if prompt then
		prompt.Enabled = false
	end
	State.sfx("gasHiss", Config.POS.gas)
	State.caption("[tabung baru terpasang — api menyala lagi]", "info")
	State.dirty()
end

function Stall.startSiege()
	State.siege = true
	State.fire = 1
	fireOut = 0
	setFlame(true)
	local prompt = find("Gerobak.Kompor.Prompt") :: ProximityPrompt?
	if prompt then
		prompt.Enabled = true
	end
	State.dirty()
end

function Stall.endSiege()
	State.siege = false
	local prompt = find("Gerobak.Kompor.Prompt") :: ProximityPrompt?
	if prompt then
		prompt.Enabled = false
	end
	setFlame(true)
	State.dirty()
end

function Stall.tendFire()
	State.fire = 1
	fireOut = 0
	setFlame(true)
	State.sfx("gasHiss", Config.POS.stove, { volume = 0.3 })
	State.dirty()
end

-- Small props left behind by customers (wet leaf, frangipani on the display).
function Stall.dropProp(kind: string, pos: Vector3)
	local part = Instance.new("Part")
	part.Name = kind
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	if kind == "Daun" then
		part.Size = Vector3.new(0.9, 0.05, 0.6)
		part.Color = Color3.fromRGB(70, 110, 50)
		part.Material = Enum.Material.Grass
	else
		part.Size = Vector3.new(0.35, 0.15, 0.35)
		part.Color = Color3.fromRGB(250, 246, 230)
		part.Shape = Enum.PartType.Ball
	end
	part.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0)
	part.Parent = Workspace:FindFirstChild("Effects") or Workspace
	table.insert(props, part)
end

return Stall
