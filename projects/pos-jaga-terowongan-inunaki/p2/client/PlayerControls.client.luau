--!strict
--[[
	PlayerControls.client.luau
	Target: StarterPlayer.StarterPlayerScripts.InunakiClient.PlayerControls
	Place 2: Pos Jaga: Terowongan Inunaki — Kompleks Terowongan Lama Inunaki

	Cross-platform 3Cs (PC Keyboard/Mouse + Mobile Touch Controls + Gamepad):
	- Flashlight Toggle ([F] / Gamepad ButtonR1 / Mobile SENTER):
	  Physical character SpotLight aimed along camera look vector, battery drain, Comfort-Mode-safe low-battery cue
	- Interact ([E] / Gamepad ButtonX / Mobile native ProximityPrompt tap)
	- Sprint + Stamina ([LeftShift]/[RightShift] / Gamepad ButtonL3 / Mobile LARI):
	  Smooth speed scaling (Walk 14 / Sprint 22 / Crouch 8 / Downed 2), stamina drain & delayed regen, noise emission to server
	- Crouch / Stealth & Hide Exit ([C] / Gamepad ButtonB / Mobile JONGKOK, plus [E] to exit hiding):
	  Lowers camera offset smoothly, suppresses footsteps, exits hiding spots cleanly
	- Teammate Revive ([F] / [R] / Gamepad ButtonX / Mobile PULIHKAN hold 3.0s within 12 studs of a downed teammate):
	  Drives server-authoritative RevivePrompt cleanly and updates HUD ReviveProgressPanel
	- Grounded subtle camera headbob & Comfort-Mode-capped camera shake
]]

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local function getClientBus(): BindableEvent
	local existing = localPlayer:FindFirstChild("InunakiClientBus")
	if existing and existing:IsA("BindableEvent") then
		return existing
	end
	local bus = Instance.new("BindableEvent")
	bus.Name = "InunakiClientBus"
	bus.Parent = localPlayer
	return bus
end

local clientBus = getClientBus()

-- Remotes (WaitForChild prevents startup race while server creates Remotes)
local sharedFolder = ReplicatedStorage:WaitForChild("InunakiShared", 12)
local remotesFolder = if sharedFolder then sharedFolder:WaitForChild("Remotes", 12) else nil
local playerActionRemote = if remotesFolder then remotesFolder:WaitForChild("PlayerAction", 10) :: RemoteEvent? else nil

-- Movement & Survival Constants (synced 1:1 with ReplicatedStorage.InunakiShared.GameData.CONSTANTS)
local WALK_SPEED = 14.0
local SPRINT_SPEED = 22.0
local CROUCH_SPEED = 8.0
local DOWNED_SPEED = 2.0
local STAMINA_DRAIN = 18.0
local STAMINA_REGEN = 14.5
local STAMINA_REGEN_DELAY = 1.15
local BATTERY_DRAIN_PER_SEC = 0.72
local REVIVE_DISTANCE = 12.0
local REVIVE_HOLD_DURATION = 3.0

-- Runtime State
local isSprinting = false
local isCrouching = false
local flashlightOn = false
local equippedSlot = tonumber(localPlayer:GetAttribute("Inunaki_EquippedSlot")) or 0
local stamina = tonumber(localPlayer:GetAttribute("Inunaki_Stamina")) or 100
local battery = tonumber(localPlayer:GetAttribute("Inunaki_Battery")) or 100
local lastSprintEnd = 0
local lastNoisePing = 0

-- Choreographed Hiding State (Enter/Exit Animation + Inside-Locker/Closet/Kiosk First-Person Peek View)
local hideTransitioning = false
local hideAnimPhase: string = "None" -- "None" | "Enter" | "Inside" | "Exit"
local hideAnimStart = 0
local hideSpotKind = ""
local hidePeekCF: CFrame? = nil
local hidePeekYaw = 0
local hidePeekPitch = 0
local hideFirstPersonActive = false
local isHiddenOpenCover = false

-- Cached Default Classic R6 Motor6D C0s (for smooth Right-Arm Hold, Crouch Stealth, & Hide Step Animations)
local cachedJoints: { [string]: Motor6D } = {}
local defaultJointC0: { [string]: CFrame } = {}
local holdArmBlend = 0
local crouchPoseBlend = 0

-- Revive Hold State
local isHoldingRevive = false
local reviveTarget: Player? = nil
local manualRevivePrompt: ProximityPrompt? = nil
local reviveElapsed = 0
local lastReviveUiVisible = false
local lastNoiseLevelAttr = -1

-- Camera Headbob & Shake
local bobTime = 0
local shakeMag = 0
local shakeTimeLeft = 0
local currentCameraYOffset = 0

-- Physical Flashlight Instances on Character
local lightHolder: Part? = nil
local spotLight: SpotLight? = nil
local fillLight: PointLight? = nil

local function sendPlayerAction(action: string, extra: { [string]: any }?)
	if not playerActionRemote then
		return
	end
	local payload: { [string]: any } = { action = action }
	if extra then
		for k, v in pairs(extra) do
			payload[k] = v
		end
	end
	playerActionRemote:FireServer(payload)
