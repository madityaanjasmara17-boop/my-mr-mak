-- Loot in the house (GDD 5.2): spawning per night, picking up (bag / two hands / heavy,
-- carried slowly by one player), dropping, placing, throwing, cracks on fragile items,
-- banking into the pick-up's bed and the bed's value on the chalkboard. Nothing needs a
-- second player, so a solo crew can take every item.
--
-- An item record: { uid, id, class, base, cracks, broken, verdict, room, model,
--   banked, holder (Player), wrapped, checked, leftRoom }
-- `verdict` (Bersih / Palsu / Berpenghuni) is rolled at spawn and stays secret until the
-- appraisal or a magnifier check.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Items = require(ReplicatedStorage.Shared.Items)
local Util = require(ReplicatedStorage.Shared.Util)
local Crew = require(script.Parent.Crew)
local Noise = require(script.Parent.Noise)
local Furniture = require(script.Parent.Furniture)
local Truck = require(script.Parent.Truck)
local HouseBuilder = require(script.Parent.HouseBuilder)

local Loot = {}

local V = Vector3.new
local CF = CFrame.new

Loot.items = {} :: { [string]: any }
Loot.bed = {} :: { any }
Loot.house = nil :: any
Loot.truck = nil :: Model?
Loot.pusaka = nil :: any

local ctx: any = nil
local nextUid = 0
local flying: { [any]: any } = {}

function Loot.init(c: any)
	ctx = c
end

local function classOf(rec: any)
	return Items.CLASSES[rec.class]
end

-- Value the bed shows (before appraisal): base value less cracks.
function Loot.estimate(rec: any): number
	if rec.broken then
		return 0
	end
	return math.floor(rec.base * (1 - Config.FRAGILE_LOSS) ^ rec.cracks + 0.5)
end

local function standOffset(char: Model): number
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hum or not root then
		return 3
	end
	if hum.RigType == Enum.HumanoidRigType.R6 then
		return 3
	end
	return hum.HipHeight + root.Size.Y / 2
end
Loot.standOffset = standOffset

local function setInteract(model: Model, rec: any)
	local def = Items.byId[rec.id]
	model:SetAttribute("Kind", "Item")
	model:SetAttribute("Uid", rec.uid)
	model:SetAttribute("Class", rec.class)
	model:SetAttribute("Label", def.name)
	model:SetAttribute("Cracks", rec.cracks)
	CollectionService:AddTag(model, "Interact")
end

local function freeze(model: Model)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
		end
	end
	local handle = model.PrimaryPart :: BasePart
	handle.CanCollide = true
	handle.CanQuery = true
end

-------------------------------------------------------------------------------------------
-- Spawning
-------------------------------------------------------------------------------------------
local function roll(rng: Random, rec: any, opts: any)
	if rec.class == "Pusaka" then
		rec.verdict = "Berpenghuni"
		return
	end
	local fake = opts.fakeRate or Config.APPRAISE.fake
	local r = rng:NextNumber()
	if r < fake then
		rec.verdict = "Palsu"
	elseif rec.class ~= "Rongsok" and r < fake + Config.APPRAISE.haunted then
		rec.verdict = "Berpenghuni"
	else
		rec.verdict = "Bersih"
	end
end

local function makeRecord(id: string, rng: Random, opts: any): any
	local def = Items.byId[id]
	nextUid += 1
	local base = rng:NextInteger(def.value[1], def.value[2])
	base = math.floor(base * (opts.valueMult or 1) + 0.5)
	if def.class == "Pusaka" then
		base = math.floor(base * (opts.pusakaMult or 1) + 0.5)
	end
	local rec = {
		uid = "I" .. nextUid,
		id = id,
		class = def.class,
		base = base,
		cracks = 0,
		broken = false,
		verdict = "Bersih",
		banked = false,
	}
	roll(rng, rec, opts)
	return rec
end
Loot.makeRecord = makeRecord

local function placeModel(rec: any, cf: CFrame, parent: Instance): Model
	local model = Items.build(rec.id)
	model:PivotTo(cf)
	model.Parent = parent
	if Items.byId[rec.id].electronic then
		model:SetAttribute("Electronic", true)
	end
	setInteract(model, rec)
	rec.model = model
	Loot.items[rec.uid] = rec
	return model
end

