-- The lobby (GDD 13 "Lobby"): in a public server the place is the yard of Balai Lelang
-- Sentosa with four party trucks. Walking into a truck's marked bay joins its crew (the
-- first player is the host). The host sets the crew size (1-4) and access (publik / teman).
-- A crew leaves 30 s after it forms, or 5 s once full: everyone is teleported together into
-- one new reserved server of this place, where the campaign runs.
-- In Studio (which cannot teleport) the crew starts the campaign in this server instead.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Crew = require(script.Parent.Crew)

local Lobby = {}

local ctx: any = nil
local WAIT = 30
local WAIT_FULL = 5

Lobby.active = false
Lobby.bays = {} :: { [number]: any }

function Lobby.init(c: any)
	ctx = c
end

-- A public server is a lobby; a reserved server (or Studio by default) runs the game.
function Lobby.isLobby(): boolean
	if RunService:IsStudio() then
		return Config.LOBBY_IN_STUDIO == true
	end
	return game.PrivateServerId == ""
end

local function yard(): Instance?
	local root = Workspace:FindFirstChild("RumahSitaan")
	local g = root and root:FindFirstChild("Gudang")
	return g and g:FindFirstChild("Halaman")
end

local function zone(i: number): BasePart?
	local y = yard()
	local bays = y and y:FindFirstChild("Bays")
	return bays and bays:FindFirstChild("Zona" .. i) :: BasePart?
end

local function inside(part: BasePart, pos: Vector3): boolean
	local rel = part.CFrame:PointToObjectSpace(pos)
	local h = part.Size / 2
	return math.abs(rel.X) <= h.X and math.abs(rel.Y) <= h.Y + 2 and math.abs(rel.Z) <= h.Z
end

local function updateSign(i: number)
	local y = yard()
	local bays = y and y:FindFirstChild("Bays")
	local sign = bays and bays:FindFirstChild("PapanParty" .. i)
	local gui = sign and sign:FindFirstChildWhichIsA("SurfaceGui")
	local label = gui and gui:FindFirstChild("Text")
	if not label then
		return
	end
	local b = Lobby.bays[i]
	if not b or #b.members == 0 then
		label.Text = "KRU " .. i .. "\nKosong — masuk ke kotak kuning"
		return
	end
	local left = if b.leaveAt then math.max(0, math.ceil(b.leaveAt - os.clock())) else nil
	label.Text = string.format("KRU %d · %s\n%d/%d · %s%s", i, b.host.DisplayName, #b.members, b.size, if b.access == "teman" then "teman" else "publik",
		if left then "\nberangkat " .. left .. " dtk" else "")
end

local function snapshot(player: Player): any
	local mine = nil
	for i, b in Lobby.bays do
		if table.find(b.members, player) then
			mine = i
		end
	end
	local out = {}
	for i = 1, 4 do
		local b = Lobby.bays[i]
		local names = {}
		if b then
			for _, m in b.members do
				table.insert(names, m.DisplayName)
			end
		end
		out[i] = b and {
			host = b.host.DisplayName,
			hostIsMe = b.host == player,
			size = b.size,
			access = b.access,
			members = names,
			left = if b.leaveAt then math.max(0, b.leaveAt - os.clock()) else nil,
		} or nil
	end
	return { bays = out, mine = mine }
end

local function pushAll()
	for _, p in Players:GetPlayers() do
		Crew.push(p, "Lobby", snapshot(p))
	end
	for i = 1, 4 do
		updateSign(i)
	end
end

local function canJoin(b: any, player: Player): (boolean, string?)
	if #b.members >= b.size then
		return false, "Kru ini sudah penuh."
	end
	if b.leaving then
		return false, "Kru ini sedang berangkat."
	end
	if b.access == "teman" and b.host ~= player then
		local ok, friends = pcall(player.IsFriendsWith, player, b.host.UserId)
		if not ok or not friends then
			return false, "Kru ini hanya untuk teman " .. b.host.DisplayName .. "."
		end
	end
	return true, nil
end

local function leave(player: Player)
	for i, b in Lobby.bays do
		local idx = table.find(b.members, player)
		if idx then
			table.remove(b.members, idx)
			if #b.members == 0 then
				Lobby.bays[i] = nil
			elseif b.host == player then
				b.host = b.members[1]
				Crew.toast(b.host, "Kamu sekarang host kru " .. i .. ".", "info")
			end
		end
	end
end

local function schedule(b: any)
	local wait = if #b.members >= b.size then WAIT_FULL else WAIT
	local at = os.clock() + wait
	if not b.leaveAt or at < b.leaveAt then
		b.leaveAt = at
	end
end

