-- One store plot: its runtime model, shelves, towers, cash, rating and phase.
-- Every plot is independent; the server owns four of them.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local Catalogs = require(shared:WaitForChild("Catalogs"))
local Rig = require(shared:WaitForChild("Rig"))
local MartData = Catalogs.Data

local Plot = {}
Plot.__index = Plot

local PLOT_WIDTH = MartData.Game.plotWidth
local START_CASH = 300
local START_RATING = 100

local function part(props)
	local p = Instance.new("Part")
	p.Name = props.name or "Part"
	p.Size = props.size
	p.CFrame = props.cframe or CFrame.new()
	p.Color = props.color or Color3.fromRGB(200, 200, 200)
	p.Material = props.material or Enum.Material.SmoothPlastic
	p.Transparency = props.transparency or 0
	p.Anchored = true
	p.CanCollide = props.collide ~= false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = props.parent
	return p
end

local function hex(value)
	if typeof(value) == "Color3" then return value end
	local clean = string.gsub(value, "#", "")
	return Color3.fromRGB(tonumber(string.sub(clean, 1, 2), 16), tonumber(string.sub(clean, 3, 4), 16), tonumber(string.sub(clean, 5, 6), 16))
end

function Plot.new(index, letter, mapModel)
	local self = setmetatable({}, Plot)
	self.index = index
	self.letter = letter
	self.offset = MartData.Game.plotOffsets[index]
	self.map = mapModel
	self.cash = START_CASH
	self.rating = START_RATING
	self.tier = 1
	self.rep = 0
	self.checkpoint = 1
	self.wave = 1
	self.phase = "day"
	self.timeLeft = MartData.Game.daySeconds
	self.phaseEnds = os.clock() + MartData.Game.daySeconds
	self.shelves = {}
	self.towers = {}
	self.enemies = {}
	self.customers = {}
	self.customerTimer = 0
	self.tutorialStep = 1
	self.tutorialDone = false
	self.tutorialPaused = true
	self.owner = nil
	self.ownerName = nil
	self.hasPadPass = false
	self.hasVip = false
	self.hasStocker = false
	self.doubleUntil = 0
	self.managerCooldown = 0
	self.paused = false
	self.runActive = false
	self.boss = nil
	self.nextEnemyId = 1

	local runtime = Instance.new("Model")
	runtime.Name = "Runtime_" .. letter
	runtime.Parent = self.map
	self.runtime = runtime

	self.spawnPoint = self:world(48, 3.5, 80)
	self.registerPoint = self:world(MartData.Register.x, 3, MartData.Register.z - 3)
	self.safePoint = self:world(MartData.Safe.x, 4, MartData.Safe.z)
	self.doorPoint = self:world(32, 0, -4)
	self.queueStart = self:world(40, 0, 70)
	self.queueEnd = self:world(40, 0, 64)

	self.path = {}
	for _, point in ipairs(MartData.PathPoints) do
		table.insert(self.path, self:world(point[1], 0, point[2]))
	end
	self.staffPath = {}
	for _, point in ipairs(MartData.StaffPathPoints) do
		table.insert(self.staffPath, self:world(point[1], 0, point[2]))
	end

	self.safeModel = self.map:FindFirstChild("SafeBody")
	self.shutter = self.map:FindFirstChild("Shutter")
	self.staffDoor = self.map:FindFirstChild("StaffDoor")

	self:buildDefaultShelf()
	return self
end

function Plot:world(x, y, z)
	return Vector3.new(self.offset + x, y, z)
end

function Plot:localX(x)
	return self.offset + x
end

-- ------------------------------------------------------------- visuals

local SHELF_COLORS = {
	noodle = Color3.fromRGB(224, 178, 60),
	soda = Color3.fromRGB(95, 183, 255),
	snack = Color3.fromRGB(232, 115, 74),
	icecream = Color3.fromRGB(143, 216, 255),
	magazine = Color3.fromRGB(198, 140, 232),
	hotfood = Color3.fromRGB(255, 154, 60),
}

