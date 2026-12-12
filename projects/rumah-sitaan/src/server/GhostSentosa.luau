-- Juragan Sentosa (GDD 9, Malam Pelunasan).
-- He moves only while the warehouse section he stands in is dark: the lights go out one
-- section at a time. In a lit section he stands frozen, and after a while he slips into a
-- dark section near the crew.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostAI = require(script.Parent.GhostAI)
local GhostModels = require(script.Parent.GhostModels)
local Crew = require(script.Parent.Crew)

local Sentosa = {}

local V = Vector3.new

function Sentosa.new(house: any, ctx: any): any
	local model = GhostModels.get("Sentosa")
	local home = house.points.HomeSentosa or house.points.GhostHome
	model:PivotTo(home + V(0, 3 * model:GetScale(), 0))
	model.Parent = house.model.Ghosts
	local g = GhostAI.new("Sentosa", house, model, ctx)
	g.walk = 8
	g.run = 13.5
	g.chaseCue = "growl"
	g.frozenSince = os.clock()
	g.ignoresBait = true

	local function dark(): boolean
		local room = g:room()
		return room ~= nil and ctx.Final and ctx.Final.isDark(room)
	end

	local function freeze(on: boolean)
		if (model:GetAttribute("Frozen") == true) == on then
			return
		end
		model:SetAttribute("Frozen", on)
		g.root.Anchored = on
		if on then
			g:stop()
			g.frozenSince = os.clock()
		end
	end

	-- slips into a dark section, as near the crew as possible
	local function slip()
		local best, bestD = nil, math.huge
		local crew = Crew.living()
		for id, room in house.rooms do
			if ctx.Final.isDark(id) then
				local d = 0
				for _, s in crew do
					local char = s.player.Character
					if char then
						d += (char:GetPivot().Position - room.center).Magnitude
					end
				end
				if d < bestD then
					best, bestD = room, d
				end
			end
		end
		if best then
			freeze(false)
			g:phaseTo(best.center)
			g.frozenSince = os.clock()
		end
	end

	function g:hear(info: any)
		if dark() and self.state ~= "Chase" then
			self:investigate(info.pos, info)
		end
	end

	function g:update(dt: number)
		if not self.active then
			return
		end
		if not dark() then
			freeze(true)
			if os.clock() - self.frozenSince > 6 and not self.phasing then
				slip()
			end
			return
		end
		freeze(false)
		if self.state == "Retreat" or self.state == "Stunned" then
			self:commonStates()
			return
		end
		-- in the dark he walks straight at the nearest player in sight or earshot
		local seen = self:visible()
		if #seen > 0 and self.state ~= "Chase" then
			self:chase(seen[1], "dark")
		end
		if self.state == "Chase" then
			local s = self.target
			if s and s.status == "alive" and self:distTo(s) <= Config.CAPTURE_RANGE * self.scale and os.clock() - self.chaseAt >= Config.ATTACK_WARNING then
				self:capture(s, "dark")
				return
			end
			self:updateChase()
			return
		end
		if self:commonStates() then
			return
		end
		if self.state == "Investigate" and self.investigatePos then
			if self:moveTo(self.investigatePos, "walk", 2) or self:inState() > 15 then
				self:setState("Patrol")
			end
			return
		end
		local s, pos = self:huntTarget()
		if pos then
			self:moveTo(pos, "walk", 2)
		end
		local _ = s
		local _2 = dt
	end

	function g:retreatHome()
		self:setState("Patrol")
		self.waitUntil = os.clock() + 4
	end

	return g
end

return Sentosa
