-- Rumah Sitaan: Setoran Tengah Malam — client entry point.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage.Shared.Net)
local Campaign = require(ReplicatedStorage.Shared.Campaign)
local Util = require(ReplicatedStorage.Shared.Util)
local State = require(script.State)
local Controls = require(script.Controls)
local Actions = require(script.Actions)
local Hud = require(script.Hud)
local Audio = require(script.Audio)
local Flashlight = require(script.Flashlight)
local Fx = require(script.Fx)
local Screens = require(script.Screens)
local MirrorFx = require(script.MirrorFx)

local player = Players.LocalPlayer

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

Hud.build()
Fx.build()
Audio.start()
Controls.start()
Actions.start()
Flashlight.start()
MirrorFx.start()

Audio.onCaption = Hud.subtitle
Screens.onBlock = function(blocked)
	Actions.blocked = blocked
end
Actions.onPanel = function(kind)
	if kind == "Appraise" then
		if State.mode == "Taksir" then
			Screens.openTaksir()
		else
			Hud.toast("Meja taksir dipakai setelah pulang dari rumah.", "info")
		end
		return
	end
	if State.mode ~= "Gudang" then
		Hud.toast("Selesaikan dulu urusan di meja taksir.", "info")
		return
	end
	if kind == "Shop" then
		Screens.openPrep("Toko")
	elseif kind == "Book" then
		Screens.openPrep("Buku")
	elseif kind == "Locker" then
		local run = State.run
		Hud.toast(string.format("Loker kru: %d barang Berpenghuni disimpan (butuh %d untuk Lelang Terakhir).", run and run.simpan or 0, Campaign.ENDING_B_ITEMS), "info")
	else
		Screens.openPrep("Rumah")
	end
end

local function resetCamera()
	local cam = Workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		cam.CameraSubject = hum
	end
	-- after a teleport, look the way the character faces
	task.delay(0.35, function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root and cam.CameraType == Enum.CameraType.Custom then
			local pos = cam.CFrame.Position
			local look = root.CFrame.LookVector
			cam.CFrame = CFrame.lookAt(pos, pos + Vector3.new(look.X, 0, look.Z))
		end
	end)
end

local push = Net.event("Push")
local intent = Net.event("Intent")
push.OnClientEvent:Connect(function(kind: string, data: any)
	if kind == "Mode" then
		local previous = State.mode
		State.modeData = data
		State.set("mode", data.mode)
		if data.mode == "Night" then
			Screens.closeAll()
			Controls.reset()
			resetCamera()
			Fx.title(data.name or "", "23:00")
		elseif data.mode == "Gudang" then
			-- the appraisal may end without this player pressing Finish (timeout, debug)
			Screens.close("Taksir")
			Screens.lobby({ bays = {} })
			if State.hide then
				Fx.unhide()
			end
			resetCamera()
			Fx.fadeIn(1)
			if previous ~= "Gudang" then
				task.delay(0.6, function()
					if State.mode == "Gudang" then
						Screens.openPrep("Rumah")
					end
				end)
			end
		elseif data.mode == "Taksir" then
			if State.hide then
				Fx.unhide()
			end
			resetCamera()
			Fx.fadeIn(1)
		elseif data.mode == "Lobby" then
			Screens.closeAll()
			resetCamera()
			Fx.fadeIn(1)
		elseif data.mode == "Waiting" then
			Hud.toast("Kru sedang di dalam rumah. Kamu ikut malam berikutnya.", "info")
		end
	elseif kind == "Self" then
		State.lungs = data.lungs
		State.holding = data.holding
		State.set("self", data)
		if not data.hidden and State.hide then
			Fx.unhide()
		end
	elseif kind == "Night" then
		State.set("night", data)
	elseif kind == "Run" then
		State.set("run", data)
		Screens.refreshPrep()
	elseif kind == "Cue" then
		Audio.cue(data)
	elseif kind == "Noise" then
		Hud.noise(data.r)
	elseif kind == "Toast" then
		Hud.toast(data.text, data.tone)
	elseif kind == "Radio" then
		Hud.radio(data.from, data.text)
		Audio.play2D("radio")
	elseif kind == "Fx" then
		Fx.event(data)
	elseif kind == "Hide" then
		Fx.hide(data)
	elseif kind == "Unhide" then
		Fx.unhide()
	elseif kind == "Lungs" then
		State.lungs = data.lungs
		State.holding = data.holding
		State.lungsNear = data.near
	elseif kind == "Battery" then
		if State.self then
			State.self.battery = data.battery
			State.self.batteryMax = data.max
		end
	elseif kind == "Caught" then
		if State.hide then
			Fx.unhide()
		end
		Fx.caught(data)
	elseif kind == "Taksir" then
		State.set("taksir", data)
		if Screens.isOpen("Taksir") then
			Screens.updateTaksir()
		else
			Screens.openTaksir()
		end
	elseif kind == "Setor" then
		Screens.setor(data)
	elseif kind == "Ending" then
		-- the final night ends straight into the card, without the warehouse fade-in
		Fx.fadeIn(1)
		Screens.ending(data)
	elseif kind == "Lobby" then
		Screens.lobby(data)
	elseif kind == "Pelunasan" then
		Hud.toast(string.format("MALAM PELUNASAN · Target %s · Barang simpanan %d/%d", Util.money(data.target), data.kept, data.needed), "warn")
	elseif kind == "Survey" then
		Hud.survey(data.name, function(fair: boolean)
			intent:FireServer("Fair", data.ghost, fair)
		end)
	elseif kind == "Caption" then
		Audio.captionText(data.text, data.pos)
	elseif kind == "Knocked" then
		Hud.toast("Ketukanmu terdengar... (lagi dalam " .. tostring(data.next) .. " detik)", "info")
	end
end)

-- saved settings
task.spawn(function()
	local ok, prof = pcall(function()
		return Net.func("Query"):InvokeServer("profile")
	end)
	if ok and prof and prof.settings then
		for k, v in prof.settings do
			State.settings[k] = v
		end
		UserInputService.MouseDeltaSensitivity = State.settings.sensitivity or 1
	end
end)