-- opts: crew (count), valueMult, pusakaMult, fakeRate, solo, extraRare
function Loot.spawnNight(house: any, rng: Random, opts: any)
	Loot.clear()
	Loot.house = house
	Loot.truck = house.model.Exterior:FindFirstChild("PickUp")
	local folder = house.model.Loot
	local def = house.def
	local counts = table.clone(def.loadout or { Rongsok = 8, Antik = 3, Langka = 1 })
	local crew = opts.crew or 3
	local scale = Config.SCALE[math.clamp(crew, 1, 4)]
	if scale.rareToAntique then
		counts.Antik = (counts.Antik or 0) + (counts.Langka or 0)
		counts.Langka = 0
	end
	if scale.extraRare then
		counts.Langka = (counts.Langka or 0) + scale.extraRare
	end
	local spots = Util.shuffle(house.lootSpots, rng)
	local used = {}
	for _, class in { "Langka", "Antik", "Rongsok" } do
		local pool = Util.shuffle(Items.byClass[class], rng)
		local n = counts[class] or 0
		local k = 0
		for i, spot in spots do
			if k >= n then
				break
			end
			if not used[i] and table.find(spot.classes, class) then
				used[i] = true
				k += 1
				local id = pool[((k - 1) % #pool) + 1].id
				local rec = makeRecord(id, rng, opts)
				rec.room = spot.room or HouseBuilder.roomAt(house, spot.pos)
				local cf = CF(spot.pos) * CFrame.Angles(0, rng:NextNumber(-0.5, 0.5) + (if class == "Langka" then math.pi else 0), 0)
				placeModel(rec, cf, folder)
			end
		end
	end
	-- one Pusaka, always guarded by visible signs
	if #house.pusakaSpots > 0 and opts.pusaka ~= false then
		local spot = house.pusakaSpots[rng:NextInteger(1, #house.pusakaSpots)]
		local pool = Items.byClass.Pusaka
		local id = opts.pusakaId or pool[rng:NextInteger(1, #pool)].id
		local rec = makeRecord(id, rng, opts)
		rec.room = spot.room
		placeModel(rec, spot.cf, folder)
		local signs = Furniture.PusakaSigns(spot.cf, folder)
		signs.Name = "TandaPusaka"
		Loot.pusaka = rec
	end
	Loot.updateBoard()
end

function Loot.clear()
	for _, rec in Loot.items do
		if rec.model then
			rec.model:Destroy()
		end
	end
	Loot.items = {}
	Loot.bed = {}
	Loot.pusaka = nil
	flying = {}
	if Loot.house then
		Loot.house.model.Loot:ClearAllChildren()
	end
	if Loot.truck then
		Loot.truck.Isi:ClearAllChildren()
	end
end

function Loot.byModel(model: Instance?): any
	while model and model ~= workspace do
		local uid = model:GetAttribute("Uid")
		if uid then
			return Loot.items[uid]
		end
		model = model.Parent
	end
	return nil
end

-------------------------------------------------------------------------------------------
-- Carrying
-------------------------------------------------------------------------------------------
local function attach(rec: any, char: Model, offset: CFrame)
	local model = rec.model :: Model
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart
	local handle = model.PrimaryPart :: BasePart
	flying[rec] = nil
	model:PivotTo(root.CFrame * offset)
	Items.weldUp(model)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = false
			p.CanCollide = false
			p.Massless = true
			p.CanQuery = p == handle
		end
	end
	local old = handle:FindFirstChild("CarryWeld")
	if old then
		old:Destroy()
	end
	local weld = Instance.new("WeldConstraint")
	weld.Name = "CarryWeld"
	weld.Part0 = root
	weld.Part1 = handle
	weld.Parent = handle
	model:SetAttribute("Carried", true)
end

local function detach(rec: any)
	local model = rec.model :: Model?
	if not model then
		return
	end
	local handle = model.PrimaryPart :: BasePart
	local weld = handle:FindFirstChild("CarryWeld")
	if weld then
		weld:Destroy()
	end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Massless = p ~= handle
		end
	end
	handle.CanCollide = true
	handle.CanQuery = true
	model:SetAttribute("Carried", false)
end

local function setCap(s: any)
	local char = s.player.Character
	local cap, noRun = nil, false
	if s.carry == "hands" then
		cap, noRun = Config.SPEED.walk * Config.SPEED.hands, true
	elseif s.carry == "heavy" then
		cap = if s.hands and s.hands.trolley then Config.SPEED.trolley else Config.SPEED.heavy
		noRun = true
	end
	s.speedCap = cap
	if char then
		char:SetAttribute("SpeedCap", cap)
		char:SetAttribute("NoRun", noRun)
	end
end
Loot.setCap = setCap

local function addWrathFor(rec: any, s: any)
	local class = classOf(rec)
	local amount = class.wrath
	if rec.wrapped then
		amount = amount / 2
	end
	if not rec.wrathPaid then
		rec.wrathPaid = true
		ctx.Night.addWrath(amount, { floor = true, source = "loot" })
		if class.hunt then
			ctx.Night.pusakaTaken(rec, s)
		end
	end
end

function Loot.pickUp(s: any, model: Instance): boolean
	local rec = Loot.byModel(model)
	if not rec or rec.banked or rec.broken then
		return false
	end
	if ctx.Tutorial and ctx.Tutorial.blocksPickup(rec, s) then
		return false
	end
	local char = s.player.Character
	if not char then
		return false
	end
	local class = classOf(rec)
	if rec.holder then
		return false
	end
	if rec.model:GetAttribute("Carried") then
		return false
	end
	if class.carry == "bag" then
		if #s.bag >= Config.BAG_SLOTS then
			Crew.toast(s.player, "Tas penuh (4 slot). Bawa ke bak dulu.", "warn")
			return false
		end
		table.insert(s.bag, rec)
		rec.holder = s.player
		rec.model:Destroy()
		rec.model = nil
		Crew.cue("bagIn", (char :: Model):GetPivot().Position)
		addWrathFor(rec, s)
		Crew.pushSelf(s)
		return true
	end
	if s.hands then
		Crew.toast(s.player, "Tanganmu sudah penuh.", "warn")
		return false
	end
	local box = Items.byId[rec.id].box
	local stand = standOffset(char)
	if class.carry == "heavy" then
		rec.trolley = Crew.hasTool(s, "Troli") ~= nil
		local offset = CF(0, -stand + 0.35 + box[2] / 2, -(box[3] / 2 + 1.9))
		attach(rec, char, offset)
		s.carry = "heavy"
	else
		local offset = CF(0, -0.4, -(box[3] / 2 + 1.5))
		if box[2] > 1.5 then
			offset = CF(0, -1.0, -(box[3] / 2 + 1.5))
		end
		attach(rec, char, offset)
		s.carry = "hands"
	end
	rec.holder = s.player
	s.hands = rec
	setCap(s)
	Crew.cue("pickup", rec.model.PrimaryPart.Position)
	addWrathFor(rec, s)
	Crew.pushSelf(s)
	if class.carry == "heavy" and not rec.trolley then
		Crew.toast(s.player, "Barang Langka berat: jalanmu lambat. Troli Lipat membuatnya lebih cepat.", "info")
	end
	return true
end

local function releaseHands(s: any): any
	local rec = s.hands
	if not rec then
		return nil
	end
	detach(rec)
	rec.holder = nil
	s.hands = nil
	s.carry = nil
	setCap(s)
	return rec
end

local function launch(rec: any, velocity: Vector3, kind: string, by: Player?)
	local model = rec.model :: Model
	local handle = model.PrimaryPart :: BasePart
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = false
		end
	end
	pcall(function()
		handle:SetNetworkOwner(nil)
	end)
	handle.AssemblyLinearVelocity = velocity
	flying[rec] = { kind = kind, by = by, last = velocity, still = 0, first = true, at = os.clock(), hit = 0 }
end

-- mode: "drop" (falls, noisy, cracks fragile), "place" (set down gently), "throw"
function Loot.release(s: any, mode: string, dir: Vector3?)
	local rec = s.hands
	if not rec then
		return
	end
	local char = s.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	releaseHands(s)
	rec.lastRelease = mode
	local model = rec.model :: Model
	if mode == "place" and root then
		-- set it on the floor in front of the player, quietly
		local front = root.CFrame * CF(0, 0, -2.6)
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { char :: Model, model }
		local hit = workspace:Raycast(front.Position + V(0, 1, 0), V(0, -12, 0), params)
		local y = if hit then hit.Position.Y else root.Position.Y - standOffset(char :: Model)
		local look = root.CFrame.LookVector
		model:PivotTo(CFrame.lookAt(V(front.X, y, front.Z), V(front.X, y, front.Z) + V(look.X, 0, look.Z)))
		freeze(model)
		Noise.emit(model:GetPivot().Position, Config.NOISE.doorSlow, { kind = "place", player = s.player })
	elseif mode == "throw" and root then
		local d = (dir or root.CFrame.LookVector).Unit
		launch(rec, d * Config.THROW_SPEED + V(0, 10, 0), "throw", s.player)
	else
		launch(rec, (root and root.AssemblyLinearVelocity or Vector3.zero) * 0.5, "drop", s.player)
	end
	Crew.pushSelf(s)
end

-- Caught: everything carried falls where the player was taken (5.4).
function Loot.dropAll(s: any, pos: Vector3)
	local rec = releaseHands(s)
	if rec and rec.model then
		launch(rec, V(0, 4, 0), "drop", nil)
	end
	for i, bagged in s.bag do
		bagged.holder = nil
		local cf = CF(pos + V(math.cos(i * 1.7) * 1.5, 1.5, math.sin(i * 1.7) * 1.5))
		placeModel(bagged, cf, Loot.house.model.Loot)
		freeze(bagged.model)
		bagged.model:PivotTo(CF(pos + V(math.cos(i * 1.7) * 1.5, 0, math.sin(i * 1.7) * 1.5)))
	end
	s.bag = {}
	Crew.pushSelf(s)
end

-------------------------------------------------------------------------------------------
-- The bed
-------------------------------------------------------------------------------------------
function Loot.bedValue(): number
	local sum = 0
	for _, rec in Loot.bed do
		sum += Loot.estimate(rec)
	end
	return sum
end

function Loot.updateBoard()
	local truck = Loot.truck
	if not truck then
		return
	end
	local board = truck:FindFirstChild("Papan")
	local label = board and board:FindFirstChild("Kapur") and board.Kapur:FindFirstChild("Nilai")
	if label then
		label.Text = string.format("BAK  %d barang\n%s", #Loot.bed, Util.money(Loot.bedValue()))
	end
end

local function bankRecord(rec: any)
	if rec.banked then
		return
	end
	rec.banked = true
	rec.holder = nil
	table.insert(Loot.bed, rec)
	local truck = Loot.truck
	if truck then
		local cf = Truck.slot(truck, #Loot.bed)
		if not rec.model then
			rec.model = Items.build(rec.id)
		end
		local model = rec.model :: Model
		flying[rec] = nil
		model:PivotTo(cf * CFrame.Angles(0, math.rad((#Loot.bed * 37) % 360), 0))
		freeze(model)
		model:SetAttribute("Kind", nil)
		model:SetAttribute("Banked", true)
		CollectionService:RemoveTag(model, "Interact")
		model.Parent = truck.Isi
		-- big items would hide the rest: shrink the look, keep the record
		local def = Items.byId[rec.id]
		if def.box[2] > 3 or def.box[1] > 3.5 then
			model:ScaleTo(0.55)
		end
	end
	Loot.updateBoard()
end

-- Everything the player carries goes into the bed.
function Loot.bank(s: any): number
	local n = 0
	local char = s.player.Character
	local pos = char and char:GetPivot().Position or Vector3.zero
	if s.hands then
		local rec = releaseHands(s)
		if rec then
			bankRecord(rec)
			n += 1
		end
	end
	local keep = {}
	for _, rec in s.bag do
		if rec.id == "KunciRumah" then
			-- keys stay in the bag for the doors
			table.insert(keep, rec)
		else
			bankRecord(rec)
			n += 1
		end
	end
	s.bag = keep
	if n > 0 then
		Crew.cue("bank", pos)
		Noise.emit(pos, 4, { kind = "bank", player = s.player, ring = false })
		Crew.toast(s.player, n .. " barang masuk bak. Aman.", "good")
		ctx.Night.onBanked(s, n)
	end
	Crew.pushSelf(s)
	return n
end

-------------------------------------------------------------------------------------------
-- Impacts and resting
-------------------------------------------------------------------------------------------
local function crack(rec: any, speed: number)
	local class = classOf(rec)
	if not class.fragile or speed <= Config.FRAGILE_SPEED or rec.broken then
		return
	end
	rec.cracks += 1
	local breakAt = ctx.Run and ctx.Run.fragileBreak and ctx.Run.fragileBreak() or Config.FRAGILE_BREAK
	local pos = rec.model and rec.model:GetPivot().Position or Vector3.zero
	if rec.cracks >= breakAt then
		rec.broken = true
		Crew.cue("breakAll", pos)
		if rec.model then
			local model = rec.model :: Model
			CollectionService:RemoveTag(model, "Interact")
			for _, p in model:GetDescendants() do
				if p:IsA("BasePart") and p.Name ~= "Handle" then
					p.Size *= 0.5
				end
			end
			task.delay(4, function()
				if model.Parent then
					model:Destroy()
				end
			end)
		end
		Loot.items[rec.uid] = nil
	else
		Crew.cue("shatter", pos)
		if rec.model then
			rec.model:SetAttribute("Cracks", rec.cracks)
		end
	end
end

local function inBed(pos: Vector3): boolean
	local truck = Loot.truck
	local zone = truck and truck:FindFirstChild("BedZone") :: BasePart?
	if not zone then
		return false
	end
	local rel = zone.CFrame:PointToObjectSpace(pos)
	local half = zone.Size / 2
	return math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z
end

local function stepFlying(dt: number)
	for rec, f in flying do
		local model = rec.model :: Model?
		if not model or not model.Parent or not model.PrimaryPart then
			flying[rec] = nil
			continue
		end
		local handle = model.PrimaryPart :: BasePart
		local v = handle.AssemblyLinearVelocity
		local dv = (f.last - v).Magnitude
		if dv > 8 and f.last.Magnitude > 5 and os.clock() - f.hit > 0.25 then
			f.hit = os.clock()
			local speed = f.last.Magnitude
			local pos = handle.Position
			if f.first then
				f.first = false
				local radius = if f.kind == "throw" then Config.NOISE.throw else Config.NOISE.drop
				Noise.emit(pos, radius, { kind = f.kind, player = f.by })
				ctx.Night.addWrath(Config.WRATH.drop, { source = f.kind })
				Crew.cue("thud", pos)
				if rec.class == "Antik" or rec.class == "Pusaka" then
					ctx.Night.addWrath(Config.WRATH.fragileHit - Config.WRATH.drop, { source = "fragile" })
				end
			else
				Noise.emit(pos, 10, { kind = "bounce", player = f.by, ring = false })
			end
			crack(rec, speed)
		end
		f.last = v
		if v.Magnitude < 0.6 then
			f.still += dt
		else
			f.still = 0
		end
		if f.still > 0.6 or os.clock() - f.at > 8 or handle.Position.Y < -50 then
			flying[rec] = nil
			if handle.Position.Y < -50 then
				model:PivotTo(CF(Loot.house.points.Arrive.Position + V(0, 2, 0)))
			end
			if not rec.broken then
				freeze(model)
				if inBed(handle.Position) then
					bankRecord(rec)
					Crew.cue("bank", handle.Position)
					ctx.Night.onBanked(nil, 1)
				end
			end
		end
	end
end

-- Haunted items leaving their room (+2 once), the trolley's rattle.
local tick = 0
local function stepCarry(dt: number)
	tick += dt
	if tick < 0.5 then
		return
	end
	tick = 0
	for _, s in Crew.list() do
		local rec = s.hands
		local char = s.player.Character
		if rec and char then
			local pos = char:GetPivot().Position
			if rec.verdict == "Berpenghuni" and not rec.leftRoom and Loot.house then
				local room = HouseBuilder.roomAt(Loot.house, pos)
				if room and rec.room and room ~= rec.room then
					rec.leftRoom = true
					ctx.Night.addWrath(Config.WRATH.hauntedLeave, { source = "haunted" })
				end
			end
			if s.carry == "heavy" and rec.trolley then
				local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
				local moving = root and V(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude > 1.5
				if moving then
					Noise.emit(pos, Config.NOISE.trolley, { kind = "trolley", player = s.player, ring = false })
					if math.random() < 0.5 then
						Crew.cue("creak", pos)
					end
				end
			end
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	if next(flying) then
		stepFlying(dt)
	end
	stepCarry(dt)
end)

-- Every item still lying in the house (for the end-of-night summary and tests).
function Loot.remaining(): { any }
	local out = {}
	for _, rec in Loot.items do
		if not rec.banked and not rec.broken then
			table.insert(out, rec)
		end
	end
	return out
end

-- Si Usil: takes one item out of a bag.
function Loot.steal(s: any): any
	if #s.bag == 0 then
		return nil
	end
	local rec = table.remove(s.bag, math.random(1, #s.bag))
	rec.holder = nil
	Crew.pushSelf(s)
	return rec
end

function Loot.placeRecord(rec: any, cf: CFrame)
	placeModel(rec, cf, Loot.house.model.Loot)
	freeze(rec.model)
end

return Loot
