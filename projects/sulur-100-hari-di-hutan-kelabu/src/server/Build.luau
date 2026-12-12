-- SULUR building: walls, spikes, traps, campfire, turret, beds, day machines.
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local State = require(script.Parent.State)
local World = require(script.Parent.World)
local Enemy = require(script.Parent.Enemy)

local Build = {}
Build.turrets = {}
Build.machines = {}
Build.beds = {}
Build.folder = nil

local BUILDABLES = {
	WallKit = { name = "Dinding Kayu", limit = 60 },
	SpikeKit = { name = "Paku Kayu", limit = 30 },
	BearTrap = { name = "Perangkap Beruang", limit = 12 },
	Campfire = { name = "Api Unggun", limit = 6 },
	TurretKit = { name = "Turret Otomatis", limit = 6 },
	BedStraw = { name = "Kasur Jerami", limit = 2 },
	BedComfort = { name = "Kasur Nyaman", limit = 2 },
	DayMachine1 = { name = "Mesin Hari Mk1", limit = 1 },
	DayMachine2 = { name = "Mesin Hari Mk2", limit = 1 },
	DayMachine3 = { name = "Mesin Hari Mk3", limit = 1 },
	DayMachine4 = { name = "Mesin Hari Mk4", limit = 1 },
	WorkbenchKit = { name = "Meja Kerja", limit = 4 },
}

function Build.init()
	Build.folder = Workspace:FindFirstChild("SulurBuilt")
	if not Build.folder then
		Build.folder = Instance.new("Folder")
		Build.folder.Name = "SulurBuilt"
		Build.folder.Parent = Workspace
	end
end

local function countOf(itemId)
	local n = 0
	for _, model in ipairs(Build.folder:GetChildren()) do
		if model:GetAttribute("BuildId") == itemId then n += 1 end
	end
	return n
end

function Build.canPlace(player, itemId)
	if not BUILDABLES[itemId] then return false, "bukan bangunan" end
	if PlayerData.count(player, itemId) <= 0 then return false, "item tidak ada" end
	if countOf(itemId) >= BUILDABLES[itemId].limit then return false, "batas " .. BUILDABLES[itemId].name .. " tercapai" end
	return true
end

