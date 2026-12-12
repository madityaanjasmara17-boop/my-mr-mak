-- The HUD (GDD 11.1), kept minimal so the tension comes from the world:
--   wristwatch (T), House Wrath as a small house icon with 5 crack levels (no numbers),
--   bag (4 slots) bottom-left, what is in your hands, tools 1-3 bottom-right with the
--   flashlight battery, stamina, lungs while hiding, the noise ripple on the screen edge,
--   pings, crew list, subtitles, radio lines and toasts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Items = require(ReplicatedStorage.Shared.Items)
local Util = require(ReplicatedStorage.Shared.Util)
local State = require(script.Parent.State)
local UI = require(script.Parent.UI)
local Controls = require(script.Parent.Controls)
local Lang = require(script.Parent.Lang)

local Hud = {}

local player = Players.LocalPlayer
local C = UI.C

local gui: ScreenGui
local refs: { [string]: any } = {}
local subtitleLines: { any } = {}
local noiseLevel = 0
Hud.watchOpen = false
Hud.onTool = function(_slot: number) end

local STATUS_ICON = { alive = "●", hidden = "◌", caught = "⛓", arwah = "☁", cab = "🚚", gudang = "●", away = "…" }
local STATUS_TEXT = { alive = "di rumah", hidden = "sembunyi", caught = "tertangkap", arwah = "arwah", cab = "di kabin", gudang = "gudang", away = "menunggu" }

local function edge(parent: Instance, name: string, size: UDim2, pos: UDim2, rotation: number): Frame
	local f = UI.frame(parent, { Name = name, Size = size, Position = pos, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1 })
	local g = Instance.new("UIGradient")
	g.Rotation = rotation
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	g.Parent = f
	return f
end

local function crackLine(parent: Instance, x: number, y: number, len: number, rot: number)
	local f = UI.frame(parent, {
		Size = UDim2.fromScale(len, 0.05),
		Position = UDim2.fromScale(x, y),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Rotation = rot,
		BackgroundColor3 = Color3.fromRGB(20, 10, 8),
		Visible = false,
		ZIndex = 4,
	})
	return f
end

