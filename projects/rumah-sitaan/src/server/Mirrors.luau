-- Reflective surfaces of the current house: mirrors (can be covered with a cloth, hold E
-- 3 s), dead TV screens and window glass. Nyonya di Cermin lives in them.

local CollectionService = game:GetService("CollectionService")

local Crew = require(script.Parent.Crew)

local Mirrors = {}

Mirrors.house = nil :: any

function Mirrors.reset(house: any)
	Mirrors.house = house
	for _, m in house.mirrors do
		m:SetAttribute("Covered", false)
		m:SetAttribute("Haunted", false)
		m:SetAttribute("Fog", 0)
		local cloth = m.Parent and m.Parent:FindFirstChild("KainCermin")
		if cloth then
			cloth:Destroy()
		end
		m:SetAttribute("Kind", "Mirror")
		CollectionService:AddTag(m, "Interact")
	end
	for _, r in house.reflective do
		r:SetAttribute("Haunted", false)
		r:SetAttribute("Fog", 0)
	end
end

function Mirrors.cover(mirror: BasePart, s: any)
	if mirror:GetAttribute("Covered") then
		return
	end
	mirror:SetAttribute("Covered", true)
	mirror:SetAttribute("Haunted", false)
	local cloth = Instance.new("Part")
	cloth.Name = "KainCermin"
	cloth.Anchored = true
	cloth.CanCollide = false
	cloth.CanQuery = false
	cloth.Size = mirror.Size + Vector3.new(0.4, 0.4, 0.06)
	cloth.CFrame = mirror.CFrame * CFrame.new(0, -0.1, -0.06)
	cloth.Color = Color3.fromRGB(228, 222, 206)
	cloth.Material = Enum.Material.Fabric
	cloth.Parent = mirror.Parent
	CollectionService:RemoveTag(mirror, "Interact")
	Crew.cue("curtain", mirror.Position)
	Crew.toast(s.player, "Cermin ditutup kain.", "good")
end

-- Every surface Nyonya can appear in right now (windows only once the house is Murka).
function Mirrors.hosts(includeWindows: boolean): { BasePart }
	local house = Mirrors.house
	if not house then
		return {}
	end
	local out = {}
	for _, m in house.mirrors do
		if not m:GetAttribute("Covered") then
			table.insert(out, m)
		end
	end
	for _, r in house.reflective do
		if CollectionService:HasTag(r, "TVScreen") or includeWindows then
			table.insert(out, r)
		end
	end
	return out
end

return Mirrors