local function makeModel(itemId, position, rotY)
	local model = Instance.new("Model")
	model.Name = itemId
	model:SetAttribute("BuildId", itemId)
	model.Parent = Build.folder

	local base = CFrame.new(position) * CFrame.Angles(0, rotY or 0, 0)

	if itemId == "WallKit" then
		local wall = Util.part(model, {
			Name = "Wall", Size = Vector3.new(10, 8, 1),
			CFrame = base * CFrame.new(0, 4, 0),
			Color = Color3.fromRGB(122, 92, 58), Material = Enum.Material.WoodPlanks,
		})
		for i = -1, 1 do
			Util.part(model, {
				Name = "Brace", Size = Vector3.new(0.6, 8, 1.2),
				CFrame = base * CFrame.new(i * 3.4, 4, 0.2),
				Color = Color3.fromRGB(96, 72, 46), Material = Enum.Material.Wood,
				CanCollide = false,
			})
		end
		model.PrimaryPart = wall
	elseif itemId == "SpikeKit" then
		local floor = Util.part(model, {
			Name = "Base", Size = Vector3.new(8, 0.5, 8),
			CFrame = base * CFrame.new(0, 0.25, 0),
			Color = Color3.fromRGB(104, 84, 54), Material = Enum.Material.Wood,
		})
		for i = -1, 1 do
			for j = -1, 1 do
				Util.part(model, {
					Name = "Spike", Size = Vector3.new(0.6, 3.4, 0.6),
					CFrame = base * CFrame.new(i * 2.4, 2, j * 2.4) * CFrame.Angles(math.rad(8), 0, math.rad(6)),
					Color = Color3.fromRGB(190, 176, 140), Material = Enum.Material.Wood,
					CanCollide = false,
				})
			end
		end
		model.PrimaryPart = floor
	elseif itemId == "BearTrap" then
		local plate = Util.part(model, {
			Name = "Plate", Size = Vector3.new(3.6, 0.3, 3.6),
			CFrame = base * CFrame.new(0, 0.2, 0),
			Color = Color3.fromRGB(96, 96, 104), Material = Enum.Material.Metal,
			Shape = Enum.PartType.Cylinder,
		})
		plate.CFrame = base * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90))
		for i = 0, 5 do
			local a = math.rad(i * 60)
			Util.part(model, {
				Name = "Jaw", Size = Vector3.new(0.4, 1.6, 0.4),
				CFrame = base * CFrame.new(math.cos(a) * 1.6, 0.9, math.sin(a) * 1.6) * CFrame.Angles(math.rad(-18), a, 0),
				Color = Color3.fromRGB(160, 160, 168), Material = Enum.Material.Metal,
				CanCollide = false,
			})
		end
		model.PrimaryPart = plate
		model:SetAttribute("Trap", true)
	elseif itemId == "Campfire" then
		local ring = Util.part(model, {
			Name = "Ring", Size = Vector3.new(4, 1, 4),
			CFrame = base * CFrame.new(0, 0.4, 0),
			Color = Color3.fromRGB(90, 88, 84), Material = Enum.Material.Rock,
			Shape = Enum.PartType.Cylinder,
		})
		ring.CFrame = base * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.rad(90))
		for i = 1, 4 do
			local a = math.rad(i * 45)
			Util.part(model, {
				Name = "Log", Size = Vector3.new(0.8, 3, 0.8),
				CFrame = base * CFrame.new(math.cos(a) * 0.7, 1.2, math.sin(a) * 0.7) * CFrame.Angles(math.rad(60), a, 0),
				Color = Color3.fromRGB(84, 60, 40), Material = Enum.Material.Wood,
				CanCollide = false,
			})
		end
		local flame = Util.part(model, {
			Name = "Flame", Size = Vector3.new(1.8, 2.6, 1.8),
			CFrame = base * CFrame.new(0, 2.2, 0),
			Color = Color3.fromRGB(255, 150, 60), Material = Enum.Material.Neon,
			CanCollide = false, CanQuery = false, Shape = Enum.PartType.Ball,
		})
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 170, 90)
		light.Brightness = 2
		light.Range = 26
		light.Parent = flame
		model.PrimaryPart = ring
		Util.prompt(ring, "build", itemId, "Api Unggun", "Masak", 1.5)
	elseif itemId == "TurretKit" then
		local basePart = Util.part(model, {
			Name = "Base", Size = Vector3.new(4, 1, 4),
			CFrame = base * CFrame.new(0, 0.5, 0),
			Color = Color3.fromRGB(80, 84, 82), Material = Enum.Material.DiamondPlate,
			Shape = Enum.PartType.Cylinder,
		})
		basePart.CFrame = base * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90))
		local pole = Util.part(model, {
			Name = "Pole", Size = Vector3.new(0.8, 5, 0.8),
			CFrame = base * CFrame.new(0, 3, 0),
			Color = Color3.fromRGB(90, 94, 92), Material = Enum.Material.Metal,
		})
		local head = Util.part(model, {
			Name = "Head", Size = Vector3.new(2.4, 1.8, 2.8),
			CFrame = base * CFrame.new(0, 6, 0),
			Color = Color3.fromRGB(70, 76, 74), Material = Enum.Material.Metal,
		})
		Util.part(model, {
			Name = "Barrel", Size = Vector3.new(0.5, 0.5, 3.4),
			CFrame = base * CFrame.new(0, 6, -2),
			Color = Color3.fromRGB(50, 52, 52), Material = Enum.Material.Metal,
			CanCollide = false,
		})
		Util.part(model, {
			Name = "Eye", Size = Vector3.new(0.7, 0.7, 0.4),
			CFrame = base * CFrame.new(0, 6.4, -1.4),
			Color = Color3.fromRGB(120, 255, 200), Material = Enum.Material.Neon,
			CanCollide = false, Shape = Enum.PartType.Ball,
		})
		model.PrimaryPart = basePart
		table.insert(Build.turrets, { model = model, head = head, base = base, last = 0 })
		Util.prompt(head, "turret", itemId, "Turret", "Aktifkan", 0)
	elseif itemId == "BedStraw" or itemId == "BedComfort" then
		local comfort = itemId == "BedComfort"
		local frame = Util.part(model, {
			Name = "Frame", Size = Vector3.new(4, 1, 7),
			CFrame = base * CFrame.new(0, 1.2, 0),
			Color = Color3.fromRGB(110, 84, 54), Material = Enum.Material.WoodPlanks,
		})
		Util.part(model, {
			Name = "Mattress", Size = Vector3.new(3.6, 0.8, 6.4),
			CFrame = base * CFrame.new(0, 2, 0),
			Color = comfort and Color3.fromRGB(150, 190, 230) or Color3.fromRGB(210, 190, 120),
			Material = Enum.Material.Fabric,
			CanCollide = false,
		})
		Util.part(model, {
			Name = "Pillow", Size = Vector3.new(2.4, 0.5, 1.4),
			CFrame = base * CFrame.new(0, 2.5, 2.4),
			Color = Color3.fromRGB(240, 240, 232), Material = Enum.Material.Fabric,
			CanCollide = false,
		})
		for _, off in ipairs({ Vector3.new(-1.7, 0, -3.2), Vector3.new(1.7, 0, -3.2), Vector3.new(-1.7, 0, 3.2), Vector3.new(1.7, 0, 3.2) }) do
			Util.part(model, {
				Name = "Leg", Size = Vector3.new(0.4, 1.2, 0.4),
				CFrame = base * CFrame.new(off.X, 0.6, off.Z),
				Color = Color3.fromRGB(80, 60, 40), Material = Enum.Material.Wood,
				CanCollide = false,
			})
		end
		model.PrimaryPart = frame
		table.insert(Build.beds, { model = model, level = comfort and 2 or 1 })
		Util.prompt(frame, "bed", comfort and "BedComfort" or "BedStraw", comfort and "Kasur Nyaman" or "Kasur Jerami", "Tidur", 1)
	elseif string.sub(itemId, 1, 9) == "DayMachine" then
		local mk = tonumber(string.sub(itemId, 10)) or 1
		local body = Util.part(model, {
			Name = "Body", Size = Vector3.new(5, 5, 5),
			CFrame = base * CFrame.new(0, 2.5, 0),
			Color = Color3.fromRGB(70, 78, 80), Material = Enum.Material.DiamondPlate,
		})
		Util.part(model, {
			Name = "Core", Size = Vector3.new(3, 3, 3),
			CFrame = base * CFrame.new(0, 2.6, 0),
			Color = Color3.fromRGB(110, 240, 210), Material = Enum.Material.Neon,
			CanCollide = false, Shape = Enum.PartType.Ball,
		})
		for i = 1, mk do
			Util.part(model, {
				Name = "Ring", Size = Vector3.new(5.6, 0.2, 5.6),
				CFrame = base * CFrame.new(0, 0.8 + i * 0.8, 0),
				Color = Color3.fromRGB(90, 220, 200), Material = Enum.Material.Neon,
				CanCollide = false, Shape = Enum.PartType.Cylinder,
			})
		end
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(120, 240, 210)
		light.Brightness = 1.4
		light.Range = 22
		light.Parent = body
		model.PrimaryPart = body
		table.insert(Build.machines, { model = model, mk = mk })
	elseif itemId == "WorkbenchKit" then
		local top = Util.part(model, {
			Name = "Top", Size = Vector3.new(8, 0.8, 4),
			CFrame = base * CFrame.new(0, 3.4, 0),
			Color = Color3.fromRGB(126, 92, 58), Material = Enum.Material.WoodPlanks,
		})
		for _, off in ipairs({ Vector3.new(-3.4, 0, -1.4), Vector3.new(3.4, 0, -1.4), Vector3.new(-3.4, 0, 1.4), Vector3.new(3.4, 0, 1.4) }) do
			Util.part(model, {
				Name = "Leg", Size = Vector3.new(0.6, 3.2, 0.6),
				CFrame = base * CFrame.new(off.X, 1.6, off.Z),
				Color = Color3.fromRGB(90, 66, 42), Material = Enum.Material.Wood,
			})
		end
		model.PrimaryPart = top
		Util.prompt(top, "workbench", "placed", "Meja Kerja", "Rakit", 0)
	end

	return model
