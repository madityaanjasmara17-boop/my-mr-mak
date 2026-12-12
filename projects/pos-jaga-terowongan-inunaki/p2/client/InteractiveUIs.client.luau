--!strict
--[[
	InteractiveUIs.client.luau
	Target: StarterPlayer.StarterPlayerScripts.InunakiClient.InteractiveUIs
	Place 2: Pos Jaga: Terowongan Inunaki — Kompleks Terowongan Lama Inunaki

	Server-synced interactive panels with 1988 Japanese industrial guard-post craft:
	1. Numeric Keypad UI (Safe_PumpRoom 0417, Safe_Archive1988 1988, Trunk_OldSedan 7392)
	2. Rail Signal Lever Panel (Levers_RailSignal ATAS-BAWAH-ATAS)
	3. Vault Breaker Panel (Breakers_VaultR15 sequence 2 -> 1 -> 3)
	4. Weathered Archive Lore / Field Notes Reader (parchment + typewriter + redaction + RAHASIA stamp)
	5. Ending Result Overlay (Normal, True, Bad, Secret — epilogue, rewards, Return-to-Lobby, Play Again)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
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

-- Remotes (WaitForChild prevents startup races)
local sharedFolder = ReplicatedStorage:WaitForChild("InunakiShared", 12)
local remotesFolder = if sharedFolder then sharedFolder:WaitForChild("Remotes", 12) else nil

local puzzleRemote = if remotesFolder then remotesFolder:WaitForChild("PuzzleAction", 10) :: RemoteEvent? else nil
local endingRemote = if remotesFolder then remotesFolder:WaitForChild("EndingEvent", 10) :: RemoteEvent? else nil
local stateSyncRemote = if remotesFolder then remotesFolder:WaitForChild("StateSync", 10) :: RemoteEvent? else nil

-- Palette
local PALETTE = {
	SteelBg = Color3.fromRGB(20, 22, 25),
	SteelElevated = Color3.fromRGB(30, 33, 38),
	SteelRecessed = Color3.fromRGB(12, 13, 16),
	SteelBorder = Color3.fromRGB(72, 68, 60),
	Amber = Color3.fromRGB(234, 174, 72),
	AmberBright = Color3.fromRGB(252, 208, 112),
	AmberMuted = Color3.fromRGB(142, 104, 46),
	Phosphor = Color3.fromRGB(76, 232, 118),
	PhosphorBg = Color3.fromRGB(12, 28, 17),
	Crimson = Color3.fromRGB(198, 62, 58),
	CrimsonDark = Color3.fromRGB(78, 24, 24),
	OliveKey = Color3.fromRGB(64, 96, 56),
	KeyIvory = Color3.fromRGB(218, 212, 198),
	KeyInk = Color3.fromRGB(26, 24, 22),
	Parchment = Color3.fromRGB(228, 212, 178),
	ParchmentEdge = Color3.fromRGB(184, 164, 126),
	Ink = Color3.fromRGB(30, 26, 22),
	Ivory = Color3.fromRGB(242, 236, 222),
	Ash = Color3.fromRGB(182, 176, 164),
	Muted = Color3.fromRGB(134, 129, 120),
}

local function corner(p: Instance, px: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = p
end

local function stroke(p: Instance, color: Color3, thickness: number, transparency: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
	return s
end

local function addRivets(parent: Frame, insetPx: number?)
	local inset = insetPx or 8
	local pts = {
		{ Vector2.new(0, 0), UDim2.new(0, inset, 0, inset) },
		{ Vector2.new(1, 0), UDim2.new(1, -inset, 0, inset) },
		{ Vector2.new(0, 1), UDim2.new(0, inset, 1, -inset) },
		{ Vector2.new(1, 1), UDim2.new(1, -inset, 1, -inset) },
	}
	for i, spec in ipairs(pts) do
		local r = Instance.new("Frame")
		r.Name = "Rivet" .. tostring(i)
		r.AnchorPoint = spec[1]
		r.Position = spec[2]
		r.Size = UDim2.fromOffset(5, 5)
		r.BackgroundColor3 = Color3.fromRGB(98, 92, 82)
		r.BorderSizePixel = 0
		r.ZIndex = parent.ZIndex + 2
		r.Parent = parent
		corner(r, 3)
	end
end

-- Main Interactive ScreenGui (Shipping-Clean; Studio Admin uses its own StudioOnly ScreenGui!)
local interactiveGui = Instance.new("ScreenGui")
interactiveGui.Name = "InunakiInteractiveUI"
interactiveGui.IgnoreGuiInset = true
interactiveGui.ResetOnSpawn = false
interactiveGui.DisplayOrder = 40
interactiveGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
interactiveGui.Parent = playerGui

local modalBackdrop = Instance.new("Frame")
modalBackdrop.Name = "ModalBackdrop"
modalBackdrop.Size = UDim2.fromScale(1, 1)
modalBackdrop.BackgroundColor3 = Color3.fromRGB(6, 7, 10)
modalBackdrop.BackgroundTransparency = 0.35
modalBackdrop.Visible = false
modalBackdrop.ZIndex = 40
modalBackdrop.Parent = interactiveGui

local activeModalName: string? = nil

-- Forward declarations of panel frames
local keypadPanel: Frame
local leverPanel: Frame
local breakerPanel: Frame
local lorePanel: Frame
local choicePanel: Frame
local endingOverlay: Frame

local function closeAllModals(keepEnding: boolean?)
	keypadPanel.Visible = false
	leverPanel.Visible = false
	breakerPanel.Visible = false
	lorePanel.Visible = false
	choicePanel.Visible = false
	if not keepEnding then
		endingOverlay.Visible = false
	end
	modalBackdrop.Visible = endingOverlay.Visible
	activeModalName = if endingOverlay.Visible then "Ending" else nil
	localPlayer:SetAttribute("Inunaki_ActiveModal", activeModalName or "")
end

-- =========================================================================
-- 1. NUMERIC KEYPAD UI (Safe_PumpRoom 0417, Safe_Archive1988 1988, Trunk_OldSedan 7392)
-- =========================================================================
local KEYPAD_META: { [string]: { title: string, hint: string, digits: number } } = {
	Safe_PumpRoom = {
		title = "BRANKAS RUANG POMPA (R08)",
		hint = "Petunjuk: Tanggal insiden tercatat di Buku Harian Mess Petugas R03.",
		digits = 4,
	},
	Safe_Archive1988 = {
		title = "BRANKAS ARSIP UTAMA (R11)",
		hint = "Petunjuk: Tahun tragedi proyek tertera di Foto Pekerja & Cetak Biru R11.",
		digits = 4,
	},
	Trunk_OldSedan = {
		title = "KUNCI BAGASI SEDAN TUA (R12)",
		hint = "Petunjuk: Nomor gerbong dilingkari tinta merah di Buku Jadwal Rel R10.",
		digits = 4,
	},
}

local currentKeypadTarget = "Safe_PumpRoom"
local currentKeypadDigits = 4
local keypadBuffer = ""
local keypadLocked = false
local KEYPAD_BASE_POS = UDim2.fromScale(0.5, 0.5)

keypadPanel = Instance.new("Frame")
keypadPanel.Name = "KeypadPanel"
keypadPanel.AnchorPoint = Vector2.new(0.5, 0.5)
keypadPanel.Position = UDim2.fromScale(0.5, 0.5)
keypadPanel.Size = UDim2.fromOffset(316, 434)
keypadPanel.BackgroundColor3 = PALETTE.SteelBg
keypadPanel.BorderSizePixel = 0
keypadPanel.Visible = false
keypadPanel.ZIndex = 42
keypadPanel.Parent = interactiveGui
corner(keypadPanel, 8)
stroke(keypadPanel, PALETTE.Amber, 2, 0.12)
addRivets(keypadPanel, 9)

local kpTitle = Instance.new("TextLabel")
kpTitle.BackgroundTransparency = 1
kpTitle.Position = UDim2.new(0, 20, 0, 14)
kpTitle.Size = UDim2.new(1, -66, 0, 24)
kpTitle.Font = Enum.Font.Oswald
kpTitle.Text = "PANEL KEYPAD BRANKAS"
kpTitle.TextColor3 = PALETTE.AmberBright
kpTitle.TextSize = 19
kpTitle.TextXAlignment = Enum.TextXAlignment.Left
kpTitle.ZIndex = 44
kpTitle.Parent = keypadPanel

local kpClose = Instance.new("TextButton")
kpClose.AnchorPoint = Vector2.new(1, 0)
kpClose.Position = UDim2.new(1, -16, 0, 14)
kpClose.Size = UDim2.fromOffset(32, 24)
kpClose.BackgroundColor3 = PALETTE.SteelElevated
kpClose.Font = Enum.Font.RobotoMono
kpClose.Text = "X"
kpClose.TextColor3 = PALETTE.Ivory
kpClose.TextSize = 13
kpClose.ZIndex = 45
kpClose.Parent = keypadPanel
corner(kpClose, 4)
stroke(kpClose, PALETTE.SteelBorder, 1, 0.15)
kpClose.MouseButton1Click:Connect(function()
	closeAllModals(true)
end)

-- Recessed CRT Green-Phosphor LCD + Red/Green Status LEDs
local lcdWell = Instance.new("Frame")
lcdWell.Position = UDim2.new(0, 22, 0, 48)
lcdWell.Size = UDim2.new(1, -44, 0, 56)
lcdWell.BackgroundColor3 = PALETTE.PhosphorBg
lcdWell.BorderSizePixel = 0
lcdWell.ZIndex = 44
lcdWell.Parent = keypadPanel
corner(lcdWell, 5)
stroke(lcdWell, Color3.fromRGB(36, 68, 42), 2, 0.1)

local lcdText = Instance.new("TextLabel")
lcdText.BackgroundTransparency = 1
lcdText.Position = UDim2.new(0, 10, 0, 0)
lcdText.Size = UDim2.new(1, -56, 1, 0)
lcdText.Font = Enum.Font.RobotoMono
lcdText.Text = "- - - -"
lcdText.TextColor3 = PALETTE.Phosphor
lcdText.TextSize = 30
lcdText.TextXAlignment = Enum.TextXAlignment.Center
lcdText.ZIndex = 45
lcdText.Parent = lcdWell

local ledRed = Instance.new("Frame")
ledRed.AnchorPoint = Vector2.new(1, 0)
ledRed.Position = UDim2.new(1, -14, 0, 12)
ledRed.Size = UDim2.fromOffset(12, 12)
ledRed.BackgroundColor3 = Color3.fromRGB(78, 24, 24)
ledRed.BorderSizePixel = 0
ledRed.ZIndex = 45
ledRed.Parent = lcdWell
corner(ledRed, 6)

local ledGreen = Instance.new("Frame")
ledGreen.AnchorPoint = Vector2.new(1, 1)
ledGreen.Position = UDim2.new(1, -14, 1, -12)
ledGreen.Size = UDim2.fromOffset(12, 12)
ledGreen.BackgroundColor3 = Color3.fromRGB(22, 54, 28)
ledGreen.BorderSizePixel = 0
ledGreen.ZIndex = 45
ledGreen.Parent = lcdWell
corner(ledGreen, 6)

local kpStatusLbl = Instance.new("TextLabel")
kpStatusLbl.BackgroundTransparency = 1
kpStatusLbl.Position = UDim2.new(0, 18, 0, 108)
kpStatusLbl.Size = UDim2.new(1, -36, 0, 22)
kpStatusLbl.Font = Enum.Font.RobotoMono
kpStatusLbl.Text = "MASUKKAN KODE 4 DIGIT"
kpStatusLbl.TextColor3 = PALETTE.Ash
kpStatusLbl.TextSize = 11
kpStatusLbl.TextScaled = true
kpStatusLbl.TextWrapped = true
kpStatusLbl.TextXAlignment = Enum.TextXAlignment.Center
kpStatusLbl.ZIndex = 44
kpStatusLbl.Parent = keypadPanel

local kpStatusLimit = Instance.new("UITextSizeConstraint")
kpStatusLimit.MinTextSize = 9
kpStatusLimit.MaxTextSize = 12
kpStatusLimit.Parent = kpStatusLbl

-- 3x4 Tactile Weathered Ivory Key Grid
local keyGrid = Instance.new("Frame")
keyGrid.BackgroundTransparency = 1
keyGrid.Position = UDim2.new(0, 28, 0, 134)
keyGrid.Size = UDim2.new(1, -56, 0, 232)
keyGrid.ZIndex = 44
keyGrid.Parent = keypadPanel

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.fromOffset(80, 50)
gridLayout.CellPadding = UDim2.fromOffset(10, 10)
gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = keyGrid

local kpHintFooter = Instance.new("TextLabel")
kpHintFooter.BackgroundTransparency = 1
kpHintFooter.Position = UDim2.new(0, 20, 1, -56)
kpHintFooter.Size = UDim2.new(1, -40, 0, 44)
kpHintFooter.Font = Enum.Font.GothamMedium
kpHintFooter.Text = ""
kpHintFooter.TextColor3 = PALETTE.Muted
kpHintFooter.TextSize = 11
kpHintFooter.TextWrapped = true
kpHintFooter.TextXAlignment = Enum.TextXAlignment.Center
kpHintFooter.ZIndex = 44
kpHintFooter.Parent = keypadPanel

local function refreshKeypadDisplay()
	local chars: { string } = {}
	for i = 1, currentKeypadDigits do
		local ch = string.sub(keypadBuffer, i, i)
		table.insert(chars, if ch ~= "" then ch else "-")
	end
	lcdText.Text = table.concat(chars, " ")
end

local function submitKeypadCode()
	if #keypadBuffer < currentKeypadDigits then
		kpStatusLbl.Text = "LENGKAPI 4 DIGIT TERLEBIH DAHULU"
		kpStatusLbl.TextColor3 = PALETTE.Amber
		return
	end
	kpStatusLbl.Text = "MEMVERIFIKASI KODE..."
	kpStatusLbl.TextColor3 = PALETTE.AmberBright
	if puzzleRemote then
		puzzleRemote:FireServer({
			action = "SubmitKeypad",
			puzzleType = "Keypad",
			interactId = currentKeypadTarget,
			targetId = currentKeypadTarget,
			code = keypadBuffer,
		})
	end
end

local function pushKeypadKey(key: string)
	if keypadLocked then
		return
	end
	clientBus:Fire("PlaySFX", { key = "sfx_ui_click", volumeScale = 0.75 })
	if key == "C" then
		keypadBuffer = ""
		kpStatusLbl.Text = "KODE DIHAPUS"
		kpStatusLbl.TextColor3 = PALETTE.Ash
		ledRed.BackgroundColor3 = Color3.fromRGB(78, 24, 24)
		ledGreen.BackgroundColor3 = Color3.fromRGB(22, 54, 28)
		refreshKeypadDisplay()
	elseif key == "E" then
		submitKeypadCode()
	else
		if #keypadBuffer < currentKeypadDigits then
			keypadBuffer = keypadBuffer .. key
			refreshKeypadDisplay()
		end
	end
end

local KEY_ORDER = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "E" }
for idx, sym in ipairs(KEY_ORDER) do
	local btn = Instance.new("TextButton")
	btn.Name = "Key_" .. sym
	btn.LayoutOrder = idx
	btn.Font = Enum.Font.Oswald
	btn.Text = sym
	btn.TextSize = 24
	btn.BorderSizePixel = 0
	btn.ZIndex = 45
	btn.Parent = keyGrid
	corner(btn, 5)

	if sym == "C" then
		btn.BackgroundColor3 = PALETTE.Crimson
		btn.TextColor3 = PALETTE.Ivory
		stroke(btn, Color3.fromRGB(132, 34, 32), 1.5, 0)
	elseif sym == "E" then
		btn.BackgroundColor3 = PALETTE.OliveKey
		btn.TextColor3 = PALETTE.Ivory
		stroke(btn, Color3.fromRGB(46, 72, 40), 1.5, 0)
	else
		btn.BackgroundColor3 = PALETTE.KeyIvory
		btn.TextColor3 = PALETTE.KeyInk
		stroke(btn, Color3.fromRGB(142, 134, 118), 1.5, 0)
	end

	btn.MouseButton1Click:Connect(function()
		pushKeypadKey(sym)
	end)
end

local function openKeypad(targetId: string, overrideTitle: string?, overrideHint: string?)
	closeAllModals(true)
	currentKeypadTarget = targetId
	local meta = KEYPAD_META[targetId]
	currentKeypadDigits = if meta then meta.digits else 4
	keypadBuffer = ""
	keypadLocked = false
	keypadPanel.Position = KEYPAD_BASE_POS
	kpTitle.Text = overrideTitle or (if meta then meta.title else "PANEL KEYPAD BRANKAS")
	kpHintFooter.Text = overrideHint or (if meta then meta.hint else "Masukkan kombinasi 4 digit sesuai petunjuk arsip.")
	kpStatusLbl.Text = "MASUKKAN KODE 4 DIGIT"
	kpStatusLbl.TextColor3 = PALETTE.Ash
	ledRed.BackgroundColor3 = Color3.fromRGB(78, 24, 24)
	ledGreen.BackgroundColor3 = Color3.fromRGB(22, 54, 28)
	refreshKeypadDisplay()

	modalBackdrop.Visible = true
	keypadPanel.Visible = true
	activeModalName = "Keypad"
	localPlayer:SetAttribute("Inunaki_ActiveModal", "Keypad")
end

-- =========================================================================
-- 2. RAIL SIGNAL LEVER PANEL (Levers_RailSignal — ATAS-BAWAH-ATAS)
-- =========================================================================
local leverStates = { "BAWAH", "BAWAH", "BAWAH" }

leverPanel = Instance.new("Frame")
leverPanel.Name = "RailLeverPanel"
leverPanel.AnchorPoint = Vector2.new(0.5, 0.5)
leverPanel.Position = UDim2.fromScale(0.5, 0.5)
leverPanel.Size = UDim2.fromOffset(424, 348)
leverPanel.BackgroundColor3 = PALETTE.SteelBg
leverPanel.BorderSizePixel = 0
leverPanel.Visible = false
leverPanel.ZIndex = 42
leverPanel.Parent = interactiveGui
corner(leverPanel, 8)
stroke(leverPanel, PALETTE.Amber, 2, 0.12)
addRivets(leverPanel, 9)

local lvTitle = Instance.new("TextLabel")
lvTitle.BackgroundTransparency = 1
lvTitle.Position = UDim2.new(0, 20, 0, 14)
lvTitle.Size = UDim2.new(1, -68, 0, 26)
lvTitle.Font = Enum.Font.Oswald
lvTitle.Text = "PANEL TUAS WESEL REL KERETA (R10)"
lvTitle.TextColor3 = PALETTE.AmberBright
lvTitle.TextSize = 20
lvTitle.TextXAlignment = Enum.TextXAlignment.Left
lvTitle.ZIndex = 44
lvTitle.Parent = leverPanel

local lvClose = Instance.new("TextButton")
lvClose.AnchorPoint = Vector2.new(1, 0)
lvClose.Position = UDim2.new(1, -16, 0, 14)
lvClose.Size = UDim2.fromOffset(32, 24)
lvClose.BackgroundColor3 = PALETTE.SteelElevated
lvClose.Font = Enum.Font.RobotoMono
lvClose.Text = "X"
lvClose.TextColor3 = PALETTE.Ivory
lvClose.TextSize = 13
lvClose.ZIndex = 45
lvClose.Parent = leverPanel
corner(lvClose, 4)
lvClose.MouseButton1Click:Connect(function()
	closeAllModals(true)
end)

local lvStatus = Instance.new("TextLabel")
lvStatus.BackgroundTransparency = 1
lvStatus.Position = UDim2.new(0, 20, 0, 44)
lvStatus.Size = UDim2.new(1, -40, 0, 24)
lvStatus.Font = Enum.Font.RobotoMono
lvStatus.Text = "ATUR 3 TUAS SESUAI BUKU JADWAL REL R10"
lvStatus.TextColor3 = PALETTE.Ash
lvStatus.TextSize = 11
lvStatus.TextScaled = true
lvStatus.TextWrapped = true
lvStatus.ZIndex = 44
lvStatus.Parent = leverPanel

local lvStatusLimit = Instance.new("UITextSizeConstraint")
lvStatusLimit.MinTextSize = 9
lvStatusLimit.MaxTextSize = 12
lvStatusLimit.Parent = lvStatus

local leverSlotsHolder = Instance.new("Frame")
leverSlotsHolder.BackgroundTransparency = 1
leverSlotsHolder.Position = UDim2.new(0, 24, 0, 74)
leverSlotsHolder.Size = UDim2.new(1, -48, 0, 182)
leverSlotsHolder.ZIndex = 44
leverSlotsHolder.Parent = leverPanel

local lvLayout = Instance.new("UIListLayout")
lvLayout.FillDirection = Enum.FillDirection.Horizontal
lvLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
lvLayout.Padding = UDim.new(0, 18)
lvLayout.Parent = leverSlotsHolder

type LeverWidget = { handle: Frame, stateLbl: TextLabel, lamp: Frame }
local leverWidgets: { LeverWidget } = {}

local function updateLeverVisual(i: number)
	local w = leverWidgets[i]
	local isUp = leverStates[i] == "ATAS"
	w.stateLbl.Text = if isUp then "ATAS ▲" else "BAWAH ▼"
	w.stateLbl.TextColor3 = if isUp then PALETTE.Phosphor else PALETTE.Amber
	w.lamp.BackgroundColor3 = if isUp then PALETTE.Phosphor else PALETTE.AmberMuted
	TweenService:Create(
		w.handle,
		TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Position = if isUp then UDim2.new(0.5, 0, 0, 12) else UDim2.new(0.5, 0, 1, -42) }
	):Play()
end

for i = 1, 3 do
	local col = Instance.new("TextButton")
	col.Name = "LeverCol_" .. tostring(i)
	col.Size = UDim2.fromOffset(112, 178)
	col.BackgroundColor3 = PALETTE.SteelElevated
	col.AutoButtonColor = false
	col.Text = ""
	col.LayoutOrder = i
	col.ZIndex = 45
	col.Parent = leverSlotsHolder
	corner(col, 6)
	stroke(col, PALETTE.SteelBorder, 1.4, 0.1)

	local header = Instance.new("TextLabel")
	header.BackgroundTransparency = 1
	header.Position = UDim2.new(0, 0, 0, 8)
	header.Size = UDim2.new(1, 0, 0, 18)
	header.Font = Enum.Font.Oswald
	header.Text = "TUAS " .. tostring(i)
	header.TextColor3 = PALETTE.Ivory
	header.TextSize = 16
	header.ZIndex = 46
	header.Parent = col

	local lamp = Instance.new("Frame")
	lamp.AnchorPoint = Vector2.new(0.5, 0)
	lamp.Position = UDim2.new(0.5, 0, 0, 30)
	lamp.Size = UDim2.fromOffset(12, 12)
	lamp.BackgroundColor3 = PALETTE.AmberMuted
	lamp.ZIndex = 46
	lamp.Parent = col
	corner(lamp, 6)

	local slotTrack = Instance.new("Frame")
	slotTrack.AnchorPoint = Vector2.new(0.5, 0)
	slotTrack.Position = UDim2.new(0.5, 0, 0, 50)
	slotTrack.Size = UDim2.fromOffset(22, 92)
	slotTrack.BackgroundColor3 = PALETTE.SteelRecessed
	slotTrack.ZIndex = 46
	slotTrack.Parent = col
	corner(slotTrack, 10)
	stroke(slotTrack, Color3.fromRGB(54, 56, 62), 1.5, 0)

	local handle = Instance.new("Frame")
	handle.AnchorPoint = Vector2.new(0.5, 0)
	handle.Position = UDim2.new(0.5, 0, 1, -42)
	handle.Size = UDim2.fromOffset(58, 30)
	handle.BackgroundColor3 = PALETTE.Amber
	handle.ZIndex = 47
	handle.Parent = slotTrack
	corner(handle, 5)
	stroke(handle, Color3.fromRGB(98, 66, 22), 1.5, 0)

	local stateLbl = Instance.new("TextLabel")
	stateLbl.BackgroundTransparency = 1
	stateLbl.Position = UDim2.new(0, 0, 1, -28)
	stateLbl.Size = UDim2.new(1, 0, 0, 20)
	stateLbl.Font = Enum.Font.RobotoMono
	stateLbl.Text = "BAWAH ▼"
	stateLbl.TextColor3 = PALETTE.Amber
	stateLbl.TextSize = 12
	stateLbl.ZIndex = 46
	stateLbl.Parent = col

	leverWidgets[i] = { handle = handle, stateLbl = stateLbl, lamp = lamp }

	col.MouseButton1Click:Connect(function()
		leverStates[i] = if leverStates[i] == "ATAS" then "BAWAH" else "ATAS"
		updateLeverVisual(i)
		clientBus:Fire("PlaySFX", { key = "sfx_ui_click", volumeScale = 0.85 })
	end)
end

local lvConfirm = Instance.new("TextButton")
lvConfirm.AnchorPoint = Vector2.new(0.5, 1)
lvConfirm.Position = UDim2.new(0.5, 0, 1, -20)
lvConfirm.Size = UDim2.new(1, -48, 0, 42)
lvConfirm.BackgroundColor3 = PALETTE.OliveKey
lvConfirm.Font = Enum.Font.Oswald
lvConfirm.Text = "TERAPKAN POSISI TUAS WESEL"
lvConfirm.TextColor3 = PALETTE.Ivory
lvConfirm.TextSize = 18
lvConfirm.ZIndex = 45
lvConfirm.Parent = leverPanel
corner(lvConfirm, 6)
stroke(lvConfirm, PALETTE.Phosphor, 1.4, 0.35)

lvConfirm.MouseButton1Click:Connect(function()
	local pattern = table.concat(leverStates, "-")
	lvStatus.Text = "MENGIRIM KONFIGURASI: " .. pattern
	lvStatus.TextColor3 = PALETTE.AmberBright
	if puzzleRemote then
		puzzleRemote:FireServer({
			action = "SubmitLevers",
			puzzleType = "Levers",
			interactId = "Levers_RailSignal",
			targetId = "Levers_RailSignal",
			sequence = { leverStates[1], leverStates[2], leverStates[3] },
			states = { leverStates[1], leverStates[2], leverStates[3] },
			pattern = pattern,
		})
	end
end)

local function openLevers(initialStates: { string }?)
	closeAllModals(true)
	if type(initialStates) == "table" and #initialStates >= 3 then
		for i = 1, 3 do
			leverStates[i] = if string.upper(tostring(initialStates[i])) == "ATAS" then "ATAS" else "BAWAH"
		end
	end
	for i = 1, 3 do
		updateLeverVisual(i)
	end
	lvStatus.Text = "ATUR 3 TUAS SESUAI BUKU JADWAL REL R10"
	lvStatus.TextColor3 = PALETTE.Ash
	modalBackdrop.Visible = true
	leverPanel.Visible = true
	activeModalName = "Levers"
	localPlayer:SetAttribute("Inunaki_ActiveModal", "Levers")
end

-- =========================================================================
-- 3. VAULT BREAKER PANEL (Breakers_VaultR15 — Sequence 2 -> 1 -> 3)
-- =========================================================================
local breakerSequence: { number } = {}

breakerPanel = Instance.new("Frame")
breakerPanel.Name = "VaultBreakerPanel"
breakerPanel.AnchorPoint = Vector2.new(0.5, 0.5)
breakerPanel.Position = UDim2.fromScale(0.5, 0.5)
breakerPanel.Size = UDim2.fromOffset(434, 360)
breakerPanel.BackgroundColor3 = PALETTE.SteelBg
breakerPanel.BorderSizePixel = 0
breakerPanel.Visible = false
breakerPanel.ZIndex = 42
breakerPanel.Parent = interactiveGui
corner(breakerPanel, 8)
stroke(breakerPanel, PALETTE.Amber, 2, 0.12)
addRivets(breakerPanel, 9)

local bkTitle = Instance.new("TextLabel")
bkTitle.BackgroundTransparency = 1
bkTitle.Position = UDim2.new(0, 20, 0, 14)
bkTitle.Size = UDim2.new(1, -68, 0, 26)
bkTitle.Font = Enum.Font.Oswald
bkTitle.Text = "PANEL SAKELAR GARDU LISTRIK (R15)"
bkTitle.TextColor3 = PALETTE.AmberBright
bkTitle.TextSize = 20
bkTitle.TextXAlignment = Enum.TextXAlignment.Left
bkTitle.ZIndex = 44
bkTitle.Parent = breakerPanel

local bkClose = Instance.new("TextButton")
bkClose.AnchorPoint = Vector2.new(1, 0)
bkClose.Position = UDim2.new(1, -16, 0, 14)
bkClose.Size = UDim2.fromOffset(32, 24)
bkClose.BackgroundColor3 = PALETTE.SteelElevated
bkClose.Font = Enum.Font.RobotoMono
bkClose.Text = "X"
bkClose.TextColor3 = PALETTE.Ivory
bkClose.TextSize = 13
bkClose.ZIndex = 45
bkClose.Parent = breakerPanel
corner(bkClose, 4)
bkClose.MouseButton1Click:Connect(function()
	closeAllModals(true)
end)

local bkReadout = Instance.new("TextLabel")
bkReadout.Position = UDim2.new(0, 22, 0, 48)
bkReadout.Size = UDim2.new(1, -44, 0, 38)
bkReadout.BackgroundColor3 = PALETTE.PhosphorBg
bkReadout.Font = Enum.Font.RobotoMono
bkReadout.Text = "URUTAN AKTIVASI: _  ->  _  ->  _"
bkReadout.TextColor3 = PALETTE.Phosphor
bkReadout.TextSize = 14
bkReadout.TextScaled = true
bkReadout.TextWrapped = true
bkReadout.ZIndex = 44
bkReadout.Parent = breakerPanel
corner(bkReadout, 5)
stroke(bkReadout, Color3.fromRGB(36, 72, 42), 1.4, 0.1)

local bkReadoutLimit = Instance.new("UITextSizeConstraint")
bkReadoutLimit.MinTextSize = 10
bkReadoutLimit.MaxTextSize = 14
bkReadoutLimit.Parent = bkReadout

local bkHolder = Instance.new("Frame")
bkHolder.BackgroundTransparency = 1
bkHolder.Position = UDim2.new(0, 24, 0, 96)
bkHolder.Size = UDim2.new(1, -48, 0, 174)
bkHolder.ZIndex = 44
bkHolder.Parent = breakerPanel

local bkLayout = Instance.new("UIListLayout")
bkLayout.FillDirection = Enum.FillDirection.Horizontal
bkLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
bkLayout.Padding = UDim.new(0, 16)
bkLayout.Parent = bkHolder

local breakerButtons: { { btn: TextButton, lamp: Frame, status: TextLabel } } = {}

local function refreshBreakerUI()
	local s1 = if breakerSequence[1] then tostring(breakerSequence[1]) else "_"
	local s2 = if breakerSequence[2] then tostring(breakerSequence[2]) else "_"
	local s3 = if breakerSequence[3] then tostring(breakerSequence[3]) else "_"
	bkReadout.Text = string.format("URUTAN AKTIVASI: %s  ->  %s  ->  %s", s1, s2, s3)

	for i = 1, 3 do
		local active = table.find(breakerSequence, i) ~= nil
		local b = breakerButtons[i]
		b.lamp.BackgroundColor3 = if active then PALETTE.Phosphor else PALETTE.CrimsonDark
		b.status.Text = if active then "ON • AKTIF" else "OFF • MATI"
		b.status.TextColor3 = if active then PALETTE.Phosphor else PALETTE.Muted
		b.btn.BackgroundColor3 = if active then Color3.fromRGB(28, 44, 32) else PALETTE.SteelElevated
	end
end

for i = 1, 3 do
	local btn = Instance.new("TextButton")
	btn.Name = "Breaker_" .. tostring(i)
	btn.Size = UDim2.fromOffset(116, 166)
	btn.BackgroundColor3 = PALETTE.SteelElevated
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.LayoutOrder = i
	btn.ZIndex = 45
	btn.Parent = bkHolder
	corner(btn, 6)
	stroke(btn, PALETTE.AmberMuted, 1.5, 0.2)

	local top = Instance.new("TextLabel")
	top.BackgroundTransparency = 1
	top.Position = UDim2.new(0, 0, 0, 10)
	top.Size = UDim2.new(1, 0, 0, 22)
	top.Font = Enum.Font.Oswald
	top.Text = "DAYA " .. tostring(i)
	top.TextColor3 = PALETTE.AmberBright
	top.TextSize = 20
	top.ZIndex = 46
	top.Parent = btn

	local lamp = Instance.new("Frame")
	lamp.AnchorPoint = Vector2.new(0.5, 0)
	lamp.Position = UDim2.new(0.5, 0, 0, 40)
	lamp.Size = UDim2.fromOffset(18, 18)
	lamp.BackgroundColor3 = PALETTE.CrimsonDark
	lamp.ZIndex = 46
	lamp.Parent = btn
	corner(lamp, 9)

	local block = Instance.new("Frame")
	block.AnchorPoint = Vector2.new(0.5, 0)
	block.Position = UDim2.new(0.5, 0, 0, 70)
	block.Size = UDim2.fromOffset(64, 52)
	block.BackgroundColor3 = Color3.fromRGB(50, 52, 58)
	block.ZIndex = 46
	block.Parent = btn
	corner(block, 5)
	stroke(block, PALETTE.Amber, 1.2, 0.35)

	local numBig = Instance.new("TextLabel")
	numBig.BackgroundTransparency = 1
	numBig.Size = UDim2.fromScale(1, 1)
	numBig.Font = Enum.Font.RobotoMono
	numBig.Text = tostring(i)
	numBig.TextColor3 = PALETTE.Ivory
	numBig.TextSize = 24
	numBig.ZIndex = 47
	numBig.Parent = block

	local status = Instance.new("TextLabel")
	status.BackgroundTransparency = 1
	status.Position = UDim2.new(0, 0, 1, -28)
	status.Size = UDim2.new(1, 0, 0, 18)
	status.Font = Enum.Font.RobotoMono
	status.Text = "OFF • MATI"
	status.TextColor3 = PALETTE.Muted
	status.TextSize = 11
	status.ZIndex = 46
	status.Parent = btn

	breakerButtons[i] = { btn = btn, lamp = lamp, status = status }

	btn.MouseButton1Click:Connect(function()
		if table.find(breakerSequence, i) then
			return
		end
		table.insert(breakerSequence, i)
		clientBus:Fire("PlaySFX", { key = "sfx_ui_click", volumeScale = 0.9 })
		refreshBreakerUI()

		if #breakerSequence == 3 then
			if puzzleRemote then
				puzzleRemote:FireServer({
					action = "SubmitBreakers",
					puzzleType = "Breakers",
					interactId = "Breakers_VaultR15",
					targetId = "Breakers_VaultR15",
					sequence = { breakerSequence[1], breakerSequence[2], breakerSequence[3] },
					pattern = string.format("%d-%d-%d", breakerSequence[1], breakerSequence[2], breakerSequence[3]),
				})
			end
		end
	end)
end

local bkResetBtn = Instance.new("TextButton")
bkResetBtn.Position = UDim2.new(0, 24, 1, -56)
bkResetBtn.Size = UDim2.new(0.45, -8, 0, 38)
bkResetBtn.BackgroundColor3 = PALETTE.CrimsonDark
bkResetBtn.Font = Enum.Font.RobotoMono
bkResetBtn.Text = "RESET PANEL"
bkResetBtn.TextColor3 = PALETTE.Ivory
bkResetBtn.TextSize = 12
bkResetBtn.ZIndex = 45
bkResetBtn.Parent = breakerPanel
corner(bkResetBtn, 5)
stroke(bkResetBtn, PALETTE.Crimson, 1.2, 0.2)

bkResetBtn.MouseButton1Click:Connect(function()
	breakerSequence = {}
	refreshBreakerUI()
end)

local bkHintLbl = Instance.new("TextLabel")
bkHintLbl.BackgroundTransparency = 1
bkHintLbl.AnchorPoint = Vector2.new(1, 1)
bkHintLbl.Position = UDim2.new(1, -24, 1, -18)
bkHintLbl.Size = UDim2.new(0.52, -8, 0, 38)
bkHintLbl.Font = Enum.Font.GothamMedium
bkHintLbl.Text = "Petunjuk urutan kelistrikan tercetak pada Cetak Biru 1988 di Ruang Arsip R11."
bkHintLbl.TextColor3 = PALETTE.Muted
bkHintLbl.TextSize = 10
bkHintLbl.TextWrapped = true
bkHintLbl.TextXAlignment = Enum.TextXAlignment.Right
bkHintLbl.ZIndex = 44
bkHintLbl.Parent = breakerPanel

local function openBreakers()
	closeAllModals(true)
	breakerSequence = {}
	refreshBreakerUI()
	modalBackdrop.Visible = true
	breakerPanel.Visible = true
	activeModalName = "Breakers"
	localPlayer:SetAttribute("Inunaki_ActiveModal", "Breakers")
end

-- =========================================================================
-- 4. WEATHERED ARCHIVE LORE / FIELD NOTES READER MODAL
-- =========================================================================
type LoreEntry = { title: string, date: string, stamp: string, body: string }

local LORE_CATALOG: { [string]: LoreEntry } = {
	Diary_R03 = {
		title = "BUKU HARIAN PETUGAS SHIFT LAMA (R03)",
		date = "17 APRIL 1988 — POS JAGA TEROWONGAN INUNAKI",
		stamp = "ARSIP SHIFT",
		body = "Malam keempat berturut-turut lampu natrium koridor barat padam sendiri. Pompa drainase R08 terus bergetar padahal permukaan air kering.\n\nSaya simpan kunci Ruang Arsip 1988 di dalam brankas baja Ruang Pompa R08 agar mandor baru tidak sembarangan masuk. Kombinasinya mudah diingat: tanggal hari ini ketika insiden pertama dimulai — 0417 (17 April).\n\nJangan pernah menoleh jika mendengar langkah dari lorong servis R09.",
	},
	Blueprint_1988 = {
		title = "CETAK BIRU PROYEK & DIAGRAM GARDU 1988 (R11)",
		date = "OKTOBER 1988 — DEPARTEMEN PEKERJAAN UMUM FUKUOKA",
		stamp = "RAHASIA 1988",
		body = "LAMPIRAN TEKNIS TEROWONGAN LAMA INUNAKI — REVISI TERAKHIR 1988.\n\n1. Penutupan Darurat Dinding Beton R13 dilakukan mendadak setelah ██████ pekerja tidak kembali dari sisi timur.\n2. Brankas Utama Ruang Arsip memakai tahun tragedi proyek (1988).\n3. PROSEDUR KELISTRIKAN GARDU R15: Jangan nyalakan berurutan! Tarik sakelar daya dengan urutan wajib: DAYA 2 -> DAYA 1 -> DAYA 3 agar gerbang segel dan lampu darurat aktif penuh.",
	},
	Schedule_R10 = {
		title = "BUKU JADWAL REL KERETA MATI (R10)",
		date = "CATATAN PENGOPERASIAN WESEL — SEKTOR C",
		stamp = "POS SINYAL R10",
		body = "Konfigurasi standar pembuka pintu baja menuju Sektor D & Gardu R15:\n\n  • TUAS 1 : ATAS (↑)\n  • TUAS 2 : BAWAH (↓)\n  • TUAS 3 : ATAS (↑)\n\n[CATATAN TINTA MERAH DI MARGIN HALAMAN]:\nGerbong evakuasi terakhir yang mogok sebelum terowongan disegel bernomor seri #7392 — pemilik sedan putih di Simpang Tiga R12 memakai kode yang sama (7392) untuk mengunci bagasi berisi Jimat Ofuda #1.",
	},
	Map_ShrineR14 = {
		title = "PETA KUIL SHINTO PINGGIR HUTAN (R14)",
		date = "CATATAN KAKEK GENJI — PENJAGA LAMA",
		stamp = "PETUNJUK KUIL",
		body = "Dari Dinding Beton R13, ikuti celah jalan setapak hutan di sisi utara menuju Kuil Shinto tua (R14).\n\nPrasasti kayu di depan Gerbang Torii mengingatkan tradisi lama:\n\"Bunyikan lonceng suci satu kali untuk menenangkan penghuni bayangan, barulah kotak persembahan dapat dibuka untuk mengambil Jimat Ofuda #2 dan Kunci Bunker Medis R16.\"",
	},
	Cassette_Doctor1988 = {
		title = "TRANSKRIP KASET DOKTER PROYEK 1988 (R16)",
		date = "REKAMAN PITA MAGNETIK #09 — BUNKER ISOLASI R16",
		stamp = "BUKTI MEDIS",
		body = "[DESIS PITA KASET] ...Hari ini pimpinan proyek memerintahkan kami menuang beton basah menutup mulut timur R13 — padahal tim survei desa dan beberapa warga masih terperangkap di balik tembok.\n\nMereka memaksa kami menulis laporan 'longsor alami'. Jika ada petugas di masa depan yang menemukan kaset ini bersama Jimat Ofuda #3, bawalah Dokumen Tragedi asli dari Rumah Kepala Desa R18 ke luar tebing utara...",
	},
	Lore_Doc1988 = {
		title = "DOKUMEN TRAGEDI PROYEK INUNAKI 1988 (R18)",
		date = "BERKAS RESMI TERSEGEL — ALTAR KEPALA DESA R18",
		stamp = "RAHASIA NEGARA",
		body = "DAFTAR LENGKAP KORBAN PENYEGELAN PAKSA TEROWONGAN INUNAKI (1988) DAN TANDA TANGAN PERSETUJUAN KONTRAKTOR.\n\n[BAGIAN NAMA PEJABAT DISENSOR ██████████]\n\nBukti ini membuktikan bahwa kutukan Desa Inunaki lahir dari pengkhianatan proyek 1988. Bawa dokumen ini bersama 3 Jimat Ofuda ke Sumur Batu R19 untuk menyegel Sesepuh Inunaki secara permanen, lalu buka Gerbang Tebing Utara R20 dengan Kunci Tebing.",
	},
	Rules_Genji = {
		title = "3 ATURAN BERTAHAN TEROWONGAN INUNAKI",
		date = "PERINGATAN KAKEK GENJI — POS POM BENSIN R02",
		stamp = "WAJIB DIPATUHI",
		body = "ATURAN 1: Jika mendengar langkah berat atau napas di koridor, segera matikan senter [F], jongkok [C], dan masuk ke loker atau balik penghalang.\n\nATURAN 2: Jangan pernah mengangkat Telepon Darurat SOS R07 jam 02:00 tanpa membawa Kartu Verifikasi SOS dari brankas R11.\n\nATURAN 3: Pada Hari 5, abaikan panggilan radio palsu yang meniru suara Mandor Kenji — itu bukan manusia.",
	},
	Lore_OldMap1988 = {
		title = "PETA LAMA TEROWONGAN INUNAKI (1988)",
		date = "OKTOBER 1988 — TEMUAN TURIS RINA (R02)",
		stamp = "PETA 1988",
		body = "Peta lipat usang yang diberikan Turis Rina. Menandai jalur terowongan servis R09, ruang pompa R08, serta garis merah yang dicoret paksa bertuliskan: 'JANGAN MENEMBUS DINDING BETON R13 — DESA TIDAK TERDAFTAR DI PETA PEMERINTAH.'",
	},
	Lore_Photo1988 = {
		title = "FOTO 14 PEKERJA TEROWONGAN YANG HILANG",
		date = "NOVEMBER 1988 — RUANG ARSIP PROYEK (R11)",
		stamp = "INSIDEN 1988",
		body = "Potret hitam-putih tim bor terowongan di depan mulut beton. Tujuh wajah di barisan belakang dicoret tinta hitam, dengan tulisan di balik foto: 'Mereka tetap di dalam saat dinding R13 dicor hidup-hidup. Tahun segel: 1988.'",
	},
}
-- Canonical GameData.LORE aliases so stamps and fallback bodies always match server loreIds 1:1
LORE_CATALOG.Lore_DiaryR03 = LORE_CATALOG.Diary_R03
LORE_CATALOG.Lore_Blueprint1988 = LORE_CATALOG.Blueprint_1988
LORE_CATALOG.Lore_ShrineMapR14 = LORE_CATALOG.Map_ShrineR14
LORE_CATALOG.Lore_DoctorCassette1988 = LORE_CATALOG.Cassette_Doctor1988

lorePanel = Instance.new("Frame")
lorePanel.Name = "LoreArchiveModal"
lorePanel.AnchorPoint = Vector2.new(0.5, 0.5)
lorePanel.Position = UDim2.fromScale(0.5, 0.5)
lorePanel.Size = UDim2.fromOffset(486, 512)
lorePanel.BackgroundColor3 = PALETTE.SteelBg
lorePanel.BorderSizePixel = 0
lorePanel.Visible = false
lorePanel.ZIndex = 42
lorePanel.Parent = interactiveGui
corner(lorePanel, 8)
stroke(lorePanel, PALETTE.Amber, 2, 0.14)
addRivets(lorePanel, 9)

-- Weathered parchment inner page
local parchment = Instance.new("Frame")
parchment.Name = "ParchmentSheet"
parchment.Position = UDim2.new(0, 18, 0, 18)
parchment.Size = UDim2.new(1, -36, 1, -76)
parchment.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- White base for UIGradient
parchment.BorderSizePixel = 0
parchment.ZIndex = 43
parchment.Parent = lorePanel
corner(parchment, 4)
stroke(parchment, PALETTE.ParchmentEdge, 2, 0)

local parchGrad = Instance.new("UIGradient")
parchGrad.Rotation = 135
parchGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 224, 192)),
	ColorSequenceKeypoint.new(0.65, PALETTE.Parchment),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 184, 144)),
})
parchGrad.Parent = parchment