end

local function setCharacterLocalTransparency(char: Model?, alpha: number)
	if not char then
		return
	end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Name ~= "InunakiFlashlightBeamEmitter" then
			d.LocalTransparencyModifier = alpha
		end
	end
end

local function cacheR6Joints(char: Model)
	table.clear(cachedJoints)
	table.clear(defaultJointC0)
	local torso = char:WaitForChild("Torso", 4)
	local hrp = char:WaitForChild("HumanoidRootPart", 4)
	if hrp then
		local rj = hrp:FindFirstChild("RootJoint")
		if rj and rj:IsA("Motor6D") then
			cachedJoints["RootJoint"] = rj
			defaultJointC0["RootJoint"] = rj.C0
		end
	end
	if torso then
		for _, jName in ipairs({ "Neck", "Left Shoulder", "Right Shoulder", "Left Hip", "Right Hip" }) do
			local m = torso:FindFirstChild(jName)
			if m and m:IsA("Motor6D") then
				cachedJoints[jName] = m
				defaultJointC0[jName] = m.C0
			end
		end
	end
end

local function setupFlashlightForCharacter(char: Model)
	cacheR6Joints(char)
	if lightHolder and lightHolder.Parent then
		lightHolder:Destroy()
	end
	lightHolder = nil
	spotLight = nil
	fillLight = nil

	local head = char:WaitForChild("Head", 6) :: BasePart?
	if not head then
		return
	end

	local holder = Instance.new("Part")
	holder.Name = "InunakiFlashlightBeamEmitter"
	holder.Size = Vector3.new(0.25, 0.25, 0.25)
	holder.Transparency = 1
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Parent = char

	local sp = Instance.new("SpotLight")
	sp.Name = "IndustrialBeam"
	sp.Face = Enum.NormalId.Front
	sp.Color = Color3.fromRGB(255, 232, 186)
	sp.Range = 54
	sp.Angle = 56
	sp.Brightness = 3.2
	sp.Shadows = true
	sp.Enabled = flashlightOn and battery > 0
	sp.Parent = holder

	local fl = Instance.new("PointLight")
	fl.Name = "NearBounceFill"
	fl.Color = Color3.fromRGB(255, 214, 152)
	fl.Range = 13
	fl.Brightness = 0.65
	fl.Shadows = false
	fl.Enabled = flashlightOn and battery > 0
	fl.Parent = holder

	lightHolder = holder
	spotLight = sp
	fillLight = fl
end

if localPlayer.Character then
	task.spawn(setupFlashlightForCharacter, localPlayer.Character)
end
localPlayer.CharacterRemoving:Connect(function()
	isSprinting = false
	isCrouching = false
	hideTransitioning = false
	hideAnimPhase = "None"
	hideFirstPersonActive = false
	isHiddenOpenCover = false
	hidePeekCF = nil
	table.clear(cachedJoints)
	table.clear(defaultJointC0)
	if manualRevivePrompt and manualRevivePrompt.Parent then
		pcall(function()
			manualRevivePrompt:InputHoldEnd()
		end)
	end
	manualRevivePrompt = nil
	isHoldingRevive = false
	reviveTarget = nil
	reviveElapsed = 0
	lightHolder = nil
	spotLight = nil
	fillLight = nil
	currentCameraYOffset = 0
	shakeMag = 0
	shakeTimeLeft = 0
	if lastReviveUiVisible then
		lastReviveUiVisible = false
		clientBus:Fire("ReviveUI", { visible = false, progress = 0 })
	end
end)
localPlayer.CharacterAdded:Connect(function(char: Model)
	isSprinting = false
	isCrouching = false
	localPlayer:SetAttribute("Inunaki_IsCrouching", false)
	localPlayer:SetAttribute("Inunaki_NoiseLevel", 0)
	setupFlashlightForCharacter(char)
end)

-- Allow server or admin to restore battery/stamina via attributes
localPlayer:GetAttributeChangedSignal("Inunaki_Battery"):Connect(function()
	local v = tonumber(localPlayer:GetAttribute("Inunaki_Battery"))
	if v and math.abs(v - battery) > 2.5 then
		battery = math.clamp(v, 0, 100)
	end
end)

localPlayer:GetAttributeChangedSignal("Inunaki_Stamina"):Connect(function()
	local v = tonumber(localPlayer:GetAttribute("Inunaki_Stamina"))
	if v and math.abs(v - stamina) > 2.5 then
		stamina = math.clamp(v, 0, 100)
	end
end)

localPlayer:GetAttributeChangedSignal("Inunaki_EquippedSlot"):Connect(function()
	local s = math.floor(tonumber(localPlayer:GetAttribute("Inunaki_EquippedSlot")) or 0)
	equippedSlot = s
	if s ~= 1 and flashlightOn then
		flashlightOn = false
		localPlayer:SetAttribute("Inunaki_FlashlightOn", false)
		if spotLight then spotLight.Enabled = false end
		if fillLight then fillLight.Enabled = false end
	end
end)

