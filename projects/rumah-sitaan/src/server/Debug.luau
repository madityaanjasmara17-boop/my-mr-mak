-- Studio-only test hook: ServerStorage.RSDebug (BindableFunction). Call it from the
-- Server datamodel during a play test, e.g. through an MCP execute_luau:
--   local d = game.ServerStorage.RSDebug
--   d:Invoke("state")                 -- one-line summary
--   d:Invoke("night", "Petak")        -- start a night in a house now
--   d:Invoke("wrath", 80)             -- set House Wrath
--   d:Invoke("clock", 2.5)            -- jump the clock (hours after midnight: 26.5 = 02:30)
--   d:Invoke("kas", 500)              -- set the crew's cash
--   d:Invoke("tp", "A")               -- move the first player into a room
--   d:Invoke("ghost")                 -- ghost states
--   d:Invoke("home")                  -- end the night as if the crew drove home
--   d:Invoke("taksirdone")            -- finish the appraisal (Jual for every choice)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Util = require(ReplicatedStorage.Shared.Util)
local Crew = require(script.Parent.Crew)
local HouseBuilderRef = require(script.Parent.HouseBuilder)

local Debug = {}

function Debug.init(ctx: any)
	if not RunService:IsStudio() then
		return
	end
	local old = ServerStorage:FindFirstChild("RSDebug")
	if old then
		old:Destroy()
	end
	local f = Instance.new("BindableFunction")
	f.Name = "RSDebug"
	f.Parent = ServerStorage
	f.OnInvoke = function(cmd: string, a: any, b: any)
		local Night, Run = ctx.Night, ctx.Run
		local first = Crew.list()[1]
		if cmd == "state" then
			local st = Run.state
			local crew = {}
			for _, s in Crew.list() do
				table.insert(crew, `{s.player.Name}:{s.status} bag={#s.bag} hands={s.hands and s.hands.id or "-"} tools={#s.tools}`)
			end
			return string.format("phase=%s contract=%d night=%d kas=%d target=%d | night active=%s house=%s clock=%s wrath=%.1f floor=%.1f phase=%d hunt=%s closing=%s bed=%d | %s",
				st.phase, st.contract, st.night, st.kas, Run.target(), tostring(Night.active), Night.house and Night.house.id or "-",
				Util.clock(Night.clock), Night.wrath, Night.floor, Night.phase, tostring(Night.hunting), tostring(Night.closing), ctx.Loot.bedValue(), table.concat(crew, "; "))
		elseif cmd == "night" then
			if Night.active then
				return "night already active"
			end
			Run.startNight(a or "Petak")
			return "started " .. tostring(a or "Petak")
		elseif cmd == "nightg" then
			-- start a night in house `a` with exactly the ghosts in `b` ("BuKos,Cermin")
			if Night.active then
				return "night already active"
			end
			Run.state.phase = "Night"
			Night.start({ house = a or "Petak", seed = os.time(), ghosts = string.split(b or "BuKos", ",") })
			return "started " .. tostring(a) .. " with " .. tostring(b)
		elseif cmd == "noise" then
			-- a sound at the first player's position (radius a, default 24) as if they made it
			local Noise = require(script.Parent.Noise)
			local char = first and first.player.Character
			if char then
				Noise.emit(char:GetPivot().Position, tonumber(a) or 24, { kind = b or "run", player = first.player })
				return "noise " .. tostring(a or 24)
			end
			return "no player"
		elseif cmd == "tpx" then
			-- move the first player to house-local x, y, z (a = "x,y,z") in the current house
			local p = string.split(a or "0,3,0", ",")
			if first and first.player.Character and Night.house then
				first.player.Character:PivotTo(CFrame.new(Night.house.origin + Vector3.new(tonumber(p[1]) or 0, tonumber(p[2]) or 3, tonumber(p[3]) or 0)))
				return "moved"
			end
			return "no night"
		elseif cmd == "pickup" then
			-- the first player picks up item `a` (an item id, or "pusaka") wherever it lies
			local Loot = ctx.Loot
			for _, rec in Loot.items do
				if (a == "pusaka" and rec.class == "Pusaka") or rec.id == a then
					if rec.model and first then
						first.player.Character:PivotTo(rec.model:GetPivot() * CFrame.new(0, 3, 3))
						task.wait(0.2)
						return "picked " .. rec.id .. " = " .. tostring(Loot.pickUp(first, rec.model))
					end
				end
			end
			return "no such item"
		elseif cmd == "final" then
			-- start Malam Pelunasan now; `a` kept haunted items in the lockers (default 5)
			if Night.active then
				return "night already active"
			end
			local n = tonumber(a) or 5
			Run.state.simpan = {}
			local pool = { "VasBunga", "Gramofon", "Lukisan", "MesinJahit", "GuciBesar", "JamDinding", "KotakPerhiasan" }
			for i = 1, n do
				table.insert(Run.state.simpan, pool[((i - 1) % #pool) + 1])
			end
			Run.state.met = Run.state.met or { BuKos = true, Cermin = true }
			ctx.Final.start()
			return "final night with " .. n .. " kept items"
		elseif cmd == "burnall" then
			-- carry every kept item to the furnace (tests Ending B)
			local Loot = ctx.Loot
			local n = 0
			for _, rec in Loot.items do
				if rec.kept and rec.model and first then
					first.hands = nil
					first.carry = nil
					Loot.pickUp(first, rec.model)
					ctx.Final.burn(first)
					n += 1
				end
			end
			return "burnt " .. n
		elseif cmd == "drop" then
			if first then
				ctx.Loot.release(first, a or "drop")
			end
			return "released"
		elseif cmd == "bankhands" then
			if first then
				return "banked " .. ctx.Loot.bank(first)
			end
			return "no player"
		elseif cmd == "tutorial" then
			ctx.Run.startTutorial()
			return "tutorial step " .. tostring(ctx.Tutorial.step)
		elseif cmd == "tstep" then
			return "step " .. tostring(ctx.Tutorial.step) .. " active " .. tostring(ctx.Tutorial.active)
		elseif cmd == "hatches" then
			-- open every ceiling hatch of the current house
			local n = 0
			if Night.house and ctx.Plafon then
				for _, h in Night.house.hatches do
					ctx.Plafon.setOpen(h, true)
					n += 1
				end
			end
			return "opened " .. n
		elseif cmd == "fuse" then
			if first then
				Night.toggleFuse(first)
			end
			return "fuse " .. tostring(Night.fuseOn)
		elseif cmd == "end" then
			if Night.active then
				Night.finish("home")
			end
			return "ended"
		elseif cmd == "wrath" then
			Night.debugSet("wrath", tonumber(a) or 0)
			return "wrath " .. Night.wrath
		elseif cmd == "clock" then
			Night.debugSet("clock", tonumber(a) or 23)
			return "clock " .. Util.clock(Night.clock)
		elseif cmd == "kas" then
			Run.state.kas = tonumber(a) or 0
			Run.push()
			return "kas " .. Run.state.kas
		elseif cmd == "tp" then
			local room = Night.house and Night.house.rooms[a]
			if room and first and first.player.Character then
				first.player.Character:PivotTo(CFrame.new(room.center + Vector3.new(0, 3, 0)))
				return "moved to " .. room.name
			end
			return "no room"
		elseif cmd == "ghost" then
			local out = {}
			for _, g in ctx.Haunt.ghosts do
				table.insert(out, `{g.id} state={g.state} room={g:room() or "-"} active={g.active} hunting={g.hunting} pos={math.floor(g.root.Position.X)},{math.floor(g.root.Position.Z)}`)
			end
			return table.concat(out, "\n")
		elseif cmd == "home" then
			for _, s in Crew.list() do
				if s.status == "alive" or s.status == "hidden" then
					s.status = "cab"
				end
			end
			Night.finish("home")
			return "going home"
		elseif cmd == "lost" then
			Night.finish("lost")
			return "all lost"
		elseif cmd == "taksirdone" then
			if Run.state.taksir then
				for _, it in Run.state.taksir.items do
					it.choice = it.choice or "Jual"
				end
				Run.finishTaksir()
				return "taksir finished"
			end
			return "no taksir"
		elseif cmd == "ready" then
			for _, s in Crew.list() do
				Run.vote(s, a or Run.state.offer[1])
				s.ready = true
			end
			Run.checkDepart()
			return "all ready"
		elseif cmd == "give" then
			if first then
				table.insert(first.tools, { id = a, uses = tonumber(b) })
				Crew.pushSelf(first)
				return "gave " .. tostring(a)
			end
		elseif cmd == "loot" then
			local out = {}
			for _, rec in ctx.Loot.items do
				table.insert(out, `{rec.id}({rec.class},{rec.verdict},{rec.base}) room={rec.room} banked={rec.banked}`)
			end
			return table.concat(out, "\n")
		elseif cmd == "bankall" then
			-- puts every loose item into the bed (appraisal tests)
			local n = 0
			for _, rec in ctx.Loot.items do
				if not rec.banked and rec.model and not rec.holder then
					first.hands = rec
					rec.holder = first.player
					ctx.Loot.bank(first)
					n += 1
				end
			end
			return "banked " .. n
		elseif cmd == "arwah" then
			-- the first player becomes an Arwah without ending a solo night
			if first then
				first.status = "arwah"
				first.knockAt = 0
				Night.setArwahLook(first, true)
				Crew.pushSelf(first)
				return "arwah"
			end
			return "no player"
		elseif cmd == "mandor" then
			Run.state.mandor = tonumber(a) or 0
			Run.push()
			return "mandor " .. Run.state.mandor
		elseif cmd == "mods" then
			-- curse modifiers for the next night ("Kunci,Hujan"); `b` sets the contract number
			Run.state.modifiers = if a and a ~= "" then string.split(a, ",") else {}
			if b then
				Run.state.contract = tonumber(b) :: number
			end
			return "modifiers " .. table.concat(Run.state.modifiers, ",")
		elseif cmd == "setor" then
			Run.state.night = 3
			return "next taksir ends the contract"
		elseif cmd == "ending" then
			Run.ending(a or "A")
			return "ending " .. tostring(a or "A")
		elseif cmd == "paths" then
			-- every room centre must be reachable from the ghost home (doors count as open)
			local house = ctx.Houses[a or "Petak"]
			local PFS = game:GetService("PathfindingService")
			local from = house.points.GhostHome.Position + Vector3.new(0, 1, 0)
			local out = {}
			for id, room in house.rooms do
				-- the centre, or a few points around it when furniture stands there
				-- open floor points on a 2-stud grid across the room, nearest the centre first
				local ok = false
				local offsets = {}
				local r = room.rect
				for x = r[1] + 1.5, r[3] - 1.5, 2 do
					for z = r[2] + 1.5, r[4] - 1.5, 2 do
						table.insert(offsets, Vector3.new(x - (r[1] + r[3]) / 2, 0, z - (r[2] + r[4]) / 2))
					end
				end
				table.sort(offsets, function(p, q)
					return p.Magnitude < q.Magnitude
				end)
				local tries = 0
				for _, off in offsets do
					local target = room.center + off + Vector3.new(0, 1, 0)
					local overlap = OverlapParams.new()
					overlap.RespectCanCollide = true
					local free = #workspace:GetPartBoundsInBox(CFrame.new(target + Vector3.new(0, 1.8, 0)), Vector3.new(2, 2.4, 2), overlap) == 0
					if free and tries < 6 and HouseBuilderRef.roomAt(house, target) == id then
						tries += 1
						local path = PFS:CreatePath({ AgentRadius = 0.8, AgentHeight = 5.5, AgentCanJump = false, WaypointSpacing = 3 })
						pcall(function()
							path:ComputeAsync(from, target)
						end)
						if path.Status == Enum.PathStatus.Success then
							ok = true
							break
						end
					end
				end
				table.insert(out, id .. "=" .. (if ok then "ok" else "NOPATH"))
			end
			table.sort(out)
			return table.concat(out, " ")
		elseif cmd == "eval" then
			return nil
		end
		return "unknown command " .. tostring(cmd)
	end
end

return Debug
