-- Full-screen panels: warehouse preparation (house vote, tool shop, crew, Buku Penunggu,
-- settings), the appraisal table (Taksir), the deposit day (Hari Setor) and the endings.
-- Every panel has a clear close button and frees the mouse while open.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Items = require(ReplicatedStorage.Shared.Items)
local Util = require(ReplicatedStorage.Shared.Util)
local Ghosts = require(ReplicatedStorage.Shared.Ghosts)
local Campaign = require(ReplicatedStorage.Shared.Campaign)
local Net = require(ReplicatedStorage.Shared.Net)
local State = require(script.Parent.State)
local UI = require(script.Parent.UI)
local Audio = require(script.Parent.Audio)

local Screens = {}

Screens.onBlock = function(_blocked: boolean) end

local player = Players.LocalPlayer
local intent = Net.event("Intent")
local query = Net.func("Query")
local C = UI.C

local open: { [string]: ScreenGui } = {}
local prepTab = "Rumah"
local prepGui: ScreenGui? = nil
local prepBody: Frame? = nil

local function anyOpen(): boolean
	for _, g in open do
		if g.Parent then
			return true
		end
	end
	return false
end

local function register(name: string, g: ScreenGui)
	open[name] = g
	-- a modal button frees the mouse in first person
	local modal = Instance.new("TextButton")
	modal.Name = "Modal"
	modal.Modal = true
	modal.BackgroundTransparency = 1
	modal.Text = ""
	modal.Size = UDim2.fromScale(0, 0)
	modal.Parent = g
	Screens.onBlock(true)
end

function Screens.close(name: string)
	local g = open[name]
	if g then
		g:Destroy()
		open[name] = nil
	end
	if name == "Prep" then
		prepGui = nil
		prepBody = nil
	end
	Screens.onBlock(anyOpen())
end

function Screens.closeAll()
	for name in open do
		Screens.close(name)
	end
end

function Screens.isOpen(name: string): boolean
	return open[name] ~= nil and open[name].Parent ~= nil
end

local function heading(parent: Instance, text: string, props: { [string]: any }?): TextLabel
	local p = { Font = UI.TITLE_FONT, TextColor3 = C.amber, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 34 }
	if props then
		for k, v in props do
			p[k] = v
		end
	end
	return UI.text(parent, text, p)
end

-------------------------------------------------------------------------------------------
-- Preparation panel (warehouse)
-------------------------------------------------------------------------------------------
local TABS = { "Rumah", "Toko", "Kru", "Buku", "Atur" }
local TAB_LABEL = { Rumah = "RUMAH", Toko = "TOKO ALAT", Kru = "KRU", Buku = "BUKU PENUNGGU", Atur = "PENGATURAN" }

local renderTab: (string) -> ()

local function card(parent: Instance, props: { [string]: any }): Frame
	local f = UI.frame(parent, props)
	f.BackgroundColor3 = Color3.fromRGB(38, 32, 26)
	UI.corner(f, 0.04)
	UI.stroke(f, Color3.fromRGB(120, 100, 70), 1, 0.4)
	return f
end