end

function Build.place(player, itemId, position, rotY)
	local ok, why = Build.canPlace(player, itemId)
	if not ok then
		Net.push(player, "Notify", { text = "Tidak bisa: " .. tostring(why), kind = "warn" })
		return false
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	if (Util.flat(root.Position) - Util.flat(position)).Magnitude > 40 then
		Net.push(player, "Notify", { text = "Terlalu jauh.", kind = "warn" })
		return false
	end
	if Util.dist(position, Vector3.new(0, 0, 0)) > 130 then
		Net.push(player, "Notify", { text = "Hanya bisa membangun di area base.", kind = "warn" })
		return false
	end
	if not PlayerData.removeItem(player, itemId, 1) then return false end
	local y = World.surfaceY(position.X, position.Z)
	local model = makeModel(itemId, Vector3.new(position.X, y, position.Z), rotY)
	Net.push(player, "Notify", { text = "Dibangun: " .. BUILDABLES[itemId].name, kind = "build" })
	PlayerData.push(player)
	return true, model
end

function Build.machineCount()
	local n = 0
	for _, entry in ipairs(Build.machines) do
		if entry.model.Parent then n += 1 end
	end
	return math.min(4, n)
end

function Build.turretTick(dt)
	for i = #Build.turrets, 1, -1 do
		local turret = Build.turrets[i]
		if not turret.model.Parent then
			table.remove(Build.turrets, i)
		else
			local headPos = turret.head.Position
			local best, bestDist = nil, 70
			for _, model in ipairs(Enemy.alive) do
				local root = model.PrimaryPart
				if root then
					local d = (root.Position - headPos).Magnitude
					if d < bestDist then best, bestDist = model, d end
				end
			end
			if best then
				local target = best.PrimaryPart.Position
				turret.head.CFrame = CFrame.lookAt(headPos, Vector3.new(target.X, headPos.Y, target.Z))
				if os.clock() - turret.last > 0.5 then
					turret.last = os.clock()
					local hum = best:FindFirstChildOfClass("Humanoid")
					if hum then
						best:SetAttribute("LastAttacker", Players:GetPlayers()[1])
						hum:TakeDamage(14)
					end
					local tracer = Util.part(Workspace, {
						Name = "Tracer", Size = Vector3.new(0.16, 0.16, bestDist),
						CFrame = CFrame.lookAt(headPos, target),
						Color = Color3.fromRGB(150, 255, 210), Material = Enum.Material.Neon,
						CanCollide = false, CanQuery = false, CanTouch = false,
					})
					task.delay(0.08, function() tracer:Destroy() end)
				end
			end
		end
	end
end

function Build.bedLevel(player)
	local best = 0
	for _, bed in ipairs(Build.beds) do
		if bed.model.Parent then best = math.max(best, bed.level) end
	end
	return best
end

return Build
