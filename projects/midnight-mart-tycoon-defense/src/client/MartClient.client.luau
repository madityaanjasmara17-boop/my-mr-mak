-- Midnight Mart client: HUD, build mode, shelf and register interaction,
-- broom, store panel, tutorial banner and the Studio-only admin panel.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local shared = ReplicatedStorage:WaitForChild("Shared")
local Catalogs = require(shared:WaitForChild("Catalogs"))
local Data = Catalogs.Data

local net = ReplicatedStorage:WaitForChild("MartNet")
local stateRemote = net:WaitForChild("State")
local actionRemote = net:WaitForChild("Action")
local eventRemote = net:WaitForChild("Event")
local toastRemote = net:WaitForChild("Toast")

local function send(action, payload)
	actionRemote:FireServer(action, payload or {})
end

local function new(className, props, parent)
	local instance = Instance.new(className)
	for key, value in pairs(props or {}) do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local COLORS = {
	bg = Color3.fromRGB(14, 22, 32),
	bg2 = Color3.fromRGB(22, 34, 48),
	line = Color3.fromRGB(58, 84, 110),
	text = Color3.fromRGB(226, 240, 250),
	dim = Color3.fromRGB(140, 168, 190),
	cyan = Color3.fromRGB(46, 230, 255),
	magenta = Color3.fromRGB(255, 59, 212),
	green = Color3.fromRGB(95, 224, 160),
	yellow = Color3.fromRGB(255, 211, 77),
	red = Color3.fromRGB(255, 92, 92),
}

local gui = new("ScreenGui", {
	Name = "MartUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, player:WaitForChild("PlayerGui"))

local function panel(props)
	return new("Frame", {
		BackgroundColor3 = COLORS.bg,
		BackgroundTransparency = props.transparency or 0.15,
		BorderSizePixel = 0,
		Size = props.size,
		Position = props.position,
		AnchorPoint = props.anchor or Vector2.new(0, 0),
	}, props.parent)
end

local function label(props)
	local text = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = props.font or Enum.Font.GothamMedium,
		Text = props.text or "",
		TextColor3 = props.color or COLORS.text,
		TextSize = props.size or 16,
		TextXAlignment = props.align or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = props.frameSize or UDim2.new(1, 0, 1, 0),
		Position = props.position or UDim2.new(0, 0, 0, 0),
	}, props.parent)
	text.TextScaled = props.scaled or false
	return text
end

local function button(props)
	local btn = new("TextButton", {
		BackgroundColor3 = props.color or COLORS.bg2,
		BackgroundTransparency = props.transparency or 0.05,
		BorderSizePixel = 0,
		AutoButtonColor = true,
		Font = props.font or Enum.Font.GothamBold,
		Text = props.text or "",
		TextColor3 = props.textColor or COLORS.text,
		TextSize = props.size or 15,
		Size = props.size2 or UDim2.new(0, 120, 0, 40),
		Position = props.position or UDim2.new(0, 0, 0, 0),
	}, props.parent)
	new("UICorner", { CornerRadius = UDim.new(0, 8) }, btn)
	return btn
end

