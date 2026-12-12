-- Noise (GDD 5.1). Every action makes a ring of sound with a radius in studs. A wall
-- between the source and a listener halves the radius, a closed door keeps 30 %; rain
-- keeps 70 %. Listeners (the Penunggu) hear a sound when they stand inside its ring.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Crew = require(script.Parent.Crew)

local Noise = {}

Noise.listeners = {} :: { any }
Noise.house = nil :: any
Noise.global = 1 -- rain etc.
Noise.lastLoud = 0 -- last time a sound above the quiet radius was made
Noise.history = {} :: { any } -- recent noises (for hunts and the Arwah knock)

local params: RaycastParams? = nil

function Noise.setHouse(house: any?)
	Noise.house = house
	Noise.listeners = {}
	Noise.history = {}
	Noise.global = 1
	if house then
		local p = RaycastParams.new()
		p.FilterType = Enum.RaycastFilterType.Include
		p.FilterDescendantsInstances = { house.model.Shell, house.model.Doors }
		params = p
	else
		params = nil
	end
end

function Noise.addListener(l: any)
	table.insert(Noise.listeners, l)
end

function Noise.removeListener(l: any)
	local i = table.find(Noise.listeners, l)
	if i then
		table.remove(Noise.listeners, i)
	end
end

-- How far a sound of `radius` reaches from `from` toward `to` after walls and doors.
function Noise.effective(from: Vector3, to: Vector3, radius: number): number
	local dist = (to - from).Magnitude
	if dist > radius or not params then
		return if params then 0 else radius
	end
	local factor = 1
	local seen = {}
	local origin = from
	for _ = 1, 12 do
		local dir = to - origin
		if dir.Magnitude < 0.05 then
			break
		end
		local hit = workspace:Raycast(origin, dir, params)
		if not hit then
			break
		end
		local part = hit.Instance
		local wallId = part:GetAttribute("WallId")
		if wallId and CollectionService:HasTag(part, "Wall") then
			if not seen[wallId] then
				seen[wallId] = true
				factor *= Config.MUFFLE_WALL
			end
		elseif CollectionService:HasTag(part, "DoorPanel") then
			local door = part.Parent
			local key = door and door:GetFullName() or part:GetFullName()
			if door and not door:GetAttribute("Open") and not door:GetAttribute("Broken") and not seen[key] then
				seen[key] = true
				factor *= Config.MUFFLE_DOOR
			end
		end
		if radius * factor < dist then
			return radius * factor
		end
		origin = hit.Position + dir.Unit * 0.02
	end
	return radius * factor
end

-- info: { kind, player?, ghostCause? }. Returns the effective radius used.
function Noise.emit(pos: Vector3, radius: number, info: any?): number
	local i = info or {}
	local r = radius * Noise.global
	i.pos = pos
	i.radius = r
	i.t = os.clock()
	if r > Config.WRATH_QUIET_RADIUS then
		Noise.lastLoud = os.clock()
	end
	if i.player then
		local s = Crew.get(i.player)
		if s then
			s.lastNoise = { pos = pos, t = i.t, radius = r }
		end
		if i.ring ~= false then
			Crew.push(i.player, "Noise", { r = r, kind = i.kind })
		end
	end
	table.insert(Noise.history, i)
	if #Noise.history > 40 then
		table.remove(Noise.history, 1)
	end
	for _, l in table.clone(Noise.listeners) do
		if l.active ~= false and l.ear then
			local ear = l:ear()
			if ear then
				local reach = Noise.effective(pos, ear, r * (l.hearing or 1))
				if (ear - pos).Magnitude <= reach then
					l:hear(i)
				end
			end
		end
	end
	return r
end

return Noise
