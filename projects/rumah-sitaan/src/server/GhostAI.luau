-- Shared brain of every Penunggu (GDD 13 "PenungguAI"): movement with PathfindingService
-- through doors, hearing and sight, the chase with its warning (8.2: at least 1.5 s of
-- warning before any attack), searching hiding places by how often they were used, the
-- capture, and reactions to tools (salt, bell, strong light, flash).
--
-- Each ghost module creates one with GhostAI.new and drives it from its own update(),
-- calling the helpers below. States: Patrol, Investigate, Chase, Search, Return, Idle,
-- Stunned (plus anything the ghost module adds).

local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Crew = require(script.Parent.Crew)
local Noise = require(script.Parent.Noise)
local Doors = require(script.Parent.Doors)
local Hiding = require(script.Parent.Hiding)
local HouseBuilder = require(script.Parent.HouseBuilder)

local GhostAI = {}
GhostAI.__index = GhostAI

local V = Vector3.new
local CF = CFrame.new

local AGENT = {
	AgentRadius = 0.8,
	AgentHeight = 5.5,
	AgentCanJump = false,
	AgentCanClimb = false,
	WaypointSpacing = 3,
	Costs = { Door = 1.5 },
}

function GhostAI.new(id: string, house: any, model: Model, ctx: any): any
	local self = setmetatable({}, GhostAI)
	self.id = id
	self.house = house
	self.model = model
	self.ctx = ctx
	self.hum = model:FindFirstChildOfClass("Humanoid")
	self.root = model:FindFirstChild("HumanoidRootPart")
	self.head = model:FindFirstChild("Head")
	self.state = "Idle"
	self.stateAt = os.clock()
	self.walk = Config.GHOST.walk
	self.run = Config.GHOST.chase
	self.hearing = 1
	self.sight = Config.GHOST.sight
	self.blind = false
	self.active = true
	self.target = nil
	self.goal = nil
	self.waypoints = {}
	self.wp = 1
	self.pathGoal = nil
	self.pathAt = 0
	self.lastMove = os.clock()
	self.lastPos = self.root and self.root.Position or Vector3.zero
	self.heard = nil
	self.lastSeen = 0
	self.chaseAt = 0
	self.cause = "noise"
	self.stunUntil = 0
	self.retreatUntil = 0
	self.waitUntil = 0
	self.hunting = false
	self.checked = {}
	self.tracks = {}
	self.speedMult = 1
	self.scale = model:GetScale()
	return self
end

-------------------------------------------------------------------------------------------
-- Basics
-------------------------------------------------------------------------------------------
function GhostAI:pos(): Vector3
	return self.root.Position - V(0, 3 * self.scale, 0)
end

function GhostAI:ear(): Vector3?
	if not self.active or not self.head then
		return nil
	end
	return self.head.Position
end

function GhostAI:setState(state: string)
	if self.state ~= state then
		self.state = state
		self.stateAt = os.clock()
		self.model:SetAttribute("State", state)
	end
end

function GhostAI:inState(): number
	return os.clock() - self.stateAt
end

function GhostAI:phase(): number
	return self.ctx.Night.phase or 1
end

function GhostAI:speedFor(kind: string): number
	local base = if kind == "run" then self.run else self.walk
	if self:phase() >= 3 then
		base *= Config.GHOST.wrathBoost
	end
	return base * self.speedMult
end

function GhostAI:play(name: string, speed: number?)
	local animator = self.hum and self.hum:FindFirstChildOfClass("Animator")
	if not animator then
		return
	end
	local track = self.tracks[name]
	if not track then
		local anim = Instance.new("Animation")
		anim.AnimationId = (Config.ANIM :: any)[name]
		local ok, loaded = pcall(animator.LoadAnimation, animator, anim)
		if not ok then
			return
		end
		track = loaded
		track.Looped = true
		self.tracks[name] = track
	end
	for other, t in self.tracks do
		if other ~= name and t.IsPlaying then
			t:Stop(0.2)
		end
	end
	if not track.IsPlaying then
		track:Play(0.2, 1, speed or 1)
	else
		track:AdjustSpeed(speed or 1)
	end
