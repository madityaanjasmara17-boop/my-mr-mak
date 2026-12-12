-- SULUR server net: one RemoteEvent in, one RemoteEvent out, one RemoteFunction.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = {}

local folder = ReplicatedStorage:FindFirstChild("SulurRemotes")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "SulurRemotes"
	folder.Parent = ReplicatedStorage
end

local function ensure(class, name)
	local inst = folder:FindFirstChild(name)
	if not inst or inst.ClassName ~= class then
		if inst then inst:Destroy() end
		inst = Instance.new(class)
		inst.Name = name
		inst.Parent = folder
	end
	return inst
end

Net.Event = ensure("RemoteEvent", "Event")     -- client -> server
Net.Invoke = ensure("RemoteFunction", "Invoke") -- client -> server query
Net.Signal = ensure("RemoteEvent", "Signal")   -- server -> client

function Net.push(player, kind, data)
	if player and player.Parent then
		Net.Signal:FireClient(player, kind, data)
	end
end

function Net.pushAll(kind, data)
	Net.Signal:FireAllClients(kind, data)
end

function Net.on(action, fn)
	Net.Event.OnServerEvent:Connect(function(player, gotAction, payload)
		if gotAction == action then
			local ok, err = pcall(fn, player, payload or {})
			if not ok then
				warn("[SULUR] action " .. tostring(action) .. " failed: " .. tostring(err))
			end
		end
	end)
end

function Net.onInvoke(name, fn)
	Net.Invoke.OnServerInvoke = function(player, gotName, payload)
		if gotName ~= name then
			return { ok = false, error = "unknown query" }
		end
		local ok, result = pcall(fn, player, payload or {})
		if not ok then
			warn("[SULUR] query " .. tostring(name) .. " failed: " .. tostring(result))
			return { ok = false, error = tostring(result) }
		end
		return result
	end
end

return Net
