-- Nasi Goreng KM 13 — client entry point: remotes, input, camera and screen flow.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))

local Audio = require(script.Audio)
local Cooking = require(script.Cooking)
local Cutscene = require(script.Cutscene)
local Hud = require(script.Hud)
local Lang = require(script.Lang)
local Screens = require(script.Screens)
local UI = require(script.UI)
local World = require(script.World)

Lang.set("auto")
Lang.watchWorld()

local player = Players.LocalPlayer
local intent = Net.event("Intent")
local push = Net.event("Push")
local profileFn = Net.func("Profile")

local onLeave: () -> () = function() end

local function send(action: string, ...: any)
	if action == "Lobby" then
		onLeave() -- the leaving screen covers everything until the teleport
	end
	intent:FireServer(action, ...)
end

-- Hide Roblox's own HUD elements (horror game; the party is already together).
task.spawn(function()
	for _ = 1, 20 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
			StarterGui:SetCore("ResetButtonCallback", false)
		end)
		if ok then
			break
		end
		task.wait(0.5)
	end
end)

Hud.build()
Screens.build()
Cutscene.build()

-- KE LOBI / LOBI (end card, night summary, Lembur, pause panel): a black screen while the
-- teleport to the lobby place runs. A failed teleport (always, in Studio) says why and
-- offers a retry.
local leaving = UI.new("ScreenGui", {
	Name = "KM13Leaving",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 50,
	Enabled = false,
	Parent = player:WaitForChild("PlayerGui"),
})
local leavingBox = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = leaving })
local leavingBody = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(640, 220), BackgroundTransparency = 1, Parent = leavingBox })
UI.list(nil, 18, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center).Parent = leavingBody
local leavingText = UI.text({
	Text = "Kembali ke lobi...",
	FontFace = UI.F.heavy,
	TextSize = 26,
	TextColor3 = UI.C.warm,
	TextXAlignment = Enum.TextXAlignment.Center,
	AutomaticSize = Enum.AutomaticSize.Y,
	Size = UDim2.new(1, 0, 0, 34),
	LayoutOrder = 1,
	Parent = leavingBody,
})
local retry = UI.button({ Text = "COBA LAGI", Size = UDim2.fromOffset(220, 50), Visible = false, LayoutOrder = 2, Parent = leavingBody }, function()
	send("Lobby")
end, "primary")
onLeave = function()
	leaving.Enabled = true
	leavingText.Text = "Kembali ke lobi..."
	retry.Visible = false
	UI.setModal("leaving", true)
end

-- Playing together: after MULAI, LANJUT, MAIN LAGI or the prologue the next step waits for
-- every player; this banner says so until the server moves on.
local waitGui = UI.new("ScreenGui", {
	Name = "KM13Wait",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 45,
	Enabled = false,
	Parent = player:WaitForChild("PlayerGui"),
})
local waitScale = UI.new("UIScale", { Parent = waitGui })
local waitText = UI.text({
	Text = "",
	FontFace = UI.F.bold,
	TextSize = 20,
	TextColor3 = UI.C.warm,
	TextXAlignment = Enum.TextXAlignment.Center,
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.35,
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 70),
	Size = UDim2.fromOffset(460, 44),
	Parent = waitGui,
})
UI.corner(10).Parent = waitText

local function hideWait()
	waitGui.Enabled = false
end

Screens.setSender(send)
World.setSender(send)
Cooking.setSender(send)
Cutscene.setSender(send)
Audio.setCaptionHandler(function(text, kind)
	Hud.caption(text, kind)
end)
Audio.preload()

local state: any = { phase = "Boot" }
local profile: any = { settings = {} }
local tutorialShown: { [string]: boolean } = {}

-------------------------------------------------------------------------------------------
-- Settings
-------------------------------------------------------------------------------------------
local textScale = 1

-- UI is laid out for roughly 1280×720; smaller screens (phones) get a smaller virtual
-- canvas so panels never run off the screen, larger ones grow a little.
local function applyScale()
	local view = Workspace.CurrentCamera.ViewportSize
	local fit = math.min(view.X / 1280, view.Y / 720)
	local minimum = if UI.isTouch() then 0.68 else 0.6
	local scale = math.clamp(fit, minimum, 1.15) * textScale
	Hud.setScale(scale)
	Screens.setScale(scale)
	Cutscene.setScale(scale)
	waitScale.Scale = scale
end