function Plot:buildShelfModel(slotId, shelfId, level)
	local slot = Catalogs.SlotById[slotId]
	if not slot then return nil end
	local existing = self.shelves[slotId]
	if existing and existing.model then existing.model:Destroy() end

	local model = Instance.new("Model")
	model.Name = "Shelf_" .. slotId
	model.Parent = self.runtime

	local baseColor = Color3.fromRGB(46, 58, 70)
	local accent = SHELF_COLORS[shelfId] or Color3.fromRGB(224, 178, 60)
	local center = self:world(slot.x, 0, slot.z)
	local height = 6

	part({ name = "Base", size = Vector3.new(9.5, 0.4, 13.5), cframe = CFrame.new(center + Vector3.new(0, 0.2, 0)), color = baseColor, material = Enum.Material.DiamondPlate, parent = model })
	part({ name = "Spine", size = Vector3.new(1.2, height, 13), cframe = CFrame.new(center + Vector3.new(0, height / 2, 0)), color = baseColor, material = Enum.Material.SmoothPlastic, parent = model })

	for _, side in ipairs({ -1, 1 }) do
		for row = 1, 3 do
			local y = 1.4 + (row - 1) * 1.7
			part({
				name = "ShelfRow", size = Vector3.new(0.7, 0.16, 12.6),
				cframe = CFrame.new(center + Vector3.new(side * 1.2, y, 0)),
				color = Color3.fromRGB(90, 100, 112), material = Enum.Material.Metal, parent = model,
			})
			-- product line, coloured per shelf type and brighter with level
			part({
				name = "Products", size = Vector3.new(0.75, 0.75, 11.6),
				cframe = CFrame.new(center + Vector3.new(side * 1.2, y + 0.45, 0)),
				color = accent, material = Enum.Material.SmoothPlastic, parent = model,
			})
		end
	end

	local header = part({
		name = "Header", size = Vector3.new(10, 1.2, 0.5),
		cframe = CFrame.new(center + Vector3.new(0, height + 0.6, -6.4)),
		color = accent, material = level >= 5 and Enum.Material.Neon or Enum.Material.SmoothPlastic, parent = model,
	})
	if level >= 2 then
		part({ name = "LevelSign", size = Vector3.new(2.4, 0.6, 0.8), cframe = CFrame.new(center + Vector3.new(0, height + 1.6, -6)), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon, parent = model })
	end
	if level >= 4 then
		part({ name = "Spinner", size = Vector3.new(2, 2, 0.2), cframe = CFrame.new(center + Vector3.new(0, height + 2.4, -6)), color = accent, material = Enum.Material.Neon, parent = model })
	end

	-- empty-shelf indicator
	local empty = part({
		name = "EmptyWarn", size = Vector3.new(8, 0.3, 8),
		cframe = CFrame.new(center + Vector3.new(0, height + 1.1, 0)),
		color = Color3.fromRGB(255, 70, 70), material = Enum.Material.Neon, transparency = 1, parent = model,
	})
	return model, header, empty
end

function Plot:buildDefaultShelf()
	local slotId = "S1"
	local free = Catalogs.shelfStats("noodle", 1)
	self.shelves[slotId] = {
		id = "noodle", level = 1, slot = slotId, stock = free.stock, maxStock = free.stock, model = nil,
	}
	self:refreshShelf(slotId)
end

function Plot:refreshShelf(slotId)
	local data = self.shelves[slotId]
	if not data then return end
	local stats = Catalogs.shelfStats(data.id, data.level)
	data.maxStock = stats.stock
	data.stock = math.min(data.stock, data.maxStock)
	local model, header, empty = self:buildShelfModel(slotId, data.id, data.level)
	data.model = model
	data.header = header
	data.emptyWarn = empty
	if empty then empty.Transparency = data.stock > 0 and 1 or 0.55 end
end

local TOWER_COLORS = {
	mop = Color3.fromRGB(111, 183, 255),
	fan = Color3.fromRGB(143, 216, 255),
	soda = Color3.fromRGB(255, 90, 90),
	scanner = Color3.fromRGB(123, 255, 176),
	guard = Color3.fromRGB(60, 90, 138),
	speaker = Color3.fromRGB(255, 211, 77),
	barricade = Color3.fromRGB(185, 178, 164),
}

