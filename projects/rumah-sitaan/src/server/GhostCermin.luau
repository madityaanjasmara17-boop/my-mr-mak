-- Nyonya di Cermin (GDD 6.1).
-- Signs: a mirror fogs up, a whisper says your name, the reflection moves late.
-- Rule: she appears in reflective surfaces (mirrors, dead TVs, window glass). Looking at
-- her reflection for more than 2 seconds lets her out, and she hunts.
-- Counter: don't stare; cover mirrors with a cloth (3 s); the Polaroid flash sends her
-- back into a mirror.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostAI = require(script.Parent.GhostAI)
local GhostModels = require(script.Parent.GhostModels)
local Crew = require(script.Parent.Crew)
local Mirrors = require(script.Parent.Mirrors)

local Cermin = {}

local V = Vector3.new
local CF = CFrame.new

local STARE_LIMIT = 2
local WARN_AT = 0.8

local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude

function Cermin.new(house: any, ctx: any): any
	local model = GhostModels.get("Cermin")
	model.Parent = house.model.Ghosts
	-- the clients draw her inside the mirror from this copy
	local templates = ReplicatedStorage:FindFirstChild("RSGhostTemplates")
	if not templates then
		templates = Instance.new("Folder")
		templates.Name = "RSGhostTemplates"
		templates.Parent = ReplicatedStorage
	end
	if not templates:FindFirstChild("Cermin") then
		local copy = model:Clone()
		for _, d in copy:GetDescendants() do
			if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") or d:IsA("ParticleEmitter") then
				d:Destroy()
			end
		end
		copy.Parent = templates
	end
	local g = GhostAI.new("Cermin", house, model, ctx)
	g.walk = 7
	g.run = 14.5
	g.chaseCue = "whisperName"
	g.stare = {}
	g.warned = {}
	g.mirror = nil
	g.moveAt = os.clock() + 20

	local homePoint = house.points.HomeCermin or house.points.GhostHome

	local function hide()
		-- inside the glass: the body waits out of sight
		g:fade(1)
		g.model:PivotTo(homePoint + V(0, -30, 0))
		g.root.Anchored = true
	end

	local function setMirror(m: BasePart?)
		if g.mirror and g.mirror ~= m then
			g.mirror:SetAttribute("Haunted", false)
			g.mirror:SetAttribute("Fog", 0)
		end
		g.mirror = m
		if m then
			m:SetAttribute("Haunted", true)
		end
	end

	local function pickMirror(near: Vector3?): BasePart?
		local hosts = Mirrors.hosts(g:phase() >= 3)
		if #hosts == 0 then
			return nil
		end
		if near then
			table.sort(hosts, function(a, b)
				return (a.Position - near).Magnitude < (b.Position - near).Magnitude
			end)
			return hosts[math.min(#hosts, math.random(1, 2))]
		end
		return hosts[math.random(1, #hosts)]
	end

	local function enterMirror(near: Vector3?)
		g.target = nil
		hide()
		setMirror(pickMirror(near))
		g.stare = {}
		g.warned = {}
		g.moveAt = os.clock() + math.random(18, 34)
		g:setState("InMirror")
	end
	g.enterMirror = enterMirror

	local function emerge(s: any)
		local m = g.mirror
		if not m then
			return
		end
		local out = m.CFrame * CF(0, 0, -2.6)
		local floorY = out.Position.Y
		local ray = workspace:Raycast(out.Position, V(0, -10, 0), sightParams)
		if ray then
			floorY = ray.Position.Y
		end
		setMirror(nil)
		g.root.Anchored = false
		g.model:PivotTo(CFrame.lookAt(V(out.X, floorY + 3, out.Z), V(m.Position.X, floorY + 3, m.Position.Z)) * CFrame.Angles(0, math.pi, 0))
		g:fade(0)
		Crew.cue("stinger", g.root)
		g:chase(s, "stare")
	end

	-- someone looking straight at the haunted surface?
	local function stareCheck(dt: number)
		local m = g.mirror
		if not m then
			return
		end
		for _, s in Crew.list() do
			if s.status ~= "alive" then
				g.stare[s] = 0
				continue
			end
			local head = s.player.Character and s.player.Character:FindFirstChild("Head") :: BasePart?
			if not head then
				continue
			end
			local to = m.Position - head.Position
			local looking = false
			if to.Magnitude < 26 and s.look and s.look:Dot(to.Unit) > 0.95 and (os.clock() - (s.lookAt or 0)) < 1 then
				-- the mirror must face the player
				if m.CFrame.LookVector:Dot(-to.Unit) > 0.2 then
					sightParams.FilterDescendantsInstances = { s.player.Character :: Model, g.model }
					local hit = workspace:Raycast(head.Position, to, sightParams)
					looking = (not hit) or hit.Instance == m or hit.Instance:IsDescendantOf(m.Parent)
				end
			end
			if looking then
				g.stare[s] = (g.stare[s] or 0) + dt
				local t = g.stare[s]
				m:SetAttribute("Fog", math.clamp(t / STARE_LIMIT, 0, 1))
				if t > WARN_AT and not g.warned[s] then
					g.warned[s] = true
					Crew.push(s.player, "Cue", { n = "whisperName", p = m.Position })
				end
				if t >= STARE_LIMIT then
					emerge(s)
					return
				end
			else
				g.stare[s] = math.max(0, (g.stare[s] or 0) - dt * 2)
				if g.stare[s] == 0 then
					g.warned[s] = nil
				end
			end
		end
	end

	function g:onHear(info: any)
		if self.state == "InMirror" then
			-- she moves to a mirror near the sound
			if (info.radius or 0) >= 8 and os.clock() > (self.hopAt or 0) then
				self.hopAt = os.clock() + 8
				setMirror(pickMirror(info.pos))
				if self.mirror then
					Crew.cue("mirrorFog", self.mirror)
				end
			end
			return
		end
		if self.state ~= "Chase" then
			self:investigate(info.pos, info)
		end
	end

	function g:onFlash()
		if self.state == "InMirror" then
			-- flashed in the glass: she flees to another surface
			setMirror(pickMirror(nil))
			return
		end
		Crew.toast(nil, "Nyonya kembali ke cermin!", "good")
		enterMirror(self.root.Position)
		self.moveAt = os.clock() + 25
	end

	function g:onHunt(on: boolean)
		if on and self.state == "InMirror" then
			local s, pos = self:huntTarget()
			if s and pos then
				setMirror(pickMirror(pos))
				task.delay(1, function()
					if self.state == "InMirror" and self.hunting then
						emerge(s)
						self.cause = "hunt"
					end
				end)
			end
		end
	end

	function g:update(dt: number)
		if not self.active then
			return
		end
		local state = self.state
		if state == "InMirror" then
			if not self.mirror or self.mirror:GetAttribute("Covered") then
				setMirror(pickMirror(nil))
			end
			if os.clock() > self.moveAt then
				-- drift to a surface near the crew
				local near = nil
				local list = Crew.living()
				if #list > 0 then
					local s = list[math.random(1, #list)]
					near = s.player.Character and s.player.Character:GetPivot().Position
				end
				setMirror(pickMirror(near))
				self.moveAt = os.clock() + math.random(18, 34)
			end
			stareCheck(dt)
			return
		end
		if state == "Chase" then
			self:updateChase()
			if self.state ~= "Chase" and self.state ~= "Return" then
				-- lost them: back into the nearest mirror
				enterMirror(self.root.Position)
			end
			return
		end
		if self:commonStates() then
			return
		end
		-- out of the glass but not chasing: look around, then go back in
		local seen = self:visible()
		if #seen > 0 then
			self:chase(seen[1], if self.hunting then "hunt" else "stare")
			return
		end
		if state == "Investigate" and self.investigatePos then
			if self:moveTo(self.investigatePos, "walk", 2) or self:inState() > 12 then
				enterMirror(self.root.Position)
			end
		else
			enterMirror(self.root.Position)
		end
	end

	local baseRetreat = g.retreatHome
	function g:retreatHome()
		baseRetreat(self)
		task.delay(7, function()
			if self.model.Parent then
				enterMirror(nil)
			end
		end)
	end

	local baseDestroy = g.destroy
	function g:destroy()
		setMirror(nil)
		baseDestroy(self)
	end

	enterMirror(nil)
	return g
end

local _ = Config
return Cermin
