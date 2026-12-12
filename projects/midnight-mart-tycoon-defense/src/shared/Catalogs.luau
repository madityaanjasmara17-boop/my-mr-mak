-- Lookup tables and stat maths on top of the generated MartData.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local MartData = require(shared:WaitForChild("MartData"))

local Catalogs = {}

Catalogs.Data = MartData

local function index(list, key)
	local out = {}
	for _, item in ipairs(list) do
		out[item[key or "id"]] = item
	end
	return out
end

Catalogs.ShelfById = index(MartData.Shelves)
Catalogs.TowerById = index(MartData.Towers)
Catalogs.SlotById = index(MartData.ShelfSlots)
Catalogs.PadById = index(MartData.Pads)
Catalogs.TierByNumber = index(MartData.Tiers, "tier")

Catalogs.EnemyKinds = MartData.Enemies
Catalogs.Waves = MartData.Waves

-- Shelf levels: +25, +50, +80, +120 % stock and sale price.
Catalogs.ShelfLevelBonus = { 1, 1.25, 1.5, 1.8, 2.2 }

function Catalogs.shelfStats(shelfId, level)
	local base = Catalogs.ShelfById[shelfId]
	if not base then return nil end
	local bonus = Catalogs.ShelfLevelBonus[math.clamp(level or 1, 1, 5)]
	return {
		id = base.id,
		name = base.name,
		stock = math.floor(base.stock * bonus),
		sale = math.floor(base.sale * bonus),
		unitCost = base.unitCost,
		cost = base.cost,
		tier = base.tier,
		color = base.color,
		visual = base.id,
	}
end

function Catalogs.shelfUpgradeCost(shelfId, level)
	local base = Catalogs.ShelfById[shelfId]
	if not base or (level or 1) >= 5 then return nil end
	return math.max(100, math.floor(base.cost * 0.75))
end

-- Towers: each level adds 40% damage and 10% range.
function Catalogs.towerStats(towerId, level)
	local base = Catalogs.TowerById[towerId]
	if not base then return nil end
	local lv = math.clamp(level or 1, 1, 3)
	local mult = 1 + 0.4 * (lv - 1)
	return {
		id = base.id,
		name = base.name,
		kind = base.kind,
		damage = base.damage * mult,
		range = base.range * (1 + 0.1 * (lv - 1)),
		rate = base.rate,
		hp = base.hp,
		stun = base.stun,
		slow = base.slow,
		mark = base.mark,
		fear = base.fear,
		color = base.color,
		cost = base.cost,
	}
end

function Catalogs.towerUpgradeCost(towerId, level)
	local base = Catalogs.TowerById[towerId]
	if not base or (level or 1) >= 3 then return nil end
	local factor = level == 1 and 1.6 or 2.4
	return math.floor(base.cost * factor)
end

function Catalogs.towerSellValue(towerId, level)
	local base = Catalogs.TowerById[towerId]
	if not base then return 0 end
	local spent = base.cost
	if level >= 2 then spent += math.floor(base.cost * 1.6) end
	if level >= 3 then spent += math.floor(base.cost * 2.4) end
	return math.floor(spent * 0.6)
end

function Catalogs.waveReward(waveNumber, isBoss)
	local reward = 150 * (1.2 ^ math.max(0, waveNumber - 1))
	if isBoss then reward *= 3 end
	return math.floor(reward)
end

function Catalogs.enemyHp(kind, tier)
	local base = Catalogs.EnemyKinds[kind]
	if not base then return 100 end
	local tierData = Catalogs.TierByNumber[math.clamp(tier or 1, 1, 5)]
	return math.floor(base.hp * (tierData and tierData.hpScale or 1))
end

function Catalogs.tierUnlock(tierNumber)
	local allowed = {}
	for _, item in ipairs(MartData.Shelves) do
		if item.tier <= tierNumber then allowed[item.id] = true end
	end
	return allowed
end

function Catalogs.padUnlocked(padId, tierNumber, hasPadPass)
	local pad = Catalogs.PadById[padId]
	if not pad then return false end
	if pad.pass and hasPadPass then return true end
	return pad.tier <= tierNumber
end

return Catalogs
