-- SULUR build mode: ghost preview, grid snap, rotation, placement.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Net = require(script.Parent.Net)
local Theme = require(script.Parent.Theme)
local HUD = require(script.Parent.HUD)

local player = Players.LocalPlayer
local BuildMode = {}

BuildMode.active = false
BuildMode.itemId = nil
BuildMode.rotation = 0
BuildMode.ghost = nil
BuildMode.gui = nil
BuildMode.label = nil
BuildMode.onExit = nil

local SIZES = {
	WallKit = Vector3.new(10, 8, 1),
	SpikeKit = Vector3.new(8, 3.5, 8),
	BearTrap = Vector3.new(4, 1, 4),
	Campfire = Vector3.new(4, 3, 4),
	TurretKit = Vector3.new(4, 7, 4),
	BedStraw = Vector3.new(4, 3, 7),
	BedComfort = Vector3.new(4, 3, 7),
	DayMachine1 = Vector3.new(5.5, 5.5, 5.5),
	DayMachine2 = Vector3.new(5.5, 5.5, 5.5),
	DayMachine3 = Vector3.new(5.5, 5.5, 5.5),
	DayMachine4 = Vector3.new(5.5, 5.5, 5.5),
	WorkbenchKit = Vector3.new(8, 4, 4),
}

local NAMES = {
	WallKit = "Dinding Kayu",
	SpikeKit = "Paku Kayu",
	BearTrap = "Perangkap Beruang",
	Campfire = "Api Unggun",
	TurretKit = "Turret Otomatis",
	BedStraw = "Kasur Jerami",
	BedComfort = "Kasur Nyaman",
	DayMachine1 = "Mesin Hari Mk1",
	DayMachine2 = "Mesin Hari Mk2",
	DayMachine3 = "Mesin Hari Mk3",
	DayMachine4 = "Mesin Hari Mk4",
	WorkbenchKit = "Meja Kerja",
}

local function groundPoint()
	local camera = Workspace.CurrentCamera
	if not camera then return nil end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude = {}
	if player.Character then table.insert(exclude, player.Character) end
	if BuildMode.ghost then table.insert(exclude, BuildMode.ghost) end
	params.FilterDescendantsInstances = exclude
	params.IgnoreWater = true
	local result = Workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * 260, params)
	if result then return result.Position end
	local dir = camera.CFrame.LookVector
	if dir.Y >= -0.05 then return nil end
	local t = (8 - camera.CFrame.Position.Y) / dir.Y
	if t < 0 then return nil end
	return camera.CFrame.Position + dir * t
end

local function validAt(position)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	local flatPlayer = Vector3.new(root.Position.X, 0, root.Position.Z)
	local flatPos = Vector3.new(position.X, 0, position.Z)
	if (flatPlayer - flatPos).Magnitude > 40 then return false end
	if Vector3.new(position.X, 0, position.Z).Magnitude > 130 then return false end
	return true
end

local function updateGhost()
	if not BuildMode.active or not BuildMode.ghost then return end
	local ground = groundPoint()
	if not ground then
		BuildMode.ghost.Transparency = 1
		return
	end
	local size = SIZES[BuildMode.itemId] or Vector3.new(4, 4, 4)
	local snapped = Vector3.new(math.floor(ground.X / 2 + 0.5) * 2, ground.Y, math.floor(ground.Z / 2 + 0.5) * 2)
	BuildMode.ghost.Size = size
	BuildMode.ghost.CFrame = CFrame.new(snapped + Vector3.new(0, size.Y / 2, 0)) * CFrame.Angles(0, BuildMode.rotation, 0)
	BuildMode.ghost.Transparency = 0.55
	local ok = validAt(snapped)
	BuildMode.ghost.Color = ok and Color3.fromRGB(120, 230, 150) or Color3.fromRGB(230, 90, 70)
	if BuildMode.label then
		BuildMode.label.TextColor3 = ok and Theme.c.moss or Theme.c.blood
	end
end

local function cleanup()
	if BuildMode.ghost then
		BuildMode.ghost:Destroy()
		BuildMode.ghost = nil
	end
	if BuildMode.label then
		BuildMode.label.Visible = false
	end
	BuildMode.active = false
	BuildMode.itemId = nil
	if BuildMode.onExit then BuildMode.onExit() end
end

function BuildMode.enter(itemId)
	if not SIZES[itemId] then return end
	if BuildMode.active then cleanup() end
	BuildMode.active = true
	BuildMode.itemId = itemId
	BuildMode.rotation = 0

	local ghost = Instance.new("Part")
	ghost.Name = "SulurGhost"
	ghost.Anchored = true
	ghost.CanCollide = false
	ghost.CanQuery = false
	ghost.CanTouch = false
	ghost.CastShadow = false
	ghost.Material = Enum.Material.ForceField
	ghost.Color = Color3.fromRGB(120, 230, 150)
	ghost.Transparency = 0.55
	ghost.Size = SIZES[itemId]
	ghost.Parent = Workspace
	BuildMode.ghost = ghost

	if BuildMode.label then
		BuildMode.label.Visible = true
		BuildMode.label.Text = "MENEMPATKAN " .. string.upper(NAMES[itemId] or itemId) .. "   ·   R PUTAR   ·   KLIK TEMPATKAN   ·   KLIK KANAN BATAL"
	end
	HUD.notify({ text = "Mode bangun: " .. (NAMES[itemId] or itemId) .. ". R memutar, klik kanan batal.", kind = "build" })
	updateGhost()
end

function BuildMode.cancel()
	if BuildMode.active then cleanup() end
end

function BuildMode.init(playerGui)
	local gui = Instance.new("ScreenGui")
	gui.Name = "SulurBuild"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 11
	gui.Parent = playerGui
	BuildMode.gui = gui

	BuildMode.label = Theme.text(gui, {
		Size = UDim2.fromOffset(760, 22),
		Position = UDim2.new(0.5, 0, 1, -106),
		AnchorPoint = Vector2.new(0.5, 0),
		Font = Theme.mono,
		TextSize = 11,
		TextColor3 = Theme.c.moss,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.4,
		TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		Text = "",
		Visible = false,
		ZIndex = 15,
	})

	UserInputService.InputBegan:Connect(function(input, processed)
		if not BuildMode.active then return end
		if input.KeyCode == Enum.KeyCode.R then
			BuildMode.rotation += math.rad(45)
			if BuildMode.rotation >= math.pi * 2 then BuildMode.rotation -= math.pi * 2 end
			updateGhost()
		elseif input.KeyCode == Enum.KeyCode.Escape then
			cleanup()
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not processed then
			local ground = groundPoint()
			if not ground then return end
			local snapped = Vector3.new(math.floor(ground.X / 2 + 0.5) * 2, ground.Y, math.floor(ground.Z / 2 + 0.5) * 2)
			if not validAt(snapped) then
				HUD.notify({ text = "Tempat tidak valid. Terlalu jauh atau di luar base.", kind = "warn" })
				return
			end
			Net.send("Place", { item = BuildMode.itemId, position = snapped, rotation = BuildMode.rotation })
			local itemId = BuildMode.itemId
			cleanup()
			HUD.notify({ text = "Menempatkan " .. (NAMES[itemId] or itemId) .. "...", kind = "build" })
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 and not processed then
			cleanup()
		end
	end)

	RunService.RenderStepped:Connect(function()
		if BuildMode.active then updateGhost() end
	end)
end

return BuildMode