end

function GhostAI:roomOf(pos: Vector3): string?
	return HouseBuilder.roomAt(self.house, pos)
end

function GhostAI:room(): string?
	return self:roomOf(self:pos())
end

-- Ghosts stay inside the house (the yard and the street are safe).
function GhostAI:clampGoal(pos: Vector3): Vector3
	if self:roomOf(pos) then
		return pos
	end
	-- the nearest point inside: the inside side of the nearest exit door
	local best, bestD = nil, math.huge
	for _, d in self.house.exits do
		local panel = d.panel
		for _, name in { "SideNeg", "SidePos" } do
			local a = panel:FindFirstChild(name) :: Attachment?
			if a and self:roomOf(a.WorldPosition + V(0, 1, 0)) then
				local dist = (a.WorldPosition - pos).Magnitude
				if dist < bestD then
					best, bestD = a.WorldPosition, dist
				end
			end
		end
	end
	return best or self.house.rooms[self.house.def.ghostHome or "P"].center
end

-------------------------------------------------------------------------------------------
-- Movement
-------------------------------------------------------------------------------------------
function GhostAI:computePath(goal: Vector3)
	self.pathGoal = goal
	self.pathAt = os.clock()
	self.waypoints = {}
	self.wp = 1
	local path = PathfindingService:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(self:pos() + V(0, 1, 0), goal)
	end)
	if ok and path.Status == Enum.PathStatus.Success then
		for i, w in path:GetWaypoints() do
			if i > 1 then
				table.insert(self.waypoints, w.Position)
			end
		end
	end
	if #self.waypoints == 0 then
		self.waypoints = { goal }
	end
end

-- Walks toward `goal` (call every update). Returns true on arrival.
function GhostAI:moveTo(goal: Vector3, kind: string?, reach: number?): boolean
	goal = self:clampGoal(goal)
	local here = self:pos()
	if (V(goal.X, here.Y, goal.Z) - here).Magnitude < (reach or 2) and math.abs(goal.Y - here.Y) < 4 then
		self:stop()
		return true
	end
	if os.clock() < self.waitUntil then
		self:stop()
		return false
	end
	local repath = not self.pathGoal or (self.pathGoal - goal).Magnitude > 3 or os.clock() - self.pathAt > (if kind == "run" then 0.7 else 3)
	if repath then
		self:computePath(goal)
	end
	local wp = self.waypoints[self.wp]
	while wp and (V(wp.X, here.Y, wp.Z) - here).Magnitude < 1.6 do
		self.wp += 1
		wp = self.waypoints[self.wp]
	end
	if not wp then
		self:computePath(goal)
		wp = self.waypoints[1]
	end
	if not self:handleDoors(wp) then
		self:stop()
		return false
	end
	self.hum.WalkSpeed = self:speedFor(kind or "walk")
	self.hum:MoveTo(wp)
	self:play("walk", self.hum.WalkSpeed / 14)
	-- stuck: try a new path; if there is none, the ghost fades and reappears in the
	-- goal's room (it is a ghost; this only happens when the house geometry traps it)
	if (self.root.Position - self.lastPos).Magnitude > 0.5 then
		self.lastPos = self.root.Position
		self.lastMove = os.clock()
		self.stuckCount = 0
	elseif os.clock() - self.lastMove > 2.5 then
		self.lastMove = os.clock()
		self.stuckCount = (self.stuckCount or 0) + 1
		self:computePath(goal)
		if self.stuckCount >= 3 and not self.phasing then
			self.stuckCount = 0
			self:phaseTo(goal)
		end
	end
	return false
end

