-- Odong-Odong Rusuh · vehicle chase camera
-- While the local player sits anywhere on the train, the camera runs a
-- smoothed chase rig behind the chassis and ghosts the roof canopy so the
-- driver can see the road. Everything is local: other players see the roof.
-- Source of truth: StarterPlayer.StarterPlayerScripts.OdongClient.VehicleCameraClient

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera or Workspace:WaitForChild("CurrentCamera")

local BASE_FOV = camera.FieldOfView
local DIST, HEIGHT, LOOK_AHEAD = 15.5, 7.6, 7.0
local CANOPY_ALPHA = 0.45

local currentSeat, chassis
local camPos, camLook
local fades = {}

local function collectCanopy(model)
	local list = {}
	if not model then return list end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			local n = d.Name
			if n == "RoofCanopy" or n:find("Kanopi") or n:find("Canopy") or n:find("Tenda") then
				table.insert(list, d)
			end
		end
	end
	return list
end

local function refreshFades()
	fades = {}
	if not currentSeat then return end
	local model = currentSeat:FindFirstAncestorOfClass("Model")
	for _, part in ipairs(collectCanopy(model)) do fades[part] = 0 end
	local origin = chassis and chassis.Position or Vector3.zero
	for _, m in ipairs(Workspace:GetChildren()) do
		if m:IsA("Model") and m.Name:find("Gerbong") then
			local p = m.PrimaryPart
			if p and (p.Position - origin).Magnitude < 70 then
				for _, part in ipairs(collectCanopy(m)) do fades[part] = 0 end
			end
		end
	end
end

local function applyFades(alpha, dt)
	for part, current in pairs(fades) do
		if part.Parent then
			local nextValue = current + (alpha - current) * math.min(dt * 6, 1)
			fades[part] = nextValue
			part.LocalTransparencyModifier = nextValue
		else
			fades[part] = nil
		end
	end
end

local function release(hum)
	currentSeat, chassis = nil, nil
	camPos, camLook = nil, nil
	for part in pairs(fades) do
		if part.Parent then part.LocalTransparencyModifier = 0 end
	end
	fades = {}
	camera.CameraType = Enum.CameraType.Custom
	if hum and hum.Parent then camera.CameraSubject = hum end
	camera.FieldOfView = BASE_FOV
end

RunService.RenderStepped:Connect(function(dt)
	camera = Workspace.CurrentCamera or camera
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	local model = seat and seat:FindFirstAncestorOfClass("Model")

	if not (seat and seat:IsA("VehicleSeat") and model and model.PrimaryPart) then
		if currentSeat then release(hum) end
		return
	end

	if currentSeat ~= seat then
		currentSeat = seat
		chassis = model.PrimaryPart
		camPos, camLook = nil, nil
		camera.CameraType = Enum.CameraType.Scriptable
		refreshFades()
	end
	chassis = model.PrimaryPart
	if not chassis then return end

	local cf = chassis.CFrame
	local vel = chassis.AssemblyLinearVelocity
	local planar = Vector3.new(vel.X, 0, vel.Z).Magnitude
	local forward = cf.LookVector * Vector3.new(1, 0, 1)
	if forward.Magnitude < 0.05 then forward = Vector3.new(0, 0, -1) end
	forward = forward.Unit

	local dist = DIST + math.min(planar * 0.16, 5.5)
	local height = HEIGHT + math.min(planar * 0.05, 1.8)
	local desired = chassis.Position - forward * dist + Vector3.new(0, height, 0)
	local lookTarget = chassis.Position + forward * LOOK_AHEAD + Vector3.new(0, 3.0, 0)

	camPos = camPos and camPos:Lerp(desired, 1 - math.exp(-dt * 5.0)) or desired
	camLook = camLook and camLook:Lerp(lookTarget, 1 - math.exp(-dt * 7.0)) or lookTarget

	local t = os.clock()
	local shake = math.min(planar / 70, 1) * 0.10
	camera.CFrame = CFrame.lookAt(camPos, camLook)
		* CFrame.new(math.noise(t * 7) * shake, math.noise(t * 9 + 4) * shake, 0)
	camera.FieldOfView = BASE_FOV + math.min(planar * 0.32, 8)

	local closest = math.huge
	for part in pairs(fades) do
		if part.Parent then
			closest = math.min(closest, (part.Position - camPos).Magnitude)
		end
	end
	applyFades((closest < 34) and CANOPY_ALPHA or 0, dt)
end)
