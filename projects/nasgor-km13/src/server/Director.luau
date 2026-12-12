-- Customer director: spawns the night's buyers on schedule, walks them to the counter,
-- runs patience, and plays every reaction from the bestiary when the player serves,
-- closes the stall, asks, shines the flashlight or simply waits too long.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Customers = require(ReplicatedStorage.Shared.Customers)
local Nights = require(ReplicatedStorage.Shared.Nights)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Util = require(ReplicatedStorage.Shared.Util)

local Npc = require(script.Parent.Npc)
local State = require(script.Parent.State)

local Director = {}

local V = Vector3.new
local POS = Config.POS
local ctx: any = nil

type Cust = { [string]: any }

local queue: { any } = {}
local active: { Cust } = {}
local lingering: { Model } = {}
local counterCust: Cust? = nil
local sideCust: Cust? = nil
local nextId = 0
local seatTaken: { [number]: Cust } = {}
local dishes: { Model } = {}
local spawning = false
local lembur = false
local rng = Random.new()
local busModel: Model? = nil

local SIDE_SPOT = V(9.2, 0, 0.6)
local GENDERUWO_SPOT = V(0, 0, -5.9)
-- Served food lands right of the money tin, where the client's plate slides from the wok.
local FOOD_SPOT = V(1.1, 2.62, -1.2)
-- Dine-in seats: the bench left of the counter and the red chair right of it, taken in
-- turns so two diners do not sit arm in arm. Kursi2 stands behind Kursi1 (its front is
-- Kursi1's back), so nobody sits on it.
local SEATS = {
	{ pos = V(-6.4, 0, -4.2), top = 1.625, face = V(0, 0, 1) },
	{ chair = "Kursi1" },
	{ pos = V(-4.6, 0, -4.2), top = 1.625, face = V(0, 0, 1) },
}
-- How far in front of the seat a diner stands before sitting down.
local SEAT_STEP = 1.3
-- Dirty plates go into the wash basin beside the cart (Level "EmberCuci").
local BASIN_STAND = V(-5.6, 0, -2.9)

function Director.init(context)
	ctx = context
end

local function folder(): Instance
	return Workspace:FindFirstChild("Customers") or Workspace
end

-- Customers call the player at the cart by name.
local function displayName(): string
	local p = State.target()
	return if p then p.DisplayName else "Dimas"
end

local function fill(text: string): string
	return (text:gsub("{name}", displayName()))
end

local function alive(cust: Cust): boolean
	return cust.alive == true and cust.model ~= nil and cust.model.Parent ~= nil
end

-- Ground point, seat height and facing of dine-in seat `i` (chairs are read from the level,
-- so a moved chair still works).
local function seatPose(i: number): (Vector3?, number, Vector3)
	local s = SEATS[i]
	if not s.chair then
		return s.pos, s.top, s.face
	end
	local km = Workspace:FindFirstChild("KM13")
	local warung = km and km:FindFirstChild("Warung")
	local kursi = warung and warung:FindFirstChild("Kursi")
	local chair = kursi and kursi:FindFirstChild(s.chair)
	local seat = chair and chair:FindFirstChild("Dudukan")
	local back = chair and chair:FindFirstChild("Sandaran")
	if not (seat and back and seat:IsA("BasePart") and back:IsA("BasePart")) then
		return nil, 0, V(0, 0, 1)
	end
	local face = (seat.Position - back.Position) * V(1, 0, 1)
	return V(seat.Position.X, 0, seat.Position.Z), seat.Position.Y + seat.Size.Y / 2, if face.Magnitude > 0.01 then face.Unit else V(0, 0, 1)
end

local function reserveSeat(cust: Cust): number?
	for i = 1, #SEATS do
		if not seatTaken[i] and seatPose(i) then
			seatTaken[i] = cust
			cust.seat = i
			return i
		end
	end
	return nil
end

local function freeSeat(cust: Cust)
	if cust.seat and seatTaken[cust.seat] == cust then
		seatTaken[cust.seat] = nil
	end
	cust.seat = nil
end

local function release(cust: Cust)
	if counterCust == cust then
		counterCust = nil
	end
	if sideCust == cust then
		sideCust = nil
	end
	if State.current == cust then
		State.current = nil
	end
	if State.cooking and State.cooking.cust == cust then
		ctx.Stall.cancelCook("Pembelinya pergi.")
	end
	if cust.model and cust.model.Parent then
		Npc.patience(cust.model, nil)
		local gui = cust.model:FindFirstChild("Bubble")
		if gui then
			gui:SetAttribute("Keep", nil)
		end
	end
	State.dirty()
end

local function destroy(cust: Cust)
	cust.alive = false
	release(cust)
	freeSeat(cust)
	for _, m in cust.members or {} do
		if m.Parent then
			m:Destroy()
		end
	end
	if cust.model and cust.model.Parent then
		cust.model:Destroy()
	end
	local i = table.find(active, cust)
	if i then
		table.remove(active, i)
	end
	ctx.Stall.removeThreat(cust)
end

local function vanish(cust: Cust, seconds: number?)
	cust.alive = false
	release(cust)
	for _, m in cust.members or {} do
		task.spawn(Npc.vanish, m, seconds)
	end
	if cust.model then
		Npc.vanish(cust.model, seconds)
	end
	destroy(cust)
end

-- Replaces the customer's behaviour thread (used for every resolution).
local function react(cust: Cust, label: string, fn: (Cust) -> ())
	local old = cust.thread
	cust.thread = Util.spawn(label, function()
		fn(cust)
	end)
	if old and old ~= coroutine.running() and coroutine.status(old) ~= "dead" then
		pcall(task.cancel, old)
	end
end

-------------------------------------------------------------------------------------------
-- Paths
-------------------------------------------------------------------------------------------
local function spotFor(cust: Cust): Vector3
	if cust.side then
		return SIDE_SPOT
	elseif cust.kind == "genderuwo" then
		return GENDERUWO_SPOT
	end
	return POS.counter
end

local function approach(from: string): ({ Vector3 }, Vector3, Vector3)
	-- returns waypoints to the shoulder near the stall, the queue spot and the spawn point
	if from == "S1" then
		return { V(-4, 0, -7.5) }, POS.queueWest, POS.S1
	elseif from == "S2" then
		return { V(4, 0, -7.5) }, POS.queueEast, POS.S2
	elseif from == "Halte" then
		return { V(-4, 0, -7.5) }, POS.queueWest, POS.halte + V(0, 0, -1)
	elseif from == "Makam" then
		return { V(38, 0, -3), V(8, 0, -7.5), V(3, 0, -6.5) }, POS.queueEast, POS.makam
	elseif from == "Banyan" then
		return { V(-11, 0, 10), V(-11, 0, -6.5), V(-2, 0, -6.2) }, POS.queueWest, V(-4, 0, 19.5)
	elseif from == "Side" then
		return { V(14, 0, 4) }, SIDE_SPOT, V(24, 0, 12)
	elseif from == "Bus" then
		return { V(52, 0, -21), V(6, 0, -9), V(1, 0, -6.5) }, POS.queueEast, V(56, 0, -24)
	end
	return { V(4, 0, -7.5) }, POS.queueEast, POS.S2
end

local function exitPoints(cust: Cust): { Vector3 }
	local here = Npc.position(cust.model)
	local east = here.X >= 0
	local points
	if cust.def.from == "Makam" then
		points = { V(4, 0, -7.5), V(30, 0, -7.5), V(40, 0, 2) }
	elseif cust.def.from == "Halte" then
		points = { V(-4, 0, -7.5), V(-27, 0, -7.5) }
	elseif cust.def.from == "Banyan" then
		points = { V(-10, 0, -6.5), V(-11, 0, 10), V(-4, 0, 19) }
	elseif east then
		points = { V(4, 0, -7.5), V(46, 0, -7.5) }
	else
		points = { V(-4, 0, -7.5), V(-46, 0, -7.5) }
	end
	-- from the bench, the chair or the basin under the awning, step out in front of the
	-- cart first instead of walking through the furniture
	if here.Z > -5 and here.Z < -2 and math.abs(here.X) > 2.6 and math.abs(here.X) < 7.6 then
		table.insert(points, 1, V(if east then 2 else -2, 0, -3.3))
	end
	return points
end

local function leave(cust: Cust, opts: { [string]: any }?)
	release(cust)
	cust.state = "Leaving"
	if not alive(cust) then
		return destroy(cust)
	end
	local o = opts or {}
	local points = o.points or exitPoints(cust)
	local members = cust.members or {}
	for i, m in members do
		task.spawn(function()
			if m.Parent then
				Npc.walk(m, points, { speed = cust.speed })
			end
		end)
	end
	Npc.walk(cust.model, points, {
		speed = o.speed or cust.speed,
		backward = o.backward,
		faceTo = o.faceTo,
		reverseAnim = o.reverseAnim,
	})
	vanish(cust, 0.8)
end

-------------------------------------------------------------------------------------------
-- Served food
-------------------------------------------------------------------------------------------
local function effects(): Instance
	return Workspace:FindFirstChild("Effects") or Workspace
end

local function basin(): BasePart?
	local km = Workspace:FindFirstChild("KM13")
	local warung = km and km:FindFirstChild("Warung")
	local ember = warung and warung:FindFirstChild("EmberCuci")
	local water = ember and ember:FindFirstChild("Air")
	return if water and water:IsA("BasePart") then water else nil
end

-- Sets food down as a dirty dish: in the wash basin (stacked), or beside the money tin
-- when there is no basin. Cleared with the night.
local function dish(item: Model, from: Model?)
	local water = basin()
	local n = #dishes
	local cf = if water
		then CFrame.new(water.Position + V((n % 3 - 1) * 0.25, -0.03 + math.floor(n / 3) * 0.1, ((n + 1) % 2 - 0.5) * 0.3)) * CFrame.Angles(0, n * 1.3, 0)
		else CFrame.new(FOOD_SPOT + V(1.35, math.min(n, 6) * 0.13, 0))
	if from then
		Npc.drop(from, item, cf)
	else
		item:PivotTo(cf)
	end
	item.Parent = effects()
	table.insert(dishes, item)
end

-- The order appears where the client's plate lands, then the customer picks it up. A
-- dine-in customer (eatHere, or a random "makan sini") gets a plate and a seat, reserved
-- now; everyone else, or a dine-in customer with every seat taken, a takeaway bag.
local function takeFood(c: Cust, extras: any)
	local order = c.order or {}
	local dineIn = c.human == true and (c.def.eatHere == true or (c.kind == "Acak" and order.bungkus == false))
	local seat = if dineIn then reserveSeat(c) else nil
	local item = Npc.food(extras, seat == nil, order.qty)
	task.wait(0.5) -- the client's plate is still sliding over from the wok
	item:PivotTo(CFrame.new(FOOD_SPOT))
	item.Parent = effects()
	task.wait(0.8)
	if not alive(c) then
		-- gone before taking it (a ghost that vanished): left on the counter, to one side
		freeSeat(c)
		dish(item)
		return
	end
	Npc.face(c.model, FOOD_SPOT)
	Npc.carry(c.model, item)
	c.food = item
end

-- Sits down with the plate, eats it spoon by spoon, then puts the empty plate in the wash
-- basin on the way out.
local function eatAt(c: Cust)
	local pos, top, face = seatPose(c.seat)
	if not pos then
		freeSeat(c)
		return
	end
	local m = c.model
	Npc.walk(m, { pos + face * SEAT_STEP }, { speed = c.speed })
	if not alive(c) then
		return
	end
	local root = Npc.root(m)
	if root then
		root.Anchored = true
		local hip = pos + V(0, top + 1.1, 0)
		root.CFrame = CFrame.lookAt(hip, hip + face)
	end
	Npc.play(m, "sit")
	local rice = c.food and c.food:FindFirstChild("Nasi")
	for i = 1, 5 do
		task.wait(2.2)
		if rice and rice:IsA("BasePart") and rice.Parent then
			local f = 1 - i / 5
			rice.Size = V(0.7 * math.max(f, 0.2), 0.35 * math.max(f, 0.25), 0.7 * math.max(f, 0.2))
		end
	end
	for _, name in { "Nasi", "Telur", "Kuning", "Sayur" } do
		local p = c.food and c.food:FindFirstChild(name)
		if p then
			p:Destroy()
		end
	end
	if root then
		local stand = pos + face * SEAT_STEP + V(0, 3, 0)
		root.CFrame = CFrame.lookAt(stand, stand + face)
		root.Anchored = false
	end
	freeSeat(c)
	Npc.play(m, "idle")
	if c.food and basin() then
		Npc.walk(m, { BASIN_STAND }, { speed = c.speed })
		local water = basin()
		if alive(c) and c.food and water then
			Npc.face(m, water.Position)
			task.wait(0.3)
			dish(c.food, m)
			c.food = nil
		end
	end
end

-------------------------------------------------------------------------------------------
-- Spawning
-------------------------------------------------------------------------------------------
local function busArrive(): Model?
	local template = game:GetService("ServerStorage"):FindFirstChild("BusSinarKemuning") :: Model?
	if not template then
		return nil
	end
	if busModel and busModel.Parent then
		return busModel
	end
	local bus = template:Clone()
	bus:PivotTo(CFrame.new(150, 0, -27) * CFrame.Angles(0, math.rad(90), 0))
	bus.Parent = Workspace:FindFirstChild("Effects") or Workspace
	busModel = bus
	local from, to = 150, POS.busStop.X
	for i = 1, 60 do
		local x = Util.lerp(from, to, 1 - (1 - i / 60) ^ 2)
		bus:PivotTo(CFrame.new(x, 0, -27) * CFrame.Angles(0, math.rad(90), 0))
		task.wait(0.1)
	end
	State.sfx("airBrake", POS.busStop)
	return bus
end

local function busLeave(toRavine: boolean)
	local bus = busModel
	busModel = nil
	if not bus or not bus.Parent then
		return
	end
	if toRavine then
		local start = bus:GetPivot().Position
		for i = 1, 80 do
			local t = i / 80
			local x = Util.lerp(start.X, -10, t)
			local z = Util.lerp(-27, -31, t)
			bus:PivotTo(CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(90 - t * 25), 0))
			task.wait(0.06)
		end
		State.caption("[bus melaju ke arah jurang... lalu hilang]")
	else
		State.sfx("busDoor", bus:GetPivot().Position)
		State.sfx("engineHum", bus:GetPivot().Position, { duration = 4 })
		task.wait(4.2)
		State.caption("[dengung mesin berhenti tiba-tiba]")
	end
	local parts = {}
	for _, d in bus:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	for s = 1, 10 do
		for _, p in parts do
			p.Transparency = math.max(p.Transparency, s / 10)
		end
		task.wait(0.06)
	end
	bus:Destroy()