local function corner(instance, radius)
	new("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, instance)
	return instance
end

-- ------------------------------------------------------------- HUD

local hud = panel({ size = UDim2.new(0, 320, 0, 118), position = UDim2.new(0, 14, 0, 14), parent = gui })
corner(hud, 12)
new("UIStroke", { Color = COLORS.line, Transparency = 0.4, Thickness = 1 }, hud)

local nightLabel = label({ text = "MALAM 1", size = 18, font = Enum.Font.GothamBold, color = COLORS.cyan, parent = hud, position = UDim2.new(0, 14, 0, 8), frameSize = UDim2.new(1, -28, 0, 24) })
local waveLabel = label({ text = "Gelombang 0/20", size = 14, color = COLORS.dim, parent = hud, position = UDim2.new(0, 14, 0, 32), frameSize = UDim2.new(1, -28, 0, 20) })
local cashLabel = label({ text = "Rp300", size = 22, font = Enum.Font.GothamBlack, color = COLORS.yellow, parent = hud, position = UDim2.new(0, 14, 0, 56), frameSize = UDim2.new(1, -28, 0, 28) })

local ratingBack = new("Frame", {
	BackgroundColor3 = Color3.fromRGB(40, 52, 66),
	BorderSizePixel = 0,
	Size = UDim2.new(1, -28, 0, 12),
	Position = UDim2.new(0, 14, 0, 92),
}, hud)
corner(ratingBack, 6)
local ratingFill = new("Frame", {
	BackgroundColor3 = COLORS.green,
	BorderSizePixel = 0,
	Size = UDim2.new(1, 0, 1, 0),
}, ratingBack)
corner(ratingFill, 6)
local ratingText = label({ text = "RATING 100", size = 11, color = COLORS.dim, parent = hud, position = UDim2.new(0, 14, 0, 104), frameSize = UDim2.new(1, -28, 0, 14) })

local timerBar = panel({ size = UDim2.new(0, 420, 0, 46), position = UDim2.new(0.5, 0, 0, 14), anchor = Vector2.new(0.5, 0), parent = gui, transparency = 0.25 })
corner(timerBar, 10)
local timerLabel = label({ text = "SIANG · 30s", size = 15, font = Enum.Font.GothamBold, align = Enum.TextXAlignment.Center, parent = timerBar })
local timerBack = new("Frame", { BackgroundColor3 = Color3.fromRGB(35, 46, 60), BorderSizePixel = 0, Size = UDim2.new(1, -24, 0, 6), Position = UDim2.new(0, 12, 1, -10), Parent = timerBar })
corner(timerBack, 3)
local timerFill = new("Frame", { BackgroundColor3 = COLORS.cyan, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), Parent = timerBack })
corner(timerFill, 3)

local toastFrame = new("Frame", {
	BackgroundTransparency = 1,
	Size = UDim2.new(0, 460, 0, 220),
	Position = UDim2.new(0.5, 0, 0, 74),
	AnchorPoint = Vector2.new(0.5, 0),
}, gui)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, toastFrame)