local loreDateLbl = Instance.new("TextLabel")
loreDateLbl.BackgroundTransparency = 1
loreDateLbl.Position = UDim2.new(0, 20, 0, 14)
loreDateLbl.Size = UDim2.new(1, -40, 0, 16)
loreDateLbl.Font = Enum.Font.RobotoMono
loreDateLbl.Text = "ARSIP 1988"
loreDateLbl.TextColor3 = Color3.fromRGB(96, 78, 54)
loreDateLbl.TextSize = 11
loreDateLbl.TextXAlignment = Enum.TextXAlignment.Left
loreDateLbl.ZIndex = 45
loreDateLbl.Parent = parchment

local loreTitleLbl = Instance.new("TextLabel")
loreTitleLbl.BackgroundTransparency = 1
loreTitleLbl.Position = UDim2.new(0, 20, 0, 32)
loreTitleLbl.Size = UDim2.new(1, -40, 0, 34)
loreTitleLbl.Font = Enum.Font.Oswald
loreTitleLbl.Text = "LAPORAN KEJADIAN — ARSIP LORE"
loreTitleLbl.TextColor3 = PALETTE.Ink
loreTitleLbl.TextSize = 20
loreTitleLbl.TextWrapped = true
loreTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
loreTitleLbl.ZIndex = 45
loreTitleLbl.Parent = parchment

