-- SULUR interaction handlers for every ProximityPrompt in the world.
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local Util = require(script.Parent.Util)
local State = require(script.Parent.State)
local PlayerData = require(script.Parent.PlayerData)
local World = require(script.Parent.World)
local Genset = require(script.Parent.Genset)
local Enemy = require(script.Parent.Enemy)
local Mission = require(script.Parent.Mission)
local Tutorial = require(script.Parent.Tutorial)
local DayNight = require(script.Parent.DayNight)
local Crafting = require(script.Parent.Crafting)
local Build = require(script.Parent.Build)

local Interact = {}

local RESOURCE_COOLDOWN = 40
local CHEST_LOOT = {
	{ Wood = {4, 8}, Stone = {2, 5}, Fiber = {2, 4}, Cloth = {1, 2} },
	{ Wood = {5, 9}, Stone = {3, 6}, Fiber = {2, 5}, Iron = {1, 2}, AmmoPistol = {6, 12} },
	{ Wood = {4, 8}, Fiber = {3, 6}, Iron = {1, 3}, Herb = {1, 3}, AmmoShotgun = {3, 6} },
	{ Iron = {2, 5}, Electronic = {1, 3}, Cloth = {2, 4}, Bandage = {1, 2}, Ammo556 = {6, 12} },
	{ Iron = {3, 6}, VineCrystal = {0, 1}, Electronic = {1, 2}, Ammo762 = {6, 12} },
	{ VineCrystal = {0, 2}, Electronic = {1, 3}, VineSap = {1, 3}, AmmoHeavy = {2, 4} },
	{ VineCrystal = {1, 2}, Electronic = {2, 4}, MoonBlood = {0, 1}, AmmoHeavy = {3, 6} },
}

local function zoneOf(part)
	local folder = part:FindFirstAncestorOfClass("Folder")
	while folder and not folder:GetAttribute("ZoneId") do
		folder = folder.Parent and folder.Parent:FindFirstAncestorOfClass("Folder")
	end
	return folder and folder:GetAttribute("ZoneId") or 0
end

local handlers = {}

handlers.resource = function(player, part, id)
	local now = os.clock()
	local ready = part:GetAttribute("ReadyAt") or 0
	if now < ready then
		Net.push(player, "Notify", { text = "Sumber ini sedang pulih.", kind = "info" })
		return
	end
	local item = part:GetAttribute("ResourceItem")
	local amount = part:GetAttribute("ResourceAmount") or 2
	if not item then return end
	local p = PlayerData.get(player)
	local mult = 1
	if item == "Wood" and p.class == "Penebang" then mult = 2 end
	if p.class == "Pemulung" then mult *= 1.1 end
	local total = math.max(1, math.floor(amount * mult))

	PlayerData.addItem(player, item, total, true)
	Net.push(player, "Notify", { text = "+" .. total .. " " .. (Data.Items[item] and Data.Items[item].name or item), kind = "loot" })
	PlayerData.push(player)

	part:SetAttribute("ReadyAt", now + RESOURCE_COOLDOWN)
	local folder = part.Parent
	if folder then
		for _, d in ipairs(folder:GetDescendants()) do
			if d:IsA("BasePart") and d ~= part then d.Transparency = 0.85 end
		end
	end
	task.delay(RESOURCE_COOLDOWN, function()
		if part.Parent and folder then
			for _, d in ipairs(folder:GetDescendants()) do
				if d:IsA("BasePart") and d ~= part then d.Transparency = 0 end
			end
		end
	end)

	if item == "Wood" then
		DayNight.objective("wood30", total)
		if p.tutorialStep == 3 and PlayerData.count(player, "Wood") >= 6 then
			Tutorial.complete(player, 3)
		end
	elseif item == "Stone" then
		if p.tutorialStep == 4 and PlayerData.count(player, "Stone") >= 4 then
			Tutorial.complete(player, 4)
		end
	elseif item == "Iron" then
		DayNight.objective("iron15", total)
	end
end

