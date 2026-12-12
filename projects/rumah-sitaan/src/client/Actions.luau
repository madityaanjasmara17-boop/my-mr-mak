-- What the player does with their hands (GDD 11.2): the target under the crosshair, the
-- prompt, tap vs hold on E (doors open fast on a tap, quietly when held), Q to drop
-- (hold to set down gently), click to throw, F flashlight, 1-3 tools, G ping, T watch,
-- Space to hold your breath while hiding (or leave the cab), E to knock as an Arwah.
-- Touch buttons and gamepad mirror the keyboard.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Items = require(ReplicatedStorage.Shared.Items)
local Net = require(ReplicatedStorage.Shared.Net)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Hud)

local Actions = {}

Actions.onPanel = function(_kind: string) end -- warehouse stations open UI panels
Actions.blocked = false -- true while a full-screen panel is open

local player = Players.LocalPlayer
local intent = Net.event("Intent")
local look = Net.unreliable("Look")

local target: Instance? = nil
local targetKind: string? = nil
local targetHit: Instance? = nil
local highlight: Highlight? = nil

local hold = nil :: any -- { kind, inst, need, start, onDone, tapOk }
local qDown = 0
local toolHold = nil :: any

local HOLD_ONLY = { Fuse = Config.HOLD.fuse, Mirror = Config.HOLD.cover, Hatch = Config.HOLD.hatch, Safe = 4 }
local PANEL_KINDS = { Board = true, Shop = true, Book = true, Locker = true, Appraise = true }
local HOLD_TOOLS = { Baterai = Config.HOLD.battery, Polaroid = 1, KacaPembesar = Config.HOLD.magnify }

local function kindOf(inst: Instance?): (Instance?, string?)
	while inst and inst ~= Workspace do
		local kind = inst:GetAttribute("Kind")
		if kind then
			return inst, kind
		end
		inst = inst.Parent
	end
	return nil, nil
end

local function rayParams(): RaycastParams
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local list = {}
	if player.Character then
		table.insert(list, player.Character)
	end
	local cam = Workspace.CurrentCamera
	if cam then
		table.insert(list, cam)
	end
	local cues = Workspace:FindFirstChild("RSCueEmitters")
	if cues then
		table.insert(list, cues)
	end
	p.FilterDescendantsInstances = list
	return p
end

local function castFromCamera(distance: number): RaycastResult?
	local cam = Workspace.CurrentCamera
	if not cam then
		return nil
	end
	local origin = cam.CFrame.Position
	local dir = cam.CFrame.LookVector * distance
	return Workspace:Raycast(origin, dir, rayParams())
end