local function showToast(text, color)
	local toast = new("TextLabel", {
		BackgroundColor3 = COLORS.bg,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamMedium,
		Text = text,
		TextColor3 = color or COLORS.text,
		TextSize = 15,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 34),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, toastFrame)
	corner(toast, 8)
	task.delay(3.4, function()
		if toast and toast.Parent then
			TweenService:Create(toast, TweenInfo.new(0.4), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
			task.wait(0.45)
			toast:Destroy()
		end
	end)
end

-- Tutorial banner + highlight.
local tutorialBar = panel({ size = UDim2.new(0, 520, 0, 54), position = UDim2.new(0.5, 0, 1, -96), anchor = Vector2.new(0.5, 1), parent = gui })
corner(tutorialBar, 10)
local tutorialText = label({ text = "", size = 16, font = Enum.Font.GothamBold, align = Enum.TextXAlignment.Center, parent = tutorialBar })
tutorialBar.Visible = false

local highlight = new("SelectionBox", { LineThickness = 0.06, Color3 = COLORS.cyan, Visible = false }, workspace)
highlight.SurfaceTransparency = 0.7

-- Build button, broom, manager, store.
local buildButton = button({ text = "BANGUN", size2 = UDim2.new(0, 130, 0, 50), position = UDim2.new(0, 14, 1, -74), color = Color3.fromRGB(20, 44, 58) })
buildButton.Parent = gui
local broomButton = button({ text = "SAPU (Q)", size2 = UDim2.new(0, 120, 0, 46), position = UDim2.new(1, -286, 1, -70) })
broomButton.Parent = gui
local managerButton = button({ text = "MANAJER (R)", size2 = UDim2.new(0, 140, 0, 46), position = UDim2.new(1, -150, 1, -70), color = Color3.fromRGB(52, 30, 44) })
managerButton.Parent = gui
local contextButton = button({ text = "", size2 = UDim2.new(0, 220, 0, 48), position = UDim2.new(1, -246, 1, -126), color = Color3.fromRGB(28, 58, 46) })
contextButton.Parent = gui
contextButton.Visible = false

local storeButton = button({ text = "STORE", size2 = UDim2.new(0, 96, 0, 36), position = UDim2.new(1, -110, 0, 14), color = Color3.fromRGB(40, 24, 46) })
storeButton.Parent = gui
storeButton.Visible = false

-- ------------------------------------------------------------- state

local state = nil
local mys = nil
local buildMode = false
local selectedTower = "fan"

local towerOrder = { "mop", "fan", "soda", "scanner", "guard", "speaker", "barricade" }

local buildPanel = panel({ size = UDim2.new(0, 260, 0, 430), position = UDim2.new(0, 14, 1, -512), parent = gui })
corner(buildPanel, 12)
buildPanel.Visible = false
label({ text = "BANGUN MENARA", size = 15, font = Enum.Font.GothamBlack, color = COLORS.cyan, parent = buildPanel, position = UDim2.new(0, 14, 0, 10), frameSize = UDim2.new(1, -28, 0, 24) })
label({ text = "Pilih menara, lalu klik pad hijau.", size = 12, color = COLORS.dim, parent = buildPanel, position = UDim2.new(0, 14, 0, 32), frameSize = UDim2.new(1, -28, 0, 20) })

local towerButtons = {}
for index, towerId in ipairs(towerOrder) do
	local def = Catalogs.TowerById[towerId]
	local btn = button({
		text = string.format("%s · Rp%d", def.name, def.cost),
		size2 = UDim2.new(1, -24, 0, 40),
		position = UDim2.new(0, 12, 0, 58 + (index - 1) * 46),
		size = 13,
		parent = buildPanel,
	})
	btn.MouseButton1Click:Connect(function()
		selectedTower = towerId
		send("BuildMenu")
		for id, other in pairs(towerButtons) do
			other.BackgroundColor3 = id == towerId and Color3.fromRGB(30, 76, 90) or COLORS.bg2
		end
	end)
	towerButtons[towerId] = btn
end
towerButtons[selectedTower].BackgroundColor3 = Color3.fromRGB(30, 76, 90)

local closeBuild = button({ text = "TUTUP", size2 = UDim2.new(1, -24, 0, 34), position = UDim2.new(0, 12, 1, -46), color = Color3.fromRGB(50, 28, 34), parent = buildPanel })
closeBuild.MouseButton1Click:Connect(function()
	buildMode = false
	buildPanel.Visible = false
end)

-- Store panel.
local storePanel = panel({ size = UDim2.new(0, 340, 0, 430), position = UDim2.new(1, -354, 0, 60), parent = gui })
corner(storePanel, 12)
storePanel.Visible = false
label({ text = "STORE", size = 18, font = Enum.Font.GothamBlack, color = COLORS.magenta, parent = storePanel, position = UDim2.new(0, 14, 0, 10), frameSize = UDim2.new(1, -28, 0, 25) })
label({ text = "Tidak wajib untuk menang.", size = 12, color = COLORS.dim, parent = storePanel, position = UDim2.new(0, 14, 0, 36), frameSize = UDim2.new(1, -28, 0, 18) })

for index, item in ipairs(Data.StoreItems) do
	local row = button({
		text = string.format("%s%s · Rp%d", item.name, item.type == "pass" and " (pass)" or "", item.price),
		size2 = UDim2.new(1, -24, 0, 38),
		position = UDim2.new(0, 12, 0, 62 + (index - 1) * 44),
		size = 13,
		parent = storePanel,
	})
	row.MouseButton1Click:Connect(function()
		send("StoreBuy", { id = item.id })
	end)
end
local closeStore = button({ text = "TUTUP", size2 = UDim2.new(1, -24, 0, 34), position = UDim2.new(0, 12, 1, -46), color = Color3.fromRGB(50, 28, 34), parent = storePanel })
closeStore.MouseButton1Click:Connect(function() storePanel.Visible = false end)

storeButton.MouseButton1Click:Connect(function()
	storePanel.Visible = not storePanel.Visible
end)

-- ------------------------------------------------------------- context

local function nearShelfSlot()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local best, bestDistance = nil, 9
	for _, slot in ipairs(Data.ShelfSlots) do
		local world = Vector3.new((mys and mys.plotOffset or 0) + slot.x, 3, slot.z)
		local distance = (root.Position - world).Magnitude
		if distance < bestDistance then
			best, bestDistance = slot, distance
		end
	end
	return best
end

local function nearRegister()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not mys then return false end
	local point = Vector3.new(mys.plotOffset + Data.Register.x, 3, Data.Register.z - 3)
	return (root.Position - point).Magnitude < 9
end

local function shelfAtSlot(slotId)
	if not state then return nil end
	for _, shelf in ipairs(state.shelves) do
		if shelf.slot == slotId then return shelf end
	end
	return nil
end

local function doContext()
	local slot = nearShelfSlot()
	if slot and state then
		local shelf = shelfAtSlot(slot.id)
		if not shelf then
			local def = Catalogs.ShelfById.noodle
			-- Buy the cheapest shelf the tier allows for this slot.
			local choice = "noodle"
			if slot.id ~= "S1" then
				local best = nil
				for _, item in ipairs(Data.Shelves) do
					if item.tier <= state.tier and (not best or item.cost > best.cost) then best = item end
				end
				choice = best and best.id or "noodle"
			end
			send("BuyShelf", { slot = slot.id, id = choice })
		elseif shelf.stock < shelf.maxStock then
			send("Restock", { slot = slot.id })
		elseif shelf.level < 5 then
			send("UpgradeShelf", { slot = slot.id })
		end
		return
	end
	if nearRegister() then
		send("Scan")
	end
end

-- ------------------------------------------------------------- input

local function setBuildMode(value)
	if value and state and not state.tutorialDone and state.tutorialStep < 5 then
		showToast("Selesaikan langkah tutorial dulu.", COLORS.yellow)
		return
	end
	buildMode = value
	buildPanel.Visible = value
	if value then send("BuildMenu") end
end

buildButton.MouseButton1Click:Connect(function() setBuildMode(not buildMode) end)
broomButton.MouseButton1Click:Connect(function() send("Broom") end)
managerButton.MouseButton1Click:Connect(function() send("Manager") end)
contextButton.MouseButton1Click:Connect(doContext)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	local key = input.KeyCode
	if key == Enum.KeyCode.B then
		setBuildMode(not buildMode)
	elseif key == Enum.KeyCode.E then
		doContext()
	elseif key == Enum.KeyCode.Q then
		send("Broom")
	elseif key == Enum.KeyCode.R then
		send("Manager")
	elseif key == Enum.KeyCode.Space then
		if nearRegister() then send("StartWave") end
	elseif key == Enum.KeyCode.F2 and RunService:IsStudio() then
		if adminPanel then adminPanel.Visible = not adminPanel.Visible end
	end
end)

