-- The four party tents. In an empty tent, BUAT PARTY (with the chosen size and access)
-- makes you its host; walking into a tent with a party joins it when there is room (and,
-- for "teman", when you are friends with the host). Walking out leaves. The host sets the size (1-4) and access and can
-- remove members. A party leaves on its own: 30 seconds after it was made, or 5 seconds
-- once it is full, the whole party is teleported together into one reserved server of
-- the game place. The tarp walls stop players who may not join (Client.Tents); the
-- server still moves anyone who gets in anyway back out.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)

local Parties = {}

export type Party = {
	id: number,
	state: string, -- "idle" | "open" (counting down) | "teleport"
	host: Player?,
	members: { Player }, -- the host is always members[1]
	max: number,
	access: string,
	waitUntil: number, -- Workspace:GetServerTimeNow() when the long countdown ends
	fullSince: number, -- when the party filled up, 0 while it has room
	startAt: number, -- when it leaves: waitUntil, or sooner once full
	launchedAt: number,
	removed: { [number]: boolean }, -- UserIds the host removed; reset with the party
}

local parties: { Party } = {}
local partyOf: { [Player]: Party } = {}
local lastNotice: { [Player]: number } = {}
local lastAction: { [Player]: number } = {}
-- when a player was last moved out of a tent: they are not let in again for a moment,
-- in case their client still reports the old position
local pushedAt: { [Player]: number } = {}
local PUSH_GRACE = 1
-- "<player>:<host>" -> { value = boolean?, at = os.clock() }; nil value = still asking
local friendCache: { [string]: { value: boolean?, at: number } } = {}
local FRIEND_CACHE_SECONDS = 60

local syncEvent: RemoteEvent
local noticeEvent: RemoteEvent

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function isPlayer(p: any): boolean
	return typeof(p) == "Instance" and p:IsA("Player")
end

-- Sends one player a message: a format string (translated on the client) and its args.
function Parties.notify(player: Player, message: string, ...: any)
	if isPlayer(player) and player.Parent then
		noticeEvent:FireClient(player, message, ...)
	end
end

local function notifyParty(party: Party, message: string, ...: any)
	for _, member in party.members do
		Parties.notify(member, message, ...)
	end
end

local function reset(party: Party)
	party.state = "idle"
	party.host = nil
	party.members = {}
	party.max = Config.MAX_PARTY
	party.access = Config.ACCESS[1]
	party.waitUntil = 0
	party.fullSince = 0
	party.startAt = 0
	party.launchedAt = 0
	party.removed = {}
end

-- Sets when an open party leaves, after its members or size changed.
local function retime(party: Party)
	if party.state ~= "open" then
		return
	end
	local full = #party.members >= party.max
	if full and party.fullSince == 0 then
		party.fullSince = now()
		if party.waitUntil - party.fullSince > Config.COUNTDOWN_FULL then
			notifyParty(party, "Party penuh! Berangkat dalam %d detik.", Config.COUNTDOWN_FULL)
		end
	elseif not full then
		party.fullSince = 0
	end
	party.startAt = if full then math.min(party.waitUntil, party.fullSince + Config.COUNTDOWN_FULL) else party.waitUntil
end

-- (Re)starts the long countdown of an open party.
local function open(party: Party)
	party.state = "open"
	party.waitUntil = now() + Config.COUNTDOWN_WAIT
	party.fullSince = 0
	retime(party)
end

function Parties.snapshot(): { any }
	local out = {}
	for _, party in parties do
		local members = {}
		for _, m in party.members do
			table.insert(members, { id = m.UserId, name = m.DisplayName, user = m.Name })
		end
		local removed = {}
		for id in party.removed do
			table.insert(removed, id)
		end
		table.insert(out, {
			id = party.id,
			state = party.state,
			host = if party.host then party.host.UserId else 0,
			members = members,
			max = party.max,
			access = party.access,
			startAt = party.startAt,
			removed = removed,
		})
	end
	return out
end

local function sync()
	syncEvent:FireAllClients(Parties.snapshot())
end

