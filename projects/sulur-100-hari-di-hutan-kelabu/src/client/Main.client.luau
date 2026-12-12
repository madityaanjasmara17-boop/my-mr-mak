-- SULUR client bootstrap: HUD, panels, weapons, build mode, remotes.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("SulurShared")
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)

local Net = require(script.Parent.Net)
local Theme = require(script.Parent.Theme)
local HUD = require(script.Parent.HUD)
local Panels = require(script.Parent.Panels)
local Viewmodel = require(script.Parent.Viewmodel)
local Weapons = require(script.Parent.Weapons)
local BuildMode = require(script.Parent.BuildMode)

-- ------------------------------------------------------------------ setup
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
	StarterGui:SetCore("TopbarEnabled", false)
end)

HUD.init(playerGui)
Panels.init(playerGui)
BuildMode.init(playerGui)
Viewmodel.init()
Weapons.init()

local function lockMouse()
	if Panels.isOpen() then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	else
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		UserInputService.MouseIconEnabled = false
	end
end

local function firstPerson()
	player.CameraMinZoomDistance = 0.5
	player.CameraMaxZoomDistance = 0.5
end

Panels.onChanged = function(open)
	if open then
		Weapons.setInputEnabled(false)
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	else
		Weapons.setInputEnabled(true)
		if not BuildMode.active then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			UserInputService.MouseIconEnabled = false
		end
	end
end

Panels.onBuildSelect = function(itemId)
	BuildMode.enter(itemId)
	Weapons.setBuildMode(true)
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	UserInputService.MouseIconEnabled = false
end

BuildMode.onExit = function()
	Weapons.setBuildMode(false)
	lockMouse()
end

