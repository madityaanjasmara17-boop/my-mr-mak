-- HouseDirector (GDD 5.3–5.5, 13): one night in one house.
-- The game clock runs 23:00–03:00 (150 s per hour). House Wrath (0–100) rises with loot,
-- noise and time and never drops below the floor set by the loot already lifted; its five
-- phases change the house and the Penunggu. From 75 the house hunts every 60–90 s; at 100
-- (or 03:00) it closes: all exits but one lock and there are 60 s to get out.
-- The night ends when the living crew sit in the cab and someone holds the ignition, or
-- when nobody is left.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)
local GhostData = require(ReplicatedStorage.Shared.Ghosts)
local Campaign = require(ReplicatedStorage.Shared.Campaign)
local Crew = require(script.Parent.Crew)
local Noise = require(script.Parent.Noise)
local Doors = require(script.Parent.Doors)
local Loot = require(script.Parent.Loot)
local Hiding = require(script.Parent.Hiding)
local Haunt = require(script.Parent.Haunt)
local HouseBuilder = require(script.Parent.HouseBuilder)

local Night = {}

local V = Vector3.new
local CF = CFrame.new

Night.active = false
Night.house = nil :: any
Night.wrath = 0
Night.floor = 0
Night.phase = 1
Night.clock = Config.CLOCK_START
Night.elapsed = 0
Night.hunting = false
Night.huntWarn = false
Night.closing = false
Night.fuseOn = false
Night.opts = {} :: any

local ctx: any = nil
local rng = Random.new()
local huntNext = math.huge
local huntEnd = 0
local closeEnd = 0
local openExit: any = nil
local lastHour = 0
local decayTimer = 0
local moveTimer = 0
local pushTimer = 0
local slamNext = 0
local finishing = false
local hornAt = 0
local electronics: { [Instance]: number } = {}

function Night.init(c: any)
	ctx = c
end

-------------------------------------------------------------------------------------------
-- Wrath
-------------------------------------------------------------------------------------------
function Night.addWrath(amount: number, o: any?)
	if not Night.active or finishing then
		return
	end
	local opts = o or {}
	local mult = Night.opts.wrathMult or 1
	if opts.source == "noise" or opts.source == "run" then
		mult *= Night.opts.noiseWrath or 1
	end
	local add = amount * mult
	if Night.opts.tutorial then
		-- Malam Nol never reaches the hunts
		add = math.min(add, math.max(0, 45 - Night.wrath))
	end
	if opts.floor then
		Night.floor = math.min(100, Night.floor + add)
	end
	Night.wrath = math.clamp(Night.wrath + add, Night.floor, 100)
end

local function phaseIndex(): number
	if Night.closing then
		return 5
	end
	return Util.phaseOf(Night.wrath, Config.PHASES)
end

-------------------------------------------------------------------------------------------
-- House dressing per phase
-------------------------------------------------------------------------------------------
local function setLamps(on: boolean)
	for _, bulb in Night.house.lamps do
		local light = bulb:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = on
		end
		bulb.Material = if on then Enum.Material.Neon else Enum.Material.Glass
	end
	local fuse = Night.house.fuse
	if fuse then
		local lever = fuse:FindFirstChild("Tuas") :: BasePart?
		if lever then
			lever.Color = if on then Color3.fromRGB(60, 200, 80) else Color3.fromRGB(200, 40, 40)
		end
		fuse:SetAttribute("Label", if on then "Matikan sekering" else "Nyalakan sekering")
	end
end

-- Malam Pelunasan: every lamp on, or one room's lamps on/off.
function Night.setAllLamps(on: boolean)
	setLamps(on)
	Night.fuseOn = on
end

function Night.setRoomLamps(roomId: string, on: boolean)
	for _, bulb in Night.house.lamps do
		local holder = bulb.Parent
		if holder and holder:GetAttribute("Room") == roomId then
			local light = bulb:FindFirstChildOfClass("PointLight")
			if light then
				light.Enabled = on
			end
			bulb.Material = if on then Enum.Material.Neon else Enum.Material.Glass
		end
	end
end

local function turnPhotos(back: boolean)
	for _, photo in Night.house.photos do
		local home: CFrame? = photo:GetAttribute("Home")
		if home then
			local cf = if back then home * CFrame.Angles(0, math.pi, 0) * CF(0, 0, 0.14) else home
			photo:PivotTo(cf)
		end
	end
