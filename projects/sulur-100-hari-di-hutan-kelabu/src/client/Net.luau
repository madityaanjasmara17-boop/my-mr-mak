-- SULUR client net wrapper.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("SulurRemotes")
local Net = {}

Net.event = remotes:WaitForChild("Event")
Net.signal = remotes:WaitForChild("Signal")
Net.invoke = remotes:WaitForChild("Invoke")

function Net.send(action, payload)
	Net.event:FireServer(action, payload)
end

function Net.on(kind, fn)
	Net.signal.OnClientEvent:Connect(function(got, data)
		if got == kind then
			local ok, err = pcall(fn, data)
			if not ok then
				warn("[SULUR] client handler " .. tostring(kind) .. " failed: " .. tostring(err))
			end
		end
	end)
end

function Net.call(name, payload)
	local ok, result = pcall(function()
		return Net.invoke:InvokeServer(name, payload)
	end)
	if ok then return result end
	return nil
end

return Net
