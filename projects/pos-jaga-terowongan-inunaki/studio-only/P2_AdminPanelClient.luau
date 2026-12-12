if not game:GetService("RunService"):IsStudio() then script:Destroy() return end
-- STUDIO_ONLY_ADMIN_PANEL
-- StarterPlayer.StarterPlayerScripts.InunakiClient.AdminPanelClient
-- Mirrored at projects/pos-jaga-terowongan-inunaki/studio-only/P2_AdminPanelClient.luau
-- Studio-Only Admin QA Panel Client for "Pos Jaga: Terowongan Inunaki" Place 2.
-- Tagged "StudioOnly" via CollectionService. NEVER ships to published live servers.
-- Toggle with F2, F8, or the compact [ADMIN F2] button beside Top-Left telemetry.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

if not RunService:IsStudio() then
	script:Destroy()
	return
end

CollectionService:AddTag(script, "StudioOnly")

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

local sharedFolder = ReplicatedStorage:WaitForChild("InunakiShared", 12)
local remotesFolder = if sharedFolder then sharedFolder:WaitForChild("Remotes", 12) else nil
local adminRemote = if remotesFolder then remotesFolder:WaitForChild("AdminAction", 12) :: RemoteEvent? else nil

local PALETTE = {
	SteelBg = Color3.fromRGB(20, 22, 25),
	SteelElevated = Color3.fromRGB(30, 33, 38),
	SteelRecessed = Color3.fromRGB(12, 13, 16),
	SteelBorder = Color3.fromRGB(72, 68, 60),
	Amber = Color3.fromRGB(234, 174, 72),
	AmberBright = Color3.fromRGB(252, 208, 112),
	Crimson = Color3.fromRGB(198, 62, 58),
	CrimsonDark = Color3.fromRGB(78, 24, 24),
	OliveKey = Color3.fromRGB(64, 96, 56),
	Ivory = Color3.fromRGB(242, 236, 222),
}

