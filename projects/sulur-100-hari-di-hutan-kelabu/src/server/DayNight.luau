-- SULUR day/night cycle, night quota, waves, dawn multiplier.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local Util = require(script.Parent.Util)
local State = require(script.Parent.State)
local World = require(script.Parent.World)
local Enemy = require(script.Parent.Enemy)

local DayNight = {}
DayNight.spawned = 0
DayNight.timer = 0
DayNight.waveTimer = 0
DayNight.bloodmoonRolled = false
DayNight.nightStart = 0
DayNight.dawnPending = false

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function applySky(clock, brightness, fogEnd, fogColor, ambient, outdoor)
	Lighting.ClockTime = clock
	Lighting.Brightness = brightness
	Lighting.FogEnd = fogEnd
	Lighting.FogColor = fogColor
	Lighting.Ambient = ambient
	Lighting.OutdoorAmbient = outdoor
end

function DayNight.applyDay(instant)
	local goals = {
		ClockTime = 10.5, Brightness = 2.9, FogEnd = 1500,
		FogColor = Color3.fromRGB(176, 186, 176),
		Ambient = Color3.fromRGB(96, 104, 94),
		OutdoorAmbient = Color3.fromRGB(132, 140, 128),
	}
	if instant then
		applySky(goals.ClockTime, goals.Brightness, goals.FogEnd, goals.FogColor, goals.Ambient, goals.OutdoorAmbient)
	else
		local info = TweenInfo.new(3, Enum.EasingStyle.Sine)
		TweenService:Create(Lighting, info, goals):Play()
	end
end

function DayNight.applyDusk()
	local info = TweenInfo.new(8, Enum.EasingStyle.Sine)
	TweenService:Create(Lighting, info, {
		ClockTime = 17.7, Brightness = 1.9, FogEnd = 900,
		FogColor = Color3.fromRGB(214, 150, 104),
		Ambient = Color3.fromRGB(92, 78, 68),
		OutdoorAmbient = Color3.fromRGB(150, 118, 96),
	}):Play()
end

function DayNight.applyNight()
	local info = TweenInfo.new(6, Enum.EasingStyle.Sine)
	TweenService:Create(Lighting, info, {
		ClockTime = 0.4, Brightness = 1.15, FogEnd = 420,
		FogColor = Color3.fromRGB(28, 38, 52),
		Ambient = Color3.fromRGB(34, 44, 58),
		OutdoorAmbient = Color3.fromRGB(44, 56, 74),
	}):Play()
end

function DayNight.applyBloodmoon()
	local info = TweenInfo.new(5, Enum.EasingStyle.Sine)
	TweenService:Create(Lighting, info, {
		ClockTime = 0.4, Brightness = 1.0, FogEnd = 380,
		FogColor = Color3.fromRGB(96, 30, 34),
		Ambient = Color3.fromRGB(64, 26, 30),
		OutdoorAmbient = Color3.fromRGB(96, 40, 44),
	}):Play()
end