-- Click a pad to build the selected tower.
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not buildMode then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	local camera = workspace.CurrentCamera
	if not camera then return end
	local ray = camera:ViewportPointToRay(input.Position.X, input.Position.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, gui }
	local result = workspace:Raycast(ray.Origin, ray.Direction * 400, params)
	if not result then return end
	local hit = result.Instance
	local padId = tonumber(string.match(hit.Name, "^PadBase_(%d+)$") or string.match(hit.Name, "^Pad_(%d+)$") or "")
	if padId then
		send("BuildTower", { pad = padId, id = selectedTower })
	end
end)

-- ------------------------------------------------------------- studio admin

local adminPanel = nil
if RunService:IsStudio() then
	adminPanel = panel({ size = UDim2.new(0, 300, 0, 120), position = UDim2.new(0, 350, 1, -140), parent = gui })
	corner(adminPanel, 10)
	adminPanel.Visible = false
	label({ text = "ADMIN (Studio only)", size = 13, font = Enum.Font.GothamBold, color = COLORS.yellow, parent = adminPanel, position = UDim2.new(0, 10, 0, 6), frameSize = UDim2.new(1, -20, 0, 18) })
	local box = new("TextBox", {
		BackgroundColor3 = Color3.fromRGB(10, 16, 24),
		BorderSizePixel = 0,
		Font = Enum.Font.Code,
		PlaceholderText = "cash.give 1000",
		Text = "",
		TextColor3 = COLORS.text,
		TextSize = 14,
		ClearTextOnFocus = false,
		Size = UDim2.new(1, -20, 0, 30),
		Position = UDim2.new(0, 10, 0, 30),
		Parent = adminPanel,
	})
	local run = button({ text = "JALANKAN", size2 = UDim2.new(1, -20, 0, 30), position = UDim2.new(0, 10, 0, 70), parent = adminPanel })
	local function runCommand()
		local command = box.Text
		if command and command ~= "" then
			send("Admin", { command = command })
			showToast("> " .. command, COLORS.yellow)
			box.Text = ""
		end
	end
	run.MouseButton1Click:Connect(runCommand)
	box.FocusLost:Connect(function(enter) if enter then runCommand() end end)
