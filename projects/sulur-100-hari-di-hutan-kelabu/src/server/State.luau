-- SULUR global run state (one server, shared by all players).
local Net = require(script.Parent.Net)

local State = {}

State.data = {
	day = 1,
	phase = "Day",       -- Dawn | Day | Dusk | Night | Ending
	phaseEnd = 0,        -- os.clock() when the current phase ends (0 = no timer)
	quota = 0,
	killed = 0,
	wave = 0,
	bloodmoon = false,
	nightIndex = 0,
	genset = {
		level = 1,
		hp = 1000,
		maxHp = 1000,
		fuel = 40,
		fuelMax = 100,
		on = false,
	},
	multiplierCap = 11,
	lastMultiplier = 1,
	objectives = {},
	ending = nil,
	tutorialDone = false,
	runSeed = 0,
}

function State.snapshot()
	local d = State.data
	return {
		day = d.day,
		phase = d.phase,
		phaseEnd = d.phaseEnd,
		quota = d.quota,
		killed = d.killed,
		wave = d.wave,
		bloodmoon = d.bloodmoon,
		nightIndex = d.nightIndex,
		genset = d.genset,
		multiplierCap = d.multiplierCap,
		lastMultiplier = d.lastMultiplier,
		objectives = d.objectives,
		ending = d.ending,
		tutorialDone = d.tutorialDone,
		runSeed = d.runSeed,
	}
end

function State.push(player)
	if player then
		Net.push(player, "State", State.snapshot())
	else
		Net.pushAll("State", State.snapshot())
	end
end

function State.setPhase(phase, seconds)
	State.data.phase = phase
	State.data.phaseEnd = seconds and (os.clock() + seconds) or 0
	State.push()
end

function State.setGenset(partial)
	for k, v in pairs(partial) do
		State.data.genset[k] = v
	end
	Net.pushAll("Genset", State.data.genset)
	State.push()
end

function State.addKill(n)
	State.data.killed = math.min(State.data.quota, State.data.killed + (n or 1))
	Net.pushAll("Quota", { killed = State.data.killed, quota = State.data.quota })
end

function State.setObjectives(list)
	State.data.objectives = list
	Net.pushAll("Objectives", list)
end

function State.objectiveProgress(id, amount)
	for _, obj in ipairs(State.data.objectives) do
		if obj.id == id and not obj.done then
			obj.progress = math.min(obj.goal, (obj.progress or 0) + amount)
			if obj.progress >= obj.goal then
				obj.done = true
				Net.pushAll("ObjectiveDone", { id = obj.id, text = obj.text })
			end
		end
	end
	Net.pushAll("Objectives", State.data.objectives)
end

return State
