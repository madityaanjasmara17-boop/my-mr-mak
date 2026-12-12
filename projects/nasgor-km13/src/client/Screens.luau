-- Full-screen UI: the pause panel, ending gallery, settings, cosmetic shop, night intro,
-- nightly summary, dialogs with choices (Mbah Beringin), the notebook (Catatan + rules
-- card), documents and the Mode Lembur result. There is no title menu and no night select:
-- the lobby is the way in and out.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CutsceneData = require(Shared:WaitForChild("CutsceneData"))
local Notes = require(Shared:WaitForChild("Notes"))
local Util = require(Shared:WaitForChild("Util"))

local UI = require(script.Parent.UI)

local Screens = {}

local C, F = UI.C, UI.F
local player = Players.LocalPlayer

local gui: ScreenGui
local pages: { [string]: Frame } = {}
local send: (string, ...any) -> () = function() end
local settingsChanged: (any) -> () = function() end
local profile: any = {}
local notesOwned: { [number]: boolean } = {}
local rulesOwned: { number } = {}
local dialogState: any = nil

function Screens.setSender(fn: (string, ...any) -> ())
	send = fn
end

-- The player's profile summary (there is no title menu to hand it over at the start).
function Screens.setProfile(p: any)
	if p then
		profile = p
	end
end

function Screens.onSettings(fn: (any) -> ())
	settingsChanged = fn
end

local function page(name: string, dim: number?): Frame
	local f = UI.new("Frame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.bg,
		BackgroundTransparency = dim or 0.25,
		BorderSizePixel = 0,
		Visible = false,
		Parent = gui,
	})
	pages[name] = f
	return f
end

local function show(name: string, on: boolean)
	local p = pages[name]
	if p then
		p.Visible = on
		UI.setModal("screen_" .. name, on)
	end
end
Screens.show = show

function Screens.isOpen(name: string): boolean
	local p = pages[name]
	return p ~= nil and p.Visible
end

function Screens.anyOpen(): boolean
	for _, p in pages do
		if p.Visible then
			return true
		end
	end
	return false
end

local function closeButton(parent: Instance, onClose: () -> ())
	local b = UI.button({
		Text = "×  KEMBALI",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 60),
		Size = UDim2.fromOffset(160, 44),
		ZIndex = 5,
		Parent = parent,
	}, onClose, "ghost")
	return b
end

local function title(parent: Instance, text: string, y: number?)
	return UI.text({
		Text = text,
		FontFace = F.heavy,
		TextSize = 34,
		TextColor3 = C.warm,
		Position = UDim2.fromOffset(0, y or 64),
		Size = UDim2.new(1, 0, 0, 44),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = parent,
	})
end

-------------------------------------------------------------------------------------------
-- Ending gallery (7 polaroids)
-------------------------------------------------------------------------------------------
local galleryGrid: Frame
local ENDING_HINT = {
	E1 = "Mati", E2 = "Bangkrut", E3 = "Rahasia", E4 = "Buruk", E5 = "Kelam", E6 = "Pahit-manis", E7 = "True ending",
}
local function buildGallery()
	local p = page("Gallery", 0.1)
	title(p, "GALERI ENDING")
	closeButton(p, function()
		show("Gallery", false)
	end)
	galleryGrid = UI.new("ScrollingFrame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 130),
		Size = UDim2.new(0.92, 0, 1, -150),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = p,
	})
	UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(220, 300), CellPadding = UDim2.fromOffset(18, 18), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Parent = galleryGrid })
end