-- ------------------------------------------------------------------ title card
local function titleCard()
	local gui = Instance.new("ScreenGui")
	gui.Name = "SulurTitle"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 60
	gui.Parent = playerGui

	local frame = Theme.frame(gui, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.c.ink,
		BackgroundTransparency = 0,
	})
	local title = Theme.text(frame, {
		Size = UDim2.new(1, 0, 0, 60),
		Position = UDim2.new(0, 0, 0.44, -30),
		Font = Theme.black,
		TextSize = 54,
		TextColor3 = Theme.c.amber,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "SULUR",
	})
	local sub = Theme.text(frame, {
		Size = UDim2.new(1, 0, 0, 20),
		Position = UDim2.new(0, 0, 0.44, 30),
		Font = Theme.mono,
		TextSize = 12,
		TextColor3 = Theme.c.dim,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "100 HARI DI HUTAN KELABU",
	})
	local hint = Theme.text(frame, {
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 1, -60),
		Font = Theme.mono,
		TextSize = 10,
		TextColor3 = Theme.c.faint,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "TEKAN H UNTUK KENDALI",
	})
	task.delay(4, function()
		TweenService:Create(frame, TweenInfo.new(1.4), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(title, TweenInfo.new(1.2), { TextTransparency = 1 }):Play()
		TweenService:Create(sub, TweenInfo.new(1.2), { TextTransparency = 1 }):Play()
		TweenService:Create(hint, TweenInfo.new(1.2), { TextTransparency = 1 }):Play()
		task.wait(1.5)
		gui:Destroy()
	end)
end

-- ------------------------------------------------------------------ remotes
Net.on("State", function(state)
	HUD.setState(state)
	Panels.setState(state)
	if state.genset then
		HUD.setGenset(state.genset)
		Panels.updateGenset(state.genset)
	end
end)

Net.on("Clock", function(data)
	HUD.setClock(data)
end)

Net.on("Profile", function(p)
	Weapons.setProfile(p)
	Panels.setProfile(p)
	HUD.setProfile(p)
end)

Net.on("Vitals", function(v)
	HUD.setVitals(v)
	if (v.health or 0) <= 0 then
		Weapons.setDead(true)
	end
end)

Net.on("Genset", function(g)
	HUD.setGenset(g)
	Panels.updateGenset(g)
end)

Net.on("Quota", function(q)
	HUD.setQuota(q)
	if HUD.state then
		HUD.state.killed = q.killed
		HUD.state.quota = q.quota
	end
end)

Net.on("Objectives", function(list)
	HUD.setObjectives(list)
	if HUD.state then HUD.state.objectives = list end
end)

Net.on("Tutorial", function(data)
	HUD.setTutorial(data)
end)

Net.on("Mission", function(m)
	HUD.setMission(m)
	Panels.setMission(m)
end)

Net.on("CraftList", function(list)
	Panels.setCraftList(list)
end)

Net.on("OpenPanel", function(data)
	if data and data.panel then
		if data.panel == "genset" or data.panel == "craft" or data.panel == "class" or data.panel == "terminal" then
			Panels.open(data.panel)
		end
	end
end)

Net.on("Notify", function(data)
	HUD.notify(data)
end)

Net.on("Radio", function(data)
	HUD.radio(data)
end)

Net.on("Dawn", function(data)
	HUD.dawn(data)
end)

Net.on("Dusk", function(data)
	HUD.dusk(data)
end)

Net.on("Wave", function(data)
	HUD.notify({ text = "Gelombang " .. (data.wave or 1) .. " · " .. (data.spawned or 0) .. "/" .. (data.quota or 0) .. " musuh", kind = "night" })
end)

Net.on("LevelUp", function(data)
	HUD.notify({ text = "SEKTOR TERBUKA · GENSET LV" .. (data.level or 1) .. " · RADIUS " .. (data.radius or 600), kind = "levelup" })
end)

Net.on("Damage", function(data)
	HUD.damage(data)
	if data.crit then HUD.hitmark(data) end
end)

Net.on("Shot", function(data)
	if (data.hits or 0) > 0 then HUD.hitmark(data) end
end)

Net.on("MeleeSwing", function(data)
	if data.hit then HUD.hitmark(data) end
end)

Net.on("Reloaded", function(data)
	HUD.notify({ text = "Isi ulang selesai · " .. tostring(data.mag or 0) .. " peluru", kind = "info" })
end)

Net.on("DryFire", function()
	HUD.notify({ text = "Senjata kosong. Tekan R untuk isi ulang.", kind = "warn" })
end)

Net.on("Hurt", function(data)
	HUD.flash()
end)

Net.on("Died", function(data)
	HUD.died(data)
	Weapons.setDead(true)
	Panels.close()
end)

Net.on("Ending", function(data)
	HUD.ending(data)
end)

Net.on("ReadNote", function(data)
	Panels.note(data)
end)

Net.on("AdminReply", function(data)
	Panels.adminReply(data)
end)

Net.on("Track", function(data)
	HUD.track(data and data.list or {})
end)

-- ------------------------------------------------------------------ input
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.Tab then
		if BuildMode.active then BuildMode.cancel() end
		Panels.toggle("inventory")
	elseif input.KeyCode == Enum.KeyCode.B then
		if BuildMode.active then
			BuildMode.cancel()
		elseif Panels.isOpen() then
			Panels.close()
		else
			Panels.open("build")
		end
	elseif input.KeyCode == Enum.KeyCode.Escape then
		if Panels.isOpen() then
			Panels.close()
		elseif BuildMode.active then
			BuildMode.cancel()
		end
	elseif input.KeyCode == Enum.KeyCode.F8 then
		if RunService:IsStudio() then
			if Panels.isOpen() then Panels.close() else Panels.adminPanel() end
		end
	elseif input.KeyCode == Enum.KeyCode.X then
		if BuildMode.active then BuildMode.cancel() end
	end
end)

-- ------------------------------------------------------------------ lifecycle
local function onCharacter(char)
	HUD.hideDeath()
	Weapons.setDead(false)
	firstPerson()
	task.delay(0.25, function()
		lockMouse()
		Net.send("RequestState")
	end)
end

player.CharacterAdded:Connect(onCharacter)
if player.Character then onCharacter(player.Character) end
firstPerson()
lockMouse()
Net.send("RequestState")
titleCard()

task.delay(6, function()
	HUD.notify({ text = "Tekan H untuk daftar kendali. Tutorial ada di kiri layar.", kind = "info" })
end)

print("[SULUR] client ready")