end

local function arrive(cust: Cust)
	cust.state = "Counter"
	local spot = spotFor(cust)
	Npc.face(cust.model, V(0, 0, 3.4))
	if cust.kind == "kuntilanak" or cust.kind == "tuyul" or cust.kind == "kembaran" then
		cust.model:SetAttribute("WatchPlayer", true)
	end
	if cust.kind == "Rendi" then
		-- Rendi always takes his helmet off; the headless driver never does.
		for _, name in { "Helm", "Visor" } do
			local p = cust.model:FindFirstChild(name)
			if p and p:IsA("BasePart") then
				p.Transparency = 1
			end
		end
		local held = cust.model:FindFirstChild("HelmTangan")
		if held and held:IsA("BasePart") then
			held.Transparency = 0
		end
	end
	cust.patienceMax = cust.def.patience or (if cust.human then Config.PATIENCE.normal else Config.PATIENCE.anomaly)
	cust.patience = cust.patienceMax
	Npc.say(cust.model, fill(cust.orderText), true)
	Npc.patience(cust.model, 1)
	if State.current == nil or (State.current.side and not cust.side) then
		State.current = cust
	end
	if cust.kind == "kuntilanak" and cust.intro then
		State.sfx("giggle", spot)
	elseif cust.kind == "genderuwo" then
		State.sfx("growl", spot + V(0, 7, 0))
	end
	State.push("Customer", { id = cust.id, model = cust.model, name = cust.name, side = cust.side })
	State.dirty()
	_ = spot
