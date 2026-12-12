--!strict
--[[
	InunakiLoading.client.luau
	Target: ReplicatedFirst.InunakiLoading
	Place 2: Pos Jaga: Terowongan Inunaki — Kompleks Terowongan Lama Inunaki

	Atmospheric custom loading screen with industrial 1988 guard-post aesthetic:
	- Removes default Roblox loading screen immediately
	- Displays custom teleport loading art from ReplicatedStorage.InunakiShared.AssetIds.Images (safe ID guard)
	- Runs ContentProvider:PreloadAsync() on P2 image/audio assets
	- Waits for ReplicatedStorage.InunakiShared.Remotes.GetInitialState handshake (with safe timeout)
	- Smooth fade-out reveal into Place 2 gameplay / CS-01
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")

pcall(function()
	ReplicatedFirst:RemoveDefaultLoadingScreen()
end)

-- Cleanly dismiss any arriving Place 1 TeleportGui so there is never a duplicate loading overlay
pcall(function()
	local arrivingGui = TeleportService:GetArrivingTeleportGui()
	if arrivingGui then
		arrivingGui:Destroy()
	end
end)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Industrial 1988 Guard-Post Palette
local COLORS = {
	Void = Color3.fromRGB(10, 11, 13),
	SteelDark = Color3.fromRGB(18, 20, 23),
	SteelEdge = Color3.fromRGB(48, 44, 38),
	Amber = Color3.fromRGB(234, 174, 72),
	AmberBright = Color3.fromRGB(252, 208, 112),
	AmberMuted = Color3.fromRGB(146, 108, 50),
	Ivory = Color3.fromRGB(242, 236, 222),
	Ash = Color3.fromRGB(178, 172, 160),
	Muted = Color3.fromRGB(132, 127, 118),
	Track = Color3.fromRGB(28, 30, 34),
}

local TIPS: { string } = {
	"TIPS: Tekan [H] kapan saja untuk mengaktifkan kompas emas bantuan objektif (100% GRATIS).",
	"TIPS: Matikan senter [F] dan jongkok [C] di dalam loker saat mendengar langkah berat di koridor.",
	"TIPS: Semua kode brankas dan tuas memiliki petunjuk fisik di buku catatan serta cetak biru 1988.",
	"TIPS: Jangan angkat telepon darurat R07 di Hari 4 sebelum membawa Kartu Verifikasi SOS dari Ruang Arsip R11.",
	"TIPS: Buka menu Pengaturan [Tab] untuk mengaktifkan Comfort Mode (kurangi kilatan) dan atur volume.",
}

local function isValidAssetId(id: any): boolean
	if type(id) ~= "string" then
		return false
	end
	if id == "" or id == "rbxassetid://0" then
		return false
	end
	return string.match(id, "^rbxassetid://%d+$") ~= nil
end

local function createCorner(parent: Instance, radiusPx: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radiusPx)
	c.Parent = parent
end

local function createStroke(parent: Instance, color: Color3, thickness: number, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

-- Build Loading ScreenGui immediately (zero waiting for server!)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "InunakiLoadingGui"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 1000
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local root = Instance.new("CanvasGroup")
root.Name = "LoadingRoot"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = COLORS.Void
root.BorderSizePixel = 0
root.GroupTransparency = 0
root.Parent = screenGui

local DEFAULT_LOADING_IMAGE = "rbxassetid://95652974392002" -- AssetIds.Images.TeleportLoadingScreen

-- Fullscreen background image (renders immediately, upgraded if AssetIds overrides it)
local bgImage = Instance.new("ImageLabel")
bgImage.Name = "BackdropArt"
bgImage.Size = UDim2.fromScale(1, 1)
bgImage.BackgroundColor3 = COLORS.Void
bgImage.BackgroundTransparency = 0
bgImage.ScaleType = Enum.ScaleType.Crop
bgImage.Image = DEFAULT_LOADING_IMAGE
bgImage.ImageTransparency = 0.08
bgImage.ZIndex = 1
bgImage.Parent = root

-- Atmospheric tunnel ceiling sodium glow fallback (looks intentional even before texture arrives)
local atmosphereOverlay = Instance.new("Frame")
atmosphereOverlay.Name = "AtmosphereGradient"
atmosphereOverlay.Size = UDim2.fromScale(1, 1)
atmosphereOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- Required white base for UIGradient!
atmosphereOverlay.BorderSizePixel = 0
atmosphereOverlay.ZIndex = 2
atmosphereOverlay.Parent = root

local atmoGrad = Instance.new("UIGradient")
atmoGrad.Rotation = 90
atmoGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(16, 15, 13)),
	ColorSequenceKeypoint.new(0.42, Color3.fromRGB(24, 20, 15)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(12, 13, 15)),
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(8, 9, 11)),
})
atmoGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0.0, 0.38),
	NumberSequenceKeypoint.new(0.55, 0.58),
	NumberSequenceKeypoint.new(0.80, 0.14),
	NumberSequenceKeypoint.new(1.0, 0.04),
})
atmoGrad.Parent = atmosphereOverlay

