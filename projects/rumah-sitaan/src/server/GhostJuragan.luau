-- Juragan Tanah (GDD 6.1), always present in a house with a heavy Pusaka.
-- Signs: asleep in a rocking chair beside the Pusaka; heavy snoring; the chair creaks.
-- Rule: sleeps until the Pusaka is lifted, then follows whoever carries it, without end.
-- Slow, breaks doors down, is not fooled by bait.
-- Counter: pass the Pusaka between players (he switches to the new carrier); salt holds
-- him 5 s; plan the route before lifting.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostAI = require(script.Parent.GhostAI)
local GhostModels = require(script.Parent.GhostModels)
local Furniture = require(script.Parent.Furniture)
local Doors = require(script.Parent.Doors)
local Crew = require(script.Parent.Crew)

local Juragan = {}

local V = Vector3.new
local CF = CFrame.new

function Juragan.new(house: any, ctx: any): any
	local Loot = ctx.Loot
	local model = GhostModels.get("Juragan")
	model.Parent = house.model.Ghosts
	local g = GhostAI.new("Juragan", house, model, ctx)
	g.walk = 7.5
	g.run = 8.5 -- slow, but he never stops
	g.ignoresBait = true
	g.ignoreSalt = false
	g.chaseCue = "growl"
	g.blind = false

	-- his chair beside the Pusaka
	local pusaka = Loot.pusaka
	local seatCf
	if pusaka and pusaka.model then
		local p = pusaka.model:GetPivot()
		local floor = p.Position
		local ray = workspace:Raycast(p.Position + V(0, 1, 0), V(0, -8, 0))
		if ray then
			floor = ray.Position
		end
		seatCf = CFrame.lookAt(V(floor.X, floor.Y, floor.Z) + p.RightVector * 3.4, V(p.X, floor.Y, p.Z)) * CFrame.Angles(0, math.pi, 0)
	else
		seatCf = house.points.GhostHome
	end
	local chair = Furniture.KursiGoyang(seatCf)
	chair.Name = "KursiGoyangJuragan"
	chair.Parent = house.model.Ghosts
	g.chair = chair
	g.seat = seatCf

	local snore = Instance.new("Sound")
	snore.Name = "Dengkur"
	snore.SoundId = "rbxassetid://9113586144"
	snore.Looped = true
	snore.Volume = 0.6
	snore.PlaybackSpeed = 0.45
	snore.RollOffMaxDistance = 40
	snore.RollOffMinDistance = 4
	snore.Parent = g.root

	local function sit()
		g:stop()
		g.target = nil
		g.root.Anchored = true
		model:PivotTo(seatCf * CF(0, 2.6 * g.scale, -0.2))
		snore:Play()
		g:setState("Sleep")
	end

	local function wake(s: any)
		snore:Stop()
		g.root.Anchored = false
		model:PivotTo(seatCf * CF(0, 3 * g.scale, -2.5))
		Crew.cue("growl", g.root)
		Crew.toast(nil, "Juragan Tanah terbangun!", "bad")
		g.target = s
		g.chaseAt = os.clock()
		if s then
			Crew.push(s.player, "Fx", { kind = "chased", ghost = g.id })
		end
		g:setState("Hunt")
	end

	function g:onPusaka(rec: any, s: any)
		if self.state == "Sleep" then
			wake(s)
		else
			-- passed to someone else: he turns toward the new carrier
			if self.target ~= s then
				self.target = s
				self.chaseAt = os.clock()
				if s then
					Crew.push(s.player, "Fx", { kind = "chased", ghost = self.id })
				end
			end
		end
	end

	function g:hear(_info: any)
		-- not fooled by sounds
	end

	-- he breaks doors instead of opening them
	function g:openDoor(d: any)
		self.waitUntil = os.clock() + 1.1
		Doors.bash(d.model)
	end

	-- salt only holds him 5 s, then he steps over it
	local baseHandle = g.handleDoors
	function g:handleDoors(wp: Vector3): boolean
		local ok = baseHandle(self, wp)
		if not ok then
			self.saltStart = self.saltStart or os.clock()
			if os.clock() - self.saltStart > 5 then
				for _, d in house.doors do
					if Doors.salted(d.model) and (d.panel.Position - self.root.Position).Magnitude < 7 then
						d.model:SetAttribute("Salt", 0)
					end
				end
				self.saltStart = nil
			end
		else
			self.saltStart = nil
		end
		return ok
	end

	local function carrier(): any
		local rec = Loot.pusaka
		if not rec or rec.banked then
			return nil, rec
		end
		if rec.holder then
			return Crew.get(rec.holder), rec
		end
		return nil, rec
	end

	function g:update(dt: number)
		if not self.active then
			return
		end
		if self.state == "Sleep" then
			-- the chair rocks a little
			if math.random() < dt * 0.15 then
				Crew.cue("creak", chair:GetPivot().Position)
			end
			return
		end
		if self.state == "Stunned" or self.state == "Retreat" then
			self:commonStates()
			return
		end
		local s, rec = carrier()
		if rec and rec.banked then
			-- it left the house: he goes back to his chair
			if self:moveTo(seatCf.Position, "walk", 2.5) then
				sit()
			end
			return
		end
		if s and s.status == "alive" then
			self.target = s
			local char = s.player.Character
			if char then
				self:moveTo(char:GetPivot().Position, "run", 1)
				if self:distTo(s) <= Config.CAPTURE_RANGE * self.scale and os.clock() - self.chaseAt >= Config.ATTACK_WARNING then
					self:capture(s, "pusaka")
				end
			end
			return
		end
		-- nobody holds it: he stands guard over the Pusaka where it lies
		if rec and rec.model then
			self:moveTo(rec.model:GetPivot().Position, "walk", 3)
		else
			if self:moveTo(seatCf.Position, "walk", 2.5) then
				sit()
			end
		end
	end

	-- after a capture he stays near the dropped Pusaka
	function g:retreatHome()
		self:setState("Hunt")
		self.waitUntil = os.clock() + 3
	end

	local baseDestroy = g.destroy
	function g:destroy()
		chair:Destroy()
		baseDestroy(self)
	end

	sit()
	return g
end

return Juragan