end

local function patienceLoop(cust: Cust)
	while alive(cust) and cust.state == "Counter" do
		local dt = task.wait(0.1)
		if State.phase == "Play" and not State.paused and State.tarp == "open" then
			local cooking = State.cooking and State.cooking.cust == cust
			if not cooking then
				cust.patience -= dt
			end
			Npc.patience(cust.model, cust.patience / cust.patienceMax)
			if cust.patience <= 0 then
				Director.timeout(cust)
				return
			end
			-- Tuyul grabs coins while the player is busy cooking for someone else.
			if cust.kind == "tuyul" and State.cooking and State.cooking.cust ~= cust then
				cust.stealTimer = (cust.stealTimer or 0) + dt
				if cust.stealTimer > 4 then
					Director.steal(cust)
					return
				end
			end
		end
	end
end

local function runCustomer(cust: Cust)
	local pre, queueSpot, _spawn = approach(cust.def.from)
	if cust.deferred then
		busArrive()
		if not cust.alive then
			return
		end
		local d = cust.deferred
		cust.deferred = nil
		Npc.place(cust.model, d.cf, folder())
		for i, m in cust.members do
			Npc.place(m, d.cf + d.offsets[i], folder())
		end
		task.wait(1.5)
	end
	cust.state = "Approach"
	local walkOpts = {
		speed = cust.speed,
		shouldPause = if cust.creep then function()
			return cust.watched == true
		end else nil,
		reverseAnim = cust.kind == "nenek",
	}
	for i, m in cust.members or {} do
		local offset = if i == 1 then V(-1.9, 0, -0.6) else V(1.9, 0, -0.6)
		task.spawn(function()
			local pts = {}
			for _, p in pre do
				table.insert(pts, p + offset)
			end
			table.insert(pts, POS.counter + offset)
			Npc.walk(m, pts, { speed = cust.speed })
			Npc.face(m, V(0, 0, 3.4))
		end)
	end
	Npc.walk(cust.model, pre, walkOpts)
	if not alive(cust) then
		return
	end
	if cust.side then
		while sideCust and sideCust ~= cust do
			task.wait(0.3)
		end
		sideCust = cust
	else
		local waited = 0
		local queued = false
		while counterCust and counterCust ~= cust do
			if not queued then
				queued = true
				cust.state = "Queue"
				Npc.walk(cust.model, { queueSpot }, { speed = cust.speed })
				Npc.face(cust.model, V(0, 0, 0))
				if cust.human then
					Npc.say(cust.model, "(menunggu giliran)", false)
				end
			end
			local dt = task.wait(0.2)
			if State.phase == "Play" and not State.paused then
				waited += dt
			end
			if cust.human and waited > Config.PATIENCE.queue then
				Npc.say(cust.model, "Lama banget... nggak jadi, deh.")
				State.stats.lost += 1
				return leave(cust)
			end
			if not alive(cust) then
				return
			end
		end
		counterCust = cust
	end
	cust.state = "Approach"
	Npc.walk(cust.model, { spotFor(cust) }, walkOpts)
	if not alive(cust) then
		return
	end
	arrive(cust)
	patienceLoop(cust)
