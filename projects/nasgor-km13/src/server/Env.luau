-- Environment anomalies L01-L14. The crickets stop three seconds before each one; the
-- player must close the stall before the deadline. Too late = small jumpscare + 1 Tanda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Nights = require(ReplicatedStorage.Shared.Nights)
local Util = require(ReplicatedStorage.Shared.Util)

local Npc = require(script.Parent.Npc)
local State = require(script.Parent.State)

local Env = {}

local V = Vector3.new
local POS = Config.POS
local ctx: any = nil

type Anomaly = { id: string, at: number, phase: string, started: number?, warned: boolean?, closedAt: number?, data: { [string]: any } }

local list: { Anomaly } = {}
local current: Anomaly? = nil
local rng = Random.new()
local flickerTimer = 30
local lemburNext = 0

local function km(): Instance?
	return Workspace:FindFirstChild("KM13")
end

local function path(p: string): Instance?
	local node = km()
	for _, name in string.split(p, ".") do
		if not node then
			return nil
		end
		node = node:FindFirstChild(name)
	end
	return node
end

function Env.init(context)
	ctx = context
end

local SECONDS_TO_HOURS = 1 / Config.SECONDS_PER_HOUR

-------------------------------------------------------------------------------------------
-- World helpers
-------------------------------------------------------------------------------------------
local function lampLight(): (SpotLight?, BasePart?)
	local head = path("LampuJalan.KepalaLampu")
	local bulb = path("LampuJalan.Bohlam") :: BasePart?
	return head and head:FindFirstChild("Cahaya") :: SpotLight?, bulb
end

local function setLamp(on: boolean, color: Color3?)
	local light, bulb = lampLight()
	if light then
		light.Enabled = on
		light.Color = color or Config.STREET_LIGHT.Color
	end
	if bulb then
		bulb.Color = if not on then Color3.fromRGB(50, 45, 40) else (color or bulb:GetAttribute("BaseColor") or Color3.fromRGB(255, 214, 150))
		bulb.Material = if on then Enum.Material.Neon else Enum.Material.Glass
	end
end

function Env.flicker(times: number, gap: number?)
	for _ = 1, times do
		setLamp(false)
		State.sfx("lampBuzz", POS.lamp + V(0, 13, -4), { volume = 0.4 })
		task.wait(gap or 0.28)
		setLamp(true)
		task.wait(gap or 0.4)
	end
end

local function setPatok(text: string)
	local root = path("Patok")
	if not root then
		return
	end
	for _, d in root:GetDescendants() do
		if d:IsA("TextLabel") and d:HasTag("PatokText") then
			d.Text = if d.Parent and d.Parent.Parent and d.Parent.Parent.Name == "Sisi" then text else "KM\n" .. text
		end
	end
end

local function setMenu(text: string?)
	local board = path("Warung.Gerobak.PapanMenu") :: BasePart?
	if not board then
		return
	end
	local value = text or board:GetAttribute("MenuText") or ""
	for _, d in board:GetDescendants() do
		if d:IsA("TextLabel") then
			d.Text = value
			d.TextColor3 = if text then Color3.fromRGB(120, 10, 10) else Color3.fromRGB(150, 30, 30)
		end
	end
end

local function setCat(standing: boolean)
	local cat = path("Kucing")
	if not cat then
		return
	end
	for _, pose in { "Duduk", "Berdiri" } do
		local m = cat:FindFirstChild(pose)
		if m then
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.Transparency = if (pose == "Berdiri") == standing then 0 else 1
				end
			end
		end
	end
end

local function chairs(toBanyan: boolean)
	local folder = path("Warung.Kursi")
	if not folder then
		return
	end
	for _, chair in folder:GetChildren() do
		if chair:IsA("Model") then
			local home = chair:GetAttribute("Home") :: CFrame
			if home then
				local target = home
				if toBanyan then
					-- a chair faces its -Z (the back is at +Z), so the seat turns to the tree
					local p = home.Position
					target = CFrame.lookAt(p, V(POS.banyan.X, p.Y, POS.banyan.Z))
				end
				local delta = target * home:Inverse()
				for _, d in chair:GetDescendants() do
					if d:IsA("BasePart") then
						local base = d:GetAttribute("HomeCF") :: CFrame?
						if not base then
							d:SetAttribute("HomeCF", d.CFrame)
							base = d.CFrame
						end
						d.CFrame = if toBanyan then delta * (base :: CFrame) else base :: CFrame
					end
				end
			end
		end
	end