function Screens.gallery()
	for _, c in galleryGrid:GetChildren() do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	for i, id in CutsceneData.ORDER do
		local data = CutsceneData[id]
		local open = profile.testUnlock == true or (profile.endings and profile.endings[id])
		local card = UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(236, 232, 220), BorderSizePixel = 0, LayoutOrder = i, Rotation = (i % 2 == 0) and 1.5 or -1.5, Parent = galleryGrid })
		UI.corner(4).Parent = card
		local photo = UI.new("Frame", { Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 0, 170), BackgroundColor3 = if open then Color3.fromRGB(30, 40, 60) else Color3.fromRGB(20, 20, 22), BorderSizePixel = 0, Parent = card })
		UI.text({ Text = if open then "★" else "?", FontFace = F.heavy, TextSize = 64, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), TextColor3 = if open then C.warm else Color3.fromRGB(70, 70, 75), Parent = photo })
		UI.text({ Text = `ENDING {i}/7`, FontFace = F.bold, TextSize = 13, TextColor3 = Color3.fromRGB(110, 100, 90), Position = UDim2.fromOffset(12, 188), Size = UDim2.new(1, -24, 0, 16), Parent = card })
		UI.text({ Text = if open then (data.title:gsub("^ENDING %d/7 — ", "")) else ENDING_HINT[id], FontFace = F.heavy, TextSize = 16, TextColor3 = C.ink, Position = UDim2.fromOffset(12, 206), Size = UDim2.new(1, -24, 0, 22), Parent = card })
		UI.text({ Text = if open then data.tagline else "Belum terbuka.", FontFace = F.hand, TextSize = 16, TextColor3 = Color3.fromRGB(80, 70, 70), Position = UDim2.fromOffset(12, 228), Size = UDim2.new(1, -24, 0, 34), TextYAlignment = Enum.TextYAlignment.Top, Parent = card })
		if open then
			UI.button({ Text = "▶ Putar ulang", Position = UDim2.new(0, 12, 1, -38), Size = UDim2.new(1, -24, 0, 30), TextSize = 14, Parent = card }, function()
				show("Gallery", false)
				show("Pause", false)
				send("Replay", id)
			end, "primary")
		end
	end
	show("Gallery", true)
end

-------------------------------------------------------------------------------------------
-- Pause (⚙ on the HUD, P / Start). With no title menu, this is where settings, the gallery
-- (playing alone) and the way back to the lobby live.
-------------------------------------------------------------------------------------------
local pauseList: Frame
local function buildPause()
	local p = page("Pause", 0.35)
	title(p, "JEDA")
	pauseList = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 130), Size = UDim2.fromOffset(360, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = p })
	UI.list(nil, 10).Parent = pauseList
end

function Screens.pause(on: boolean)
	if not on then
		if Screens.isOpen("Pause") then
			show("Pause", false)
			send("Pause", false)
		end
		return
	end
	for _, c in pauseList:GetChildren() do
		if c:IsA("GuiButton") or c.Name == "PartyNote" then
			c:Destroy()
		end
	end
	-- playing together: the night does not stop, and the gallery (a replay stops the night)
	-- is left out
	local party = (profile.players or 1) > 1
	local order = 0
	local function add(text: string, fn: () -> (), style: string?)
		order += 1
		UI.button({ Name = "Btn" .. order, Text = text, Size = UDim2.new(1, 0, 0, 58), TextSize = 20, LayoutOrder = order, Parent = pauseList }, fn, style or "plain")
	end
	if party then
		order += 1
		UI.text({ Name = "PartyNote", Text = "Main bareng: malam tetap berjalan selama jeda.", TextSize = 16, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = order, Parent = pauseList })
	end
	add("LANJUTKAN", function()
		Screens.pause(false)
	end, "primary")
	add("PENGATURAN", function()
		Screens.settings()
	end)
	if not party and (profile.testUnlock or next(profile.endings or {}) ~= nil) then
		add("GALERI ENDING", function()
			Screens.gallery()
		end)
	end
	if profile.shop and #profile.shop > 0 then
		add("TOKO KOSMETIK", function()
			Screens.shop()
		end)
	end
	add("KE LOBI", function()
		show("Pause", false)
		send("Lobby")
	end, "ghost")
	show("Pause", true)
	send("Pause", true)
end

-------------------------------------------------------------------------------------------
-- Settings
-------------------------------------------------------------------------------------------
local settingsList: Frame
local current: any = {}

local function buildSettings()
	local p = page("Settings", 0.1)
	title(p, "PENGATURAN")
	closeButton(p, function()
		show("Settings", false)
		send("Settings", current)
		settingsChanged(current)
	end)
	settingsList = UI.panel({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 130), Size = UDim2.fromOffset(560, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = p })
	UI.pad(18).Parent = settingsList
	UI.list(nil, 10).Parent = settingsList
end