local function depart(i: number)
	local b = Lobby.bays[i]
	if not b or b.leaving then
		return
	end
	b.leaving = true
	local members = table.clone(b.members)
	for _, p in members do
		Crew.push(p, "Fx", { kind = "fadeOut", text = "Berangkat ke Gudang Lelang..." })
	end
	if RunService:IsStudio() then
		-- Studio cannot teleport: the crew plays here
		Lobby.active = false
		Lobby.bays = {}
		task.delay(1.5, function()
			ctx.Run.startCampaign(members)
		end)
		return
	end
	task.spawn(function()
		local ok, err = pcall(function()
			local code = TeleportService:ReserveServer(game.PlaceId)
			local options = Instance.new("TeleportOptions")
			options.ReservedServerAccessCode = code
			options:SetTeleportData({ party = { host = b.host.UserId, size = b.size, access = b.access } })
			TeleportService:TeleportAsync(game.PlaceId, members, options)
		end)
		if not ok then
			warn("[RumahSitaan] teleport failed:", err)
			for _, p in members do
				Crew.toast(p, "Gagal berangkat: " .. tostring(err) .. ". Mencoba lagi dalam 30 detik.", "bad")
				Crew.push(p, "Fx", { kind = "fadeIn" })
			end
			b.leaving = false
			b.leaveAt = os.clock() + WAIT
			pushAll()
		end
	end)
end

function Lobby.intent(player: Player, action: any, a: any, _b: any)
	local mine = nil
	for i, bay in Lobby.bays do
		if table.find(bay.members, player) then
			mine = i
		end
	end
	local b = mine and Lobby.bays[mine]
	if not b or b.host ~= player then
		return
	end
	if action == "Size" then
		local n = math.clamp(tonumber(a) or b.size, math.max(1, #b.members), Config.MAX_CREW)
		b.size = n
		if #b.members >= b.size then
			schedule(b)
		end
	elseif action == "Access" then
		b.access = if a == "teman" then "teman" else "publik"
	elseif action == "Go" then
		b.leaveAt = os.clock() + 2
	end
	pushAll()
end

function Lobby.start()
	Lobby.active = true
	local points = Workspace.RumahSitaan.Gudang:FindFirstChild("Points")
	local spawn = points and points:FindFirstChild("LobbySpawn") :: BasePart?
	for _, s in Crew.list() do
		s.status = "lobby"
		local char = s.player.Character
		if char and spawn then
			char:PivotTo(spawn.CFrame * CFrame.new((s.slot - 2.5) * 3, 3, 0))
		end
		Crew.push(s.player, "Mode", { mode = "Lobby" })
	end
	task.spawn(function()
		while Lobby.active do
			-- who stands in which bay
			for i = 1, 4 do
				local z = zone(i)
				if z then
					for _, p in Players:GetPlayers() do
						local char = p.Character
						local pos = char and char:GetPivot().Position
						local b = Lobby.bays[i]
						local member = b and table.find(b.members, p)
						if pos and inside(z, pos) then
							if not member then
								local already = false
								for _, other in Lobby.bays do
									if table.find(other.members, p) then
										already = true
									end
								end
								if not already then
									if not b then
										Lobby.bays[i] = { host = p, members = { p }, size = 4, access = "publik", created = os.clock() }
										schedule(Lobby.bays[i])
										Crew.toast(p, "Kamu host kru " .. i .. ". Atur jumlah kru di panel.", "good")
									else
										local ok, why = canJoin(b, p)
										if ok then
											table.insert(b.members, p)
											schedule(b)
										else
											Crew.toast(p, why or "Tidak bisa bergabung.", "warn")
											char:PivotTo(char:GetPivot() * CFrame.new(0, 0, 8))
										end
									end
									pushAll()
								end
							end
						elseif member then
							leave(p)
							pushAll()
						end
					end
				end
			end
			for i, b in Lobby.bays do
				if b.leaveAt and os.clock() >= b.leaveAt then
					depart(i)
				end
			end
			for i = 1, 4 do
				updateSign(i)
			end
			task.wait(0.5)
		end
	end)
	pushAll()
end

function Lobby.playerAdded(player: Player)
	if not Lobby.active then
		return
	end
	local s = Crew.get(player)
	if s then
		s.status = "lobby"
	end
	local points = Workspace.RumahSitaan.Gudang:FindFirstChild("Points")
	local spawn = points and points:FindFirstChild("LobbySpawn") :: BasePart?
	task.defer(function()
		local char = player.Character or player.CharacterAdded:Wait()
		if spawn then
			char:PivotTo(spawn.CFrame * CFrame.new(math.random(-6, 6), 3, 0))
		end
	end)
	Crew.push(player, "Mode", { mode = "Lobby" })
	Crew.push(player, "Lobby", snapshot(player))
end

function Lobby.playerRemoving(player: Player)
	if Lobby.active then
		leave(player)
		pushAll()
	end
end

return Lobby