-- Fades out and reappears at the centre of the room holding `goal`.
function GhostAI:phaseTo(goal: Vector3)
	local roomId = self:roomOf(goal)
	local room = roomId and self.house.rooms[roomId]
	local spot = if room then room.center else goal
	self.phasing = true
	self:fade(1)
	task.delay(1.2, function()
		if self.model.Parent then
			self.model:PivotTo(CFrame.new(spot + V(0, 3 * self.scale, 0)))
			self.waypoints = {}
			self.pathGoal = nil
			self:fade(0)
		end
		self.phasing = false
	end)
end

function GhostAI:stop()
	if self.hum then
		self.hum:Move(Vector3.zero)
		self.hum.WalkSpeed = 0
	end
	self:play("idle")
end

-- Opens the door between the ghost and its next waypoint. Returns false while it has to
-- wait (salt on the threshold).
function GhostAI:handleDoors(wp: Vector3): boolean
	local here = self:pos()
	for _, d in self.house.doors do
		if d.cage then
			-- ghosts pass through the cage door (collision group), it stays locked
			continue
		end
		local model = d.model
		local hinge: CFrame = model:GetAttribute("Hinge")
		local w = model:GetAttribute("Width") or 3.8
		local center = hinge * V(w / 2, 0, 0)
		local flatDist = V(center.X - here.X, 0, center.Z - here.Z).Magnitude
		if flatDist < 5.5 and math.abs(center.Y - here.Y) < 4 then
			local n = hinge.ZVector
			local a = (here - center):Dot(n)
			local b = (wp - center):Dot(n)
			local crossing = (a > 0) ~= (b > 0) or math.abs(a) < 1
			if crossing then
				if Doors.salted(model) and not self.ignoreSalt then
					if self.state ~= "Stunned" then
						self.waitUntil = os.clock() + 0.5
					end
					return false
				end
				if not Doors.isOpen(model) then
					self:openDoor(d)
				end
			end
		end
	end
	return true
end

function GhostAI:openDoor(d: any)
	-- a closed door costs the ghost a moment (closing doors behind you helps)
	self.waitUntil = os.clock() + 0.6
	Doors.set(d.model, true, "ghost")
	Crew.cue("creak", d.panel.Position)
	Noise.emit(d.panel.Position, 6, { kind = "ghostDoor" })
end

-------------------------------------------------------------------------------------------
-- Perception
-------------------------------------------------------------------------------------------
local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude

-- Whether the ghost sees the player now.
function GhostAI:canSee(s: any): boolean
	if self.blind or not self.active then
		return false
	end
	if s.status ~= "alive" and s.status ~= "cab" then
		return false
	end
	local char = s.player.Character
	local head = char and char:FindFirstChild("Head") :: BasePart?
	if not head or not self.head then
		return false
	end
	local from = self.head.Position
	local to = head.Position
	local dir = to - from
	local dist = dir.Magnitude
	-- lit players (flashlight on or in a lit room) are seen from further away
	local lit = s.light or (self.ctx.Night.fuseOn == true)
	local range = if lit then self.sight else Config.GHOST.sightDark
	if dist > range then
		return false
	end
	if dist > 5 then
		local look = self.root.CFrame.LookVector
		if look:Dot(dir.Unit) < Config.GHOST.fov then
			return false
		end
	end
	local exclude = { self.model, char }
	for _, other in Crew.list() do
		if other.player.Character then
			table.insert(exclude, other.player.Character)
		end
	end
	local loot = self.house.model:FindFirstChild("Loot")
	if loot then
		table.insert(exclude, loot)
	end
	sightParams.FilterDescendantsInstances = exclude
	local hit = workspace:Raycast(from, dir, sightParams)
	if hit then
		local part = hit.Instance
		-- glass, curtains and thin decorations do not block sight
		if part.Transparency > 0.3 or part:GetAttribute("Curtain") then
			return true
		end
		return false
	end
	return true
end

function GhostAI:visible(): { any }
	local out = {}
	for _, s in Crew.list() do
		if self:canSee(s) then
			table.insert(out, s)
		end
	end
	return out
end