local function settingRow(label: string, value: string, onClick: () -> ())
	local row = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Parent = settingsList })
	UI.text({ Text = label, TextSize = 17, Size = UDim2.new(0.6, 0, 1, 0), Parent = row })
	UI.button({ Text = value, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.38, 0, 1, 0), TextSize = 16, Parent = row }, onClick, "ghost")
end

function Screens.settings()
	current = Util.copy(profile.settings or {})
	local function render()
		for _, c in settingsList:GetChildren() do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
		settingRow("Subtitle isyarat suara", if current.subtitles ~= false then "ON" else "OFF", function()
			current.subtitles = current.subtitles == false
			render()
		end)
		settingRow("Intensitas jumpscare", if current.gentle then "Lembut" else "Normal", function()
			current.gentle = not current.gentle
			render()
		end)
		settingRow("Kurangi kedipan cahaya", if current.reduceFlash then "ON" else "OFF", function()
			current.reduceFlash = not current.reduceFlash
			render()
		end)
		local sens = current.sensitivity or 1
		settingRow("Sensitivitas kamera", string.format("%.1f×", sens), function()
			local steps = { 0.4, 0.6, 0.8, 1, 1.25, 1.5, 2 }
			local idx = 1
			for i, v in steps do
				if math.abs(v - sens) < 0.01 then
					idx = i
				end
			end
			current.sensitivity = steps[idx % #steps + 1]
			render()
		end)
		local sizes = { "Kecil", "Sedang", "Besar" }
		settingRow("Ukuran teks", sizes[current.textSize or 2], function()
			current.textSize = (current.textSize or 2) % 3 + 1
			render()
		end)
		local vol = current.volume or 1
		settingRow("Volume", `{math.floor(vol * 100 + 0.5)}%`, function()
			local v = math.floor(vol * 4 + 0.5) / 4 + 0.25
			current.volume = if v > 1.01 then 0 else v
			render()
		end)
		settingRow("Tombol layar sentuh", if current.buttonsLeft then "Kiri" else "Kanan", function()
			current.buttonsLeft = not current.buttonsLeft
			render()
		end)
		local langs = { auto = "Otomatis / Auto", id = "Indonesia", en = "English" }
		local nextLang = { auto = "id", id = "en", en = "auto" }
		settingRow("Bahasa / Language", langs[current.lang or "auto"] or langs.auto, function()
			current.lang = nextLang[current.lang or "auto"] or "auto"
			render()
		end)
		settingsChanged(current)
	end
	render()
	show("Settings", true)
end

-------------------------------------------------------------------------------------------
-- Cosmetic shop (GDD §14): only items with an id configured on the server are listed.
-------------------------------------------------------------------------------------------
local shopList: Frame
local function buildShop()
	local p = page("Shop", 0.1)
	title(p, "TOKO KOSMETIK")
	closeButton(p, function()
		show("Shop", false)
	end)
	UI.text({ Text = "Semua item hanya kosmetik — tidak ada yang mengubah permainan.", TextSize = 15, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 104), Size = UDim2.new(1, 0, 0, 20), Parent = p })
	shopList = UI.panel({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 140), Size = UDim2.fromOffset(600, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = p })
	UI.pad(16).Parent = shopList
	UI.list(nil, 10).Parent = shopList
end

function Screens.shop()
	for _, c in shopList:GetChildren() do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	local market = game:GetService("MarketplaceService")
	for i, item in profile.shop or {} do
		local row = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, LayoutOrder = i, Parent = shopList })
		UI.text({ Text = `<b>{item.title}</b>\n<font size="13" color="#969CAC">{item.text}</font>`, TextSize = 17, Size = UDim2.new(0.68, 0, 1, 0), Parent = row })
		local label = if item.owned then "DIMILIKI" elseif item.kind == "product" then "TRAKTIR" else "BELI"
		UI.button({ Text = label, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(150, 42), TextSize = 16, AutoButtonColor = not item.owned, Parent = row }, function()
			if item.owned then
				return
			end
			pcall(function()
				if item.kind == "pass" then
					market:PromptGamePassPurchase(player, item.id)
				else
					market:PromptProductPurchase(player, item.id)
				end
			end)
		end, if item.owned then "ghost" else "primary")
	end
	show("Shop", true)
end

function Screens.setShop(list: { any })
	profile.shop = list
	if Screens.isOpen("Shop") then
		Screens.shop()
	end
