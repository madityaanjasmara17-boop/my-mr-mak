-- Studio-only test hook: ServerStorage.LobbyDebug (a BindableFunction). Stand-in players
-- let one Studio client test full parties, friends-only tents, host hand-over and kicks.
--   d:Invoke("fake", 1, true)   -- a stand-in walks into tent 1 and joins it, or makes a
--                                  party there when it is empty (true = friends with everyone)
--   d:Invoke("act", -101, "SetAccess", "teman") -- a stand-in host changes a setting
--   d:Invoke("drop", -101)      -- that stand-in leaves (by UserId)
--   d:Invoke("state")           -- one line per tent

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Debug = {}

function Debug.setup(Parties: any)
	if not RunService:IsStudio() then
		return
	end
	local fakes: { [number]: any } = {}
	local count = 0

	local commands: { [string]: (...any) -> any } = {
		fake = function(tent: number, friendly: boolean?)
			count += 1
			local id = -100 - count
			local fake = {
				UserId = id,
				Name = "Tes" .. count,
				DisplayName = "Tes " .. count,
				IsFriendsWith = function()
					return friendly == true
				end,
			}
			fakes[id] = fake
			local party = Parties.get(tent)
			if party and party.state == "idle" then
				Parties.create(fake, tent, 4, "publik")
			end
			-- a friends-only tent asks in the background: try again until it settles
			for _ = 1, 10 do
				Parties.enter(fake, tent)
				if Parties.partyOf(fake) then
					break
				end
				task.wait(0.1)
			end
			return if Parties.partyOf(fake) then fake.Name .. " joined tent " .. tent else fake.Name .. " was refused"
		end,
		-- a stand-in uses a party action, e.g. act(-101, "SetAccess", "teman") as host
		act = function(id: number, name: string, arg: any)
			local fake = fakes[id]
			if not fake then
				return "no stand-in " .. tostring(id)
			end
			Parties.action(fake, name, arg)
			return name .. " sent"
		end,
		drop = function(id: number)
			local fake = fakes[id]
			if fake then
				Parties.leave(fake, "button")
				fakes[id] = nil
			end
			return "dropped " .. tostring(id)
		end,
		state = function()
			local lines = {}
			for _, p in Parties.snapshot() do
				local names = {}
				for _, m in p.members do
					table.insert(names, m.name .. (if m.id == p.host then "*" else ""))
				end
				local left = if p.state == "open" then math.ceil(p.startAt - workspace:GetServerTimeNow()) else 0
				table.insert(lines, string.format("%d %s %ds %d/%d %s [%s]", p.id, p.state, left, #p.members, p.max, p.access, table.concat(names, ", ")))
			end
			return table.concat(lines, "\n")
		end,
	}

	local old = ServerStorage:FindFirstChild("LobbyDebug")
	if old then
		old:Destroy()
	end
	local fn = Instance.new("BindableFunction")
	fn.Name = "LobbyDebug"
	fn.OnInvoke = function(name: string, ...)
		local command = commands[name]
		if not command then
			return "unknown command " .. tostring(name)
		end
		return command(...)
	end
	fn.Parent = ServerStorage
end

return Debug