local loreRule = Instance.new("Frame")
loreRule.Position = UDim2.new(0, 20, 0, 70)
loreRule.Size = UDim2.new(1, -40, 0, 2)
loreRule.BackgroundColor3 = Color3.fromRGB(118, 98, 70)
loreRule.BorderSizePixel = 0
loreRule.ZIndex = 45
loreRule.Parent = parchment

local loreScroll = Instance.new("ScrollingFrame")
loreScroll.Position = UDim2.new(0, 20, 0, 82)
loreScroll.Size = UDim2.new(1, -40, 1, -104)
loreScroll.BackgroundTransparency = 1
loreScroll.BorderSizePixel = 0
loreScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
loreScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
loreScroll.ScrollBarThickness = 5
loreScroll.ScrollBarImageColor3 = Color3.fromRGB(112, 92, 64)
loreScroll.ZIndex = 45
loreScroll.Parent = parchment

local loreBodyLbl = Instance.new("TextLabel")
loreBodyLbl.BackgroundTransparency = 1
loreBodyLbl.Size = UDim2.new(1, -8, 0, 0)
loreBodyLbl.AutomaticSize = Enum.AutomaticSize.Y
loreBodyLbl.Font = Enum.Font.SpecialElite
loreBodyLbl.Text = ""
loreBodyLbl.TextColor3 = PALETTE.Ink
loreBodyLbl.TextSize = 15
loreBodyLbl.LineHeight = 1.25
loreBodyLbl.TextWrapped = true
loreBodyLbl.TextXAlignment = Enum.TextXAlignment.Left
loreBodyLbl.TextYAlignment = Enum.TextYAlignment.Top
loreBodyLbl.ZIndex = 46
loreBodyLbl.Parent = loreScroll