end

-------------------------------------------------------------------------------------------
-- Night intro and summary
-------------------------------------------------------------------------------------------
local introBody: Frame
local function buildIntro()
	local p = page("Intro", 0)
	p.BackgroundColor3 = Color3.new(0, 0, 0)
	introBody = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(640, 460), BackgroundTransparency = 1, Parent = p })
	UI.list(nil, 10, Enum.HorizontalAlignment.Center).Parent = introBody
end

function Screens.intro(data: any)
	for _, c in introBody:GetChildren() do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
	local function line(text: string, size: number, color: Color3?, font: Font?, order: number, h: number?)
		UI.text({ Text = text, TextSize = size, FontFace = font or F.body, TextColor3 = color or C.text, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, h or size + 10), LayoutOrder = order, Parent = introBody })
	end
	if data.lembur then
		line("MODE LEMBUR", 46, C.warm, F.heavy, 1)
		line("Malam tanpa akhir. Semua anomali bisa datang. Bertahan selama mungkin.", 18, C.text, nil, 2, 50)
		line(`Rekor: {data.best or 0}`, 18, C.muted, nil, 3)
	else
		line(`MALAM {data.night}`, 52, C.warm, F.heavy, 1)
		-- not upper-cased: the language layer translates the title as written in Nights
		line(data.title or "", 26, C.text, F.bold, 2)
		line(if data.night == 1 then "22:00 — 01:00" else "22:00 — 04:30", 18, C.muted, nil, 3)
		if data.quota and data.quota > 0 then
			line(`Setoran malam ini: {Util.money(data.quota)}`, 20, C.text, F.bold, 4)
		end
		if data.arrears and data.arrears > 0 then
			line(`Tunggakan ke Bang Jago: {data.arrears}/2 — sekali lagi kurang, gerobak disita.`, 16, C.red, nil, 5, 40)
		end
		if data.noteHint then
			line(`Catatan Bapak malam ini: {data.noteHint}`, 16, C.muted, F.body, 6, 44)
		end
		if data.tutorial then
			local kb = not UI.isTouch()
			line(if kb
				then "E: Layani · tahan F: Tutup warung · Q: Senter · R: Tanya · T: Tek-tek · Tab: Buku\nMouse/WASD: menoleh dan berjalan"
				else "Tombol aksi ada di kanan bawah. Geser layar untuk menoleh, joystick untuk berjalan.", 15, C.muted, nil, 7, 54)
		end
	end
	local start = UI.button({ Text = "MULAI", Size = UDim2.fromOffset(240, 52), TextSize = 20, LayoutOrder = 20, Parent = introBody }, function()
		show("Intro", false)
		send("IntroDone")
	end, "primary")
	_ = start
	show("Intro", true)
end

