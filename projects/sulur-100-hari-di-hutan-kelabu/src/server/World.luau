-- SULUR world access: folders, ground queries, boundary radius, spawn ring.
local Workspace = game:GetService("Workspace")

local World = {}

World.refs = {}
World.nodes = {}      -- resource hit parts
World.chests = {}     -- chest hit parts
World.vaults = {}     -- vault hit parts
World.nests = {}      -- nest hit parts
World.notes = {}
World.bosses = {}

function World.init()
	local sulur = Workspace:WaitForChild("SULUR", 10)
	assert(sulur, "SULUR folder missing")
	local world = sulur:WaitForChild("World")
	World.refs.sulur = sulur
	World.refs.world = world
	World.refs.tiles = world:WaitForChild("Tiles")
	World.refs.pads = world:WaitForChild("Pads")
	World.refs.water = world:FindFirstChild("Water")
	World.refs.deco = world:FindFirstChild("Decoration")
	World.refs.base = world:FindFirstChild("Base")
	World.refs.zones = world:FindFirstChild("Zones")
	World.refs.bossSites = world:FindFirstChild("BossSites")
	World.refs.markers = world:FindFirstChild("Markers")
	World.refs.wall = world:FindFirstChild("CloudWall")

	World.nodes, World.chests, World.vaults, World.nests, World.notes, World.bosses = {}, {}, {}, {}, {}, {}
	for _, d in ipairs(world:GetDescendants()) do
		if d:IsA("BasePart") then
			local action = d:GetAttribute("SulurAction")
			if action == "resource" then
				table.insert(World.nodes, d)
			elseif action == "chest" then
				table.insert(World.chests, d)
			elseif action == "vault" then
				table.insert(World.vaults, d)
			elseif action == "nest" then
				table.insert(World.nests, d)
			elseif action == "note" then
				table.insert(World.notes, d)
			elseif action == "boss" then
				table.insert(World.bosses, d)
			end
		end
	end
	return World
end

function World.surfaceY(x, z)
	local hit = Workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -800, 0))
	return hit and hit.Position.Y or 8
end

function World.baseCenter()
	local base = World.refs.base
	if base and base:GetAttribute("GroundY") then
		return Vector3.new(0, base:GetAttribute("GroundY"), 0)
	end
	return Vector3.new(0, 8, 0)
end

-- Move the fog bank and its blockers to a new radius.
function World.setRadius(radius)
	local wall = World.refs.wall
	if not wall then return end
	local old = wall:GetAttribute("Radius") or radius
	if old <= 0 then old = radius end
	local scale = radius / old
	for _, folder in ipairs(wall:GetChildren()) do
		for _, part in ipairs(folder:GetChildren()) do
			if part:IsA("BasePart") then
				local pos = part.Position
				part.Position = Vector3.new(pos.X * scale, pos.Y, pos.Z * scale)
			end
		end
	end
	wall:SetAttribute("Radius", radius)
end

-- Positions on a ring around the base, avoiding the safe zone.
function World.ringPositions(count, minRadius, maxRadius)
	local out = {}
	local base = World.baseCenter()
	for i = 1, count do
		local ang = (i / count) * math.pi * 2 + math.rad(math.random(-14, 14))
		local r = minRadius + math.random() * math.max(1, maxRadius - minRadius)
		local x = base.X + math.cos(ang) * r
		local z = base.Z + math.sin(ang) * r
		table.insert(out, Vector3.new(x, World.surfaceY(x, z) + 3, z))
	end
	return out
end

function World.zoneFolder(zoneId)
	local zones = World.refs.zones
	if not zones then return nil end
	for _, folder in ipairs(zones:GetChildren()) do
		if folder:GetAttribute("ZoneId") == zoneId then
			return folder
		end
	end
	return nil
end

function World.clearEnemies()
	local folder = Workspace:FindFirstChild("SulurEnemies")
	if folder then
		for _, m in ipairs(folder:GetChildren()) do
			m:Destroy()
		end
	end
end

return World