-- Rotated Crimson RAHASIA Stamp
local stampBox = Instance.new("Frame")
stampBox.AnchorPoint = Vector2.new(1, 1)
stampBox.Position = UDim2.new(1, -24, 1, -22)
stampBox.Size = UDim2.fromOffset(138, 36)
stampBox.BackgroundTransparency = 1
stampBox.Rotation = -11
stampBox.ZIndex = 47
stampBox.Parent = parchment
corner(stampBox, 3)
stroke(stampBox, Color3.fromRGB(182, 42, 38), 2.2, 0.25)

local stampLbl = Instance.new("TextLabel")
stampLbl.BackgroundTransparency = 1
stampLbl.Size = UDim2.fromScale(1, 1)
stampLbl.Font = Enum.Font.Oswald
stampLbl.Text = "RAHASIA 1988"
stampLbl.TextColor3 = Color3.fromRGB(182, 42, 38)
stampLbl.TextTransparency = 0.22
stampLbl.TextSize = 18
stampLbl.ZIndex = 48
stampLbl.Parent = stampBox

local loreCloseBtn = Instance.new("TextButton")
loreCloseBtn.AnchorPoint = Vector2.new(0.5, 1)
loreCloseBtn.Position = UDim2.new(0.5, 0, 1, -14)
loreCloseBtn.Size = UDim2.fromOffset(210, 36)
loreCloseBtn.BackgroundColor3 = PALETTE.SteelElevated
loreCloseBtn.Font = Enum.Font.RobotoMono
loreCloseBtn.Text = "TUTUP ARSIP [ESC]"
loreCloseBtn.TextColor3 = PALETTE.AmberBright
loreCloseBtn.TextSize = 13
loreCloseBtn.ZIndex = 45
loreCloseBtn.Parent = lorePanel
corner(loreCloseBtn, 5)
stroke(loreCloseBtn, PALETTE.AmberMuted, 1.4, 0.2)
loreCloseBtn.MouseButton1Click:Connect(function()
	closeAllModals(true)
end)