local summaryBody: Frame
local function buildSummary()
	local p = page("Summary", 0.15)
	summaryBody = UI.panel({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(520, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = p })
	UI.pad(22).Parent = summaryBody
	UI.list(nil, 8).Parent = summaryBody
end

local function clearBody(body: Instance)
	for _, c in body:GetChildren() do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") and not c:IsA("UICorner") and not c:IsA("UIStroke") then
			c:Destroy()
		end
	end
end

function Screens.summary(s: any)
	clearBody(summaryBody)
	local order = 0
	local function row(label: string, value: string, color: Color3?)
		order += 1
		local r = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = order, Parent = summaryBody })
		UI.text({ Text = label, TextSize = 17, TextColor3 = C.muted, Size = UDim2.fromScale(0.6, 1), Parent = r })
		UI.text({ Text = value, TextSize = 17, FontFace = F.bold, TextColor3 = color or C.text, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromScale(0.4, 1), Position = UDim2.fromScale(0.6, 0), Parent = r })
	end
	order += 1
	UI.text({ Text = `MALAM {s.night} SELESAI`, FontFace = F.heavy, TextSize = 28, TextColor3 = C.warm, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = order, Parent = summaryBody })
	order += 1
	UI.text({ Text = s.title or "", TextSize = 16, TextColor3 = C.muted, LayoutOrder = order, Parent = summaryBody })
	row("Pendapatan", Util.money(s.money))
	if s.checked then
		row("Setoran", Util.money(s.quota))
		row("Status", if s.paid then "LUNAS" else "KURANG", if s.paid then C.green else C.red)
		row("Tunggakan", `{s.arrears}/2`, if s.arrears > 0 then C.red else nil)
	end
	row("Pembeli dilayani", tostring(s.served))
	row("Penjualan hilang", tostring(s.lost))
	row("Tanda", `{s.marks}/3`, if s.marks > 0 then C.amber else nil)
	row("Catatan Bapak", `{s.notes}/7` .. (if s.noteTonight then "" else "  (malam ini terlewat)"))
	row("Kebaikan", tostring(s.kindness))
	if s.perfect then
		order += 1
		UI.text({ Text = "Malam tanpa salah. Mata Elang!", TextSize = 16, TextColor3 = C.green, LayoutOrder = order, Parent = summaryBody })
	end
	order += 1
	local buttons = UI.new("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, LayoutOrder = 99, Parent = summaryBody })
	UI.list(Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Right).Parent = buttons
	if s.ending then
		UI.button({ Text = "LANJUT...", Size = UDim2.fromOffset(200, 48), Parent = buttons }, function()
			show("Summary", false)
			send("SummaryDone", "next")
		end, "danger")
	else
		UI.button({ Text = "LOBI", Size = UDim2.fromOffset(140, 48), Parent = buttons }, function()
			show("Summary", false)
			send("Lobby")
		end, "ghost")
		UI.button({ Text = `LANJUT KE MALAM {s.nextNight}`, Size = UDim2.fromOffset(240, 48), Parent = buttons }, function()
			show("Summary", false)
			send("SummaryDone", "next")
		end, "primary")
	end
	show("Summary", true)
end

function Screens.lemburOver(d: any)
	clearBody(summaryBody)
	UI.text({ Text = "LEMBUR SELESAI", FontFace = F.heavy, TextSize = 30, TextColor3 = C.warm, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 1, Parent = summaryBody })
	UI.text({ Text = `Kamu bertahan sampai {Util.clock(d.clock or 22)}.`, TextSize = 18, LayoutOrder = 2, Parent = summaryBody })
	UI.text({ Text = `Skor: {d.score}`, FontFace = F.heavy, TextSize = 26, LayoutOrder = 3, Parent = summaryBody, Size = UDim2.new(1, 0, 0, 36) })
	UI.text({ Text = if d.isBest then "Rekor baru!" else `Rekor: {d.best}`, TextSize = 18, TextColor3 = if d.isBest then C.green else C.muted, LayoutOrder = 4, Parent = summaryBody })
	UI.button({ Text = "LOBI", Size = UDim2.fromOffset(200, 48), LayoutOrder = 10, Parent = summaryBody }, function()
		show("Summary", false)
		send("Lobby")
	end, "primary")
	show("Summary", true)
end

-------------------------------------------------------------------------------------------
-- Dialog with choices
-------------------------------------------------------------------------------------------
local dialogPanel: Frame
local function buildDialog()
	local p = page("Dialog", 1)
	dialogPanel = UI.panel({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.new(0.8, 0, 0, 300), BackgroundTransparency = 0.05 })
	dialogPanel.Parent = p
	UI.pad(20).Parent = dialogPanel
	UI.text({ Name = "Speaker", Text = "", FontFace = F.heavy, TextSize = 20, TextColor3 = Color3.fromRGB(255, 210, 60), Size = UDim2.new(1, 0, 0, 26), Parent = dialogPanel })
	UI.text({ Name = "Line", Text = "", FontFace = F.serif, TextSize = 20, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 110), TextYAlignment = Enum.TextYAlignment.Top, Parent = dialogPanel })
	local choices = UI.new("Frame", { Name = "Choices", Position = UDim2.new(0, 0, 0, 150), Size = UDim2.new(1, 0, 0, 120), BackgroundTransparency = 1, Parent = dialogPanel })
	UI.list(nil, 8).Parent = choices
	UI.text({ Name = "Next", Text = "", TextSize = 13, TextColor3 = C.muted, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(300, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = dialogPanel })
end

local function typeLine(label: TextLabel, text: string)
	label.Text = text
	label.MaxVisibleGraphemes = 0
	local token = (label:GetAttribute("Token") or 0) + 1
	label:SetAttribute("Token", token)
	task.spawn(function()
		local n = utf8.len(text) or #text
		for i = 1, n do
			if label:GetAttribute("Token") ~= token then
				return
			end
			label.MaxVisibleGraphemes = i
			task.wait(1 / 45)
		end
		label.MaxVisibleGraphemes = -1
	end)
end

local function renderDialog()
	local d = dialogState
	if not d then
		return
	end
	local speaker = dialogPanel:FindFirstChild("Speaker") :: TextLabel
	local line = dialogPanel:FindFirstChild("Line") :: TextLabel
	local choices = dialogPanel:FindFirstChild("Choices") :: Frame
	local nextLabel = dialogPanel:FindFirstChild("Next") :: TextLabel
	speaker.Text = d.speaker or ""
	for _, c in choices:GetChildren() do
		if c:IsA("GuiButton") or c:IsA("TextLabel") then
			c:Destroy()
		end
	end
	if d.index <= #d.lines then
		typeLine(line, d.lines[d.index])
		nextLabel.Text = if UI.isTouch() then "ketuk untuk lanjut" else "E / klik untuk lanjut"
	end
	if d.index >= #d.lines then
		nextLabel.Text = if UI.isTouch() then "" else "1 / 2 / 3 untuk memilih"
		for i, c in d.choices do
			local label = `{i}.  {c.label}`
			if c.locked then
				label ..= `   — {c.reason or "terkunci"}`
			end
			local b = UI.button({ Text = label, Size = UDim2.new(1, 0, 0, 38), TextSize = 17, LayoutOrder = i, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = not c.locked, Parent = choices }, function()
				Screens.choose(i)
			end, if c.locked then "ghost" else "primary")
			if c.locked then
				b.TextTransparency = 0.45
			end
			UI.pad(12, 0).Parent = b
		end
	end
end

function Screens.dialog(d: any)
	dialogState = { id = d.id, speaker = d.speaker, lines = d.lines or {}, choices = d.choices or {}, index = 1 }
	show("Dialog", true)
	renderDialog()
end

function Screens.advance()
	local d = dialogState
	if not d or not Screens.isOpen("Dialog") then
		return false
	end
	if d.index < #d.lines then
		d.index += 1
		renderDialog()
		return true
	end
	return false
end

-- Another player chose (playing together): the dialog closes here too.
function Screens.closeDialog()
	dialogState = nil
	show("Dialog", false)
end

function Screens.choose(i: number)
	local d = dialogState
	if not d or not Screens.isOpen("Dialog") or d.index < #d.lines then
		return
	end
	local c = d.choices[i]
	if not c or c.locked then
		return
	end
	dialogState = nil
	show("Dialog", false)
	send("Choice", d.id, c.id)
end

-------------------------------------------------------------------------------------------
-- Notebook (Catatan Bapak + Aturan Warung)
-------------------------------------------------------------------------------------------
local bookList: Frame
local bookPage: TextLabel
local bookTitle: TextLabel
local selectedPage = 0

local function buildNotebook()
	local p = page("Notebook", 0.3)
	local book = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.new(0, 860, 0.8, 0), BackgroundColor3 = Color3.fromRGB(70, 46, 30), BorderSizePixel = 0, Parent = p })
	UI.corner(14).Parent = book
	UI.new("UISizeConstraint", { MaxSize = Vector2.new(980, 640), Parent = book })
	closeButton(p, function()
		Screens.notebook(false)
	end)
	bookList = UI.new("ScrollingFrame", { Position = UDim2.fromOffset(16, 16), Size = UDim2.new(0, 230, 1, -32), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = book })
	UI.list(nil, 6).Parent = bookList
	local paper = UI.new("Frame", { Position = UDim2.fromOffset(262, 16), Size = UDim2.new(1, -278, 1, -32), BackgroundColor3 = C.paper, BorderSizePixel = 0, Parent = book })
	UI.corner(6).Parent = paper
	UI.pad(24, 18).Parent = paper
	bookTitle = UI.text({ Text = "", FontFace = F.hand, TextSize = 26, TextColor3 = Color3.fromRGB(120, 40, 30), Size = UDim2.new(1, 0, 0, 32), Parent = paper })
	local scroll = UI.new("ScrollingFrame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.fromRGB(120, 100, 80), AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = paper })
	bookPage = UI.text({ Text = "", FontFace = F.hand, TextSize = 23, TextColor3 = C.ink, TextYAlignment = Enum.TextYAlignment.Top, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, -10, 0, 0), RichText = false, Parent = scroll })
