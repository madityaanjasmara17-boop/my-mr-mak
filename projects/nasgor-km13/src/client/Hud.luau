-- In-game HUD (GDD §11): clock and night top-left, money/setoran and Tanda top-right,
-- action buttons at the bottom (right side on touch), order ticket, captions, hints,
-- phone, cooking panel, mirror inset, siege fire meter and the closed-stall darkness.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Customers = require(Shared:WaitForChild("Customers"))
local Nights = require(Shared:WaitForChild("Nights"))
local Rules = require(Shared:WaitForChild("Rules"))
local Util = require(Shared:WaitForChild("Util"))

local UI = require(script.Parent.UI)

local Hud = {}

local C, F = UI.C, UI.F
local player = Players.LocalPlayer

local gui: ScreenGui
local refs: { [string]: any } = {}
local actionHandler: ((string, string) -> ())? = nil
local lastState: any = nil
local touchGui: ScreenGui? = nil -- touch action buttons (Hud.layout)
local touchLayout = false

function Hud.onAction(fn: (string, string) -> ())
	actionHandler = fn
end

local function fire(action: string, phase: string)
	if actionHandler then
		actionHandler(action, phase)
	end
end

-- A handprint drawn with frames (palm + five fingers).
local function handprint(parent: Instance, size: number, color: Color3): Frame
	local holder = UI.new("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
	local palm = UI.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(0.62, 0.5),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Parent = holder,
	})
	UI.corner(math.floor(size * 0.18)).Parent = palm
	local fingers = { { 0.2, 0.42, 0.3 }, { 0.36, 0.5, 0.18 }, { 0.5, 0.52, 0.12 }, { 0.64, 0.5, 0.18 }, { 0.84, 0.36, 0.42 } }
	for i, f in fingers do
		local finger = UI.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(f[1], 1 - 0.42 + (if i == 5 then 0.2 else 0)),
			Size = UDim2.fromScale(0.13, f[2]),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Rotation = if i == 5 then -40 else (i - 3) * 6,
			Parent = holder,
		})
		UI.corner(20).Parent = finger
	end
	return holder
end
Hud.handprint = handprint

local function actionButton(name: string, title: string, key: string, color: Color3, holdable: boolean): TextButton
	local b = UI.new("TextButton", {
		Name = name,
		Size = UDim2.fromOffset(118, 64),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		AutoButtonColor = true,
		Text = "",
	})
	UI.corner(12).Parent = b
	UI.stroke(Color3.new(1, 1, 1), 0.82).Parent = b
	UI.text({
		Name = "Title",
		Text = title,
		FontFace = F.bold,
		TextSize = 17,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.new(0, 0, 0, 8),
		Size = UDim2.new(1, 0, 0, 24),
		TextColor3 = if color == C.warm then C.ink else C.text,
		Parent = b,
	})
	UI.text({
		Name = "Key",
		Text = key,
		FontFace = F.body,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.new(0, 0, 0, 34),
		Size = UDim2.new(1, 0, 0, 20),
		TextColor3 = if color == C.warm then Color3.fromRGB(70, 60, 50) else C.muted,
		Parent = b,
	})
	local fill = UI.new("Frame", {
		Name = "Hold",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(0, 0.08),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Parent = b,
	})
	UI.corner(4).Parent = fill
	if holdable then
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				fire(name, "begin")
			end
		end)
		b.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				fire(name, "end")
			end
		end)
	else
		b.Activated:Connect(function()
			fire(name, "tap")
		end)
	end
	return b
end

