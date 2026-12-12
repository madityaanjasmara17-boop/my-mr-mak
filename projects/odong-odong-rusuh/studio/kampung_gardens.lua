-- Odong-Odong Rusuh · Kampung gardens v2
-- The village houses sit right on the lane, so the yard is a narrow front
-- strip plus the side gap between neighbours.  Each house gets: flowerbeds
-- flanking the door, pots on the terrace edge, a banana plant and bamboo in
-- the side gap, a bin, a boundary fence and a clothesline where missing.
-- Parented inside the house model as "Kebun"; re-running rebuilds it.

local SS = game:GetService("ServerStorage")
local clone = SS:FindFirstChild("MapKit"):Clone()
clone.Name = "MapKitRun"
clone.Parent = SS
local Kit = require(clone)

local function C(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local map = workspace:FindFirstChild("Map")
local kamp = map:FindFirstChild("Kampung")

local function countParts(root)
	local n = 0
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end

local before = countParts(workspace)

-- occupancy: every part that belongs to the map but not to a Kebun
local occupied = {}
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("BasePart") and not (d:FindFirstAncestor("Kebun")) then
		table.insert(occupied, d)
	end
end
local function isFree(p, radius)
	for _, o in ipairs(occupied) do
		local op = o.Position
		if math.abs(op.Y - p.Y) < 9 and (Vector3.new(op.X, 0, op.Z) - Vector3.new(p.X, 0, p.Z)).Magnitude < radius + math.max(o.Size.X, o.Size.Z) * 0.5 then
			return false
		end
	end
	return true
end

local potFlowers = {
	Color3.fromRGB(232, 92, 96),
	Color3.fromRGB(246, 196, 84),
	Color3.fromRGB(214, 128, 214),
	Color3.fromRGB(240, 132, 74),
	Color3.fromRGB(250, 246, 240),
}
local binColors = {
	Color3.fromRGB(66, 112, 92),
	Color3.fromRGB(92, 118, 150),
	Color3.fromRGB(150, 96, 78),
}

-- banana plant: soft trunk plus four broad drooping leaves
local function banana(parent, pos, scale, seed, C)
	scale = scale or 1
	local rng = Random.new(seed or 11)
	local m = Kit.model(parent, "PohonPisang")
	local base = Vector3.new(pos.X, pos.Y or 0, pos.Z)
	Kit.cyl(m, 6.4 * scale, 0.75 * scale, CFrame.new(base + Vector3.new(0, 3.2 * scale, 0)), {
		mat = Enum.Material.Grass, color = C(150, 168, 96), name = "Batang",
	})
	for i = 1, 5 do
		local a = (i / 5) * math.pi * 2 + rng:NextNumber(-0.25, 0.25)
		local lift = rng:NextNumber(0.55, 0.95)
		local len = rng:NextNumber(3.0, 4.2) * scale
		local leaf = Kit.part(m, Vector3.new(1.9 * scale, 0.12 * scale, len), CFrame.new(
			base + Vector3.new(math.cos(a) * len * 0.42, 5.6 * scale + lift * 1.1, math.sin(a) * len * 0.42)
		) * CFrame.Angles(0, -a + math.pi * 0.5, math.rad(-24 - rng:NextNumber(0, 14))), {
			mat = Enum.Material.LeafyGrass,
			color = (i % 2 == 0) and Kit.leaf2 or Kit.leaf4,
			name = "Daun",
			castShadows = true,
		})
		leaf.Shape = Enum.PartType.Block
	end
	Kit.ball(m, Vector3.new(1.1, 1.6, 1.1) * scale, CFrame.new(base + Vector3.new(0.5, 2.6, 0.4)), {
		mat = Enum.Material.LeafyGrass, color = C(214, 206, 118), name = "Jantung", castShadows = false,
	})
	return m
end

local built, parts = 0, 0

for i, house in ipairs(kamp:GetChildren()) do
	if house:IsA("Model") then
		local badan = house:FindFirstChild("Badan", true)
		local pintu = house:FindFirstChild("Pintu", true)
		if badan and pintu then
			local old = house:FindFirstChild("Kebun")
			if old then old:Destroy() end

			local F = ((pintu.Position - badan.Position) * Vector3.new(1, 0, 1)).Unit
			local S = Vector3.new(-F.Z, 0, F.X)
			local O = Vector3.new(pintu.Position.X, 0, pintu.Position.Z)

			-- body half extent along the facade
			local bcf = badan.CFrame
			local halfS = (math.abs(bcf.XVector:Dot(S)) * badan.Size.X + math.abs(bcf.ZVector:Dot(S)) * badan.Size.Z) * 0.5
			local halfF = (math.abs(bcf.XVector:Dot(F)) * badan.Size.X + math.abs(bcf.ZVector:Dot(F)) * badan.Size.Z) * 0.5

			local kebun = Instance.new("Model")
			kebun.Name = "Kebun"
			kebun.Parent = house

			local function at(forward, lateral)
				return Vector3.new(O.X, 0, O.Z) + F * forward + S * lateral
			end

			-- flowerbeds flanking the door, against the facade
			local longAxis, shortAxis = 3.0, 1.2
			local facingX = math.abs(F.X) > 0.5
			local bw = facingX and shortAxis or longAxis
			local bd = facingX and longAxis or shortAxis
			for _, side in ipairs({ -1, 1 }) do
				Kit.flowerbed(kebun, at(1.1, side * (halfS * 0.55)), bw, bd, 0.85)
			end

			-- pots at the outer edge of the terrace
			for _, side in ipairs({ -1, 1 }) do
				Kit.pot(kebun, at(0.85, side * (halfS * 0.34)), 0.95, potFlowers[(i + (side > 0 and 1 or 0)) % #potFlowers + 1])
			end

			-- side gap, alternate sides so the street does not look stamped
			local side = (i % 2 == 0) and 1 or -1
			local gapStart = halfS + 1.6
			local banPos = at(-2.2, side * gapStart)
			if isFree(banPos, 2.4) then
				banana(kebun, banPos, 0.85, i * 13 + 7, C)
			end
			local bamPos = at(-7.0, side * gapStart)
			if isFree(bamPos, 2.2) then
				Kit.bamboo(kebun, bamPos, 3, 0.55, i * 17 + 3)
			end
			local bushPos = at(1.0, -side * (halfS + 2.0))
			if isFree(bushPos, 1.8) then
				Kit.bush(kebun, bushPos, 0.8)
			end

			local binPos = at(2.0, side * (halfS + 1.4))
			if isFree(binPos, 1.6) then
				Kit.bin(kebun, binPos, binColors[i % #binColors + 1])
			end

			-- boundary fence between this house and the next, in the side gap
			local fenceS = side * (halfS + 2.6)
			local p0 = at(-10.0, fenceS)
			local p1 = at(-1.0, fenceS)
			if isFree((p0 + p1) * 0.5, 1.4) then
				Kit.fenceLine(kebun, p0, p1, 2.3, Kit.wood)
			end

			-- clothesline only where the house has none
			local hasLaundry = false
			for _, d in ipairs(house:GetDescendants()) do
				if d.Name:find("Jemuran") then
					hasLaundry = true
					break
				end
			end
			if not hasLaundry then
				local l0 = at(1.0, -side * (halfS + 3.4))
				if isFree(l0, 1.6) and isFree(l0 + F * 5.0, 1.6) then
					Kit.laundry(kebun, l0, -F, 5.0)
				end
			end

			built += 1
			parts += countParts(kebun)
			for _, d in ipairs(kebun:GetDescendants()) do
				if d:IsA("BasePart") then table.insert(occupied, d) end
			end
		end
	end
end

clone:Destroy()
return {
	houses = built,
	gardenParts = parts,
	partsBefore = before,
	partsAfter = countParts(workspace),
}
