-- SULUR HUD: day counter, vitals, objectives, mission, quota, hotbar, notifications.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Theme = require(script.Parent.Theme)

local HUD = {}
local c = Theme.c

HUD.state = nil
HUD.profile = nil
HUD.vitals = { health = 100, maxHealth = 100, hunger = 100, thirst = 100, stamina = 100, infection = 0, temperature = 36.5 }
HUD.timer = Config.Day.Length
HUD.phase = "Day"
HUD.clockAt = 0
HUD.notifOrder = 0
HUD.trackParts = {}
HUD.spread = 10
HUD.targetSpread = 10
HUD.deathUntil = 0
HUD.duskUntil = 0
HUD.dawnToken = 0
HUD.scale = 1

local gui
local root
local topBar, dayLabel, phaseLabel, timerLabel, dayFill, tallySegs, topSub
local tutorialCard, tutorialStep, tutorialText, tutorialHint
local objCard, objRows, objLayout
local missionCard, missionStep, missionTitle, missionText, missionProgress
local gensetCard, gensetLevel, gensetState, gensetHp, gensetFuel, gensetFoot
local quotaCard, quotaTitle, quotaValue, quotaBar, quotaSub
local vitalsCard, bars, tempLabel
local hotbar, slots, weaponName, weaponAmmo
local crosshair, crossTicks, hitTicks
local notifHolder
local radioCard, radioText, radioToken
local duskCard, duskText
local deathOverlay, deathCount
local dawnOverlay, dawnTitle, dawnMult, dawnBody, dawnHideToken
local endingOverlay, endingTitle, endingBody
local helpOverlay
local damageFolder
local flashFrame
local trackHolder

local function makeTopBar()
	topBar = Theme.frame(root, {
		Name = "DayBar",
		Size = UDim2.fromOffset(380, 86),
		Position = UDim2.new(0.5, 0, 0, 16),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.06,
		ZIndex = 5,
	})
	Theme.corner(topBar, 4)
	Theme.stroke(topBar, c.line, 1, 0.2)
	Theme.frame(topBar, {
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = c.amber,
		BackgroundTransparency = 0.15,
		ZIndex = 6,
	})

	Theme.text(topBar, {
		Size = UDim2.fromOffset(80, 12),
		Position = UDim2.fromOffset(16, 9),
		Font = Theme.mono,
		TextSize = 10,
		TextColor3 = c.faint,
		Text = "HARI",
		ZIndex = 6,
	})
	dayLabel = Theme.text(topBar, {
		Size = UDim2.fromOffset(120, 40),
		Position = UDim2.fromOffset(14, 18),
		Font = Theme.black,
		TextSize = 36,
		TextColor3 = c.amber,
		Text = "001",
		ZIndex = 6,
	})
	Theme.text(topBar, {
		Size = UDim2.fromOffset(40, 14),
		Position = UDim2.fromOffset(104, 42),
		Font = Theme.mono,
		TextSize = 11,
		TextColor3 = c.faint,
		Text = "/100",
		ZIndex = 6,
	})

	Theme.frame(topBar, {
		Size = UDim2.new(0, 1, 0, 58),
		Position = UDim2.fromOffset(148, 12),
		BackgroundColor3 = c.line,
		BackgroundTransparency = 0.35,
		ZIndex = 6,
	})

	phaseLabel = Theme.text(topBar, {
		Size = UDim2.fromOffset(120, 16),
		Position = UDim2.fromOffset(162, 13),
		Font = Theme.bold,
		TextSize = 11,
		TextColor3 = c.amber,
		Text = "SIANG",
		ZIndex = 6,
	})
	timerLabel = Theme.text(topBar, {
		Size = UDim2.fromOffset(120, 30),
		Position = UDim2.fromOffset(160, 28),
		Font = Theme.mono,
		TextSize = 22,
		TextColor3 = c.text,
		Text = "06:00",
		ZIndex = 6,
	})
	topSub = Theme.text(topBar, {
		Size = UDim2.fromOffset(120, 12),
		Position = UDim2.fromOffset(162, 58),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "",
		ZIndex = 6,
	})

	Theme.text(topBar, {
		Size = UDim2.fromOffset(110, 10),
		Position = UDim2.fromOffset(266, 11),
		Font = Theme.mono,
		TextSize = 8,
		TextColor3 = c.faint,
		Text = "MENUJU HARI 100",
		ZIndex = 6,
	})
	tallySegs = {}
	for i = 1, 10 do
		tallySegs[i] = Theme.frame(topBar, {
			Size = UDim2.fromOffset(8, 12),
			Position = UDim2.fromOffset(266 + (i - 1) * 10, 24),
			BackgroundColor3 = c.panel3,
			ZIndex = 6,
		})
		Theme.corner(tallySegs[i], 1)
	end

	dayFill = Theme.frame(topBar, {
		Name = "Progress",
		Size = UDim2.fromScale(0, 1),
		Position = UDim2.new(0, 0, 1, -3),
		BackgroundColor3 = c.amber,
		ZIndex = 7,
	})
end

local function makeTutorial()
	tutorialCard = Theme.frame(root, {
		Name = "Tutorial",
		Size = UDim2.fromOffset(304, 96),
		Position = UDim2.fromOffset(16, 112),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.05,
		Visible = false,
		ZIndex = 5,
	})
	Theme.corner(tutorialCard, 4)
	Theme.stroke(tutorialCard, c.amberDim, 1, 0.25)
	Theme.frame(tutorialCard, {
		Size = UDim2.new(0, 3, 1, -16),
		Position = UDim2.fromOffset(0, 8),
		BackgroundColor3 = c.amber,
		ZIndex = 6,
	})
	Theme.text(tutorialCard, {
		Size = UDim2.fromOffset(200, 12),
		Position = UDim2.fromOffset(14, 10),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.amber,
		Text = "TUTORIAL",
		ZIndex = 6,
	})
	tutorialStep = Theme.text(tutorialCard, {
		Size = UDim2.fromOffset(70, 12),
		Position = UDim2.new(1, -84, 0, 10),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "01/06",
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 6,
	})
	tutorialText = Theme.text(tutorialCard, {
		Size = UDim2.new(1, -28, 0, 34),
		Position = UDim2.fromOffset(14, 26),
		Font = Theme.medium,
		TextSize = 13,
		TextColor3 = c.text,
		TextWrapped = true,
		Text = "",
		ZIndex = 6,
	})
	tutorialHint = Theme.text(tutorialCard, {
		Size = UDim2.new(1, -28, 0, 24),
		Position = UDim2.fromOffset(14, 64),
		Font = Theme.font,
		TextSize = 10,
		TextColor3 = c.dim,
		TextWrapped = true,
		Text = "",
		ZIndex = 6,
	})