end

-- ------------------------------------------------------------- updates

local highlightTarget = nil
local function setHighlight(part)
	if highlightTarget == part then return end
	highlightTarget = part
	if part and part:IsA("BasePart") then
		highlight.Adornee = part
		highlight.Visible = true
	else
		highlight.Visible = false
	end
end

local function tutorialTarget(step)
	local map = workspace:FindFirstChild("Map")
	local plot = map and map:FindFirstChild("Plot_" .. (mys and mys.letter or "A"))
	if not plot then return nil end
	if step == 1 or step == 2 or step == 3 or step == 9 then
		return plot:FindFirstChild("Slot_S1")
	elseif step == 4 then
		return plot:FindFirstChild("Register")
	elseif step == 6 then
		return plot:FindFirstChild("Pad_1")
	elseif step == 7 then
		return plot:FindFirstChild("SafeBody")
	end
	return nil
end

stateRemote.OnClientEvent:Connect(function(newState)
	state = newState
	if not mys then
		mys = { plotOffset = 0, letter = "A" }
	end
	nightLabel.Text = "MALAM " .. tostring(state.wave) .. " · TIER " .. tostring(state.tier)
	waveLabel.Text = string.format("Gelombang %d/%d · %d musuh · %d pelanggan", state.wave, state.waveTotal, state.enemies, state.queue)
	cashLabel.Text = "Rp" .. tostring(state.cash)
	local rating = math.clamp(state.rating, 0, 100)
	ratingFill.Size = UDim2.new(rating / 100, 0, 1, 0)
	ratingFill.BackgroundColor3 = rating > 60 and COLORS.green or (rating > 30 and COLORS.yellow or COLORS.red)
	ratingText.Text = string.format("RATING %d · CHECKPOINT %d", rating, state.checkpoint)

	if state.phase == "night" then
		timerLabel.Text = string.format("MALAM · gelombang %d · %ds", state.wave, state.timeLeft)
		timerFill.BackgroundColor3 = COLORS.magenta
	elseif state.phase == "closed" then
		timerLabel.Text = "TOKO TUTUP · " .. state.timeLeft .. "s"
		timerFill.BackgroundColor3 = COLORS.red
	elseif state.phase == "morning" then
		timerLabel.Text = "TOKO SELAMAT · " .. state.timeLeft .. "s"
		timerFill.BackgroundColor3 = COLORS.green
	elseif state.phase == "intermission" then
		timerLabel.Text = "Gelombang selesai · " .. state.timeLeft .. "s"
		timerFill.BackgroundColor3 = COLORS.green
	else
		timerLabel.Text = string.format("SIANG · %ds · tekan BUKA", state.timeLeft)
		timerFill.BackgroundColor3 = COLORS.cyan
	end

	local total = state.phase == "night" and 60 or Data.Game.daySeconds
	timerFill.Size = UDim2.new(math.clamp(state.timeLeft / total, 0, 1), 0, 1, 0)

	storeButton.Visible = state.tutorialDone
	managerButton.Visible = state.tier >= 2

	if not state.tutorialDone and state.tutorialStep > 0 then
		tutorialBar.Visible = true
		local texts = {
			[1] = "1. Jalan ke rak mie yang menyala.",
			[2] = "2. Beli rak pertama. Gratis.",
			[3] = "3. Isi stok supaya bisa dijual.",
			[4] = "4. Pelanggan bayar di kasir. Scan barangnya.",
			[5] = "5. Uang masuk. Buka menu Bangun.",
			[6] = "6. Pasang Kipas Freezer di pad hijau.",
			[7] = "7. Malam datang. Pencuri lewat sini.",
			[8] = "8. Rating toko turun kalau mereka sampai ke brankas.",
			[9] = "9. Naikkan rak jadi level 2.",
			[10] = "10. Bertahan 20 gelombang. Bos tiap 5.",
		}
		tutorialText.Text = texts[state.tutorialStep] or ""
		setHighlight(tutorialTarget(state.tutorialStep))
	else
		tutorialBar.Visible = false
		setHighlight(nil)
	end

	-- Context prompt.
	local slot = nearShelfSlot()
	if slot then
		local shelf = shelfAtSlot(slot.id)
		contextButton.Visible = true
		if not shelf then
			contextButton.Text = "[E] BELI RAK"
			contextButton.BackgroundColor3 = Color3.fromRGB(24, 62, 48)
		elseif shelf.stock < shelf.maxStock then
			local price = math.max(1, math.floor(shelf.sale * 0.4)) * (shelf.maxStock - shelf.stock)
			contextButton.Text = string.format("[E] ISI STOK · Rp%d", price)
			contextButton.BackgroundColor3 = Color3.fromRGB(24, 52, 72)
		elseif shelf.level < 5 then
			local cost = Catalogs.shelfUpgradeCost(shelf.id, shelf.level)
			contextButton.Text = string.format("[E] UPGRADE LV%d · Rp%d", shelf.level + 1, cost or 0)
			contextButton.BackgroundColor3 = Color3.fromRGB(52, 40, 16)
		else
			contextButton.Visible = false
		end
	elseif nearRegister() then
		contextButton.Visible = true
		contextButton.Text = "[E] SCAN · [SPASI] BUKA"
		contextButton.BackgroundColor3 = Color3.fromRGB(46, 34, 62)
	else
		contextButton.Visible = false
	end
end)

toastRemote.OnClientEvent:Connect(function(text)
	showToast(text)
end)

eventRemote.OnClientEvent:Connect(function(kind, value)
	if kind == "plot" then
		local letter = tostring(value)
		local index = ({ A = 1, B = 2, C = 3, D = 4 })[letter] or 1
		mys = { letter = letter, plotOffset = Data.Game.plotOffsets[index] or 0 }
	elseif kind == "sale" then
		showToast("+" .. tostring(value) .. " pelanggan membayar", COLORS.green)
	elseif kind == "waveCleared" then
		showToast("Gelombang " .. tostring(value) .. " selesai", COLORS.cyan)
	end
end)

-- Keep the player's own plot offset known even before the first event.
task.defer(function()
	local letter = player:GetAttribute("PlotLetter")
	if letter and Data.Game.plotOffsets then
		local index = ({ A = 1, B = 2, C = 3, D = 4 })[tostring(letter)] or 1
		mys = { letter = tostring(letter), plotOffset = Data.Game.plotOffsets[index] or 0 }
	end
end)

print("[Midnight Mart] client ready")
