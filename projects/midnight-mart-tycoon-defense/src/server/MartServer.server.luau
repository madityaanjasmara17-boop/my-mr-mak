-- Midnight Mart server: four independent plots, one player each, no lobby.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(shared:WaitForChild("Net"))
local Catalogs = require(shared:WaitForChild("Catalogs"))
local Data = Catalogs.Data

local Plot = require(script.Parent.Plot)
local Shop = require(script.Parent.Shop)
local Waves = require(script.Parent.Wave)
local Towers = require(script.Parent.Towers)
local Enemy = require(script.Parent.Enemy)
local Tutorial = require(script.Parent.Tutorial)
local Profile = require(script.Parent.Profile)
local Store = require(script.Parent.Store)

Net.setup()

local REMOTES = {
	state = Net.get("State"),
	action = Net.get("Action"),
	event = Net.get("Event"),
	toast = Net.get("Toast"),
}

local plots = {}
local playerPlot = {}
local freeTimers = {}
local map = Workspace:WaitForChild("Map")

for index, letter in ipairs({ "A", "B", "C", "D" }) do
	local model = map:WaitForChild("Plot_" .. letter)
	plots[index] = Plot.new(index, letter, model)
end

local function toast(plot, text)
	if plot and plot.owner then
		REMOTES.toast:FireClient(plot.owner, text)
	end
end

local function clearPlot(plot)
	for slotId in pairs(plot.shelves) do
		local shelf = plot.shelves[slotId]
		if shelf.model then shelf.model:Destroy() end
		plot.shelves[slotId] = nil
	end
	Towers.clear(plot)
	Enemy.clear(plot)
	Shop.clear(plot)
	plot.wave = 0
	plot.phase = "day"
	plot.phaseEnds = os.clock() + Data.Game.daySeconds
	plot.rating = 100
	plot.cash = 300
	plot.tier = 1
	plot.rep = 0
	plot.checkpoint = 1
	plot.customers = {}
	plot.customerTimer = 0
	plot.boss = nil
	plot.broomAt = 0
	plot.managerCooldown = 0
	plot.hasVip = false
	plot.hasStocker = false
	plot.hasPadPass = false
	plot.doubleUntil = 0
	plot.tutorialStep = 1
	plot.tutorialDone = false
	plot.tutorialPaused = true
	plot.wonNight = false
end

local function claimPlot(player)
	for index = 1, #plots do
		local plot = plots[index]
		if not plot.owner then
			if freeTimers[index] then
				task.cancel(freeTimers[index])
				freeTimers[index] = nil
			end
			plot.owner = player
			plot.ownerName = player.DisplayName
			playerPlot[player] = plot
			player:SetAttribute("PlotIndex", index)
			return plot
		end
	end
	return nil
end

local function spawnAtPlot(player, plot)
	local character = player.Character
	if not character then return end
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root then return end
	local from = plot.spawnPoint
	local to = Vector3.new(plot.doorPoint.X, from.Y, plot.doorPoint.Z)
	root.CFrame = CFrame.lookAt(from, to)
	character:PivotTo(CFrame.lookAt(from, to))
end

local function onCharacter(player, character)
	local plot = playerPlot[player]
	if not plot then return end
	task.defer(function()
		spawnAtPlot(player, plot)
	end)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		humanoid.Died:Connect(function()
			player:LoadCharacter()
		end)
	end
end

local function onJoin(player)
	local plot = claimPlot(player)
	if not plot then
		player:Kick("Toko sudah penuh. Coba lagi nanti.")
		return
	end
	clearPlot(plot)
	local data = Profile.load(player)
	if data then
		Profile.restore(plot, data)
		plot.ownerName = player.DisplayName
		if plot.tutorialDone then
			if plot.shelfCount() == 0 then
				plot.shelves.S1 = { id = "noodle", level = 1, slot = "S1", stock = 0, maxStock = 0 }
				plot:refreshShelf("S1")
			end
		else
			Tutorial.start(plot)
		end
	else
		Tutorial.start(plot)
	end
	plot.owner = player
	plot.runActive = true
	player:LoadCharacter()
	REMOTES.event:FireClient(player, "plot", plot.letter)