local function tabRumah(body: Frame)
	local run = State.run
	if not run then
		return
	end
	heading(body, string.format("Kontrak %d · %s — Malam %d dari %d", run.contract, run.contractName, run.night, run.nights), { Size = UDim2.fromScale(1, 0.08) })
	local mods = {}
	for _, m in run.modifiers or {} do
		table.insert(mods, "<b>" .. m.name .. "</b>: " .. m.desc)
	end
	UI.text(body, if #mods > 0 then "Malam terkutuk — " .. table.concat(mods, "  ·  ") else "Pilih satu rumah untuk malam ini. Rumah kecil lebih aman, rumah besar lebih kaya.", {
		Size = UDim2.fromScale(1, 0.07), Position = UDim2.fromScale(0, 0.085), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = if #mods > 0 then Color3.fromRGB(240, 170, 150) else C.dim, MaxText = 17,
	})
	if run.canTutorial then
		UI.button(body, if run.tutorialSuggested then "★ MALAM NOL — LATIHAN BERSAMA MANDOR UDIN (±6 menit)" else "Malam Nol (latihan)", function()
			intent:FireServer("Tutorial")
		end, { Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, 0.92), BackgroundColor3 = if run.tutorialSuggested then Color3.fromRGB(60, 90, 50) else Color3.fromRGB(58, 48, 36), MaxText = 16 })
	end
	local offer = run.offer or {}
	local n = math.max(#offer, 1)
	for i, h in offer do
		local w = (1 - 0.03 * (n - 1)) / n
		local c = card(body, { Size = UDim2.fromScale(w, if run.canTutorial then 0.73 else 0.8), Position = UDim2.fromScale((i - 1) * (w + 0.03), 0.17) })
		UI.pad(c, 0.03)
		heading(c, h.name, { Size = UDim2.fromScale(1, 0.12), TextColor3 = C.paper })
		UI.text(c, h.size .. "  ·  nilai barang ±" .. Util.money(h.value), { Size = UDim2.fromScale(1, 0.07), Position = UDim2.fromScale(0, 0.13), TextColor3 = C.amber, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16 })
		UI.text(c, "<i>Riwayat:</i> " .. h.owner, { Size = UDim2.fromScale(1, 0.34), Position = UDim2.fromScale(0, 0.22), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, MaxText = 17 })
		UI.text(c, "Ciri: " .. h.feature, { Size = UDim2.fromScale(1, 0.1), Position = UDim2.fromScale(0, 0.58), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.dim, MaxText = 15 })
		local voters = {}
		for name, v in run.votes or {} do
			if v == h.id then
				table.insert(voters, name)
			end
		end
		UI.text(c, if #voters > 0 then "Dipilih: " .. table.concat(voters, ", ") else "Belum ada yang memilih", { Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, 0.7), TextColor3 = C.green, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 15 })
		local mine = (run.votes or {})[player.Name] == h.id
		UI.button(c, if mine then "✓ PILIHANMU" else "PILIH RUMAH INI", function()
			intent:FireServer("Vote", h.id)
		end, { Size = UDim2.fromScale(1, 0.14), Position = UDim2.fromScale(0, 0.84), BackgroundColor3 = if mine then Color3.fromRGB(50, 90, 50) else Color3.fromRGB(58, 48, 36) })
	end
end

local function tabToko(body: Frame)
	local run = State.run
	heading(body, "Toko Alat — Kas kru: " .. Util.money(run and run.kas or 0), { Size = UDim2.fromScale(1, 0.07) })
	UI.text(body, "Setiap pemain membawa maksimal 3 alat (senter gratis). Belanja memakai Kas yang sama dengan setoran.", { Size = UDim2.fromScale(1, 0.05), Position = UDim2.fromScale(0, 0.07), TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 15 })
	local list = UI.scroll(body, { Size = UDim2.fromScale(1, 0.86), Position = UDim2.fromScale(0, 0.13) })
	local layout = UI.list(list, 0.008)
	layout.Padding = UDim.new(0, 6)
	local ok, shop = pcall(function()
		return query:InvokeServer("shop")
	end)
	if not ok or not shop then
		return
	end
	local mine = {}
	for _, t in (State.self and State.self.tools) or {} do
		mine[t.id] = t
	end
	for i, t in shop do
		local row = card(list, { Size = UDim2.new(1, -10, 0, 64), LayoutOrder = i })
		UI.text(row, t.icon, { Size = UDim2.fromScale(0.07, 0.8), Position = UDim2.fromScale(0.01, 0.1) })
		UI.text(row, string.format("<b>%s</b>  <font color=\"#e8aa46\">%s</font>%s", t.name, Util.money(t.price), if t.uses then "  ×" .. t.uses else ""), { Size = UDim2.fromScale(0.62, 0.42), Position = UDim2.fromScale(0.09, 0.05), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 18 })
		UI.text(row, t.desc .. "  <font color=\"#d08070\">Kelemahan: " .. t.weak .. "</font>", { Size = UDim2.fromScale(0.62, 0.45), Position = UDim2.fromScale(0.09, 0.5), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.dim, MaxText = 14 })
		if t.locked then
			UI.text(row, "🔒 Level Reputasi " .. tostring(t.rep), { Size = UDim2.fromScale(0.25, 0.6), Position = UDim2.fromScale(0.73, 0.2), TextColor3 = C.dim, MaxText = 15 })
		else
			UI.button(row, "BELI", function()
				intent:FireServer("Buy", t.id)
				task.delay(0.3, function()
					renderTab("Toko")
				end)
			end, { Size = UDim2.fromScale(0.12, 0.6), Position = UDim2.fromScale(0.73, 0.2) })
			if mine[t.id] then
				UI.button(row, "JUAL ½", function()
					intent:FireServer("Sell", t.id)
					task.delay(0.3, function()
						renderTab("Toko")
					end)
				end, { Size = UDim2.fromScale(0.12, 0.6), Position = UDim2.fromScale(0.865, 0.2), BackgroundColor3 = Color3.fromRGB(80, 40, 36) })
			end
		end
	end
end

local function tabKru(body: Frame)
	local run = State.run
	heading(body, "Kru", { Size = UDim2.fromScale(1, 0.07) })
	local y = 0.09
	for _, m in (run and run.members) or {} do
		local tools = {}
		for _, t in m.tools do
			table.insert(tools, t.id .. (if t.uses then "×" .. t.uses else ""))
		end
		local color = Config.CREW_COLORS[((m.slot - 1) % 4) + 1]
		UI.text(body, string.format('<font color="#%s">■</font> <b>%s</b>  %s  ·  alat: %s', color:ToHex(), m.display, if m.ready then "<font color=\"#7fd07f\">SIAP</font>" else "<font color=\"#c0a080\">belum siap</font>", if #tools > 0 then table.concat(tools, ", ") else "-"), {
			Size = UDim2.fromScale(0.54, 0.07), Position = UDim2.fromScale(0, y), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 18,
		})
		y += 0.08
	end
	local ok, prof = pcall(function()
		return query:InvokeServer("profile")
	end)
	if ok and prof then
		local endings = {}
		for id in prof.endings or {} do
			table.insert(endings, id)
		end
		table.sort(endings)
		UI.text(body, string.format("Reputasimu: <b>%d</b> · Level %d%s\nEnding terbuka: %s · Rekor Tanpa Akhir: %d kontrak",
			prof.rep, prof.level, if prof.next then " (berikutnya " .. prof.next .. ")" else "", if #endings > 0 then table.concat(endings, ", ") else "-", prof.endlessBest or 0), {
			Size = UDim2.fromScale(1, 0.12), Position = UDim2.fromScale(0, 0.55), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.dim, MaxText = 17,
		})
		local okLb, board = pcall(function()
			return query:InvokeServer("leaderboard")
		end)
		local lines = { "<b>Papan peringkat mingguan · Mode Tanpa Akhir</b>" }
		if okLb and board and #board > 0 then
			for _, e in board do
				table.insert(lines, string.format("%d. %s — %d kontrak", e.rank, e.crew, e.value))
			end
		else
			table.insert(lines, "Belum ada kru di papan minggu ini.")
		end
		UI.text(body, table.concat(lines, "\n"), { Size = UDim2.fromScale(0.45, 0.4), Position = UDim2.fromScale(0.55, 0.09), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.dim, MaxText = 15 })
		if prof.checkpoint and run and run.contract == 1 and run.night == 1 and (run.kas or 0) == 0 then
			local cp = prof.checkpoint
			UI.button(body, string.format("LANJUTKAN KONTRAK %d · MALAM %d (Kas %s)", cp.contract, cp.night, Util.money(cp.kas or 0)), function()
				intent:FireServer("Continue")
			end, { Size = UDim2.fromScale(0.6, 0.09), Position = UDim2.fromScale(0, 0.72) })
		end
	end
end

local function tabBuku(body: Frame)
	heading(body, "Buku Penunggu", { Size = UDim2.fromScale(1, 0.07) })
	local ok, book = pcall(function()
		return query:InvokeServer("book")
	end)
	if not ok or not book then
		return
	end
	local list = UI.scroll(body, { Size = UDim2.fromScale(1, 0.92), Position = UDim2.fromScale(0, 0.08) })
	local layout = UI.list(list)
	layout.Padding = UDim.new(0, 8)
	for i, g in book do
		local row = card(list, { Size = UDim2.new(1, -10, 0, 150), LayoutOrder = i })
		UI.pad(row, 0.015)
		local stage = g.stage or 0
		local lines = {}
		table.insert(lines, string.format("<b>%s</b>  <font color=\"#a09080\">(%d/4 halaman · dikenali %d× · tertangkap %d×)</font>", if stage > 0 then g.name else "???", stage, g.identified or 0, g.caught or 0))
		table.insert(lines, "<font color=\"#e8aa46\">Tanda:</font> " .. (if stage >= 1 then table.concat(g.signs, " · ") else "belum pernah ditemui"))
		table.insert(lines, "<font color=\"#e8aa46\">Aturan:</font> " .. (if stage >= 2 then g.rule else "kenali dengan benar di meja taksir"))
		table.insert(lines, "<font color=\"#e8aa46\">Cara lawan:</font> " .. (if stage >= 3 then g.counter else "—"))
		table.insert(lines, "<font color=\"#e8aa46\">Kisah pemilik:</font> " .. (if stage >= 4 then g.story else "—"))
		UI.text(row, table.concat(lines, "\n"), { TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, MaxText = 15 })
	end
end

local function toggleSetting(key: string)
	State.settings[key] = not State.settings[key]
	intent:FireServer("Settings", { [key] = State.settings[key] })
end

local function tabAtur(body: Frame)
	heading(body, "Pengaturan", { Size = UDim2.fromScale(1, 0.07) })
	local rows = {
		{ key = "subtitles", label = "Subtitle arah suara" },
		{ key = "ripple", label = "Lingkar suara di tepi layar" },
		{ key = "headbob", label = "Goyangan kamera saat berjalan" },
	}
	for i, r in rows do
		local on = State.settings[r.key] ~= false
		UI.button(body, (if on then "☑ " else "☐ ") .. r.label, function()
			toggleSetting(r.key)
			renderTab("Atur")
		end, { Size = UDim2.fromScale(0.6, 0.08), Position = UDim2.fromScale(0, 0.1 + (i - 1) * 0.1), TextXAlignment = Enum.TextXAlignment.Left })
	end
	local langNames = { auto = "Otomatis", id = "Indonesia", en = "English" }
	local nextLang = { auto = "id", id = "en", en = "auto" }
	UI.button(body, "Bahasa: " .. langNames[State.settings.lang or "auto"], function()
		State.settings.lang = nextLang[State.settings.lang or "auto"]
		intent:FireServer("Settings", { lang = State.settings.lang })
		require(script.Parent.Lang).reset()
		renderTab("Atur")
	end, { Size = UDim2.fromScale(0.36, 0.07), Position = UDim2.fromScale(0.64, 0.1) })
	local vol = State.settings.volume or 1
	UI.text(body, string.format("Volume: %d%%", math.floor(vol * 100 + 0.5)), { Size = UDim2.fromScale(0.3, 0.07), Position = UDim2.fromScale(0, 0.44), TextXAlignment = Enum.TextXAlignment.Left })
	UI.button(body, "−", function()
		State.settings.volume = math.max(0, vol - 0.1)
		intent:FireServer("Settings", { volume = State.settings.volume })
		renderTab("Atur")
	end, { Size = UDim2.fromScale(0.07, 0.07), Position = UDim2.fromScale(0.32, 0.44) })
	UI.button(body, "+", function()
		State.settings.volume = math.min(1.5, vol + 0.1)
		intent:FireServer("Settings", { volume = State.settings.volume })
		renderTab("Atur")
	end, { Size = UDim2.fromScale(0.07, 0.07), Position = UDim2.fromScale(0.4, 0.44) })
	local sens = State.settings.sensitivity or 1
	UI.text(body, string.format("Sensitivitas kamera: %.1f", sens), { Size = UDim2.fromScale(0.3, 0.07), Position = UDim2.fromScale(0, 0.54), TextXAlignment = Enum.TextXAlignment.Left })
	local function setSens(v: number)
		State.settings.sensitivity = math.clamp(v, 0.3, 2.5)
		game:GetService("UserInputService").MouseDeltaSensitivity = State.settings.sensitivity
		intent:FireServer("Settings", { sensitivity = State.settings.sensitivity })
		renderTab("Atur")
	end
	UI.button(body, "−", function()
		setSens(sens - 0.1)
	end, { Size = UDim2.fromScale(0.07, 0.07), Position = UDim2.fromScale(0.32, 0.54) })
	UI.button(body, "+", function()
		setSens(sens + 0.1)
	end, { Size = UDim2.fromScale(0.07, 0.07), Position = UDim2.fromScale(0.4, 0.54) })
	UI.text(body, "Kontrol: WASD gerak · Shift lari · C jongkok · E interaksi (tahan: pintu pelan) · Q jatuhkan (tahan: taruh) · Klik lempar · F senter · 1-3 alat · G ping · T jam · Spasi tahan napas saat sembunyi", {
		Size = UDim2.fromScale(1, 0.16), Position = UDim2.fromScale(0, 0.7), TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 15,
	})
end

renderTab = function(tab: string)
	prepTab = tab
	local body = prepBody
	if not body or not prepGui then
		return
	end
	body:ClearAllChildren()
	if tab == "Rumah" then
		tabRumah(body)
	elseif tab == "Toko" then
		tabToko(body)
	elseif tab == "Kru" then
		tabKru(body)
	elseif tab == "Buku" then
		tabBuku(body)
	elseif tab == "Atur" then
		tabAtur(body)
	end
	-- tab buttons highlight
	local bar = prepGui:FindFirstChild("Card") and prepGui.Card:FindFirstChild("Tabs")
	if bar then
		for _, b in bar:GetChildren() do
			if b:IsA("TextButton") then
				b.BackgroundColor3 = if b.Name == tab then Color3.fromRGB(110, 80, 40) else Color3.fromRGB(58, 48, 36)
			end
		end
	end
end

local function footerText(): string
	local run = State.run
	if not run then
		return ""
	end
	local me = run.members and nil
	local _ = me
	return string.format("Kas kru <b>%s</b>  ·  Target setor <b>%s</b>  ·  Barang disimpan %d/%d%s",
		Util.money(run.kas), Util.money(run.target), run.simpan or 0, Campaign.ENDING_B_ITEMS, if (run.mandor or 0) > 0 then "  ·  Tingkat Mandor " .. run.mandor else "")
end

function Screens.openPrep(tab: string?)
	if Screens.isOpen("Prep") then
		renderTab(tab or prepTab)
		return
	end
	local g, cardFrame = UI.panel("RSPrep", 20)
	prepGui = g
	register("Prep", g)
	UI.pad(cardFrame, 0.015)
	heading(cardFrame, "GUDANG LELANG SENTOSA · PERSIAPAN", { Size = UDim2.fromScale(0.75, 0.07) })
	UI.close(cardFrame, function()
		Screens.close("Prep")
	end)
	local bar = UI.frame(cardFrame, { Name = "Tabs", Size = UDim2.fromScale(1, 0.07), Position = UDim2.fromScale(0, 0.085), BackgroundTransparency = 1 })
	UI.list(bar, 0.01, true)
	for i, t in TABS do
		local b = UI.button(bar, TAB_LABEL[t], function()
			renderTab(t)
		end, { Name = t, Size = UDim2.fromScale(0.19, 1), LayoutOrder = i })
		local _ = b
	end
	local body = UI.frame(cardFrame, { Name = "Body", Size = UDim2.fromScale(1, 0.66), Position = UDim2.fromScale(0, 0.17), BackgroundTransparency = 1 })
	prepBody = body
	local footer = UI.text(cardFrame, footerText(), { Name = "Footer", Size = UDim2.fromScale(0.62, 0.06), Position = UDim2.fromScale(0, 0.86), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 18 })
	local me = State.self or {}
	local readyNow = false
	for _, m in (State.run and State.run.members) or {} do
		if m.name == player.Name then
			readyNow = m.ready
		end
	end
	local readyBtn = UI.button(cardFrame, if readyNow then "✓ SIAP — BATAL" else "SIAP BERANGKAT", function()
		intent:FireServer("Ready", not readyNow)
	end, { Name = "Ready", Size = UDim2.fromScale(0.34, 0.1), Position = UDim2.fromScale(1, 0.84), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = if readyNow then Color3.fromRGB(50, 90, 50) else Color3.fromRGB(90, 60, 30), MaxText = 26 })
	local _ = footer
	local _2 = me
	local _3 = readyBtn
	renderTab(tab or prepTab)
end

-- Refresh the open preparation panel when the run snapshot changes.
function Screens.refreshPrep()
	if not prepGui or not Screens.isOpen("Prep") then
		return
	end
	local cardFrame = prepGui:FindFirstChild("Card")
	if not cardFrame then
		return
	end
	local footer = cardFrame:FindFirstChild("Footer")
	if footer then
		footer.Text = footerText()
	end
	local readyBtn = cardFrame:FindFirstChild("Ready") :: TextButton?
	if readyBtn then
		local readyNow = false
		for _, m in (State.run and State.run.members) or {} do
			if m.name == player.Name then
				readyNow = m.ready
			end
		end
		readyBtn:Destroy()
		UI.button(cardFrame, if readyNow then "✓ SIAP — BATAL" else "SIAP BERANGKAT", function()
			intent:FireServer("Ready", not readyNow)
		end, { Name = "Ready", Size = UDim2.fromScale(0.34, 0.1), Position = UDim2.fromScale(1, 0.84), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = if readyNow then Color3.fromRGB(50, 90, 50) else Color3.fromRGB(90, 60, 30), MaxText = 26 })
	end
	if prepTab == "Rumah" or prepTab == "Kru" then
		renderTab(prepTab)
	end
end

-------------------------------------------------------------------------------------------
-- Appraisal (Taksir)
-------------------------------------------------------------------------------------------
local taksirGui: ScreenGui? = nil
local revealed = 0
local revealToken = 0
local quizAnswered = false

local VERDICT_COLOR = { Bersih = Color3.fromRGB(140, 210, 130), Palsu = Color3.fromRGB(230, 110, 100), Berpenghuni = Color3.fromRGB(190, 150, 255) }

local function renderTaksir()
	local t = State.taksir
	local g = taksirGui
	if not t or not g then
		return
	end
	local cardFrame = g:FindFirstChild("Card") :: Frame
	local body = cardFrame:FindFirstChild("Body") :: Frame
	body:ClearAllChildren()
	local list = UI.scroll(body, { Size = UDim2.fromScale(0.62, 1) })
	local layout = UI.list(list)
	layout.Padding = UDim.new(0, 5)
	for i, it in t.items do
		if i > revealed then
			break
		end
		local row = card(list, { Size = UDim2.new(1, -10, 0, if it.needsChoice then 92 else 46), LayoutOrder = i })
		local cls = Items.CLASSES[it.class]
		UI.text(row, string.format('<font color="#%s">%s</font> <font color="#a09080">(%s%s)</font>', cls.color:ToHex(), it.name, it.class, if it.cracks > 0 then ", retak " .. it.cracks .. "×" else ""), {
			Size = UDim2.new(0.5, 0, 0, 40), Position = UDim2.fromOffset(8, 3), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 17,
		})
		UI.text(row, string.upper(it.verdict), { Size = UDim2.new(0.28, 0, 0, 40), Position = UDim2.new(0.5, 0, 0, 3), TextColor3 = VERDICT_COLOR[it.verdict], Font = UI.TITLE_FONT, MaxText = 20 })
		UI.text(row, Util.money(it.value), { Size = UDim2.new(0.2, 0, 0, 40), Position = UDim2.new(0.79, 0, 0, 3), TextColor3 = C.amber, MaxText = 18 })
		if it.needsChoice then
			local choices = {
				{ "Jual", "JUAL ×2 (Ikutan: Amarah +15)" },
				{ "Ruwat", "RUWAT (bayar 30%)" },
				{ "Simpan", "SIMPAN (loker, Ending B)" },
			}
			for k, c in choices do
				local chosen = it.choice == c[1]
				UI.button(row, c[2], function()
					intent:FireServer("Choice", it.uid, c[1])
				end, { Size = UDim2.new(0.32, -6, 0, 36), Position = UDim2.new((k - 1) * 0.333, 4, 0, 48), BackgroundColor3 = if chosen then Color3.fromRGB(80, 60, 110) else Color3.fromRGB(58, 48, 36), MaxText = 14 })
			end
			if it.chosenBy then
				UI.text(row, "dipilih " .. it.chosenBy, { Size = UDim2.new(0.3, 0, 0, 14), Position = UDim2.new(0.7, 0, 0, 30), TextColor3 = C.dim, MaxText = 11 })
			end
		end
	end
	-- side: totals, quiz, continue
	local side = UI.frame(body, { Size = UDim2.fromScale(0.36, 1), Position = UDim2.fromScale(0.64, 0), BackgroundTransparency = 1 })
	local lines = {}
	if t.allLost then
		table.insert(lines, "<font color=\"#e07060\">Seluruh kru hilang: isi bak dihargai 50%.</font>")
	end
	if t.lostCount > 0 then
		table.insert(lines, string.format("Biaya pemulihan %d kru hilang: −%s", t.lostCount, Util.money(t.lostCost)))
	end
	table.insert(lines, "<b>Total malam ini: " .. Util.money(t.total) .. "</b>")
	if #t.items == 0 then
		table.insert(lines, "Bak kosong malam ini.")
	end
	UI.text(side, table.concat(lines, "\n"), { Size = UDim2.fromScale(1, 0.25), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, MaxText = 18 })
	heading(side, "Penunggu apa tadi?", { Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, 0.27), MaxText = 22 })
	for k, q in t.quiz or {} do
		UI.button(side, q.name, function()
			if quizAnswered then
				return
			end
			quizAnswered = true
			intent:FireServer("Quiz", q.id)
			renderTaksir()
		end, { Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, 0.36 + (k - 1) * 0.09), BackgroundColor3 = if quizAnswered then Color3.fromRGB(40, 36, 32) else Color3.fromRGB(58, 48, 36), MaxText = 16 })
	end
	local doneCount, total = 0, 0
	for _, v in t.done or {} do
		if v then
			doneCount += 1
		end
	end
	for _ in Players:GetPlayers() do
		total += 1
	end
	local iDone = t.done and t.done[player.Name]
	UI.button(side, if iDone then string.format("MENUNGGU KRU (%d/%d)", doneCount, total) else "SELESAI TAKSIR ▶", function()
		if revealed < #t.items then
			revealed = #t.items
			renderTaksir()
			return
		end
		intent:FireServer("TaksirDone")
	end, { Size = UDim2.fromScale(1, 0.11), Position = UDim2.fromScale(0, 0.88), BackgroundColor3 = if iDone then Color3.fromRGB(40, 60, 40) else Color3.fromRGB(90, 60, 30), MaxText = 22 })
