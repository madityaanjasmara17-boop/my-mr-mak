-- Remotes shared by every plot. One event carries the whole state of a plot,
-- one carries the player's actions, the rest are small signals.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = {}
local folder

local function getFolder()
	if folder and folder.Parent then return folder end
	local existing = ReplicatedStorage:FindFirstChild("MartNet")
	if existing then
		folder = existing
		return folder
	end
	folder = Instance.new("Folder")
	folder.Name = "MartNet"
	folder.Parent = ReplicatedStorage
	return folder
end

local NAMES = { "State", "Action", "Event", "Toast" }

function Net.setup()
	local target = getFolder()
	for _, name in ipairs(NAMES) do
		if not target:FindFirstChild(name) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = target
		end
	end
	return target
end

function Net.get(name)
	local target = getFolder()
	local remote = target:FindFirstChild(name)
	if not remote then
		Net.setup()
		remote = target:FindFirstChild(name)
	end
	return remote
end

return Net