function GhostAI:speedOf(s: any): number
	local root = s.player.Character and s.player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return 0
	end
	local v = root.AssemblyLinearVelocity
	return V(v.X, 0, v.Z).Magnitude
end

function GhostAI:distTo(s: any): number
	local char = s.player.Character
	if not char then
		return math.huge
	end
	return (char:GetPivot().Position - self.root.Position).Magnitude
end

-- Noise callback (Noise listener interface). Ghost modules may override.
function GhostAI:hear(info: any)
	if not self.active or self.state == "Return" or self.state == "Capture" then
		return
	end
	if info.kind == "ghostDoor" then
		return
	end
	self.heard = info
	if self.onHear then
		self:onHear(info)
		return
	end
	if self.state ~= "Chase" then
		self:investigate(info.pos, info)
	end
end

function GhostAI:investigate(pos: Vector3, info: any?)
	self.investigatePos = pos
	self.investigateInfo = info
	self.cause = if info and info.kind == "breath" then "breath" elseif info and info.kind == "doorFast" then "door" else "noise"
	self:setState("Investigate")
end

-------------------------------------------------------------------------------------------
-- Chase and capture
-------------------------------------------------------------------------------------------
function GhostAI:chase(s: any, cause: string)
	if self.state == "Chase" and self.target == s then
		return
	end
	self.target = s
	self.cause = cause
	self.chaseAt = os.clock()
	self.lastSeen = os.clock()
	self:setState("Chase")
	-- the warning: a scream and a sting for the target (at least 1.5 s before any grab)
	Crew.push(s.player, "Fx", { kind = "chased", ghost = self.id })
	if self.chaseCue then
		Crew.cue(self.chaseCue, self.root)
	end
end

function GhostAI:updateChase(): boolean
	local s = self.target
	if not s or not Crew.inNight(s) or s.status == "caught" or s.status == "arwah" then
		self.target = nil
		self:setState("Patrol")
		return false
	end
	if s.status == "hidden" then
		-- lost them at a hiding place: search that spot
		local spot = s.hide
		self.target = nil
		if spot then
			self:searchSpots(spot:GetPivot().Position, spot)
		else
			self:setState("Patrol")
		end
		return false
	end
	local char = s.player.Character
	if not char then
		return false
	end
	local pos = char:GetPivot().Position
	if self:canSee(s) or self:distTo(s) < 6 then
		self.lastSeen = os.clock()
		self.lastSeenPos = pos
	end
	if os.clock() - self.lastSeen > Config.GHOST.lose then
		self.target = nil
		if self.lastSeenPos then
			self:investigate(self.lastSeenPos, nil)
		else
			self:setState("Patrol")
		end
		return false
	end
	local goal = if os.clock() - self.lastSeen < 0.6 then pos else (self.lastSeenPos or pos)
	self:moveTo(goal, "run", 1)
	if self:distTo(s) <= Config.CAPTURE_RANGE * self.scale and os.clock() - self.chaseAt >= Config.ATTACK_WARNING then
		if self.ctx.Night.capture then
			self:capture(s, self.cause)
		end
		return true
	end
	return false
end

function GhostAI:capture(s: any, cause: string)
	self:setState("Return")
	self:stop()
	local caught = self.ctx.Night.capture(s, self, cause)
	if caught == false then
		-- the charm saved them: the ghost reels back
		self:stun(3)
		return
	end
	self:retreatHome()
end

-- After a capture the ghost fades out and comes back at its home a little later.
function GhostAI:retreatHome()
	self:setState("Return")
	self.active = false
	self:fade(1)
	task.delay(4 + math.random() * 3, function()
		if not self.model.Parent then
			return
		end
		local home = self.house.points.GhostHome
		if home then
			self.model:PivotTo(home + V(0, 3 * self.scale, 0))
		end
		self:fade(0)
		self.active = true
		self.target = nil
		self.waypoints = {}
		self.pathGoal = nil
		self:setState("Patrol")
	end)
end