local function promptFor(inst: Instance, kind: string): (string?, boolean)
	local me = State.self or {}
	local status = me.status
	if kind == "Door" then
		if inst:GetAttribute("Cage") then
			return "[Tahan E] Buka gembok Kamar Penunggu", true
		end
		if inst:GetAttribute("Locked") then
			return "[E] Coba pintu (terkunci)", false
		end
		local open = inst:GetAttribute("Open") or inst:GetAttribute("Broken")
		return (if open then "[E] Tutup pintu" else "[E] Buka pintu") .. "  ·  tahan: pelan & senyap", false
	elseif kind == "Item" then
		if inst:GetAttribute("On") then
			return "[E] Matikan", false
		end
		local def = Items.byId[inst.Name]
		local label = inst:GetAttribute("Label") or inst.Name
		local class = inst:GetAttribute("Class") or (def and def.class) or ""
		local extra = ""
		local checked = inst:GetAttribute("Checked")
		if checked then
			extra ..= " · " .. checked
		end
		local cracks = inst:GetAttribute("Cracks") or 0
		if cracks > 0 then
			extra ..= " · retak " .. cracks .. "×"
		end
		if inst:GetAttribute("Wrapped") then
			extra ..= " · berkafan"
		end
		if inst:GetAttribute("Carried") then
			if class == "Langka" then
				return "[E] Bantu angkat " .. label, false
			end
			return nil, false
		end
		local verb = if class == "Rongsok" then "Masukkan ke tas" elseif class == "Langka" then "Angkat" else "Angkat (dua tangan)"
		return string.format("[E] %s: %s <font transparency=\"0.35\">(%s%s)</font>", verb, label, class, extra), false
	elseif kind == "Hide" then
		if inst:GetAttribute("Active") == false then
			return "Penuh barang", false
		end
		return "[E] " .. (inst:GetAttribute("Label") or "Sembunyi"), false
	elseif kind == "Bed" then
		if me.hands or (me.bag and #me.bag > 0) then
			return "[E] Masukkan ke bak (barang aman)", false
		end
		return "Bak pick-up", false
	elseif kind == "Cab" then
		return "[E] Masuk kabin", false
	elseif kind == "Fuse" then
		return "[Tahan E] " .. (inst:GetAttribute("Label") or "Sekering") .. "  (Amarah +15)", true
	elseif kind == "Mirror" then
		if inst:GetAttribute("Covered") then
			return nil, false
		end
		return "[Tahan E 3 dtk] Tutupi cermin dengan kain", true
	elseif kind == "Hatch" then
		return "[Tahan E] Tutup tingkap plafon", true
	elseif PANEL_KINDS[kind] then
		return "[E] " .. (inst:GetAttribute("Label") or kind), false
	elseif kind == "Furnace" then
		return "[E] Lempar ke tungku", false
	elseif kind == "Safe" then
		return "[Tahan E] Buka brankas", true
	elseif kind == "LightSwitch" then
		return "[E] Saklar lampu gudang", false
	end
	local _ = status
	return inst:GetAttribute("Label"), false
end

local function setHighlight(inst: Instance?)
	if not highlight then
		local h = Instance.new("Highlight")
		h.Name = "RSTarget"
		h.FillTransparency = 1
		h.OutlineColor = Color3.fromRGB(236, 220, 170)
		h.OutlineTransparency = 0.55
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = player:WaitForChild("PlayerGui")
		highlight = h
	end
	local h = highlight :: Highlight
	if inst and (inst:IsA("Model") or inst:IsA("BasePart")) then
		h.Adornee = inst
		h.Enabled = true
	else
		h.Adornee = nil
		h.Enabled = false
	end
end

local function teammateUnder(hit: Instance?): Player?
	local model = hit and hit:FindFirstAncestorOfClass("Model")
	local other = model and Players:GetPlayerFromCharacter(model)
	if other and other ~= player then
		return other
	end
	return nil
end

-------------------------------------------------------------------------------------------
-- Pressing E
-------------------------------------------------------------------------------------------
local function send(...)
	intent:FireServer(...)
end

local function startHold(kind: string, inst: Instance?, need: number, tapOk: boolean, onDone: () -> (), onTap: (() -> ())?)
	hold = { kind = kind, inst = inst, need = need, start = os.clock(), onDone = onDone, onTap = onTap, tapOk = tapOk }
	if inst then
		send("HoldStart", inst)
	end
end

local function cancelHold()
	if hold then
		hold = nil
		Hud.setHold(nil)
		send("HoldCancel")
	end
end

local function pressE()
	if Actions.blocked then
		return
	end
	local me = State.self or {}
	local status = me.status
	if status == "hidden" then
		send("Unhide")
		return
	end
	if status == "cab" then
		hold = { kind = "ignition", need = Config.HOLD.ignition, start = os.clock(), tapOk = true,
			onDone = function()
				send("Ignition")
			end,
			onTap = function()
				send("Horn")
			end }
		send("HoldStart", "ignition")
		return
	end
	if status == "arwah" then
		send("Knock")
		return
	end
	if not target then
		-- pass the carried item to a teammate under the crosshair
		if targetHit and me.hands then
			send("Interact", targetHit, "tap")
		end
		return
	end
	local inst, kind = target, targetKind :: string
	if PANEL_KINDS[kind] then
		Actions.onPanel(kind)
		return
	end
	if kind == "Door" then
		startHold("door", inst, Config.HOLD.doorSlow, true, function()
			send("Interact", inst, "hold")
		end, function()
			send("Interact", inst, "tap")
		end)
		return
	end
	local need = HOLD_ONLY[kind]
	if need then
		startHold(kind, inst, need, false, function()
			send("Interact", inst, "hold")
		end)
		return
	end
	send("Interact", inst, "tap")
end

local function releaseE()
	if not hold then
		return
	end
	local h = hold
	hold = nil
	Hud.setHold(nil)
	if os.clock() - h.start < 0.35 and h.tapOk and h.onTap then
		h.onTap()
	elseif os.clock() - h.start < h.need then
		send("HoldCancel")
	end
end

-------------------------------------------------------------------------------------------
-- Other keys
-------------------------------------------------------------------------------------------
local function toolSlot(slot: number, began: boolean)
	if Actions.blocked or State.mode ~= "Night" then
		return
	end
	local me = State.self or {}
	local t = me.tools and me.tools[slot]
	if not t then
		return
	end
	local cam = Workspace.CurrentCamera
	local hit = castFromCamera(Config.REACH + 2)
	local payload = { look = cam and cam.CFrame.LookVector, target = hit and hit.Instance }
	local need = HOLD_TOOLS[t.id]
	if need then
		if began then
			toolHold = { slot = slot, start = os.clock(), need = need, target = payload.target }
		elseif toolHold and toolHold.slot == slot then
			local held = os.clock() - toolHold.start
			payload.held = held
			payload.target = toolHold.target or payload.target
			toolHold = nil
			Hud.setHold(nil)
			if held >= need - 0.2 then
				send("Tool", slot, payload)
			end
		end
		return
	end
	if began then
		if t.id == "HT" then
			local far = castFromCamera(120)
			payload.pos = far and far.Position
		end
		send("Tool", slot, payload)
	end
end
Actions.toolSlot = toolSlot

local function onAction(name: string, inputState: Enum.UserInputState, input: InputObject)
	local began = inputState == Enum.UserInputState.Begin
	local ended = inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel
	if name == "RSInteract" then
		if began then
			pressE()
		elseif ended then
			releaseE()
		end
	elseif name == "RSDrop" then
		if Actions.blocked then
			return Enum.ContextActionResult.Pass
		end
		if began then
			qDown = os.clock()
		elseif ended and qDown > 0 then
			local held = os.clock() - qDown
			qDown = 0
			Hud.setHold(nil)
			local me = State.self or {}
			if me.carry == "heavy" then
				send("Place")
			elseif held >= 0.45 then
				send("Place")
			else
				send("Drop")
			end
		end
	elseif name == "RSThrow" then
		if began and not Actions.blocked then
			local me = State.self or {}
			if me.hands and me.carry == "hands" then
				local cam = Workspace.CurrentCamera
				send("Throw", cam and cam.CFrame.LookVector)
				return Enum.ContextActionResult.Sink
			end
		end
		return Enum.ContextActionResult.Pass
	elseif name == "RSLight" then
		if began and not Actions.blocked then
			send("Light")
		end
	elseif name == "RSPing" then
		if began and not Actions.blocked and State.mode == "Night" then
			local hit = castFromCamera(140)
			if hit then
				send("Ping", hit.Position)
			end
		end
	elseif name == "RSWatch" then
		if input.UserInputType == Enum.UserInputType.Touch then
			if began then
				Hud.watchOpen = not Hud.watchOpen
			end
		else
			Hud.watchOpen = began
		end
	elseif name == "RSBreath" then
		local status = State.status()
		if status == "hidden" then
			if began then
				send("Breath", true)
				State.holding = true
			elseif ended then
				send("Breath", false)
				State.holding = false
			end
		elseif status == "cab" and began then
			send("LeaveCab")
		end
		return Enum.ContextActionResult.Sink
	elseif name == "RSTool1" or name == "RSTool2" or name == "RSTool3" then
		local slot = tonumber(name:sub(-1)) :: number
		if began or ended then
			toolSlot(slot, began)
		end
	elseif name == "RSToolPad" then
		local map = { [Enum.KeyCode.DPadLeft] = 1, [Enum.KeyCode.DPadUp] = 2, [Enum.KeyCode.DPadRight] = 3 }
		local slot = map[input.KeyCode]
		if slot and (began or ended) then
			toolSlot(slot, began)
		end
	end
	return Enum.ContextActionResult.Sink
end

function Actions.start()
	ContextActionService:BindAction("RSInteract", onAction, true, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
	ContextActionService:BindAction("RSDrop", onAction, true, Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
	ContextActionService:BindAction("RSThrow", onAction, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
	ContextActionService:BindAction("RSLight", onAction, true, Enum.KeyCode.F, Enum.KeyCode.ButtonL1)
	ContextActionService:BindAction("RSPing", onAction, true, Enum.KeyCode.G, Enum.KeyCode.ButtonR1)
	ContextActionService:BindAction("RSWatch", onAction, true, Enum.KeyCode.T, Enum.KeyCode.ButtonSelect)
	ContextActionService:BindAction("RSBreath", onAction, true, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
	ContextActionService:BindAction("RSTool1", onAction, false, Enum.KeyCode.One)
	ContextActionService:BindAction("RSTool2", onAction, false, Enum.KeyCode.Two)
	ContextActionService:BindAction("RSTool3", onAction, false, Enum.KeyCode.Three)
	ContextActionService:BindAction("RSToolPad", onAction, false, Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadUp, Enum.KeyCode.DPadRight)
	local titles = { RSInteract = "Tangan", RSDrop = "Taruh", RSThrow = "Lempar", RSLight = "Senter", RSPing = "Ping", RSWatch = "Jam", RSBreath = "Napas" }
	for action, title in titles do
		ContextActionService:SetTitle(action, title)
	end
	ContextActionService:SetPosition("RSInteract", UDim2.new(1, -95, 1, -230))
	ContextActionService:SetPosition("RSThrow", UDim2.new(1, -175, 1, -250))
	ContextActionService:SetPosition("RSDrop", UDim2.new(1, -95, 1, -300))
	ContextActionService:SetPosition("RSLight", UDim2.new(1, -255, 1, -200))
	ContextActionService:SetPosition("RSPing", UDim2.new(1, -255, 1, -270))
	ContextActionService:SetPosition("RSWatch", UDim2.new(0, 20, 0, 140))
	ContextActionService:SetPosition("RSBreath", UDim2.new(1, -330, 1, -150))
	Hud.onTool = function(slot)
		toolSlot(slot, true)
		task.delay(0.05, function()
			if toolHold == nil then
				return
			end
		end)
	end

	-- the camera look, ten times a second
	task.spawn(function()
		while true do
			local cam = Workspace.CurrentCamera
			if cam and State.mode == "Night" then
				look:FireServer(cam.CFrame.LookVector)
			end
			task.wait(0.1)
		end
	end)

	RunService.RenderStepped:Connect(function()
		local status = State.status()
		-- target under the crosshair
		local hit = nil
		if not Actions.blocked and status ~= "hidden" and status ~= "caught" and status ~= "cab" then
			local result = castFromCamera(Config.REACH + 2.5)
			hit = result and result.Instance
		end
		local inst, kind = kindOf(hit)
		target, targetKind, targetHit = inst, kind, hit
		local text = nil
		local holdable = false
		if inst and kind then
			if status == "arwah" then
				text = nil
			else
				text, holdable = promptFor(inst, kind)
			end
		elseif hit and (State.self or {}).hands then
			local mate = teammateUnder(hit)
			if mate then
				text = "[E] Oper ke " .. mate.DisplayName
			end
		end
		if status == "arwah" then
			text = "[E] Ketuk"
		end
		local me = State.self or {}
		if not text and State.mode == "Night" and me.hands then
			text = nil
		end
		Hud.setPrompt(text)
		setHighlight(if text and inst then inst else nil)
		local _ = holdable
		-- hold progress
		if hold then
			local frac = (os.clock() - hold.start) / hold.need
			if hold.kind ~= "ignition" and hold.inst and target ~= hold.inst then
				cancelHold()
			elseif frac >= 1 then
				local done = hold.onDone
				hold = nil
				Hud.setHold(nil)
				done()
			elseif os.clock() - hold.start > 0.2 then
				Hud.setHold(frac)
			end
		elseif toolHold then
			local frac = (os.clock() - toolHold.start) / toolHold.need
			Hud.setHold(math.min(frac, 1))
		elseif qDown > 0 and os.clock() - qDown > 0.15 then
			Hud.setHold(math.min((os.clock() - qDown) / 0.45, 1))
		end
	end)
end

local _ = UserInputService
return Actions