end

function Screens.openTaksir()
	local t = State.taksir
	if not t then
		return
	end
	if Screens.isOpen("Taksir") and taksirGui then
		renderTaksir()
		return
	end
	local g, cardFrame = UI.panel("RSTaksir", 22)
	taksirGui = g
	register("Taksir", g)
	quizAnswered = false
	UI.pad(cardFrame, 0.015)
	local houseName = Campaign.HOUSES[t.house] and Campaign.HOUSES[t.house].name or t.house
	heading(cardFrame, "MEJA TAKSIR · " .. houseName, { Size = UDim2.fromScale(0.75, 0.07) })
	UI.close(cardFrame, function()
		Screens.close("Taksir")
		taksirGui = nil
	end)
	UI.frame(cardFrame, { Name = "Body", Size = UDim2.fromScale(1, 0.9), Position = UDim2.fromScale(0, 0.09), BackgroundTransparency = 1 })
	-- reveal one by one (click "SELESAI" to skip)
	revealed = 0
	revealToken += 1
	local token = revealToken
	renderTaksir()
	task.spawn(function()
		for i = 1, #t.items do
			task.wait(0.7)
			if token ~= revealToken or not taksirGui then
				return
			end
			revealed = i
			local it = t.items[i]
			Audio.play2D(if it.verdict == "Bersih" then "stamp" elseif it.verdict == "Palsu" then "appraiseBad" else "hauntedReveal")
			renderTaksir()
		end
	end)
