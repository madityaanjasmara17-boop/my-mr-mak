-- The crew: every player in this server with their run state (slot, status, bag, hands,
-- tools, flashlight, lungs ...) and the push helpers that send it to the clients.
--
-- status: "gudang" (between nights), "alive", "hidden", "caught" (being taken), "arwah" (lost for the
-- night), "cab" (seated in the pick-up), "away" (left or not part of the night)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Items = require(ReplicatedStorage.Shared.Items)
local Tools = require(ReplicatedStorage.Shared.Tools)

local Crew = {}

Crew.members = {} :: { [Player]: any }

local push = Net.event("Push")

function Crew.add(player: Player): any
	if Crew.members[player] then
		return Crew.members[player]
	end
	local used = {}
	for _, s in Crew.members do
		used[s.slot] = true
	end
	local slot = 1
	while used[slot] do
		slot += 1
	end
	local state = {
		player = player,
		slot = slot,
		color = Config.CREW_COLORS[((slot - 1) % #Config.CREW_COLORS) + 1],
		status = "gudang",
		bag = {},
		hands = nil,
		carry = nil,
		tools = {},
		battery = 180,
		batteryMax = 180,
		light = false,
		strong = false,
		lungs = Config.BREATH_MAX,
		holding = false,
		hide = nil,
		knockAt = 0,
		look = Vector3.new(0, 0, -1),
		lastNoise = nil,
		stillSince = os.clock(),
		lastPos = nil,
		holds = {},
		ready = false,
		vote = nil,
		repNight = 0,
		lostNight = false,
		cause = nil,
	}
	Crew.members[player] = state
	player:SetAttribute("Slot", slot)
	return state
end

function Crew.remove(player: Player)
	Crew.members[player] = nil
end

function Crew.get(player: Player): any
	return Crew.members[player]
end

function Crew.list(): { any }
	local out = {}
	for _, s in Crew.members do
		if s.player.Parent then
			table.insert(out, s)
		end
	end
	table.sort(out, function(a, b)
		return a.slot < b.slot
	end)
	return out
end

function Crew.count(): number
	return #Crew.list()
end

-- Players still playing the night (not lost, not being caught).
function Crew.living(): { any }
	local out = {}
	for _, s in Crew.list() do
		if s.status == "alive" or s.status == "hidden" or s.status == "cab" then
			table.insert(out, s)
		end
	end
	return out
end

function Crew.inNight(s: any): boolean
	return s.status == "alive" or s.status == "hidden" or s.status == "cab" or s.status == "caught" or s.status == "arwah"
end

function Crew.push(player: Player, kind: string, data: any?)
	if player.Parent then
		push:FireClient(player, kind, data)
	end
end

function Crew.pushAll(kind: string, data: any?)
	for _, s in Crew.list() do
		push:FireClient(s.player, kind, data)
	end
end

-- A sound cue every client plays (with its caption) at a position or on an instance.
function Crew.cue(name: string, where: any, extra: any?)
	local data = extra or {}
	data.n = name
	if typeof(where) == "Vector3" then
		data.p = where
	elseif typeof(where) == "Instance" then
		data.i = where
	end
	Crew.pushAll("Cue", data)
end

function Crew.toast(player: Player?, text: string, tone: string?)
	if player then
		Crew.push(player, "Toast", { text = text, tone = tone })
	else
		Crew.pushAll("Toast", { text = text, tone = tone })
	end
end

local function itemView(rec: any): any
	if not rec then
		return nil
	end
	local def = Items.byId[rec.id]
	return {
		uid = rec.uid,
		id = rec.id,
		name = def.name,
		class = def.class,
		cracks = rec.cracks,
		checked = rec.checked, -- revealed by the magnifier: "Bersih" / "Palsu" / "Berpenghuni"
		wrapped = rec.wrapped,
	}
end
Crew.itemView = itemView

function Crew.toolCount(s: any, id: string): number
	for _, t in s.tools do
		if t.id == id then
			return t.uses or 1
		end
	end
	return 0
end

function Crew.hasTool(s: any, id: string): any
	for _, t in s.tools do
		if t.id == id and (t.uses == nil or t.uses > 0) then
			return t
		end
	end
	return nil
end

function Crew.useTool(s: any, id: string): boolean
	for i, t in s.tools do
		if t.id == id and (t.uses == nil or t.uses > 0) then
			if t.uses then
				t.uses -= 1
				if t.uses <= 0 then
					table.remove(s.tools, i)
				end
			end
			return true
		end
	end
	return false
end

-- Personal snapshot for the HUD.
function Crew.pushSelf(s: any)
	local bag = {}
	for _, rec in s.bag do
		table.insert(bag, itemView(rec))
	end
	local tools = {}
	for _, t in s.tools do
		local def = Tools.byId[t.id]
		table.insert(tools, { id = t.id, uses = t.uses, name = def and def.name, icon = def and def.icon })
	end
	Crew.push(s.player, "Self", {
		slot = s.slot,
		color = s.color,
		status = s.status,
		bag = bag,
		hands = itemView(s.hands),
		carry = s.carry,
		tools = tools,
		battery = s.battery,
		batteryMax = s.batteryMax,
		light = s.light,
		strong = s.strong,
		lungs = s.lungs,
		holding = s.holding,
		hidden = s.hide ~= nil,
		hideType = s.hide and s.hide:GetAttribute("HideType"),
		noRun = s.hands ~= nil or s.carry ~= nil,
		speedCap = s.speedCap,
	})
end

function Crew.resetNight(s: any)
	s.bag = {}
	s.hands = nil
	s.carry = nil
	s.light = false
	s.strong = Crew.hasTool(s, "SenterKuat") ~= nil
	s.batteryMax = if s.strong then 120 else 180
	s.battery = s.batteryMax
	s.lungs = Config.BREATH_MAX
	s.holding = false
	s.hide = nil
	s.knockAt = 0
	s.lastNoise = nil
	s.speedCap = nil
	s.lostNight = false
	s.cause = nil
	s.holds = {}
	s.charmUsed = false
end

function Crew.playerFromCharacter(model: Instance?): Player?
	if not model then
		return nil
	end
	return Players:GetPlayerFromCharacter(model)
end

return Crew