-- Subtle top-left dispatch stamp
local topBadge = Instance.new("Frame")
topBadge.Name = "DispatchBadge"
topBadge.AnchorPoint = Vector2.new(0, 0)
topBadge.Position = UDim2.new(0, 28, 0, 26)
topBadge.Size = UDim2.new(0, 310, 0, 32)
topBadge.BackgroundColor3 = COLORS.SteelDark
topBadge.BackgroundTransparency = 0.18
topBadge.BorderSizePixel = 0
topBadge.ZIndex = 4
topBadge.Parent = root
createCorner(topBadge, 4)
createStroke(topBadge, COLORS.AmberMuted, 1, 0.3)

local badgeDot = Instance.new("Frame")
badgeDot.AnchorPoint = Vector2.new(0, 0.5)
badgeDot.Position = UDim2.new(0, 12, 0.5, 0)
badgeDot.Size = UDim2.fromOffset(8, 8)
badgeDot.BackgroundColor3 = COLORS.Amber
badgeDot.BorderSizePixel = 0
badgeDot.Parent = topBadge
createCorner(badgeDot, 4)

local badgeLabel = Instance.new("TextLabel")
badgeLabel.BackgroundTransparency = 1
badgeLabel.Position = UDim2.new(0, 28, 0, 0)
badgeLabel.Size = UDim2.new(1, -36, 1, 0)
badgeLabel.Font = Enum.Font.RobotoMono
badgeLabel.Text = "SERVER PRIVAT • SEKTOR A–E (460×360)"
badgeLabel.TextColor3 = COLORS.Ash
badgeLabel.TextSize = 12
badgeLabel.TextXAlignment = Enum.TextXAlignment.Left
badgeLabel.Parent = topBadge

-- Bottom cinematic title & progress band (matching p1_12_ui_teleport_loading.jpg)
local bottomBand = Instance.new("Frame")
bottomBand.Name = "BottomBand"
bottomBand.AnchorPoint = Vector2.new(0.5, 1)
bottomBand.Position = UDim2.new(0.5, 0, 1, -34)
bottomBand.Size = UDim2.new(0.86, 0, 0, 186)
bottomBand.BackgroundTransparency = 1
bottomBand.ZIndex = 5
bottomBand.Parent = root

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(860, 200)
sizeConstraint.MinSize = Vector2.new(300, 160)
sizeConstraint.Parent = bottomBand

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.BackgroundTransparency = 1
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.Size = UDim2.new(1, 0, 0, 48)
titleLabel.Font = Enum.Font.Oswald
titleLabel.Text = "POS JAGA: TEROWONGAN INUNAKI"
titleLabel.TextColor3 = COLORS.AmberBright
titleLabel.TextScaled = true
titleLabel.TextXAlignment = Enum.TextXAlignment.Center
titleLabel.ZIndex = 6
titleLabel.Parent = bottomBand