end

local function makeObjectives()
	objCard = Theme.frame(root, {
		Name = "Objectives",
		Size = UDim2.fromOffset(304, 120),
		Position = UDim2.fromOffset(16, 112),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.08,
		ZIndex = 5,
	})
	Theme.corner(objCard, 4)
	Theme.stroke(objCard, c.line, 1, 0.3)
	Theme.text(objCard, {
		Size = UDim2.new(1, -24, 0, 14),
		Position = UDim2.fromOffset(14, 9),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "OBJEKTIF HARI INI",
		ZIndex = 6,
	})
	objRows = Theme.frame(objCard, {
		Name = "Rows",
		Size = UDim2.new(1, -24, 1, -34),
		Position = UDim2.fromOffset(14, 28),
		BackgroundTransparency = 1,
		ZIndex = 6,
	})
	objLayout = Instance.new("UIListLayout")
	objLayout.Padding = UDim.new(0, 4)
	objLayout.SortOrder = Enum.SortOrder.LayoutOrder
	objLayout.Parent = objRows
end

local function makeMission()
	missionCard = Theme.frame(root, {
		Name = "Mission",
		Size = UDim2.fromOffset(268, 126),
		Position = UDim2.new(1, -16, 0, 340),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.08,
		ZIndex = 5,
	})
	Theme.corner(missionCard, 4)
	Theme.stroke(missionCard, c.line, 1, 0.3)
	Theme.frame(missionCard, {
		Size = UDim2.new(0, 3, 1, -16),
		Position = UDim2.fromOffset(0, 8),
		BackgroundColor3 = c.cyan,
		ZIndex = 6,
	})
	missionStep = Theme.text(missionCard, {
		Size = UDim2.fromOffset(200, 12),
		Position = UDim2.fromOffset(14, 9),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.cyan,
		Text = "MISI 01",
		ZIndex = 6,
	})
	missionTitle = Theme.text(missionCard, {
		Size = UDim2.new(1, -28, 0, 18),
		Position = UDim2.fromOffset(14, 24),
		Font = Theme.bold,
		TextSize = 13,
		TextColor3 = c.text,
		Text = "",
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	})
	missionText = Theme.text(missionCard, {
		Size = UDim2.new(1, -28, 0, 48),
		Position = UDim2.fromOffset(14, 44),
		Font = Theme.font,
		TextSize = 10,
		TextColor3 = c.dim,
		TextWrapped = true,
		Text = "",
		ZIndex = 6,
	})
	missionProgress = Theme.text(missionCard, {
		Size = UDim2.new(1, -28, 0, 14),
		Position = UDim2.new(0, 14, 1, -22),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "",
		ZIndex = 6,
	})
end

local function makeGenset()
	gensetCard = Theme.frame(root, {
		Name = "Genset",
		Size = UDim2.fromOffset(268, 120),
		Position = UDim2.new(1, -16, 0, 112),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.08,
		ZIndex = 5,
	})
	Theme.corner(gensetCard, 4)
	Theme.stroke(gensetCard, c.line, 1, 0.3)
	Theme.text(gensetCard, {
		Size = UDim2.fromOffset(120, 12),
		Position = UDim2.fromOffset(14, 9),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "GENSET",
		ZIndex = 6,
	})
	gensetLevel = Theme.text(gensetCard, {
		Size = UDim2.fromOffset(80, 14),
		Position = UDim2.new(1, -94, 0, 8),
		Font = Theme.bold,
		TextSize = 11,
		TextColor3 = c.amber,
		Text = "LV 1",
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 6,
	})
	gensetState = Theme.text(gensetCard, {
		Size = UDim2.fromOffset(120, 14),
		Position = UDim2.fromOffset(14, 24),
		Font = Theme.medium,
		TextSize = 11,
		TextColor3 = c.moss,
		Text = "MENYALA",
		ZIndex = 6,
	})
	gensetHp = Theme.bar(gensetCard, {
		Size = UDim2.new(1, -28, 0, 7),
		Position = UDim2.fromOffset(14, 46),
		Color = c.moss,
		ShowText = true,
		TextSize = 9,
		Text = "HP 1000/1000",
		Value = 1,
	})
	gensetFuel = Theme.bar(gensetCard, {
		Size = UDim2.new(1, -28, 0, 7),
		Position = UDim2.fromOffset(14, 64),
		Color = c.amber,
		ShowText = true,
		TextSize = 9,
		Text = "BBM 40/100",
		Value = 0.4,
	})
	gensetFoot = Theme.text(gensetCard, {
		Size = UDim2.new(1, -28, 0, 12),
		Position = UDim2.fromOffset(14, 80),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "RADIUS 600 · AMAN 35",
		ZIndex = 6,
	})
end

local function makeQuota()
	quotaCard = Theme.frame(root, {
		Name = "Quota",
		Size = UDim2.fromOffset(268, 86),
		Position = UDim2.new(1, -16, 0, 240),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.06,
		Visible = false,
		ZIndex = 5,
	})
	Theme.corner(quotaCard, 4)
	Theme.stroke(quotaCard, c.night, 1, 0.25)
	quotaTitle = Theme.text(quotaCard, {
		Size = UDim2.fromOffset(180, 12),
		Position = UDim2.fromOffset(14, 9),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.night,
		Text = "MALAM 01 · KUOTA",
		ZIndex = 6,
	})
	quotaValue = Theme.text(quotaCard, {
		Size = UDim2.fromOffset(120, 22),
		Position = UDim2.fromOffset(14, 24),
		Font = Theme.black,
		TextSize = 20,
		TextColor3 = c.text,
		Text = "0 / 8",
		ZIndex = 6,
	})
	quotaBar = Theme.bar(quotaCard, {
		Size = UDim2.new(1, -28, 0, 7),
		Position = UDim2.fromOffset(14, 52),
		Color = c.night,
		Value = 0,
	})
	quotaSub = Theme.text(quotaCard, {
		Size = UDim2.new(1, -28, 0, 12),
		Position = UDim2.fromOffset(14, 64),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "",
		ZIndex = 6,
	})
