-- Si Hitam (GDD 6.1).
-- Signs: flashlights flicker when he is near; the air turns cold (your breath fogs);
-- shadows with no source.
-- Rule: he moves only while no light falls on him. Lit = frozen.
-- Counter: the flashlight (battery becomes the resource), the fuse box, standing in light.
-- Most dangerous when the battery is empty.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostAI = require(script.Parent.GhostAI)
local GhostModels = require(script.Parent.GhostModels)
local Crew = require(script.Parent.Crew)

local Hitam = {}

local V = Vector3.new

local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude

function Hitam.new(house: any, ctx: any): any
	local model = GhostModels.get("Hitam")
	local rooms = {}
	for _, r in house.rooms do
		if r.id ~= house.def.cageRoom and not r.outdoor then
			table.insert(rooms, r)
		end
	end
	local start = rooms[math.random(1, #rooms)]
	model:PivotTo(CFrame.new(start.center + V(0, 3 * model:GetScale(), 0)))
	model.Parent = house.model.Ghosts
	local g = GhostAI.new("Hitam", house, model, ctx)
	g.walk = 7.5
	g.run = 12.5
	g.chaseCue = "cold"
	g.frozen = false
	g.senseRange = 26
	if ctx.Night.opts and ctx.Night.opts.padam then
		g.walk *= 1.2
		g.run *= 1.2
	end

	-- is any light on him right now?
	local function lit(): (boolean, any)
		local body = g.root.Position + V(0, 1, 0)
		for _, s in Crew.list() do
			if s.light and (s.status == "alive" or s.status == "hidden") then
				local head = s.player.Character and s.player.Character:FindFirstChild("Head") :: BasePart?
				if head and s.look then
					local to = body - head.Position
					local range = (if s.strong then 62 else 46) * (if ctx.Night.opts.fog then 0.6 else 1)
					if to.Magnitude < range and s.look:Dot(to.Unit) > 0.88 then
						sightParams.FilterDescendantsInstances = { g.model, s.player.Character :: Model }
						local hit = workspace:Raycast(head.Position, to, sightParams)
						if not hit or hit.Instance.Transparency > 0.3 then
							return true, s
						end
					end
				end
			end
		end
		-- a lit room (fuse on) holds him too
		if ctx.Night.fuseOn then
			local roomId = g:room()
			if roomId and ctx.Final and ctx.Final.isDark(roomId) then
				return false, nil
			end
			local room = roomId and house.def.rooms
			if room then
				for _, r in house.def.rooms do
					if r.id == roomId and r.lamp ~= false then
						return true, nil
					end
				end
			end
		end
		return false, nil
	end

	local function freeze(on: boolean)
		if g.frozen == on then
			return
		end
		g.frozen = on
		model:SetAttribute("Frozen", on)
		if on then
			g:stop()
			g.root.Anchored = true
		else
			g.root.Anchored = false
		end
	end

	-- the nearest player he can feel in the dark
	local function sense(): any
		local best, bestD = nil, g.senseRange
		for _, s in Crew.list() do
			if s.status == "alive" then
				local d = g:distTo(s)
				if d < bestD then
					best, bestD = s, d
				end
			end
		end
		return best
	end

	function g:onDazzle()
		self.stunUntil = os.clock() + 2
	end

	function g:onHear(info: any)
		if self.state ~= "Chase" and self.state ~= "Stalk" then
			self:investigate(info.pos, info)
		end
	end

	function g:update(dt: number)
		if not self.active then
			return
		end
		local isLit = lit()
		if isLit or os.clock() < self.stunUntil then
			freeze(true)
			-- a stalk in progress keeps its warning time, but the grab waits for the dark
			return
		end
		freeze(false)
		if self.state == "Retreat" or self.state == "Return" or self.state == "Search" then
			if self:commonStates() then
				return
			end
		end
		local target = self.target
		if self.state == "Stalk" and target then
			if not Crew.inNight(target) or target.status ~= "alive" then
				self.target = nil
				if target.status == "hidden" and target.hide then
					self:searchSpots(target.hide:GetPivot().Position, target.hide)
				else
					self:setState("Patrol")
				end
				return
			end
			local char = target.player.Character
			local pos = char and char:GetPivot().Position
			if not pos then
				return
			end
			self:moveTo(pos, if self:distTo(target) < 12 then "run" else "walk", 1)
			if self:distTo(target) <= Config.CAPTURE_RANGE * self.scale and os.clock() - self.chaseAt >= Config.ATTACK_WARNING then
				self:capture(target, if (target.battery or 1) <= 0 then "battery" else "dark")
			elseif self:distTo(target) > self.senseRange + 10 then
				self.target = nil
				self:setState("Patrol")
			end
			return
		end
		local s = sense()
		if s or self.hunting then
			local t = s
			if not t then
				local hs = self:huntTarget()
				t = hs
			end
			if t then
				self.target = t
				self.chaseAt = os.clock()
				Crew.push(t.player, "Fx", { kind = "chased", ghost = self.id })
				Crew.push(t.player, "Fx", { kind = "cold" })
				Crew.cue("cold", self.root)
				self:setState("Stalk")
				return
			end
		end
		if self.state == "Investigate" and self.investigatePos then
			if self:moveTo(self.investigatePos, "walk", 2) or self:inState() > 20 then
				self:setState("Patrol")
			end
			return
		end
		-- drift between dark rooms
		if not self.patrolGoal or self:inState() > 18 then
			local room = self:randomRoom(function(r)
				if r.id == house.def.cageRoom then
					return 0
				end
				return 1
			end)
			self.patrolGoal = room and self:pointIn(room)
			self:setState("Patrol")
		end
		if self.patrolGoal and self:moveTo(self.patrolGoal, "walk", 2) then
			self.patrolGoal = nil
		end
	end

	return g
end

return Hitam