end

local function rain(on: boolean, pink: boolean?)
	local fx = Workspace:FindFirstChild("Effects")
	local cloud = fx and fx:FindFirstChild("HujanTenda") :: BasePart?
	if on and not cloud and fx then
		local part = Instance.new("Part")
		part.Name = "HujanTenda"
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.Transparency = 1
		part.Size = V(16, 0.2, 12)
		part.CFrame = CFrame.new(0, 14, 1)
		local e = Instance.new("ParticleEmitter")
		e.Name = "Hujan"
		e.EmissionDirection = Enum.NormalId.Bottom
		e.Rate = 120
		e.Speed = NumberRange.new(40)
		e.Lifetime = NumberRange.new(0.15, 0.25)
		e.Size = NumberSequence.new(0.06)
		e.Color = ColorSequence.new(Color3.fromRGB(180, 200, 230))
		e.Transparency = NumberSequence.new(0.2)
		e.LightEmission = 0.3
		e.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
		e.Parent = part
		part.Parent = fx
		cloud = part
	end
	if cloud then
		if not on then
			cloud:Destroy()
		elseif pink then
			local e = cloud:FindFirstChild("Hujan") :: ParticleEmitter?
			if e then
				e.Color = ColorSequence.new(Color3.fromRGB(255, 150, 190))
			end
		end
	end
	State.push("Ambience", { rain = on })
end

-------------------------------------------------------------------------------------------
-- Per-anomaly behaviour: start, late (jumpscare), stop (revert)
-------------------------------------------------------------------------------------------
local HANDLERS: { [string]: { start: (Anomaly) -> (), late: (Anomaly) -> (), stop: (Anomaly) -> () } } = {}

HANDLERS.L01 = {
	start = function()
		Env.flicker(3)
	end,
	late = function()
		State.push("Jumpscare", { kind = "KuntiLamp" })
	end,
	stop = function()
		setLamp(true)
	end,
}

HANDLERS.L02 = {
	start = function(a)
		a.data.loop = task.spawn(function()
			while true do
				State.sfx("tekTek", POS.halte + V(0, 2, 0), { volume = 1.2 })
				task.wait(2.6)
			end
		end)
	end,
	late = function(a)
		local cart = Instance.new("Model")
		cart.Name = "GerobakKedua"
		local body = Instance.new("Part")
		body.Size = V(6, 2.4, 2.6)
		body.CFrame = CFrame.new(POS.halte + V(0, 2, -1.5))
		body.Color = Color3.fromRGB(15, 12, 10)
		body.Anchored = true
		body.CanCollide = false
		body.Parent = cart
		local bulb = Instance.new("Part")
		bulb.Size = V(0.4, 0.4, 0.4)
		bulb.Shape = Enum.PartType.Ball
		bulb.Material = Enum.Material.Neon
		bulb.Color = Color3.fromRGB(255, 220, 160)
		bulb.CFrame = CFrame.new(POS.halte + V(0, 5.2, -1.5))
		bulb.Anchored = true
		bulb.CanCollide = false
		bulb.Parent = cart
		cart.Parent = Workspace:FindFirstChild("Effects")
		a.data.cart = cart
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function(a)
		if a.data.loop then
			pcall(task.cancel, a.data.loop)
		end
		if a.data.cart then
			a.data.cart:Destroy()
		end
	end,
}