end

local function makeVitals()
	vitalsCard = Theme.frame(root, {
		Name = "Vitals",
		Size = UDim2.fromOffset(300, 158),
		Position = UDim2.new(0, 16, 1, -16),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.1,
		ZIndex = 5,
	})
	Theme.corner(vitalsCard, 4)
	Theme.stroke(vitalsCard, c.line, 1, 0.3)
	Theme.text(vitalsCard, {
		Size = UDim2.fromOffset(160, 12),
		Position = UDim2.fromOffset(14, 8),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "KONDISI TUBUH",
		ZIndex = 6,
	})
	tempLabel = Theme.text(vitalsCard, {
		Size = UDim2.fromOffset(80, 12),
		Position = UDim2.new(1, -94, 0, 8),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.dim,
		Text = "36.5 C",
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 6,
	})

	bars = {}
	local defs = {
		{ key = "health", label = "DARAH", color = c.blood, max = 100 },
		{ key = "hunger", label = "LAPAR", color = c.amber, max = 100 },
		{ key = "thirst", label = "HAUS", color = c.night, max = 100 },
		{ key = "stamina", label = "STAMINA", color = c.moss, max = 100 },
		{ key = "infection", label = "INFEKSI", color = c.violet, max = 100 },
	}
	for i, def in ipairs(defs) do
		local y = 26 + (i - 1) * 25
		Theme.text(vitalsCard, {
			Size = UDim2.fromOffset(80, 12),
			Position = UDim2.fromOffset(14, y),
			Font = Theme.mono,
			TextSize = 9,
			TextColor3 = c.dim,
			Text = def.label,
			ZIndex = 6,
		})
		local value = Theme.text(vitalsCard, {
			Size = UDim2.fromOffset(80, 12),
			Position = UDim2.new(1, -94, 0, y),
			Font = Theme.mono,
			TextSize = 9,
			TextColor3 = c.text,
			Text = "100",
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 6,
		})
		local bar = Theme.bar(vitalsCard, {
			Size = UDim2.new(1, -28, 0, 5),
			Position = UDim2.fromOffset(14, y + 12),
			Color = def.color,
			Value = 1,
		})
		bars[def.key] = { bar = bar, value = value, def = def }
	end
end

local function weaponShort(def)
	local name = string.upper(def.name or "?")
	if #name > 11 then
		name = string.sub(name, 1, 10) .. "."
	end
	return name
end

local function makeHotbar()
	hotbar = Theme.frame(root, {
		Name = "Hotbar",
		Size = UDim2.fromOffset(404, 68),
		Position = UDim2.new(0.5, 0, 1, -16),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		ZIndex = 5,
	})
	slots = {}
	for i = 1, 6 do
		local slot = Theme.frame(hotbar, {
			Name = "Slot" .. i,
			Size = UDim2.fromOffset(62, 62),
			Position = UDim2.fromOffset((i - 1) * 68, 0),
			BackgroundColor3 = c.panel,
			BackgroundTransparency = 0.12,
			Visible = false,
			ZIndex = 6,
		})
		Theme.corner(slot, 3)
		local stroke = Theme.stroke(slot, c.line, 1, 0.3)
		local num = Theme.text(slot, {
			Size = UDim2.fromOffset(20, 12),
			Position = UDim2.fromOffset(5, 3),
			Font = Theme.mono,
			TextSize = 9,
			TextColor3 = c.faint,
			Text = tostring(i),
			ZIndex = 7,
		})
		local name = Theme.text(slot, {
			Size = UDim2.new(1, -10, 0, 26),
			Position = UDim2.fromOffset(5, 22),
			Font = Theme.bold,
			TextSize = 10,
			TextColor3 = c.text,
			TextWrapped = true,
			Text = "",
			ZIndex = 7,
		})
		local ammo = Theme.text(slot, {
			Size = UDim2.new(1, -10, 0, 12),
			Position = UDim2.new(0, 5, 1, -15),
			Font = Theme.mono,
			TextSize = 9,
			TextColor3 = c.amber,
			Text = "",
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 7,
		})
		local dur = Theme.frame(slot, {
			Size = UDim2.new(1, -10, 0, 2),
			Position = UDim2.new(0, 5, 1, -3),
			BackgroundColor3 = c.moss,
			ZIndex = 7,
		})
		local btn = Theme.button(slot, {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			OnClick = function()
				local Net = require(script.Parent.Net)
				Net.send("Equip", { slot = i })
			end,
			ZIndex = 8,
		})
		btn.BackgroundTransparency = 1
		btn.Text = ""
		slots[i] = { frame = slot, stroke = stroke, num = num, name = name, ammo = ammo, dur = dur }
	end

	weaponName = Theme.text(root, {
		Size = UDim2.fromOffset(260, 18),
		Position = UDim2.new(0.5, -212, 1, -88),
		Font = Theme.bold,
		TextSize = 13,
		TextColor3 = c.text,
		Text = "",
		ZIndex = 6,
	})
	weaponAmmo = Theme.text(root, {
		Size = UDim2.fromOffset(160, 18),
		Position = UDim2.new(0.5, 52, 1, -88),
		Font = Theme.mono,
		TextSize = 13,
		TextColor3 = c.amber,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 6,
	})
end