localPlayer:GetAttributeChangedSignal("Inunaki_FlashlightOn"):Connect(function()
	local on = localPlayer:GetAttribute("Inunaki_FlashlightOn") == true
	if on ~= flashlightOn then
		flashlightOn = on
		if spotLight then spotLight.Enabled = on end
		if fillLight then fillLight.Enabled = on end
	end
end)

-- Listen for Server HideSequence choreography (smooth enter/exit + inside-locker peek camera!)
if playerActionRemote then
	playerActionRemote.OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" or payload.action ~= "HideSequence" then
			return
		end
		local phase = tostring(payload.phase or "")
		local kind = tostring(payload.kind or "")
		local isEnclosed = (kind == "Locker" or kind == "Closet" or kind == "Kiosk")
		local char = localPlayer.Character
		local cam = workspace.CurrentCamera

		if phase == "Enter" then
			hideTransitioning = true
			hideAnimPhase = "Enter"
			hideAnimStart = os.clock()
			hideSpotKind = kind
			hidePeekCF = if typeof(payload.peekCF) == "CFrame" then payload.peekCF else nil
			hidePeekYaw = 0
			hidePeekPitch = 0
			isCrouching = false
			localPlayer:SetAttribute("Inunaki_IsCrouching", false)
			clientBus:Fire("PlaySFX", { key = "sfx_ui_click", volumeScale = 0.8 })

			local dur = tonumber(payload.duration) or (if isEnclosed then 0.92 else 0.62)
			if isEnclosed then
				isHiddenOpenCover = false
				-- Wait until player steps inside right before door shuts, then engage first-person peek through slats!
				task.delay(0.62, function()
					if hideAnimPhase == "Enter" then
						hideFirstPersonActive = true
						setCharacterLocalTransparency(localPlayer.Character, 1)
						if workspace.CurrentCamera and hidePeekCF then
							workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
							workspace.CurrentCamera.CFrame = hidePeekCF
						end
					end
				end)
			else
				isHiddenOpenCover = true
			end

			task.delay(dur + 0.06, function()
				if hideAnimPhase == "Enter" then
					hideAnimPhase = "Inside"
					hideTransitioning = false
				end
			end)
		elseif phase == "Exit" then
			hideTransitioning = true
			hideAnimPhase = "Exit"
			hideAnimStart = os.clock()
			hideFirstPersonActive = false
			isHiddenOpenCover = false
			setCharacterLocalTransparency(char, 0)
			if cam and localPlayer:GetAttribute("Inunaki_InCutscene") ~= true then
				cam.CameraType = Enum.CameraType.Custom
			end
			clientBus:Fire("PlaySFX", { key = "sfx_ui_click", volumeScale = 0.7 })

			local dur = tonumber(payload.duration) or 0.72
			task.delay(dur + 0.06, function()
				if hideAnimPhase == "Exit" then
					hideAnimPhase = "None"
					hideTransitioning = false
					hidePeekCF = nil
				end
			end)
		elseif phase == "Reset" then
			hideTransitioning = false
			hideAnimPhase = "None"
			hideFirstPersonActive = false
			isHiddenOpenCover = false
			hidePeekCF = nil
			setCharacterLocalTransparency(char, 0)
			if cam and localPlayer:GetAttribute("Inunaki_InCutscene") ~= true then
				cam.CameraType = Enum.CameraType.Custom
			end
		end
	end)
end

local function isBlockedByModalOrCutscene(): boolean
	if localPlayer:GetAttribute("Inunaki_InCutscene") == true then
		return true
	end
	if localPlayer:GetAttribute("Inunaki_IsDowned") == true or localPlayer:GetAttribute("IsDowned") == true then
		return true
	end
	local modal = localPlayer:GetAttribute("Inunaki_ActiveModal")
	return type(modal) == "string" and modal ~= ""
end

local function equipSlot(slotNum: number)
	if isBlockedByModalOrCutscene() or hideTransitioning then
		return
	end
	local target = math.clamp(math.floor(slotNum), 0, 4)
	-- Pressing the currently held slot unequips back to empty hands (0)
	local nextSlot = if equippedSlot == target then 0 else target
	clientBus:Fire("PlaySFX", { key = "sfx_ui_click", volumeScale = 0.55 })
	sendPlayerAction("EquipSlot", { slot = nextSlot })
end