function Hud.build()
	gui = UI.gui("RSHud", 2)
	-- crosshair
	refs.dot = UI.frame(gui, { Size = UDim2.fromOffset(4, 4), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.paper, BackgroundTransparency = 0.3 })
	UI.corner(refs.dot, 1)
	-- interaction prompt and hold bar
	refs.prompt = UI.text(gui, "", { Size = UDim2.fromScale(0.5, 0.04), Position = UDim2.fromScale(0.5, 0.56), AnchorPoint = Vector2.new(0.5, 0), TextStrokeTransparency = 0.4, MaxText = 22 })
	refs.holdBack = UI.frame(gui, { Size = UDim2.fromScale(0.14, 0.008), Position = UDim2.fromScale(0.5, 0.61), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromRGB(40, 36, 30), Visible = false })
	refs.holdFill = UI.frame(refs.holdBack, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.amber })
	-- toasts
	refs.toasts = UI.frame(gui, { Size = UDim2.fromScale(0.5, 0.2), Position = UDim2.fromScale(0.5, 0.08), AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1 })
	UI.list(refs.toasts, 0.04)
	-- subtitles
	refs.subs = UI.frame(gui, { Size = UDim2.fromScale(0.6, 0.12), Position = UDim2.fromScale(0.5, 0.79), AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1 })
	local subList = UI.list(refs.subs, 0.05)
	subList.VerticalAlignment = Enum.VerticalAlignment.Bottom
	-- radio
	refs.radio = UI.frame(gui, { Size = UDim2.fromScale(0.28, 0.1), Position = UDim2.fromScale(0.015, 0.32), BackgroundColor3 = Color3.fromRGB(18, 22, 18), BackgroundTransparency = 0.15, Visible = false })
	UI.corner(refs.radio, 0.1)
	UI.stroke(refs.radio, Color3.fromRGB(120, 180, 120), 1.2, 0.3)
	UI.pad(refs.radio, 0.04)
	refs.radioText = UI.text(refs.radio, "", { TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(190, 230, 190), Font = Enum.Font.Code, MaxText = 18 })
	-- noise ripple on the screen edges
	refs.ripple = UI.frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Name = "Ripple" })
	refs.rippleEdges = {
		edge(refs.ripple, "L", UDim2.fromScale(0.08, 1), UDim2.fromScale(0, 0), 0),
		edge(refs.ripple, "R", UDim2.fromScale(0.08, 1), UDim2.fromScale(0.92, 0), 180),
		edge(refs.ripple, "T", UDim2.fromScale(1, 0.1), UDim2.fromScale(0, 0), 90),
		edge(refs.ripple, "B", UDim2.fromScale(1, 0.1), UDim2.fromScale(0, 0.9), 270),
	}
	-- red pulse (hunt) and chase vignette
	refs.red = UI.frame(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(120, 0, 0), BackgroundTransparency = 1, ZIndex = 0 })

	-- House Wrath icon (top right)
	local house = UI.frame(gui, { Size = UDim2.fromScale(0.05, 0.05), Position = UDim2.fromScale(0.985, 0.03), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1 })
	UI.aspect(house, 1)
	refs.house = house
	local body = UI.frame(house, { Size = UDim2.fromScale(0.7, 0.5), Position = UDim2.fromScale(0.15, 0.48), BackgroundColor3 = C.paper })
	local roof = UI.frame(house, { Size = UDim2.fromScale(0.62, 0.62), Position = UDim2.fromScale(0.5, 0.48), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, BackgroundColor3 = C.paper, ZIndex = 1 })
	local roofClip = UI.frame(house, { Size = UDim2.fromScale(1, 0.48), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	roof.Parent = roofClip
	roof.Position = UDim2.fromScale(0.5, 1)
	local door = UI.frame(body, { Size = UDim2.fromScale(0.3, 0.6), Position = UDim2.fromScale(0.35, 0.4), BackgroundColor3 = Color3.fromRGB(40, 30, 24), ZIndex = 3 })
	refs.houseParts = { body, roof, door }
	refs.cracks = {
		{ crackLine(house, 0.35, 0.62, 0.35, 60), crackLine(house, 0.25, 0.75, 0.2, -20) },
		{ crackLine(house, 0.68, 0.6, 0.3, -55), crackLine(house, 0.75, 0.8, 0.22, 30) },
		{ crackLine(house, 0.5, 0.35, 0.3, 75), crackLine(house, 0.42, 0.52, 0.25, -40) },
		{ crackLine(house, 0.5, 0.7, 0.6, 10), crackLine(house, 0.6, 0.45, 0.4, 100), crackLine(house, 0.3, 0.45, 0.3, 130) },
	}

	-- watch (T)
	refs.watch = UI.frame(gui, { Size = UDim2.fromScale(0.16, 0.16), Position = UDim2.fromScale(0.5, 0.86), AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = Color3.fromRGB(30, 28, 24), Visible = false })
	UI.aspect(refs.watch, 1.2)
	UI.corner(refs.watch, 0.25)
	UI.stroke(refs.watch, Color3.fromRGB(150, 140, 120), 3, 0)
	refs.watchText = UI.text(refs.watch, "23:00", { Font = Enum.Font.Code, TextColor3 = Color3.fromRGB(180, 230, 170), Size = UDim2.fromScale(0.9, 0.55), Position = UDim2.fromScale(0.05, 0.1) })
	refs.watchSub = UI.text(refs.watch, "", { Font = Enum.Font.Code, TextColor3 = Color3.fromRGB(140, 180, 130), Size = UDim2.fromScale(0.9, 0.25), Position = UDim2.fromScale(0.05, 0.68), MaxText = 14 })

	-- crew list (top left)
	refs.crew = UI.frame(gui, { Size = UDim2.fromScale(0.2, 0.16), Position = UDim2.fromScale(0.015, 0.03), BackgroundTransparency = 1 })
	local crewList = UI.list(refs.crew, 0.05)
	crewList.HorizontalAlignment = Enum.HorizontalAlignment.Left

	-- status line (centre top): closing timer, cab hints ...
	refs.status = UI.text(gui, "", { Size = UDim2.fromScale(0.6, 0.04), Position = UDim2.fromScale(0.5, 0.025), AnchorPoint = Vector2.new(0.5, 0), TextStrokeTransparency = 0.3, Font = UI.BOLD_FONT, MaxText = 24 })

	-- bottom left: hands and bag
	refs.hands = UI.text(gui, "", { Size = UDim2.fromScale(0.34, 0.06), Position = UDim2.fromScale(0.015, 0.83), TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.4, MaxText = 20 })
	refs.bag = UI.frame(gui, { Size = UDim2.fromScale(0.3, 0.07), Position = UDim2.fromScale(0.015, 0.9), BackgroundTransparency = 1 })
	UI.list(refs.bag, 0.02, true).HorizontalAlignment = Enum.HorizontalAlignment.Left
	refs.bagSlots = {}
	for i = 1, Config.BAG_SLOTS do
		local slot = UI.frame(refs.bag, { Size = UDim2.fromScale(0.235, 1), BackgroundColor3 = Color3.fromRGB(28, 24, 20), BackgroundTransparency = 0.2, LayoutOrder = i })
		UI.corner(slot, 0.15)
		UI.stroke(slot, Color3.fromRGB(110, 100, 86), 1, 0.4)
		local t = UI.text(slot, "", { Size = UDim2.fromScale(0.92, 0.9), Position = UDim2.fromScale(0.04, 0.05), MaxText = 13 })
		refs.bagSlots[i] = { frame = slot, label = t }
	end

	-- bottom right: tools and battery
	refs.tools = UI.frame(gui, { Size = UDim2.fromScale(0.28, 0.08), Position = UDim2.fromScale(0.985, 0.9), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1 })
	local tl = UI.list(refs.tools, 0.02, true)
	tl.HorizontalAlignment = Enum.HorizontalAlignment.Right
	refs.toolSlots = {}
	for i = 1, Config.TOOL_SLOTS do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromScale(0.32, 1)
		b.BackgroundColor3 = Color3.fromRGB(28, 24, 20)
		b.BackgroundTransparency = 0.2
		b.Text = ""
		b.LayoutOrder = i
		b.Parent = refs.tools
		UI.corner(b, 0.15)
		UI.stroke(b, Color3.fromRGB(110, 100, 86), 1, 0.4)
		local key = UI.text(b, tostring(i), { Size = UDim2.fromScale(0.25, 0.35), Position = UDim2.fromScale(0.04, 0.04), TextColor3 = C.amber, Font = UI.BOLD_FONT })
		local icon = UI.text(b, "", { Size = UDim2.fromScale(0.5, 0.55), Position = UDim2.fromScale(0.25, 0.05) })
		local name = UI.text(b, "", { Size = UDim2.fromScale(0.94, 0.35), Position = UDim2.fromScale(0.03, 0.62), MaxText = 12 })
		b.Activated:Connect(function()
			Hud.onTool(i)
		end)
		refs.toolSlots[i] = { button = b, icon = icon, name = name, key = key }
	end
	refs.battery = UI.frame(gui, { Size = UDim2.fromScale(0.12, 0.012), Position = UDim2.fromScale(0.985, 0.875), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = Color3.fromRGB(40, 36, 30) })
	refs.batteryFill = UI.frame(refs.battery, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(240, 220, 120) })
	refs.batteryLabel = UI.text(gui, "🔦", { Size = UDim2.fromScale(0.03, 0.03), Position = UDim2.fromScale(0.86, 0.865), AnchorPoint = Vector2.new(1, 0) })

	-- stamina and lungs (centre bottom)
	refs.stamina = UI.frame(gui, { Size = UDim2.fromScale(0.16, 0.006), Position = UDim2.fromScale(0.5, 0.955), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromRGB(40, 36, 30), BackgroundTransparency = 0.3 })
	refs.staminaFill = UI.frame(refs.stamina, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(200, 200, 190) })
	refs.lungs = UI.frame(gui, { Size = UDim2.fromScale(0.3, 0.09), Position = UDim2.fromScale(0.5, 0.88), AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Visible = false })
	refs.lungsLabel = UI.text(refs.lungs, "Tahan SPASI untuk menahan napas", { Size = UDim2.fromScale(1, 0.5), MaxText = 18, TextStrokeTransparency = 0.4 })
	local lungBack = UI.frame(refs.lungs, { Size = UDim2.fromScale(0.7, 0.18), Position = UDim2.fromScale(0.15, 0.62), BackgroundColor3 = Color3.fromRGB(40, 30, 30) })
	UI.corner(lungBack, 0.5)
	refs.lungsFill = UI.frame(lungBack, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(150, 190, 230) })
	UI.corner(refs.lungsFill, 0.5)

	RunService.RenderStepped:Connect(Hud.step)
