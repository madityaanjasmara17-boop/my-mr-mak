-- Movement (GDD 5.1, 11.2): walk 12, crouch 6 (C / Ctrl, toggle), run 20 (Shift, hold)
-- with 6 s of stamina that refills in 8 s. Carrying and weakness cap the speed (the server
-- sets the character's SpeedCap / NoRun attributes). Crouching lowers the camera; walking
-- bobs it a little (can be turned off).

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local State = require(script.Parent.State)

local Controls = {}

Controls.crouch = false
Controls.wantRun = false
Controls.running = false
Controls.stamina = Config.STAMINA_MAX
Controls.exhausted = false
Controls.moving = false
Controls.speed = 0

local player = Players.LocalPlayer
local bobTime = 0
local offset = Vector3.zero

local function humanoid(): Humanoid?
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function onRun(_, inputState: Enum.UserInputState, input: InputObject)
	if input.KeyCode == Enum.KeyCode.ButtonL3 then
		if inputState == Enum.UserInputState.Begin then
			Controls.wantRun = not Controls.wantRun
		end
	else
		Controls.wantRun = inputState == Enum.UserInputState.Begin
	end
	if Controls.wantRun then
		Controls.crouch = false
	end
	return Enum.ContextActionResult.Pass
end

local function onCrouch(_, inputState: Enum.UserInputState)
	if inputState == Enum.UserInputState.Begin then
		Controls.crouch = not Controls.crouch
		if Controls.crouch then
			Controls.wantRun = false
		end
	end
	return Enum.ContextActionResult.Pass
end

function Controls.start()
	ContextActionService:BindAction("RSRun", onRun, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
	ContextActionService:BindAction("RSCrouch", onCrouch, true, Enum.KeyCode.C, Enum.KeyCode.LeftControl, Enum.KeyCode.ButtonB)
	ContextActionService:SetTitle("RSRun", "Lari")
	ContextActionService:SetTitle("RSCrouch", "Jongkok")
	ContextActionService:SetPosition("RSRun", UDim2.new(1, -170, 1, -160))
	ContextActionService:SetPosition("RSCrouch", UDim2.new(1, -250, 1, -100))

	RunService.RenderStepped:Connect(function(dt)
		local hum = humanoid()
		local char = player.Character
		if not hum or not char then
			return
		end
		local status = State.status()
		local cap = char:GetAttribute("SpeedCap")
		local noRun = char:GetAttribute("NoRun") == true
		Controls.moving = hum.MoveDirection.Magnitude > 0.1
		local canRun = Controls.wantRun and Controls.moving and not noRun and not Controls.crouch and not Controls.exhausted
			and (status == "alive" or status == "gudang")
		Controls.running = canRun
		if canRun then
			Controls.stamina -= dt
			if Controls.stamina <= 0 then
				Controls.stamina = 0
				Controls.exhausted = true
			end
		else
			Controls.stamina = math.min(Config.STAMINA_MAX, Controls.stamina + dt * Config.STAMINA_MAX / Config.STAMINA_RECOVER)
			if Controls.exhausted and Controls.stamina >= Config.STAMINA_MAX * 0.35 then
				Controls.exhausted = false
			end
		end
		local speed = Config.SPEED.walk
		if Controls.crouch then
			speed = Config.SPEED.crouch
		elseif canRun then
			speed = Config.SPEED.run
		end
		if cap then
			speed = math.min(speed, cap)
		end
		if status == "arwah" then
			speed = Config.SPEED.arwah
		elseif status == "hidden" or status == "cab" then
			speed = 0
		end
		if char:GetAttribute("Frozen") then
			speed = 0
		end
		hum.WalkSpeed = speed
		Controls.speed = speed
		-- camera: crouch height and a gentle bob while walking
		local target = if Controls.crouch and status ~= "cab" then Vector3.new(0, -1.7, 0) else Vector3.zero
		if Controls.moving and State.settings.headbob ~= false and status ~= "hidden" then
			bobTime += dt * speed * 0.75
			local amp = math.clamp(speed / 20, 0.15, 1) * 0.12
			target += Vector3.new(math.cos(bobTime * 0.5) * amp, math.abs(math.sin(bobTime)) * amp, 0)
		else
			bobTime = 0
		end
		offset = offset:Lerp(target, math.clamp(dt * 10, 0, 1))
		hum.CameraOffset = offset
	end)
end

function Controls.reset()
	Controls.crouch = false
	Controls.wantRun = false
	Controls.stamina = Config.STAMINA_MAX
	Controls.exhausted = false
end

local _ = UserInputService
return Controls