local function makeCrosshair()
	crosshair = Theme.frame(root, {
		Name = "Crosshair",
		Size = UDim2.fromOffset(80, 80),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 8,
	})
	Theme.frame(crosshair, {
		Size = UDim2.fromOffset(2, 2),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = c.text,
		BackgroundTransparency = 0.15,
		ZIndex = 9,
	})
	crossTicks = {}
	for i = 1, 4 do
		local tick = Theme.frame(crosshair, {
			Size = i <= 2 and UDim2.fromOffset(1, 6) or UDim2.fromOffset(6, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = c.text,
			BackgroundTransparency = 0.2,
			ZIndex = 9,
		})
		crossTicks[i] = tick
	end
	hitTicks = {}
	for i = 1, 4 do
		local tick = Theme.frame(crosshair, {
			Size = UDim2.fromOffset(2, 8),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = c.blood,
			BackgroundTransparency = 1,
			Rotation = i <= 2 and 45 or -45,
			ZIndex = 9,
		})
		hitTicks[i] = tick
	end
end

local function makeNotifications()
	notifHolder = Theme.frame(root, {
		Name = "Notifications",
		Size = UDim2.fromOffset(340, 300),
		Position = UDim2.new(1, -16, 1, -16),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 12,
	})
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 5)
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = notifHolder
end

local function makeRadio()
	radioCard = Theme.frame(root, {
		Name = "Radio",
		Size = UDim2.fromOffset(620, 58),
		Position = UDim2.new(0.5, 0, 1, -160),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.12,
		Visible = false,
		ZIndex = 10,
	})
	Theme.corner(radioCard, 3)
	Theme.stroke(radioCard, c.cyan, 1, 0.55)
	Theme.frame(radioCard, {
		Size = UDim2.new(0, 3, 1, -14),
		Position = UDim2.fromOffset(0, 7),
		BackgroundColor3 = c.cyan,
		ZIndex = 11,
	})
	Theme.text(radioCard, {
		Size = UDim2.fromOffset(120, 12),
		Position = UDim2.fromOffset(14, 7),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.cyan,
		Text = "RADIO SARI",
		ZIndex = 11,
	})
	radioText = Theme.text(radioCard, {
		Size = UDim2.new(1, -28, 1, -24),
		Position = UDim2.fromOffset(14, 20),
		Font = Theme.font,
		TextSize = 12,
		TextColor3 = c.text,
		TextWrapped = true,
		Text = "",
		ZIndex = 11,
	})
end

local function makeDusk()
	duskCard = Theme.frame(root, {
		Name = "Dusk",
		Size = UDim2.fromOffset(460, 46),
		Position = UDim2.new(0.5, 0, 0, 112),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.08,
		Visible = false,
		ZIndex = 11,
	})
	Theme.corner(duskCard, 3)
	Theme.stroke(duskCard, c.amber, 1, 0.2)
	duskText = Theme.text(duskCard, {
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		Font = Theme.bold,
		TextSize = 14,
		TextColor3 = c.amber,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "",
		ZIndex = 12,
	})
end

local function makeDeath()
	deathOverlay = Theme.frame(root, {
		Name = "Death",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = c.ink,
		BackgroundTransparency = 0.12,
		Visible = false,
		ZIndex = 40,
	})
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(70, 8, 8), Color3.fromRGB(8, 6, 6))
	grad.Rotation = 90
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(0.5, 0.92),
		NumberSequenceKeypoint.new(1, 0.35),
	})
	grad.Parent = deathOverlay
	Theme.text(deathOverlay, {
		Size = UDim2.new(1, 0, 0, 64),
		Position = UDim2.new(0, 0, 0.5, -90),
		Font = Theme.black,
		TextSize = 52,
		TextColor3 = c.blood,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "KAMU MATI",
		ZIndex = 41,
	})
	Theme.text(deathOverlay, {
		Size = UDim2.new(1, 0, 0, 22),
		Position = UDim2.new(0, 0, 0.5, -24),
		Font = Theme.medium,
		TextSize = 14,
		TextColor3 = c.dim,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "Setengah isi tas jatuh di kantong jenazah. Kembali dan ambil.",
		ZIndex = 41,
	})
	deathCount = Theme.text(deathOverlay, {
		Size = UDim2.new(1, 0, 0, 40),
		Position = UDim2.new(0, 0, 0.5, 8),
		Font = Theme.mono,
		TextSize = 30,
		TextColor3 = c.text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "30",
		ZIndex = 41,
	})
	Theme.text(deathOverlay, {
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.new(0, 0, 0.5, 54),
		Font = Theme.mono,
		TextSize = 10,
		TextColor3 = c.faint,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "HARI TETAP BERJALAN",
		ZIndex = 41,
	})
end

local function makeDawn()
	dawnOverlay = Theme.frame(root, {
		Name = "Dawn",
		Size = UDim2.fromOffset(430, 196),
		Position = UDim2.fromScale(0.5, 0.36),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.04,
		Visible = false,
		ZIndex = 30,
	})
	Theme.corner(dawnOverlay, 4)
	Theme.stroke(dawnOverlay, c.amber, 1, 0.35)
	Theme.frame(dawnOverlay, {
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = c.amber,
		ZIndex = 31,
	})
	dawnTitle = Theme.text(dawnOverlay, {
		Size = UDim2.new(1, -32, 0, 26),
		Position = UDim2.fromOffset(16, 14),
		Font = Theme.black,
		TextSize = 20,
		TextColor3 = c.amber,
		Text = "FAJAR · HARI 02",
		ZIndex = 31,
	})
	dawnMult = Theme.text(dawnOverlay, {
		Size = UDim2.fromOffset(120, 46),
		Position = UDim2.new(1, -136, 0, 44),
		Font = Theme.black,
		TextSize = 38,
		TextColor3 = c.text,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "x1",
		ZIndex = 31,
	})
	Theme.text(dawnOverlay, {
		Size = UDim2.fromOffset(120, 12),
		Position = UDim2.new(1, -136, 0, 88),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "MULTIPLIER",
		ZIndex = 31,
	})
	dawnBody = Theme.text(dawnOverlay, {
		Size = UDim2.new(1, -170, 0, 84),
		Position = UDim2.fromOffset(16, 44),
		Font = Theme.font,
		TextSize = 11,
		TextColor3 = c.dim,
		TextWrapped = true,
		Text = "",
		ZIndex = 31,
	})
end