end

-------------------------------------------------------------------------------------------
-- Messages
-------------------------------------------------------------------------------------------
local TONE = { good = Color3.fromRGB(150, 220, 140), bad = Color3.fromRGB(240, 120, 110), warn = Color3.fromRGB(240, 200, 110), info = C.paper }

function Hud.toast(text: string, tone: string?)
	if not gui then
		return
	end
	local f = UI.frame(refs.toasts, { Size = UDim2.fromScale(1, 0.2), BackgroundColor3 = Color3.fromRGB(16, 14, 12), BackgroundTransparency = 0.25 })
	UI.corner(f, 0.3)
	local t = UI.text(f, text, { Size = UDim2.fromScale(0.96, 0.84), Position = UDim2.fromScale(0.02, 0.08), TextColor3 = TONE[tone or "info"] or C.paper, MaxText = 20 })
	local kids = {}
	for _, c in refs.toasts:GetChildren() do
		if c:IsA("Frame") then
			table.insert(kids, c)
		end
	end
	if #kids > 4 then
		kids[1]:Destroy()
	end
	task.delay(4, function()
		if f.Parent then
			UI.tween(f, 0.5, { BackgroundTransparency = 1 })
			UI.tween(t, 0.5, { TextTransparency = 1 })
			task.wait(0.5)
			f:Destroy()
		end
	end)