HANDLERS.L03 = {
	start = function()
		setMenu("NASI GORENG ARWAH\nHarga:\n1 NYAWA")
		State.sfx("creakShort", V(3.3, 5.6, -1.3))
	end,
	late = function(a)
		local board = path("Warung.Gerobak.PapanMenu") :: BasePart?
		if board then
			a.data.boardCF = board.CFrame
			board.CFrame = CFrame.new(3.3, 0.2, -2.4) * CFrame.Angles(math.rad(90), 0, math.rad(15))
			State.sfx("thudTarp", V(3.3, 1, -2))
		end
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function(a)
		local board = path("Warung.Gerobak.PapanMenu") :: BasePart?
		if board and a.data.boardCF then
			board.CFrame = a.data.boardCF
		end
		setMenu(nil)
	end,
}

HANDLERS.L04 = {
	start = function()
		setPatok("31")
	end,
	late = function()
		for i = 1, 4 do
			State.sfx("stepHeavy", POS.behindPlayer + V(0, 0, i * 0.3))
			task.wait(0.5)
		end
		State.push("Jumpscare", { kind = "Behind" })
	end,
	stop = function()
		setPatok("13")
	end,
}

HANDLERS.L05 = {
	start = function()
		State.flags.flowerWok = true
		State.push("Env", { id = "L05", on = true })
	end,
	late = function()
		ctx.Stall.cancelCook("Masakanmu berubah jadi kembang.")
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function()
		State.flags.flowerWok = false
		State.push("Env", { id = "L05", on = false })
	end,
}

HANDLERS.L06 = {
	start = function()
		setCat(true)
		State.sfx("whisper", POS.cat + V(0, 1, 0), { volume = 0.3 })
	end,
	late = function()
		State.push("Say", { who = "Si Belang", text = "Bapakmu titip salam." })
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function()
		setCat(false)
	end,
}

HANDLERS.L07 = {
	start = function(a)
		State.push("Ambience", { radio = "news" })
		a.data.loop = task.spawn(function()
			local lines = {
				"\"...berita lalu lintas. Malam Satu Suro, bus Sinar Kemuning...\"",
				"\"...menabrak pagar di tikungan KM 13 dan masuk jurang...\"",
				"\"...dua puluh tiga penumpang dilaporkan tewas...\"",
			}
			for _, line in lines do
				State.push("Say", { who = "Radio", text = line })
				task.wait(4)
			end
		end)
	end,
	late = function()
		State.push("Say", { who = "Radio", text = "\"...dan satu korban lagi, atas nama... Sukarto.\"" })
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function(a)
		if a.data.loop then
			pcall(task.cancel, a.data.loop)
		end
		State.push("Ambience", { radio = "music" })
	end,
}

HANDLERS.L08 = {
	start = function()
		chairs(true)
		State.sfx("creakShort", V(5.4, 1, -3.6))
	end,
	late = function()
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function()
		chairs(false)
	end,
}

HANDLERS.L09 = {
	start = function(a)
		local template = ServerStorage:FindFirstChild("BusSinarKemuning") :: Model?
		if not template then
			return
		end
		local bus = template:Clone()
		local body = bus:FindFirstChild("Badan")
		local light = body and body:FindFirstChild("LampuKabin") :: PointLight?
		if light then
			light.Enabled = true
		end
		bus.Parent = Workspace:FindFirstChild("Effects")
		a.data.bus = bus
		a.data.loop = task.spawn(function()
			local x = -120
			while x < 160 do
				bus:PivotTo(CFrame.new(x, 0, -16) * CFrame.Angles(0, math.rad(-90), 0))
				x += 0.9
				task.wait(0.08)
			end
		end)
	end,
	late = function(a)
		if a.data.bus then
			for _, w in a.data.bus:GetDescendants() do
				if w:HasTag("BusWindow") and w:IsA("BasePart") then
					w.Color = Color3.fromRGB(200, 220, 200)
				end
			end
		end
		State.caption("[para penumpang di jendela melambai padamu]")
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function(a)
		if a.data.loop then
			pcall(task.cancel, a.data.loop)
		end
		if a.data.bus then
			a.data.bus:Destroy()
		end
	end,
}

HANDLERS.L10 = {
	start = function()
		setLamp(true, Color3.fromRGB(255, 40, 30))
	end,
	late = function()
		State.sfx("roofCrash", V(0, 8.5, 1))
		State.push("TarpShadow", { kind = "roof" })
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function()
		setLamp(true)
	end,
}