end

local function onPhase(new: number, old: number)
	Night.phase = new
	Crew.pushAll("Fx", { kind = "phase", phase = new, from = old })
	if new >= 3 and old < 3 then
		turnPhotos(true)
		for _, p in Night.house.photos do
			Crew.cue("photoTurn", p:GetPivot().Position)
			break
		end
	elseif new < 3 and old >= 3 then
		turnPhotos(false)
	end
	if new == 2 and old < 2 then
		slamNext = os.clock() + rng:NextNumber(10, 25)
	end
	if new >= 4 and old < 4 and not Night.closing then
		huntNext = os.clock() + rng:NextNumber(8, 18)
	end
	Haunt.onPhase(new)
end

-------------------------------------------------------------------------------------------
-- Hunts (Perburuan) and closing (Rumah Menutup)
-------------------------------------------------------------------------------------------
function Night.startHunt(immediate: boolean?)
	if Night.hunting or Night.huntWarn or not Night.active then
		return
	end
	Night.huntWarn = true
	Crew.pushAll("Fx", { kind = "huntWarn" })
	Crew.cue("gong", nil, { global = true })
	task.delay(if immediate then 2 else Config.HUNT_WARNING, function()
		if not Night.active then
			return
		end
		Night.huntWarn = false
		Night.hunting = true
		huntEnd = os.clock() + Config.HUNT_LENGTH
		Haunt.setHunting(true)
		Crew.pushAll("Fx", { kind = "hunt" })
	end)
end

local function endHunt()
	Night.hunting = false
	Haunt.setHunting(false)
	Crew.pushAll("Fx", { kind = "huntEnd" })
	local every = Config.HUNT_EVERY
	local scale = if Night.opts.kliwon then 0.5 else 1
	huntNext = os.clock() + rng:NextNumber(every[1], every[2]) * scale
end

local function insideHouse(pos: Vector3): boolean
	return HouseBuilder.roomAt(Night.house, pos) ~= nil
end
Night.insideHouse = insideHouse