local function makeEnding()
	endingOverlay = Theme.frame(root, {
		Name = "Ending",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = c.ink,
		BackgroundTransparency = 0.04,
		Visible = false,
		ZIndex = 50,
	})
	endingTitle = Theme.text(endingOverlay, {
		Size = UDim2.new(1, 0, 0, 52),
		Position = UDim2.new(0, 0, 0.34, -40),
		Font = Theme.black,
		TextSize = 40,
		TextColor3 = c.amber,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "ENDING A",
		ZIndex = 51,
	})
	endingBody = Theme.text(endingOverlay, {
		Size = UDim2.fromOffset(620, 150),
		Position = UDim2.new(0.5, 0, 0.34, 24),
		AnchorPoint = Vector2.new(0.5, 0),
		Font = Theme.font,
		TextSize = 15,
		TextColor3 = c.text,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "",
		ZIndex = 51,
	})
	Theme.text(endingOverlay, {
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.new(0, 0, 1, -46),
		Font = Theme.mono,
		TextSize = 10,
		TextColor3 = c.faint,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "SULUR: 100 HARI DI HUTAN KELABU",
		ZIndex = 51,
	})
end

local function makeHelp()
	helpOverlay = Theme.frame(root, {
		Name = "Help",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = c.ink,
		BackgroundTransparency = 0.25,
		Visible = false,
		ZIndex = 35,
	})
	local panel, body = Theme.panel(helpOverlay, {
		Title = "KENDALI",
		Subtitle = "FORM 07-B · LAPANGAN",
		Size = UDim2.fromOffset(560, 430),
		OnClose = function()
			helpOverlay.Visible = false
		end,
	})
	panel.ZIndex = 36
	local lines = {
		{ "WASD", "Jalan" },
		{ "SHIFT", "Lari (stamina)" },
		{ "KLIK KIRI", "Tembak / ayun / panah" },
		{ "R", "Isi ulang senjata" },
		{ "1 - 6", "Ganti senjata" },
		{ "G", "Lempar Molotov / Granat" },
		{ "F", "Pakai Perban" },
		{ "V", "Pakai Penawar" },
		{ "TAB", "Tas" },
		{ "B", "Bangun" },
		{ "E", "Interaksi" },
		{ "H", "Bantuan" },
	}
	for i, line in ipairs(lines) do
		local y = 8 + (i - 1) * 26
		Theme.text(body, {
			Size = UDim2.fromOffset(120, 20),
			Position = UDim2.fromOffset(8, y),
			Font = Theme.mono,
			TextSize = 11,
			TextColor3 = c.amber,
			Text = line[1],
			ZIndex = 37,
		})
		Theme.text(body, {
			Size = UDim2.fromOffset(360, 20),
			Position = UDim2.fromOffset(140, y),
			Font = Theme.font,
			TextSize = 12,
			TextColor3 = c.text,
			Text = line[2],
			ZIndex = 37,
		})
	end
end