HANDLERS.L11 = {
	start = function()
		rain(true)
	end,
	late = function()
		rain(true, true)
		State.caption("[air merah muda menetes dari terpal... warna kembang]")
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function()
		rain(false)
	end,
}

HANDLERS.L12 = {
	start = function()
		State.push("Env", { id = "L12", on = true })
	end,
	late = function()
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function()
		State.push("Env", { id = "L12", on = false })
	end,
}

HANDLERS.L13 = {
	start = function()
		State.push("Phone", { kind = "call", from = "BAPAK", ring = true })
	end,
	late = function()
		State.push("Phone", { kind = "voice", from = "BAPAK", text = "(napas...) Le... jangan buka terpal..." })
		State.push("Jumpscare", { kind = "Soft" })
	end,
	stop = function()
		State.push("Phone", { kind = "stop" })
	end,
}

HANDLERS.L14 = {
	start = function(a)
		local ok, model = pcall(Npc.buildDimas, State.target())
		if not ok then
			return
		end
		local spot = V(42, 0, -7.5)
		Npc.place(model, CFrame.lookAt(spot, V(0, 0, -7.5)), Workspace:FindFirstChild("Effects") or Workspace)
		local root = Npc.root(model)
		if root then
			root.Anchored = true
		end
		a.data.model = model
	end,
	late = function(a)
		local model = a.data.model
		if model and model.Parent then
			local root = Npc.root(model)
			if root then
				root.CFrame = CFrame.lookAt(POS.counter + V(0, 3, 0), V(0, 3, 3.4))
			end
		end
		State.push("Jumpscare", { kind = "Twin" })
	end,
	stop = function(a)
		if a.data.model then
			a.data.model:Destroy()
		end
	end,
}

-------------------------------------------------------------------------------------------
-- Lifecycle
-------------------------------------------------------------------------------------------
local function stopCurrent(a: Anomaly)
	if a.phase == "done" then
		return
	end
	a.phase = "done"
	local h = HANDLERS[a.id]
	if h then
		local ok, err = pcall(h.stop, a)
		if not ok then
			warn("[KM13] env stop", a.id, err)
		end
	end
	ctx.Stall.removeThreat(a)
	if current == a then
		current = nil
	end
	if not State.siege then
		State.push("Ambience", { crickets = true })
	end
	State.dirty()
end

local function begin(a: Anomaly)
	a.phase = "active"
	a.started = os.clock()
	current = a
	local def = Nights.ENV[a.id]
	State.caption(def.start, "warn")
	local h = HANDLERS[a.id]
	if h then
		Util.spawn("env " .. a.id, h.start, a)
	end
end

local function late(a: Anomaly)
	a.phase = "late"
	local h = HANDLERS[a.id]
	local def = Nights.ENV[a.id]
	State.caption(def.late, "warn")
	if h then
		Util.spawn("env late " .. a.id, h.late, a)
	end
	ctx.Game.mark(1, a.id)
	task.delay(4, function()
		stopCurrent(a)
	end)
end

function Env.start(entries: { { at: number, id: string } }, seed: number)
	Env.stop()
	rng = Random.new(seed)
	list = {}
	for _, e in entries do
		table.insert(list, { id = e.id, at = e.at, phase = "pending", data = {} })
	end
	flickerTimer = rng:NextNumber(40, 80)
	lemburNext = State.clock + 0.6
end

function Env.stop()
	for _, a in list do
		if a.phase ~= "pending" and a.phase ~= "done" then
			stopCurrent(a)
		end
	end
	list = {}
	current = nil
	setLamp(true)
	setPatok("13")
	setMenu(nil)
	setCat(false)
	chairs(false)
	rain(false)
	State.flags.flowerWok = false
end

function Env.active(): string?
	return current and current.id
end

