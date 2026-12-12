-- Routes what the clients ask for (Intent), the camera look (Look) and menu queries.
-- Every interaction is checked for reach, the player's status and hold times.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Crew = require(script.Parent.Crew)
local Noise = require(script.Parent.Noise)
local Doors = require(script.Parent.Doors)
local Loot = require(script.Parent.Loot)
local Hiding = require(script.Parent.Hiding)
local Haunt = require(script.Parent.Haunt)
local Gear = require(script.Parent.Gear)

local Interact = {}

local V = Vector3.new
local ctx: any = nil

local function kindOf(inst: Instance?): (Instance?, string?)
	while inst and inst ~= workspace and inst ~= game do
		local kind = inst:GetAttribute("Kind")
		if kind then
			return inst, kind
		end
		inst = inst.Parent
	end
	return nil, nil
end

local function posOf(inst: Instance): Vector3?
	if inst:IsA("Model") then
		return inst:GetPivot().Position
	elseif inst:IsA("BasePart") then
		return inst.Position
	end
	return nil
end

local function near(s: any, inst: Instance, extra: number?): boolean
	local char = s.player.Character
	local head = char and char:FindFirstChild("Head") :: BasePart?
	local pos = posOf(inst)
	if not head or not pos then
		return false
	end
	-- big things (doors, the bed): measure to the closest point of the part we hit
	local size = 0
	if inst:IsA("Model") then
		local _, ext = inst:GetBoundingBox()
		size = ext.Magnitude / 2
	elseif inst:IsA("BasePart") then
		size = inst.Size.Magnitude / 2
	end
	return (pos - head.Position).Magnitude <= Config.REACH + size + (extra or 2)
end

local function heldFor(s: any, key: any): number
	local t = s.holds[key]
	if not t then
		return 0
	end
	return os.clock() - t
end

local function onDoor(s: any, door: Model, mode: string)
	if s.status ~= "alive" then
		return
	end
	local panel = door.PrimaryPart :: BasePart
	if door:GetAttribute("Cage") then
		Crew.cue("doorLocked", panel.Position)
		Crew.toast(s.player, "Digembok dari luar.", "info")
		return
	end
	if door:GetAttribute("Locked") and not door:GetAttribute("ExitClosed") then
		for i, rec in s.bag do
			if rec.id == "KunciRumah" then
				table.remove(s.bag, i)
				Doors.lock(door, false)
				Crew.cue("keysIgnition", panel.Position)
				Crew.toast(s.player, "Kunci cocok. Pintu terbuka kuncinya.", "good")
				Crew.pushSelf(s)
				return
			end
		end
	end
	if door:GetAttribute("Locked") then
		Crew.cue("doorLocked", panel.Position)
		Noise.emit(panel.Position, 5, { kind = "rattle", player = s.player, ring = false })
		Crew.toast(s.player, if door:GetAttribute("ExitClosed") then "Pintu ini sudah tertutup rapat. Cari pintu yang masih terbuka!" else "Terkunci.", "warn")
		return
	end
	local opening = not Doors.isOpen(door)
	if mode == "hold" and heldFor(s, door) >= Config.HOLD.doorSlow - 0.25 then
		Doors.set(door, opening, "slow")
		Crew.cue("doorSoft", panel.Position)
		Noise.emit(panel.Position, Config.NOISE.doorSlow, { kind = "doorSlow", player = s.player })
	else
		Doors.set(door, opening, "fast")
		Crew.cue("doorFast", panel.Position)
		Noise.emit(panel.Position, Config.NOISE.doorFast, { kind = "doorFast", player = s.player })
		if opening then
			ctx.Night.addWrath(Config.WRATH.doorFast, { source = "noise" })
		end
	end
end

local function interact(s: any, target: Instance?, mode: string)
	local inst, kind = kindOf(target)
	if not inst or not kind then
		return
	end
	if not near(s, inst) then
		return
	end
	local night = ctx.Night.active
	if kind == "Door" then
		onDoor(s, inst :: Model, mode)
	elseif kind == "Item" and night then
		if s.status ~= "alive" then
			return
		end
		if inst:GetAttribute("On") then
			ctx.Night.switchOff(inst :: Model)
			return
		end
		Loot.pickUp(s, inst)
	elseif kind == "Hide" and night then
		Hiding.enter(s, inst :: Model)
	elseif kind == "Bed" and night then
		if s.status == "alive" then
			Loot.bank(s)
		end
	elseif kind == "Cab" and night then
		ctx.Night.seat(s)
	elseif kind == "Fuse" and night then
		if s.status == "alive" and mode == "hold" and heldFor(s, inst) >= Config.HOLD.fuse - 0.25 then
			ctx.Night.toggleFuse(s)
		end
	elseif kind == "Mirror" and night then
		if s.status == "alive" and mode == "hold" and heldFor(s, inst) >= Config.HOLD.cover - 0.3 then
			if ctx.Mirrors then
				ctx.Mirrors.cover(inst :: BasePart, s)
			end
		end
	elseif kind == "Hatch" and night then
		if s.status == "alive" and mode == "hold" and heldFor(s, inst) >= Config.HOLD.hatch - 0.3 then
			local hatch = inst:FindFirstAncestorOfClass("Model")
			if hatch and ctx.Plafon then
				ctx.Plafon.closeHatch(hatch, s)
			end
		end
	elseif kind == "Furnace" and ctx.Final then
		ctx.Final.burn(s)
	elseif kind == "Safe" and ctx.Final then
		if mode == "hold" then
			ctx.Final.safe(s, heldFor(s, inst))
		end
	elseif kind == "LightSwitch" and ctx.Final then
		ctx.Final.switch(s, inst)
	end
