-- Builds Workspace.RumahSitaan: every house with its street, and the warehouse with the
-- lobby yard. The server rebuilds it when Config.LEVEL_VERSION differs from the place's
-- copy; `sync-studio --level` builds it in Edit mode so it is visible and saved.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local HouseBuilder = require(script.Parent.HouseBuilder)
local HouseData = require(script.Parent.HouseData)
local Warehouse = require(script.Parent.Warehouse)

local Level = {}

Level.ORDER = { "Petak", "Jahit", "Ruko", "Loji", "Rusun", "Gudang" }

function Level.build(force: boolean?): Model
	local existing = Workspace:FindFirstChild("RumahSitaan")
	if existing and existing:GetAttribute("Version") == Config.LEVEL_VERSION and not force then
		return existing :: Model
	end
	if existing then
		existing:Destroy()
	end
	local root = Instance.new("Model")
	root.Name = "RumahSitaan"
	local houses = Instance.new("Folder")
	houses.Name = "Houses"
	houses.Parent = root
	for _, id in Level.ORDER do
		local def = HouseData[id]
		if def then
			HouseBuilder.build(def, houses)
		end
	end
	Warehouse.build(root)
	root:SetAttribute("Version", Config.LEVEL_VERSION)
	root.Parent = Workspace
	return root
end

-- Runtime tables for every built house.
function Level.index(): { [string]: any }
	local root = Workspace:WaitForChild("RumahSitaan")
	local out = {}
	for _, id in Level.ORDER do
		local def = HouseData[id]
		local model = def and root.Houses:FindFirstChild(id)
		if def and model then
			out[id] = HouseBuilder.index(def, model)
		end
	end
	return out
end

function Level.applyLighting()
	Lighting.ClockTime = 0.4
	Lighting.Brightness = 0.25
	Lighting.Ambient = Color3.fromRGB(10, 10, 14)
	Lighting.OutdoorAmbient = Color3.fromRGB(26, 28, 38)
	Lighting.EnvironmentDiffuseScale = 0.15
	Lighting.EnvironmentSpecularScale = 0.4
	Lighting.GlobalShadows = true
	Lighting.FogStart = 20
	Lighting.FogEnd = 260
	Lighting.FogColor = Color3.fromRGB(10, 12, 18)
	Lighting.ExposureCompensation = 0
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.36
	atmosphere.Offset = 0.1
	atmosphere.Color = Color3.fromRGB(26, 30, 44)
	atmosphere.Decay = Color3.fromRGB(14, 14, 22)
	atmosphere.Glare = 0
	atmosphere.Haze = 1.4
	atmosphere.Parent = Lighting
	local cc = Lighting:FindFirstChild("RSGrade") :: ColorCorrectionEffect?
	if not cc then
		cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "RSGrade"
		cc.Parent = Lighting
	end
	local grade = cc :: ColorCorrectionEffect
	grade.Saturation = -0.25
	grade.Contrast = 0.12
	grade.TintColor = Color3.fromRGB(226, 232, 255)
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.4
	bloom.Size = 20
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
end

return Level