if RunService:IsStudio() then
	-- phone layout preview on PC (see UI.isTouch)
	player:GetAttributeChangedSignal("KM13ForceTouch"):Connect(function()
		applyScale()
		Hud.layout()
	end)
end

local function applySettings(s: any)
	if not s then
		return
	end
	Audio.setSubtitles(s.subtitles ~= false)
	Audio.setVolume(s.volume or 1)
	UserInputService.MouseDeltaSensitivity = s.sensitivity or 1
	textScale = ({ 0.9, 1, 1.18 })[s.textSize or 2] or 1
	applyScale()
	Hud.setButtonsLeft(s.buttonsLeft == true)
	Lang.set(s.lang)
	World.setSettings(s)
end
Screens.onSettings(applySettings)
Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
applyScale()

-------------------------------------------------------------------------------------------
-- Camera
-------------------------------------------------------------------------------------------
local camera = Workspace.CurrentCamera

local function setPlayCamera()
	if Cutscene.playing() then
		return
	end
	camera.CameraType = Enum.CameraType.Custom
	local char = player.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if humanoid then
		camera.CameraSubject = humanoid
	end
	player.CameraMode = Enum.CameraMode.LockFirstPerson
end

-------------------------------------------------------------------------------------------
-- Phases
-------------------------------------------------------------------------------------------
local ringing: Sound? = nil
local function stopRing()
	if ringing then
		ringing:Stop()
		ringing:Destroy()
		ringing = nil
	end
end

local function onPhase(old: string?, new: string)
	if new ~= "Dialog" and Screens.isOpen("Dialog") then
		Screens.closeDialog()
	end
	if new == "Play" then
		hideWait()
		Hud.setVisible(true)
		Screens.show("Intro", false)
		setPlayCamera()
	elseif new == "Intro" then
		Hud.setVisible(false)
	elseif new == "Summary" or new == "Ending" then
		Hud.setVisible(false)
		Cooking.stop()
		Hud.showAsk(false)
		stopRing()
		Screens.closeTransient()
	elseif new == "Dialog" then
		Hud.setVisible(false)
		Cooking.stop()
	end
	_ = old
end

local function onState(s: any)
	local old = state.phase
	state = s
	Hud.setState(s)
	World.setState(s)
	Screens.setNotes(s.notes or {}, s.rules or {})
	Audio.setMarks(if s.phase == "Play" then s.marks else 0)
	World.setMarks(s.marks)
	if old ~= s.phase then
		onPhase(old, s.phase)
	end
	if s.phase == "Play" and s.customer and s.mode == "Story" and s.night == 1 and not tutorialShown.serve then
		tutorialShown.serve = true
		Hud.hint(if UI.isTouch()
			then "Ada pembeli! Ketuk LAYANI untuk memasak, TANYA kalau ragu."
			else "Ada pembeli! Tekan E untuk LAYANI. Tekan R untuk bertanya kalau ragu.", 8)
	end
	if s.phase == "Play" and s.tarp == "closed" and s.night == 1 and not tutorialShown.closed then
		tutorialShown.closed = true
		Hud.hint("Warung tertutup. Dengarkan... buka lagi (tahan F) setelah kucing mengeong.", 8)
	end
	if not s.customer then
		Hud.showAsk(false)
	end
end

-------------------------------------------------------------------------------------------
-- Pushes from the server
-------------------------------------------------------------------------------------------
local handlers: { [string]: (any) -> () } = {}

handlers.State = onState

handlers.Wait = function(d)
	if d.off then
		hideWait()
		return
	end
	waitText.Text = `Menunggu pemain lain ({d.have}/{d.need})`
	waitGui.Enabled = true
end

-- Another player chose in the night-7 dialog: it closes here too.
handlers.DialogClose = function()
	Screens.closeDialog()
end

-- The endless road (Road.luau): while this player walks it, the other players vanish from
-- view so the stall ahead looks empty.
local roadLoop = false
local function setOthersHidden(hidden: boolean)
	for _, p in Players:GetPlayers() do
		local char = p ~= player and p.Character
		if char then
			for _, d in char:GetDescendants() do
				if d:IsA("BasePart") or d:IsA("Decal") then
					d.LocalTransparencyModifier = if hidden then 1 else 0
				end
			end
		end
	end
end
handlers.RoadLoop = function(d)
	roadLoop = d.on == true
	if not roadLoop then
		setOthersHidden(false)
	end
end
RunService.RenderStepped:Connect(function()
	if roadLoop then
		setOthersHidden(true)
	end
end)

