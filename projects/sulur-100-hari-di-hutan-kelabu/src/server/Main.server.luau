-- SULUR main server bootstrap.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SulurShared")
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)

local Net = require(script.Parent.Net)
local Util = require(script.Parent.Util)
local State = require(script.Parent.State)
local PlayerData = require(script.Parent.PlayerData)
local World = require(script.Parent.World)
local Enemy = require(script.Parent.Enemy)
local Combat = require(script.Parent.Combat)
local DayNight = require(script.Parent.DayNight)
local Genset = require(script.Parent.Genset)
local Crafting = require(script.Parent.Crafting)
local Build = require(script.Parent.Build)
local Interact = require(script.Parent.Interact)
local Mission = require(script.Parent.Mission)
local Tutorial = require(script.Parent.Tutorial)
local Class = require(script.Parent.Class)
local Admin = require(script.Parent.Admin)

Players.RespawnTime = Config.Player.RespawnTime
Players.CharacterAutoLoads = true

World.init()
Genset.init()
Build.init()
Interact.init()
Admin.init()

-- ------------------------------------------------------------------ players
local function bindCharacter(player, char)
	PlayerData.setupCharacter(player, char)
	local hum = char:WaitForChild("Humanoid", 5)
	if hum then
		hum.Died:Connect(function()
			PlayerData.onDeath(player)
		end)
	end
end