function Plot:buildTowerModel(padId, towerId, level)
	local pad = Catalogs.PadById[padId]
	if not pad then return nil end
	local existing = self.towers[padId]
	if existing and existing.model then existing.model:Destroy() end

	local model = Instance.new("Model")
	model.Name = "Tower_" .. padId
	model.Parent = self.runtime
	local center = self:world(pad.x, 0.8, pad.z)
	local accent = TOWER_COLORS[towerId] or Color3.fromRGB(200, 200, 200)
	local metal = Color3.fromRGB(72, 82, 95)
	local height = 1.5 + level * 0.35

	if towerId == "mop" then
		part({ name = "Bucket", size = Vector3.new(2.6, 2.2, 2.6), cframe = CFrame.new(center + Vector3.new(0, 1.1, 0)), color = accent, material = Enum.Material.SmoothPlastic, parent = model })
		part({ name = "Water", size = Vector3.new(2.2, 0.3, 2.2), cframe = CFrame.new(center + Vector3.new(0, 2.1, 0)), color = Color3.fromRGB(120, 220, 255), material = Enum.Material.Glass, transparency = 0.35, parent = model })
		part({ name = "Handle", size = Vector3.new(0.35, 5, 0.35), cframe = CFrame.new(center + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(12)), color = Color3.fromRGB(210, 210, 210), material = Enum.Material.Metal, parent = model })
	elseif towerId == "fan" then
		part({ name = "Body", size = Vector3.new(2.4, 3, 1.2), cframe = CFrame.new(center + Vector3.new(0, 1.5, 0)), color = metal, material = Enum.Material.DiamondPlate, parent = model })
		part({ name = "Blades", size = Vector3.new(4.2, 4.2, 0.2), cframe = CFrame.new(center + Vector3.new(0, 2.2, -0.7)) * CFrame.Angles(0, 0, math.rad(level * 20)), color = accent, material = Enum.Material.Neon, transparency = 0.25, parent = model })
	elseif towerId == "soda" then
		part({ name = "Base", size = Vector3.new(2.4, 0.6, 2.4), cframe = CFrame.new(center + Vector3.new(0, 0.3, 0)), color = metal, material = Enum.Material.DiamondPlate, parent = model })
		part({ name = "Column", size = Vector3.new(1, 3, 1), cframe = CFrame.new(center + Vector3.new(0, 1.8, 0)), color = metal, parent = model })
		part({ name = "Can", size = Vector3.new(1.4, 2.6, 1.4), cframe = CFrame.new(center + Vector3.new(0, 4, 0)) * CFrame.Angles(math.rad(-20), 0, 0), color = accent, material = Enum.Material.Metal, parent = model })
		part({ name = "Nozzle", size = Vector3.new(0.5, 1.2, 0.5), cframe = CFrame.new(center + Vector3.new(0, 5.2, -0.6)), color = Color3.fromRGB(60, 60, 60), material = Enum.Material.Metal, parent = model })
	elseif towerId == "scanner" then
		part({ name = "Post", size = Vector3.new(0.8, 3.4, 0.8), cframe = CFrame.new(center + Vector3.new(0, 1.7, 0)), color = metal, parent = model })
		part({ name = "Screen", size = Vector3.new(2.6, 1.6, 0.3), cframe = CFrame.new(center + Vector3.new(0, 3.8, 0)) * CFrame.Angles(math.rad(-30), 0, 0), color = accent, material = Enum.Material.Neon, parent = model })
	elseif towerId == "guard" then
		local guard = Rig.build({
			name = "GuardRig",
			position = center + Vector3.new(0, 0.4, 0),
			colors = { Skin = Color3.fromRGB(226, 184, 145), Torso = Color3.fromRGB(38, 62, 105), Legs = Color3.fromRGB(32, 40, 54), Feet = Color3.fromRGB(20, 20, 24) },
			extras = {
				{ name = "Cap", size = Vector3.new(1.3, 0.4, 1.3), offset = CFrame.new(0, 0.7, 0), parent = "Head", color = Color3.fromRGB(24, 32, 48), material = Enum.Material.SmoothPlastic },
				{ name = "Badge", size = Vector3.new(0.35, 0.35, 0.1), offset = CFrame.new(0.5, 0.2, -0.6), parent = "UpperTorso", color = Color3.fromRGB(245, 197, 66), material = Enum.Material.Neon },
			},
		})
		guard.Parent = model
	elseif towerId == "speaker" then
		part({ name = "Pole", size = Vector3.new(0.6, 5, 0.6), cframe = CFrame.new(center + Vector3.new(0, 2.5, 0)), color = metal, parent = model })
		part({ name = "Horn", size = Vector3.new(2.8, 2.8, 3.2), cframe = CFrame.new(center + Vector3.new(0, 5.4, 0)) * CFrame.Angles(math.rad(-25), 0, 0), color = accent, material = Enum.Material.Metal, parent = model })
	elseif towerId == "barricade" then
		for i = -1, 1 do
			part({ name = "Panel", size = Vector3.new(2.8, 2.4, 0.5), cframe = CFrame.new(center + Vector3.new(i * 2.9, 1.2, 0)), color = accent, material = Enum.Material.DiamondPlate, parent = model })
			part({ name = "Stripe", size = Vector3.new(2.8, 0.5, 0.55), cframe = CFrame.new(center + Vector3.new(i * 2.9, 1.8, 0)), color = Color3.fromRGB(240, 120, 40), material = Enum.Material.Neon, parent = model })
		end
	end

	if towerId ~= "guard" then
		part({ name = "LevelRing", size = Vector3.new(0.4, 0.4, 0.4), cframe = CFrame.new(center + Vector3.new(0, 0.2, 0)), color = accent, material = Enum.Material.Neon, parent = model })
	end
	return model