handlers.NightIntro = function(d)
	hideWait()
	if roadLoop then
		handlers.RoadLoop({ on = false })
	end
	if Cutscene.playing() then
		Cutscene.stop()
	end
	World.resetNight()
	Cooking.stop()
	Screens.hideAll()
	tutorialShown = {}
	setPlayCamera()
	Screens.intro(d)
end

handlers.Say = function(d)
	Hud.caption(d.text, "say", d.who)
end

handlers.Caption = function(d)
	if d.kind == "info" or profile.settings == nil or profile.settings.subtitles ~= false then
		Hud.caption(d.text, d.kind)
	end
end

handlers.Hint = function(d)
	Hud.hint(d.text, d.seconds)
end

handlers.LobbyFailed = function(d)
	leavingText.Text = if d and d.studio
		then "Teleport ke lobi tidak bisa di Studio. Di game yang sudah dipublish, tombol ini memindahkan kamu ke lobi."
		else "Gagal kembali ke lobi. Coba lagi."
	retry.Visible = true
end

handlers.Sfx = function(d)
	Audio.play(d.name, d.pos, d)
end

handlers.Ambience = function(d)
	Audio.ambience(d)
end

handlers.Cook = function(d)
	Cooking.server(d)
end

handlers.Paid = function(d)
	Hud.paid(d.amount, d.tip, d.correct)
end

handlers.Mark = function(d)
	Hud.mark(d.count, d.text, profile.settings and profile.settings.reduceFlash)
	World.setMarks(d.count)
	Audio.play("stingerSoft", nil, { silentCaption = true })
end

handlers.Jumpscare = function(d)
	World.jumpscare(d)
end

handlers.Env = function(d)
	World.envFx(d.id, d.on)
end

handlers.Note = function(d)
	Screens.notebook(true, d.n)
	if d.auto then
		Hud.hint("Buku catatan Bapak ada di laci gerobak. Buka lagi kapan saja dengan Tab / tombol BUKU.", 8)
	end
end

handlers.Doc = function(d)
	Screens.doc(d)
end

handlers.Phone = function(d)
	if d.kind == "stop" then
		stopRing()
	elseif d.kind == "call" and d.ring then
		stopRing()
		ringing = Audio.play("phoneRing", nil, { duration = 30 })
	elseif d.kind == "voice" then
		stopRing()
		Hud.caption(d.text, "say", d.from)
	elseif d.kind == "sms" or d.kind == "notif" then
		Audio.play("phoneBuzz", nil, { silentCaption = true })
	end
	Hud.phone(d)
end

handlers.Dialog = function(d)
	Hud.setVisible(false)
	if d.camera then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(d.camera.from, d.camera.to)
	end
	Screens.dialog(d)
end

handlers.Summary = function(d)
	hideWait()
	Screens.summary(d)
end

handlers.LemburOver = function(d)
	hideWait()
	Screens.lemburOver(d)
end

handlers.Cutscene = function(d)
	hideWait()
	if roadLoop then
		handlers.RoadLoop({ on = false })
	end
	Hud.setVisible(false)
	Hud.clearOverlay()
	Screens.hideAll()
	Cooking.stop()
	stopRing()
	Audio.ambience({ crickets = false, radio = "off", rain = false, drone = false })
	task.spawn(Cutscene.play, d)
end

handlers.PlateFx = function(d)
	World.plateFx(d.kind)
end

handlers.TarpShadow = function(d)
	World.tarpShadow(d.kind)
end

handlers.Glimpse = function()
	World.glimpse()
end

handlers.Customer = function() end

handlers.Shop = function(list)
	profile.shop = list
	Screens.setShop(list)
end

push.OnClientEvent:Connect(function(name: string, payload: any)
	local fn = handlers[name]
	if fn then
		local ok, err = pcall(fn, payload)
		if not ok then
			warn("[KM13] push", name, err)
		end
	end
end)

Cutscene.onFinished(function(id: string, choice: string?)
	if id == "Prolog" then
		return
	end
	-- the end card: back to the lobby place, or the night of the ending again
	if choice == "lobby" then
		send("Lobby")
		return
	end
	send("PlayAgain")
	task.delay(0.4, function()
		-- the ending just reached now shows in the pause panel's gallery
		local ok, p = pcall(function()
			return profileFn:InvokeServer()
		end)
		if ok and p then
			profile = p
			Screens.setProfile(p)
		end
	end)
end)