local function toggleFlashlight()
	if isBlockedByModalOrCutscene() or hideTransitioning then
		return
	end
	if not flashlightOn and battery <= 0.5 then
		clientBus:Fire("ShowToast", { text = "Baterai senter habis! Cari baterai cadangan.", duration = 2.4 })
		clientBus:Fire("PlaySFX", { key = "sfx_flashlight_toggle", volumeScale = 0.4 })
		return
	end

	flashlightOn = not flashlightOn
	localPlayer:SetAttribute("Inunaki_FlashlightOn", flashlightOn)
	-- Turning flashlight ON via [F] automatically holds Senter in hand if empty-handed or holding another item
	if flashlightOn and equippedSlot ~= 1 then
		equippedSlot = 1
		localPlayer:SetAttribute("Inunaki_EquippedSlot", 1)
	end
	if spotLight then
		spotLight.Enabled = flashlightOn
	end
	if fillLight then
		fillLight.Enabled = flashlightOn
	end
	clientBus:Fire("PlaySFX", { key = "sfx_flashlight_toggle", volumeScale = 0.9 })
	sendPlayerAction("FlashlightToggle", { enabled = flashlightOn, battery = math.floor(battery) })
end

local function setSprinting(active: boolean)
	local hidden = localPlayer:GetAttribute("Inunaki_IsHiding") == true or localPlayer:GetAttribute("IsHidden") == true
	if active and (isBlockedByModalOrCutscene() or isCrouching or hidden or stamina < 8) then
		if isSprinting then
			isSprinting = false
			sendPlayerAction("SprintState", { sprinting = false })
		end
		return
	end
	if isSprinting ~= active then
		if isSprinting and not active then
			lastSprintEnd = os.clock()
		end
		isSprinting = active
		sendPlayerAction("SprintState", { sprinting = active })
	end
end

local function toggleCrouchOrExitHide()
	if hideTransitioning then
		return
	end
	if localPlayer:GetAttribute("Inunaki_InCutscene") == true
		or localPlayer:GetAttribute("Inunaki_IsDowned") == true
		or localPlayer:GetAttribute("IsDowned") == true then
		return
	end
	if localPlayer:GetAttribute("Inunaki_IsHiding") == true or localPlayer:GetAttribute("IsHidden") == true then
		sendPlayerAction("ToggleHide")
		return
	end
	if isBlockedByModalOrCutscene() then
		return
	end
	isCrouching = not isCrouching
	if isCrouching and isSprinting then
		isSprinting = false
		sendPlayerAction("SprintState", { sprinting = false })
	end
	localPlayer:SetAttribute("Inunaki_IsCrouching", isCrouching)
	sendPlayerAction("CrouchState", { crouching = isCrouching })
end

local function findNearestDownedTeammate(): (Player?, ProximityPrompt?)
	local myChar = localPlayer.Character
	local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not myHrp then
		return nil, nil
	end
	local bestPlr: Player? = nil
	local bestPrompt: ProximityPrompt? = nil
	local bestDist = REVIVE_DISTANCE

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer then
			local downed = plr:GetAttribute("Inunaki_IsDowned") == true or plr:GetAttribute("IsDowned") == true
			if downed and plr.Character then
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if hrp then
					local d = (hrp.Position - myHrp.Position).Magnitude
					if d <= bestDist then
						bestDist = d
						bestPlr = plr
						local rp = hrp:FindFirstChild("RevivePrompt")
						bestPrompt = if rp and rp:IsA("ProximityPrompt") then rp else nil
					end
				end
			end
		end
	end
	return bestPlr, bestPrompt
end

local function setReviveHolding(holding: boolean)
	if holding then
		local target, prompt = findNearestDownedTeammate()
		if target then
			isHoldingRevive = true
			reviveTarget = target
			reviveElapsed = 0
			-- Drive server-authoritative RevivePrompt natively so [R] & Mobile PULIHKAN genuinely revive on server!
			if prompt and prompt.Parent then
				manualRevivePrompt = prompt
				pcall(function()
					prompt:InputHoldBegin()
				end)
			end
		end
	else
		if manualRevivePrompt and manualRevivePrompt.Parent then
			pcall(function()
				manualRevivePrompt:InputHoldEnd()
			end)
		end
		manualRevivePrompt = nil
		isHoldingRevive = false
		reviveTarget = nil
		reviveElapsed = 0
		if lastReviveUiVisible then
			lastReviveUiVisible = false
			clientBus:Fire("ReviveUI", { visible = false, progress = 0 })
		end
	end
end

-- Sync server ProximityPrompt ("RevivePrompt", [F]/ButtonX 3s hold) directly to our HUD ReviveProgressPanel!
local activeRevivePrompt: ProximityPrompt? = nil
local promptHoldStart = 0

ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt: ProximityPrompt)
	if prompt.Name == "RevivePrompt" then
		activeRevivePrompt = prompt
		promptHoldStart = os.clock()
		reviveElapsed = 0
		isHoldingRevive = true
	end
end)

ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt: ProximityPrompt)
	if prompt == activeRevivePrompt then
		activeRevivePrompt = nil
		isHoldingRevive = false
		reviveElapsed = 0
		if lastReviveUiVisible then
			lastReviveUiVisible = false
			clientBus:Fire("ReviveUI", { visible = false, progress = 0 })
		end
	end
end)