-------------------------------------------------------------------------------------------
-- Tent geometry
-------------------------------------------------------------------------------------------
local function rootOf(player: Player): BasePart?
	local character = if isPlayer(player) then player.Character else nil
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function Parties.inside(id: number, position: Vector3, margin: number): boolean
	local c = Config.TENTS[id]
	local half = Config.TENT_SIZE / 2 + margin
	return math.abs(position.X - c.X) <= half and math.abs(position.Z - c.Z) <= half and position.Y < c.Y + 20
end

-- Moves a character out in front of a tent, facing the spawn.
local function pushOut(player: Player, id: number)
	local root = rootOf(player)
	if not root then
		return
	end
	local c = Config.TENTS[id]
	local spot = Vector3.new(c.X + (math.random() - 0.5) * 4, c.Y + 3.2, c.Z - Config.TENT_SIZE / 2 - 5)
	local character = root.Parent :: Model
	character:PivotTo(CFrame.lookAt(spot, spot - Vector3.new(0, 0, 1)))
	pushedAt[player] = os.clock()
end

local function refuse(player: Player, id: number, message: string, ...: any)
	pushOut(player, id)
	local t = os.clock()
	if not lastNotice[player] or t - lastNotice[player] > 1.5 then
		lastNotice[player] = t
		Parties.notify(player, message, ...)
	end
end

-------------------------------------------------------------------------------------------
-- Friends (IsFriendsWith is a web call: cached and asked in the background)
-------------------------------------------------------------------------------------------
-- Tests may replace this with a function that answers at once.
Parties.askFriend = function(player: Player, host: Player): boolean
	return player:IsFriendsWith(host.UserId)
end

-- true / false, or nil while the answer is still on its way.
local function friendVerdict(player: Player, host: Player): boolean?
	local key = player.UserId .. ":" .. host.UserId
	local entry = friendCache[key]
	if entry and (entry.value == nil or os.clock() - entry.at < FRIEND_CACHE_SECONDS) then
		return entry.value
	end
	local pending = { value = nil :: boolean?, at = os.clock() }
	friendCache[key] = pending
	task.spawn(function()
		local ok, result = pcall(Parties.askFriend, player, host)
		pending.value = ok and result == true
		pending.at = os.clock()
		if not ok then
			warn("[Lobby] IsFriendsWith failed:", result)
		end
	end)
	return nil
end

-------------------------------------------------------------------------------------------
-- Joining and leaving
-------------------------------------------------------------------------------------------
function Parties.get(id: number): Party?
	return parties[id]
end

function Parties.partyOf(player: Player): Party?
	return partyOf[player]
end

local function join(player: Player, party: Party)
	table.insert(party.members, player)
	partyOf[player] = party
	if #party.members == 1 then
		party.host = player
		open(party)
		Parties.notify(player, "Kamu host Party %d. Berangkat otomatis dalam %d detik.", party.id, Config.COUNTDOWN_WAIT)
	else
		notifyParty(party, "%s bergabung ke party.", player.DisplayName)
		retime(party)
	end
	sync()
end

-- BUAT PARTY: a player standing in empty tent `id` makes a party there.
function Parties.create(player: Player, id: any, max: any, access: any)
	local party = if type(id) == "number" then parties[id] else nil
	if not party or party.state ~= "idle" or partyOf[player] then
		return
	end
	if type(max) ~= "number" or not table.find(Config.ACCESS, access) then
		return
	end
	max = math.floor(max)
	if max < 1 or max > Config.MAX_PARTY then
		return
	end
	-- stand-ins in Studio tests have no character
	if isPlayer(player) then
		local root = rootOf(player)
		if not root or not Parties.inside(id, root.Position, Config.EXIT_MARGIN) then
			return
		end
	end
	party.max = max
	party.access = access
	join(player, party)
	-- Everyone else who stood in the empty tent is moved out, so nobody ends up in a party
	-- they did not choose; they may walk back in to join it.
	for _, other in Players:GetPlayers() do
		local root = if other ~= player and not partyOf[other] then rootOf(other) else nil
		if root and Parties.inside(id, root.Position, Config.EXIT_MARGIN) then
			pushOut(other, id)
			Parties.notify(other, "%s membuat party di tenda ini.", player.DisplayName)
		end
	end
end