local titleConstraint = Instance.new("UITextSizeConstraint")
titleConstraint.MaxTextSize = 44
titleConstraint.MinTextSize = 22
titleConstraint.Parent = titleLabel

local titleShadow = Instance.new("UIStroke")
titleShadow.Color = Color3.fromRGB(0, 0, 0)
titleShadow.Thickness = 2
titleShadow.Transparency = 0.25
titleShadow.Parent = titleLabel

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Name = "Subtitle"
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Position = UDim2.new(0, 0, 0, 52)
subtitleLabel.Size = UDim2.new(1, 0, 0, 24)
subtitleLabel.Font = Enum.Font.GothamBold
subtitleLabel.Text = "MEMASUKI SERVER PRIVAT: KOMPLEKS TEROWONGAN LAMA INUNAKI — HARI 1"
subtitleLabel.TextColor3 = COLORS.Ivory
subtitleLabel.TextScaled = true
subtitleLabel.TextXAlignment = Enum.TextXAlignment.Center
subtitleLabel.ZIndex = 6
subtitleLabel.Parent = bottomBand

local subConstraint = Instance.new("UITextSizeConstraint")
subConstraint.MaxTextSize = 15
subConstraint.MinTextSize = 11
subConstraint.Parent = subtitleLabel

-- Progress status row
local statusRow = Instance.new("Frame")
statusRow.Name = "StatusRow"
statusRow.BackgroundTransparency = 1
statusRow.Position = UDim2.new(0, 0, 0, 88)
statusRow.Size = UDim2.new(1, 0, 0, 20)
statusRow.ZIndex = 6
statusRow.Parent = bottomBand

local statusLeft = Instance.new("TextLabel")
statusLeft.BackgroundTransparency = 1
statusLeft.Size = UDim2.new(0.7, -6, 1, 0)
statusLeft.Font = Enum.Font.RobotoMono
statusLeft.Text = "MEMPERSIAPKAN KOMPLEKS TEROWONGAN..."
statusLeft.TextColor3 = COLORS.Ash
statusLeft.TextSize = 13
statusLeft.TextTruncate = Enum.TextTruncate.AtEnd
statusLeft.TextXAlignment = Enum.TextXAlignment.Left
statusLeft.Parent = statusRow

local percentLabel = Instance.new("TextLabel")
percentLabel.BackgroundTransparency = 1
percentLabel.AnchorPoint = Vector2.new(1, 0)
percentLabel.Position = UDim2.new(1, 0, 0, 0)
percentLabel.Size = UDim2.new(0.3, 0, 1, 0)
percentLabel.Font = Enum.Font.RobotoMono
percentLabel.Text = "MEMUAT: 0%"
percentLabel.TextColor3 = COLORS.AmberBright
percentLabel.TextSize = 13
percentLabel.TextXAlignment = Enum.TextXAlignment.Right
percentLabel.Parent = statusRow

-- Progress Bar Track + Amber Gradient Fill
local barTrack = Instance.new("Frame")
barTrack.Name = "ProgressTrack"
barTrack.Position = UDim2.new(0, 0, 0, 114)
barTrack.Size = UDim2.new(1, 0, 0, 14)
barTrack.BackgroundColor3 = COLORS.Track
barTrack.BorderSizePixel = 0
barTrack.ClipsDescendants = true
barTrack.ZIndex = 6
barTrack.Parent = bottomBand
createCorner(barTrack, 3)
createStroke(barTrack, COLORS.AmberMuted, 1.5, 0.15)