-- =========================================================================
-- CROSS-PLATFORM INPUT BINDINGS (PC + Gamepad via ContextActionService)
-- Per GDD: Sprint Shift/L3, Crouch C/B, Flashlight F/RB (ButtonR1), Interact E/X (ButtonX), Compass H/Y
-- =========================================================================
ContextActionService:BindAction("InunakiFlashlightOrRevive", function(_actionName: string, state: Enum.UserInputState, inputObject: InputObject)
	-- CRITICAL: When near a downed teammate, pass [F] through to server's native RevivePrompt (3s hold)!
	if inputObject and inputObject.KeyCode == Enum.KeyCode.F and findNearestDownedTeammate() ~= nil then
		return Enum.ContextActionResult.Pass
	end
	if state == Enum.UserInputState.Begin then
		toggleFlashlight()
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.F, Enum.KeyCode.ButtonR1)

ContextActionService:BindAction("InunakiReviveHold", function(_, state)
	if state == Enum.UserInputState.Begin then
		setReviveHolding(true)
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		setReviveHolding(false)
	end
	return Enum.ContextActionResult.Pass
end, false, Enum.KeyCode.R)

ContextActionService:BindAction("InunakiSprint", function(_, state)
	if state == Enum.UserInputState.Begin then
		setSprinting(true)
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		setSprinting(false)
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonL3)

ContextActionService:BindAction("InunakiCrouchHide", function(_, state)
	if state == Enum.UserInputState.Begin then
		toggleCrouchOrExitHide()
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.C, Enum.KeyCode.ButtonB)

-- Allow [E] to exit hiding if currently hidden + [1..4] Equip Hotbar + Left-Click Use Held Item
UserInputService.InputBegan:Connect(function(input: InputObject, gp: boolean)
	if gp then
		return
	end
	if input.KeyCode == Enum.KeyCode.E then
		if not hideTransitioning and (localPlayer:GetAttribute("Inunaki_IsHiding") == true or localPlayer:GetAttribute("IsHidden") == true) then
			toggleCrouchOrExitHide()
		end
	elseif input.KeyCode == Enum.KeyCode.One then
		equipSlot(1)
	elseif input.KeyCode == Enum.KeyCode.Two then
		equipSlot(2)
	elseif input.KeyCode == Enum.KeyCode.Three then
		equipSlot(3)
	elseif input.KeyCode == Enum.KeyCode.Four then
		equipSlot(4)
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not isBlockedByModalOrCutscene() and not hideTransitioning and equippedSlot >= 1 then
			if equippedSlot == 1 then
				toggleFlashlight()
			else
				sendPlayerAction("UseEquippedItem")
			end
		end
	end
end)

-- Smooth mouse-peek look-around while hiding inside a Locker / Closet / Kiosk
UserInputService.InputChanged:Connect(function(input: InputObject, gp: boolean)
	if gp or not hideFirstPersonActive then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		hidePeekYaw = math.clamp(hidePeekYaw - input.Delta.X * 0.0028, math.rad(-28), math.rad(28))
		hidePeekPitch = math.clamp(hidePeekPitch - input.Delta.Y * 0.0022, math.rad(-14), math.rad(14))
	end
end)

-- =========================================================================
-- MOBILE TOUCH BUTTONS (Only visible on Touch-enabled devices; matches Industrial Guard-Post craft!)
-- =========================================================================
local mobileTouchGui: ScreenGui? = nil
local mobileCrouchBtn: TextButton? = nil
local mobileReviveBtn: TextButton? = nil

local function buildMobileTouchControls()
	if not UserInputService.TouchEnabled then
		return
	end

	local touchGui = Instance.new("ScreenGui")
	touchGui.Name = "InunakiMobileControls"
	touchGui.IgnoreGuiInset = true
	touchGui.ResetOnSpawn = false
	touchGui.DisplayOrder = 15
	touchGui.Parent = playerGui
	mobileTouchGui = touchGui

	local cluster = Instance.new("Frame")
	cluster.Name = "TouchCluster"
	cluster.AnchorPoint = Vector2.new(1, 1)
	cluster.Position = UDim2.new(1, -18, 1, -118)
	cluster.Size = UDim2.fromOffset(156, 152)
	cluster.BackgroundTransparency = 1
	cluster.Parent = touchGui

	local function makeTouchBtn(name: string, label: string, pos: UDim2, accent: Color3): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.Position = pos
		b.Size = UDim2.fromOffset(70, 44)
		b.BackgroundColor3 = Color3.fromRGB(20, 22, 25)
		b.BackgroundTransparency = 0.14
		b.Font = Enum.Font.Oswald
		b.Text = label
		b.TextColor3 = accent
		b.TextSize = 15
		b.Parent = cluster
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = b
		local s = Instance.new("UIStroke")
		s.Color = accent
		s.Thickness = 1.6
		s.Parent = b
		return b
	end

	local senterBtn = makeTouchBtn("TouchFlashlight", "SENTER", UDim2.fromOffset(0, 0), Color3.fromRGB(252, 208, 112))
	senterBtn.MouseButton1Click:Connect(toggleFlashlight)

	local lariBtn = makeTouchBtn("TouchSprint", "LARI", UDim2.fromOffset(78, 0), Color3.fromRGB(234, 174, 72))
	lariBtn.MouseButton1Down:Connect(function()
		setSprinting(true)
	end)
	lariBtn.MouseButton1Up:Connect(function()
		setSprinting(false)
	end)
	lariBtn.MouseLeave:Connect(function()
		setSprinting(false)
	end)

	local jongkokBtn = makeTouchBtn("TouchCrouch", "JONGKOK", UDim2.fromOffset(0, 52), Color3.fromRGB(184, 178, 166))
	jongkokBtn.MouseButton1Click:Connect(toggleCrouchOrExitHide)
	mobileCrouchBtn = jongkokBtn

	local kompasBtn = makeTouchBtn("TouchCompass", "KOMPAS", UDim2.fromOffset(78, 52), Color3.fromRGB(255, 214, 96))
	kompasBtn.MouseButton1Click:Connect(function()
		clientBus:Fire("CompassTrigger")
	end)

	local revBtn = makeTouchBtn("TouchRevive", "PULIHKAN", UDim2.fromOffset(0, 104), Color3.fromRGB(78, 224, 118))
	revBtn.Size = UDim2.fromOffset(148, 44)
	revBtn.Visible = false
	revBtn.MouseButton1Down:Connect(function()
		setReviveHolding(true)
	end)
	revBtn.MouseButton1Up:Connect(function()
		setReviveHolding(false)
	end)
	revBtn.MouseLeave:Connect(function()
		setReviveHolding(false)
	end)
	mobileReviveBtn = revBtn