end

function Director.spawn(entry: any, opts: { [string]: any }?): Cust?
	local def = Customers.get(entry.kind)
	if not def then
		warn("[KM13] unknown customer kind", entry.kind)
		return nil
	end
	nextId += 1
	local order = entry.order or Nights.orderFor(entry, rng)
	local cust: Cust = {
		id = nextId,
		kind = entry.kind,
		def = def,
		entry = entry,
		name = def.name,
		human = def.human,
		intro = entry.intro == true,
		order = order,
		orderText = order.text or def.order.text or "",
		asked = false,
		flashed = false,
		alive = true,
		state = "Spawn",
		side = def.from == "Side",
		speed = def.speed or Config.WALK_SPEED,
		members = {},
		rng = Random.new(entry.seed or nextId),
	}
	if entry.kind == "pocong" and State.night >= 4 and not cust.intro and cust.rng:NextNumber() < 0.5 then
		cust.creep = true
		cust.speed = 5
	end
	-- the kembaran copies whoever is at the cart
	local copied = State.target()
	local ok, model = pcall(Npc.build, entry.kind, entry, copied)
	if not ok then
		warn("[KM13] could not build", entry.kind, model)
		return nil
	end
	cust.model = model
	model:SetAttribute("CustomerId", cust.id)
	model:SetAttribute("Step", def.step)
	model:SetAttribute("Human", def.human)
	if def.mirror then
		model:SetAttribute("MirrorForm", def.mirror)
	end
	if entry.kind == "kembaran" and copied then
		-- its true form in the mirror is that player's faceless copy (Actors.buildForPlayer)
		model:SetAttribute("AvatarOf", copied.UserId)
	end
	if cust.creep then
		model:SetAttribute("Creep", true)
	end
	local _, _, spawnAt = approach(def.from)
	local face = if spawnAt.X < 0 then V(1, 0, 0) else V(-1, 0, 0)
	local cf = CFrame.lookAt(spawnAt, spawnAt + face)
	if entry.kind == "penumpang98" then
		-- the three passengers step out only once the bus has stopped
		cust.deferred = { cf = cf, offsets = { V(-1.9, 0, 0), V(1.9, 0, 0) } }
		for i = 1, 2 do
			local m = Npc.buildPassenger(i + 1)
			m:SetAttribute("Step", "drip")
			m:SetAttribute("CustomerId", cust.id)
			table.insert(cust.members, m)
		end
	else
		Npc.place(model, cf, folder())
	end
	table.insert(active, cust)
	cust.thread = Util.spawn("customer " .. entry.kind, runCustomer, cust)
	_ = opts
	return cust
