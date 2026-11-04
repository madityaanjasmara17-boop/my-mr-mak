-- STUDIO_ONLY_ADMIN_PANEL
-- Studio-only admin panel, server side. Never publish this script: the release gate
-- removes everything tagged StudioOnly. If it ever reaches a live server anyway, it
-- removes itself before creating anything.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	for _, item in CollectionService:GetTagged("StudioOnly") do
		if item ~= script then
			item:Destroy()
		end
	end
	script:Destroy()
	return
end

local Commands = require(script.Parent:WaitForChild("AdminCommands"))

local byId = {}
local list = {}
for _, command in Commands do
	byId[command.id] = command
	table.insert(list, { id = command.id, label = command.label, group = command.group, input = command.input })
end

-- Exists only in a running Studio test, so a live server never has this remote.
local remote = Instance.new("RemoteFunction")
remote.Name = "StudioAdminRemote"
CollectionService:AddTag(remote, "StudioOnly")
remote.OnServerInvoke = function(player, action, id, value)
	if action == "list" then
		return list
	end
	local command = byId[id]
	if not command then
		return false, `Unknown command: {tostring(id)}`
	end
	local ok, message = pcall(command.run, player, value)
	return ok, if ok then (message or "Done") else tostring(message)
end
remote.Parent = ReplicatedStorage