end

-- One-tap survey after a capture (GDD 15.1); it fades away unanswered after 25 s.
-- It sits on its own layer above the Taksir table, where it usually appears.
function Hud.survey(ghostName: string, answer: (boolean) -> ())
	local layer = UI.gui("RSSurvey", 45)
	local f = UI.frame(layer, { Name = "Survey", Size = UDim2.fromScale(0.34, 0.13), Position = UDim2.fromScale(0.5, 0.02), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromRGB(16, 14, 12), BackgroundTransparency = 0.05, ZIndex = 20 })
	UI.corner(f, 0.12)
	UI.stroke(f, C.amber, 1, 0.4)
	UI.text(f, string.format("Tertangkap oleh %s. Terasa adil?", ghostName), { Size = UDim2.fromScale(0.92, 0.42), Position = UDim2.fromScale(0.04, 0.06), ZIndex = 21, MaxText = 18 })
	local function done(fair: boolean)
		answer(fair)
		layer:Destroy()
	end
	UI.button(f, "Adil", function()
		done(true)
	end, { Size = UDim2.fromScale(0.4, 0.36), Position = UDim2.fromScale(0.06, 0.56), ZIndex = 21 })
	UI.button(f, "Tidak adil", function()
		done(false)
	end, { Size = UDim2.fromScale(0.4, 0.36), Position = UDim2.fromScale(0.54, 0.56), ZIndex = 21, BackgroundColor3 = Color3.fromRGB(80, 40, 36) })
	task.delay(25, function()
		if layer.Parent then
			layer:Destroy()
		end
	end)
end