function Env.update(dt: number)
	if State.phase ~= "Play" or State.paused then
		return
	end
	-- Mode Lembur: random anomalies forever.
	if State.mode == "Lembur" and not current and State.clock >= lemburNext then
		local id = Nights.LEMBUR_ENV[rng:NextInteger(1, #Nights.LEMBUR_ENV)]
		table.insert(list, { id = id, at = State.clock + 3 * SECONDS_TO_HOURS, phase = "pending", data = {} })
		lemburNext = State.clock + rng:NextNumber(0.6, 1.0)
	end
	for _, a in list do
		if a.phase == "pending" then
			if current or State.siege then
				continue
			end
			-- wait for the stall to be open before starting the next one
			if State.tarp ~= "open" or not State.safe then
				if State.clock >= a.at - 3 * SECONDS_TO_HOURS then
					a.at = State.clock + 8 * SECONDS_TO_HOURS
				end
				continue
			end
			if a.id == "L05" then
				-- the wok can only fill with flowers while cooking
				if State.clock >= a.at and State.cooking and not a.warned then
					a.warned = true
					a.phase = "warn"
					a.started = os.clock()
					current = a
					State.push("Ambience", { crickets = false })
					State.caption("[jangkrik berhenti]", "warn")
				end
			elseif not a.warned and State.clock >= a.at - 3 * SECONDS_TO_HOURS then
				a.warned = true
				a.phase = "warn"
				a.started = os.clock()
				current = a
				State.push("Ambience", { crickets = false })
				State.caption("[jangkrik berhenti]", "warn")
			end
		elseif a.phase == "warn" then
			if os.clock() - (a.started or 0) >= 3 then
				begin(a)
			end
		elseif a.phase == "active" then
			local def = Nights.ENV[a.id]
			if State.tarp == "closing" or State.tarp == "closed" then
				-- handled in onTarp
			elseif os.clock() - (a.started or 0) >= def.limit then
				late(a)
			end
		end
	end
	-- Ambient false alarms: one or two flickers (never three). More often after Nenek.
	flickerTimer -= dt * (if State.flags.extraFlicker then 2.5 else 1)
	if flickerTimer <= 0 then
		flickerTimer = rng:NextNumber(50, 110)
		if not current and State.tarp == "open" then
			Util.spawn("false flicker", Env.flicker, rng:NextInteger(1, 2))
		end
	end
end

function Env.onTarp(closed: boolean)
	if not closed then
		return
	end
	local a = current
	if not a then
		return
	end
	if a.phase == "warn" then
		-- closed early: the anomaly passes by without showing itself
		a.phase = "averted"
		ctx.Stall.addThreat(a)
		task.delay(Nights.ENV[a.id].leave, function()
			stopCurrent(a)
		end)
	elseif a.phase == "active" then
		a.phase = "averted"
		ctx.Stall.addThreat(a)
		State.stats.score += 1
		task.delay(Nights.ENV[a.id].leave, function()
			stopCurrent(a)
		end)
	end
end

-- L05 hooks
function Env.onCookStart()
	-- nothing extra; Env.update notices State.cooking
end

function Env.flowerServed()
	local a = current
	if a and a.id == "L05" and a.phase ~= "done" and a.phase ~= "late" then
		a.phase = "late"
		State.caption(Nights.ENV.L05.late, "warn")
		ctx.Game.mark(1, "L05")
		task.delay(2, function()
			stopCurrent(a)
		end)
	end
end

function Env.flowerCancelled()
	-- Cancelling the cooking is half of the answer; the stall still has to close.
end

-- L13: the player picked up the phone.
function Env.answerPhone()
	local a = current
	if a and a.id == "L13" and (a.phase == "active" or a.phase == "averted") then
		local h = HANDLERS.L13
		a.phase = "late"
		State.caption(Nights.ENV.L13.late, "warn")
		h.late(a)
		ctx.Game.mark(1, "L13")
		task.delay(3, function()
			stopCurrent(a)
		end)
	end
end

-- Debug / tests: trigger an anomaly now.
function Env.trigger(id: string)
	if current then
		stopCurrent(current)
	end
	table.insert(list, 1, { id = id, at = State.clock + 3 * SECONDS_TO_HOURS, phase = "pending", data = {} })
end

return Env