function Hud.build(): ScreenGui
	gui = UI.new("ScreenGui", {
		Name = "KM13Hud",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 5,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
		Parent = player:WaitForChild("PlayerGui"),
	})
	refs.scale = UI.new("UIScale", { Scale = 1, Parent = gui })
	-- Captions, hints and the phone stay visible even when the HUD is hidden (night
	-- summary call, dialogs), so they live on their own layer.
	refs.overlay = UI.new("ScreenGui", {
		Name = "KM13Overlay",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 6,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player:WaitForChild("PlayerGui"),
	})
	refs.overlayScale = UI.new("UIScale", { Scale = 1, Parent = refs.overlay })

	-- Overlays (behind everything else)
	refs.dark = UI.new("Frame", {
		Name = "Dark",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = gui,
	})
	-- Vignette from four gradient edges; Hud.vignette() sets its strength.
	refs.vignette = UI.new("Frame", { Name = "Vignette", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui })
	refs.vignetteEdges = {}
	for _, e in {
		{ UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0), 90 },
		{ UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0.7), -90 },
		{ UDim2.fromScale(0.25, 1), UDim2.fromScale(0, 0), 0 },
		{ UDim2.fromScale(0.25, 1), UDim2.fromScale(0.75, 0), 180 },
	} do
		local edge = UI.new("Frame", { Size = e[1], Position = e[2], BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = refs.vignette })
		UI.new("UIGradient", { Rotation = e[3], Transparency = NumberSequence.new(0, 1), Parent = edge })
		table.insert(refs.vignetteEdges, edge)
	end
	refs.flash = UI.new("Frame", {
		Name = "Flash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(120, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 20,
		Parent = gui,
	})

	-- Top-left: clock and night
	local tl = UI.panel({ Name = "Clock", Position = UDim2.fromOffset(16, 52), Size = UDim2.fromOffset(220, 92) })
	tl.Parent = gui
	UI.pad(12, 8).Parent = tl
	refs.clock = UI.text({ Text = "22:00", FontFace = F.heavy, TextSize = 34, Size = UDim2.new(1, 0, 0, 38), TextColor3 = C.warm, Parent = tl })
	refs.night = UI.text({ Text = "Malam 1 · Buka Lapak", TextSize = 15, Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 20), Parent = tl })
	refs.dawn = UI.text({ Text = "Subuh 04:30", TextSize = 13, TextColor3 = C.muted, Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 0, 18), Parent = tl })

	-- Pause: settings and the way out to the lobby (there is no title menu). P / Start too.
	local pause = UI.new("TextButton", {
		Name = "Pause",
		Position = UDim2.fromOffset(246, 52),
		Size = UDim2.fromOffset(60, 60),
		BackgroundColor3 = C.panel,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		AutoButtonColor = true,
		Text = "II",
		FontFace = F.heavy,
		TextSize = 26,
		TextColor3 = C.text,
		Parent = gui,
	})
	UI.corner(14).Parent = pause
	UI.stroke(Color3.new(1, 1, 1), 0.82).Parent = pause
	pause.Activated:Connect(function()
		fire("Pause", "tap")
	end)
	refs.pause = pause
	-- on PC the cursor is locked in first person, so the key is the way in; show it
	refs.pauseKey = UI.text({ Text = "", TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Center, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -3), Size = UDim2.new(1, 0, 0, 13), Parent = pause })

	-- Top-right: money / setoran and Tanda slots
	local tr = UI.panel({ Name = "Money", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 52), Size = UDim2.fromOffset(300, 112) })
	tr.Parent = gui
	UI.pad(12, 8).Parent = tr
	refs.money = UI.text({ Text = "Rp 0", FontFace = F.heavy, TextSize = 24, Size = UDim2.new(1, 0, 0, 28), Parent = tr })
	refs.quota = UI.text({ Text = "Setoran Rp 0", TextSize = 13, TextColor3 = C.muted, Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 18), Parent = tr })
	local barBack = UI.new("Frame", { Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = C.panel2, BorderSizePixel = 0, Parent = tr })
	UI.corner(4).Parent = barBack
	refs.bar = UI.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.amber, BorderSizePixel = 0, Parent = barBack })
	UI.corner(4).Parent = refs.bar
	local marks = UI.new("Frame", { Position = UDim2.fromOffset(0, 64), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = tr })
	UI.list(Enum.FillDirection.Horizontal, 8, nil, Enum.VerticalAlignment.Center).Parent = marks
	UI.text({ Text = "Tanda", TextSize = 13, TextColor3 = C.muted, Size = UDim2.fromOffset(46, 34), Parent = marks })
	refs.markSlots = {}
	for i = 1, 3 do
		local slot = UI.new("Frame", { Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Color3.fromRGB(70, 74, 90), BackgroundTransparency = 0.1, BorderSizePixel = 0, LayoutOrder = i, Parent = marks })
		UI.corner(8).Parent = slot
		UI.stroke(Color3.new(1, 1, 1), 0.7).Parent = slot
		local hp = handprint(slot, 28, Color3.fromRGB(10, 8, 8))
		hp.Position = UDim2.fromOffset(3, 3)
		hp.Visible = false
		refs.markSlots[i] = hp
	end
	refs.arrears = UI.text({ Text = "", TextSize = 13, TextColor3 = C.red, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(90, 34), LayoutOrder = 9, Parent = marks })

	-- Order ticket (right middle)
	local ticket = UI.panel({ Name = "Ticket", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.45, 0), Size = UDim2.fromOffset(300, 150), Visible = false })
	ticket.Parent = gui
	UI.pad(12, 10).Parent = ticket
	UI.list(nil, 6).Parent = ticket
	refs.ticketName = UI.text({ Text = "Pembeli", FontFace = F.bold, TextSize = 16, TextColor3 = C.warm, LayoutOrder = 1, Parent = ticket })
	refs.ticketText = UI.text({ Text = "", TextSize = 15, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 2, Parent = ticket })
	refs.ticketChips = UI.text({ Text = "", TextSize = 14, TextColor3 = C.muted, LayoutOrder = 3, Parent = ticket })
	refs.ticketAsk = UI.text({ Text = "", TextSize = 13, TextColor3 = C.muted, LayoutOrder = 4, Parent = ticket })
	refs.ticket = ticket
	ticket.AutomaticSize = Enum.AutomaticSize.Y

	-- Questions picker
	local ask = UI.panel({ Name = "Ask", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -96), Size = UDim2.fromOffset(360, 170), Visible = false })
	ask.Parent = gui
	UI.pad(10).Parent = ask
	UI.list(nil, 8).Parent = ask
	UI.text({ Text = "Tanya (sekali per pembeli)", TextSize = 14, TextColor3 = C.muted, LayoutOrder = 0, Parent = ask })
	for i, q in Customers.QUESTIONS do
		UI.button({ Text = `{i}.  {q}`, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = i, TextXAlignment = Enum.TextXAlignment.Left, Parent = ask }, function()
			fire("Question" .. i, "tap")
		end, "ghost")
	end
	refs.ask = ask

	-- Captions / subtitles
	local caps = UI.new("Frame", {
		Name = "Captions",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -100),
		Size = UDim2.new(0.6, 0, 0, 120),
		BackgroundTransparency = 1,
		Parent = refs.overlay,
	})
	UI.list(nil, 4, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Bottom).Parent = caps
	refs.captions = caps

	-- Hint (top centre)
	refs.hint = UI.panel({ Name = "Hint", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 52), Size = UDim2.fromOffset(520, 32), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, BackgroundColor3 = Color3.fromRGB(40, 34, 22) })
	refs.hint.Parent = refs.overlay
	UI.pad(12, 6).Parent = refs.hint
	refs.hintText = UI.text({ Text = "", TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, Size = UDim2.new(1, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.Y, TextColor3 = C.warm, Parent = refs.hint })

	-- Paid popup
	refs.paid = UI.text({ Text = "", FontFace = F.heavy, TextSize = 22, TextColor3 = C.green, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 170), Size = UDim2.fromOffset(300, 28), TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 1, Parent = gui })

	-- Mark text (centre)
	refs.markText = UI.text({ Text = "", FontFace = F.heavy, TextSize = 26, TextColor3 = Color3.fromRGB(255, 120, 110), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(700, 40), TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, ZIndex = 21, Parent = gui })

	-- Mirror inset (bottom left)
	-- Mid-left so it never covers the cooking panel or the question picker.
	local mirror = UI.new("Frame", { Name = "Mirror", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, -20), Size = UDim2.fromOffset(200, 264), BackgroundColor3 = Color3.fromRGB(110, 70, 36), BorderSizePixel = 0, Visible = false, Parent = gui })
	UI.corner(14).Parent = mirror
	local vp = UI.new("ViewportFrame", { Name = "View", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -16), BackgroundColor3 = Color3.fromRGB(14, 18, 26), Ambient = Color3.fromRGB(100, 100, 120), LightColor = Color3.fromRGB(255, 214, 150), LightDirection = Vector3.new(-0.3, -1, 0.6), Parent = mirror })
	UI.corner(10).Parent = vp
	UI.text({ Text = "cermin", TextSize = 12, TextColor3 = Color3.fromRGB(240, 220, 190), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 2), Size = UDim2.fromOffset(80, 16), TextXAlignment = Enum.TextXAlignment.Center, Parent = mirror })
	refs.mirror = mirror
	refs.mirrorView = vp

	-- Fire meter (night 7 siege)
	local fireFrame = UI.panel({ Name = "Fire", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 104), Size = UDim2.fromOffset(320, 50), Visible = false })
	fireFrame.Parent = gui
	UI.pad(10, 6).Parent = fireFrame
	UI.text({ Text = "Api kompor — tahan E di kompor", TextSize = 13, TextColor3 = C.muted, Size = UDim2.new(1, 0, 0, 16), Parent = fireFrame })
	local fireBack = UI.new("Frame", { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = C.panel2, BorderSizePixel = 0, Parent = fireFrame })
	UI.corner(6).Parent = fireBack
	refs.fireBar = UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 140, 50), BorderSizePixel = 0, Parent = fireBack })
	UI.corner(6).Parent = refs.fireBar
	refs.fire = fireFrame

	-- Phone (right bottom)
	local phone = UI.panel({ Name = "Phone", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -96), Size = UDim2.fromOffset(250, 150), Visible = false, BackgroundColor3 = Color3.fromRGB(16, 18, 24) })
	phone.Parent = refs.overlay
	UI.pad(12, 10).Parent = phone
	UI.list(nil, 6).Parent = phone
	refs.phoneFrom = UI.text({ Text = "IBU", FontFace = F.heavy, TextSize = 18, TextColor3 = C.warm, LayoutOrder = 1, Parent = phone })
	refs.phoneText = UI.text({ Text = "", TextSize = 15, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = phone })
	refs.phoneButton = UI.button({ Text = "ANGKAT", Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 3, Visible = false, Parent = phone }, function()
		fire("PhoneAnswer", "tap")
	end, "primary")
	phone.AutomaticSize = Enum.AutomaticSize.Y
	refs.phone = phone

	-- Cooking panel
	local cook = UI.panel({ Name = "Cook", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -96), Size = UDim2.fromOffset(450, 128), Visible = false })
	cook.Parent = gui
	UI.pad(12, 10).Parent = cook
	refs.cookStep = UI.text({ Text = "", FontFace = F.bold, TextSize = 18, TextColor3 = C.warm, Size = UDim2.new(1, 0, 0, 24), Parent = cook })
	refs.cookHelp = UI.text({ Text = "", TextSize = 15, Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 22), Parent = cook })
	local beat = UI.new("Frame", { Name = "Beat", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = C.panel2, BorderSizePixel = 0, Visible = false, Parent = cook })
	UI.corner(23).Parent = beat
	UI.text({ Text = "tek", FontFace = F.heavy, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), TextColor3 = C.ink, Parent = beat })
	refs.cookBeat = beat
	local chips = UI.new("Frame", { Name = "Chips", Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Visible = false, Parent = cook })
	UI.list(Enum.FillDirection.Horizontal, 6).Parent = chips
	refs.chips = {}
	for i, key in Rules.EXTRA_KEYS do
		local chip = UI.button({ Text = `{i} {Rules.EXTRA_LABEL[key]}`, Size = UDim2.fromOffset(104, 38), TextSize = 14, LayoutOrder = i, Parent = chips }, function()
			fire("Extra" .. i, "tap")
		end, "ghost")
		refs.chips[key] = chip
	end
	refs.cookChips = chips
	refs.cookProgress = UI.text({ Text = "", TextSize = 13, TextColor3 = C.muted, Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, -60, 0, 18), Parent = cook })
	refs.cook = cook

	-- Action bar
	local bar = UI.new("Frame", {
		Name = "Actions",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(780, 64),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	refs.actions = bar
	refs.buttons = {
		Serve = actionButton("Serve", "LAYANI", "E", C.warm, false),
		Tarp = actionButton("Tarp", "TUTUP", "tahan F", C.red, true),
		Light = actionButton("Light", "SENTER", "Q", C.panel2, false),
		Ask = actionButton("Ask", "TANYA", "R", C.panel2, false),
		Tek = actionButton("Tek", "TEK-TEK", "T", C.panel2, false),
		Book = actionButton("Book", "BUKU", "Tab", C.panel2, false),
	}
	local order = { "Serve", "Tarp", "Light", "Ask", "Tek", "Book" }
	for i, name in order do
		refs.buttons[name].LayoutOrder = i
		refs.buttons[name].Parent = bar
	end
	UI.list(Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Center).Parent = bar

	-- touch buttons live in their own safe-area GUI (see Hud.layout)
	local tg = UI.new("ScreenGui", {
		Name = "KM13Touch",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 6,
		Enabled = false,
		Parent = player:WaitForChild("PlayerGui"),
	})
	touchGui = tg
	tg:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if touchLayout then
			Hud.layout()
		end
	end)

	Hud.layout()
	return gui
end

local buttonsLeft = false

-- Touch screens: which side the action buttons sit on (Pengaturan).
function Hud.setButtonsLeft(on: boolean)
	if on ~= buttonsLeft then
		buttonsLeft = on
		Hud.layout()
	end
end

-- Thumb cluster around LAYANI: { button, angle in degrees (180 = toward the screen's
-- middle, 90 = up), ring (1 inner, 2 outer), size relative to LAYANI }.
local CLUSTER = {
	{ "Tarp", 180, 1, 0.78 },
	{ "Ask", 135, 1, 0.64 },
	{ "Light", 90, 1, 0.64 },
	{ "Tek", 160, 2, 0.64 },
	{ "Book", 115, 2, 0.64 },
}

-- Round buttons: the largest text size (up to the button's FitMax) at which every word fits
-- on one line, so a long word ("NOTEBOOK") shrinks instead of breaking in two. TextScaled
-- cannot do this (it breaks words, and turning wrapping off turns it off).
local function fitWords(title: TextLabel)
	local token = ((title:GetAttribute("FitToken") :: number?) or 0) + 1
	title:SetAttribute("FitToken", token)
	task.spawn(function()
		local width = (title:GetAttribute("FitWidth") :: number?) or 60
		local size = (title:GetAttribute("FitMax") :: number?) or title.TextSize
		local params = Instance.new("GetTextBoundsParams")
		params.Font = title.FontFace
		params.Width = 10000
		for word in title.Text:gmatch("%S+") do
			params.Text = word
			while size > 9 do
				params.Size = size
				local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
				if not ok or bounds.X <= width then
					break
				end
				size -= 1
			end
		end
		if title:GetAttribute("FitToken") == token and title:GetAttribute("FitMax") then
			title.TextSize = size
		end
	end)
end

local function styleButton(b: TextButton, size: number, round: boolean, titleSize: number)
	b.Size = UDim2.fromOffset(size, if round then size else 64)
	local corner = b:FindFirstChildOfClass("UICorner")
	if corner then
		corner.CornerRadius = if round then UDim.new(0.5, 0) else UDim.new(0, 12)
	end
	local title = b:FindFirstChild("Title") :: TextLabel
	local key = b:FindFirstChild("Key") :: TextLabel
	local fill = b:FindFirstChild("Hold") :: Frame
	if not title:GetAttribute("FitWatch") then
		-- the language layer and the HUD update change the text later
		title:SetAttribute("FitWatch", true)
		title:GetPropertyChangedSignal("Text"):Connect(function()
			if title:GetAttribute("FitMax") then
				fitWords(title)
			end
		end)
	end
	if round then
		title.AnchorPoint = Vector2.new(0.5, 0.5)
		title.Position = UDim2.fromScale(0.5, 0.5)
		title.Size = UDim2.new(1, -14, 0.6, 0)
		title.TextSize = titleSize
		title.TextWrapped = true
		title:SetAttribute("FitMax", titleSize)
		title:SetAttribute("FitWidth", size - 14)
		fitWords(title)
		key.Visible = false
		-- hold progress: a disc growing from the centre
		fill.AnchorPoint = Vector2.new(0.5, 0.5)
		fill.Position = UDim2.fromScale(0.5, 0.5)
		fill.Size = UDim2.fromScale(0, 0)
		local fc = fill:FindFirstChildOfClass("UICorner")
		if fc then
			fc.CornerRadius = UDim.new(0.5, 0)
		end
		fill.BackgroundTransparency = 0.55
	else
		title.AnchorPoint = Vector2.zero
		title.Position = UDim2.fromOffset(0, 8)
		title.Size = UDim2.new(1, 0, 0, 24)
		title:SetAttribute("FitMax", nil)
		title.TextSize = 17
		title.TextWrapped = false
		key.Visible = true
		fill.AnchorPoint = Vector2.new(0, 1)
		fill.Position = UDim2.fromScale(0, 1)
		fill.Size = UDim2.fromScale(0, 0.08)
		local fc = fill:FindFirstChildOfClass("UICorner")
		if fc then
			fc.CornerRadius = UDim.new(0, 4)
		end
		fill.BackgroundTransparency = 0.2
	end
end

-- Touch: thumb-sized round buttons in a separate safe-area GUI, sized from the screen's
-- height in points rather than shrunk with the rest of the HUD; the order ticket, cooking
-- and question panels move to the other side, with bigger things to tap.
-- Keyboard / gamepad: one row of labelled buttons at the bottom.
function Hud.layout()
	local bar = refs.actions :: Frame
	local touch = UI.isTouch()
	touchLayout = touch
	if touch then
		local tg = touchGui :: ScreenGui
		tg.Enabled = gui.Enabled
		bar.Visible = false
		local height = math.max(tg.AbsoluteSize.Y, 300)
		local p = math.floor(math.clamp(height * 0.27, 92, 132))
		local margin = 14
		local side = if buttonsLeft then -1 else 1
		-- LAYANI in the corner
		local serve = refs.buttons.Serve :: TextButton
		styleButton(serve, p, true, math.floor(p * 0.17))
		serve.AnchorPoint = Vector2.new(0.5, 0.5)
		local cx = margin + p / 2
		local cy = margin + p / 2
		serve.Position = if side == 1 then UDim2.new(1, -cx, 1, -cy) else UDim2.new(0, cx, 1, -cy)
		serve.Parent = tg
		local gap = 12
		for _, entry in CLUSTER do
			local b = refs.buttons[entry[1]] :: TextButton
			local s = math.floor(p * entry[4])
			local inner = p / 2 + s / 2 + gap
			local r = if entry[3] == 1 then inner else p / 2 + math.floor(p * 0.64) * 1.5 + gap + 8
			local a = math.rad(entry[2])
			local dx = math.cos(a) * r * side -- toward the middle of the screen
			local dy = -math.sin(a) * r
			styleButton(b, s, true, math.max(12, math.floor(s * 0.2)))
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = if side == 1 then UDim2.new(1, -cx + dx, 1, -cy + dy) else UDim2.new(0, cx - dx, 1, -cy + dy)
			b.Parent = tg
		end
		-- panels on the other side, taller targets
		local x = if buttonsLeft then 1 else 0
		for _, panel in { refs.cook, refs.ask } do
			panel.AnchorPoint = Vector2.new(x, 1)
			panel.Position = UDim2.new(x, if buttonsLeft then -16 else 16, 1, -16)
		end
		refs.ask.Size = UDim2.fromOffset(440, 250)
		for _, q in refs.ask:GetChildren() do
			if q:IsA("TextButton") then
				q.Size = UDim2.new(1, 0, 0, 56)
				q.TextSize = 18
			end
		end
		refs.cook.Size = UDim2.fromOffset(470, 224)
		local chips = refs.cookChips :: Frame
		chips.Size = UDim2.new(1, 0, 0, 124)
		local list = chips:FindFirstChildOfClass("UIListLayout")
		if list then
			list:Destroy()
		end
		if not chips:FindFirstChildOfClass("UIGridLayout") then
			UI.new("UIGridLayout", { CellSize = UDim2.new(0.5, -5, 0, 58), CellPadding = UDim2.fromOffset(10, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = chips })
		end
		for _, chip in refs.chips do
			chip.TextSize = 18
		end
		refs.ticket.AnchorPoint = Vector2.new(x, 0.5)
		refs.ticket.Position = UDim2.new(x, if buttonsLeft then -16 else 16, 0.42, 0)
		refs.captions.Position = UDim2.new(0.5, 0, 1, -20)
		refs.captions.Size = UDim2.new(0.38, 0, 0, 140)
		refs.phone.Position = UDim2.new(1 - x, if buttonsLeft then 16 else -16, 0, 176)
		refs.phone.AnchorPoint = Vector2.new(1 - x, 0)
	else
		if touchGui then
			touchGui.Enabled = false
		end
		bar.Visible = true
		for i, name in { "Serve", "Tarp", "Light", "Ask", "Tek", "Book" } do
			local b = refs.buttons[name] :: TextButton
			styleButton(b, 118, false, 17)
			b.AnchorPoint = Vector2.zero
			b.LayoutOrder = i
			b.Parent = bar
		end
	end
	for name, b in refs.buttons do
		local key = b:FindFirstChild("Key") :: TextLabel
		local labels = {
			Serve = UI.keyLabel("E", "X"),
			Tarp = UI.keyLabel("tahan F", "tahan B"),
			Light = UI.keyLabel("Q", "Y"),
			Ask = UI.keyLabel("R", "↑"),
			Tek = UI.keyLabel("T", "L1"),
			Book = UI.keyLabel("Tab", "Select"),
		}
		key.Text = labels[name] or ""
	end
	refs.pauseKey.Text = UI.keyLabel("P", "Start")
end

function Hud.setVisible(on: boolean)
	gui.Enabled = on
	if touchGui then
		touchGui.Enabled = on and touchLayout
	end
end

function Hud.setScale(s: number)
	refs.scale.Scale = s
	refs.overlayScale.Scale = s
end

-- Clears captions, hints and the phone (a cutscene starts).
function Hud.clearOverlay()
	for _, c in refs.captions:GetChildren() do
		if c:IsA("TextLabel") then
			c:Destroy()
		end
	end
	refs.hint.Visible = false
	refs.phone.Visible = false
end

function Hud.mirrorFrame(): (Frame, ViewportFrame)
	return refs.mirror, refs.mirrorView
end

-------------------------------------------------------------------------------------------
-- State
-------------------------------------------------------------------------------------------
function Hud.clockText(clock: number)
	refs.clock.Text = Util.clock(clock)
end

function Hud.setState(s: any)
	lastState = s
	if s.mode == "Lembur" then
		refs.night.Text = `Mode Lembur · skor {s.score}`
		refs.dawn.Text = "Malam tanpa akhir"
		refs.quota.Text = "Tanpa setoran"
		refs.bar.Size = UDim2.fromScale(0, 1)
	else
		refs.night.Text = `Malam {s.night} · {Nights.TITLES[s.night] or ""}`
		refs.dawn.Text = if s.night == 1 then "Tutup 01:00" else "Subuh 04:30"
		if s.quota > 0 then
			refs.quota.Text = `Setoran {Util.money(s.quota)}`
			refs.bar.Size = UDim2.fromScale(math.clamp(s.money / s.quota, 0, 1), 1)
			refs.bar.BackgroundColor3 = if s.money >= s.quota then C.green else C.amber
		else
			refs.quota.Text = if s.night == 7 then "Malam terakhir — tanpa setoran" else "Malam pertama — belum ada setoran"
			refs.bar.Size = UDim2.fromScale(0, 1)
		end
	end
	refs.money.Text = Util.money(s.money)
	for i = 1, 3 do
		refs.markSlots[i].Visible = s.marks >= i
	end
	refs.arrears.Text = if s.arrears > 0 then `Tunggakan {s.arrears}/2` else ""

	-- buttons
	local c = s.customer
	local serve = refs.buttons.Serve
	local title = serve:FindFirstChild("Title") :: TextLabel
	title.Text = if s.cooking then "MASAK" elseif c and c.free then "LAYANI GRATIS" elseif s.siege then "JAGA API" else "LAYANI"
	serve.BackgroundTransparency = if (c and s.tarp == "open" and not s.cooking) or s.siege then 0.05 else 0.55
	local tarp = refs.buttons.Tarp
	-- touch buttons carry no key hint, so the hold is in the name
	;(tarp:FindFirstChild("Title") :: TextLabel).Text = (if touchLayout then "TAHAN " else "") .. (if s.tarp == "open" or s.tarp == "opening" then "TUTUP" else "BUKA")
	tarp.BackgroundColor3 = if s.tarp == "open" or s.tarp == "opening" then C.red else Color3.fromRGB(60, 120, 80)
	refs.buttons.Ask.BackgroundTransparency = if c and not c.asked then 0.08 else 0.55

	-- ticket
	if c and s.tarp == "open" then
		refs.ticket.Visible = true
		refs.ticketName.Text = c.name
		local text = c.text or ""
		local name = player.DisplayName
		refs.ticketText.Text = `“{(text:gsub("{name}", name))}”`
		local o = c.order or {}
		local parts = { if o.menu == "spesial" then "Spesial" else "Biasa" }
		if (o.qty or 1) > 1 then
			table.insert(parts, `×{o.qty}`)
		end
		for _, key in Rules.EXTRA_KEYS do
			if o.extras and o.extras[key] then
				table.insert(parts, Rules.EXTRA_LABEL[key])
			end
		end
		table.insert(parts, if o.bungkus then "Bungkus" else "Makan sini")
		if o.free then
			parts = { "Gratis untuk Ucup" }
		end
		refs.ticketChips.Text = table.concat(parts, " · ")
		refs.ticketAsk.Text = if c.asked then "Sudah bertanya." else "Ragu? Tekan TANYA, lihat cermin, atau sorot senter."
	else
		refs.ticket.Visible = false
		refs.ask.Visible = false
	end

	refs.fire.Visible = s.siege == true
	refs.fireBar.Size = UDim2.fromScale(math.clamp(s.fire or 1, 0, 1), 1)
	refs.fireBar.BackgroundColor3 = if (s.fire or 1) < 0.3 then C.red else Color3.fromRGB(255, 140, 50)
	Hud.darkness(s.tarp == "closed" or s.tarp == "closing")
	Hud.vignette(if s.marks >= 2 then 0.05 elseif s.marks == 1 then 0.25 else 0.45)
end

function Hud.state()
	return lastState
end

function Hud.vignette(transparency: number)
	for _, edge in refs.vignetteEdges do
		edge.BackgroundTransparency = transparency
	end
end

local dark = false
function Hud.darkness(on: boolean)
	if on == dark then
		return
	end
	dark = on
	UI.tween(refs.dark, 0.5, { BackgroundTransparency = if on then 0.35 else 1 })
end

-------------------------------------------------------------------------------------------
-- Messages
-------------------------------------------------------------------------------------------
local CAPTION_COLOR = {
	sfx = Color3.fromRGB(200, 204, 214),
	warn = C.amber,
	safe = C.green,
	info = C.blue,
	say = C.text,
}

function Hud.caption(text: string, kind: string?, who: string?)
	local label = UI.text({
		Text = if who then `<b><font color="#FFD696">{who}:</font></b> {text}` else text,
		TextSize = 18,
		FontFace = if kind == "sfx" then Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Italic) else F.body,
		TextColor3 = CAPTION_COLOR[kind or "sfx"] or C.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		Size = UDim2.new(1, 0, 0, 24),
		LayoutOrder = math.floor(os.clock() * 100),
		Parent = refs.captions,
	})
	UI.corner(6).Parent = label
	UI.pad(8, 3).Parent = label
	local kids = {}
	for _, c in refs.captions:GetChildren() do
		if c:IsA("TextLabel") then
			table.insert(kids, c)
		end
	end
	table.sort(kids, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	while #kids > 4 do
		table.remove(kids, 1):Destroy()
	end
	local life = math.clamp(#text / 16, 3.5, 8)
	task.delay(life, function()
		if label.Parent then
			UI.tween(label, 0.5, { TextTransparency = 1, BackgroundTransparency = 1 })
			task.wait(0.55)
			label:Destroy()
		end
	end)
end

local hintToken = 0
function Hud.hint(text: string, seconds: number?)
	hintToken += 1
	local token = hintToken
	refs.hintText.Text = text
	refs.hint.Visible = true
	-- between the clock/pause and money panels (about 600 wide on a phone); long hints
	-- take a second line instead of covering them
	refs.hint.Size = UDim2.fromOffset(math.clamp(#text * 8 + 40, 260, 600), 32)
	task.delay(seconds or 6, function()
		if hintToken == token then
			refs.hint.Visible = false
		end
	end)
end

function Hud.paid(amount: number, tip: boolean, correct: boolean)
	refs.paid.Text = `+{Util.money(amount)}` .. (if tip then "  (tip cepat!)" elseif not correct then "  (salah pesanan)" else "")
	refs.paid.TextColor3 = if correct then C.green else C.amber
	refs.paid.TextTransparency = 0
	refs.paid.Position = UDim2.new(1, -24, 0, 170)
	UI.tween(refs.paid, 2.2, { TextTransparency = 1, Position = UDim2.new(1, -24, 0, 150) })
end

function Hud.mark(count: number, text: string?, reduceFlash: boolean)
	refs.flash.BackgroundTransparency = if reduceFlash then 0.75 else 0.35
	UI.tween(refs.flash, 1.2, { BackgroundTransparency = 1 })
	refs.markText.Text = (text or "Sebuah Tanda menempel di etalase...") .. `  ({count}/3)`
	refs.markText.TextTransparency = 0
	task.delay(2.5, function()
		UI.tween(refs.markText, 0.8, { TextTransparency = 1 })
	end)
	local slot = refs.markSlots[math.clamp(count, 1, 3)]
	if slot then
		slot.Visible = true
	end
end

function Hud.pulse(color: Color3, strength: number)
	refs.flash.BackgroundColor3 = color
	refs.flash.BackgroundTransparency = 1 - strength
	UI.tween(refs.flash, 0.9, { BackgroundTransparency = 1 })
	task.delay(1, function()
		refs.flash.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
	end)
end

function Hud.holdProgress(name: string, frac: number?)
	local b = refs.buttons[name]
	if not b then
		return
	end
	local fill = b:FindFirstChild("Hold") :: Frame
	fill.Size = if touchLayout then UDim2.fromScale(frac or 0, frac or 0) else UDim2.fromScale(frac or 0, 0.08)
end

function Hud.showAsk(on: boolean)
	refs.ask.Visible = on
end

function Hud.askVisible(): boolean
	return refs.ask.Visible
end

-------------------------------------------------------------------------------------------
-- Phone
-------------------------------------------------------------------------------------------
local phoneToken = 0
function Hud.phone(p: any)
	phoneToken += 1
	local token = phoneToken
	if p.kind == "stop" then
		refs.phone.Visible = false
		return
	end
	refs.phone.Visible = true
	refs.phoneFrom.Text = p.from or ""
	refs.phoneButton.Visible = false
	if p.kind == "sms" then
		refs.phoneText.Text = `💬 {p.text}`
	elseif p.kind == "notif" then
		refs.phoneText.Text = p.text
	elseif p.kind == "call" then
		refs.phoneText.Text = "memanggil..."
		refs.phoneButton.Visible = true
	elseif p.kind == "voice" then
		refs.phoneText.Text = p.text
	elseif p.kind == "callScript" then
		refs.phoneText.Text = "Panggilan masuk..."
		task.spawn(function()
			for _, line in p.lines or {} do
				task.wait(2.8)
				if phoneToken ~= token then
					return
				end
				refs.phoneText.Text = line
				Hud.caption(line, "say", p.from)
			end
		end)
	end
	local life = if p.kind == "call" then 30 elseif p.kind == "callScript" then 10 else 7
	task.delay(life, function()
		if phoneToken == token then
			refs.phone.Visible = false
		end
	end)
end

-------------------------------------------------------------------------------------------
-- Cooking panel
-------------------------------------------------------------------------------------------
function Hud.cookOpen(open: boolean)
	refs.cook.Visible = open
	if not open then
		refs.cookBeat.Visible = false
		refs.cookChips.Visible = false
	end
end

function Hud.cookStep(step: string, help: string, progress: string?)
	refs.cookStep.Text = step
	refs.cookHelp.Text = help
	refs.cookProgress.Text = progress or ""
end

function Hud.cookBeat(visible: boolean, lit: boolean?)
	refs.cookBeat.Visible = visible
	refs.cookBeat.BackgroundColor3 = if lit then C.warm else C.panel2
end

function Hud.cookChips(visible: boolean, chosen: { [string]: boolean }?)
	refs.cookChips.Visible = visible
	for key, chip in refs.chips do
		local on = chosen and chosen[key]
		chip.BackgroundColor3 = if on then C.warm else C.panel2
		chip.TextColor3 = if on then C.ink else C.text
	end
end

RunService.RenderStepped:Connect(function(dt)
	local s = lastState
	if s and s.phase == "Play" and not s.paused and gui and gui.Enabled then
		s.clock += dt / 80
		Hud.clockText(s.clock)
	end
end)

return Hud