function GhostAI:fade(alpha: number)
	for _, p in self.model:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
			local base = p:GetAttribute("BaseT")
			if base == nil then
				base = p.Transparency
				p:SetAttribute("BaseT", base)
			end
			p.Transparency = if alpha >= 1 then 1 else math.max(base, alpha)
		elseif p:IsA("Decal") then
			p.Transparency = alpha
		elseif p:IsA("ParticleEmitter") then
			p.Enabled = alpha < 1
		elseif p:IsA("Sound") then
			p.Volume = if alpha >= 1 then 0 else (p:GetAttribute("BaseV") or p.Volume)
		end
	end
end

-------------------------------------------------------------------------------------------
-- Searching hiding places (5.1.1)
-------------------------------------------------------------------------------------------
function GhostAI:learnAt(): number
	if self.ctx.Run and self.ctx.Run.hideLearn then
		return self.ctx.Run.hideLearn()
	end
	return Config.HIDE_LEARN
end

-- Queues the active spots near `center` to be checked: well-used ones always, the one
-- the sound came from always, others by chance.
function GhostAI:searchSpots(center: Vector3, forced: Instance?)
	local list = {}
	for _, m in self.house.hides do
		if m:GetAttribute("Active") ~= false then
			local p = m:GetPivot().Position
			local d = (V(p.X, center.Y, p.Z) - center).Magnitude
			if d < 9 and math.abs(p.Y - center.Y) < 6 then
				local uses = m:GetAttribute("Uses") or 0
				if m == forced or uses >= self:learnAt() or math.random() < 0.3 then
					table.insert(list, { model = m, uses = uses, forced = m == forced })
				end
			end
		end
	end
	table.sort(list, function(a, b)
		if a.forced ~= b.forced then
			return a.forced
		end
		return a.uses > b.uses
	end)
	self.searchList = list
	self.searchIndex = 1
	self:setState("Search")
end

-- Returns true when the search is over.
function GhostAI:updateSearch(): boolean
	local entry = self.searchList and self.searchList[self.searchIndex]
	if not entry then
		return true
	end
	local m = entry.model
	local exit = Hiding.point(m, "ExitPoint")
	local goal = if exit then exit.Position else m:GetPivot().Position
	if self:moveTo(goal, if self.hunting then "run" else "walk", 2.2) then
		if not entry.openedAt then
			entry.openedAt = os.clock()
			Crew.cue("wardrobe", m:GetPivot().Position)
			local hidePos = Hiding.point(m, "HidePoint")
			if hidePos then
				self.root.CFrame = CFrame.lookAt(self.root.Position, V(hidePos.X, self.root.Position.Y, hidePos.Z))
			end
			local s = Hiding.occupant(m)
			if s then
				local uses = m:GetAttribute("Uses") or 0
				local found = false
				local cause = "hide"
				if uses >= self:learnAt() then
					found = true
				elseif not s.holding then
					found = true
					cause = "breath"
				end
				if found then
					-- warning: the door rattles, then the grab
					Crew.push(s.player, "Fx", { kind = "found", ghost = self.id })
					task.delay(Config.ATTACK_WARNING, function()
						if s.hide == m and self.active then
							self.ctx.Hiding.leave(s, true)
							self:capture(s, cause)
						end
					end)
					self.searchList = nil
					self:setState("Return")
					return false
				end
			end
		elseif os.clock() - entry.openedAt > 1.4 then
			self.searchIndex += 1
		end
	end
	return false
end

-------------------------------------------------------------------------------------------
-- Tools and disturbances
-------------------------------------------------------------------------------------------
function GhostAI:stun(seconds: number)
	self.stunUntil = math.max(self.stunUntil, os.clock() + seconds)
	self:setState("Stunned")
	self:stop()
end

-- Lonceng: back away from `from` for some seconds.
function GhostAI:retreat(from: Vector3, seconds: number)
	self.retreatFrom = from
	self.retreatUntil = os.clock() + seconds
	self:setState("Retreat")
end