local function openLore(loreId: string, customTitle: string?, customBody: string?, customDate: string?)
	closeAllModals(true)
	local entry = LORE_CATALOG[loreId]
	loreTitleLbl.Text = customTitle or (if entry then entry.title else "DOKUMEN ARSIP INUNAKI")
	loreDateLbl.Text = customDate or (if entry then entry.date else "KOMPLEKS TEROWONGAN LAMA INUNAKI")
	loreBodyLbl.Text = customBody or (if entry then entry.body else "Catatan arsip ditemukan di dalam terowongan.")
	stampLbl.Text = if entry then entry.stamp else "ARSIP 1988"
	loreScroll.CanvasPosition = Vector2.new(0, 0)

	clientBus:Fire("PlaySFX", { key = "sfx_lore_pickup" })
	modalBackdrop.Visible = true
	lorePanel.Visible = true
	activeModalName = "Lore"
	localPlayer:SetAttribute("Inunaki_ActiveModal", "Lore")
end

-- =========================================================================
-- 4B. ENDING BRANCH CHOICE MODAL (SealGate_R13 Normal vs R19 / Truck_EvacR20 Secret vs True)
-- =========================================================================
local currentChoiceInteractId = "SealGate_R13"

choicePanel = Instance.new("Frame")
choicePanel.Name = "EndingChoiceModal"
choicePanel.AnchorPoint = Vector2.new(0.5, 0.5)
choicePanel.Position = UDim2.fromScale(0.5, 0.5)
choicePanel.Size = UDim2.fromOffset(456, 250)
choicePanel.BackgroundColor3 = PALETTE.SteelBg
choicePanel.BorderSizePixel = 0
choicePanel.Visible = false
choicePanel.ZIndex = 44
choicePanel.Parent = interactiveGui
corner(choicePanel, 8)
stroke(choicePanel, PALETTE.AmberBright, 2, 0.08)
addRivets(choicePanel, 8)

