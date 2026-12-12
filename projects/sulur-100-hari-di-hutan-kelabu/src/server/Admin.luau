-- SULUR admin: Studio-only. Never ships to a live server.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local State = require(script.Parent.State)
local PlayerData = require(script.Parent.PlayerData)
local Enemy = require(script.Parent.Enemy)
local Genset = require(script.Parent.Genset)
local DayNight = require(script.Parent.DayNight)
local Mission = require(script.Parent.Mission)
local World = require(script.Parent.World)

local Admin = {}

function Admin.enabled()
	return RunService:IsStudio()
end

local function reply(player, text)
	Net.push(player, "AdminReply", { text = text })
end

function Admin.handle(player, command, args)
	if not Admin.enabled() then
		reply(player, "Admin hanya tersedia di Studio.")
		return
	end
	args = args or {}
	local cmd = string.lower(tostring(command or ""))

	if cmd == "help" then
		reply(player, table.concat(Config.AdminCommands, "\n"))
	elseif cmd == "setday" then
		State.data.day = math.max(1, tonumber(args[1]) or 1)
		State.push()
		reply(player, "Hari = " .. State.data.day)
	elseif cmd == "setgenset" then
		local lv = math.clamp(tonumber(args[1]) or 1, 1, 8)
		State.data.genset.level = lv
		State.data.genset.maxHp = Config.Genset[lv].MaxHP
		State.data.genset.hp = Config.Genset[lv].MaxHP
		State.data.genset.fuelMax = Config.Genset[lv].FuelMax
		State.data.genset.fuel = Config.Genset[lv].FuelMax
		World.setRadius(math.min(Config.Genset[lv].Range, 1350))
		Genset.applyPower()
		State.push()
		reply(player, "Genset Lv" .. lv)
	elseif cmd == "give" then
		local itemId = args[1]
		local count = tonumber(args[2]) or 1
		if not itemId then reply(player, "give <item> <count>") return end
		if Data.Weapons[itemId] then
			PlayerData.giveWeapon(player, itemId)
			reply(player, "Senjata " .. itemId)
		else
			PlayerData.addItem(player, itemId, count)
			reply(player, itemId .. " x" .. count)
		end
	elseif cmd == "spawn" then
		local enemyId = args[1] or "Walker"
		local count = math.clamp(tonumber(args[2]) or 1, 1, 30)
		local pos = player.Character and player.Character.HumanoidRootPart.Position or Vector3.new(0, 8, 0)
		for i = 1, count do
			local ang = math.random() * math.pi * 2
			Enemy.spawn(enemyId, pos + Vector3.new(math.cos(ang) * 20, 0, math.sin(ang) * 20))
		end
		reply(player, "Spawn " .. enemyId .. " x" .. count)
	elseif cmd == "killall" then
		for _, model in ipairs(Enemy.alive) do
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum then
				model:SetAttribute("LastAttacker", player)
				hum:TakeDamage(99999)
			end
		end
		reply(player, "Semua musuh dibunuh.")
	elseif cmd == "god" then
		local char = player.Character
		local on = not (char and char:GetAttribute("GodMode"))
		if char then char:SetAttribute("GodMode", on) end
		reply(player, "God mode " .. (on and "ON" or "OFF"))
	elseif cmd == "heal" then
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.Health = hum.MaxHealth end
		local p = PlayerData.get(player)
		p.hunger, p.thirst, p.stamina, p.infection = 100, 100, 100, 0
		PlayerData.push(player)
		reply(player, "Disembuhkan.")
	elseif cmd == "time" then
		if args[1] == "night" then
			DayNight.startNight()
			reply(player, "Malam dimulai.")
		else
			State.data.phase = "Day"
			DayNight.timer = Config.Day.Length
			DayNight.applyDay(true)
			State.push()
			reply(player, "Siang dimulai.")
		end
	elseif cmd == "bloodmoon" then
		State.data.bloodmoon = true
		State.push()
		reply(player, "Bloodmoon malam ini.")
	elseif cmd == "objective" then
		for _, obj in ipairs(State.data.objectives) do
			obj.progress = obj.goal
			obj.done = true
		end
		Net.pushAll("Objectives", State.data.objectives)
		reply(player, "Semua objektif selesai.")
	elseif cmd == "tptozone" then
		local idx = math.clamp(tonumber(args[1]) or 1, 1, 7)
		local zone = Data.Zones[idx]
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if zone and root then
			root.CFrame = CFrame.new(zone.pos.X, World.surfaceY(zone.pos.X, zone.pos.Z) + 6, zone.pos.Z)
			reply(player, "Teleport ke " .. zone.name)
		end
	elseif cmd == "tpbase" then
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			root.CFrame = CFrame.new(0, World.surfaceY(0, 18) + 6, 18)
			reply(player, "Teleport ke base.")
		end
	elseif cmd == "adddiamond" then
		local p = PlayerData.get(player)
		p.diamonds += tonumber(args[1]) or 1
		PlayerData.push(player)
		reply(player, "Diamond = " .. p.diamonds)
	elseif cmd == "unlockall" then
		for i = 1, 7 do Mission.data.vaults[i] = true end
		Mission.data.fragments = 3
		Mission.data.helipadOpen = true
		State.data.genset.level = 8
		State.data.genset.maxHp = Config.Genset[8].MaxHP
		State.data.genset.hp = Config.Genset[8].MaxHP
		State.data.genset.fuelMax = Config.Genset[8].FuelMax
		State.data.genset.fuel = Config.Genset[8].FuelMax
		Genset.applyPower()
		Mission.push()
		State.push()
		reply(player, "Semua zona terbuka.")
	elseif cmd == "clearinventory" then
		local p = PlayerData.get(player)
		p.inventory = {}
		PlayerData.push(player)
		reply(player, "Inventory dikosongkan.")
	elseif cmd == "drop" then
		local pos = player.Character and player.Character.HumanoidRootPart.Position or Vector3.new(0, 8, 0)
		PlayerData.addLoot(player, { Wood = {10, 20}, Stone = {8, 14}, Iron = {6, 12}, Fuel = {4, 8}, Ammo556 = {20, 40} })
		reply(player, "Jatuhan logistik di " .. tostring(pos))
	else
		reply(player, "Perintah tidak dikenal. Ketik help.")
	end
end

function Admin.init()
	if not Admin.enabled() then return end
	Net.on("Admin", function(player, payload)
		Admin.handle(player, payload.cmd, payload.args)
	end)
	-- chat command /admin
	Players.PlayerAdded:Connect(function(player)
		player.Chatted:Connect(function(message)
			if string.sub(message, 1, 7) == "/admin " then
				local rest = string.sub(message, 8)
				local parts = {}
				for word in string.gmatch(rest, "%S+") do table.insert(parts, word) end
				local cmd = table.remove(parts, 1)
				Admin.handle(player, cmd, parts)
			end
		end)
	end)
end

return Admin
