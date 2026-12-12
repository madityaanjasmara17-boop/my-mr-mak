-- SULUR per-player profile: inventory, weapons, survival stats, death, save.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Config = require(game:GetService("ReplicatedStorage").SulurShared.GameConfig)
local Data = require(game:GetService("ReplicatedStorage").SulurShared.GameData)
local Net = require(script.Parent.Net)
local Util = require(script.Parent.Util)

local PlayerData = {}
PlayerData.profiles = {}
PlayerData.bags = {}

local store
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("SulurProfilesV1")
	end)
	if ok then store = result else warn("[SULUR] DataStore unavailable: " .. tostring(result)) end
end

local function blank(userId, name)
	return {
		userId = userId,
		name = name,
		class = "Penyintas",
		diamonds = 0,
		inventory = {},
		weapons = {
			{ id = "AxeStone", mag = 0, durability = 100 },
		},
		equipped = 1,
		hunger = 100,
		thirst = 100,
		stamina = 100,
		infection = 0,
		temperature = 36.5,
		tutorialStep = 1,
		zoneProgress = {},
		unlocked = {},
		kills = 0,
		deaths = 0,
		alive = true,
		sleeping = false,
	}
end

local function serialise(p)
	local weapons = {}
	for i, w in ipairs(p.weapons) do
		weapons[i] = { id = w.id, mag = w.mag or 0, durability = w.durability or 100 }
	end
	return {
		class = p.class,
		diamonds = p.diamonds,
		inventory = p.inventory,
		weapons = weapons,
		equipped = p.equipped,
		hunger = p.hunger,
		thirst = p.thirst,
		stamina = p.stamina,
		infection = p.infection,
		temperature = p.temperature,
		tutorialStep = p.tutorialStep,
		zoneProgress = p.zoneProgress,
		unlocked = p.unlocked,
		kills = p.kills,
		deaths = p.deaths,
		alive = p.alive,
	}
end

function PlayerData.push(player)
	local p = PlayerData.profiles[player]
	if p then
		Net.push(player, "Profile", serialise(p))
	end
end

function PlayerData.get(player)
	local p = PlayerData.profiles[player]
	if not p then
		p = blank(player.UserId, player.Name)
		PlayerData.profiles[player] = p
	end
	return p
end

-- ---------------------------------------------------------------- inventory
function PlayerData.count(player, itemId)
	local p = PlayerData.get(player)
	return p.inventory[itemId] or 0
end

function PlayerData.addItem(player, itemId, count, silent)
	local p = PlayerData.get(player)
	if not Data.Items[itemId] then
		-- allow tool ids as items (weapons are separate, but recipes may output them)
		if not Data.Weapons[itemId] then return 0 end
	end
	count = math.floor(count or 0)
	if count <= 0 then return 0 end
	local meta = Data.Items[itemId]
	local stack = meta and meta.stack or 1
	p.inventory[itemId] = math.min((p.inventory[itemId] or 0) + count, stack * 20)
	if not silent then
		Net.push(player, "Notify", { text = "+" .. count .. " " .. (meta and meta.name or itemId), kind = "loot" })
		PlayerData.push(player)
	end
	return count
end

function PlayerData.removeItem(player, itemId, count)
	local p = PlayerData.get(player)
	local have = p.inventory[itemId] or 0
	count = math.floor(count or 0)
	if have < count then return false end
	p.inventory[itemId] = have - count
	if p.inventory[itemId] <= 0 then p.inventory[itemId] = nil end
	PlayerData.push(player)
	return true
end

function PlayerData.hasAll(player, req)
	local p = PlayerData.get(player)
	for itemId, count in pairs(req) do
		if (p.inventory[itemId] or 0) < count then return false, itemId end
	end
	return true
end

function PlayerData.pay(player, req)
	local ok = PlayerData.hasAll(player, req)
	if not ok then return false end
	for itemId, count in pairs(req) do
		PlayerData.removeItem(player, itemId, count)
	end
	return true
end

function PlayerData.addLoot(player, lootTable, mult)
	local p = PlayerData.get(player)
	local got = {}
	for itemId, range in pairs(lootTable) do
		local amount = Util.RNG:NextInteger(range[1], range[2])
		if amount > 0 then
			amount = math.floor(amount * (mult or 1))
			if amount > 0 then
				PlayerData.addItem(player, itemId, amount, true)
				got[itemId] = amount
			end
		end
	end
	local parts = {}
	for itemId, amount in pairs(got) do
		table.insert(parts, (Data.Items[itemId] and Data.Items[itemId].name or itemId) .. " x" .. amount)
	end
	if #parts > 0 then
		Net.push(player, "Notify", { text = table.concat(parts, ", "), kind = "loot" })
	end
	PlayerData.push(player)
	return got