end

function Screens.updateTaksir()
	if taksirGui and Screens.isOpen("Taksir") then
		local t = State.taksir
		if t and revealed >= #t.items then
			renderTaksir()
		elseif t then
			-- keep the reveal going; refresh choices of revealed rows
			renderTaksir()
		end
	end
end

-------------------------------------------------------------------------------------------
-- Deposit day and endings
-------------------------------------------------------------------------------------------
function Screens.setor(data: any)
	Screens.closeAll()
	local g, cardFrame = UI.panel("RSSetor", 30, 1.6)
	register("Setor", g)
	UI.pad(cardFrame, 0.04)
	heading(cardFrame, "HARI SETOR · Kontrak " .. data.contract .. " (" .. data.name .. ")", { Size = UDim2.fromScale(1, 0.14), TextXAlignment = Enum.TextXAlignment.Center })
	UI.text(cardFrame, string.format("Kas kru: %s\nTarget: %s", Util.money(data.before), Util.money(data.target)), { Size = UDim2.fromScale(1, 0.3), Position = UDim2.fromScale(0, 0.18), MaxText = 30 })
	local stamp = UI.text(cardFrame, if data.ok then "LUNAS" else "GAGAL SETOR", {
		Size = UDim2.fromScale(0.8, 0.3), Position = UDim2.fromScale(0.5, 0.62), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -8, Font = UI.TITLE_FONT,
		TextColor3 = if data.ok then Color3.fromRGB(140, 220, 130) else Color3.fromRGB(230, 90, 80), MaxText = 80,
	})
	UI.stroke(stamp, if data.ok then Color3.fromRGB(140, 220, 130) else Color3.fromRGB(230, 90, 80), 3, 0)
	UI.text(cardFrame, if data.ok then "Sisa kas dibawa ke kontrak berikutnya: " .. Util.money(data.after) else "Juragan Sentosa tidak suka menunggu...", { Size = UDim2.fromScale(1, 0.12), Position = UDim2.fromScale(0, 0.86), TextColor3 = C.dim, MaxText = 20 })
	Audio.play2D(if data.ok then "coins" else "stinger")
	task.delay(6.5, function()
		Screens.close("Setor")
	end)