-- A player stands inside tent `id` and is not in a party yet. An empty tent waits for
-- BUAT PARTY.
function Parties.enter(player: Player, id: number)
	local party = parties[id]
	if not party or partyOf[player] or party.state == "idle" then
		return
	end
	if party.state == "teleport" then
		return refuse(player, id, "Party ini sedang berangkat.")
	elseif party.removed[player.UserId] then
		return refuse(player, id, "Kamu dikeluarkan dari party ini oleh host.")
	elseif #party.members >= party.max then
		return refuse(player, id, "Party %d penuh (%d/%d).", id, #party.members, party.max)
	elseif party.access == "teman" and party.host then
		local verdict = friendVerdict(player, party.host)
		if verdict == nil then
			return -- asked again on the next tick
		elseif not verdict then
			return refuse(player, id, "Party ini khusus teman %s.", party.host.DisplayName)
		end
	end
	join(player, party)
end

-- `reason`: "walk" (left the tent), "button" (KELUAR), "removed" (by the host),
-- "disband", "gone" (left the game).
function Parties.leave(player: Player, reason: string?)
	local party = partyOf[player]
	if not party then
		return
	end
	partyOf[player] = nil
	local index = table.find(party.members, player)
	if index then
		table.remove(party.members, index)
	end
	if #party.members == 0 then
		reset(party)
		sync()
		return
	end
	if party.host == player then
		party.host = party.members[1]
		notifyParty(party, "%s keluar. %s sekarang host.", player.DisplayName, (party.host :: Player).DisplayName)
	elseif reason == "removed" then
		notifyParty(party, "%s dikeluarkan dari party.", player.DisplayName)
	elseif reason ~= "disband" then
		notifyParty(party, "%s keluar dari party.", player.DisplayName)
	end
	retime(party)
	sync()
end

-------------------------------------------------------------------------------------------
-- Teleport
-------------------------------------------------------------------------------------------
local function reopen(party: Party)
	if party.state == "teleport" then
		open(party)
		sync()
	end
end

local function launch(party: Party)
	local travellers = {}
	for _, m in party.members do
		if isPlayer(m) and m.Parent then
			table.insert(travellers, m)
		end
	end
	if #travellers == 0 then
		-- only stand-ins (Studio tests) are left: start over
		open(party)
		sync()
		return
	end
	party.state = "teleport"
	party.launchedAt = os.clock()
	sync()
	notifyParty(party, "Berangkat ke KM 13...")

	local data = {
		party = {
			host = if party.host then party.host.UserId else 0,
			size = #travellers,
			access = party.access,
			from = game.PlaceId,
		},
	}

	task.spawn(function()
		if RunService:IsStudio() then
			-- Studio cannot teleport; show what would have left and reopen the party.
			task.wait(1.5)
			notifyParty(party, "Studio tidak bisa teleport. Party %d siap: %d pemain ke place %d.", party.id, #travellers, Config.GAME_PLACE_ID)
			reopen(party)
			return
		end
		local ok, err = pcall(function()
			local options = Instance.new("TeleportOptions")
			options.ShouldReserveServer = true
			options:SetTeleportData(data)
			TeleportService:TeleportAsync(Config.GAME_PLACE_ID, travellers, options)
		end)
		if not ok then
			warn("[Lobby] teleport failed:", err)
			notifyParty(party, "Gagal berangkat. Dicoba lagi dalam %d detik.", Config.COUNTDOWN_WAIT)
			reopen(party)
		end
		-- On success the players leave this server and PlayerRemoving clears them.
	end)
end

-------------------------------------------------------------------------------------------
-- Host and member actions (from the client)
-------------------------------------------------------------------------------------------
local ACTIONS: { [string]: (player: Player, party: Party, arg: any) -> () } = {
	SetMax = function(player, party, n)
		if party.host ~= player or party.state ~= "open" or type(n) ~= "number" then
			return
		end
		n = math.floor(n)
		if n < 1 or n > Config.MAX_PARTY then
			return
		end
		if n < #party.members then
			return Parties.notify(player, "Keluarkan pemain dulu: party berisi %d orang.", #party.members)
		end
		party.max = n
		retime(party)
		sync()
	end,
	SetAccess = function(player, party, access)
		if party.host ~= player or party.state ~= "open" or not table.find(Config.ACCESS, access) then
			return
		end
		party.access = access
		sync()
	end,
	Kick = function(player, party, userId)
		if party.host ~= player or party.state ~= "open" or type(userId) ~= "number" then
			return
		end
		for _, m in party.members do
			if m.UserId == userId and m ~= player then
				party.removed[userId] = true
				Parties.leave(m, "removed")
				pushOut(m, party.id)
				Parties.notify(m, "Kamu dikeluarkan dari party oleh host.")
				return
			end
		end
	end,
	Leave = function(player, party)
		if party.state == "teleport" then
			return
		end
		Parties.leave(player, "button")
		pushOut(player, party.id)
	end,
	Disband = function(player, party)
		if party.host ~= player or party.state == "teleport" then
			return
		end
		local members = table.clone(party.members)
		for _, m in members do
			if m ~= player then
				Parties.notify(m, "Host membubarkan party.")
			end
		end
		-- the host (members[1]) goes last, so nobody is promoted on the way out
		for i = #members, 1, -1 do
			Parties.leave(members[i], "disband")
			pushOut(members[i], party.id)
		end
	end,
}

function Parties.action(player: Player, name: any, arg: any)
	if type(name) ~= "string" then
		return
	end
	local t = os.clock()
	if lastAction[player] and t - lastAction[player] < 0.15 then
		return
	end
	if name == "Create" then
		lastAction[player] = t
		if type(arg) == "table" then
			Parties.create(player, arg.tent, arg.max, arg.access)
		end
		return
	end
	local handler = ACTIONS[name]
	local party = partyOf[player]
	if not handler or not party then
		return
	end
	lastAction[player] = t
	handler(player, party, arg)
end

-------------------------------------------------------------------------------------------
-- The tick: who stands where, countdowns, stuck teleports
-------------------------------------------------------------------------------------------
function Parties.tick()
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		local current = partyOf[player]
		if current then
			if current.state ~= "teleport" and (not root or not Parties.inside(current.id, root.Position, Config.EXIT_MARGIN)) then
				Parties.leave(player, "walk")
			end
		elseif root and not (pushedAt[player] and os.clock() - pushedAt[player] < PUSH_GRACE) then
			for id = 1, #parties do
				if Parties.inside(id, root.Position, 0) then
					Parties.enter(player, id)
					break
				end
			end
		end
	end
	local t = now()
	for _, party in parties do
		if party.state == "open" and t >= party.startAt then
			launch(party)
		elseif party.state == "teleport" and not RunService:IsStudio() and os.clock() - party.launchedAt > Config.TELEPORT_TIMEOUT then
			notifyParty(party, "Gagal berangkat. Dicoba lagi dalam %d detik.", Config.COUNTDOWN_WAIT)
			reopen(party)
		end
	end
end

function Parties.init()
	syncEvent = Net.event("Sync")
	noticeEvent = Net.event("Notice")
	for id = 1, #Config.TENTS do
		local party = { id = id } :: any
		reset(party)
		parties[id] = party
	end

	Net.event("Action").OnServerEvent:Connect(function(player, name, arg)
		local ok, err = pcall(Parties.action, player, name, arg)
		if not ok then
			warn("[Lobby] action", name, err)
		end
	end)
	Net.func("State").OnServerInvoke = function()
		return Parties.snapshot()
	end

	Players.PlayerRemoving:Connect(function(player)
		Parties.leave(player, "gone")
		lastNotice[player] = nil
		lastAction[player] = nil
		pushedAt[player] = nil
	end)

	TeleportService.TeleportInitFailed:Connect(function(player, result, message)
		local party = partyOf[player]
		warn("[Lobby] teleport init failed:", player.Name, result, message)
		if party and party.state == "teleport" then
			notifyParty(party, "Gagal berangkat. Dicoba lagi dalam %d detik.", Config.COUNTDOWN_WAIT)
			reopen(party)
		end
	end)

	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.15 then
			return
		end
		acc = 0
		local ok, err = pcall(Parties.tick)
		if not ok then
			warn("[Lobby] tick:", err)
		end
	end)
end

return Parties