local chTitleLbl = Instance.new("TextLabel")
chTitleLbl.BackgroundTransparency = 1
chTitleLbl.Position = UDim2.new(0, 22, 0, 16)
chTitleLbl.Size = UDim2.new(1, -44, 0, 28)
chTitleLbl.Font = Enum.Font.Oswald
chTitleLbl.Text = "KEPUTUSAN JALUR AKHIR"
chTitleLbl.TextColor3 = PALETTE.AmberBright
chTitleLbl.TextSize = 22
chTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
chTitleLbl.ZIndex = 46
chTitleLbl.Parent = choicePanel

local chBodyLbl = Instance.new("TextLabel")
chBodyLbl.BackgroundTransparency = 1
chBodyLbl.Position = UDim2.new(0, 22, 0, 54)
chBodyLbl.Size = UDim2.new(1, -44, 0, 114)
chBodyLbl.Font = Enum.Font.GothamMedium
chBodyLbl.Text = ""
chBodyLbl.TextColor3 = PALETTE.Ivory
chBodyLbl.TextSize = 14
chBodyLbl.LineHeight = 1.28
chBodyLbl.TextWrapped = true
chBodyLbl.TextXAlignment = Enum.TextXAlignment.Left
chBodyLbl.TextYAlignment = Enum.TextYAlignment.Top
chBodyLbl.ZIndex = 46
chBodyLbl.Parent = choicePanel

local chConfirmBtn = Instance.new("TextButton")
chConfirmBtn.Position = UDim2.new(0, 22, 1, -56)
chConfirmBtn.Size = UDim2.new(0.5, -28, 0, 40)
chConfirmBtn.BackgroundColor3 = PALETTE.Amber
chConfirmBtn.Font = Enum.Font.Oswald
chConfirmBtn.Text = "KONFIRMASI"
chConfirmBtn.TextColor3 = PALETTE.SteelRecessed
chConfirmBtn.TextSize = 16
chConfirmBtn.TextWrapped = true
chConfirmBtn.ZIndex = 46
chConfirmBtn.Parent = choicePanel
corner(chConfirmBtn, 6)

local chCancelBtn = Instance.new("TextButton")
chCancelBtn.AnchorPoint = Vector2.new(1, 0)
chCancelBtn.Position = UDim2.new(1, -22, 1, -56)
chCancelBtn.Size = UDim2.new(0.5, -28, 0, 40)
chCancelBtn.BackgroundColor3 = PALETTE.SteelElevated
chCancelBtn.Font = Enum.Font.Oswald
chCancelBtn.Text = "BATAL"
chCancelBtn.TextColor3 = PALETTE.Ivory
chCancelBtn.TextSize = 16
chCancelBtn.TextWrapped = true
chCancelBtn.ZIndex = 46
chCancelBtn.Parent = choicePanel
corner(chCancelBtn, 6)
stroke(chCancelBtn, PALETTE.SteelBorder, 1.4, 0.15)

local function submitChoice(choiceVal: string)
	local targetId = currentChoiceInteractId
	closeAllModals(true)
	clientBus:Fire("PlaySFX", { key = "sfx_ui_click" })
	if puzzleRemote then
		puzzleRemote:FireServer({
			action = "ChooseEndingBranch",
			interactId = targetId,
			choice = choiceVal,
		})
	end
end

chConfirmBtn.MouseButton1Click:Connect(function()
	submitChoice("confirm")
end)
chCancelBtn.MouseButton1Click:Connect(function()
	submitChoice("cancel")
end)

local function openChoiceModal(interactId: string, title: string?, promptText: string?, confirmLabel: string?, cancelLabel: string?)
	closeAllModals(true)
	currentChoiceInteractId = interactId
	chTitleLbl.Text = string.upper(title or "KEPUTUSAN JALUR AKHIR")
	chBodyLbl.Text = promptText or "Konfirmasi tindakan ini?"
	chConfirmBtn.Text = string.upper(confirmLabel or "KONFIRMASI")
	chCancelBtn.Text = string.upper(cancelLabel or "BATAL")
	modalBackdrop.Visible = true
	choicePanel.Visible = true
	activeModalName = "Choice"
	localPlayer:SetAttribute("Inunaki_ActiveModal", "Choice")
end

-- =========================================================================
-- 5. ENDING RESULT OVERLAY (Normal / True / Bad / Secret)
-- =========================================================================
type EndingDef = {
	tag: string,
	title: string,
	epilogue: string,
	yen: number,
	badge: string,
	unlock: string,
	accent: Color3,
	imageKey: string,
}

local ENDINGS: { [string]: EndingDef } = {
	Normal = {
		tag = "ENDING 1 • NORMAL ENDING",
		title = "TEROWONGAN DISEGEL",
		epilogue = "Gerbang segel baja R13 tertutup rapat di belakangmu dan proyek penutupan resmi selesai. Kamu berhasil pulang dengan selamat — namun sebelum mesin truk menyala, dering telepon darurat SOS kembali menggema samar dari balik beton.",
		yen = 300,
		badge = "Penjaga Selamat",
		unlock = "Plakat Normal Zona 5",
		accent = PALETTE.Amber,
		imageKey = "EndingNormalBackdrop",
	},
	True = {
		tag = "ENDING 2 • TRUE ENDING",
		title = "KEBENARAN 1988",
		epilogue = "Keempat batu segel di Sumur R19 menyala emas, mengunci kutukan Sesepuh Inunaki untuk selamanya. Fajar Hari 7 menyinari Tebing Utara R20 saat kamu menyerahkan Dokumen Tragedi 1988 kepada publik.",
		yen = 500,
		badge = "Pembongkar Inunaki",
		unlock = "Skin Lentera Emas & Plakat True Z5",
		accent = PALETTE.AmberBright,
		imageKey = "EndingTrueBackdrop",
	},
	Bad = {
		tag = "ENDING 3 • BAD ENDING",
		title = "WARGA BARU INUNAKI",
		epilogue = "Kabut merah menelan seluruh terowongan sebelum fajar tiba. Gerbang kayu R17 membanting tertutup abadi — dan di papan kayu tua Desa Inunaki, kini terukir satu nama baru milikmu.",
		yen = 100,
		badge = "Hilang di Kabut",
		unlock = "Plakat Bad Zona 5",
		accent = PALETTE.Crimson,
		imageKey = "EndingBadBackdrop",
	},
	Secret = {
		tag = "ENDING 4 • SECRET ENDING",
		title = "TAK ADA YANG TERTINGGAL",
		epilogue = "Seluruh penyintas — kamu, Turis Rina, dan Kakek Genji — melaju menembus cahaya fajar Tebing Utara R20. Kakek Genji menutup pom bensin tuanya untuk terakhir kali; Terowongan Lama Inunaki akhirnya benar-benar damai.",
		yen = 750,
		badge = "Pahlawan Inunaki",
		unlock = "Helm Mandor Khusus & Plakat Secret Z5",
		accent = PALETTE.Phosphor,
		imageKey = "EndingSecretBackdrop",
	},
}

local function resolveAssetImage(key: string): string
	if sharedFolder then
		local mod = sharedFolder:FindFirstChild("AssetIds")
		if mod and mod:IsA("ModuleScript") then
			local ok, tbl = pcall(require, mod)
			if ok and type(tbl) == "table" and type(tbl.Images) == "table" then
				local val = tbl.Images[key]
				if type(val) == "string" and string.match(val, "^rbxassetid://%d+$") and val ~= "rbxassetid://0" then
					return val
				end
			end
		end
	end
	return ""
end

