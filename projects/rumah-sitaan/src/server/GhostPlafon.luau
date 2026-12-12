-- Anak di Plafon (GDD 6.1).
-- Signs: scratching and small laughter overhead; dust falling from the ceiling; an open
-- ceiling hatch.
-- Rule: once the house is Murka, he takes a player who is alone (no teammate within 10
-- studs) and has stood still for more than 6 seconds.
-- Counter: move in pairs; the bell; pull the rope to shut a ceiling hatch (when alone).
--
-- He crawls above the ceilings (an anchored body moved directly; walls do not stop him
-- up there) and drops down only to take someone.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostAI = require(script.Parent.GhostAI)
local GhostModels = require(script.Parent.GhostModels)
local Crew = require(script.Parent.Crew)
local Plafon = require(script.Parent.Plafon)
local HouseBuilder = require(script.Parent.HouseBuilder)

local Child = {}

local V = Vector3.new
local CF = CFrame.new

local ALONE = 10
local STILL = 6

function Child.new(house: any, ctx: any): any
	local model = GhostModels.get("Plafon")
	model.Parent = house.model.Ghosts
	local g = GhostAI.new("Plafon", house, model, ctx)
	g.blind = true -- he does not chase by sight; he hunts the lonely and the still
	g.ignoresBait = true
	g.crawl = 9
	g.scratchAt = os.clock() + 6
	g.hatchAt = os.clock() + 40
	g.cooldown = os.clock() + 20
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
		end
	end
	g.root.Anchored = true
	g:fade(1)
	local start = house.rooms[house.def.ghostHome or "L"] or select(2, next(house.rooms))
	g.above = start.center + V(0, house.height - 0.4, 0)
	model:PivotTo(CF(g.above + V(0, 2, 0)))

	local function ceilingY(pos: Vector3): number
		local rel = pos - house.origin
		local level = math.clamp(math.floor((rel.Y + 1) / house.height) + 1, 1, house.levels)
		return house.origin.Y + (level - 1) * house.height + house.height - 0.4
	end

	local function crawlToward(pos: Vector3, dt: number)
		local target = V(pos.X, ceilingY(pos), pos.Z)
		local delta = target - g.above
		local step = math.min(delta.Magnitude, g.crawl * dt * (if g:phase() >= 3 then 1.3 else 1))
		if delta.Magnitude > 0.05 then
			g.above += delta.Unit * step
		end
		model:PivotTo(CF(g.above + V(0, 2, 0)))
		return delta.Magnitude < 1
	end

	local function scratch()
		Crew.cue(if math.random() < 0.6 then "scratch" else "childGiggle", g.above)
		if math.random() < 0.5 then
			Crew.pushAll("Fx", { kind = "dust", pos = g.above })
		end
	end

	local function alone(s: any): boolean
		local char = s.player.Character
		if not char then
			return false
		end
		local pos = char:GetPivot().Position
		for _, o in Crew.list() do
			if o ~= s and (o.status == "alive" or o.status == "hidden") then
				local oc = o.player.Character
				if oc and (oc:GetPivot().Position - pos).Magnitude <= ALONE then
					return false
				end
			end
		end
		return true
	end

	local function hatchOver(pos: Vector3): Model?
		local roomId = HouseBuilder.roomAt(house, pos)
		for _, h in Plafon.openHatches() do
			local hp = h:GetPivot().Position
			if HouseBuilder.roomAt(house, hp - V(0, 2, 0)) == roomId then
				return h
			end
		end
		return nil
	end

	-- comes down through the ceiling and takes them
	local function drop(s: any)
		local char = s.player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			return
		end
		g:setState("Drop")
		local from = CF(V(root.Position.X, g.above.Y, root.Position.Z)) * CFrame.Angles(math.pi, 0, 0)
		model:PivotTo(from)
		g:fade(0)
		Crew.cue("childGiggle", root)
		local value = Instance.new("CFrameValue")
		value.Value = from
		value.Changed:Connect(function(cf)
			if model.Parent then
				model:PivotTo(cf)
			end
		end)
		local to = CF(root.Position + V(0, 1.5, 0)) * CFrame.Angles(math.pi, 0, 0)
		local tween = TweenService:Create(value, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Value = to })
		tween:Play()
		task.wait(0.55)
		value:Destroy()
		if s.status == "alive" and (root.Position - to.Position).Magnitude < 6 then
			local caught = ctx.Night.capture(s, g, "alone")
			if caught == false then
				g.cooldown = os.clock() + 15
			end
		end
		g:fade(1)
		g.cooldown = os.clock() + 25
		g:setState("Crawl")
	end

	function g:retreat(_from: Vector3, _seconds: number)
		-- the bell: he flees through the ceiling and leaves that player alone a while
		self.cooldown = os.clock() + 20
		self.stalk = nil
		Crew.cue("childGiggle", self.above)
		self:setState("Crawl")
	end

	function g:onFlash()
		self.cooldown = os.clock() + 12
		self.stalk = nil
	end

	function g:onHear(info: any)
		if self.state == "Crawl" and not self.stalk then
			self.crawlGoal = info.pos
		end
	end

	-- override: distance for breathing/heartbeat uses the spot above
	function g:ear(): Vector3?
		return self.above
	end

	g:setState("Crawl")

	function g:update(dt: number)
		if not self.active or self.state == "Drop" then
			return
		end
		local solo = Crew.count() == 1
		-- solo: now and then he opens a hatch
		if solo and os.clock() > self.hatchAt and #house.hatches > 0 then
			self.hatchAt = os.clock() + math.random(35, 55)
			local closed = {}
			for _, h in house.hatches do
				if not h:GetAttribute("Open") then
					table.insert(closed, h)
				end
			end
			if #closed > 0 then
				Plafon.setOpen(closed[math.random(1, #closed)], true)
			end
		end
		-- choose someone lonely and still (Murka and up; quicker during a hunt)
		local still = if self.hunting then 3 else STILL
		local victim = nil
		if self:phase() >= 3 and os.clock() > self.cooldown then
			for _, s in Crew.list() do
				if s.status == "alive" and os.clock() - (s.stillSince or os.clock()) > still - 2 and alone(s) then
					local char = s.player.Character
					local pos = char and char:GetPivot().Position
					if pos and ctx.Night.insideHouse(pos) and (not solo or hatchOver(pos)) then
						victim = s
						break
					end
				end
			end
		end
		if victim then
			local char = victim.player.Character
			local pos = char:GetPivot().Position
			if self.stalk ~= victim then
				self.stalk = victim
				self.stalkAt = os.clock()
			end
			local arrived = crawlToward(pos, dt)
			if os.clock() > self.scratchAt then
				self.scratchAt = os.clock() + 1.2
				Crew.cue("scratch", self.above)
				Crew.pushAll("Fx", { kind = "dust", pos = self.above })
			end
			-- the warning is the scratching right above you (>= 1.5 s)
			if arrived and os.clock() - self.stalkAt >= Config.ATTACK_WARNING + 1 and os.clock() - (victim.stillSince or os.clock()) > still then
				self.stalk = nil
				task.spawn(drop, victim)
			end
			return
		end
		self.stalk = nil
		-- wander above the rooms, scratching
		if not self.crawlGoal or crawlToward(self.crawlGoal, dt) then
			local room = self:randomRoom()
			self.crawlGoal = room and room.center or self.above
		end
		if os.clock() > self.scratchAt then
			self.scratchAt = os.clock() + math.random(8, 16) * (if self:phase() >= 2 then 0.6 else 1)
			scratch()
		end
	end

	return g
end

return Child