function Hud.subtitle(text: string)
	if not gui then
		return
	end
	local t = UI.text(refs.subs, text, { Size = UDim2.fromScale(1, 0.3), TextStrokeTransparency = 0.2, TextColor3 = Color3.fromRGB(240, 236, 220), Font = UI.BODY_FONT, MaxText = 20 })
	table.insert(subtitleLines, t)
	if #subtitleLines > 3 then
		local old = table.remove(subtitleLines, 1)
		old:Destroy()
	end
	task.delay(3.2, function()
		local i = table.find(subtitleLines, t)
		if i then
			table.remove(subtitleLines, i)
		end
		if t.Parent then
			UI.tween(t, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
			task.wait(0.4)
			t:Destroy()
		end
	end)
end

local radioToken = 0
function Hud.radio(from: string, text: string)
	if not gui then
		return
	end
	radioToken += 1
	local token = radioToken
	refs.radio.Visible = true
	refs.radioText.Text = "📻 <b>" .. Lang.t(from) .. ":</b> " .. Lang.t(text)
	task.delay(math.clamp(#text / 14, 4, 9), function()
		if token == radioToken then
			refs.radio.Visible = false
		end
	end)
end

function Hud.noise(radius: number)
	noiseLevel = math.max(noiseLevel, math.clamp(radius / 30, 0, 1))
end

function Hud.setPrompt(text: string?)
	if refs.prompt then
		refs.prompt.Text = Lang.t(text or "")
	end
end

function Hud.setHold(frac: number?)
	if not refs.holdBack then
		return
	end
	if frac then
		refs.holdBack.Visible = true
		refs.holdFill.Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1)
	else
		refs.holdBack.Visible = false
	end
end

function Hud.red(alpha: number)
	if refs.red then
		refs.red.BackgroundTransparency = 1 - alpha
	end
end

-------------------------------------------------------------------------------------------
-- Every frame
-------------------------------------------------------------------------------------------
local crewRows: { [number]: TextLabel } = {}

local function updateCrew()
	local night = State.night
	local list = night and night.crew
	local mode = State.mode
	local show = mode == "Night" and list ~= nil
	refs.crew.Visible = show
	if not show then
		return
	end
	local seen = {}
	for i, m in list do
		seen[i] = true
		local row = crewRows[i]
		if not row then
			row = UI.text(refs.crew, "", { Size = UDim2.fromScale(1, 0.2), TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.4, MaxText = 16, LayoutOrder = i })
			crewRows[i] = row
		end
		local color = Config.CREW_COLORS[((m.slot - 1) % 4) + 1]
		row.Text = string.format('<font color="#%s">■</font> %s  <font transparency="0.3">%s %s</font>', color:ToHex(), m.name, STATUS_ICON[m.status] or "", Lang.t(STATUS_TEXT[m.status] or m.status))
	end
	for i, row in crewRows do
		if not seen[i] then
			row:Destroy()
			crewRows[i] = nil
		end
	end
end

function Hud.step(dt: number)
	if not gui then
		return
	end
	local me = State.self or {}
	local mode = State.mode
	local night = State.night
	local inNight = mode == "Night"
	local status = me.status or "gudang"

	-- wrath icon
	refs.house.Visible = inNight and night ~= nil
	if night then
		local cracks = night.cracks or 0
		for level, lines in refs.cracks do
			for _, l in lines do
				l.Visible = cracks >= level
			end
		end
		local pulse = if night.hunt or night.huntWarn then (math.sin(os.clock() * 8) + 1) / 2 else 0
		for _, p in refs.houseParts do
			if p.Name ~= "Frame" or true then
				local base = if cracks >= 4 then Color3.fromRGB(200, 120, 110) else C.paper
				if p == refs.houseParts[3] then
					base = Color3.fromRGB(40, 30, 24)
				end
				p.BackgroundColor3 = base:Lerp(Color3.fromRGB(220, 40, 30), pulse)
			end
		end
	end

	-- watch
	refs.watch.Visible = inNight and Hud.watchOpen and night ~= nil
	if night and Hud.watchOpen then
		refs.watchText.Text = Util.clock(night.clock or 23)
		local run = State.run
		refs.watchSub.Text = if run then ("Malam " .. run.night .. "/" .. run.nights) else ""
	end

	-- status line
	local line = ""
	if inNight then
		if night and night.closing then
			line = string.format("RUMAH MENUTUP · %d detik · ikuti suara azan", math.ceil(night.closing))
		elseif status == "caught" then
			line = "Kamu tertangkap..."
		elseif status == "arwah" then
			line = "Kamu Arwah · E: ketuk untuk memberi tanda (Penunggu juga mendengar)"
		elseif status == "cab" then
			line = "Tahan E: nyalakan mesin (pulang) · E: klakson · SPASI: keluar"
		elseif status == "hidden" then
			line = "E: keluar dari persembunyian"
		elseif night and night.huntWarn then
			line = "..."
		end
	elseif mode == "Waiting" then
		line = "Malam sedang berjalan. Kamu ikut di malam berikutnya."
	end
	refs.status.Text = Lang.t(line)

	-- hands and bag
	local hands = me.hands
	if inNight and hands then
		local cls = Items.CLASSES[hands.class]
		local fragile = if cls and cls.fragile then ", rapuh" else ""
		local cracks = if hands.cracks and hands.cracks > 0 then string.format(", retak %d×", hands.cracks) else ""
		local hint = if me.carry == "heavy" then "Berat: jalan lambat · Q: taruh" else "Klik: lempar · Q: jatuhkan · tahan Q: taruh pelan"
		refs.hands.Text = Lang.t(string.format('<font color="#%s">%s</font> (%s%s%s)\n<font size="14" transparency="0.35">%s</font>', cls.color:ToHex(), hands.name, hands.class, fragile, cracks, hint))
	else
		refs.hands.Text = ""
	end
	refs.bag.Visible = inNight
	local bag = me.bag or {}
	for i, slot in refs.bagSlots do
		local item = bag[i]
		if item then
			local cls = Items.CLASSES[item.class]
			slot.label.Text = Lang.t(item.name)
			slot.label.TextColor3 = cls and cls.color or C.paper
		else
			slot.label.Text = ""
		end
	end

	-- tools and battery
	refs.tools.Visible = inNight or mode == "Gudang"
	local tools = me.tools or {}
	for i, slot in refs.toolSlots do
		local t = tools[i]
		slot.icon.Text = t and (t.icon or "?") or ""
		slot.name.Text = t and (Lang.t(t.name or t.id) .. (if t.uses then " ×" .. t.uses else "")) or ""
		slot.button.BackgroundTransparency = if t then 0.15 else 0.6
	end
	refs.battery.Visible = inNight
	refs.batteryLabel.Visible = inNight
	local frac = math.clamp((me.battery or 0) / math.max(me.batteryMax or 180, 1), 0, 1)
	refs.batteryFill.Size = UDim2.fromScale(frac, 1)
	refs.batteryFill.BackgroundColor3 = if frac < 0.2 then Color3.fromRGB(230, 90, 70) else Color3.fromRGB(240, 220, 120)
	refs.batteryLabel.TextTransparency = if me.light then 0 else 0.6

	-- stamina
	local st = Controls.stamina / Config.STAMINA_MAX
	refs.stamina.Visible = inNight and st < 0.999
	refs.staminaFill.Size = UDim2.fromScale(st, 1)
	refs.staminaFill.BackgroundColor3 = if Controls.exhausted then Color3.fromRGB(200, 90, 80) else Color3.fromRGB(200, 200, 190)

	-- lungs while hidden
	refs.lungs.Visible = status == "hidden"
	if status == "hidden" then
		local lungs = State.lungs or me.lungs or Config.BREATH_MAX
		refs.lungsFill.Size = UDim2.fromScale(math.clamp(lungs / Config.BREATH_MAX, 0, 1), 1)
		local near = State.lungsNear
		if State.holding then
			refs.lungsLabel.Text = Lang.t("Menahan napas...")
		elseif near then
			refs.lungsLabel.Text = '<font color="#ff9a8a">' .. Lang.t("Ada yang mendekat — tahan SPASI!") .. "</font>"
		else
			refs.lungsLabel.Text = Lang.t("Tahan SPASI untuk menahan napas")
		end
	end

	-- noise ripple (own movement plus discrete sounds), unless turned off / Mandor 2
	local run = State.run
	local rippleOn = State.settings.ripple ~= false and not (run and run.mandor and run.mandor >= 2)
	local moveNoise = 0
	if inNight and status == "alive" and Controls.moving then
		moveNoise = if Controls.running then 0.8 elseif Controls.crouch then 0.1 else 0.27
	end
	noiseLevel = math.max(0, noiseLevel - dt * 0.9)
	local level = math.max(noiseLevel, moveNoise)
	for _, e in refs.rippleEdges do
		e.BackgroundTransparency = if rippleOn and inNight then 1 - level * 0.22 else 1
	end

	-- crosshair visible in first person play
	refs.dot.Visible = (inNight and status ~= "hidden") or mode == "Gudang" or mode == "Taksir"
	updateCrew()
end

local _ = player
local _2 = Workspace
return Hud