end

local function onLeave(player)
	local plot = playerPlot[player]
	playerPlot[player] = nil
	if not plot then return end
	Profile.save(player, Profile.snapshot(plot))
	plot.owner = nil
	plot.ownerName = nil
	plot.runActive = false
	Shop.clear(plot)
	task.delay(20, function()
		if plot.owner == nil then
			clearPlot(plot)
		end
	end)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	onJoin(player)
end)
Players.PlayerRemoving:Connect(onLeave)

Store.setup(function(player)
	return playerPlot[player]
end)

-- ------------------------------------------------------------- actions

local function shelfStats(plot, slotId)
	local shelf = plot.shelves[slotId]
	if not shelf then return nil end
	return Catalogs.shelfStats(shelf.id, shelf.level)
end

local function handleAction(player, action, payload)
	local plot = playerPlot[player]
	if not plot or not plot.runActive then return end
	payload = type(payload) == "table" and payload or {}

	if action == "BuyShelf" then
		local slotId = payload.slot
		local shelfId = payload.id
		local slot = Catalogs.SlotById[slotId]
		local def = Catalogs.ShelfById[shelfId]
		if not slot or not def or plot.shelves[slotId] then return end
		if slot.tier and slot.tier > plot.tier then return end
		if def.tier > plot.tier then return end
		if def.cost > 0 and not plot:spend(def.cost) then
			toast(plot, "Uang tidak cukup")
			return
		end
		plot.shelves[slotId] = { id = shelfId, level = 1, slot = slotId, stock = 0, maxStock = 0 }
		plot:refreshShelf(slotId)
		Tutorial.notify(plot, "shelfBought", { shelfId = shelfId }, function(step)
			toast(plot, Tutorial.stepData(step).text)
		end)
	elseif action == "UpgradeShelf" then
		local shelf = plot.shelves[payload.slot]
		if not shelf or shelf.level >= 5 then return end
		local cost = Catalogs.shelfUpgradeCost(shelf.id, shelf.level)
		if not cost or not plot:spend(cost) then
			toast(plot, "Uang tidak cukup")
			return
		end
		shelf.level += 1
		plot:refreshShelf(payload.slot)
		if shelf.level == 2 then
			Tutorial.notify(plot, "shelfLevel2", nil, function(step)
				toast(plot, Tutorial.stepData(step).text)
			end)
		end
	elseif action == "Restock" then
		local shelf = plot.shelves[payload.slot]
		if not shelf then return end
		local stats = shelfStats(plot, payload.slot)
		if not stats then return end
		local missing = shelf.maxStock - shelf.stock
		if missing <= 0 then return end
		local price = math.max(1, math.floor(stats.sale * 0.4))
		local cost = missing * price
		if not plot:spend(cost) then
			toast(plot, "Uang tidak cukup untuk stok")
			return
		end
		shelf.stock = shelf.maxStock
		if shelf.emptyWarn then shelf.emptyWarn.Transparency = 1 end
		Tutorial.notify(plot, "stocked", nil, function(step)
			toast(plot, Tutorial.stepData(step).text)
		end)
	elseif action == "BuildTower" then
		local padId = tonumber(payload.pad)
		local towerId = payload.id
		local def = Catalogs.TowerById[towerId]
		if not padId or not def then return end
		if not Catalogs.padUnlocked(padId, plot.tier, plot.hasPadPass) then
			toast(plot, "Pad belum terbuka")
			return
		end
		if plot.towers[padId] then
			toast(plot, "Pad sudah dipakai")
			return
		end
		if not plot:spend(def.cost) then
			toast(plot, "Uang tidak cukup")
			return
		end
		local ok = Towers.place(plot, padId, towerId)
		if ok then
			Tutorial.notify(plot, "towerBuilt", { towerId = towerId }, function(step)
				toast(plot, Tutorial.stepData(step).text)
			end)
		end
	elseif action == "UpgradeTower" then
		local padId = tonumber(payload.pad)
		if padId then
			local ok, result = Towers.upgrade(plot, padId)
			if not ok then toast(plot, tostring(result)) end
		end
	elseif action == "SellTower" then
		local padId = tonumber(payload.pad)
		if padId then Towers.sell(plot, padId) end
	elseif action == "StartWave" then
		if plot.phase == "day" then
			plot.wave = math.max(1, plot.wave)
			Waves.startWave(plot, true)
		end
	elseif action == "Scan" then
		Shop.scan(plot)
	elseif action == "Manager" then
		if plot.tier < 2 then return end
		if os.clock() < plot.managerCooldown then return end
		plot.managerCooldown = os.clock() + 90
		for _, enemy in pairs(plot.enemies) do
			if enemy.alive then
				Enemy.applyStatus(plot, enemy, "stun", 2)
			end
		end
		plot:healRating(5)
		toast(plot, "Manajer datang. Semua berhenti.")
	elseif action == "Broom" then
		if os.clock() < (plot.broomAt or 0) then return end
		plot.broomAt = os.clock() + 4
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			local origin = root.Position
			local look = root.CFrame.LookVector
			local best, bestDistance = nil, 9
			for _, enemy in pairs(plot.enemies) do
				local offset = enemy.position - origin
				local distance = offset.Magnitude
				if distance < bestDistance and offset.Unit:Dot(look) > 0.2 then
					best, bestDistance = enemy, distance
				end
			end
			if best then
				Enemy.damage(plot, best, 20, player)
				Enemy.applyStatus(plot, best, "stun", 0.6)
				best.position = best.position + look.Unit * (best.isBossKind and 3 or 6)
			end
		end
	elseif action == "BuildMenu" then
		Tutorial.notify(plot, "buildMenu", nil, function(step)
			toast(plot, Tutorial.stepData(step).text)
		end)
	elseif action == "TutorialShown" then
		Tutorial.notify(plot, "shown", nil, function(step)
			toast(plot, Tutorial.stepData(step).text)
		end)
	elseif action == "StoreBuy" then
		local ok, message = Store.prompt(player, payload.id)
		if not ok then toast(plot, message or "Belum tersedia") end
	elseif action == "Admin" and RunService:IsStudio() then
		player:SetAttribute("StudioAdminUsed", true)
		local command = tostring(payload.command or "")
		local parts = string.split(command, " ")
		local head = parts[1] or ""
		local arg1 = parts[2]
		local arg2 = parts[3]
		if head == "cash.give" then plot:addCash(tonumber(arg1) or 100, "admin")
		elseif head == "cash.set" then plot.cash = tonumber(arg1) or plot.cash
		elseif head == "cash.show" then toast(plot, "Cash " .. plot.cash)
		elseif head == "wave.start" then Waves.startWave(plot, false)
		elseif head == "wave.skip" then plot.wave = math.min(plot.wave + 1, #Data.Waves)
		elseif head == "wave.set" then plot.wave = math.clamp(tonumber(arg1) or 1, 1, #Data.Waves)
		elseif head == "wave.pause" then plot.paused = not plot.paused
		elseif head == "enemy.spawn" then Enemy.spawn(plot, arg1 or "shoplifter", {})
		elseif head == "enemy.clear" then Enemy.clear(plot)
		elseif head == "enemy.kill" then for _, enemy in pairs(plot.enemies) do Enemy.damage(plot, enemy, 99999) end
		elseif head == "rating.set" then plot.rating = math.clamp(tonumber(arg1) or 100, 1, 100)
		elseif head == "rating.refill" then plot.rating = 100
		elseif head == "shelf.give" then
			plot.shelves.S1 = { id = arg1 or "noodle", level = 1, slot = "S1", stock = 0, maxStock = 0 }
			plot:refreshShelf("S1")
		elseif head == "shelf.stock" then for slotId, shelf in pairs(plot.shelves) do shelf.stock = shelf.maxStock; if shelf.emptyWarn then shelf.emptyWarn.Transparency = 1 end end
		elseif head == "shelf.upgrade" then for slotId, shelf in pairs(plot.shelves) do shelf.level = math.clamp(tonumber(arg1) or 2, 1, 5); plot:refreshShelf(slotId) end
		elseif head == "shelf.empty" then for slotId, shelf in pairs(plot.shelves) do shelf.stock = 0; if shelf.emptyWarn then shelf.emptyWarn.Transparency = 0.55 end end
		elseif head == "tower.give" then
			local free = nil
			for padId in pairs(Catalogs.PadById) do
				if not plot.towers[padId] then free = padId break end
			end
			if free then Towers.place(plot, free, arg1 or "soda") end
		elseif head == "tower.upgrade" then for padId in pairs(plot.towers) do Towers.upgrade(plot, padId) end
		elseif head == "tower.sell" then for padId in pairs(plot.towers) do Towers.sell(plot, padId) end
		elseif head == "tower.clear" then Towers.clear(plot)
		elseif head == "run.win" then plot.wave = #Data.Waves; Waves.finish(plot)
		elseif head == "run.lose" then Waves.lose(plot)
		elseif head == "run.restart" then Waves.resetAfterLoss(plot)
		elseif head == "run.checkpoint" then plot.checkpoint = math.clamp(tonumber(arg1) or 1, 1, 20)
		elseif head == "tutorial.restart" then Tutorial.start(plot)
		elseif head == "tutorial.step" then plot.tutorialStep = math.clamp(tonumber(arg1) or 1, 1, #Tutorial.Steps); plot.tutorialDone = false
		elseif head == "tutorial.finish" then Tutorial.finish(plot)
		elseif head == "tier.set" then plot.tier = math.clamp(tonumber(arg1) or 1, 1, 5)
		elseif head == "rep.give" then plot.rep += tonumber(arg1) or 10
		elseif head == "save.wipe" then Profile.save(player, nil)
		elseif head == "pass.grant" then Store.grantPlot(plot, arg1 or "vip")
		elseif head == "product.grant" then Store.grantPlot(plot, arg1 or "cash1000")
		elseif head == "debug.path" then toast(plot, "Path " .. #plot.path .. " titik, staff " .. #plot.staffPath .. " titik")
		elseif head == "debug.stats" then toast(plot, string.format("wave %d, musuh %d, menara %d, rak %d", plot.wave, plot:aliveEnemies(), plot:towerCount(), plot:shelfCount()))
		elseif head == "debug.plot" then
			local now = os.clock()
			local buffed, staff, disabled = 0, 0, 0
			for _, enemy in pairs(plot.enemies) do
				if now < (enemy.buffUntil or 0) then buffed += 1 end
				if enemy.staff then staff += 1 end
			end
			for _, tower in pairs(plot.towers) do
				if tower.disabledUntil and now < tower.disabledUntil then disabled += 1 end
			end
			local boss = plot.boss
			print(string.format(
				"[QA] phase=%s wave=%d cash=%d rating=%d tier=%d checkpoint=%d rep=%d enemies=%d towers=%d disabled=%d buffed=%d staff=%d boss=%s bossHp=%d bossMax=%d shieldAdds=%d",
				plot.phase, plot.wave, plot.cash, plot.rating, plot.tier, plot.checkpoint, plot.rep,
				plot:aliveEnemies(), plot:towerCount(), disabled, buffed, staff,
				boss and boss.kind or "none", boss and math.floor(boss.hp) or 0, boss and boss.maxHp or 0,
				boss and (boss.shieldAdds or 0) or 0
			))
		elseif head == "debug.enemies" then
			local now = os.clock()
			for _, enemy in pairs(plot.enemies) do
				print(string.format(
					"[QA] enemy kind=%s hp=%d pos=%.1f,%.1f,%.1f mode=%s staff=%s buff=%s shield=%d",
					enemy.kind, math.floor(enemy.hp), enemy.position.X, enemy.position.Y, enemy.position.Z,
					tostring(enemy.mode), tostring(enemy.staff == true), tostring(now < (enemy.buffUntil or 0)), enemy.shieldAdds or 0
				))
			end
		else toast(plot, "Perintah tidak dikenal: " .. head)
		end
	end
end

REMOTES.action.OnServerEvent:Connect(handleAction)

-- Sale hook: a paid customer advances the tutorial and flashes the HUD.
for _, plot in ipairs(plots) do
	plot.onSale = function(amount)
		Tutorial.notify(plot, "sale", nil, function(step)
			toast(plot, Tutorial.stepData(step).text)
		end)
		if plot.owner then
			REMOTES.event:FireClient(plot.owner, "sale", amount)
		end
	end
	plot.onWaveCleared = function()
		Tutorial.notify(plot, "waveCleared", nil, function(step)
			toast(plot, Tutorial.stepData(step).text)
		end)
		if plot.owner then
			REMOTES.event:FireClient(plot.owner, "waveCleared", plot.wave)
		end
	end
end

-- ------------------------------------------------------------- main loop

local accumulator = 0
local broadcastAt = 0

RunService.Heartbeat:Connect(function(dt)
	accumulator += dt
	local step = 0
	if accumulator >= 0.1 then
		step = accumulator
		accumulator = 0
	end
	if step > 0 then
		for _, plot in ipairs(plots) do
			if plot.runActive then
				Waves.update(plot, step)
				Shop.update(plot, step)
				Towers.update(plot, step)
				for _, enemy in pairs(plot.enemies) do
					Enemy.update(plot, enemy, step)
				end
				Tutorial.update(plot, step, function(newStep)
					toast(plot, Tutorial.stepData(newStep).text)
				end)
				-- Tutorial step 1: stand near the free shelf.
				if not plot.tutorialDone and plot.tutorialStep == 1 and plot.owner then
					local character = plot.owner.Character
					local root = character and character:FindFirstChild("HumanoidRootPart")
					local slot = Catalogs.SlotById.S1
					if root and slot then
						local target = plot:world(slot.x, 3, slot.z)
						if (root.Position - target).Magnitude < 7 then
							Tutorial.notify(plot, "nearShelf", nil, function(newStep)
								toast(plot, Tutorial.stepData(newStep).text)
							end)
						end
					end
				end
				-- Auto-Stocker keeps shelves above 20% for the normal price.
				if plot.hasStocker and plot.phase == "day" then
					plot.stockAt = (plot.stockAt or 0) + step
					if plot.stockAt > 6 then
						plot.stockAt = 0
						for slotId, shelf in pairs(plot.shelves) do
							if shelf.maxStock > 0 and shelf.stock < shelf.maxStock * 0.2 then
								local stats = shelfStats(plot, slotId)
								local missing = shelf.maxStock - shelf.stock
								local cost = missing * math.max(1, math.floor(stats.sale * 0.4))
								if plot:spend(cost) then
									shelf.stock = shelf.maxStock
								end
							end
						end
					end
				end
			end
		end
	end

	broadcastAt += dt
	if broadcastAt >= 0.2 then
		broadcastAt = 0
		for _, plot in ipairs(plots) do
			if plot.owner then
				REMOTES.state:FireClient(plot.owner, plot:state())
			end
		end
	end
end)

-- Periodic autosave.
task.spawn(function()
	while true do
		task.wait(60)
		for _, player in ipairs(Players:GetPlayers()) do
			local plot = playerPlot[player]
			if plot then
				Profile.save(player, Profile.snapshot(plot))
			end
		end
	end
end)

print("[Midnight Mart] server ready · " .. #plots .. " plots")
