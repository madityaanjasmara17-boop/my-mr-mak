-- SULUR shared server helpers.
local Workspace = game:GetService("Workspace")

local Util = {}

Util.RNG = Random.new(os.time() % 100000)

function Util.part(parent, props)
	local p = Instance.new(props.Class or "Part")
	p.Name = props.Name or "Part"
	p.Anchored = props.Anchored ~= false
	p.Size = props.Size or Vector3.new(1, 1, 1)
	p.CFrame = props.CFrame or CFrame.new(props.Position or Vector3.new())
	p.Color = props.Color or Color3.fromRGB(200, 200, 200)
	p.Material = props.Material or Enum.Material.SmoothPlastic
	p.Transparency = props.Transparency or 0
	if props.Shape then p.Shape = props.Shape end
	if props.CanCollide ~= nil then p.CanCollide = props.CanCollide end
	if props.CanQuery ~= nil then p.CanQuery = props.CanQuery end
	if props.CanTouch ~= nil then p.CanTouch = props.CanTouch end
	if props.CastShadow ~= nil then p.CastShadow = props.CastShadow end
	if props.Reflectance then p.Reflectance = props.Reflectance end
	if props.TopSurface ~= nil then p.TopSurface = props.TopSurface end
	p.Parent = parent
	return p
end

function Util.weld(a, b)
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = a
	return w
end

function Util.surfaceY(x, z)
	local hit = Workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -800, 0))
	return hit and hit.Position.Y or 8
end

function Util.flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

function Util.dist(a, b)
	return (Util.flat(a) - Util.flat(b)).Magnitude
end

function Util.unitTo(a, b)
	local d = Util.flat(b) - Util.flat(a)
	if d.Magnitude < 0.01 then return Vector3.new(0, 0, 1) end
	return d.Unit
end

function Util.pickWeighted(list)
	local total = 0
	for _, entry in ipairs(list) do total += entry.weight end
	local roll = Util.RNG:NextNumber() * total
	for _, entry in ipairs(list) do
		roll -= entry.weight
		if roll <= 0 then return entry.value end
	end
	return list[#list].value
end

function Util.clampInt(n, lo, hi)
	return math.clamp(math.floor(tonumber(n) or 0), lo, hi)
end

function Util.fmtTime(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- A ProximityPrompt with the SULUR action attributes baked in.
function Util.prompt(part, action, id, objectText, actionText, hold, extra)
	part:SetAttribute("SulurAction", action)
	part:SetAttribute("SulurId", tostring(id or ""))
	if extra then
		for k, v in pairs(extra) do
			part:SetAttribute(k, v)
		end
	end
	local existing = part:FindFirstChildOfClass("ProximityPrompt")
	if existing then existing:Destroy() end
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = actionText or "Gunakan"
	pr.ObjectText = objectText or part.Name
	pr.HoldDuration = hold or 0
	pr.MaxActivationDistance = 14
	pr.RequiresLineOfSight = false
	pr.Parent = part
	return pr
end

-- Find the nearest SulurAction part to a position.
function Util.nearestAction(position, maxDist)
	local best, bestDist = nil, maxDist or 20
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("SulurAction") then
			local dist = (d.Position - position).Magnitude
			if dist < bestDist then
				best, bestDist = d, dist
			end
		end
	end
	return best, bestDist
end

return Util
