-- Tent signs, floor strips and tarp walls, drawn on each client from the party snapshot so
-- they show in the player's language and count down smoothly.
--   white = empty, amber = open, blue = friends only, red = full, green = leaving
-- The walls come down, solid for this player's character only, around a tent this player
-- may not join (full, friends of the host only, removed by the host, leaving). Characters
-- are simulated by their own client, so a client-side CanCollide is enough; the server
-- still moves anyone who gets in anyway back out.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Lang = require(script.Parent.Lang)

local Tents = {}

local C = Color3.fromRGB
local COLORS = {
	idle = C(210, 210, 220),
	open = C(255, 176, 70),
	friends = C(120, 180, 255),
	full = C(205, 62, 52),
	leaving = C(110, 200, 120),
}
local REASONS = {
	full = "PENUH",
	friends = "KHUSUS TEMAN HOST",
	removed = "KAMU DIKELUARKAN",
	leaving = "SEDANG BERANGKAT",
}

local player = Players.LocalPlayer
local snapshot: { any } = {}
local shownSecond: { [number]: number } = {}
local lowered: { [number]: string | false } = {}

local function tent(id: number): Model?
	local lobby = Workspace:FindFirstChild("Lobby")
	local folder = lobby and lobby:FindFirstChild("Tenda")
	return folder and folder:FindFirstChild("Tenda" .. id) :: Model?
end

local function hostName(party: any): string
	for _, m in party.members do
		if m.id == party.host then
			return m.name
		end
	end
	return "?"
end

function Tents.accessText(access: string): string
	return Lang.t(if access == "teman" then "Teman saja" else "Publik")
end

-- Seconds left before the party leaves, rounded up.
function Tents.secondsLeft(party: any): number
	return math.max(0, math.ceil(party.startAt - Workspace:GetServerTimeNow()))
end

-------------------------------------------------------------------------------------------
-- Signs
-------------------------------------------------------------------------------------------
local function draw(party: any)
	local model = tent(party.id)
	local board = model and model:FindFirstChild("Papan")
	local gui = board and board:FindFirstChild("Papan")
	if not model or not gui then
		return
	end
	local count = #party.members
	local full = count >= party.max
	local status, info, color
	if party.state == "idle" then
		status = Lang.t("MASUK UNTUK BUAT PARTY")
		info = Lang.t("1–4 pemain")
		color = COLORS.idle
	else
		info = string.format("%d/%d · %s · %s", count, party.max, Tents.accessText(party.access), Lang.t("Host: %s", hostName(party)))
		if party.state == "teleport" then
			status = Lang.t("BERANGKAT...")
			color = COLORS.leaving
		else
			status = Lang.t("BERANGKAT %d", Tents.secondsLeft(party))
			if full then
				status = Lang.t("PENUH") .. " · " .. status
			end
			color = if full then COLORS.full elseif party.access == "teman" then COLORS.friends else COLORS.open
		end
	end
	(gui :: any).Judul.Text = Lang.t("PARTY %d", party.id);
	(gui :: any).Status.Text = status;
	(gui :: any).Info.Text = info
	local strips = model:FindFirstChild("Garis")
	if strips then
		for _, s in strips:GetChildren() do
			if s:IsA("BasePart") and s.Color ~= color then
				s.Color = color
			end
		end
	end
end

-------------------------------------------------------------------------------------------
-- Walls
-------------------------------------------------------------------------------------------
-- hostId -> { value = boolean?, at = os.clock() }; nil value = still asking
local friends: { [number]: { value: boolean?, at: number } } = {}

local function friendWith(hostId: number): boolean?
	local entry = friends[hostId]
	if entry and (entry.value == nil or os.clock() - entry.at < 60) then
		return entry.value
	end
	local pending = { value = nil :: boolean?, at = os.clock() }
	friends[hostId] = pending
	task.spawn(function()
		local ok, result = pcall(player.IsFriendsWith, player, hostId)
		pending.value = ok and result == true
		pending.at = os.clock()
	end)
	return nil
end

-- Why this player may not walk into the party's tent, or nil when they may.
function Tents.blocked(party: any): string?
	if party.state == "idle" then
		return nil
	end
	for _, m in party.members do
		if m.id == player.UserId then
			return nil
		end
	end
	if party.state == "teleport" then
		return "leaving"
	elseif table.find(party.removed or {}, player.UserId) then
		return "removed"
	elseif #party.members >= party.max then
		return "full"
	elseif party.access == "teman" and friendWith(party.host) ~= true then
		return "friends" -- also while the answer is on its way
	end
	return nil
end

-- Is the local character within `margin` studs of the tent's floor?
function Tents.standingIn(id: number, margin: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	local c = Config.TENTS[id]
	local half = Config.TENT_SIZE / 2 + margin
	local p = root.Position
	return math.abs(p.X - c.X) <= half and math.abs(p.Z - c.Z) <= half
end

local function setWalls(id: number, reason: string | false)
	local model = tent(id)
	local walls = model and model:FindFirstChild("Dinding")
	if not walls then
		return
	end
	local down = reason ~= false
	local info = TweenInfo.new(Config.WALL_TWEEN, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, wall in walls:GetChildren() do
		if wall:IsA("BasePart") then
			local size = wall:GetAttribute(if down then "DownSize" else "UpSize")
			local pos = wall:GetAttribute(if down then "DownPos" else "UpPos")
			if typeof(size) == "Vector3" and typeof(pos) == "Vector3" then
				wall.CanCollide = down
				TweenService:Create(wall, info, {
					Size = size,
					CFrame = CFrame.new(pos),
					Transparency = if down then Config.WALL_TRANSPARENCY else 0,
				}):Play()
			end
		end
	end
	local front = walls:FindFirstChild("Depan")
	local gui = front and front:FindFirstChild("Alasan") :: SurfaceGui?
	if gui then
		gui.Enabled = down
		local label = gui:FindFirstChild("Text") :: TextLabel?
		if label and down then
			label.Text = Lang.t(REASONS[reason :: string] or "")
		end
	end
end

local function updateWalls()
	for _, party in snapshot do
		local reason: string | false = Tents.blocked(party) or false
		-- never close a tent around someone still standing in it (the server moves them out)
		if reason and Tents.standingIn(party.id, 0.6) then
			reason = false
		end
		if lowered[party.id] ~= reason then
			lowered[party.id] = reason
			setWalls(party.id, reason)
		end
	end
end

-------------------------------------------------------------------------------------------
function Tents.set(parties: { any })
	snapshot = parties
	for _, party in parties do
		draw(party)
		shownSecond[party.id] = if party.state == "open" then Tents.secondsLeft(party) else -1
	end
	updateWalls()
end

-- Called every frame: countdowns, friend answers arriving, walking out of a tent.
function Tents.step()
	for _, party in snapshot do
		if party.state == "open" then
			local s = Tents.secondsLeft(party)
			if s ~= shownSecond[party.id] then
				shownSecond[party.id] = s
				draw(party)
			end
		end
	end
	updateWalls()
end

return Tents
