-- Pak Darsa, the tailor (GDD 6.1).
-- Signs: the rhythm of a sewing machine from afar — when it stops, he is walking; red
-- thread strung across doorways; scraps of cloth.
-- Rule: blind. He hunts only by sound, and hears twice as well.
-- Counter: crouch, throw things as bait, hold your breath. The flashlight does nothing.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostAI = require(script.Parent.GhostAI)
local GhostModels = require(script.Parent.GhostModels)
local Crew = require(script.Parent.Crew)

local Penjahit = {}

local V = Vector3.new
local CF = CFrame.new

-- Red threads across a few doorways (a visual sign, no collision).
local function threads(house: any, rng: Random): { Instance }
	local out = {}
	local doors = table.clone(house.doors)
	for i = #doors, 2, -1 do
		local j = rng:NextInteger(1, i)
		doors[i], doors[j] = doors[j], doors[i]
	end
	for i = 1, math.min(3, #doors) do
		local d = doors[i]
		local hinge: CFrame = d.model:GetAttribute("Hinge")
		local w = d.model:GetAttribute("Width") or 3.8
		for k = 1, 2 do
			local t = Instance.new("Part")
			t.Name = "BenangMerah"
			t.Anchored = true
			t.CanCollide = false
			t.CanQuery = false
			t.Size = V(w + 0.6, 0.05, 0.05)
			t.Color = Color3.fromRGB(190, 20, 24)
			t.Material = Enum.Material.Fabric
			t.CFrame = hinge * CF(w / 2, 2.5 + k * 1.6, 0) * CFrame.Angles(0, 0, math.rad(if k == 1 then 8 else -6))
			t.Parent = house.model.Ghosts
			table.insert(out, t)
		end
	end
	return out
end

function Penjahit.new(house: any, ctx: any): any
	local model = GhostModels.get("Penjahit")
	local home = house.points.GhostHome
	model:PivotTo(home + V(0, 3, 0))
	model.Parent = house.model.Ghosts
	local g = GhostAI.new("Penjahit", house, model, ctx)
	g.walk = 5.5
	g.run = 13
	g.hearing = 2
	g.blind = true
	g.chaseCue = "growl"
	g.listenUntil = 0
	threads(house, Random.new())

	-- the machine he works at: a loop that plays only while he sews
	local machine = Instance.new("Part")
	machine.Name = "MesinJahitHantu"
	machine.Anchored = true
	machine.CanCollide = false
	machine.CanQuery = false
	machine.Transparency = 1
	machine.Size = V(1, 1, 1)
	machine.CFrame = home * CF(0, 2.6, -1.2)
	machine.Parent = house.model.Ghosts
	local loop = Instance.new("Sound")
	loop.Name = "Jahit"
	loop.SoundId = "rbxassetid://9126030100"
	loop.Looped = true
	loop.Volume = 0.7
	loop.PlaybackSpeed = 1.6
	loop.RollOffMaxDistance = 110
	loop.RollOffMinDistance = 8
	loop.RollOffMode = Enum.RollOffMode.InverseTapered
	loop.Parent = machine
	loop:Play()
	g.machine = machine
	g.loop = loop

	local function setSewing(on: boolean)
		if on and not loop.IsPlaying then
			loop:Play()
			Crew.pushAll("Caption", { text = "[mesin jahit berderak lagi]", pos = machine.Position })
		elseif not on and loop.IsPlaying then
			loop:Stop()
			Crew.pushAll("Caption", { text = "[mesin jahit berhenti]", pos = machine.Position })
		end
	end

	g:setState("Sewing")

	function g:onHear(info: any)
		if self.state == "Return" or self.state == "Stunned" or self.state == "Retreat" then
			return
		end
		-- a player making noise while he hunts them keeps the chase on their trail
		local s = info.player and Crew.get(info.player)
		if self.state == "Chase" then
			if s and s == self.target then
				self.targetPos = info.pos
				self.lastHeardAt = os.clock()
			elseif s and (not self.target or info.radius > 10) then
				self.target = s
				self.targetPos = info.pos
				self.lastHeardAt = os.clock()
			end
			return
		end
		if self.state == "Listen" and s and (info.pos - self:pos()).Magnitude < 14 then
			-- heard again while listening close by: he lunges at it
			self.target = s
			self.targetPos = info.pos
			self.lastHeardAt = os.clock()
			self.chaseAt = os.clock()
			self.cause = if info.kind == "breath" then "breath" elseif info.kind == "doorFast" then "door" elseif info.kind == "run" then "run" else "noise"
			Crew.push(s.player, "Fx", { kind = "chased", ghost = self.id })
			Crew.cue("growl", self.root)
			self:setState("Chase")
			return
		end
		self:investigate(info.pos, info)
		if s then
			self.suspect = s
		end
	end

	-- blind chase: follow the target's last sound
	local function updateBlindChase(dt: number)
		local s = g.target
		if not s or not Crew.inNight(s) or s.status == "caught" or s.status == "arwah" then
			g.target = nil
			g:setState("Return")
			return
		end
		if os.clock() - (g.lastHeardAt or 0) > Config.GHOST.lose then
			g.target = nil
			g:investigate(g.targetPos or g:pos(), nil)
			return
		end
		if s.status == "hidden" then
			-- they hid: feel around where the sound was
			g.target = nil
			g:searchSpots(g.targetPos or g:pos(), s.hide)
			return
		end
		g:moveTo(g.targetPos or g:pos(), "run", 1)
		if g:distTo(s) <= Config.CAPTURE_RANGE and os.clock() - g.chaseAt >= Config.ATTACK_WARNING then
			g:capture(s, g.cause)
		end
		local _ = dt
	end

	function g:update(dt: number)
		if not self.active then
			return
		end
		local state = self.state
		if state == "Chase" then
			updateBlindChase(dt)
			return
		end
		if self:commonStates() then
			setSewing(false)
			return
		end
		if self.hunting and state ~= "Investigate" and state ~= "Listen" then
			local s, pos = self:huntTarget()
			if pos then
				self:investigate(pos, { kind = "hunt", player = s and s.player })
				self.cause = "hunt"
			end
		end
		state = self.state
		if state == "Sewing" then
			setSewing(true)
			local home = house.points.GhostHome
			if self:moveTo(home.Position, "walk", 1.5) then
				self.root.CFrame = CFrame.lookAt(self.root.Position, self.root.Position + home.LookVector)
			end
		elseif state == "Investigate" then
			setSewing(false)
			if self:moveTo(self.investigatePos, if self.hunting then "run" else "walk", 2) then
				self.listenUntil = os.clock() + (if self:phase() >= 3 then 6 else 4)
				self:setState("Listen")
			elseif self:inState() > 25 then
				self:setState("Return")
			end
		elseif state == "Listen" then
			self:stop()
			-- turns his head, listening
			self.root.CFrame = self.root.CFrame * CFrame.Angles(0, math.sin(os.clock() * 2) * dt * 0.8, 0)
			if os.clock() > self.listenUntil then
				-- feel the nearest hiding places, then go back to the machine
				self:searchSpots(self:pos(), nil)
				self.afterSearch = "Return"
			end
		elseif state == "Return" or state == "Patrol" then
			setSewing(false)
			local home = house.points.GhostHome
			if self:moveTo(home.Position, "walk", 1.5) then
				self:setState("Sewing")
			end
			if self:phase() >= 3 and self:inState() > 1 and math.random() < dt * 0.05 then
				-- restless: wanders to a random room now and then
				local room = self:randomRoom()
				if room then
					self:investigate(self:pointIn(room), { kind = "wander" })
				end
			end
		else
			self:setState("Return")
		end
	end

	-- override: the shared Return state means "walk back to the machine" for him
	local baseCommon = g.commonStates
	function g:commonStates(): boolean
		if self.state == "Return" then
			return false
		end
		return baseCommon(self)
	end

	local baseDestroy = g.destroy
	function g:destroy()
		machine:Destroy()
		baseDestroy(self)
	end

	-- the shared capture fades the ghost and brings it home; he resumes sewing there
	local baseRetreat = g.retreatHome
	function g:retreatHome()
		baseRetreat(self)
		task.delay(8, function()
			if self.model.Parent then
				self:setState("Sewing")
			end
		end)
	end

	return g
end

return Penjahit