endingOverlay = Instance.new("Frame")
endingOverlay.Name = "EndingResultOverlay"
endingOverlay.AnchorPoint = Vector2.new(0.5, 0.5)
endingOverlay.Position = UDim2.fromScale(0.5, 0.5)
endingOverlay.Size = UDim2.fromOffset(552, 504)
endingOverlay.BackgroundColor3 = PALETTE.SteelBg
endingOverlay.BorderSizePixel = 0
endingOverlay.ClipsDescendants = true
endingOverlay.Visible = false
endingOverlay.ZIndex = 50
endingOverlay.Parent = interactiveGui
corner(endingOverlay, 10)
local endingStroke = stroke(endingOverlay, PALETTE.AmberBright, 2.2, 0.05)
addRivets(endingOverlay, 10)

-- Ending Backdrop Visual Banner (AssetIds.Images.Ending*Backdrop)
local endBannerImg = Instance.new("ImageLabel")
endBannerImg.Name = "EndingBackdropArt"
endBannerImg.Size = UDim2.new(1, 0, 0, 148)
endBannerImg.BackgroundColor3 = PALETTE.SteelRecessed
endBannerImg.BorderSizePixel = 0
endBannerImg.ScaleType = Enum.ScaleType.Crop
endBannerImg.Image = ""
endBannerImg.ImageTransparency = 0.22
endBannerImg.ZIndex = 50
endBannerImg.Parent = endingOverlay

local endHeaderBand = Instance.new("Frame")
endHeaderBand.Size = UDim2.new(1, 0, 0, 152)
endHeaderBand.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- White base for UIGradient
endHeaderBand.BorderSizePixel = 0
endHeaderBand.ZIndex = 51
endHeaderBand.Parent = endingOverlay
local endGrad = Instance.new("UIGradient")
endGrad.Rotation = 90
endGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 15, 13)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(22, 20, 18)),
	ColorSequenceKeypoint.new(1, PALETTE.SteelBg),
})
endGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.45),
	NumberSequenceKeypoint.new(0.65, 0.22),
	NumberSequenceKeypoint.new(1, 0),
})
endGrad.Parent = endHeaderBand

local endTagLbl = Instance.new("TextLabel")
endTagLbl.BackgroundTransparency = 1
endTagLbl.Position = UDim2.new(0, 24, 0, 74)
endTagLbl.Size = UDim2.new(1, -48, 0, 18)
endTagLbl.Font = Enum.Font.RobotoMono
endTagLbl.Text = "ENDING 2 • TRUE ENDING"
endTagLbl.TextColor3 = PALETTE.Amber
endTagLbl.TextSize = 12
endTagLbl.ZIndex = 52
endTagLbl.Parent = endingOverlay

local endTitleLbl = Instance.new("TextLabel")
endTitleLbl.BackgroundTransparency = 1
endTitleLbl.Position = UDim2.new(0, 24, 0, 94)
endTitleLbl.Size = UDim2.new(1, -48, 0, 44)
endTitleLbl.Font = Enum.Font.Oswald
endTitleLbl.Text = "KEBENARAN 1988"
endTitleLbl.TextColor3 = PALETTE.AmberBright
endTitleLbl.TextSize = 36
endTitleLbl.ZIndex = 52
endTitleLbl.Parent = endingOverlay

local endEpilogueLbl = Instance.new("TextLabel")
endEpilogueLbl.BackgroundTransparency = 1
endEpilogueLbl.Position = UDim2.new(0, 28, 0, 154)
endEpilogueLbl.Size = UDim2.new(1, -56, 0, 108)
endEpilogueLbl.Font = Enum.Font.GothamMedium
endEpilogueLbl.Text = ""
endEpilogueLbl.TextColor3 = PALETTE.Ivory
endEpilogueLbl.TextSize = 14
endEpilogueLbl.LineHeight = 1.28
endEpilogueLbl.TextWrapped = true
endEpilogueLbl.TextYAlignment = Enum.TextYAlignment.Top
endEpilogueLbl.ZIndex = 52
endEpilogueLbl.Parent = endingOverlay

-- Rewards & Shift Stats Card
local endRewardsBox = Instance.new("Frame")
endRewardsBox.Position = UDim2.new(0, 28, 0, 272)
endRewardsBox.Size = UDim2.new(1, -56, 0, 134)
endRewardsBox.BackgroundColor3 = PALETTE.SteelRecessed
endRewardsBox.BorderSizePixel = 0
endRewardsBox.ZIndex = 52
endRewardsBox.Parent = endingOverlay
corner(endRewardsBox, 6)
stroke(endRewardsBox, PALETTE.SteelBorder, 1.3, 0.2)

local endStatsLbl = Instance.new("TextLabel")
endStatsLbl.BackgroundTransparency = 1
endStatsLbl.Position = UDim2.new(0, 16, 0, 12)
endStatsLbl.Size = UDim2.new(1, -32, 0, 38)
endStatsLbl.Font = Enum.Font.RobotoMono
endStatsLbl.Text = "HARI SELESAI: 7/7   •   JIMAT OFUDA: 3/3   •   DURASI: 00:00"
endStatsLbl.TextColor3 = PALETTE.Ash
endStatsLbl.TextSize = 12
endStatsLbl.TextWrapped = true
endStatsLbl.ZIndex = 53
endStatsLbl.Parent = endRewardsBox

local endRewardDetailLbl = Instance.new("TextLabel")
endRewardDetailLbl.BackgroundTransparency = 1
endRewardDetailLbl.Position = UDim2.new(0, 16, 0, 56)
endRewardDetailLbl.Size = UDim2.new(1, -32, 0, 68)
endRewardDetailLbl.Font = Enum.Font.GothamBold
endRewardDetailLbl.Text = ""
endRewardDetailLbl.TextColor3 = PALETTE.AmberBright
endRewardDetailLbl.TextSize = 14
endRewardDetailLbl.LineHeight = 1.25
endRewardDetailLbl.TextWrapped = true
endRewardDetailLbl.ZIndex = 53
endRewardDetailLbl.Parent = endRewardsBox

-- Action Buttons: Kembali ke Lobby & Main Lagi
local btnLobby = Instance.new("TextButton")
btnLobby.Position = UDim2.new(0, 28, 1, -66)
btnLobby.Size = UDim2.new(0.5, -36, 0, 44)
btnLobby.BackgroundColor3 = PALETTE.Amber
btnLobby.Font = Enum.Font.Oswald
btnLobby.Text = "KEMBALI KE LOBBY"
btnLobby.TextColor3 = PALETTE.SteelRecessed
btnLobby.TextSize = 19
btnLobby.ZIndex = 53
btnLobby.Parent = endingOverlay
corner(btnLobby, 6)

local btnReplay = Instance.new("TextButton")
btnReplay.AnchorPoint = Vector2.new(1, 0)
btnReplay.Position = UDim2.new(1, -28, 1, -66)
btnReplay.Size = UDim2.new(0.5, -36, 0, 44)
btnReplay.BackgroundColor3 = PALETTE.SteelElevated
btnReplay.Font = Enum.Font.Oswald
btnReplay.Text = "MAIN LAGI"
btnReplay.TextColor3 = PALETTE.Ivory
btnReplay.TextSize = 19
btnReplay.ZIndex = 53
btnReplay.Parent = endingOverlay
corner(btnReplay, 6)
stroke(btnReplay, PALETTE.AmberMuted, 1.5, 0.2)

btnLobby.MouseButton1Click:Connect(function()
	btnLobby.Text = "KEMBALI KE LOBBY..."
	if endingRemote then
		endingRemote:FireServer({ action = "ReturnLobby" })
	end
	-- Studio simulation does not leave the place; recover button label cleanly so it never looks frozen
	task.delay(if RunService:IsStudio() then 2.4 else 6.0, function()
		if endingOverlay.Visible and btnLobby.Text == "KEMBALI KE LOBBY..." then
			btnLobby.Text = "KEMBALI KE LOBBY"
		end
	end)
end)

btnReplay.MouseButton1Click:Connect(function()
	btnReplay.Text = "MEMULAI ULANG..."
	if endingRemote then
		endingRemote:FireServer({ action = "PlayAgain" })
	end
	task.delay(1.6, function()
		btnReplay.Text = "MAIN LAGI"
	end)
end)

local function openEndingOverlay(payload: any)
	closeAllModals(false)
	local kind = "Normal"
	if type(payload) == "string" then
		kind = payload
	elseif type(payload) == "table" then
		kind = tostring(payload.endingId or payload.endingType or payload.ending or payload.type or payload.variant or "Normal")
	end

	-- Normalize key
	local normalized = "Normal"
	local low = string.lower(kind)
	if string.find(low, "secret") then
		normalized = "Secret"
	elseif string.find(low, "true") then
		normalized = "True"
	elseif string.find(low, "bad") then
		normalized = "Bad"
	end

	local def = ENDINGS[normalized]
	local stats = if type(payload) == "table" and type(payload.stats) == "table" then payload.stats else nil
	local yen = (type(payload) == "table" and tonumber(payload.yenReward or payload.yen or payload.rewardYen)) or def.yen
	local totalYen = (type(payload) == "table" and tonumber(payload.totalYen)) or nil
	local badge = (type(payload) == "table" and (payload.badgeName or payload.badge)) or def.badge
	local COSMETIC_LABELS: { [string]: string } = {
		Skin_LenteraEmas = "Skin Lentera Emas & Plakat True Z5",
		Helm_MandorKhusus = "Helm Mandor Khusus & Plakat Secret Z5",
	}
	local rawCosmetic = if type(payload) == "table" and type(payload.cosmeticReward) == "string" then payload.cosmeticReward else nil
	local unlockText = if rawCosmetic then (COSMETIC_LABELS[rawCosmetic] or def.unlock) else def.unlock
	local daysDone = (stats and tonumber(stats.day))
		or (type(payload) == "table" and tonumber(payload.day or payload.daysCompleted))
		or tonumber(localPlayer:GetAttribute("Inunaki_CurrentDay"))
		or 7
	local ofudas = (stats and tonumber(stats.ofudaCount))
		or (type(payload) == "table" and tonumber(payload.ofudaCount))
		or tonumber(localPlayer:GetAttribute("Inunaki_OfudaCount"))
		or 0
	local elapsedSec = (stats and tonumber(stats.elapsedSec))
		or (type(payload) == "table" and tonumber(payload.elapsedSeconds or payload.duration))
		or 0
	local mins = math.floor(elapsedSec / 60)
	local secs = math.floor(elapsedSec % 60)

	endTagLbl.Text = def.tag
	endTagLbl.TextColor3 = def.accent
	endTitleLbl.Text = string.upper(tostring((type(payload) == "table" and payload.title) or def.title))
	endTitleLbl.TextColor3 = def.accent
	endingStroke.Color = def.accent
	endBannerImg.Image = resolveAssetImage(def.imageKey)
	endEpilogueLbl.Text = (type(payload) == "table" and payload.epilogue) or def.epilogue
	endStatsLbl.Text = string.format(
		"HARI SELESAI: %d/7   •   JIMAT OFUDA: %d/3   •   DURASI: %02d:%02d",
		daysDone,
		ofudas,
		mins,
		secs
	)
	local yenLine = if totalYen then string.format("+%d YEN (Total: %d YEN)", yen, totalYen) else string.format("+%d YEN", yen)
	endRewardDetailLbl.Text = string.format(
		"HADIAH: %s\nBADGE: %s\nBUKAAN LOBBY: %s",
		yenLine,
		tostring(badge),
		tostring(unlockText)
	)
	btnLobby.Text = "KEMBALI KE LOBBY"
	btnReplay.Text = "MAIN LAGI"

	modalBackdrop.Visible = true
	endingOverlay.Visible = true
	activeModalName = "Ending"
	localPlayer:SetAttribute("Inunaki_ActiveModal", "Ending")
