-- Cosmetic unlocks from Reputation (GDD 10): the pick-up's paint and the crew vest.
-- Level 2 teal paint, level 7 maroon; level 5 senior crew vest, level 10 foreman vest.
-- The best level in the crew picks the paint; each player wears their own vest.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Crew = require(script.Parent.Crew)
local Profile = require(script.Parent.Profile)
local Truck = require(script.Parent.Truck)

local Cosmetics = {}

local function level(player: Player): number
	if Config.STUDIO and Config.TEST_UNLOCK_ALL then
		return #Config.REP_LEVELS
	end
	return Profile.level(Profile.get(player).rep)
end

local function paintFor(lv: number): string
	if lv >= 7 then
		return "Marun"
	elseif lv >= 2 then
		return "Toska"
	end
	return "Biru"
end

function Cosmetics.paintTruck(truck: Model?)
	if not truck then
		return
	end
	local best = 1
	for _, s in Crew.list() do
		best = math.max(best, level(s.player))
	end
	local color = Truck.PAINTS[paintFor(best)]
	for _, p in truck:GetDescendants() do
		if p:IsA("BasePart") then
			if p:GetAttribute("Painted") == nil then
				p:SetAttribute("Painted", p.Color == Truck.PAINTS.Biru)
			end
			if p:GetAttribute("Painted") then
				p.Color = color
			end
		end
	end
end

local VESTS = {
	{ min = 10, color = Color3.fromRGB(30, 28, 26), trim = Color3.fromRGB(212, 170, 70), name = "Mandor" },
	{ min = 5, color = Color3.fromRGB(60, 110, 70), trim = Color3.fromRGB(230, 230, 200), name = "Kru Senior" },
	{ min = 1, color = Color3.fromRGB(220, 110, 30), trim = Color3.fromRGB(230, 230, 200), name = "Kru" },
}

function Cosmetics.dress(s: any)
	local char = s.player.Character
	local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")) :: BasePart?
	if not torso then
		return
	end
	local old = char:FindFirstChild("RSVest")
	if old then
		old:Destroy()
	end
	local lv = level(s.player)
	local vest = VESTS[#VESTS]
	for _, v in VESTS do
		if lv >= v.min then
			vest = v
			break
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "RSVest"
	local function piece(size: Vector3, offset: CFrame, color: Color3)
		local p = Instance.new("Part")
		p.Name = "Rompi"
		p.Size = size
		p.CFrame = torso.CFrame * offset
		p.Color = color
		p.Material = Enum.Material.Fabric
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CollisionGroup = "Player"
		local w = Instance.new("WeldConstraint")
		w.Part0 = torso
		w.Part1 = p
		w.Parent = p
		p.Parent = folder
	end
	piece(torso.Size + Vector3.new(0.12, -0.1, 0.12), CFrame.new(0, -0.05, 0), vest.color)
	piece(Vector3.new(torso.Size.X + 0.14, 0.18, torso.Size.Z + 0.14), CFrame.new(0, -torso.Size.Y * 0.15, 0), vest.trim)
	folder.Parent = char
	char:SetAttribute("Uniform", vest.name)
end

return Cosmetics