local function corner(p: Instance, px: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = p
end

local function stroke(p: Instance, color: Color3, thickness: number, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
end

local adminGui = Instance.new("ScreenGui")
adminGui.Name = "InunakiStudioAdminGui"
adminGui.IgnoreGuiInset = true
adminGui.ResetOnSpawn = false
adminGui.DisplayOrder = 95
adminGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
adminGui.Parent = playerGui
CollectionService:AddTag(adminGui, "StudioOnly")

-- Compact top-left [ADMIN F2] toggle positioned below Roblox TopBar right beside TopLeft telemetry
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "StudioAdminToggle"
toggleBtn.Position = UDim2.new(0, 302, 0, 58)
toggleBtn.Size = UDim2.fromOffset(96, 34)
toggleBtn.BackgroundColor3 = Color3.fromRGB(48, 22, 22)
toggleBtn.Font = Enum.Font.RobotoMono
toggleBtn.Text = "[ADMIN F2]"
toggleBtn.TextColor3 = PALETTE.AmberBright
toggleBtn.TextSize = 11
toggleBtn.ZIndex = 96
toggleBtn.Parent = adminGui
corner(toggleBtn, 4)
stroke(toggleBtn, PALETTE.Crimson, 1.4, 0.1)

local drawer = Instance.new("Frame")
drawer.Name = "StudioAdminDrawer"
drawer.Position = UDim2.new(0, 18, 0, 100)
drawer.Size = UDim2.fromOffset(396, 444)
drawer.BackgroundColor3 = PALETTE.SteelBg
drawer.BackgroundTransparency = 0.04
drawer.BorderSizePixel = 0
drawer.Visible = false
drawer.ZIndex = 96
drawer.Parent = adminGui
corner(drawer, 8)
stroke(drawer, PALETTE.Crimson, 2, 0.1)

local header = Instance.new("TextLabel")
header.BackgroundColor3 = Color3.fromRGB(54, 18, 18)
header.Size = UDim2.new(1, 0, 0, 32)
header.Font = Enum.Font.RobotoMono
header.Text = "  STUDIO-ONLY ADMIN QA PANEL (F2 / F8 · StudioOnly)"
header.TextColor3 = PALETTE.AmberBright
header.TextSize = 12
header.TextXAlignment = Enum.TextXAlignment.Left
header.ZIndex = 97
header.Parent = drawer
corner(header, 8)

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.new(0, 10, 0, 40)
scroll.Size = UDim2.new(1, -20, 1, -50)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollBarThickness = 5
scroll.ZIndex = 97
scroll.Parent = drawer

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local function sendAdmin(actionName: string, extra: { [string]: any }?)
	local payload: { [string]: any } = { action = actionName }
	if extra then
		for k, v in pairs(extra) do
			payload[k] = v
		end
	end
	if adminRemote then
		adminRemote:FireServer(payload)
	end
	clientBus:Fire("ShowToast", { text = "[STUDIO ADMIN] " .. actionName, duration = 2.0 })
end

local sectionIdx = 0
local function addSection(title: string): Frame
	sectionIdx += 1
	local sec = Instance.new("Frame")
	sec.Size = UDim2.new(1, -8, 0, 0)
	sec.AutomaticSize = Enum.AutomaticSize.Y
	sec.BackgroundColor3 = PALETTE.SteelElevated
	sec.LayoutOrder = sectionIdx
	sec.ZIndex = 98
	sec.Parent = scroll
	corner(sec, 5)
	stroke(sec, PALETTE.SteelBorder, 1, 0.3)

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = sec

	local sl = Instance.new("UIListLayout")
	sl.Padding = UDim.new(0, 5)
	sl.SortOrder = Enum.SortOrder.LayoutOrder
	sl.Parent = sec

	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, 0, 0, 16)
	lbl.Font = Enum.Font.RobotoMono
	lbl.Text = title
	lbl.TextColor3 = PALETTE.Amber
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.LayoutOrder = 0
	lbl.ZIndex = 99
	lbl.Parent = sec

	return sec
end

local function makeChipGrid(parent: Frame, cols: number, btnH: number): Frame
	local grid = Instance.new("Frame")
	grid.BackgroundTransparency = 1
	grid.Size = UDim2.new(1, 0, 0, 0)
	grid.AutomaticSize = Enum.AutomaticSize.Y
	grid.LayoutOrder = 1
	grid.ZIndex = 99
	grid.Parent = parent

	local gl = Instance.new("UIGridLayout")
	gl.CellSize = UDim2.new(1 / cols, -4, 0, btnH)
	gl.CellPadding = UDim2.fromOffset(4, 4)
	gl.SortOrder = Enum.SortOrder.LayoutOrder
	gl.Parent = grid
	return grid
end

local function addChip(parent: Frame, label: string, bg: Color3, onClick: () -> ())
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = bg
	b.Font = Enum.Font.RobotoMono
	b.Text = label
	b.TextColor3 = PALETTE.Ivory
	b.TextSize = 11
	b.ZIndex = 100
	b.Parent = parent
	corner(b, 4)
	b.MouseButton1Click:Connect(onClick)
end

-- 1. Jump Day 1-7
local dayGrid = makeChipGrid(addSection("LOMPAT HARI (DAY 1 – 7)"), 7, 26)
for d = 1, 7 do
	addChip(dayGrid, "H" .. tostring(d), PALETTE.SteelRecessed, function()
		sendAdmin("JumpDay", { day = d })
	end)
end

-- 2. Jump Objective OBJ-01..28
local objSec = addSection("LOMPAT OBJEKTIF (OBJ-01 .. OBJ-28)")
local selectedObjNum = 1
local objBar = Instance.new("Frame")
objBar.BackgroundTransparency = 1
objBar.Size = UDim2.new(1, 0, 0, 28)
objBar.LayoutOrder = 1
objBar.ZIndex = 99
objBar.Parent = objSec

local objValLbl = Instance.new("TextLabel")
objValLbl.Position = UDim2.fromOffset(34, 0)
objValLbl.Size = UDim2.new(1, -138, 1, 0)
objValLbl.BackgroundColor3 = PALETTE.SteelRecessed
objValLbl.Font = Enum.Font.RobotoMono
objValLbl.Text = "OBJ-01"
objValLbl.TextColor3 = PALETTE.AmberBright
objValLbl.TextSize = 12
objValLbl.ZIndex = 100
objValLbl.Parent = objBar
corner(objValLbl, 4)

local function setObjStep(delta: number)
	selectedObjNum = ((selectedObjNum - 1 + delta) % 28) + 1
	objValLbl.Text = string.format("OBJ-%02d", selectedObjNum)
end

local prevBtn = Instance.new("TextButton")
prevBtn.Size = UDim2.fromOffset(28, 28)
prevBtn.BackgroundColor3 = PALETTE.SteelRecessed
prevBtn.Font = Enum.Font.RobotoMono
prevBtn.Text = "<"
prevBtn.TextColor3 = PALETTE.Ivory
prevBtn.TextSize = 14
prevBtn.ZIndex = 100
prevBtn.Parent = objBar
corner(prevBtn, 4)
prevBtn.MouseButton1Click:Connect(function()
	setObjStep(-1)
end)

local nextBtn = Instance.new("TextButton")
nextBtn.AnchorPoint = Vector2.new(1, 0)
nextBtn.Position = UDim2.new(1, -72, 0, 0)
nextBtn.Size = UDim2.fromOffset(28, 28)
nextBtn.BackgroundColor3 = PALETTE.SteelRecessed
nextBtn.Font = Enum.Font.RobotoMono
nextBtn.Text = ">"
nextBtn.TextColor3 = PALETTE.Ivory
nextBtn.TextSize = 14
nextBtn.ZIndex = 100
nextBtn.Parent = objBar
corner(nextBtn, 4)
nextBtn.MouseButton1Click:Connect(function()
	setObjStep(1)
end)

local goObjBtn = Instance.new("TextButton")
goObjBtn.AnchorPoint = Vector2.new(1, 0)
goObjBtn.Position = UDim2.new(1, 0, 0, 0)
goObjBtn.Size = UDim2.fromOffset(66, 28)
goObjBtn.BackgroundColor3 = PALETTE.OliveKey
goObjBtn.Font = Enum.Font.RobotoMono
goObjBtn.Text = "SET OBJ"
goObjBtn.TextColor3 = PALETTE.Ivory
goObjBtn.TextSize = 11
goObjBtn.ZIndex = 100
goObjBtn.Parent = objBar
corner(goObjBtn, 4)
goObjBtn.MouseButton1Click:Connect(function()
	sendAdmin("JumpObjective", { objectiveId = string.format("OBJ-%02d", selectedObjNum) })
end)

-- 3. Teleport Room R01-R20
local roomGrid = makeChipGrid(addSection("TELEPORT RUANGAN (R01 – R20)"), 5, 24)
local sectorColors = {
	Color3.fromRGB(28, 44, 68),
	Color3.fromRGB(68, 48, 22),
	Color3.fromRGB(26, 56, 36),
	Color3.fromRGB(72, 30, 28),
	Color3.fromRGB(58, 24, 58),
}
for r = 1, 20 do
	local code = string.format("R%02d", r)
	local secColor = sectorColors[math.ceil(r / 4)]
	addChip(roomGrid, code, secColor, function()
		sendAdmin("TeleportRoom", { roomId = code })
	end)
end

-- 4. Quick QA Tools
local qaGrid = makeChipGrid(addSection("AKSI CEPAT & PENGUJIAN"), 2, 26)
addChip(qaGrid, "LEWATI PUZZLE", PALETTE.OliveKey, function()
	sendAdmin("SkipPuzzle")
end)
addChip(qaGrid, "TOGGLE ENTITAS", PALETTE.CrimsonDark, function()
	sendAdmin("ToggleEntities")
end)
addChip(qaGrid, "BERI 3 OFUDA + KUNCI", PALETTE.SteelRecessed, function()
	sendAdmin("GrantAllItems")
end)
addChip(qaGrid, "RESET SESI H1", PALETTE.SteelRecessed, function()
	sendAdmin("ResetSession")
end)
addChip(qaGrid, "SIMULASI SOLO REVIVE", PALETTE.SteelRecessed, function()
	sendAdmin("SimulateRevive", { mode = "Solo" })
end)
addChip(qaGrid, "SIMULASI CO-OP DOWN", PALETTE.SteelRecessed, function()
	sendAdmin("SimulateRevive", { mode = "CoOp" })
end)
addChip(qaGrid, "TEST KEYPAD 1988", PALETTE.SteelRecessed, function()
	clientBus:Fire("OpenKeypad", { targetId = "Safe_Archive1988" })
end)
addChip(qaGrid, "TEST LORE 1988", PALETTE.SteelRecessed, function()
	clientBus:Fire("OpenLore", { loreId = "Lore_Doc1988" })
end)
addChip(qaGrid, "TEST TUAS R10", PALETTE.SteelRecessed, function()
	clientBus:Fire("OpenLevers")
end)
addChip(qaGrid, "TEST SAKELAR R15", PALETTE.SteelRecessed, function()
	clientBus:Fire("OpenBreakers")
end)
addChip(qaGrid, "KEMBALI KE LOBBY", Color3.fromRGB(78, 52, 20), function()
	sendAdmin("SimulateReturnLobby")
end)
addChip(qaGrid, "PULIHKAN STATUS", PALETTE.SteelRecessed, function()
	localPlayer:SetAttribute("Inunaki_Stamina", 100)
	localPlayer:SetAttribute("Inunaki_Battery", 100)
	localPlayer:SetAttribute("Inunaki_Composure", 100)
	sendAdmin("RestoreStats")
end)

-- 5. Trigger Cutscenes CS-01..CS-04
local csGrid = makeChipGrid(addSection("PICU CUTSCENE (CS-01 .. CS-04)"), 4, 26)
for _, csId in ipairs({ "CS-01", "CS-02", "CS-03", "CS-04" }) do
	addChip(csGrid, csId, Color3.fromRGB(36, 38, 52), function()
		sendAdmin("TriggerCutscene", { cutsceneId = csId, variant = "True" })
	end)
end

-- 6. Trigger Endings 1-4
local endGrid = makeChipGrid(addSection("PICU ENDING (1 – 4)"), 4, 26)
for _, endKind in ipairs({ "Normal", "True", "Bad", "Secret" }) do
	addChip(endGrid, string.upper(endKind), Color3.fromRGB(54, 34, 24), function()
		sendAdmin("TriggerEnding", { endingId = endKind })
	end)
end

if adminRemote then
	adminRemote.OnClientEvent:Connect(function(res: any)
		if type(res) == "table" and type(res.message) == "string" then
			clientBus:Fire("ShowToast", { text = "[ADMIN] " .. res.message, duration = 3.2 })
		end
	end)
end

local function toggleDrawer()
	drawer.Visible = not drawer.Visible
end

toggleBtn.MouseButton1Click:Connect(toggleDrawer)
UserInputService.InputBegan:Connect(function(input: InputObject)
	if input.KeyCode == Enum.KeyCode.F2 or input.KeyCode == Enum.KeyCode.F8 then
		toggleDrawer()
	end
end)