-- ------------------------------------------------------------------ objectives
local function rollObjectives()
	local pool = {}
	for _, o in ipairs(Config.Objectives) do table.insert(pool, o) end
	local picked = {}
	for i = 1, math.min(4, #pool) do
		local idx = math.random(1, #pool)
		table.insert(picked, {
			id = pool[idx].id .. "_" .. State.data.day .. "_" .. i,
			baseId = pool[idx].id,
			text = pool[idx].text,
			goal = pool[idx].goal,
			progress = 0,
			done = false,
			kind = i <= 2 and "siang" or "malam",
		})
		table.remove(pool, idx)
	end
	State.setObjectives(picked)
end

function DayNight.objective(baseId, amount)
	for _, obj in ipairs(State.data.objectives) do
		if obj.baseId == baseId and not obj.done then
			obj.progress = math.min(obj.goal, obj.progress + (amount or 1))
			if obj.progress >= obj.goal then
				obj.done = true
				Net.pushAll("Notify", { text = "Objektif selesai: " .. obj.text, kind = "objective" })
			end
		end
	end
	Net.pushAll("Objectives", State.data.objectives)
end

-- ------------------------------------------------------------------ enemy pool
local function enemyPool(day)
	local list = {
		{ value = "Walker", weight = 40 },
		{ value = "Crow", weight = 18 },
	}
	if day >= 3 then table.insert(list, { value = "Runner", weight = 18 }) end
	if day >= 4 then table.insert(list, { value = "Wolf", weight = 14 }) end
	if day >= 7 then table.insert(list, { value = "Spitter", weight = 10 }) end
	if day >= 9 then table.insert(list, { value = "TreeAmbusher", weight = 8 }) end
	if day >= 12 then table.insert(list, { value = "Screamer", weight = 7 }) end
	if day >= 14 then table.insert(list, { value = "Bloater", weight = 8 }) end
	if day >= 16 then table.insert(list, { value = "Boulder", weight = 5 }) end
	if day >= 18 then table.insert(list, { value = "MistHunter", weight = 7 }) end
	if day >= 22 then table.insert(list, { value = "VineAdept", weight = 6 }) end
	if day >= 26 then table.insert(list, { value = "Berserker", weight = 6 }) end
	return list
end

function DayNight.quotaFor(day, players)
	local p = math.max(1, players)
	return math.ceil(8 * (1 + 0.10 * (day - 1)) * (1 + 0.25 * (p - 1)))
end

-- ------------------------------------------------------------------ phases
function DayNight.start()
	State.data.day = Config.Day.StartDay
	State.data.phase = "Day"
	State.data.quota = 0
	State.data.killed = 0
	State.data.wave = 0
	State.data.bloodmoon = false
	State.data.runSeed = math.random(10000, 99999)
	DayNight.spawned = 0
	DayNight.timer = Config.Day.Length
	DayNight.dawnPending = false
	DayNight.applyDay(true)
	rollObjectives()
	Net.pushAll("Radio", { text = Config.Radio.Day1 })
	Net.pushAll("Notify", { text = "Hari 1 · Siang. Nyalakan genset sebelum malam.", kind = "day" })
	State.push()
end

function DayNight.startNight()
	State.data.phase = "Night"
	State.data.nightIndex += 1
	State.data.quota = math.floor(DayNight.quotaFor(State.data.day, #Players:GetPlayers()) * (State.data.bloodmoon and 2 or 1))
	State.data.quota = math.min(State.data.quota, Config.World.MaxEnemies)
	State.data.killed = 0
	State.data.wave = 0
	DayNight.spawned = 0
	DayNight.waveTimer = 0
	DayNight.nightStart = os.clock()
	if State.data.bloodmoon then
		DayNight.applyBloodmoon()
		Net.pushAll("Radio", { text = Config.Radio.Bloodmoon })
		Net.pushAll("Notify", { text = "BLOODMOON · kuota x2", kind = "danger" })
	else
		DayNight.applyNight()
		Net.pushAll("Radio", { text = Config.Radio.Dusk })
	end
	Net.pushAll("Notify", { text = "Malam " .. State.data.nightIndex .. " · Bunuh " .. State.data.quota .. " musuh", kind = "night" })
	State.setPhase("Night", 0)
end

function DayNight.dawn()
	State.data.phase = "Dawn"
	State.data.quota = 0
	State.data.killed = 0
	State.data.wave = 0
	DayNight.spawned = 0
	DayNight.applyDay(false)
	Net.pushAll("Radio", { text = Config.Radio.NightClear })

	-- multiplier: base + completed objectives (max 4) + beds + day machines
	local objectiveBonus = 0
	for _, obj in ipairs(State.data.objectives) do
		if obj.done and objectiveBonus < 4 then objectiveBonus += 1 end
	end
	local bedBonus = 0
	for _, player in ipairs(Players:GetPlayers()) do
		if player:GetAttribute("BedLevel") then
			bedBonus = math.max(bedBonus, player:GetAttribute("BedLevel"))
		end
	end
	local machineBonus = math.min(4, State.data.genset.level >= 4 and (State.data.genset.level - 3) or 0)
	local mult = 1 + objectiveBonus + bedBonus + machineBonus
	mult = math.clamp(mult, 1, math.min(State.data.multiplierCap, Config.Multiplier.Max))

	State.data.day += mult
	State.data.lastMultiplier = mult
	State.data.bloodmoon = math.random() < 0.10
	State.data.phase = "Day"
	DayNight.timer = Config.Day.Length
	DayNight.dawnPending = false

	rollObjectives()
	State.push()
	Net.pushAll("Dawn", {
		day = State.data.day,
		multiplier = mult,
		bloodmoon = State.data.bloodmoon,
	})
	Net.pushAll("Notify", {
		text = "Fajar Hari " .. State.data.day .. " · Multiplier x" .. mult .. (State.data.bloodmoon and " · BLOODMOON MALAM INI" or ""),
		kind = "day",
	})

	if State.data.day >= 100 and not State.data.ending then
		Net.pushAll("Notify", { text = "HARI TERAKHIR DIMULAI. Menuju terminal untuk memilih ending.", kind = "danger" })
	end
end

function DayNight.checkClear()
	if State.data.phase ~= "Night" or DayNight.dawnPending then return end
	if State.data.killed >= State.data.quota and State.data.quota > 0 then
		DayNight.dawnPending = true
		World.clearEnemies()
		task.delay(1.2, DayNight.dawn)
	end
end

-- ------------------------------------------------------------------ update
function DayNight.update(dt)
	local phase = State.data.phase

	if phase == "Day" then
		DayNight.timer -= dt
		-- sun arc
		local t = 1 - math.clamp(DayNight.timer / Config.Day.Length, 0, 1)
		Lighting.ClockTime = 7.2 + t * 10.2
		if DayNight.timer <= Config.Day.DuskWarning and not DayNight.duskWarned then
			DayNight.duskWarned = true
			DayNight.applyDusk()
			Net.pushAll("Notify", { text = "Senja 30 detik. Kembali ke base!", kind = "warn" })
			Net.pushAll("Dusk", { seconds = Config.Day.DuskWarning })
		end
		if DayNight.timer <= 0 then
			DayNight.duskWarned = false
			DayNight.startNight()
		end
	elseif phase == "Night" then
		DayNight.waveTimer -= dt
		if DayNight.spawned < State.data.quota and DayNight.waveTimer <= 0 then
			local alive = Enemy.count()
			local room = math.min(Config.World.MaxEnemies - alive, 14)
			if room > 0 then
				local batch = math.min(room, math.max(2, math.floor(State.data.quota / 8)))
				State.data.wave += 1
				local positions = World.ringPositions(batch, 95, 230)
				local pool = enemyPool(State.data.day)
				for i = 1, batch do
					if DayNight.spawned >= State.data.quota then break end
					local enemyId = Util.pickWeighted(pool)
					Enemy.spawn(enemyId, positions[i] or positions[1])
					DayNight.spawned += 1
				end
				Net.pushAll("Wave", { wave = State.data.wave, spawned = DayNight.spawned, quota = State.data.quota })
			end
			DayNight.waveTimer = 4.5
		end
		-- push remaining marker when <= 5
		local remaining = State.data.quota - State.data.killed
		if remaining <= 5 and remaining > 0 and not DayNight.lowWarned then
			DayNight.lowWarned = true
			Net.pushAll("Notify", { text = "Sisa " .. remaining .. " musuh ditandai di kompas.", kind = "warn" })
		end
		DayNight.checkClear()
	end
end

-- count kills from Enemy module
Enemy.onKilled = function(model, def, pos)
	if State.data.phase == "Night" then
		State.addKill(1)
		DayNight.checkClear()
	end
end

return DayNight