local barFill = Instance.new("Frame")
barFill.Name = "ProgressFill"
barFill.Size = UDim2.new(0.04, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- White base for UIGradient
barFill.BorderSizePixel = 0
barFill.ZIndex = 7
barFill.Parent = barTrack
createCorner(barFill, 2)

local barGrad = Instance.new("UIGradient")
barGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(186, 122, 34)),
	ColorSequenceKeypoint.new(0.7, COLORS.Amber),
	ColorSequenceKeypoint.new(1.0, COLORS.AmberBright),
})
barGrad.Parent = barFill

-- Survival tip line
local tipLabel = Instance.new("TextLabel")
tipLabel.Name = "TipLabel"
tipLabel.BackgroundTransparency = 1
tipLabel.Position = UDim2.new(0, 0, 0, 142)
tipLabel.Size = UDim2.new(1, 0, 0, 38)
tipLabel.Font = Enum.Font.GothamMedium
tipLabel.Text = TIPS[1]
tipLabel.TextColor3 = COLORS.Muted
tipLabel.TextSize = 13
tipLabel.TextWrapped = true
tipLabel.TextXAlignment = Enum.TextXAlignment.Center
tipLabel.ZIndex = 6
tipLabel.Parent = bottomBand

local currentProgress = 0
local function setProgress(ratio: number, statusText: string?)
	local clamped = math.clamp(ratio, 0, 1)
	if clamped < currentProgress then
		clamped = currentProgress
	end
	currentProgress = clamped
	percentLabel.Text = string.format("MEMUAT: %d%%", math.floor(clamped * 100 + 0.5))
	if statusText then
		statusLeft.Text = statusText
	end
	TweenService:Create(
		barFill,
		TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.new(math.max(0.02, clamped), 0, 1, 0) }
	):Play()
end

-- Pulse indicator dot while loading
local loadingActive = true
task.spawn(function()
	local tipIdx = 1
	local tickCount = 0
	while loadingActive and screenGui.Parent do
		TweenService:Create(badgeDot, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			BackgroundTransparency = 0.75,
		}):Play()
		task.wait(0.65)
		if not loadingActive then
			break
		end
		TweenService:Create(badgeDot, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			BackgroundTransparency = 0,
		}):Play()
		task.wait(0.65)
		tickCount += 1
		if tickCount % 3 == 0 then
			tipIdx = (tipIdx % #TIPS) + 1
			tipLabel.Text = TIPS[tipIdx]
		end
	end
end)

-- Stage 1: Wait for game:IsLoaded() and locate ReplicatedStorage.InunakiShared
setProgress(0.12, "MENGHUBUNGKAN KE SERVER PRIVAT INUNAKI...")
if not game:IsLoaded() then
	game.Loaded:Wait()
end
setProgress(0.28, "MEMUAT KONFIGURASI & ASET VISUAL...")

-- Try to read AssetIds for custom teleport loading screen + preload list
local preloadTargets: { any } = {}
local tempPreloadSounds: { Sound } = {}
local sharedFolder = ReplicatedStorage:WaitForChild("InunakiShared", 8)

if sharedFolder then
	local assetIdsModule = sharedFolder:WaitForChild("AssetIds", 5)
	if assetIdsModule and assetIdsModule:IsA("ModuleScript") then
		local ok, assetIds = pcall(require, assetIdsModule)
		if ok and type(assetIds) == "table" then
			local images = assetIds.Images or assetIds.Decals or assetIds
			if type(images) == "table" then
				local loadingKeys = {
					"TeleportLoadingScreen",
					"LoadingScreen",
					"TeleportLoading",
					"CustomTeleportLoading",
					"p1_12_ui_teleport_loading",
				}
				for _, key in ipairs(loadingKeys) do
					local candidate = images[key]
					if isValidAssetId(candidate) then
						bgImage.Image = candidate
						table.insert(preloadTargets, bgImage)
						TweenService:Create(
							bgImage,
							TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
							{ ImageTransparency = 0.08 }
						):Play()
						break
					end
				end
				for _, val in pairs(images) do
					if isValidAssetId(val) then
						table.insert(preloadTargets, val)
					end
				end
			end

			local audio = assetIds.Audio or assetIds.Sounds
			if type(audio) == "table" then
				for key, val in pairs(audio) do
					if isValidAssetId(val) then
						local tmpSound = Instance.new("Sound")
						tmpSound.Name = "Preload_" .. tostring(key)
						tmpSound.SoundId = val
						tmpSound.Volume = 0
						tmpSound.Parent = SoundService
						table.insert(preloadTargets, tmpSound)
						table.insert(tempPreloadSounds, tmpSound)
					end
				end
			end
		end
	end
