-- Lobby remotes. The server creates them; clients wait for them.
--   Action (client -> server): party actions (Create, SetMax, SetAccess, Kick, Leave, Disband)
--   Sync   (server -> client): every tent's party, sent whenever one changes
--   Notice (server -> client): a short message for one player (format string + args)
--   State  (RemoteFunction): the current snapshot, for a client that just started

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}

local EVENTS = { "Action", "Sync", "Notice" }
local FUNCTIONS = { "State" }

local folder: Folder? = nil

local function getFolder(): Folder
	if folder then
		return folder
	end
	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild("LobbyRemotes")
		if existing then
			existing:Destroy()
		end
		local created = Instance.new("Folder")
		created.Name = "LobbyRemotes"
		for _, name in EVENTS do
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = created
		end
		for _, name in FUNCTIONS do
			local remote = Instance.new("RemoteFunction")
			remote.Name = name
			remote.Parent = created
		end
		created.Parent = ReplicatedStorage
		folder = created
	else
		folder = ReplicatedStorage:WaitForChild("LobbyRemotes") :: Folder
	end
	return folder :: Folder
end

function Net.event(name: string): RemoteEvent
	return getFolder():WaitForChild(name) :: RemoteEvent
end

function Net.func(name: string): RemoteFunction
	return getFolder():WaitForChild(name) :: RemoteFunction
end

function Net.setup()
	getFolder()
end

return Net