end

-------------------------------------------------------------------------------------------
-- Night lifecycle
-------------------------------------------------------------------------------------------
function Director.start(schedule: any, seed: number)
	Director.stop()
	queue = {}
	for _, e in schedule.customers do
		table.insert(queue, Util.copy(e))
	end
	rng = Random.new(seed)
	spawning = true
	lembur = State.mode == "Lembur"
end

function Director.stop()
	spawning = false
	for _, cust in table.clone(active) do
		if cust.thread and coroutine.status(cust.thread) ~= "dead" and cust.thread ~= coroutine.running() then
			pcall(task.cancel, cust.thread)
		end
		destroy(cust)
	end
	active = {}
	for _, m in lingering do
		if m.Parent then
			m:Destroy()
		end
	end
	lingering = {}
	for _, d in dishes do
		if d.Parent then
			d:Destroy()
		end
	end
	dishes = {}
	seatTaken = {}
	counterCust, sideCust = nil, nil
	State.current = nil
	if busModel then
		busModel:Destroy()
		busModel = nil
	end
	local f = Workspace:FindFirstChild("Customers")
	if f then
		f:ClearAllChildren()
	end
end

function Director.stopSpawning()
	spawning = false
end

function Director.activeCount(includeSide: boolean?): number
	local n = 0
	for _, c in active do
		if (c.state == "Spawn" or c.state == "Approach" or c.state == "Queue" or c.state == "Counter") and (includeSide or not c.side) then
			n += 1
		end
	end
	return n
end

function Director.pending(): number
	return #queue
end

function Director.update(_dt: number)
	if State.phase ~= "Play" or State.paused then
		return
	end
	if lembur and #queue == 0 and Director.activeCount(true) == 0 then
		table.insert(queue, Nights.lemburEntry(rng, State.clock + rng:NextNumber(0.08, 0.2)))
	end
	if not spawning or State.tarp ~= "open" or not State.safe then
		return
	end
	local entry = queue[1]
	if not entry or State.clock < entry.at then
		return
	end
	local def = Customers.get(entry.kind)
	if def.from == "Side" then
		if sideCust or Director.hasKind("tuyul") then
			return
		end
	elseif Director.activeCount() >= Config.MAX_ACTIVE_CUSTOMERS then
		return
	end
	table.remove(queue, 1)
	Director.spawn(entry)
end

function Director.hasKind(kind: string): boolean
	for _, c in active do
		if c.kind == kind and c.alive then
			return true
		end
	end
	return false
end

function Director.find(id: number): Cust?
	for _, c in active do
		if c.id == id then
			return c
		end
	end
	return nil
end

function Director.current(): Cust?
	local c = State.current
	if c and c.alive and c.state == "Counter" then
		return c
	end
	-- fall back to whoever is waiting
	if counterCust and counterCust.state == "Counter" then
		State.current = counterCust
		return counterCust
	end
	if sideCust and sideCust.state == "Counter" then
		State.current = sideCust
		return sideCust
	end
	return nil
end

