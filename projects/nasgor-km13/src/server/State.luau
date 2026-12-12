-- The run's shared state plus helpers to talk to the players. One warung per server, played
-- together by a lobby party of 1-4 (`players`, in join order); there is no host, every
-- player is equal. Other server modules read and write these fields; every client receives
-- a snapshot whenever it changes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Notes = require(ReplicatedStorage.Shared.Notes)
local Util = require(ReplicatedStorage.Shared.Util)

local State = {
	players = {} :: { Player },
	actor = nil :: Player?, -- whose intent is being handled (hints go to them)
	phase = "Boot", -- Boot, Intro, Play, Dialog, Summary, Ending
	mode = "Story", -- Story, Lembur
	night = 1,
	clock = 22,
	finish = 28.5,
	paused = false,
	money = 0,
	quota = 0,
	savings = 0,
	marks = 0,
	arrears = 0,
	notes = {} :: { [number]: boolean },
	kindness = 0,
	kindTonight = false,
	tarp = "open", -- open, closing, closed, opening
	safe = true,
	threats = {} :: { [any]: boolean },
	cooking = nil :: any,
	gas = true,
	siege = false,
	fire = 1,
	flags = {} :: { [string]: any },
	stats = { served = 0, lost = 0, wrongServe = 0, closedNormal = 0, score = 0 },
	schedule = nil :: any,
	current = nil :: any, -- customer the player is dealing with
	lastServedKind = nil :: string?,
	dialog = nil :: any,
	seed = 1,
	runId = 0,
	screen = nil :: { name: string, payload: any }?,
	ambience = {} :: { [string]: any },
}

local push = Net.event("Push")
local dirty = true

-- Pushes a player who arrives late is sent again (Game.sync): the last full-screen step and
-- the ambience so far.
local SCREENS = { NightIntro = true, Summary = true, LemburOver = true, Dialog = true }

-- To every player in the warung.
function State.push(name: string, payload: any?)
	if SCREENS[name] then
		State.screen = { name = name, payload = payload }
	elseif name == "Ambience" and type(payload) == "table" then
		for k, v in payload do
			State.ambience[k] = v
		end
	end
	for _, player in State.players do
		if player.Parent then
			push:FireClient(player, name, payload)
		end
	end
end

function State.pushTo(player: Player?, name: string, payload: any?)
	if player and player.Parent then
		push:FireClient(player, name, payload)
	end
end

function State.isMember(player: Player?): boolean
	return player ~= nil and table.find(State.players, player) ~= nil
end

function State.solo(): boolean
	return #State.players <= 1
end

function State.dirty()
	dirty = true
end

function State.noteCount(): number
	return Util.count(State.notes)
end

function State.noteList(): { number }
	local list = {}
	for n, owned in State.notes do
		if owned then
			table.insert(list, n)
		end
	end
	table.sort(list)
	return list
end

function State.snapshot()
	local current = State.current
	local customer = nil
	if current and current.state == "Counter" then
		customer = {
			id = current.id,
			name = current.name,
			text = current.orderText,
			order = current.order,
			free = current.order.free == true,
			asked = current.asked,
			model = current.model,
			side = current.side == true,
		}
	end
	return {
		phase = State.phase,
		mode = State.mode,
		night = State.night,
		clock = State.clock,
		finish = State.finish,
		money = State.money,
		quota = State.quota,
		savings = State.savings,
		marks = State.marks,
		arrears = State.arrears,
		notes = State.noteList(),
		noteCount = State.noteCount(),
		kindness = State.kindness,
		tarp = State.tarp,
		safe = State.safe,
		cooking = State.cooking ~= nil,
		gas = State.gas,
		siege = State.siege,
		fire = State.fire,
		customer = customer,
		rules = Notes.rulesFor(State.notes),
		score = State.stats.score,
		paused = State.paused,
		players = #State.players,
	}
end

function State.flush(force: boolean?)
	if dirty or force then
		dirty = false
		State.push("State", State.snapshot())
	end
end

function State.caption(text: string, kind: string?)
	State.push("Caption", { text = text, kind = kind or "sfx" })
end

-- A hint answering a player's own action goes to that player only.
function State.hint(text: string, seconds: number?)
	local payload = { text = text, seconds = seconds or 6 }
	if State.actor then
		State.pushTo(State.actor, "Hint", payload)
	else
		State.push("Hint", payload)
	end
end

function State.sfx(name: string, pos: Vector3?, opts: { [string]: any }?)
	local payload = { name = name, pos = pos }
	if opts then
		for k, v in opts do
			payload[k] = v
		end
	end
	State.push("Sfx", payload)
end

-- A player's character: the given one, else the acting player, else the first player.
function State.character(player: Player?): Model?
	local p = player or State.actor or State.players[1]
	return p and p.Character
end

function State.playerPos(player: Player?): Vector3?
	local char = State.character(player)
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root and root.Position
end

-- Who an anomaly copies (kembaran, the twin by the road): the player cooking, else the one
-- standing nearest the cart's cooking spot, else the first player.
function State.target(): Player?
	if State.cooking and State.cooking.player and State.cooking.player.Parent then
		return State.cooking.player
	end
	local best, bestDist = State.players[1], math.huge
	for _, p in State.players do
		local pos = State.playerPos(p)
		if pos and Config.atCart(pos) then
			local d = (pos - Config.POS.player).Magnitude
			if d < bestDist then
				best, bestDist = p, d
			end
		end
	end
	return best
end

return State