end

-- ------------------------------------------------------------- economy

function Plot:addCash(amount, reason)
	local gain = math.floor(amount * (self.hasVip and 1.25 or 1) * (os.clock() < self.doubleUntil and 2 or 1))
	self.cash += gain
	return gain
end

function Plot:spend(amount)
	if amount <= 0 then return true end
	if self.cash < amount then return false end
	self.cash -= amount
	return true
end

function Plot:damageRating(amount)
	self.rating = math.clamp(self.rating - amount, 0, 100)
end

function Plot:healRating(amount)
	self.rating = math.clamp(self.rating + amount, 0, 100)
end

function Plot:aliveEnemies()
	local count = 0
	for _ in pairs(self.enemies) do count += 1 end
	return count
end

function Plot:shelfCount()
	local count = 0
	for _ in pairs(self.shelves) do count += 1 end
	return count
end

function Plot:towerCount()
	local count = 0
	for _ in pairs(self.towers) do count += 1 end
	return count
end

function Plot:firstEmptyShelf()
	for _, slot in ipairs(MartData.ShelfSlots) do
		local data = self.shelves[slot.id]
		if data and data.stock <= 0 then return slot.id end
	end
	return nil
end

function Plot:bestShelf()
	local best, bestPrice = nil, -1
	for _, data in pairs(self.shelves) do
		local stats = Catalogs.shelfStats(data.id, data.level)
		if data.stock > 0 and stats.sale > bestPrice then
			best, bestPrice = data, stats.sale
		end
	end
	return best
end

function Plot:takeFromShelf(slotId, units)
	local data = self.shelves[slotId]
	if not data or data.stock <= 0 then return nil end
	local taken = math.min(units, data.stock)
	data.stock -= taken
	if data.emptyWarn then data.emptyWarn.Transparency = data.stock > 0 and 1 or 0.55 end
	local stats = Catalogs.shelfStats(data.id, data.level)
	return { units = taken, sale = stats.sale, name = stats.name, color = stats.color }
end

function Plot:setShutter(closed)
	if not self.shutter then return end
	local base = self.shutter:GetAttribute("OpenY") or self.shutter.Position.Y
	self.shutter:SetAttribute("OpenY", base)
end

-- ------------------------------------------------------------- state

function Plot:state()
	local shelves = {}
	for _, slot in ipairs(MartData.ShelfSlots) do
		local data = self.shelves[slot.id]
		if data then
			local stats = Catalogs.shelfStats(data.id, data.level)
			table.insert(shelves, {
				slot = slot.id, id = data.id, level = data.level, stock = data.stock,
				maxStock = data.maxStock, name = stats.name, sale = stats.sale,
				free = stats.cost == 0,
			})
		end
	end
	local towers = {}
	for padId, data in pairs(self.towers) do
		table.insert(towers, { pad = padId, id = data.id, level = data.level, hp = data.hp })
	end
	local boss = nil
	if self.boss and self.boss.alive then
		boss = { name = self.boss.name, hp = self.boss.hp, maxHp = self.boss.maxHp }
	end
	return {
		cash = self.cash,
		rating = self.rating,
		wave = self.wave,
		waveTotal = #MartData.Waves,
		phase = self.phase,
		timeLeft = math.max(0, math.floor(self.phaseEnds - os.clock())),
		tier = self.tier,
		rep = self.rep,
		checkpoint = self.checkpoint,
		shelves = shelves,
		towers = towers,
		enemies = self:aliveEnemies(),
		queue = #self.customers,
		boss = boss,
		tutorialStep = self.tutorialDone and 0 or self.tutorialStep,
		tutorialDone = self.tutorialDone,
		managerReady = os.clock() >= self.managerCooldown,
		hasVip = self.hasVip,
		hasStocker = self.hasStocker,
		hasPad = self.hasPadPass,
		owner = self.ownerName,
		paused = self.paused,
	}
end

return Plot