-------------------------------------------------------------------------------------------
-- Input
-------------------------------------------------------------------------------------------
local promptVisible = 0
ProximityPromptService.PromptShown:Connect(function()
	promptVisible += 1
end)
ProximityPromptService.PromptHidden:Connect(function()
	promptVisible = math.max(0, promptVisible - 1)
end)

local function playing(): boolean
	return state.phase == "Play" and not Cutscene.playing()
end

local function blocked(): boolean
	return Screens.isOpen("Notebook") or Screens.isOpen("Doc") or Screens.isOpen("Intro") or Screens.isOpen("Summary") or Screens.isOpen("Dialog") or Screens.isOpen("Pause")
end

local function doServe()
	if Screens.isOpen("Dialog") then
		Screens.advance()
		return
	end
	if Screens.isOpen("Intro") then
		Screens.show("Intro", false)
		send("IntroDone")
		return
	end
	if not playing() or blocked() then
		return
	end
	if Cooking.active() then
		Cooking.press()
		return
	end
	-- a moment's pause after serving so a spare press never starts the next order
	if Cooking.justServed() then
		return
	end
	if state.customer and state.tarp == "open" then
		Hud.showAsk(false)
		send("Serve")
	end
end

local function doAsk()
	if not playing() or blocked() or Cooking.active() then
		return
	end
	if state.customer and not state.customer.asked and state.tarp == "open" then
		Hud.showAsk(not Hud.askVisible())
	elseif state.customer and state.customer.asked then
		Hud.hint("Kamu sudah bertanya pada pembeli ini.", 2.5)
	end
end

local function doNumber(i: number)
	if Screens.isOpen("Dialog") then
		Screens.choose(i)
		return
	end
	if not playing() or blocked() then
		return
	end
	if Cooking.active() then
		Cooking.extra(i)
	elseif Hud.askVisible() and i <= 3 then
		Hud.showAsk(false)
		send("Ask", i)
	end
end

local function doBook()
	if Screens.isOpen("Notebook") then
		Screens.notebook(false)
	elseif playing() and not blocked() then
		Screens.notebook(true)
	end
end

local function doTek()
	if not playing() or blocked() then
		return
	end
	Audio.play("tekTek", Config.POS.wok, { silentCaption = true })
	send("Tek")
end

-- Pause panel (HUD "II", P / Start): fetches a fresh profile so night select and the
-- gallery show what was reached tonight.
local pauseBusy = false
local function togglePause()
	if Screens.isOpen("Pause") then
		Screens.pause(false)
		return
	end
	if pauseBusy or Cutscene.playing() or Screens.isOpen("Dialog") or (state.phase ~= "Play" and state.phase ~= "Intro") then
		return
	end
	pauseBusy = true
	local ok, p = pcall(function()
		return profileFn:InvokeServer()
	end)
	pauseBusy = false
	if ok and p and p.version then
		profile = p
		Screens.setProfile(p)
	end
	Hud.showAsk(false)
	Screens.pause(true)
end

local function doLight()
	if not playing() or blocked() then
		return
	end
	World.toggleTorch()
end

-- Hold to close / open the stall.
local holding = false
local holdStart = 0
local function holdBegin()
	if not playing() or blocked() then
		return
	end
	holding = true
	holdStart = os.clock()
end
local function holdEnd()
	holding = false
	Hud.holdProgress("Tarp", nil)
end

RunService.RenderStepped:Connect(function()
	if not holding then
		return
	end
	if not playing() then
		holdEnd()
		return
	end
	local closing = state.tarp == "open" or state.tarp == "opening"
	local need = if closing then Config.CLOSE_HOLD else Config.OPEN_HOLD
	local t = (os.clock() - holdStart) / need
	Hud.holdProgress("Tarp", math.clamp(t, 0, 1))
	if t >= 1 then
		holdEnd()
		if closing and Cooking.active() then
			Cooking.stop()
		end
		send("Tarp", closing)
	end
end)

local function bind(name: string, fn: (Enum.UserInputState) -> (), ...: Enum.KeyCode)
	ContextActionService:BindAction(name, function(_, inputState)
		fn(inputState)
		return Enum.ContextActionResult.Sink
	end, false, ...)
end

ContextActionService:BindAction("KM13Serve", function(_, inputState)
	if inputState ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	-- let ProximityPrompts (gas, notes, stove) take E when no customer needs us
	local busy = Cooking.active() or Screens.isOpen("Dialog") or Screens.isOpen("Intro") or (state.customer ~= nil and state.tarp == "open")
	if promptVisible > 0 and not busy then
		return Enum.ContextActionResult.Pass
	end
	doServe()
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.E, Enum.KeyCode.ButtonX)