end

function Screens.ending(data: any)
	Screens.closeAll()
	local g, cardFrame = UI.panel("RSEnding", 40, 1.7)
	register("Ending", g)
	g.Dim.BackgroundTransparency = 0
	UI.pad(cardFrame, 0.04)
	heading(cardFrame, "ENDING " .. data.id .. " · " .. data.title, { Size = UDim2.fromScale(1, 0.15), TextXAlignment = Enum.TextXAlignment.Center, MaxText = 44 })
	UI.text(cardFrame, data.text, { Size = UDim2.fromScale(1, 0.35), Position = UDim2.fromScale(0, 0.18), MaxText = 26, Font = UI.TITLE_FONT })
	UI.text(cardFrame, string.format("Kontrak tercapai: %d · Kas akhir: %s · Barang disimpan: %d", data.contract, Util.money(data.kas), data.simpan), { Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, 0.55), TextColor3 = C.dim, MaxText = 18 })
	UI.button(cardFrame, "KAMPANYE BARU", function()
		intent:FireServer("Restart", "new", 0)
		Screens.close("Ending")
	end, { Size = UDim2.fromScale(0.3, 0.12), Position = UDim2.fromScale(0.02, 0.8) })
	if data.id ~= "C" then
		UI.button(cardFrame, "TINGKAT MANDOR " .. data.mandorNext, function()
			intent:FireServer("Restart", "new", data.mandorNext)
			Screens.close("Ending")
		end, { Size = UDim2.fromScale(0.3, 0.12), Position = UDim2.fromScale(0.35, 0.8) })
	end
	if data.canEndless then
		UI.button(cardFrame, "MODE TANPA AKHIR", function()
			intent:FireServer("Restart", "endless")
			Screens.close("Ending")
		end, { Size = UDim2.fromScale(0.3, 0.12), Position = UDim2.fromScale(0.68, 0.8), BackgroundColor3 = Color3.fromRGB(80, 30, 30) })
	end