end

local function renderBook()
	for _, c in bookList:GetChildren() do
		if c:IsA("GuiButton") then
			c:Destroy()
		end
	end
	UI.button({ Text = "Aturan Warung", Size = UDim2.new(1, 0, 0, 40), TextSize = 16, LayoutOrder = 0, Parent = bookList }, function()
		selectedPage = 0
		renderBook()
	end, if selectedPage == 0 then "primary" else "plain")
	for n = 1, 7 do
		local owned = notesOwned[n]
		UI.button({ Text = if owned then `Catatan #{n}` else `Catatan #{n}  —  ?`, Size = UDim2.new(1, 0, 0, 40), TextSize = 16, LayoutOrder = n, AutoButtonColor = owned == true, Parent = bookList }, function()
			if owned then
				selectedPage = n
				renderBook()
			end
		end, if selectedPage == n then "primary" elseif owned then "plain" else "ghost")
	end
	if selectedPage == 0 then
		bookTitle.Text = "Aturan Warung (kartu laminasi)"
		local lines = {}
		for _, r in rulesOwned do
			table.insert(lines, `{r}. {Notes.RULES[r]}`)
		end
		if #lines == 0 then
			table.insert(lines, "(Belum ada aturan. Baca Catatan #1.)")
		end
		bookPage.Text = table.concat(lines, "\n\n")
	else
		local pageData = Notes.PAGES[selectedPage]
		bookTitle.Text = pageData.title
		bookPage.Text = pageData.text
	end