Players.PlayerAdded:Connect(function(player)
	PlayerData.load(player)
	player.CharacterAdded:Connect(function(char)
		bindCharacter(player, char)
	end)
	if player.Character then
		bindCharacter(player, player.Character)
	end
	task.delay(1.5, function()
		PlayerData.push(player)
		State.push(player)
		Tutorial.push(player)
		Mission.push(player)
		Net.push(player, "Notify", { text = "Selamat datang di SULUR. Ikuti tutorial di kiri layar.", kind = "info" })
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	PlayerData.save(player)
	PlayerData.profiles[player] = nil
end)

game:BindToClose(function()
	PlayerData.saveAll()
end)

-- ------------------------------------------------------------------ remotes
Net.on("RequestState", function(player)
	State.push(player)
	PlayerData.push(player)
	Tutorial.push(player)
	Mission.push(player)
	Net.push(player, "CraftList", Crafting.list(player))
end)

Net.on("Fire", function(player, payload) Combat.fire(player, payload) end)
Net.on("Reload", function(player) Combat.reload(player) end)
Net.on("Melee", function(player, payload) Combat.melee(player, payload) end)
Net.on("Bow", function(player, payload) Combat.bow(player, payload) end)
Net.on("Launch", function(player, payload) Combat.launch(player, payload) end)
Net.on("Throw", function(player, payload) Combat.throw(player, payload.item, payload) end)

Net.on("Equip", function(player, payload)
	local p = PlayerData.get(player)
	local slot = math.clamp(tonumber(payload.slot) or 1, 1, #p.weapons)
	p.equipped = slot
	PlayerData.push(player)
end)

Net.on("Sprint", function(player, payload)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local p = PlayerData.get(player)
	if not hum then return end
	local want = payload and payload.on and true or false
	if want and p.stamina <= 1 then want = false end
	char:SetAttribute("Sprinting", want)
	hum.WalkSpeed = want and Config.Player.SprintSpeed or Config.Player.WalkSpeed
end)

Net.on("UseItem", function(player, payload)
	local itemId = payload.item
	if not itemId then return end
	local p = PlayerData.get(player)
	if PlayerData.count(player, itemId) <= 0 then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if itemId == "Bandage" then
		if not hum then return end
		PlayerData.removeItem(player, "Bandage", 1)
		hum.Health = math.min(hum.MaxHealth, hum.Health + 25)
		Net.push(player, "Notify", { text = "Perban: +25 HP", kind = "info" })
	elseif itemId == "Antidote" then
		PlayerData.removeItem(player, "Antidote", 1)
		p.infection = math.max(0, p.infection - 40)
		Net.push(player, "Notify", { text = "Penawar: infeksi -40", kind = "info" })
	elseif itemId == "Meat" then
		PlayerData.removeItem(player, "Meat", 1)
		p.hunger = math.min(Config.Player.MaxHunger, p.hunger + 30)
		Net.push(player, "Notify", { text = "Daging: lapar +30", kind = "info" })
	elseif itemId == "Water" then
		PlayerData.removeItem(player, "Water", 1)
		p.thirst = math.min(Config.Player.MaxThirst, p.thirst + 40)
		Net.push(player, "Notify", { text = "Air: haus +40", kind = "info" })
	elseif itemId == "Herb" then
		PlayerData.removeItem(player, "Herb", 1)
		p.hunger = math.min(Config.Player.MaxHunger, p.hunger + 10)
		p.infection = math.max(0, p.infection - 5)
	elseif itemId == "Molotov" or itemId == "Grenade" then
		Combat.throw(player, itemId, { dir = payload.dir })
	elseif itemId == "Torch" then
		Net.push(player, "Notify", { text = "Obor siap. Gunakan untuk membakar sarang.", kind = "info" })
	else
		Net.push(player, "Notify", { text = "Item ini tidak bisa dipakai langsung.", kind = "warn" })
	end
	PlayerData.push(player)
end)

Net.on("Craft", function(player, payload)
	local ok, err = Crafting.craft(player, payload.recipeId)
	if not ok then
		Net.push(player, "Notify", { text = "Gagal merakit: " .. tostring(err), kind = "warn" })
	end
	Net.push(player, "CraftList", Crafting.list(player))
	local p = PlayerData.get(player)
	if p.tutorialStep == 5 and ok then
		Tutorial.complete(player, 5)
	end
end)

Net.on("CraftList", function(player)
	Net.push(player, "CraftList", Crafting.list(player))
end)

Net.on("Place", function(player, payload)
	Build.place(player, payload.item, payload.position, payload.rotation)
end)

Net.on("GensetAction", function(player, payload)
	local action = payload.action
	if action == "upgrade" then
		Genset.upgrade(player)
	elseif action == "fuel" then
		Genset.fuel(player)
	elseif action == "repair" then
		Genset.repair(player)
		local p = PlayerData.get(player)
		if p.tutorialStep == 2 then
			Tutorial.complete(player, 2)
		end
	elseif action == "toggle" then
		Genset.toggle(player)
	end
	State.push(player)
end)

Net.on("RepairGenset", function(player)
	Genset.repair(player)
	local p = PlayerData.get(player)
	if p.tutorialStep == 2 then
		Tutorial.complete(player, 2)
	end
end)

Net.on("SelectClass", function(player, payload)
	local ok, err = Class.select(player, payload.class)
	if not ok then
		Net.push(player, "Notify", { text = tostring(err), kind = "warn" })
	end
end)

Net.on("Terminal", function(player, payload)
	local action = payload.action
	if action == "cap" then
		State.data.multiplierCap = math.clamp(tonumber(payload.value) or 11, 1, 11)
		State.push()
		Net.push(player, "Notify", { text = "Batas multiplier x" .. State.data.multiplierCap, kind = "info" })
	elseif action == "beacon" then
		local beacon = World.refs.bossSites and World.refs.bossSites:FindFirstChild("Helipad")
		if beacon then
			Mission.setBeacon(player)
		end
	elseif action == "ending" then
		Mission.chooseEnding(player, payload.choice)
	elseif action == "mission" then
		Mission.push(player)
	end
end)

Net.on("Sleep", function(player)
	local p = PlayerData.get(player)
	if State.data.phase ~= "Day" then
		Net.push(player, "Notify", { text = "Hanya bisa tidur saat siang.", kind = "warn" })
		return
	end
	p.sleeping = true
	Net.pushAll("Notify", { text = player.DisplayName .. " tidur.", kind = "info" })
	local all = true
	for _, plr in ipairs(Players:GetPlayers()) do
		if not PlayerData.get(plr).sleeping then all = false end
	end
	if all then
		DayNight.startNight()
	end
end)

Net.on("Admin", function(player, payload)
	Admin.handle(player, payload.cmd, payload.args)
end)

-- ------------------------------------------------------------------ loop
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	DayNight.update(dt)
	Genset.update(dt)
	Build.turretTick(dt)
	PlayerData.tick(dt, State)
	elapsed += dt
	if elapsed > 20 then
		elapsed = 0
		for _, player in ipairs(Players:GetPlayers()) do
			PlayerData.save(player)
		end
	end
end)

DayNight.start()
print("[SULUR] server ready · day " .. State.data.day .. " · genset Lv" .. State.data.genset.level)