end

-------------------------------------------------------------------------------------------
-- Lobby: the four party trucks in the warehouse yard (public servers)
-------------------------------------------------------------------------------------------
local lobbyGui: ScreenGui? = nil

function Screens.lobby(data: any)
	if lobbyGui then
		lobbyGui:Destroy()
		lobbyGui = nil
	end
	if State.mode ~= "Lobby" then
		return
	end
	local g = UI.gui("RSLobby", 8)
	lobbyGui = g
	local panel = UI.frame(g, { Size = UDim2.fromScale(0.27, 0.5), Position = UDim2.fromScale(0.015, 0.25), BackgroundTransparency = 0.15 })
	UI.corner(panel, 0.04)
	UI.stroke(panel, C.amber, 1.5, 0.4)
	UI.pad(panel, 0.04)
	heading(panel, "BALAI LELANG SENTOSA", { Size = UDim2.fromScale(1, 0.1), MaxText = 22 })
	UI.text(panel, "Masuk ke kotak kuning di depan salah satu pick-up untuk membentuk kru (1–4 orang).", { Size = UDim2.fromScale(1, 0.12), Position = UDim2.fromScale(0, 0.1), TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 14 })
	local y = 0.24
	for i = 1, 4 do
		local b = data.bays[i]
		local line
		if b then
			line = string.format("<b>KRU %d</b> · host %s · %d/%d · %s%s", i, b.host, #b.members, b.size, b.access,
				if b.left then string.format(" · %d dtk", math.ceil(b.left)) else "")
		else
			line = string.format("<b>KRU %d</b> · kosong", i)
		end
		UI.text(panel, (if data.mine == i then "▶ " else "") .. line, { Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, y), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 15 })
		y += 0.085
	end
	local mine = data.mine and data.bays[data.mine]
	if mine and mine.hostIsMe then
		-- the host frees the mouse to use the buttons
		local modal = Instance.new("TextButton")
		modal.Modal = true
		modal.BackgroundTransparency = 1
		modal.Text = ""
		modal.Size = UDim2.fromScale(0, 0)
		modal.Parent = g
		UI.text(panel, "Jumlah kru: " .. mine.size, { Size = UDim2.fromScale(0.5, 0.08), Position = UDim2.fromScale(0, 0.6), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16 })
		UI.button(panel, "−", function()
			intent:FireServer("Lobby", "Size", mine.size - 1)
		end, { Size = UDim2.fromScale(0.15, 0.08), Position = UDim2.fromScale(0.55, 0.6) })
		UI.button(panel, "+", function()
			intent:FireServer("Lobby", "Size", mine.size + 1)
		end, { Size = UDim2.fromScale(0.15, 0.08), Position = UDim2.fromScale(0.75, 0.6) })
		UI.button(panel, "Akses: " .. mine.access, function()
			intent:FireServer("Lobby", "Access", if mine.access == "publik" then "teman" else "publik")
		end, { Size = UDim2.fromScale(1, 0.09), Position = UDim2.fromScale(0, 0.71) })
		UI.button(panel, "BERANGKAT SEKARANG", function()
			intent:FireServer("Lobby", "Go")
		end, { Size = UDim2.fromScale(1, 0.11), Position = UDim2.fromScale(0, 0.84), BackgroundColor3 = Color3.fromRGB(90, 60, 30) })
	end
end

local _ = Ghosts
return Screens