end

buildMobileTouchControls()

-- Listen for CameraShake & Hotbar EquipSlot events from HUDController / CutsceneAudioController
clientBus.Event:Connect(function(eventType: string, payload: any)
	if eventType == "CameraShake" and type(payload) == "table" then
		local comfort = localPlayer:GetAttribute("Inunaki_ComfortMode") == true
		local requestedMag = tonumber(payload.magnitude) or 0.4
		local cap = if comfort then 0.12 else 0.75
		shakeMag = math.max(shakeMag, math.min(requestedMag, cap))
		shakeTimeLeft = math.max(shakeTimeLeft, tonumber(payload.duration) or 0.35)
	elseif eventType == "EquipSlot" and type(payload) == "table" then
		local slot = tonumber(payload.slot)
		if slot then
			equipSlot(slot)
		end
	end
end)

-- =========================================================================
-- MAIN 3Cs RENDER LOOP (Speed, Stamina, Battery, Flashlight Aim, Revive, Noise)
-- =========================================================================
RunService.RenderStepped:Connect(function(dt: number)
	local now = os.clock()
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local head = char and char:FindFirstChild("Head") :: BasePart?
	local cam = workspace.CurrentCamera

	if not hum or not hrp or hum.Health <= 0 then
		return
	end

	local inCutscene = localPlayer:GetAttribute("Inunaki_InCutscene") == true
	local isHiding = localPlayer:GetAttribute("Inunaki_IsHiding") == true or localPlayer:GetAttribute("IsHidden") == true
	local isDowned = localPlayer:GetAttribute("Inunaki_IsDowned") == true or localPlayer:GetAttribute("IsDowned") == true
	local comfort = localPlayer:GetAttribute("Inunaki_ComfortMode") == true

	if mobileTouchGui then
		mobileTouchGui.Enabled = not inCutscene
	end
	if mobileCrouchBtn then
		mobileCrouchBtn.Text = if isHiding then "KELUAR" elseif isCrouching then "BERDIRI" else "JONGKOK"
	end

	-- 1. Movement Speed & Stamina
	local isMoving = hum.MoveDirection.Magnitude > 0.08
	if inCutscene or isHiding or isDowned then
		if isSprinting then
			isSprinting = false
			sendPlayerAction("SprintState", { sprinting = false })
		end
		if isHiding then
			hum.WalkSpeed = 0
		elseif isDowned then
			hum.WalkSpeed = DOWNED_SPEED
		end
	else
		if isSprinting and isMoving and stamina > 0 then
			hum.WalkSpeed = SPRINT_SPEED
			stamina = math.max(0, stamina - STAMINA_DRAIN * dt)
			if stamina <= 0.1 then
				isSprinting = false
				lastSprintEnd = now
				sendPlayerAction("SprintState", { sprinting = false })
			end
		elseif isCrouching then
			hum.WalkSpeed = CROUCH_SPEED
		else
			hum.WalkSpeed = WALK_SPEED
		end

		if not isSprinting and (now - lastSprintEnd) >= STAMINA_REGEN_DELAY then
			stamina = math.min(100, stamina + STAMINA_REGEN * dt)
		end
	end
	localPlayer:SetAttribute("Inunaki_Stamina", stamina)

	-- 2. Flashlight Battery Drain & Camera-Aligned Aim
	if flashlightOn then
		battery = math.max(0, battery - BATTERY_DRAIN_PER_SEC * dt)
		localPlayer:SetAttribute("Inunaki_Battery", battery)
		if battery <= 0 then
			flashlightOn = false
			localPlayer:SetAttribute("Inunaki_FlashlightOn", false)
			if spotLight then
				spotLight.Enabled = false
			end
			if fillLight then
				fillLight.Enabled = false
			end
			clientBus:Fire("ShowToast", { text = "Baterai senter habis!", duration = 2.6 })
			sendPlayerAction("FlashlightToggle", { enabled = false, battery = 0 })
		elseif spotLight then
			-- Soft low-battery flicker below 12% ONLY when Comfort Mode is OFF
			if battery < 12 and not comfort then
				local flicker = 2.2 + math.sin(now * 26) * 0.85
				spotLight.Brightness = math.clamp(flicker, 1.0, 3.2)
			else
				spotLight.Brightness = 3.2
			end
		end
	end

	if lightHolder and lightHolder.Parent and head and cam then
		-- Aim beam directly from the held 3D flashlight lens when equipped, smoothly following camera look
		local held = char:FindFirstChild("InunakiHeldItem")
		local lens = if held then held:FindFirstChild("FlashlightLens") else nil
		if lens and lens:IsA("BasePart") then
			-- Prevent double-brightness locally: local player gets smooth camera-aimed IndustrialBeam while Co-Op teammates see HeldSpotLight
			local dupSp = lens:FindFirstChild("HeldSpotLight")
			if dupSp and dupSp:IsA("SpotLight") and dupSp.Enabled then
				dupSp.Enabled = false
			end
			local dupPl = lens:FindFirstChild("HeldPointLight")
			if dupPl and dupPl:IsA("PointLight") and dupPl.Enabled then
				dupPl.Enabled = false
			end
		end
		local origin = if lens and lens:IsA("BasePart")
			then lens.Position + cam.CFrame.LookVector * 0.25
			else head.Position + cam.CFrame.LookVector * 0.45
		lightHolder.CFrame = CFrame.lookAt(origin, origin + cam.CFrame.LookVector)
	end

	-- 2B. Procedural Classic R6 Limb Poses (Right-Arm Item Hold, Crouch Stealth, Hide Enter/Exit Walk!)
	local rShoulder = cachedJoints["Right Shoulder"]
	local lShoulder = cachedJoints["Left Shoulder"]
	local rHip = cachedJoints["Right Hip"]
	local lHip = cachedJoints["Left Hip"]
	local rJoint = cachedJoints["RootJoint"]

	local targetHold = if equippedSlot >= 1 and not hideFirstPersonActive then 1 else 0
	holdArmBlend += (targetHold - holdArmBlend) * math.min(1, dt * 12)

	local targetCrouch = if (isCrouching or isHiddenOpenCover) and not hideFirstPersonActive then 1 else 0
	crouchPoseBlend += (targetCrouch - crouchPoseBlend) * math.min(1, dt * 10)

	local hideStepSwing = 0
	if hideAnimPhase == "Enter" or hideAnimPhase == "Exit" then
		hideStepSwing = math.sin((now - hideAnimStart) * 14) * 0.55
	end

	if rShoulder and defaultJointC0["Right Shoulder"] then
		local holdAngle = math.rad(82) * holdArmBlend
		local stepAngle = if holdArmBlend < 0.2 then hideStepSwing * 0.5 else 0
		rShoulder.C0 = defaultJointC0["Right Shoulder"] * CFrame.Angles(0, 0, holdAngle + stepAngle)
	end
	if lShoulder and defaultJointC0["Left Shoulder"] then
		lShoulder.C0 = defaultJointC0["Left Shoulder"] * CFrame.Angles(0, 0, -hideStepSwing * 0.5)
	end
	if rJoint and defaultJointC0["RootJoint"] then
		local dropY = -0.95 * crouchPoseBlend
		local leanX = math.rad(14) * crouchPoseBlend
		rJoint.C0 = defaultJointC0["RootJoint"] * CFrame.new(0, 0, dropY) * CFrame.Angles(leanX, 0, 0)
	end
	if rHip and defaultJointC0["Right Hip"] then
		local hipBend = math.rad(42) * crouchPoseBlend + hideStepSwing
		rHip.C0 = defaultJointC0["Right Hip"] * CFrame.new(0, 0.35 * crouchPoseBlend, 0) * CFrame.Angles(0, 0, hipBend)
	end
	if lHip and defaultJointC0["Left Hip"] then
		local hipBend = -math.rad(42) * crouchPoseBlend + hideStepSwing
		lHip.C0 = defaultJointC0["Left Hip"] * CFrame.new(0, 0.35 * crouchPoseBlend, 0) * CFrame.Angles(0, 0, hipBend)
	end

	-- 2C. Inside-Locker / Closet / Kiosk First-Person Peek Camera (gentle breathing sway + mouse look ±28°)
	if hideFirstPersonActive and hidePeekCF and cam and not inCutscene then
		cam.CameraType = Enum.CameraType.Scriptable
		local breath = math.sin(now * 2.1) * 0.04
		cam.CFrame = hidePeekCF
			* CFrame.new(0, breath, 0)
			* CFrame.Angles(0, hidePeekYaw, 0)
			* CFrame.Angles(hidePeekPitch, 0, 0)
	end

	-- 3. Smooth Crouch Offset + Grounded Headbob + Comfort-Safe Camera Shake
	local targetY = if isHiddenOpenCover then -1.65 elseif isCrouching then -1.35 else 0
	currentCameraYOffset += (targetY - currentCameraYOffset) * math.min(1, dt * 10)

	local bobOffset = Vector3.zero
	if isMoving and not inCutscene and not isHiding and not isDowned then
		local speedMul = if isSprinting then 11.5 elseif isCrouching then 5.5 else 8.0
		local amp = if comfort then 0.04 elseif isSprinting then 0.14 else 0.08
		bobTime += dt * speedMul
		bobOffset = Vector3.new(math.cos(bobTime * 0.5) * amp * 0.6, math.sin(bobTime) * amp, 0)
	end

	local shakeOffset = Vector3.zero
	if shakeTimeLeft > 0 then
		shakeTimeLeft = math.max(0, shakeTimeLeft - dt)
		local decay = math.clamp(shakeTimeLeft * 2.5, 0, 1)
		local m = shakeMag * decay
		shakeOffset = Vector3.new(
			(math.random() * 2 - 1) * m,
			(math.random() * 2 - 1) * m,
			0
		)
		if shakeTimeLeft <= 0 then
			shakeMag = 0
		end
	end

	if not inCutscene then
		hum.CameraOffset = Vector3.new(0, currentCameraYOffset, 0) + bobOffset + shakeOffset
	end

	-- 4. Live Noise Telemetry + Periodic Noise Emission to Server (exact ObjectivePuzzleServer action="Noise", radius=number)
	local liveNoiseRadius = 0
	if not inCutscene and not isHiding and not isDowned then
		if isSprinting and isMoving then
			liveNoiseRadius = 32
		elseif isMoving and not isCrouching then
			liveNoiseRadius = 20
		elseif flashlightOn then
			liveNoiseRadius = 18
		elseif isMoving and isCrouching then
			liveNoiseRadius = 6
		end
	end
	if liveNoiseRadius ~= lastNoiseLevelAttr then
		lastNoiseLevelAttr = liveNoiseRadius
		localPlayer:SetAttribute("Inunaki_NoiseLevel", liveNoiseRadius)
	end

	if (now - lastNoisePing) >= 0.7 and liveNoiseRadius >= 18 then
		lastNoisePing = now
		sendPlayerAction("Noise", { radius = liveNoiseRadius })
	end

	-- 5. Co-Op Revive Proximity Prompt & 3.0s Hold Progression (synced with server RevivePrompt!)
	local nearbyDowned = findNearestDownedTeammate()
	if mobileReviveBtn then
		mobileReviveBtn.Visible = (nearbyDowned ~= nil) and not inCutscene and not isDowned
	end

	if manualRevivePrompt and (isDowned or inCutscene or not nearbyDowned or not manualRevivePrompt.Parent) then
		setReviveHolding(false)
	end

	if activeRevivePrompt and activeRevivePrompt.Parent and not isDowned then
		local holdDur = math.max(0.5, activeRevivePrompt.HoldDuration)
		local held = now - promptHoldStart
		local pct = math.clamp(held / holdDur, 0, 1)
		local targetName = if activeRevivePrompt.ObjectText ~= "" then activeRevivePrompt.ObjectText else "REKAN"
		lastReviveUiVisible = true
		clientBus:Fire("ReviveUI", {
			visible = true,
			label = string.format("MEMULIHKAN %s... (%.1fs)", string.upper(targetName), math.max(0, holdDur - held)),
			progress = pct,
		})
	elseif isHoldingRevive then
		if not reviveTarget or not nearbyDowned or reviveTarget ~= nearbyDowned or isDowned then
			setReviveHolding(false)
		else
			reviveElapsed += dt
			local pct = math.clamp(reviveElapsed / REVIVE_HOLD_DURATION, 0, 1)
			lastReviveUiVisible = true
			clientBus:Fire("ReviveUI", {
				visible = true,
				label = string.format("MEMULIHKAN %s... (%.1fs)", string.upper(reviveTarget.DisplayName), math.max(0, REVIVE_HOLD_DURATION - reviveElapsed)),
				progress = pct,
			})
			if reviveElapsed >= REVIVE_HOLD_DURATION then
				setReviveHolding(false)
				clientBus:Fire("PlaySFX", { key = "sfx_hint_ping" })
			end
		end
	elseif nearbyDowned and not inCutscene and not isDowned then
		lastReviveUiVisible = true
		clientBus:Fire("ReviveUI", {
			visible = true,
			label = string.format("TAHAN [F] 3 DETIK PULIHKAN %s", string.upper(nearbyDowned.DisplayName)),
			progress = 0,
		})
	elseif lastReviveUiVisible then
		lastReviveUiVisible = false
		clientBus:Fire("ReviveUI", { visible = false, progress = 0 })
	end
end)