end

-- ---------------------------------------------------------------- weapons
function PlayerData.giveWeapon(player, weaponId)
	local p = PlayerData.get(player)
	if not Data.Weapons[weaponId] then return false end
	for _, w in ipairs(p.weapons) do
		if w.id == weaponId then
			w.durability = 100
			PlayerData.push(player)
			return true
		end
	end
	if #p.weapons >= 6 then
		Net.push(player, "Notify", { text = "Slot senjata penuh (6).", kind = "warn" })
		return false
	end
	table.insert(p.weapons, { id = weaponId, mag = 0, durability = 100 })
	PlayerData.push(player)
	return true
end

function PlayerData.equippedWeapon(player)
	local p = PlayerData.get(player)
	return p.weapons[p.equipped]
end

-- ---------------------------------------------------------------- stats
function PlayerData.setStat(player, key, value)
	local p = PlayerData.get(player)
	p[key] = value
end

function PlayerData.damage(player, amount, source)
	local p = PlayerData.get(player)
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	if char:GetAttribute("GodMode") then return end
	hum:TakeDamage(amount)
	Net.push(player, "Hurt", { amount = amount, source = source })
end

function PlayerData.dropBag(player)
	local p = PlayerData.get(player)
	local char = player.Character
	local pos = char and char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position or Vector3.new(0, 10, 0)
	local keep = {}
	local dropped = {}
	for itemId, count in pairs(p.inventory) do
		local half = math.floor(count * Config.Player.DropKeep)
		if half > 0 then
			dropped[itemId] = half
			keep[itemId] = count - half
		else
			keep[itemId] = count
		end
	end
	p.inventory = keep

	local bag = Instance.new("Model")
	bag.Name = "KantongJenazah_" .. player.Name

	local root = Util.part(bag, {
		Name = "Root", Size = Vector3.new(3, 2.6, 3),
		CFrame = CFrame.new(pos + Vector3.new(0, 1.4, 0)),
		Color = Color3.fromRGB(120, 96, 62), Material = Enum.Material.Fabric,
	})
	local lid = Util.part(bag, {
		Name = "Tie", Size = Vector3.new(1.2, 0.6, 1.2),
		CFrame = root.CFrame * CFrame.new(0, 1.5, 0),
		Color = Color3.fromRGB(200, 180, 120), Material = Enum.Material.Fabric,
	})
	Util.weld(root, lid)
	root:SetAttribute("SulurAction", "bodybag")
	root:SetAttribute("SulurId", tostring(player.UserId))
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = "Ambil"
	pr.ObjectText = "Kantong " .. player.Name
	pr.HoldDuration = 0.6
	pr.MaxActivationDistance = 12
	pr.Parent = root
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 210, 120)
	light.Brightness = 1.2
	light.Range = 12
	light.Parent = root
	bag.PrimaryPart = root
	bag.Parent = workspace

	PlayerData.bags[tostring(player.UserId)] = { items = dropped, part = bag }
	return dropped
end

function PlayerData.collectBag(player, ownerId)
	local bag = PlayerData.bags[tostring(ownerId)]
	if not bag then return false end
	local parts = {}
	for itemId, count in pairs(bag.items) do
		PlayerData.addItem(player, itemId, count, true)
		table.insert(parts, (Data.Items[itemId] and Data.Items[itemId].name or itemId) .. " x" .. count)
	end
	if bag.part then bag.part:Destroy() end
	PlayerData.bags[tostring(ownerId)] = nil
	Net.push(player, "Notify", { text = "Kantong diambil: " .. table.concat(parts, ", "), kind = "loot" })
	PlayerData.push(player)
	return true
end