bind("KM13Tarp", function(s)
	if s == Enum.UserInputState.Begin then
		holdBegin()
	elseif s == Enum.UserInputState.End or s == Enum.UserInputState.Cancel then
		holdEnd()
	end
end, Enum.KeyCode.F, Enum.KeyCode.ButtonB)

bind("KM13Light", function(s)
	if s == Enum.UserInputState.Begin then
		doLight()
	end
end, Enum.KeyCode.Q, Enum.KeyCode.ButtonY)

bind("KM13Ask", function(s)
	if s == Enum.UserInputState.Begin then
		if Cooking.active() then
			doNumber(1)
		else
			doAsk()
		end
	end
end, Enum.KeyCode.R, Enum.KeyCode.DPadUp)

bind("KM13Tek", function(s)
	if s == Enum.UserInputState.Begin then
		doTek()
	end
end, Enum.KeyCode.T, Enum.KeyCode.ButtonL1)

bind("KM13Pause", function(s)
	if s == Enum.UserInputState.Begin then
		task.spawn(togglePause)
	end
end, Enum.KeyCode.P, Enum.KeyCode.ButtonStart)

bind("KM13Book", function(s)
	if s == Enum.UserInputState.Begin then
		doBook()
	end
end, Enum.KeyCode.Tab, Enum.KeyCode.ButtonSelect)

bind("KM13Cancel", function(s)
	if s == Enum.UserInputState.Begin then
		Cooking.cancel()
		Hud.showAsk(false)
	end
end, Enum.KeyCode.Backspace, Enum.KeyCode.ButtonR1)

local NUM_KEYS = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.KeypadOne] = 1,
	[Enum.KeyCode.KeypadTwo] = 2,
	[Enum.KeyCode.KeypadThree] = 3,
	[Enum.KeyCode.KeypadFour] = 4,
	[Enum.KeyCode.DPadRight] = 2,
	[Enum.KeyCode.DPadDown] = 3,
	[Enum.KeyCode.DPadLeft] = 4,
}
ContextActionService:BindAction("KM13Numbers", function(_, inputState, input)
	if inputState == Enum.UserInputState.Begin then
		local n = NUM_KEYS[input.KeyCode]
		if n then
			doNumber(n)
		end
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.KeypadOne, Enum.KeyCode.KeypadTwo, Enum.KeyCode.KeypadThree, Enum.KeyCode.KeypadFour, Enum.KeyCode.DPadRight, Enum.KeyCode.DPadDown, Enum.KeyCode.DPadLeft)

-- HUD buttons (mouse / touch)
Hud.onAction(function(action: string, phase: string)
	if action == "Tarp" then
		if phase == "begin" then
			holdBegin()
		elseif phase == "end" then
			holdEnd()
		end
	elseif action == "Serve" then
		doServe()
	elseif action == "Light" then
		doLight()
	elseif action == "Ask" then
		doAsk()
	elseif action == "Tek" then
		doTek()
	elseif action == "Book" then
		doBook()
	elseif action == "Pause" then
		task.spawn(togglePause)
	elseif action:sub(1, 8) == "Question" then
		doNumber(tonumber(action:sub(9)) :: number)
	elseif action:sub(1, 5) == "Extra" then
		doNumber(tonumber(action:sub(6)) :: number)
	elseif action == "PhoneAnswer" then
		stopRing()
		send("Phone")
	end
end)

-- Clicking anywhere advances dialog lines.
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if Screens.isOpen("Dialog") and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		Screens.advance()
	end
end)

UserInputService.LastInputTypeChanged:Connect(function()
	Hud.layout()
end)

-- Character
player.CharacterAdded:Connect(function(char)
	task.wait()
	if state.phase == "Play" then
		setPlayCamera()
	end
	local humanoid = char:WaitForChild("Humanoid", 5) :: Humanoid?
	if humanoid then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	end
end)

-- First profile load: settings, language, touch-button side. There is no title menu: the
-- server starts the game once we tell it we are listening.
task.spawn(function()
	for _ = 1, 10 do
		local ok, p = pcall(function()
			return profileFn:InvokeServer()
		end)
		if ok and p and p.version then
			profile = p
			Screens.setProfile(p)
			applySettings(p.settings)
			break
		end
		task.wait(1)
	end
	send("Ready")
end)

print("[KM13] client ready")
