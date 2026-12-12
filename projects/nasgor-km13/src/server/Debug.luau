-- Studio-only test hook: ServerStorage.KM13Debug (BindableFunction). Lets play-tests drive
-- the game from the command bar or an MCP session without touching the client. Never
-- created in live servers.

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Util = require(ReplicatedStorage.Shared.Util)

local Data = require(script.Parent.Data)
local State = require(script.Parent.State)

local Debug = {}

function Debug.setup(ctx)
	if not RunService:IsStudio() then
		return
	end
	local old = ServerStorage:FindFirstChild("KM13Debug")
	if old then
		old:Destroy()
	end
	local fn = Instance.new("BindableFunction")
	fn.Name = "KM13Debug"
	local commands: { [string]: (...any) -> any } = {
		state = function()
			local s = State
			return string.format(
				"phase=%s mode=%s night=%d clock=%s money=%d quota=%d marks=%d arrears=%d notes=%d kind=%d tarp=%s safe=%s gas=%s siege=%s fire=%.2f cooking=%s | %s | env=%s step7=%s loops=%d",
				s.phase, s.mode, s.night, Util.clock(s.clock), s.money, s.quota, s.marks, s.arrears, s.noteCount(), s.kindness,
				s.tarp, tostring(s.safe), tostring(s.gas), tostring(s.siege), s.fire, tostring(s.cooking ~= nil),
				ctx.Director.debugInfo(), tostring(ctx.Env.active()), ctx.Night7.step(), ctx.Road.loops()
			)
		end,
		start = function(night, notes, kindness)
			local list = {}
			for i = 1, notes or 0 do
				table.insert(list, i)
			end
			ctx.Game.beginNight(night or 1, { savings = 0, arrears = 0, notes = list, kindness = kindness or 0 })
			return "ok"
		end,
		play = function()
			ctx.Game.play()
			return State.phase
		end,
		clock = function(h)
			State.clock = h
			State.dirty()
			return Util.clock(h)
		end,
		speed = function(s)
			ctx.Game.setTimeScale(s)
			return s
		end,
		spawn = function(kind, intro)
			local c = ctx.Director.spawnNow(kind, { intro = intro ~= false })
			return c and c.id or "fail"
		end,
		spawnHere = function(kind, intro)
			local c = ctx.Director.spawnNow(kind, { intro = intro ~= false })
			if not c then
				return "fail"
			end
			task.wait(0.1)
			local m = c.model
			if m and m.Parent then
				local spot = Vector3.new(0, 0, -6.6)
				local lift = if m:FindFirstChildOfClass("Humanoid") then 3 else 0
				m:PivotTo(CFrame.lookAt(spot + Vector3.new(0, lift, 0), Vector3.new(0, lift, 0)))
			end
			for _, member in c.members or {} do
				if member.Parent then
					member:PivotTo(CFrame.new(math.random(-3, 3), 3, -7))
				end
			end
			return c.id
		end,
		clear = function()
			ctx.Director.stop()
			ctx.Director.start({ customers = {} }, 1)
			return "cleared"
		end,
		serve = function(extras)
			ctx.Stall.startCook()
			if not State.cooking then
				return "no cook"
			end
			State.cooking.started -= 10
			ctx.Stall.finishCook(extras or {})
			return "served"
		end,
		tarp = function(closed)
			ctx.Stall.setTarp(closed == true)
			return State.tarp
		end,
		ask = function(i)
			ctx.Director.ask(i or 1)
			return "asked"
		end,
		env = function(id)
			ctx.Env.trigger(id)
			return "queued " .. id
		end,
		mark = function(n)
			ctx.Game.mark(n or 1, "debug")
			return State.marks
		end,
		ending = function(id)
			ctx.Game.ending(id, {})
			return "ending " .. id
		end,
		endNight = function()
			ctx.Game.debugEndNight()
			return "ending night"
		end,
		intent = function(action, ...)
			ctx.Game.intent(State.players[1], action, ...)
			return "sent " .. action
		end,
		night7 = function(stage)
			ctx.Night7.debugJump(stage)
			return ctx.Night7.step()
		end,
		teleport = function(x, y, z)
			local char = State.character()
			if char then
				char:PivotTo(CFrame.new(x, y, z))
			end
			return "tp"
		end,
		money = function(m)
			State.money = m
			State.dirty()
			return m
		end,
		gasOut = function()
			ctx.Stall.gasOut()
			return State.gas
		end,
		refill = function()
			ctx.Stall.refillGas()
			return State.gas
		end,
		note = function(n)
			ctx.Game.takeNote(n)
			return State.noteCount()
		end,
		tek = function()
			ctx.Director.tek()
			return ctx.Director.debugInfo()
		end,
		-- plays a cutscene from shot `from` (earlier shots only stage their actors);
		-- `hold` seconds keep each shot's last frame up for screenshots
		cut = function(id, from, lastKind, hold)
			State.push("Cutscene", { id = id, canSkip = true, gentle = false, replay = true, lastKind = lastKind or "pocong", fromShot = from, hold = hold })
			return "cut " .. tostring(id) .. " from " .. tostring(from)
		end,
		own = function(key, on)
			ctx.Shop.debugOwn(key, on ~= false)
			return key
		end,
		lembur = function()
			ctx.Game.startLembur()
			ctx.Game.play()
			return State.phase
		end,
		profile = function()
			local p = State.players[1] and Data.get(State.players[1])
			if not p then
				return "no profile"
			end
			local e = {}
			for k in p.endings do
				table.insert(e, k)
			end
			table.sort(e)
			return `reached={p.reachedNight} endings={table.concat(e, ",")} served={p.stats.served} lemburBest={p.lemburBest}`
		end,
	}
	fn.OnInvoke = function(cmd: string, ...)
		local handler = commands[cmd]
		if not handler then
			return "unknown command " .. tostring(cmd)
		end
		local ok, result = pcall(handler, ...)
		if not ok then
			return "error: " .. tostring(result)
		end
		return result
	end
	fn.Parent = ServerStorage
end

return Debug