handlers.chest = function(player, part, id)
	local p = PlayerData.get(player)
	local key = "chest_" .. id
	if p.zoneProgress[key] then
		Net.push(player, "Notify", { text = "Peti ini sudah kosong.", kind = "info" })
		return
	end
	p.zoneProgress[key] = true
	local zone = zoneOf(part)
	local table_ = CHEST_LOOT[math.clamp(zone, 1, #CHEST_LOOT)] or CHEST_LOOT[1]
	PlayerData.addLoot(player, table_)
	local folder = part.Parent
	if folder then
		local lid = folder:FindFirstChild("ChestLid")
		if lid then
			lid.CFrame = lid.CFrame * CFrame.Angles(math.rad(-70), 0, 0)
		end
	end
end

handlers.vault = function(player, part, id)
	local zoneId = tonumber(id) or 0
	local p = PlayerData.get(player)
	local key = "note_" .. zoneId
	if not p.zoneProgress[key] then
		Net.push(player, "Notify", { text = "Brankas terkunci. Cari catatan kode di zona ini.", kind = "warn" })
		return
	end
	if Mission.openVault(player, zoneId) then
		local folder = part.Parent
		local door = folder and folder:FindFirstChild("VaultDoor")
		if door then
			door.CFrame = door.CFrame * CFrame.new(0, 0, 2.4) * CFrame.Angles(0, math.rad(70), 0)
		end
		Interact.pushMission(player)
	end
end

handlers.nest = function(player, part, id)
	local hp = part:GetAttribute("NestHP") or 180
	if hp <= 0 then
		Net.push(player, "Notify", { text = "Sarang sudah hancur.", kind = "info" })
		return
	end
	local p = PlayerData.get(player)
	local hasFire = PlayerData.count(player, "Molotov") > 0 or PlayerData.count(player, "Torch") > 0
	if not hasFire then
		Net.push(player, "Notify", { text = "Butuh Molotov atau Obor untuk membakar sarang.", kind = "warn" })
		return
	end
	if PlayerData.count(player, "Molotov") > 0 then
		PlayerData.removeItem(player, "Molotov", 1)
	end
	hp = math.max(0, hp - 90)
	part:SetAttribute("NestHP", hp)
	local folder = part.Parent
	if folder then
		for _, d in ipairs(folder:GetDescendants()) do
			if d:IsA("BasePart") and d.Name == "NestCore" then
				d.Transparency = 1 - (hp / 180) * 0.8
			end
		end
	end
	if hp <= 0 then
		Net.pushAll("Notify", { text = "Sarang Sulur di Zona " .. tostring(id) .. " hancur.", kind = "levelup" })
		PlayerData.addLoot(player, { VineSap = {2, 4}, VineCrystal = {0, 1}, Charcoal = {2, 4} })
		DayNight.objective("nest1", 1)
		if folder then
			for _, d in ipairs(folder:GetDescendants()) do
				if d:IsA("BasePart") then d.Transparency = 0.92 end
			end
		end
	else
		Net.push(player, "Notify", { text = "Sarang terbakar (" .. hp .. "/180)", kind = "info" })
	end
end

handlers.note = function(player, part, id)
	local zoneId = tonumber(id) or 0
	local p = PlayerData.get(player)
	p.zoneProgress["note_" .. zoneId] = true
	local text = part:GetAttribute("Note") or "Catatan usang."
	Net.push(player, "ReadNote", { zone = zoneId, text = text })
	PlayerData.push(player)
end

handlers.boss = function(player, part, id)
	local bossId = tonumber(id) or 1
	if Mission.data.bosses[bossId] then
		Net.push(player, "Notify", { text = "Bos ini sudah dikalahkan.", kind = "info" })
		return
	end
	if State.data.genset.level < 6 then
		Net.push(player, "Notify", { text = "Butuh genset Lv6 untuk memanggil bos.", kind = "warn" })
		return
	end
	local enemyId = bossId == 1 and "Boss1" or "Boss2"
	local def = Data.Bosses[enemyId]
	local pos = part.Position + Vector3.new(0, 0, 14)
	Net.pushAll("Notify", { text = def.name .. " muncul!", kind = "danger" })
	local model = Enemy.spawn(enemyId, pos)
	if model then
		model:SetAttribute("BossSite", bossId)
		Enemy.alert(pos, 300)
		-- watch for death to record mission progress
		task.spawn(function()
			local hum = model:FindFirstChildOfClass("Humanoid")
			while model.Parent and hum and hum.Health > 0 do task.wait(0.5) end
			Mission.bossKilled(bossId)
			for _, plr in ipairs(Players:GetPlayers()) do
				plr:SetAttribute("BossKills", (plr:GetAttribute("BossKills") or 0) + 1)
				if bossId == 1 then
					PlayerData.addItem(plr, "EvacCode", 1, true)
				else
					PlayerData.addItem(plr, "CancelCode", 1, true)
				end
				PlayerData.push(plr)
			end
			Net.pushAll("Notify", { text = def.name .. " dikalahkan!", kind = "levelup" })
		end)
	end
end

handlers.genset = function(player, part, id)
	Net.push(player, "OpenPanel", { panel = "genset" })
end

handlers.workbench = function(player, part, id)
	Net.push(player, "OpenPanel", { panel = "craft" })
end

handlers.class = function(player, part, id)
	Net.push(player, "OpenPanel", { panel = "class" })
end

handlers.terminal = function(player, part, id)
	Net.push(player, "OpenPanel", { panel = "terminal" })
	Interact.pushMission(player)
end

handlers.starter = function(player, part, id)
	local p = PlayerData.get(player)
	if p.zoneProgress.starter then
		Net.push(player, "Notify", { text = "Kotak sudah kosong.", kind = "info" })
		return
	end
	p.zoneProgress.starter = true
	local kit = {
		Fuel = 3, Cable = 2, Bandage = 3, AmmoPistol = 24, Pistol = 1,
		Wood = 10, Stone = 6, Fiber = 4,
	}
	for itemId, count in pairs(kit) do
		if itemId == "Pistol" then
			PlayerData.giveWeapon(player, "Pistol")
		else
			PlayerData.addItem(player, itemId, count, true)
		end
	end
	Net.push(player, "Notify", { text = "Perlengkapan: 3 Bensin, 2 Kabel, Pistol, amunisi, bahan.", kind = "loot" })
	PlayerData.push(player)
	Tutorial.complete(player, 1)
end

handlers.build = function(player, part, id)
	Net.push(player, "Notify", { text = "Api unggun menyala. Istirahat sejenak.", kind = "info" })
	PlayerData.setStat(player, "temperature", 36.5)
end

handlers.turret = function(player, part, id)
	local model = part.Parent
	if model then
		local on = not (model:GetAttribute("TurretOn") == false)
		model:SetAttribute("TurretOn", not on)
		Net.push(player, "Notify", { text = "Turret " .. (on and "dimatikan" or "diaktifkan"), kind = "info" })
	end
end

handlers.bed = function(player, part, id)
	local p = PlayerData.get(player)
	if State.data.phase ~= "Day" then
		Net.push(player, "Notify", { text = "Hanya bisa tidur saat siang.", kind = "warn" })
		return
	end
	local level = id == "BedComfort" and 2 or 1
	player:SetAttribute("BedLevel", level)
	p.sleeping = true
	Net.pushAll("Notify", { text = player.DisplayName .. " tidur. Semua pemain harus tidur untuk melewati siang.", kind = "info" })
	local all = true
	for _, plr in ipairs(Players:GetPlayers()) do
		local pp = PlayerData.get(plr)
		if not pp.sleeping then all = false end
	end
	if all then
		Net.pushAll("Notify", { text = "Semua pemain tidur. Siang berakhir.", kind = "levelup" })
		DayNight.startNight()
	end
end

handlers.bodybag = function(player, part, id)
	PlayerData.collectBag(player, id)
end

-- beacon built at helipad handled through terminal command instead
handlers.beacon = function(player, part, id)
	if Mission.setBeacon(player) then
		part:SetAttribute("SulurAction", "beacon_lit")
		part.Color = Color3.fromRGB(255, 240, 150)
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 240, 160)
		light.Brightness = 8
		light.Range = 90
		light.Parent = part
	end
end

function Interact.pushMission(player)
	Mission.push(player)
end

function Interact.handle(player, part, action, id)
	local fn = handlers[action]
	if fn then
		local ok, err = pcall(fn, player, part, id)
		if not ok then
			warn("[SULUR] interact " .. action .. " error: " .. tostring(err))
		end
	end
end

-- Connect every prompt in the world (and any created later).
local function hookPrompt(prompt)
	prompt.Triggered:Connect(function(player)
		local part = prompt.Parent
		if part and part:IsA("BasePart") then
			Interact.handle(player, part, part:GetAttribute("SulurAction"), part:GetAttribute("SulurId"))
		end
	end)
end

function Interact.init()
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			hookPrompt(d)
		end
	end
	Workspace.DescendantAdded:Connect(function(d)
		if d:IsA("ProximityPrompt") then
			hookPrompt(d)
		end
	end)
end

return Interact
