-- Wave director: day timer, wave queue, rewards, checkpoints, win and loss.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local Catalogs = require(shared:WaitForChild("Catalogs"))
local Enemy = require(script.Parent:WaitForChild("Enemy"))

local Waves = {}
local Data = Catalogs.Data

local function waveEntry(number)
	for _, entry in ipairs(Data.Waves) do
		if entry.wave == number then return entry end
	end
	return Data.Waves[#Data.Waves]
end

local function clearEnemies(plot)
	Enemy.clear(plot)
	plot.spawnQueue = nil
end

function Waves.startDay(plot)
	plot.phase = "day"
	plot.phaseEnds = os.clock() + Data.Game.daySeconds
	plot.wave = math.max(1, plot.wave + 0)
	plot.dayStartedAt = os.clock()
end

function Waves.startWave(plot, early)
	local waveNumber = math.clamp(plot.wave <= 0 and 1 or plot.wave, 1, #Data.Waves)
	local entry = waveEntry(waveNumber)
	plot.phase = "night"
	plot.wave = waveNumber
	plot.waveEnds = os.clock() + 240
	plot.spawnQueue = {}
	plot.spawnIndex = 1
	plot.spawnAt = os.clock()
	plot.waveKilled = 0

	local bossFirst = {}
	local rest = {}
	for _, pair in ipairs(entry.enemies) do
		local kind, count = pair[1], pair[2]
		local def = Catalogs.EnemyKinds[kind]
		if def and def.boss then
			table.insert(bossFirst, { kind = kind, count = count })
		else
			table.insert(rest, { kind = kind, count = count })
		end
	end
	for _, item in ipairs(bossFirst) do
		for i = 1, item.count do table.insert(plot.spawnQueue, item.kind) end
	end
	for _, item in ipairs(rest) do
		for i = 1, item.count do table.insert(plot.spawnQueue, item.kind) end
	end
	if entry.staff then
		for index = #plot.spawnQueue, 1, -1 do
			if index % 3 == 0 then
				plot.spawnQueue[index] = { kind = plot.spawnQueue[index], staff = true }
			end
		end
	end
	if early then
		plot:addCash(50, "early")
	end
end

function Waves.finish(plot)
	local entry = waveEntry(plot.wave)
	local reward = Catalogs.waveReward(plot.wave, entry.boss ~= nil)
	plot:addCash(reward, "wave")
	plot.rep += entry.boss and 50 or 10
	plot.phase = "intermission"
	plot.phaseEnds = os.clock() + 4
	plot.lastWaveReward = reward
	if entry.boss then
		plot.bossReward = reward
	end

	local nextCheckpoint = plot.checkpoint
	for _, checkpoint in ipairs(Data.Game.checkpointWaves) do
		if plot.wave >= checkpoint then nextCheckpoint = checkpoint end
	end
	plot.checkpoint = nextCheckpoint

	if plot.wave >= #Data.Waves then
		plot.phase = "morning"
		plot.phaseEnds = os.clock() + 8
		plot.wonNight = true
	end
	if plot.onWaveCleared then plot.onWaveCleared(plot.wave) end
end

function Waves.lose(plot)
	if plot.phase == "closed" then return end
	plot.phase = "closed"
	plot.phaseEnds = os.clock() + 5
	clearEnemies(plot)
end

function Waves.resetAfterLoss(plot)
	plot.cash = math.floor(plot.cash * 0.8)
	plot.rating = 100
	plot.wave = plot.checkpoint
	plot.shelvesRestore = true
	clearEnemies(plot)
	plot.checkpoint = plot.checkpoint
	plot.phase = "day"
	plot.phaseEnds = os.clock() + Data.Game.daySeconds
end

function Waves.nextNight(plot)
	plot.tier = math.clamp(plot.tier + 1, 1, 5)
	plot.wave = 1
	plot.rating = 100
	plot.phase = "day"
	plot.phaseEnds = os.clock() + Data.Game.daySeconds
	clearEnemies(plot)
	plot.wonNight = false
end

function Waves.update(plot, dt)
	local now = os.clock()

	if plot.rating <= 0 and plot.phase ~= "closed" and plot.phase ~= "morning" then
		Waves.lose(plot)
	end

	if plot.phase == "day" then
		if not plot.tutorialPaused and now >= plot.phaseEnds then
			plot.wave = math.max(1, plot.wave)
			Waves.startWave(plot, false)
		end
	elseif plot.phase == "night" then
		local queue = plot.spawnQueue or {}
		if plot.spawnIndex <= #queue then
			if now >= plot.spawnAt then
				plot.spawnAt = now + 1.15
				local item = queue[plot.spawnIndex]
				plot.spawnIndex += 1
				local kind = type(item) == "table" and item.kind or item
				local staff = type(item) == "table" and item.staff or false
				Enemy.spawn(plot, kind, { staff = staff })
				if kind == "inspector" then
					for _ = 1, 3 do
						local add = Enemy.spawn(plot, "clipboard", { staff = false })
						if add then
							add.position = plot:world(26 + math.random(0, 12), 2, 30 + math.random(0, 10))
						end
					end
				end
			end
		elseif plot:aliveEnemies() == 0 then
			Waves.finish(plot)
		end
	elseif plot.phase == "intermission" then
		if now >= plot.phaseEnds then
			plot.wave = math.min(plot.wave + 1, #Data.Waves)
			plot.phase = "day"
			plot.phaseEnds = now + Data.Game.daySeconds
		end
	elseif plot.phase == "closed" then
		if now >= plot.phaseEnds then
			Waves.resetAfterLoss(plot)
		end
	elseif plot.phase == "morning" then
		if now >= plot.phaseEnds then
			Waves.nextNight(plot)
		end
	end
end

return Waves