end

-- =========================================================================
-- REMOTE & CLIENTBUS LISTENERS
-- =========================================================================
if puzzleRemote then
	puzzleRemote.OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" then
			return
		end
		local action = tostring(payload.action or payload.type or payload.kind or "")
		local pType = tostring(payload.puzzleType or "")
		local targetId = tostring(payload.interactId or payload.targetId or payload.puzzleId or payload.id or "")

		if action == "OpenUI" then
			if pType == "Keypad" then
				openKeypad(targetId, payload.title, payload.clue or payload.hint)
			elseif pType == "Levers" then
				openLevers(payload.states)
			elseif pType == "Breakers" then
				openBreakers()
			elseif pType == "Lore" then
				openLore(tostring(payload.loreId or targetId), payload.title, payload.bodyText or payload.body or payload.text, payload.dateLabel or payload.date)
			elseif pType == "Choice" then
				openChoiceModal(targetId, payload.title, payload.promptText, payload.confirmLabel, payload.cancelLabel)
			end
		elseif action == "OpenKeypad" or action == "Keypad" then
			openKeypad(targetId, payload.title, payload.clue or payload.hint)
		elseif action == "OpenLevers" or action == "Levers" then
			openLevers(payload.states)
		elseif action == "OpenBreakers" or action == "Breakers" then
			openBreakers()
		elseif action == "OpenLore" or action == "Lore" then
			openLore(tostring(payload.loreId or targetId), payload.title, payload.bodyText or payload.body or payload.text, payload.dateLabel or payload.date)
		elseif action == "Result" or action == "Feedback" or payload.success ~= nil then
			local ok = payload.success == true or payload.solved == true
			local msg = tostring(payload.message or (if ok then "BERHASIL TERBUKA!" else "KOMBINASI SALAH!"))
			if type(payload.soundKey) == "string" and payload.soundKey ~= "" then
				clientBus:Fire("PlaySFX", { key = payload.soundKey })
			end
			if activeModalName == "Keypad" then
				if ok then
					keypadLocked = true
					ledGreen.BackgroundColor3 = PALETTE.Phosphor
					ledRed.BackgroundColor3 = Color3.fromRGB(78, 24, 24)
					kpStatusLbl.Text = msg
					kpStatusLbl.TextColor3 = PALETTE.Phosphor
					task.delay(0.75, function()
						if activeModalName == "Keypad" then
							closeAllModals(true)
						end
					end)
				else
					ledRed.BackgroundColor3 = PALETTE.Crimson
					kpStatusLbl.Text = msg
					kpStatusLbl.TextColor3 = PALETTE.Crimson
					keypadBuffer = ""
					refreshKeypadDisplay()
					if localPlayer:GetAttribute("Inunaki_ComfortMode") ~= true then
						keypadPanel.Position = KEYPAD_BASE_POS
						TweenService:Create(keypadPanel, TweenInfo.new(0.05), { Position = KEYPAD_BASE_POS + UDim2.fromOffset(8, 0) }):Play()
						task.delay(0.06, function()
							TweenService:Create(keypadPanel, TweenInfo.new(0.05), { Position = KEYPAD_BASE_POS - UDim2.fromOffset(8, 0) }):Play()
						end)
						task.delay(0.12, function()
							TweenService:Create(keypadPanel, TweenInfo.new(0.06), { Position = KEYPAD_BASE_POS }):Play()
						end)
					end
				end
			elseif activeModalName == "Levers" then
				lvStatus.Text = msg
				lvStatus.TextColor3 = if ok then PALETTE.Phosphor else PALETTE.Crimson
				if ok then
					task.delay(0.8, function()
						if activeModalName == "Levers" then
							closeAllModals(true)
						end
					end)
				end
			elseif activeModalName == "Breakers" then
				bkReadout.Text = msg
				bkReadout.TextColor3 = if ok then PALETTE.Phosphor else PALETTE.Crimson
				if ok then
					task.delay(0.8, function()
						if activeModalName == "Breakers" then
							closeAllModals(true)
						end
					end)
				else
					task.delay(0.75, function()
						breakerSequence = {}
						bkReadout.TextColor3 = PALETTE.Phosphor
						refreshBreakerUI()
					end)
				end
			else
				clientBus:Fire("ShowToast", { text = msg, duration = 3.0 })
			end
		end
	end)
end

if endingRemote then
	endingRemote.OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" then
			return
		end
		local act = tostring(payload.action or "")
		if act == "HideEnding" then
			closeAllModals(false)
			return
		elseif act == "TeleportStatus" then
			local msg = tostring(payload.message or "Memproses teleport...")
			clientBus:Fire("ShowToast", { text = msg, duration = 4.0 })
			if payload.status == "Failed" or payload.status == "StudioSim" then
				btnLobby.Text = "KEMBALI KE LOBBY"
				btnReplay.Text = "MAIN LAGI"
			end
			return
		elseif act == "ShowEnding" or payload.endingId or payload.endingType then
			openEndingOverlay(payload)
		end
	end)
end

if stateSyncRemote then
	stateSyncRemote.OnClientEvent:Connect(function(payload: any)
		-- Auto-dismiss EndingResultOverlay if session was reset (e.g. Studio PlayAgain / ResetSession)
		if type(payload) == "table" and activeModalName == "Ending" and payload.endingTriggered == nil then
			closeAllModals(false)
		end
	end)
end

-- Responsive UIScale so Keypad, Lore (512px) and Ending Overlay (504px) never clip on mobile/small viewports
local function updateInteractiveScale()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local scale = 1.0
	if vp.X < 620 or vp.Y < 560 then
		scale = math.clamp(math.min(vp.X / 620, vp.Y / 560), 0.56, 0.96)
	end
	local uiScale = interactiveGui:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Parent = interactiveGui
	end
	uiScale.Scale = scale
end

local interactiveVpConn: RBXScriptConnection? = nil
local function bindInteractiveViewport()
	if interactiveVpConn then
		interactiveVpConn:Disconnect()
		interactiveVpConn = nil
	end
	local cam = workspace.CurrentCamera
	if cam then
		interactiveVpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateInteractiveScale)
		updateInteractiveScale()
	end
end
task.defer(bindInteractiveViewport)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindInteractiveViewport)

clientBus.Event:Connect(function(eventType: string, payload: any)
	if eventType == "ShowEndingOverlay" then
		openEndingOverlay(payload)
	elseif eventType == "OpenLore" and type(payload) == "table" then
		openLore(tostring(payload.loreId or "Diary_R03"), payload.title, payload.body, payload.date)
	elseif eventType == "OpenKeypad" and type(payload) == "table" then
		openKeypad(tostring(payload.targetId or "Safe_PumpRoom"), payload.title, payload.hint)
	elseif eventType == "OpenLevers" then
		openLevers()
	elseif eventType == "OpenBreakers" then
		openBreakers()
	end
end)

-- Keyboard shortcuts when modals are open (0-9, Backspace, Enter, Escape)
UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if not activeModalName then
		return
	end
	if input.KeyCode == Enum.KeyCode.Escape and activeModalName ~= "Ending" then
		closeAllModals(true)
		return
	end
	if activeModalName == "Keypad" and not gameProcessed then
		local digitMap: { [Enum.KeyCode]: string } = {
			[Enum.KeyCode.Zero] = "0", [Enum.KeyCode.KeypadZero] = "0",
			[Enum.KeyCode.One] = "1", [Enum.KeyCode.KeypadOne] = "1",
			[Enum.KeyCode.Two] = "2", [Enum.KeyCode.KeypadTwo] = "2",
			[Enum.KeyCode.Three] = "3", [Enum.KeyCode.KeypadThree] = "3",
			[Enum.KeyCode.Four] = "4", [Enum.KeyCode.KeypadFour] = "4",
			[Enum.KeyCode.Five] = "5", [Enum.KeyCode.KeypadFive] = "5",
			[Enum.KeyCode.Six] = "6", [Enum.KeyCode.KeypadSix] = "6",
			[Enum.KeyCode.Seven] = "7", [Enum.KeyCode.KeypadSeven] = "7",
			[Enum.KeyCode.Eight] = "8", [Enum.KeyCode.KeypadEight] = "8",
			[Enum.KeyCode.Nine] = "9", [Enum.KeyCode.KeypadNine] = "9",
		}
		local d = digitMap[input.KeyCode]
		if d then
			pushKeypadKey(d)
		elseif input.KeyCode == Enum.KeyCode.Backspace then
			if #keypadBuffer > 0 then
				keypadBuffer = string.sub(keypadBuffer, 1, #keypadBuffer - 1)
				refreshKeypadDisplay()
			end
		elseif input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter then
			pushKeypadKey("E")
		end
	end
end)

-- NOTE: Studio-Only Admin Panel Client lives strictly in its own StudioOnly-tagged LocalScript
-- (StarterPlayerScripts.InunakiClient.AdminPanelClient / studio-only/P2_AdminPanelClient.luau)
-- so zero admin UI code ever ships inside InteractiveUIs.client.luau.