end

-- Stage 2: Preload valid image/audio assets safely (with timeout guard so we never block forever)
setProgress(0.50, "MEMUAT AUDIO & TEKSTUR TEROWONGAN...")
if #preloadTargets > 0 then
	local preloadDone = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(preloadTargets)
		end)
		preloadDone = true
	end)
	local startWait = os.clock()
	while not preloadDone and (os.clock() - startWait) < 4.5 do
		local frac = math.clamp((os.clock() - startWait) / 4.5, 0, 1)
		setProgress(0.50 + frac * 0.25)
		task.wait(0.1)
	end
	for _, s in ipairs(tempPreloadSounds) do
		if s and s.Parent then
			s:Destroy()
		end
	end
end

-- Stage 3: Handshake with server GetInitialState RemoteFunction
setProgress(0.78, "MENYINKRONKAN CHECKPOINT & STATUS SHIFT...")
local initialDay = 1
if sharedFolder then
	local remotes = sharedFolder:WaitForChild("Remotes", 8)
	if remotes then
		local getInitial = remotes:WaitForChild("GetInitialState", 6)
		if getInitial and getInitial:IsA("RemoteFunction") then
			local done = false
			local stateResult: any = nil
			task.spawn(function()
				local ok, res = pcall(function()
					return getInitial:InvokeServer()
				end)
				if ok then
					stateResult = res
				end
				done = true
			end)
			local t0 = os.clock()
			while not done and (os.clock() - t0) < 6.0 do
				task.wait(0.1)
			end
			if type(stateResult) == "table" then
				local stateTbl = if type(stateResult.state) == "table" then stateResult.state else stateResult
				local d = stateTbl.day or stateTbl.Day or stateTbl.currentDay
				if type(d) == "number" and d >= 1 and d <= 7 then
					initialDay = math.floor(d)
					subtitleLabel.Text = string.format(
						"MEMASUKI SERVER PRIVAT: KOMPLEKS TEROWONGAN LAMA INUNAKI — HARI %d",
						initialDay
					)
				end
			end
		end
	end
end

-- Wait briefly for world & character spawn if not yet present (safe bounded timeout)
local readyMsg = if initialDay == 1
	then "MENYIAPKAN POS JAGA UTAMA R01..."
	else string.format("MENYIAPKAN MESS PETUGAS R03 (CHECKPOINT CP-%d)...", initialDay)
setProgress(0.92, readyMsg)

local tWorld = os.clock()
while not workspace:FindFirstChild("InunakiComplex") and (os.clock() - tWorld) < 2.5 do
	task.wait(0.1)
end

local tChar = os.clock()
while (os.clock() - tChar) < 3.0 do
	local char = localPlayer.Character
	if char and char:FindFirstChild("HumanoidRootPart") then
		break
	end
	task.wait(0.1)
end

setProgress(1.0, "SIAP BERTUGAS — SELAMAT MENJAGA SHIFT MALAM.")
task.wait(0.45)

-- Smooth fade-out and cleanup
loadingActive = false
localPlayer:SetAttribute("Inunaki_LoadingComplete", true)
local fadeOut = TweenService:Create(
	root,
	TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
	{ GroupTransparency = 1 }
)
fadeOut:Play()
fadeOut.Completed:Wait()
screenGui:Destroy()