end

function Screens.setNotes(list: { number }, rules: { number })
	notesOwned = {}
	for _, n in list do
		notesOwned[n] = true
	end
	rulesOwned = rules
end

function Screens.notebook(open: boolean, pageIndex: number?)
	if open then
		if pageIndex then
			selectedPage = pageIndex
			notesOwned[pageIndex] = true
		end
		renderBook()
	end
	show("Notebook", open)
end

-- Documents (Surat Perjanjian) reuse a simple paper panel.
local docTitle: TextLabel
local docText: TextLabel
local function buildDoc()
	local p = page("Doc", 0.3)
	local paper = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(560, 420), BackgroundColor3 = Color3.fromRGB(226, 210, 170), BorderSizePixel = 0, Parent = p })
	UI.corner(6).Parent = paper
	UI.pad(28, 22).Parent = paper
	docTitle = UI.text({ Text = "", FontFace = F.serif, TextSize = 24, TextColor3 = Color3.fromRGB(90, 30, 20), Size = UDim2.new(1, 0, 0, 34), TextXAlignment = Enum.TextXAlignment.Center, Parent = paper })
	docText = UI.text({ Text = "", FontFace = F.serif, TextSize = 18, TextColor3 = C.ink, Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 1, -46), TextYAlignment = Enum.TextYAlignment.Top, Parent = paper })
	closeButton(p, function()
		show("Doc", false)
	end)
end

function Screens.doc(d: any)
	docTitle.Text = d.title or ""
	docText.Text = d.text or ""
	show("Doc", true)
end

function Screens.build(): ScreenGui
	gui = UI.new("ScreenGui", {
		Name = "KM13Screens",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player:WaitForChild("PlayerGui"),
	})
	UI.new("UIScale", { Name = "Scale", Parent = gui })
	buildPause()
	buildGallery()
	buildSettings()
	buildShop()
	buildIntro()
	buildSummary()
	buildDialog()
	buildNotebook()
	buildDoc()
	return gui
end

function Screens.setScale(s: number)
	(gui:FindFirstChild("Scale") :: UIScale).Scale = s
end

function Screens.closeTransient()
	for _, name in { "Notebook", "Doc" } do
		show(name, false)
	end
end

-- Everything off (a cutscene or a night is starting).
function Screens.hideAll()
	for name in pages do
		show(name, false)
	end
	dialogState = nil
end

return Screens