local function makeFlash()
	flashFrame = Theme.frame(root, {
		Name = "HurtFlash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = c.blood,
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	flashFrame.Active = false
end

local function makeTrack()
	trackHolder = Theme.frame(root, {
		Name = "Trackers",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
end

function HUD.init(playerGui)
	gui = Instance.new("ScreenGui")
	gui.Name = "SulurHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 10
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	root = Theme.frame(gui, {
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	local scale = Instance.new("UIScale")
	scale.Name = "Scale"
	scale.Parent = root

	local function fit()
		local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
		HUD.scale = math.clamp(viewport.Y / 1000, 0.72, 1.08)
		scale.Scale = HUD.scale
	end
	fit()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end

	makeFlash()
	makeTrack()
	makeTopBar()
	makeTutorial()
	makeObjectives()
	makeGenset()
	makeQuota()
	makeMission()
	makeVitals()
	makeHotbar()
	makeCrosshair()
	makeNotifications()
	makeRadio()
	makeDusk()
	makeDeath()
	makeDawn()
	makeEnding()
	makeHelp()

	damageFolder = Instance.new("Folder")
	damageFolder.Name = "SulurDamage"
	damageFolder.Parent = Workspace

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.H then
			helpOverlay.Visible = not helpOverlay.Visible
		end
	end)

	return gui
end

function HUD.gui()
	return gui
end

local function layoutLeft()
	if tutorialCard.Visible then
		objCard.Position = UDim2.fromOffset(16, 218)
	else
		objCard.Position = UDim2.fromOffset(16, 112)
	end
end

local function layoutRight()
	local y = 240
	if quotaCard.Visible then
		quotaCard.Position = UDim2.new(1, -16, 0, y)
		y += 96
	end
	missionCard.Position = UDim2.new(1, -16, 0, y)
end

function HUD.setState(s)
	if not s then return end
	HUD.state = s
	HUD.phase = s.phase or "Day"
	dayLabel.Text = string.format("%03d", s.day or 1)
	phaseLabel.Text, phaseLabel.TextColor3 = Theme.phase(s.phase)
	topSub.Text = s.bloodmoon and "BULAN DARAH MALAM INI" or ("MALAM KE-" .. string.format("%02d", s.nightIndex or 0))
	topSub.TextColor3 = s.bloodmoon and c.blood or c.faint
	for i, seg in ipairs(tallySegs) do
		local blockStart = (i - 1) * 10
		local fill = math.clamp(((s.day or 1) - blockStart) / 10, 0, 1)
		if fill >= 1 then
			seg.BackgroundColor3 = c.amber
			seg.BackgroundTransparency = 0
		elseif fill > 0 then
			seg.BackgroundColor3 = c.amberDim
			seg.BackgroundTransparency = 0.1
		else
			seg.BackgroundColor3 = c.panel3
			seg.BackgroundTransparency = 0.2
		end
	end
	if s.genset then HUD.setGenset(s.genset) end
	if s.objectives then HUD.setObjectives(s.objectives) end
	if s.quota and s.quota > 0 then
		HUD.setQuota({ killed = s.killed or 0, quota = s.quota })
	else
		quotaCard.Visible = false
		layoutRight()
	end
	if s.bloodmoon and s.phase == "Night" then
		quotaCard.BackgroundColor3 = Color3.fromRGB(36, 18, 18)
	else
		quotaCard.BackgroundColor3 = c.panel
	end
	layoutRight()
end

function HUD.setClock(data)
	if not data then return end
	if data.phase then
		HUD.phase = data.phase
		phaseLabel.Text, phaseLabel.TextColor3 = Theme.phase(data.phase)
	end
	if data.secondsLeft then
		HUD.timer = data.secondsLeft
		timerLabel.Text = Theme.clock(HUD.timer)
		local progress = 1 - math.clamp(HUD.timer / Config.Day.Length, 0, 1)
		dayFill.Size = UDim2.fromScale(progress, 1)
	end
end

function HUD.setGenset(g)
	if not g then return end
	HUD.genset = g
	gensetLevel.Text = "LV " .. (g.level or 1)
	local on = g.on and (g.hp or 0) > 0
	gensetState.Text = on and "MENYALA" or "PADAM"
	gensetState.TextColor3 = on and c.moss or c.blood
	gensetHp.set((g.hp or 0) / math.max(1, g.maxHp or 1), "HP " .. math.floor(g.hp or 0) .. "/" .. math.floor(g.maxHp or 1))
	gensetFuel.set((g.fuel or 0) / math.max(1, g.fuelMax or 1), "BBM " .. math.floor(g.fuel or 0) .. "/" .. math.floor(g.fuelMax or 1))
	local cfg = Config.Genset[g.level or 1]
	if cfg then
		gensetFoot.Text = "RADIUS " .. cfg.Range .. " · AMAN " .. cfg.SafeRadius
	end
end

function HUD.setQuota(q)
	if not q then return end
	local quota = q.quota or 0
	local killed = q.killed or 0
	quotaCard.Visible = quota > 0 and HUD.phase == "Night"
	quotaTitle.Text = "MALAM " .. string.format("%02d", (HUD.state and HUD.state.nightIndex) or 1) .. " · KUOTA"
	quotaValue.Text = killed .. " / " .. quota
	quotaBar.set(quota > 0 and killed / quota or 0)
	local left = math.max(0, quota - killed)
	quotaSub.Text = left > 0 and (left .. " MUSUH TERSISA") or "KUOTA SELESAI"
	layoutRight()
end

function HUD.setObjectives(list)
	for _, child in ipairs(objRows:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
	list = list or {}
	local height = 34
	for i, obj in ipairs(list) do
		local row = Theme.frame(objRows, {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			LayoutOrder = i,
			ZIndex = 6,
		})
		local box = Theme.frame(row, {
			Size = UDim2.fromOffset(10, 10),
			Position = UDim2.fromOffset(0, 5),
			BackgroundColor3 = obj.done and c.moss or c.panel3,
			ZIndex = 7,
		})
		Theme.stroke(box, obj.done and c.moss or c.line, 1, 0.2)
		Theme.text(row, {
			Size = UDim2.new(1, -18, 0, 20),
			Position = UDim2.fromOffset(18, 0),
			Font = Theme.font,
			TextSize = 11,
			TextColor3 = obj.done and c.faint or c.text,
			Text = obj.text or "",
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
		})
		Theme.text(row, {
			Size = UDim2.fromOffset(50, 20),
			Position = UDim2.new(1, -50, 0, 0),
			Font = Theme.mono,
			TextSize = 9,
			TextColor3 = obj.done and c.moss or c.faint,
			Text = (obj.progress or 0) .. "/" .. (obj.goal or 1),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 7,
		})
		height += 24
	end
	objCard.Size = UDim2.fromOffset(304, height)
end

function HUD.setMission(m)
	if not m then return end
	HUD.mission = m
	missionStep.Text = "MISI " .. string.format("%02d", m.index or 1) .. " / " .. string.format("%02d", #(m.steps or {}) )
	missionTitle.Text = m.title or ""
	missionText.Text = m.text or ""
	local p = m.progress or {}
	local vaultCount = 0
	for i = 1, 7 do
		if p.vaults and p.vaults[i] then vaultCount += 1 end
	end
	local bits = { "BRANKAS " .. vaultCount .. "/7" }
	if p.fragments then table.insert(bits, "FRAGMEN " .. p.fragments .. "/3") end
	if p.beacon then table.insert(bits, "MERCUSUAR ON") end
	missionProgress.Text = table.concat(bits, " · ")
end

function HUD.setProfile(p)
	if not p then return end
	HUD.profile = p
	local weapons = p.weapons or {}
	for i, slot in ipairs(slots) do
		local w = weapons[i]
		if w then
			local def = Data.Weapons[w.id]
			slot.frame.Visible = true
			slot.name.Text = def and weaponShort(def) or string.upper(w.id)
			if def and def.kind == "melee" then
				slot.ammo.Text = math.floor(w.durability or 100) .. "%"
				slot.dur.Visible = true
				slot.dur.Size = UDim2.new(math.clamp((w.durability or 100) / 100, 0, 1), -10, 0, 2)
				slot.dur.BackgroundColor3 = (w.durability or 100) > 30 and c.moss or c.blood
			else
				slot.ammo.Text = tostring(w.mag or 0)
				slot.dur.Visible = false
			end
			local selected = i == (p.equipped or 1)
			slot.stroke.Color = selected and c.amber or c.line
			slot.stroke.Thickness = selected and 2 or 1
			slot.stroke.Transparency = selected and 0 or 0.3
			slot.frame.BackgroundColor3 = selected and c.panel3 or c.panel
			slot.frame.Position = UDim2.fromOffset((i - 1) * 68, selected and -4 or 0)
			slot.name.TextColor3 = selected and c.amber or c.text
		else
			slot.frame.Visible = false
		end
	end
	local w = weapons[p.equipped or 1]
	if w then
		local def = Data.Weapons[w.id]
		weaponName.Text = def and string.upper(def.name) or string.upper(w.id)
		if def and def.kind == "melee" then
			weaponAmmo.Text = "DURABILITY " .. math.floor(w.durability or 100) .. "%"
		else
			local reserve = def and def.ammo and (p.inventory and p.inventory[def.ammo]) or 0
			weaponAmmo.Text = tostring(w.mag or 0) .. " / " .. tostring(reserve)
		end
	else
		weaponName.Text = "TIDAK ADA SENJATA"
		weaponAmmo.Text = ""
	end
end

function HUD.setVitals(v)
	if not v then return end
	HUD.vitals = v
	local health = math.max(0, v.health or 0)
	bars.health.bar.set(health / math.max(1, v.maxHealth or 100))
	bars.health.value.Text = math.floor(health) .. "/" .. math.floor(v.maxHealth or 100)
	bars.hunger.bar.set((v.hunger or 0) / 100)
	bars.hunger.value.Text = tostring(math.floor(v.hunger or 0))
	bars.thirst.bar.set((v.thirst or 0) / 100)
	bars.thirst.value.Text = tostring(math.floor(v.thirst or 0))
	bars.stamina.bar.set((v.stamina or 0) / 100)
	bars.stamina.value.Text = tostring(math.floor(v.stamina or 0))
	bars.infection.bar.set((v.infection or 0) / 100)
	bars.infection.value.Text = tostring(math.floor(v.infection or 0))
	bars.infection.bar.setColor((v.infection or 0) > 60 and c.blood or c.violet)
	tempLabel.Text = string.format("%.1f C", v.temperature or 36.5)
	if (v.health or 0) <= 0 then
		crosshair.Visible = false
	else
		crosshair.Visible = true
	end
end

function HUD.setTutorial(data)
	if not data then return end
	if data.done then
		tutorialCard.Visible = false
		layoutLeft()
		return
	end
	tutorialCard.Visible = true
	tutorialStep.Text = string.format("%02d/%02d", data.step or 1, data.total or 6)
	tutorialText.Text = data.text or ""
	tutorialHint.Text = data.hint or ""
	layoutLeft()
end

local NOTIF_COLORS = {
	loot = c.moss,
	warn = c.amber,
	danger = c.blood,
	levelup = c.cyan,
	craft = c.cyan,
	objective = c.amber,
	day = c.amber,
	night = c.night,
	build = c.moss,
	info = c.dim,
}

function HUD.notify(data)
	if not data or not data.text then return end
	HUD.notifOrder += 1
	local text = tostring(data.text)
	local color = NOTIF_COLORS[data.kind or "info"] or c.dim
	local height = 28 + math.ceil(#text / 42) * 14
	local card = Theme.frame(notifHolder, {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = c.panel,
		BackgroundTransparency = 0.08,
		LayoutOrder = HUD.notifOrder,
		ZIndex = 13,
	})
	Theme.corner(card, 3)
	Theme.stroke(card, color, 1, 0.55)
	Theme.frame(card, {
		Size = UDim2.new(0, 3, 1, -10),
		Position = UDim2.fromOffset(0, 5),
		BackgroundColor3 = color,
		ZIndex = 14,
	})
	Theme.text(card, {
		Size = UDim2.new(1, -22, 1, -8),
		Position = UDim2.fromOffset(12, 4),
		Font = Theme.font,
		TextSize = 11,
		TextColor3 = c.text,
		TextWrapped = true,
		Text = text,
		ZIndex = 14,
	})
	card.BackgroundTransparency = 0.4
	TweenService:Create(card, TweenInfo.new(0.2), { BackgroundTransparency = 0.08 }):Play()
	task.delay(5.5, function()
		if not card.Parent then return end
		TweenService:Create(card, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
		task.wait(0.5)
		card:Destroy()
	end)
	local count = 0
	for _, child in ipairs(notifHolder:GetChildren()) do
		if child:IsA("Frame") then count += 1 end
	end
	if count > 6 then
		local oldest = nil
		for _, child in ipairs(notifHolder:GetChildren()) do
			if child:IsA("Frame") and (not oldest or child.LayoutOrder < oldest.LayoutOrder) then
				oldest = child
			end
		end
		if oldest then oldest:Destroy() end
	end
end

function HUD.radio(data)
	if not data or not data.text then return end
	radioText.Text = data.text
	radioCard.Visible = true
	radioToken = (radioToken or 0) + 1
	local token = radioToken
	task.delay(9, function()
		if radioToken == token then
			radioCard.Visible = false
		end
	end)
end

function HUD.dusk(data)
	duskCard.Visible = true
	HUD.duskUntil = os.clock() + (data and data.seconds or 30)
	duskText.Text = "SENJA · " .. string.format("%02d", data and data.seconds or 30) .. " DETIK KE MALAM"
end

function HUD.dawn(data)
	if not data then return end
	HUD.duskUntil = 0
	duskCard.Visible = false
	quotaCard.Visible = false
	layoutRight()
	dawnTitle.Text = "FAJAR · HARI " .. string.format("%03d", data.day or 1)
	dawnMult.Text = "x" .. (data.multiplier or 1)
	local lines = {
		"Objektif selesai dan mesin hari menaikkan multiplier.",
		data.bloodmoon and "PERINGATAN: BULAN DARAH MALAM INI. KUOTA x2." or "Malam ini normal. Siapkan pertahanan.",
	}
	dawnBody.Text = table.concat(lines, "\n")
	dawnBody.TextColor3 = data.bloodmoon and c.blood or c.dim
	dawnOverlay.Visible = true
	dawnOverlay.BackgroundTransparency = 0.4
	TweenService:Create(dawnOverlay, TweenInfo.new(0.35), { BackgroundTransparency = 0.04 }):Play()
	HUD.dawnToken += 1
	local token = HUD.dawnToken
	task.delay(7, function()
		if HUD.dawnToken == token then
			dawnOverlay.Visible = false
		end
	end)
end

function HUD.died(data)
	deathOverlay.Visible = true
	HUD.deathUntil = os.clock() + ((data and data.respawn) or 30)
	deathCount.Text = tostring(math.floor((data and data.respawn) or 30))
	crosshair.Visible = false
end

function HUD.hideDeath()
	deathOverlay.Visible = false
	crosshair.Visible = true
end

function HUD.ending(data)
	endingOverlay.Visible = true
	endingTitle.Text = "ENDING " .. string.upper(data.ending or "?")
	endingBody.Text = data.text or ""
end

function HUD.damage(data)
	if not data or not data.position then return end
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.CFrame = CFrame.new(data.position + Vector3.new(math.random(-8, 8) / 10, 1.6, math.random(-8, 8) / 10))
	part.Parent = damageFolder

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(120, 40)
	billboard.AlwaysOnTop = true
	billboard.StudsOffset = Vector3.new(0, 0, 0)
	billboard.Parent = part
	local label = Theme.text(billboard, {
		Size = UDim2.fromScale(1, 1),
		Font = Theme.black,
		TextSize = data.crit and 26 or 19,
		TextColor3 = data.crit and c.amber or (data.lethal and c.blood or c.text),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.35,
		TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		Text = (data.crit and "KRITIS " or "") .. "-" .. tostring(math.floor(data.amount or 0)),
	})
	label.Parent = billboard
	TweenService:Create(part, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = part.CFrame * CFrame.new(0, 4, 0),
	}):Play()
	TweenService:Create(label, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.35), {
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	task.delay(1.1, function()
		if part.Parent then part:Destroy() end
	end)
end

function HUD.hitmark(data)
	for _, tick in ipairs(hitTicks) do
		tick.BackgroundTransparency = 0
		tick.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, 0)
		tick.Size = UDim2.fromOffset(2, 10)
	end
	for i, tick in ipairs(hitTicks) do
		local offset
		if i == 1 then offset = UDim2.fromOffset(8, -8)
		elseif i == 2 then offset = UDim2.fromOffset(-8, -8)
		elseif i == 3 then offset = UDim2.fromOffset(8, 8)
		else offset = UDim2.fromOffset(-8, 8) end
		tick.Position = UDim2.fromScale(0.5, 0.5) + offset
	end
	task.delay(0.18, function()
		for _, tick in ipairs(hitTicks) do
			tick.BackgroundTransparency = 1
		end
	end)
end

function HUD.flash()
	flashFrame.BackgroundTransparency = 0.82
	TweenService:Create(flashFrame, TweenInfo.new(0.55), { BackgroundTransparency = 1 }):Play()
end

function HUD.setSpread(value)
	HUD.targetSpread = math.clamp(value or 10, 5, 40)
end

function HUD.track(positions)
	for _, item in ipairs(HUD.trackParts) do
		item.frame.Visible = false
	end
	if not positions then return end
	for i, pos in ipairs(positions) do
		if i > 5 then break end
		local item = HUD.trackParts[i]
		if not item then
			local frame = Theme.frame(trackHolder, {
				Size = UDim2.fromOffset(54, 30),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 4,
			})
			local arrow = Theme.text(frame, {
				Size = UDim2.fromOffset(16, 16),
				Position = UDim2.fromOffset(19, 0),
				Font = Theme.bold,
				TextSize = 14,
				TextColor3 = c.blood,
				Text = "+",
				ZIndex = 5,
			})
			local label = Theme.text(frame, {
				Size = UDim2.fromOffset(54, 12),
				Position = UDim2.fromOffset(0, 16),
				Font = Theme.mono,
				TextSize = 9,
				TextColor3 = c.blood,
				TextXAlignment = Enum.TextXAlignment.Center,
				Text = "",
				ZIndex = 5,
			})
			item = { frame = frame, arrow = arrow, label = label }
			HUD.trackParts[i] = item
		end
		item.frame.Visible = true
		item.position = pos
	end
end

function HUD.updateTrackers()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local viewport = camera.ViewportSize
	local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
	local scale = HUD.scale or 1
	for _, item in ipairs(HUD.trackParts) do
		if item.frame.Visible and item.position then
			local point, onScreen = camera:WorldToViewportPoint(item.position + Vector3.new(0, 2, 0))
			local pos = Vector2.new(point.X, point.Y)
			local behind = point.Z <= 0
			local dx = pos.X - center.X
			local dy = pos.Y - center.Y
			if behind then
				dx = -dx
				dy = -dy
			end
			if math.abs(dx) < 0.01 and math.abs(dy) < 0.01 then dy = -1 end
			local distance = (item.position - camera.CFrame.Position).Magnitude
			item.label.Text = math.floor(distance) .. "m"
			if onScreen and not behind then
				item.frame.Position = UDim2.fromOffset((pos.X - 27) / scale, (pos.Y - 15) / scale)
				item.arrow.Rotation = 0
				item.arrow.Text = "O"
			else
				local angle = math.atan2(dx, -dy)
				local radiusX = viewport.X / 2 - 70
				local radiusY = viewport.Y / 2 - 70
				local nx = math.sin(angle)
				local ny = -math.cos(angle)
				local px = center.X + nx * radiusX
				local py = center.Y + ny * radiusY
				item.frame.Position = UDim2.fromOffset((px - 27) / scale, (py - 15) / scale)
				item.arrow.Rotation = math.deg(angle)
				item.arrow.Text = "+"
			end
		end
	end
end

function HUD.step(dt)
	if HUD.phase == "Day" then
		HUD.timer = math.max(0, HUD.timer - dt)
		timerLabel.Text = Theme.clock(HUD.timer)
		local progress = 1 - math.clamp(HUD.timer / Config.Day.Length, 0, 1)
		dayFill.Size = UDim2.fromScale(progress, 1)
	elseif HUD.phase == "Night" then
		timerLabel.Text = "MALAM"
	end

	HUD.spread += (HUD.targetSpread - HUD.spread) * math.min(1, dt * 10)
	local d = HUD.spread
	for i, tick in ipairs(crossTicks) do
		local offset
		if i == 1 then offset = UDim2.fromOffset(0, -d)
		elseif i == 2 then offset = UDim2.fromOffset(0, d)
		elseif i == 3 then offset = UDim2.fromOffset(-d, 0)
		else offset = UDim2.fromOffset(d, 0) end
		tick.Position = UDim2.fromScale(0.5, 0.5) + offset
	end

	if HUD.duskUntil > 0 then
		local left = HUD.duskUntil - os.clock()
		if left <= 0 then
			duskCard.Visible = false
			HUD.duskUntil = 0
		else
			duskText.Text = "SENJA · " .. string.format("%02d", math.ceil(left)) .. " DETIK KE MALAM"
		end
	end

	if deathOverlay.Visible then
		local left = math.max(0, HUD.deathUntil - os.clock())
		deathCount.Text = tostring(math.ceil(left))
	end

	HUD.updateTrackers()
end

return HUD