-------------------------------------------------------------------------------------------
-- Player actions
-------------------------------------------------------------------------------------------
function Director.ask(index: number)
	local cust = Director.current()
	if not cust then
		return State.hint("Tidak ada pembeli untuk ditanya.", 3)
	end
	if cust.asked then
		return State.hint("Kamu sudah bertanya pada pembeli ini.", 3)
	end
	local key = Customers.QUESTION_KEYS[index]
	if not key then
		return
	end
	cust.asked = true
	local answer = cust.def.answers[key]
	if not answer then
		local pool = Customers.RANDOM_ANSWERS[key]
		answer = pool[cust.rng:NextInteger(1, #pool)]
		-- random buyers who asked for less salt say so
		if key == "garam" and cust.order.extras and cust.order.extras.garam then
			answer = "Sedikit aja, Mas. Lagi diet garam."
		end
	end
	answer = fill(answer)
	State.push("Say", { who = "Dimas", text = Customers.QUESTIONS[index] })
	task.delay(0.8, function()
		if alive(cust) then
			Npc.say(cust.model, answer)
			State.push("Say", { who = cust.name, text = answer })
			if cust.kind == "kuntilanak" then
				State.sfx("giggle", Npc.position(cust.model))
			elseif cust.kind == "genderuwo" then
				State.sfx("growl", Npc.position(cust.model) + V(0, 7, 0))
			end
		end
	end)
	State.dirty()
end

function Director.flash(id: number)
	local cust = Director.find(id)
	if not cust or cust.state ~= "Counter" or cust.flashed then
		return
	end
	cust.flashed = true
	if cust.kind == "tuyul" then
		react(cust, "tuyul flee", function(c)
			Npc.say(c.model, "Hiii!")
			State.sfx("childGiggle", Npc.position(c.model))
			State.stats.score += 1
			leave(c, { points = { V(16, 0, 6), V(30, 0, 18) }, speed = 12 })
		end)
		return
	end
	if cust.human then
		cust.patience -= cust.patienceMax * Config.PATIENCE.flashPenalty
		Npc.say(cust.model, "Aduh, silau, Mas!")
	end
end

-- A creeping customer stands still while any player looks at it.
function Director.look(id: number, watched: boolean, player: Player?)
	local cust = Director.find(id)
	if not cust then
		return
	end
	local watchers = cust.watchers or {}
	cust.watchers = watchers
	watchers[player or "debug"] = if watched then true else nil
	for who in watchers do
		if typeof(who) == "Instance" and not who.Parent then
			watchers[who] = nil
		end
	end
	cust.watched = next(watchers) ~= nil
end

-- Tek-tek: calls the next buyer sooner when the stall is quiet. After 02:00 from night 5
-- the call is risky: the next ordinary buyer may be replaced by an anomaly.
function Director.tek()
	if State.phase ~= "Play" then
		return
	end
	if Director.activeCount() == 0 and queue[1] and queue[1].at > State.clock + 0.03 then
		queue[1].at = State.clock + 0.03
	end
	if State.night >= 5 and State.clock >= Config.STARE_HOUR and State.mode == "Story" then
		local def = Nights.DEF[State.night]
		for _, e in queue do
			local cdef = Customers.get(e.kind)
			if cdef.human and e.kind ~= "Ucup" and e.kind ~= "PakDarto" then
				if rng:NextNumber() < 0.5 and def and def.anomalies then
					e.kind = def.anomalies[rng:NextInteger(1, #def.anomalies)]
					e.intro = false
					e.order = Nights.orderFor(e, rng)
				end
				break
			end
		end
	end
end

function Director.steal(cust: Cust)
	react(cust, "tuyul steal", function(c)
		local stolen = math.floor(State.money * 0.25 / 1000) * 1000
		State.money -= stolen
		State.sfx("coins", POS.tin)
		State.caption(`[gemerincing koin... kaleng uangmu berkurang {Util.money(stolen)}]`)
		State.sfx("childGiggle", Npc.position(c.model))
		State.dirty()
		leave(c, { points = { V(16, 0, 6), V(30, 0, 18) }, speed = 12 })
	end)
end

local function payNormal(cust: Cust, extras: any, seconds: number)
	local pay, correct, tip = Rules.payment(cust.order, extras, seconds)
	State.money += pay
	State.stats.served += 1
	State.stats.score += 1
	if not correct then
		State.stats.wrongServe += 1
	end
	State.sfx("coins", POS.tin)
	State.push("Paid", { amount = pay, tip = tip, correct = correct })
	if not correct then
		Npc.say(cust.model, "Lho, kok begini, Mas? Saya nggak pesan ini...")
	else
		local line = cust.def.served
		if cust.kind == "Acak" then
			line = Customers.RANDOM_SERVED[cust.rng:NextInteger(1, #Customers.RANDOM_SERVED)]
		end
		Npc.say(cust.model, fill(line or "Makasih, Mas."))
		if cust.kind == "Rendi" or cust.kind == "PakDarto" or cust.kind == "MbakSari" or cust.kind == "Tio" then
			State.push("Say", { who = cust.name, text = fill(line or "") })
		end
	end
	State.dirty()
end

-- Serving. `extras` are the toppings the player chose; `seconds` is the cooking time.
function Director.serve(cust: Cust, extras: any, seconds: number)
	cust.state = "Served"
	release(cust)
	local kind = cust.kind
	if cust.human then
		if cust.order.free then
			if not State.kindTonight then
				State.kindTonight = true
				State.kindness += 1
			end
			State.stats.served += 1
			State.stats.score += 1
			react(cust, "ucup served", function(c)
				Npc.say(c.model, fill(c.def.served))
				State.push("Say", { who = c.name, text = fill(c.def.served) })
				State.caption("[Kebaikan +1]", "info")
				takeFood(c, extras)
				task.wait(1.7)
				leave(c)
			end)
			return
		end
		payNormal(cust, extras, seconds)
		react(cust, "served " .. kind, function(c)
			takeFood(c, extras)
			if c.seat then
				eatAt(c)
			else
				task.wait(1.2)
			end
			leave(c)
		end)
		return
	end

	-- Anomalies
	State.lastServedKind = kind
	local marks = Rules.SERVE_MARKS[kind]
	if marks == "E1" or marks == "E4" then
		Npc.say(cust.model, fill(cust.def.served or ""))
		ctx.Game.ending(marks, { lastKind = kind })
		return
	end
	State.stats.wrongServe += 1
	-- ghosts take their order too (a bag, even the ones that run off with it)
	task.spawn(takeFood, cust, extras)
	if kind == "tuyul" then
		State.money = math.floor(State.money / 2)
		State.caption("[koin emasnya berubah jadi daun... uangmu tinggal setengah]")
		State.sfx("childGiggle", Npc.position(cust.model))
		State.dirty()
		react(cust, "tuyul served", function(c)
			leave(c, { points = { V(16, 0, 6), V(30, 0, 18) }, speed = 12 })
		end)
		return
	end
	react(cust, "served " .. kind, function(c)
		Director.servedGhost(c)
	end)
	ctx.Game.mark(marks :: number, kind)
end

function Director.servedGhost(c: Cust)
	local kind = c.kind
	local pos = Npc.position(c.model)
	if kind == "pocong" then
		Npc.say(c.model, "...")
		ctx.Stall.dropProp("Daun", POS.counter + V(0.4, 2.65, 2.6))
		State.caption("[ia membayar dengan selembar daun waru basah... kaleng uang berbau tanah]")
		task.wait(2.5)
		leave(c)
	elseif kind == "kuntilanak" then
		Npc.face(c.model, pos + V(0, 0, -5))
		State.push("PlateFx", { kind = "petals" })
		State.sfx("laughEar", nil, { ear = "left" })
		task.wait(6)
		leave(c, { points = { V(-4, 0, -7.5), V(-14, 0, -6), V(-12, 0, 12), V(-4, 0, 18) }, speed = 4 })
	elseif kind == "genderuwo" then
		Npc.say(c.model, "AKU MASUK, YA.")
		c.model:SetAttribute("Breath", true)
		local path = { V(-10, 0, -6), V(-10, 0, 10), V(0, 0, 9.5), POS.behindPlayer }
		Npc.walk(c.model, path, { speed = 4 })
		Npc.face(c.model, V(0, 0, 0))
		c.alive = false
		local i = table.find(active, c)
		if i then
			table.remove(active, i)
		end
		table.insert(lingering, c.model)
		State.caption("[napas berat di belakangmu... sampai subuh]")
	elseif kind == "ojol" then
		task.delay(3, function()
			State.push("Phone", { kind = "notif", from = "JekNesia", text = "Pesanan selesai. Penilaian ★★★★★ — Almarhum." })
		end)
		task.wait(1.5)
		leave(c, { points = { V(4, 0, -7.5), V(30, 0, -7.5), V(40, 0, 2), V(48, 0, 12) } })
	elseif kind == "nenek" then
		Npc.say(c.model, fill(c.def.served or ""))
		ctx.Stall.dropProp("Kembang", V(-2.3, 3.85, -0.55))
		State.flags.extraFlicker = true
		task.wait(2.5)
		leave(c, { points = { V(-4, 0, -7.5), V(-12, 0, -6), V(-12, 0, 12), V(-4, 0, 18) }, reverseAnim = true })
	elseif kind == "penumpang98" then
		Npc.say(c.model, "Terima kasih...")
		task.wait(2)
		for _, m in c.members do
			task.spawn(Npc.walk, m, { V(6, 0, -12), V(56, 0, -24) }, { speed = c.speed })
		end
		Npc.walk(c.model, { V(6, 0, -12), V(56, 0, -24) }, { speed = c.speed })
		for _, m in c.members do
			m:Destroy()
		end
		c.members = {}
		c.model:Destroy()
		destroy(c)
		busLeave(true)
	elseif kind == "sari_palsu" then
		Npc.face(c.model, pos + V(0, 0, -5))
		State.push("Jumpscare", { kind = "SariBack", soft = true })
		task.wait(2.5)
		leave(c)
	else
		task.wait(1.5)
		leave(c)
	end
end

-- The player waited too long.
function Director.timeout(cust: Cust)
	cust.state = "Timeout"
	release(cust)
	react(cust, "timeout " .. cust.kind, function(c)
		if c.human then
			if c.kind == "Ucup" then
				Npc.say(c.model, fill(c.def.closed or "..."))
			else
				Npc.say(c.model, "Lama banget, Mas... nggak jadi, deh.")
				State.stats.lost += 1
			end
			task.wait(1.5)
			return leave(c)
		end
		if c.kind == "tuyul" then
			Director.steal(c)
			return
		end
		State.caption("[ia tidak mau pergi... ia masuk]")
		State.push("Jumpscare", { kind = "Lunge", model = c.model })
		ctx.Game.mark(1, c.kind)
		task.wait(1.2)
		vanish(c, 0.4)
	end)
end

-- L05: the wok turned into frangipani and the player served it anyway.
function Director.failServe(cust: Cust)
	cust.state = "Served"
	release(cust)
	react(cust, "fail", function(c)
		if c.human then
			Npc.say(c.model, "Lho... ini kembang?! Nggak jadi, Mas!")
			State.stats.lost += 1
		end
		task.wait(1.5)
		leave(c)
	end)
end

-------------------------------------------------------------------------------------------
-- Closing the stall
-------------------------------------------------------------------------------------------
local CLOSED_TIME = {
	pocong = 7, kuntilanak = 8, tuyul = 6, genderuwo = 10, ojol = 7, nenek = 9,
	penumpang98 = 9, sari_palsu = 8, kembaran = 7, pakrt_palsu = 6, tio_palsu = 6, bapak_palsu = 13,
}

local function closedGhost(c: Cust)
	local kind = c.kind
	local pos = Npc.position(c.model)
	local total = CLOSED_TIME[kind] or 7
	local started = os.clock()
	if kind == "pocong" then
		State.caption("[duk... duk... duk... duk... menjauh]")
		task.spawn(leave, c, { speed = 3 })
	elseif kind == "kuntilanak" then
		State.push("TarpShadow", { kind = "float" })
		State.sfx("giggle", pos + V(-6, 3, 4))
		task.delay(3, function()
			State.sfx("giggle", V(-4, 6, 18), { volume = 0.3 })
		end)
		State.caption("[bayangan melayang melintas di terpal... tawa memudar ke arah beringin]")
		task.spawn(leave, c, { points = { V(-12, 0, -6), V(-12, 0, 12), V(-4, 0, 18) }, speed = 5 })
	elseif kind == "tuyul" then
		State.sfx("coins", pos)
		State.caption("[langkah kecil berlari ke gelap... gemerincing memudar]")
		task.spawn(leave, c, { points = { V(16, 0, 6), V(30, 0, 18) }, speed = 12 })
	elseif kind == "genderuwo" then
		State.push("TarpShadow", { kind = "big" })
		State.sfx("thudTarp", V(0, 4, -2.2))
		State.caption("[bayangan besar di terpal... terpal menggembung didorong]")
		task.wait(3)
		State.sfx("stepHeavy", pos)
		State.caption("[langkah berat menjauh]")
		task.spawn(leave, c, { speed = 4 })
	elseif kind == "ojol" then
		State.sfx("horn", pos + V(0, 0, -4))
		State.caption("[klakson pelan sekali... lalu sepi]")
		task.spawn(leave, c)
	elseif kind == "nenek" then
		State.caption("[sandal diseret menjauh... ke arah beringin]")
		task.spawn(leave, c, { points = { V(-12, 0, -6), V(-12, 0, 12), V(-4, 0, 18) }, reverseAnim = true })
	elseif kind == "penumpang98" then
		task.spawn(function()
			for _, m in c.members do
				task.spawn(Npc.vanish, m, 1)
			end
			c.members = {}
			Npc.vanish(c.model, 1)
		end)
		busLeave(false)
	elseif kind == "sari_palsu" then
		State.sfx("trolley", pos)
		State.caption("[troli rumah sakit berderit menjauh]")
		task.spawn(leave, c, { backward = true, faceTo = V(0, 0, 3.4) })
	elseif kind == "kembaran" then
		for _, gap in { 0.35, 0.35, 0 } do
			State.sfx("knock", V(0, 4, -2.3))
			task.wait(gap)
		end
		State.caption("[tiga ketukan... dengan irama tek-tek-mu]")
		task.wait(2)
		task.spawn(vanish, c, 1)
	elseif kind == "bapak_palsu" then
		for _, line in {
			"Le... buka, Le...",
			"Bapak kedinginan...",
			"Bapak cuma mau lihat kamu...",
		} do
			State.push("Say", { who = "Bapak", text = line })
			State.sfx("whisper", V(0, 4, -3), { volume = 0.4 })
			task.wait(2.6)
		end
		State.sfx("creak", V(0, 4, -3))
		State.caption("[suaranya berubah jadi derit kayu]")
		task.spawn(leave, c)
	else
		State.caption("[langkah menjauh]")
		task.spawn(leave, c)
	end
	local remaining = total - (os.clock() - started)
	if remaining > 0 then
		task.wait(remaining)
	end
	ctx.Stall.removeThreat(c)
	State.stats.score += 1
end

function Director.onTarp(closed: boolean)
	if not closed then
		return
	end
	for _, cust in table.clone(active) do
		if not cust.alive then
			continue
		end
		local st = cust.state
		if st ~= "Spawn" and st ~= "Approach" and st ~= "Queue" and st ~= "Counter" then
			continue
		end
		local far = Util.flat(Npc.position(cust.model), POS.counter) > 22
		if far and cust.kind ~= "penumpang98" then
			-- still on the road: they turn back and come again later
			local entry = cust.entry
			entry.at = State.clock + 0.12
			table.insert(queue, 1, entry)
			destroy(cust)
			continue
		end
		cust.state = "Closed"
		release(cust)
		if cust.human then
			react(cust, "closed human", function(c)
				if c.kind == "Ucup" then
					Npc.say(c.model, fill(c.def.closed or "..."))
					State.caption("[langkah kecil menjauh] \"...nggak apa-apa, Mas.\"")
				else
					Npc.say(c.model, "Lho, tutup, Mas?")
					State.stats.closedNormal += 1
				end
				task.wait(1.2)
				leave(c)
			end)
		else
			ctx.Stall.addThreat(cust)
			react(cust, "closed ghost", closedGhost)
		end
	end
	counterCust, sideCust = nil, nil
	State.current = nil
	State.dirty()
end

-- Everyone flees (Mbah Beringin rises on night 7).
function Director.scatter()
	spawning = false
	for _, cust in table.clone(active) do
		if cust.alive then
			cust.state = "Closed"
			react(cust, "scatter", function(c)
				vanish(c, 1.2)
			end)
		end
	end
end

-- Special visitors who are not customers (Bang Jago on night 5).
function Director.visitor(kind: string)
	Util.spawn("visitor " .. kind, function()
		local model = Npc.build(kind, { seed = 5 }, nil)
		model:SetAttribute("Step", "step")
		Npc.place(model, CFrame.lookAt(POS.S1, POS.S1 + V(1, 0, 0)), folder())
		Npc.walk(model, { V(-4, 0, -7.5), V(-2.6, 0, -5.4) })
		Npc.face(model, V(0, 0, 3.4))
		local lines = {
			"Mas Dimas! Setoran bapakmu nunggak tiga bulan.",
			"Kalau malam ini setorannya kurang lagi, gerobak ini saya angkut. Paham?",
			"Perjanjian ya perjanjian.",
		}
		Npc.play(model, "point")
		for _, line in lines do
			if not model.Parent then
				return
			end
			Npc.say(model, line)
			State.push("Say", { who = "Bang Jago", text = line })
			task.wait(4)
		end
		Npc.walk(model, { V(-4, 0, -7.5), V(-46, 0, -7.5) })
		Npc.vanish(model, 0.6)
	end)
end

function Director.spawnNow(kind: string, extra: { [string]: any }?): Cust?
	local entry = { at = State.clock, kind = kind, intro = true, seed = rng:NextInteger(1, 1e6) }
	if extra then
		for k, v in extra do
			(entry :: any)[k] = v
		end
	end
	entry.order = Nights.orderFor(entry :: any, rng)
	return Director.spawn(entry)
end

function Director.debugInfo(): string
	local parts = {}
	for _, c in active do
		table.insert(parts, `{c.id}:{c.kind}:{c.state}`)
	end
	return `queue={#queue} next={queue[1] and (queue[1].kind .. "@" .. Util.clock(queue[1].at)) or "-"} active=[{table.concat(parts, ", ")}] current={State.current and State.current.kind or "-"}`
end

return Director