local function startClosing()
	if Night.closing then
		return
	end
	Night.closing = true
	Night.wrath = 100
	local exits = Night.house.exits
	openExit = exits[rng:NextInteger(1, #exits)]
	for _, d in exits do
		if d ~= openExit then
			Doors.set(d.model, false, "slam")
			d.model:SetAttribute("Locked", true)
			d.model:SetAttribute("ExitClosed", true)
			Crew.cue("doorSlam", d.panel.Position)
		else
			d.model:SetAttribute("Locked", false)
			Doors.set(d.model, true, "slow")
		end
	end
	local seconds = Config.CLOSE_SECONDS
	if ctx.Run and ctx.Run.closeSeconds then
		seconds = ctx.Run.closeSeconds()
	end
	closeEnd = os.clock() + seconds
	-- the dawn call from the one open door
	local azan = Instance.new("Part")
	azan.Name = "Azan"
	azan.Anchored = true
	azan.CanCollide = false
	azan.CanQuery = false
	azan.Transparency = 1
	azan.Size = V(1, 1, 1)
	azan.CFrame = openExit.panel.CFrame
	azan.Parent = Night.house.model.Ghosts
	CollectionService:AddTag(azan, "AzanSource")
	Crew.cue("azan", azan, { loop = true })
	Crew.pushAll("Fx", { kind = "closing", seconds = seconds, exit = openExit.panel.Position })
	if Night.hunting then
		huntEnd = os.clock() + seconds + 5
	else
		Night.hunting = true
		Haunt.setHunting(true)
		huntEnd = os.clock() + seconds + 5
	end
	for _, s in Crew.list() do
		if s.status == "alive" or s.status == "hidden" then
			Crew.push(s.player, "Radio", { from = "Mandor Udin", text = "Rumah menutup! Keluar lewat pintu yang masih terbuka — ikuti suara azan!" })
		end
	end
end

-------------------------------------------------------------------------------------------
-- Capture and the ghosts of the crew
-------------------------------------------------------------------------------------------
local function setArwahLook(s: any, on: boolean)
	local char = s.player.Character
	if not char then
		return
	end
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			if on then
				if p:GetAttribute("BaseT") == nil then
					p:SetAttribute("BaseT", p.Transparency)
				end
				p.Transparency = math.max(p.Transparency, 0.65)
				p.CollisionGroup = "Arwah"
			else
				p.Transparency = p:GetAttribute("BaseT") or 0
				p.CollisionGroup = "Player"
			end
		elseif p:IsA("Decal") then
			p.Transparency = if on then 0.6 else 0
		end
	end
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.CollisionGroup = if on then "Arwah" else "Player"
	end
	local hl = char:FindFirstChild("ArwahGlow")
	if on and not hl then
		local h = Instance.new("Highlight")
		h.Name = "ArwahGlow"
		h.FillColor = Color3.fromRGB(150, 190, 255)
		h.FillTransparency = 0.7
		h.OutlineTransparency = 0.6
		h.Parent = char
	elseif not on and hl then
		hl:Destroy()
	end
	char:SetAttribute("Arwah", on)
end
Night.setArwahLook = setArwahLook

local function checkAllLost()
	if not Night.active or finishing then
		return
	end
	if #Crew.living() == 0 then
		Night.finish("lost")
	end
end

function Night.toArwah(s: any)
	if s.status == "arwah" then
		return
	end
	s.status = "arwah"
	s.lostNight = true
	local char = s.player.Character
	setArwahLook(s, true)
	-- the Arwah rises where it was caught
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.Anchored = false
	end
	Crew.push(s.player, "Fx", { kind = "arwah" })
	Crew.toast(nil, s.player.DisplayName .. " menjadi Arwah.", "bad")
	Crew.pushSelf(s)
	checkAllLost()
end

-- Returns false when a charm saved the player.
function Night.capture(s: any, ghost: any, cause: string): boolean
	if not Night.active or finishing then
		return false
	end
	if s.status ~= "alive" and s.status ~= "hidden" then
		return false
	end
	local char = s.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not char or not root then
		return false
	end
	if Night.opts.tutorial then
		local def = GhostData.byId[ghost.id]
		local text = (def and def.causes[cause]) or "kamu tertangkap"
		Crew.push(s.player, "Fx", { kind = "charm" })
		Crew.push(s.player, "Radio", { from = "Mandor Udin", text = "Di malam sungguhan kamu sudah tertangkap: " .. text .. " Ingat itu." })
		if s.hide then
			Hiding.leave(s, true)
		end
		return false
	end
	if Crew.hasTool(s, "Jimat") and not s.charmUsed then
		Crew.useTool(s, "Jimat")
		s.charmUsed = true
		Crew.cue("charm", root.Position)
		Crew.push(s.player, "Fx", { kind = "charm" })
		if s.hide then
			Hiding.leave(s, true)
		end
		local away = root.Position - ghost.root.Position
		away = V(away.X, 0, away.Z)
		if away.Magnitude > 0.1 then
			char:PivotTo(char:GetPivot() + away.Unit * 5)
		end
		Crew.pushSelf(s)
		return false
	end
	local def = GhostData.byId[ghost.id]
	local text = (def and def.causes[cause]) or (def and def.causes.noise) or "Kamu tertangkap."
	s.cause = text
	ctx.Run.recordDeath(s, ghost.id, cause)
	if s.hide then
		Hiding.leave(s, true)
	end
	Loot.dropAll(s, root.Position)
	Night.addWrath(Config.WRATH.captured, { source = "capture" })
	s.status = "caught"
	root.Anchored = true
	Crew.push(s.player, "Caught", { ghost = ghost.id, cause = text })
	Crew.pushSelf(s)
	local solo = Crew.count() == 1
	task.delay(1.8, function()
		if not Night.active or s.status ~= "caught" then
			return
		end
		root.Anchored = false
		if solo then
			Night.finish("lost")
		else
			Night.toArwah(s)
		end
	end)
	return true
end

-------------------------------------------------------------------------------------------
-- Fuse box, electronics, horn
-------------------------------------------------------------------------------------------
function Night.toggleFuse(s: any)
	if Night.opts.padam then
		Crew.toast(s.player, "Sekeringnya rusak. Listrik padam malam ini.", "warn")
		Crew.cue("doorLocked", Night.house.fuse:GetPivot().Position)
		return
	end
	Night.fuseOn = not Night.fuseOn
	setLamps(Night.fuseOn)
	local pos = Night.house.fuse:GetPivot().Position
	Crew.cue("fuse", pos)
	if Night.fuseOn then
		Night.addWrath(Config.WRATH.fuse, { source = "fuse" })
		Noise.emit(pos, 12, { kind = "fuse", player = s.player })
		for _, rec in Loot.items do
			if rec.model and rec.model:GetAttribute("Electronic") and not rec.banked and not rec.holder then
				rec.model:SetAttribute("On", true)
				electronics[rec.model] = os.clock() + 2
			end
		end
	else
		for model in electronics do
			model:SetAttribute("On", false)
		end
		electronics = {}
	end
	Crew.pushAll("Fx", { kind = "fuse", on = Night.fuseOn })
end

function Night.switchOff(model: Model)
	model:SetAttribute("On", false)
	electronics[model] = nil
	Crew.cue("flashOn", model:GetPivot().Position)
end

function Night.horn(s: any)
	if os.clock() - hornAt < 3 then
		return
	end
	hornAt = os.clock()
	local truck = Loot.truck
	local pos = truck and truck:GetPivot().Position or V()
	Crew.cue("horn", pos)
	Night.addWrath(Config.WRATH.horn, { source = "horn" })
	for _, d in Night.house.exits do
		if d.main then
			for _, name in { "SideNeg", "SidePos" } do
				local a = d.panel:FindFirstChild(name) :: Attachment?
				if a and insideHouse(a.WorldPosition + V(0, 1, 0)) then
					Haunt.horn(a.WorldPosition)
				end
			end
		end
	end
	local _ = s
end

-------------------------------------------------------------------------------------------
-- Pusaka
-------------------------------------------------------------------------------------------
function Night.pusakaTaken(rec: any, s: any)
	if ctx.Analytics then
		ctx.Analytics.pusaka()
	end
	Crew.toast(nil, "Pusaka diangkat — Rumah murka!", "bad")
	Haunt.pusaka(rec, s)
	Night.startHunt(true)
end

function Night.onBanked(s: any?, n: number)
	ctx.Run.onBanked(s, n)
end

-------------------------------------------------------------------------------------------
-- The cab and the ignition
-------------------------------------------------------------------------------------------
function Night.seat(s: any): boolean
	local truck = Loot.truck
	local char = s.player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not truck or not hum or s.status ~= "alive" then
		return false
	end
	if s.hands then
		Crew.toast(s.player, "Masukkan barangmu ke bak dulu.", "warn")
		return false
	end
	for i = 1, 4 do
		local seat = truck:FindFirstChild("Seat" .. i) :: Seat?
		if seat and not seat.Occupant then
			seat.Disabled = false
			seat:Sit(hum)
			s.status = "cab"
			s.seat = seat
			Crew.cue("carDoor", seat.Position)
			Crew.pushSelf(s)
			Crew.push(s.player, "Fx", { kind = "cab", on = true })
			return true
		end
	end
	Crew.toast(s.player, "Kabin penuh.", "warn")
	return false
end

function Night.unseat(s: any)
	local seat = s.seat :: Seat?
	local char = s.player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Sit = false
	end
	if seat then
		local weld = seat:FindFirstChild("SeatWeld")
		if weld then
			weld:Destroy()
		end
		seat.Disabled = true
		if char then
			char:PivotTo(seat.CFrame * CF(if seat.Position.X > Loot.truck:GetPivot().Position.X then 4.5 else -4.5, 2.5, 0))
		end
	end
	s.seat = nil
	if s.status == "cab" then
		s.status = "alive"
	end
	Crew.pushSelf(s)
	Crew.push(s.player, "Fx", { kind = "cab", on = false })
end

function Night.ignition(s: any)
	if s.status ~= "cab" or finishing then
		return
	end
	local missing = {}
	for _, other in Crew.list() do
		if other.status == "alive" or other.status == "hidden" then
			table.insert(missing, other.player.DisplayName)
		end
	end
	if #missing > 0 then
		Crew.toast(s.player, "Tunggu: " .. table.concat(missing, ", ") .. " belum di kabin.", "warn")
		return
	end
	Night.finish("home")
end

-------------------------------------------------------------------------------------------
-- Start and finish
-------------------------------------------------------------------------------------------
-- opts: house, seed, ghosts { ids }, startWrath, valueMult, pusakaMult, fakeRate, wrathMult,
--       noiseWrath, kliwon, padam, rain, fog, lockExtra, tutorial
function Night.start(opts: any)
	local house = ctx.Houses[opts.house]
	assert(house, "unknown house " .. tostring(opts.house))
	Night.house = house
	Night.opts = opts
	rng = Random.new(opts.seed or os.time())
	finishing = false
	Night.wrath = opts.startWrath or 0
	Night.floor = 0
	Night.phase = 1
	Night.clock = Config.CLOCK_START
	Night.elapsed = 0
	Night.hunting = false
	Night.huntWarn = false
	Night.closing = false
	Night.fuseOn = false
	huntNext = math.huge
	closeEnd = 0
	openExit = nil
	lastHour = 0
	decayTimer = 0
	electronics = {}
	slamNext = math.huge
	local def = house.def
	Doors.reset(house, rng, rng:NextInteger(def.locked[1], def.locked[2]) + (opts.lockExtra or 0))
	Hiding.reset(house, rng, def.hidesActive)
	if ctx.Mirrors then
		ctx.Mirrors.reset(house)
	end
	if ctx.Disturb then
		ctx.Disturb.reset(opts)
	end
	if ctx.Plafon then
		ctx.Plafon.reset(house)
	end
	setLamps(false)
	turnPhotos(false)
	for _, c in house.model.Ghosts:GetChildren() do
		c:Destroy()
	end
	Noise.setHouse(house)
	Noise.global = if opts.rain then Config.RAIN_MUFFLE else 1
	local crewList = {}
	for _, s in Crew.list() do
		if opts.exclude and opts.exclude[s.player.UserId] then
			s.status = "away"
			Crew.push(s.player, "Mode", { mode = "Waiting" })
		else
			table.insert(crewList, s)
		end
	end
	Loot.spawnNight(house, rng, {
		crew = #crewList,
		valueMult = opts.valueMult,
		pusakaMult = opts.pusakaMult,
		fakeRate = opts.fakeRate,
		pusaka = opts.pusaka,
		pusakaId = opts.pusakaId or def.pusakaFixed,
	})
	-- Kunci Hilang: keys lie somewhere in the house
	if (opts.lockExtra or 0) > 0 then
		local spots = {}
		for _, spot in house.lootSpots do
			if table.find(spot.classes, "Rongsok") then
				table.insert(spots, spot)
			end
		end
		for _ = 1, math.min(2, #spots) do
			local spot = table.remove(spots, rng:NextInteger(1, #spots))
			local rec = Loot.makeRecord("KunciRumah", rng, {})
			rec.room = spot.room
			Loot.placeRecord(rec, CF(spot.pos))
		end
	end
	-- the crew arrives beside the pick-up
	local arrive = house.points.Arrive
	for i, s in crewList do
		Crew.resetNight(s)
		s.status = "alive"
		s.seat = nil
		setArwahLook(s, false)
		local char = s.player.Character
		if char then
			local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				root.Anchored = false
			end
			char:PivotTo(arrive * CF((i - 2.5) * 2.4, 3, 0))
			char:SetAttribute("Hidden", false)
		end
		Loot.setCap(s)
		Crew.pushSelf(s)
	end
	Night.active = true
	if ctx.Analytics then
		ctx.Analytics.nightStart()
	end
	if ctx.Cosmetics then
		ctx.Cosmetics.paintTruck(Loot.truck)
		for _, s in crewList do
			ctx.Cosmetics.dress(s)
		end
	end
	Haunt.spawn(house, opts.ghosts or {}, ctx)
	for _, s in crewList do
		Crew.push(s.player, "Mode", { mode = "Night", house = house.id, name = def.name or Campaign.HOUSES[house.id].name, tutorial = opts.tutorial })
	end
	Night.pushState()
end

function Night.finish(reason: string)
	if finishing or not Night.active then
		return
	end
	finishing = true
	local lost = {}
	local home = {}
	for _, s in Crew.list() do
		if s.status == "away" then
			continue
		end
		if s.status == "cab" then
			table.insert(home, s)
		else
			if s.status ~= "arwah" then
				s.lostNight = true
			end
			table.insert(lost, s)
		end
	end
	if reason == "home" then
		Crew.cue("engineStart", Loot.truck and Loot.truck:GetPivot().Position)
	end
	Crew.pushAll("Fx", { kind = "fadeOut", text = if reason == "home" then "Pulang ke gudang..." else "Seluruh kru hilang..." })
	local result = {
		house = Night.house.id,
		reason = reason,
		bed = table.clone(Loot.bed),
		lost = lost,
		home = home,
		allLost = reason == "lost" or #home == 0,
		wrath = Night.wrath,
		ghosts = table.clone(Night.opts.ghosts or {}),
		pusaka = Loot.pusaka,
	}
	task.delay(2.2, function()
		Night.active = false
		Haunt.clear()
		for _, s in Crew.list() do
			if s.seat then
				local hum = s.player.Character and s.player.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					hum.Sit = false
				end
				local weld = s.seat:FindFirstChild("SeatWeld")
				if weld then
					weld:Destroy()
				end
				s.seat.Disabled = true
				s.seat = nil
			end
			if s.hide then
				Hiding.leave(s, true)
			end
			setArwahLook(s, false)
			local root = s.player.Character and s.player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				root.Anchored = false
			end
		end
		for _, c in Night.house.model.Ghosts:GetChildren() do
			c:Destroy()
		end
		setLamps(false)
		Crew.cue("stop", nil, { all = true })
		ctx.Run.afterNight(result)
	end)
end

-------------------------------------------------------------------------------------------
-- The loop
-------------------------------------------------------------------------------------------
local function movementNoise(dt: number)
	for _, s in Crew.list() do
		if s.status ~= "alive" then
			continue
		end
		local char = s.player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			continue
		end
		local v = root.AssemblyLinearVelocity
		local speed = V(v.X, 0, v.Z).Magnitude
		local radius = 0
		if speed > 15.5 then
			radius = Config.NOISE.run
			Night.addWrath(Config.WRATH.run * dt, { source = "run" })
		elseif speed > 8.5 then
			radius = Config.NOISE.walk
		elseif speed > 1 then
			radius = Config.NOISE.crouch
		end
		if radius > 0 and Night.house.def.creakyStairs then
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			params.FilterDescendantsInstances = { Night.house.model.Shell }
			local hit = workspace:Raycast(root.Position, V(0, -6, 0), params)
			if hit and CollectionService:HasTag(hit.Instance, "Stairs") then
				radius *= 1.5
				if math.random() < 0.4 then
					Crew.cue("creak", root.Position)
				end
			end
		end
		if radius > 0 and insideHouse(root.Position) then
			Noise.emit(root.Position, radius, { kind = if radius >= Config.NOISE.run then "run" else "step", player = s.player, ring = false })
		end
		-- standing still (Si Usil, Anak di Plafon)
		if speed > 1 or not s.lastPos then
			s.stillSince = os.clock()
		end
		s.lastPos = root.Position
	end
end

local function cracksOf(): number
	return math.clamp(Night.phase - 1, 0, 4)
end

function Night.pushState()
	local crew = {}
	for _, s in Crew.list() do
		table.insert(crew, {
			name = s.player.DisplayName,
			slot = s.slot,
			status = s.status,
		})
	end
	Crew.pushAll("Night", {
		house = Night.house.id,
		clock = Night.clock,
		phase = Night.phase,
		cracks = cracksOf(),
		hunt = Night.hunting,
		huntWarn = Night.huntWarn,
		closing = if Night.closing then math.max(0, closeEnd - os.clock()) else nil,
		exit = if openExit then openExit.panel.Position else nil,
		bed = Loot.bedValue(),
		bedCount = #Loot.bed,
		crew = crew,
		fuse = Night.fuseOn,
		rain = Night.opts.rain,
		fog = Night.opts.fog,
	})
end

local function step(dt: number)
	Night.elapsed += dt
	Night.clock = Config.CLOCK_START + Night.elapsed / Config.SECONDS_PER_HOUR
	local hour = math.floor(Night.elapsed / Config.SECONDS_PER_HOUR)
	if hour > lastHour then
		lastHour = hour
		if hour < Config.CLOCK_HOURS then
			Night.addWrath(Config.WRATH.hour, { source = "hour" })
			for _, c in Night.house.clocks do
				Crew.cue("gong", c:GetPivot().Position, { soft = true })
				break
			end
		end
	end
	if Night.elapsed >= Config.CLOCK_HOURS * Config.SECONDS_PER_HOUR and not Night.closing then
		startClosing()
	end
	if Night.wrath >= 100 and not Night.closing then
		startClosing()
	end
	-- decay while quiet
	decayTimer += dt
	if decayTimer >= Config.WRATH_DECAY_EVERY then
		decayTimer = 0
		if os.clock() - Noise.lastLoud >= Config.WRATH_DECAY_EVERY and not Night.closing then
			Night.wrath = math.max(Night.floor, Night.wrath - 1)
		end
	end
	moveTimer += dt
	if moveTimer >= 0.25 then
		movementNoise(moveTimer)
		moveTimer = 0
	end
	local p = phaseIndex()
	if p ~= Night.phase then
		onPhase(p, Night.phase)
	end
	-- hunts
	if Night.hunting and os.clock() > huntEnd and not Night.closing then
		endHunt()
	elseif not Night.hunting and not Night.huntWarn and Night.phase >= 4 and os.clock() > huntNext then
		Night.startHunt(false)
		huntNext = math.huge
	end
	-- closing
	if Night.closing and os.clock() > closeEnd then
		for _, s in Crew.list() do
			local char = s.player.Character
			if (s.status == "alive" or s.status == "hidden") and char and insideHouse(char:GetPivot().Position) then
				s.cause = (GhostData.byId[(Night.opts.ghosts or {})[1] or "BuKos"] or GhostData.list[1]).causes.close
				if s.hide then
					Hiding.leave(s, true)
				end
				Crew.push(s.player, "Caught", { ghost = (Night.opts.ghosts or {})[1], cause = s.cause })
				Night.toArwah(s)
			end
		end
		closeEnd = math.huge
	end
	for _, s in Crew.list() do
		-- flashlight battery
		if s.light then
			s.battery -= dt
			if s.battery <= 0 then
				s.battery = 0
				s.light = false
				Crew.toast(s.player, "Baterai senter habis.", "bad")
				Crew.pushSelf(s)
			end
		end
	end
	-- Pintu Hidup: doors slam by themselves from Gelisah on
	if Night.phase >= 2 and os.clock() > slamNext then
		slamNext = os.clock() + rng:NextNumber(30, 60)
		local list = {}
		for _, d in Night.house.doors do
			if not d.exit and not d.cage and not d.model:GetAttribute("Locked") and not d.model:GetAttribute("Broken") then
				table.insert(list, d)
			end
		end
		if #list > 0 then
			local d = list[rng:NextInteger(1, #list)]
			Doors.set(d.model, not Doors.isOpen(d.model), "slam")
			Crew.cue("doorSlam", d.panel.Position)
			Noise.emit(d.panel.Position, Config.NOISE.doorSlam, { kind = "slam" })
		end
	end
	-- haunted electronics hiss and draw attention
	for model, t in electronics do
		if not model.Parent or not model:GetAttribute("On") then
			electronics[model] = nil
		elseif os.clock() > t then
			electronics[model] = os.clock() + 6
			Crew.cue("tvStatic", model:GetPivot().Position)
			Noise.emit(model:GetPivot().Position, 12, { kind = "static" })
		end
	end
	Hiding.update(dt)
	if ctx.Disturb then
		ctx.Disturb.update(dt)
	end
	pushTimer += dt
	if pushTimer >= 0.5 then
		pushTimer = 0
		Night.pushState()
		for _, s in Crew.list() do
			if s.light then
				Crew.push(s.player, "Battery", { battery = s.battery, max = s.batteryMax })
			end
		end
	end
	checkAllLost()
end

RunService.Heartbeat:Connect(function(dt)
	if Night.active and not finishing then
		local ok, err = pcall(step, dt)
		if not ok then
			warn("[RumahSitaan] night step:", err)
		end
	end
end)

-- Studio tests: jump the clock or Wrath.
function Night.debugSet(field: string, value: number)
	if field == "wrath" then
		Night.wrath = value
		Night.floor = math.min(Night.floor, value)
	elseif field == "clock" then
		Night.elapsed = (value - Config.CLOCK_START) * Config.SECONDS_PER_HOUR
		lastHour = math.floor(Night.elapsed / Config.SECONDS_PER_HOUR)
	end
end

return Night