end

function Interact.init(c: any)
	ctx = c
	local intent = Net.event("Intent")
	intent.OnServerEvent:Connect(function(player: Player, action: any, a: any, b: any, c2: any)
		local s = Crew.get(player)
		if not s or type(action) ~= "string" then
			return
		end
		local ok, err = pcall(function()
			if action == "Interact" then
				if typeof(a) == "Instance" then
					interact(s, a, if b == "hold" then "hold" else "tap")
				end
				s.holds = {}
			elseif action == "HoldStart" then
				if typeof(a) == "Instance" then
					local inst = kindOf(a) or a
					s.holds[inst] = os.clock()
				elseif a == "ignition" then
					s.holds.ignition = os.clock()
				end
			elseif action == "HoldCancel" then
				s.holds = {}
			elseif action == "Ignition" then
				if heldFor(s, "ignition") >= Config.HOLD.ignition - 0.3 then
					ctx.Night.ignition(s)
				end
				s.holds = {}
			elseif action == "Horn" then
				if s.status == "cab" then
					ctx.Night.horn(s)
				end
			elseif action == "LeaveCab" then
				if s.status == "cab" then
					ctx.Night.unseat(s)
				end
			elseif action == "Unhide" then
				Hiding.leave(s)
			elseif action == "Breath" then
				Hiding.setBreath(s, a == true)
			elseif action == "Drop" then
				Loot.release(s, "drop")
			elseif action == "Place" then
				Loot.release(s, "place")
			elseif action == "Throw" then
				Loot.release(s, "throw", if typeof(a) == "Vector3" then a else nil)
			elseif action == "Light" then
				if (s.status == "alive" or s.status == "hidden") and ctx.Night.active then
					if s.battery > 0 then
						s.light = not s.light
						local head = player.Character and player.Character:FindFirstChild("Head")
						if head then
							Crew.cue("flashOn", head.Position)
						end
						if player.Character then
							player.Character:SetAttribute("Light", s.light)
						end
					end
					Crew.pushSelf(s)
				end
			elseif action == "Tool" then
				if type(a) == "number" then
					Gear.use(s, a, if type(b) == "table" then b else {})
				end
			elseif action == "Ping" then
				if typeof(a) == "Vector3" and (s.pingAt or 0) < os.clock() - 0.8 then
					s.pingAt = os.clock()
					Crew.pushAll("Fx", { kind = "ping", pos = a, slot = s.slot, color = s.color, from = player.DisplayName })
				end
			elseif action == "Knock" then
				if s.status == "arwah" and os.clock() > s.knockAt then
					local cooldown = ctx.Run.knockCooldown()
					s.knockAt = os.clock() + cooldown
					local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
					if root then
						Crew.cue("ketuk", root.Position)
						Noise.emit(root.Position, Config.NOISE.knock, { kind = "knock" })
						Haunt.distract(root.Position)
						Crew.push(player, "Knocked", { next = cooldown })
					end
				end
			elseif action == "Vote" then
				ctx.Run.vote(s, tostring(a))
			elseif action == "Buy" then
				ctx.Run.buy(s, tostring(a))
			elseif action == "Sell" then
				ctx.Run.sell(s, tostring(a))
			elseif action == "Ready" then
				ctx.Run.setReady(s, a == true)
			elseif action == "Choice" then
				ctx.Run.choose(s, tostring(a), tostring(b))
			elseif action == "Quiz" then
				ctx.Run.quiz(s, tostring(a))
			elseif action == "TaksirDone" then
				ctx.Run.taksirDone(s)
			elseif action == "Fair" then
				if type(a) == "string" and s.surveyGhost == a then
					s.surveyGhost = nil
					ctx.Analytics.fair(player, a, b == true)
				end
			elseif action == "Restart" then
				ctx.Run.restart(tostring(a), tonumber(b))
			elseif action == "Tutorial" then
				ctx.Run.startTutorial()
			elseif action == "Continue" then
				ctx.Run.continueFrom(player)
			elseif action == "Settings" then
				if type(a) == "table" then
					local p = ctx.Profile.get(player)
					for k, v in a do
						if p.settings[k] ~= nil and type(v) == type(p.settings[k]) then
							p.settings[k] = v
						end
					end
					ctx.Profile.save(player)
				end
			elseif action == "Lobby" and ctx.Lobby then
				ctx.Lobby.intent(player, a, b, c2)
			end
		end)
		if not ok then
			warn("[RumahSitaan] intent", action, err)
		end
	end)

	Net.unreliable("Look").OnServerEvent:Connect(function(player: Player, look: any)
		local s = Crew.get(player)
		if s and typeof(look) == "Vector3" and look.Magnitude > 0.5 and look.Magnitude < 1.5 then
			s.look = look.Unit
			s.lookAt = os.clock()
			-- other clients aim this player's flashlight with it
			if player.Character then
				player.Character:SetAttribute("Look", s.look)
			end
		end
	end)

	Net.func("Query").OnServerInvoke = function(player: Player, what: any)
		if type(what) ~= "string" then
			return nil
		end
		return ctx.Run.query(player, what)
	end
end

local _ = V
return Interact