function GhostAI:updateRetreat(): boolean
	if os.clock() > self.retreatUntil then
		self:setState("Patrol")
		return true
	end
	local here = self:pos()
	local away = (here - self.retreatFrom)
	away = V(away.X, 0, away.Z)
	if away.Magnitude < 0.1 then
		away = V(1, 0, 0)
	end
	self.hum.WalkSpeed = self:speedFor("run")
	self.hum:MoveTo(here + away.Unit * 8)
	self:play("walk", 1.2)
	return false
end

function GhostAI:updateStunned(): boolean
	if os.clock() >= self.stunUntil then
		self:setState(if self.target then "Chase" else "Patrol")
		return true
	end
	self:stop()
	return false
end

-- A patrol point: the centre of a random room, preferring `prefer` rooms.
function GhostAI:randomRoom(prefer: ((room: any) -> number)?): any
	local rooms = {}
	local total = 0
	for _, r in self.house.rooms do
		if not r.outdoor then
			local w = if prefer then prefer(r) else 1
			if w > 0 then
				total += w
				table.insert(rooms, { r = r, w = w })
			end
		end
	end
	local pick = math.random() * total
	for _, e in rooms do
		pick -= e.w
		if pick <= 0 then
			return e.r
		end
	end
	return rooms[1] and rooms[1].r
end

-- A random open floor point in a room (not under furniture), checked by a ray down.
local floorParams = RaycastParams.new()
floorParams.FilterType = Enum.RaycastFilterType.Exclude

function GhostAI:pointIn(room: any): Vector3
	local r = room.rect
	local base = room.center.Y
	floorParams.FilterDescendantsInstances = { self.model, self.house.model.Loot, self.house.model.Lamps }
	local fallback = nil
	for _ = 1, 10 do
		local x = r[1] + 1.5 + math.random() * math.max(0, r[3] - r[1] - 3)
		local z = r[2] + 1.5 + math.random() * math.max(0, r[4] - r[2] - 3)
		local p = self.house.origin + V(x, base - self.house.origin.Y, z)
		fallback = fallback or p
		local hit = workspace:Raycast(p + V(0, 6, 0), V(0, -7, 0), floorParams)
		if hit and hit.Instance.Name == "Lantai" then
			-- room for the body around it too
			local around = workspace:GetPartBoundsInBox(CFrame.new(p + V(0, 2.5, 0)), V(2.4, 4, 2.4))
			local blocked = false
			for _, part in around do
				if part.CanCollide and part.Name ~= "Lantai" and not part:IsDescendantOf(self.model) then
					blocked = true
					break
				end
			end
			if not blocked then
				return p
			end
		end
	end
	return fallback :: Vector3
end

-- Common tail of every update: chase/search/retreat/stun handling. Returns true if one of
-- them took the turn.
function GhostAI:commonStates(): boolean
	if self.state == "Stunned" then
		self:updateStunned()
		return true
	elseif self.state == "Retreat" then
		self:updateRetreat()
		return true
	elseif self.state == "Return" or self.state == "Capture" then
		self:stop()
		return true
	elseif self.state == "Chase" then
		self:updateChase()
		return true
	elseif self.state == "Search" then
		if self:updateSearch() then
			self:setState("Patrol")
		end
		return true
	end
	return false
end

-- Hunt target: the player whose last sound is most recent (they know where you were).
function GhostAI:huntTarget(): (any, Vector3?)
	local best, bestT = nil, -math.huge
	for _, s in Crew.living() do
		if s.status == "alive" or s.status == "hidden" then
			local n = s.lastNoise
			local t = n and n.t or -1000
			if t > bestT then
				best, bestT = s, t
			end
		end
	end
	if best then
		local n = best.lastNoise
		if n then
			return best, n.pos
		end
		local char = best.player.Character
		return best, char and char:GetPivot().Position
	end
	return nil, nil
end

function GhostAI:destroy()
	self.active = false
	Noise.removeListener(self)
	if self.model then
		self.model:Destroy()
	end
end

local _ = CF
return GhostAI