-- ---------------------------------------------------------------- character
function PlayerData.setupCharacter(player, char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local p = PlayerData.get(player)
	hum.MaxHealth = Config.Player.MaxHealth + (p.class == "Prajurit Karantina" and 30 or 0)
	hum.Health = hum.MaxHealth
	hum.WalkSpeed = Config.Player.WalkSpeed
	hum.JumpPower = Config.Player.JumpPower
	hum.UseJumpPower = true

	local defaultHealth = char:FindFirstChild("Health")
	if defaultHealth then defaultHealth:Destroy() end

	char:SetAttribute("GodMode", false)
	p.alive = true
	p.sleeping = false

	local root = char:WaitForChild("HumanoidRootPart", 5)
	if root then
		local tag = Instance.new("BillboardGui")
		tag.Name = "NameTag"
		tag.Size = UDim2.fromOffset(180, 34)
		tag.StudsOffset = Vector3.new(0, 2.6, 0)
		tag.AlwaysOnTop = true
		tag.Parent = char:FindFirstChild("Head") or root
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 14
		label.TextColor3 = Color3.fromRGB(230, 240, 225)
		label.TextStrokeTransparency = 0.5
		label.Text = player.DisplayName
		label.Parent = tag
	end
	PlayerData.push(player)
end

function PlayerData.onDeath(player)
	local p = PlayerData.get(player)
	if not p.alive then return end
	p.alive = false
	p.deaths += 1
	p.stamina = 0
	local dropped = PlayerData.dropBag(player)
	Net.push(player, "Died", { deaths = p.deaths, respawn = Config.Player.RespawnTime })
	PlayerData.push(player)
	local count = 0
	for _ in pairs(dropped) do count += 1 end
	if count > 0 then
		Net.push(player, "Notify", { text = "Kantong jenazah dijatuhkan di lokasi mati.", kind = "warn" })
	end
end

-- ---------------------------------------------------------------- save/load
function PlayerData.load(player)
	local p = blank(player.UserId, player.Name)
	if store then
		local ok, saved = pcall(function()
			return store:GetAsync("p_" .. player.UserId)
		end)
		if ok and type(saved) == "table" then
			for k, v in pairs(saved) do
				if k ~= "userId" and k ~= "name" then p[k] = v end
			end
			if type(p.inventory) ~= "table" then p.inventory = {} end
			if type(p.weapons) ~= "table" or #p.weapons == 0 then
				p.weapons = { { id = "AxeStone", mag = 0, durability = 100 } }
			end
		end
	end
	PlayerData.profiles[player] = p
	PlayerData.push(player)
end

function PlayerData.save(player)
	local p = PlayerData.profiles[player]
	if not p or not store then return end
	pcall(function()
		store:SetAsync("p_" .. player.UserId, serialise(p))
	end)
end

function PlayerData.saveAll()
	for player in pairs(PlayerData.profiles) do
		PlayerData.save(player)
	end
end

-- ---------------------------------------------------------------- tick
local tickAccum = 0
function PlayerData.tick(dt, State)
	tickAccum += dt
	if tickAccum < 1 then return end
	local step = tickAccum
	tickAccum = 0
	local night = State.data.phase == "Night"
	local cold = night and 1 or 0
	for player, p in pairs(PlayerData.profiles) do
		if player.Parent and p.alive then
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				p.hunger = math.max(0, p.hunger - Config.Player.HungerRate * step)
				p.thirst = math.max(0, p.thirst - Config.Player.ThirstRate * step)

				local pos = char.HumanoidRootPart and char.HumanoidRootPart.Position
				local inSafe = pos and Util.dist(pos, Vector3.new(0, 0, 0)) < (State.data.genset.level >= 7 and 80 or 35)
				if pos and not inSafe then
					local onSwamp = math.abs(pos.X - 380) < 160 and math.abs(pos.Z - 300) < 160
					if onSwamp then
						p.infection = math.min(100, p.infection + Config.Player.InfectionRate * step)
					end
				end
				if inSafe then
					p.infection = math.max(0, p.infection - Config.Player.InfectionSafeRegen * step)
				end
				p.temperature = 36.5 - cold * 0.6

				if p.hunger <= 0 then
					PlayerData.damage(player, Config.Player.StarveDamage * step, "kelaparan")
				end
				if p.thirst <= 0 then
					PlayerData.damage(player, Config.Player.DehydrateDamage * step, "kehausan")
				end
				if p.infection >= 100 then
					PlayerData.damage(player, 1.5 * step, "infeksi")
				end

				local sprinting = char:GetAttribute("Sprinting")
				if sprinting and p.stamina > 0 then
					p.stamina = math.max(0, p.stamina - Config.Player.StaminaDrain * step)
				else
					p.stamina = math.min(Config.Player.MaxStamina, p.stamina + Config.Player.StaminaRegen * step)
				end
				if p.stamina <= 0 and sprinting then
					char:SetAttribute("Sprinting", false)
				end
			end
			Net.push(player, "Vitals", {
				health = hum and hum.Health or 0,
				maxHealth = hum and hum.MaxHealth or 100,
				hunger = p.hunger, thirst = p.thirst, stamina = p.stamina,
				infection = p.infection, temperature = p.temperature,
				sprinting = char and char:GetAttribute("Sprinting") or false,
			})
		end
	end
end

return PlayerData
