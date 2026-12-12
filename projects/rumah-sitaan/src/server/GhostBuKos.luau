-- Bu Kos (GDD 6.1), the tutorial Penunggu.
-- Signs: three knocks and "Bayar kos!", jingling keys, a faint green mist.
-- Rule: she checks rooms whose door is open; seeing a player run means an instant chase.
-- Counter: close doors behind you; walk, don't run.
--
-- She knocks on closed doors and moves on; behind a closed door she only comes in if she
-- hears more noise after knocking. In Tenang she rests at home between slow rounds.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostAI = require(script.Parent.GhostAI)
local GhostModels = require(script.Parent.GhostModels)
local Doors = require(script.Parent.Doors)
local Crew = require(script.Parent.Crew)

local BuKos = {}

local V = Vector3.new

local RUN_SPEED = 15 -- above this a player counts as running

function BuKos.new(house: any, ctx: any): any
	local model = GhostModels.get("BuKos")
	local home = house.points.GhostHome
	model:PivotTo(home + V(0, 3, 0))
	model.Parent = house.model.Ghosts
	local g = GhostAI.new("BuKos", house, model, ctx)
	g.walk = 6
	g.run = 15.5
	g.chaseCue = "bayarKosScream"
	g.nextRound = os.clock() + 20
	g.follow = {}
	g:setState("Home")

	local function sideOf(d: any, pos: Vector3): Vector3
		-- the panel side point that faces `pos`
		local neg = d.panel:FindFirstChild("SideNeg") :: Attachment
		local pos2 = d.panel:FindFirstChild("SidePos") :: Attachment
		if (neg.WorldPosition - pos).Magnitude < (pos2.WorldPosition - pos).Magnitude then
			return neg.WorldPosition
		end
		return pos2.WorldPosition
	end

	-- the door of `roomId` she would pass through from where she stands
	local function doorInto(roomId: string): any
		local room = house.rooms[roomId]
		if not room then
			return nil
		end
		return Doors.nearestOfRoom(room, g:pos())
	end

	local function knock(d: any)
		Crew.cue("knock3", d.panel.Position)
		task.delay(1.1, function()
			if g.active then
				Crew.cue("bayarKos", g.root)
			end
		end)
	end

	function g:onHear(info: any)
		if self.state == "Chase" or self.state == "Search" then
			return
		end
		if self.state == "Knock" and self.knockAt and info.t > self.knockAt then
			self.heardAfterKnock = true
			return
		end
		if self.state == "Home" and self:phase() <= 1 and info.radius < 12 then
			-- resting: only loud sounds get her up in Tenang
			return
		end
		self:investigate(info.pos, info)
	end

	local function look(dt: number): boolean
		for _, s in g:visible() do
			local char = s.player.Character
			local pos = char and char:GetPivot().Position
			if not pos then
				continue
			end
			if g:speedOf(s) > RUN_SPEED then
				g:chase(s, "run")
				return true
			end
			-- during a hunt, or face to face, being seen is enough
			if g.hunting then
				g:chase(s, "hunt")
				return true
			end
			if g:distTo(s) < 4.5 then
				g:chase(s, g.cause == "noise" and "noise" or "follow")
				return true
			end
			local where = g:roomOf(pos)
			if g.state == "CheckRoom" and where == g.checkRoom then
				g:chase(s, "room")
				return true
			end
			g.follow[s] = (g.follow[s] or 0) + dt
			if g.follow[s] > 3 then
				g:chase(s, "follow")
				return true
			end
			if g.state ~= "Investigate" then
				g:investigate(pos, { kind = "seen" })
				g.cause = "follow"
			else
				g.investigatePos = pos
			end
			return true
		end
		for s, t in g.follow do
			g.follow[s] = math.max(0, t - dt * 0.5)
		end
		return false
	end

	function g:update(dt: number)
		if not self.active then
			return
		end
		local now = self.state
		if now ~= "Chase" and now ~= "Stunned" and now ~= "Retreat" and now ~= "Return" and now ~= "Capture" then
			if look(dt) and self.state == "Chase" then
				return
			end
		end
		if self:commonStates() then
			return
		end
		local state = self.state
		if self.hunting and state ~= "Investigate" then
			local _, pos = self:huntTarget()
			if pos then
				self:investigate(pos, { kind = "hunt" })
				self.cause = "hunt"
				return
			end
		end
		if state == "Home" then
			local home = house.points.GhostHome
			if self:moveTo(home.Position, "walk", 1.5) then
				self.root.CFrame = CFrame.lookAt(self.root.Position, self.root.Position + home.LookVector)
			end
			local wait = if self:phase() <= 1 then 40 elseif self:phase() == 2 then 12 else 3
			if self:phase() >= 3 then
				self.nextRound = math.min(self.nextRound, os.clock() + 3)
			end
			if os.clock() > self.nextRound then
				self.nextRound = os.clock() + wait
				self:setState("Patrol")
			end
		elseif state == "Investigate" then
			local pos = self.investigatePos
			local roomId = self:roomOf(pos)
			local mine = self:room()
			local info = self.investigateInfo
			-- a sound behind a closed door: knock first, come in only if it goes on
			if roomId and roomId ~= mine and roomId ~= "L" and not self.hunting and (not info or info.kind ~= "seen") then
				local d = doorInto(roomId)
				if d and not Doors.isOpen(d.model) then
					self.knockDoor = d
					self.knockRoom = roomId
					self.knockAt = nil
					self.heardAfterKnock = false
					self:setState("Knock")
					return
				end
			end
			if self:moveTo(pos, if self.hunting then "run" else "walk", 2) then
				local forced = nil
				if info and info.player then
					local s = Crew.get(info.player)
					forced = s and s.hide
				end
				self:searchSpots(pos, forced)
			elseif self:inState() > 25 then
				self:setState("Patrol")
			end
		elseif state == "Knock" then
			local d = self.knockDoor
			if not d then
				self:setState("Patrol")
				return
			end
			if Doors.isOpen(d.model) then
				-- someone opened it meanwhile: go in
				self:setState("CheckRoom")
				self.checkRoom = self.knockRoom
				self.checkPoints = nil
				return
			end
			local stand = sideOf(d, self:pos())
			if not self.knockAt then
				if self:moveTo(stand, "walk", 1.6) then
					self.root.CFrame = CFrame.lookAt(self.root.Position, V(d.panel.Position.X, self.root.Position.Y, d.panel.Position.Z))
					self.knockAt = os.clock()
					knock(d)
				end
			else
				self:stop()
				if self.heardAfterKnock then
					self:openDoor(d)
					self.checkRoom = self.knockRoom
					self.checkPoints = nil
					self:setState("CheckRoom")
				elseif os.clock() - self.knockAt > 5 then
					self:setState("Patrol")
				end
			end
		elseif state == "Patrol" then
			if not self.patrolRoom then
				-- prefer rooms with open doors, and those noisy lately
				local room = self:randomRoom(function(r)
					if r.id == house.def.cageRoom then
						return 0
					end
					local w = 1
					for _, d in r.doors do
						if Doors.isOpen(d.model) then
							w += 2
						end
					end
					return w
				end)
				self.patrolRoom = room
				self.patrolGoal = nil
			end
			local room = self.patrolRoom
			if room.id == "L" or room.outdoor then
				self.patrolGoal = self.patrolGoal or self:pointIn(room)
				if self:moveTo(self.patrolGoal, "walk", 2) then
					self.patrolRoom = nil
					self.rounds = (self.rounds or 0) + 1
				end
			else
				local d = doorInto(room.id)
				if not d then
					self.patrolRoom = nil
					return
				end
				local stand = sideOf(d, room.center + V(0, 0, 0))
				-- stand outside the room's door
				local outside = if (stand - room.center).Magnitude < 3 then stand else sideOf(d, self:pos())
				if self:moveTo(outside, "walk", 1.8) then
					if Doors.isOpen(d.model) then
						self.checkRoom = room.id
						self.checkPoints = nil
						self:setState("CheckRoom")
					else
						self.root.CFrame = CFrame.lookAt(self.root.Position, V(d.panel.Position.X, self.root.Position.Y, d.panel.Position.Z))
						knock(d)
						self.waitUntil = os.clock() + 2.5
					end
					self.patrolRoom = nil
					self.rounds = (self.rounds or 0) + 1
				end
			end
			if self:phase() <= 1 and (self.rounds or 0) >= 3 then
				self.rounds = 0
				self:setState("Home")
			end
		elseif state == "CheckRoom" then
			local room = house.rooms[self.checkRoom]
			if not room then
				self:setState("Patrol")
				return
			end
			if not self.checkPoints then
				self.checkPoints = { self:pointIn(room), self:pointIn(room) }
				self.checkIndex = 1
				self.lookUntil = nil
			end
			local p = self.checkPoints[self.checkIndex]
			if not p then
				self:setState("Patrol")
				return
			end
			if self.lookUntil then
				self:stop()
				self.root.CFrame = self.root.CFrame * CFrame.Angles(0, dt * 1.6, 0)
				if os.clock() > self.lookUntil then
					self.lookUntil = nil
					self.checkIndex += 1
				end
			elseif self:moveTo(p, "walk", 2) or self:inState() > 20 then
				self.lookUntil = os.clock() + 1.5
			end
		else
			self:setState("Patrol")
		end
	end

	return g
end


local _ = Config
return BuKos
