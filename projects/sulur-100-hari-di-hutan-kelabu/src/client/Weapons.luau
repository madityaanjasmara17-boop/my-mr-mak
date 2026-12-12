-- SULUR client weapons: input, hitscan, melee, bow, launcher, throwables.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local HUD = require(script.Parent.HUD)
local Panels = require(script.Parent.Panels)
local Viewmodel = require(script.Parent.Viewmodel)

local player = Players.LocalPlayer
local Weapons = {}

Weapons.profile = nil
Weapons.currentId = nil
Weapons.currentDef = nil
Weapons.firing = false
Weapons.nextShot = 0
Weapons.drawing = false
Weapons.drawAt = 0
Weapons.dead = false
Weapons.inputEnabled = true
Weapons.buildMode = false
Weapons.lastSpreadAt = 0

local function humanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid") or nil
end

local function charParts()
	local char = player.Character
	if not char then return nil end
	return char
end

local function equipped()
	local p = Weapons.profile
	if not p or not p.weapons then return nil end
	local w = p.weapons[p.equipped or 1]
	if not w then return nil end
	return w, Data.Weapons[w.id]
end

local function canAct()
	return not Weapons.dead and Weapons.inputEnabled and not Panels.isOpen() and not Weapons.buildMode
end

local function cameraRay(range)
	local camera = Workspace.CurrentCamera
	if not camera then return nil end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local exclude = {}
	local char = player.Character
	if char then table.insert(exclude, char) end
	params.FilterDescendantsInstances = exclude
	params.IgnoreWater = true
	local result = Workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * (range or 300), params)
	return result
end

local function applySpread(spread)
	HUD.setSpread(spread)
	task.delay(0.16, function()
		if Weapons.firing then return end
		HUD.setSpread(9)
	end)
end

function Weapons.setProfile(p)
	if not p then return end
	Weapons.profile = p
	local w, def = equipped()
	if w and def then
		if Weapons.currentId ~= w.id then
			Weapons.currentId = w.id
			Weapons.currentDef = def
			Viewmodel.equip(w.id)
		end
		HUD.setProfile(p)
	else
		Weapons.currentId = nil
		Weapons.currentDef = nil
	end
end

function Weapons.setDead(dead)
	Weapons.dead = dead and true or false
	Weapons.firing = false
	Weapons.drawing = false
	if Weapons.dead then
		Viewmodel.setVisible(false)
	else
		Viewmodel.setVisible(not Panels.isOpen() and not Weapons.buildMode)
	end
end

function Weapons.setInputEnabled(enabled)
	Weapons.inputEnabled = enabled and true or false
	if not enabled then
		Weapons.firing = false
		Weapons.drawing = false
	end
	Viewmodel.setVisible(enabled and not Panels.isOpen() and not Weapons.buildMode and not Weapons.dead)
end

function Weapons.setBuildMode(on)
	Weapons.buildMode = on and true or false
	if on then
		Weapons.firing = false
		Weapons.drawing = false
	end
	Viewmodel.setVisible(Weapons.inputEnabled and not Panels.isOpen() and not Weapons.buildMode and not Weapons.dead)
end

function Weapons.reload()
	local w, def = equipped()
	if not w or not def or def.kind ~= "gun" then return end
	Net.send("Reload")
	Viewmodel.reload(def.reload or 1.6)
end

local function fireOnce()
	local w, def = equipped()
	if not w or not def then return end
	if def.kind ~= "gun" and def.kind ~= "laser" then return end
	local now = os.clock()
	if now < Weapons.nextShot then return end

	if def.kind == "gun" then
		if (w.mag or 0) <= 0 then
			local reserve = (Weapons.profile.inventory and Weapons.profile.inventory[def.ammo]) or 0
			if reserve > 0 then
				Weapons.reload()
			else
				HUD.notify({ text = "Amunisi habis: " .. (Data.Items[def.ammo] and Data.Items[def.ammo].name or def.ammo), kind = "warn" })
				Weapons.firing = false
			end
			return
		end
		w.mag -= 1
	elseif def.kind == "laser" then
		if not Weapons.profile.inventory or (Weapons.profile.inventory.PowerCell or 0) <= 0 then
			HUD.notify({ text = "Butuh Sel Daya untuk laser.", kind = "warn" })
			Weapons.firing = false
			return
		end
	end

	Weapons.nextShot = now + (def.rate or 0.2)
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local origin = camera.CFrame.Position
	local dir = camera.CFrame.LookVector
	Net.send("Fire", { origin = origin, dir = dir })

	Viewmodel.fire()
	applySpread(9 + (def.spread or 0) * 2.5 + (Weapons.firing and 2 or 0))

	local result = cameraRay(def.range or 300)
	local endpoint = result and result.Position or (origin + dir * (def.range or 300))
	local muzzle = Viewmodel.muzzleWorld()
	Viewmodel.tracer(muzzle, endpoint, def.kind == "laser" and Color3.fromRGB(130, 255, 230) or Color3.fromRGB(255, 214, 150))

	HUD.setProfile(Weapons.profile)
end

local function meleeSwing()
	local w, def = equipped()
	if not w or not def or def.kind ~= "melee" then return end
	local now = os.clock()
	if now < Weapons.nextShot then return end
	Weapons.nextShot = now + (def.rate or 0.8)
	local result = cameraRay(def.range or 9)
	local hitPos = result and result.Position or nil
	Net.send("Melee", { position = hitPos })
	Viewmodel.melee()
	applySpread(26)
end

local function launch()
	local w, def = equipped()
	if not w or not def or def.kind ~= "launcher" then return end
	local now = os.clock()
	if now < Weapons.nextShot then return end
	if (w.mag or 0) <= 0 then
		local reserve = (Weapons.profile.inventory and Weapons.profile.inventory[def.ammo]) or 0
		if reserve > 0 then
			Net.send("Reload")
			Viewmodel.reload(def.reload or 3.5)
		else
			HUD.notify({ text = "Roket habis.", kind = "warn" })
		end
		return
	end
	Weapons.nextShot = now + (def.rate or 1)
	w.mag -= 1
	local camera = Workspace.CurrentCamera
	if not camera then return end
	Net.send("Launch", { dir = camera.CFrame.LookVector })
	Viewmodel.fire()
	applySpread(30)
	HUD.setProfile(Weapons.profile)
end

local function releaseBow()
	if not Weapons.drawing then return end
	Weapons.drawing = false
	local w, def = equipped()
	if not w or not def or def.kind ~= "bow" then return end
	local held = os.clock() - Weapons.drawAt
	if held < 0.12 then return end
	local ammoId = def.ammo or "Arrow"
	local have = (Weapons.profile.inventory and Weapons.profile.inventory[ammoId]) or 0
	if have <= 0 then
		HUD.notify({ text = "Amunisi habis: " .. (Data.Items[ammoId] and Data.Items[ammoId].name or ammoId), kind = "warn" })
		return
	end
	local camera = Workspace.CurrentCamera
	if not camera then return end
	Net.send("Bow", { dir = camera.CFrame.LookVector })
	Viewmodel.fire()
	applySpread(16)
end

local function throwItem()
	if not canAct() then return end
	local p = Weapons.profile
	if not p or not p.inventory then return end
	local item = nil
	if (p.inventory.Molotov or 0) > 0 then
		item = "Molotov"
	elseif (p.inventory.Grenade or 0) > 0 then
		item = "Grenade"
	end
	if not item then
		HUD.notify({ text = "Tidak ada Molotov atau Granat.", kind = "warn" })
		return
	end
	local camera = Workspace.CurrentCamera
	if not camera then return end
	Net.send("Throw", { item = item, dir = camera.CFrame.LookVector })
	Viewmodel.melee()
	HUD.notify({ text = "Melempar " .. (item == "Molotov" and "Molotov" or "Granat") .. ".", kind = "info" })
end

local function useItem(itemId)
	if not canAct() then return end
	Net.send("UseItem", { item = itemId })
end

local function equipSlot(slot)
	local p = Weapons.profile
	if not p or not p.weapons or not p.weapons[slot] then return end
	p.equipped = slot
	Net.send("Equip", { slot = slot })
	local w = p.weapons[slot]
	local def = Data.Weapons[w.id]
	if def then
		Weapons.currentId = w.id
		Weapons.currentDef = def
		Viewmodel.equip(w.id)
		HUD.setProfile(p)
	end
end

local function cycleSlot(direction)
	local p = Weapons.profile
	if not p or not p.weapons then return end
	local count = #p.weapons
	if count == 0 then return end
	local slot = ((p.equipped or 1) - 1 + direction) % count + 1
	equipSlot(slot)
end

local function startSprint()
	local hum = humanoid()
	if not hum then return end
	if HUD.vitals and (HUD.vitals.stamina or 100) <= 1 then return end
	Net.send("Sprint", { on = true })
	hum.WalkSpeed = Config.Player.SprintSpeed
	Viewmodel.setSprint(true)
	HUD.setSpread(18)
end

local function stopSprint()
	local hum = humanoid()
	if hum then hum.WalkSpeed = Config.Player.WalkSpeed end
	Net.send("Sprint", { on = false })
	Viewmodel.setSprint(false)
	HUD.setSpread(9)
end

function Weapons.init()
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if not canAct() then return end
			local w, def = equipped()
			if not w or not def then return end
			if def.kind == "gun" or def.kind == "laser" then
				Weapons.firing = true
				fireOnce()
			elseif def.kind == "melee" then
				meleeSwing()
			elseif def.kind == "bow" then
				Weapons.drawing = true
				Weapons.drawAt = os.clock()
			elseif def.kind == "launcher" then
				launch()
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			if Weapons.buildMode then return end
		elseif input.KeyCode == Enum.KeyCode.R then
			if canAct() then Weapons.reload() end
		elseif input.KeyCode == Enum.KeyCode.G then
			throwItem()
		elseif input.KeyCode == Enum.KeyCode.F then
			useItem("Bandage")
		elseif input.KeyCode == Enum.KeyCode.V then
			useItem("Antidote")
		elseif input.KeyCode == Enum.KeyCode.LeftShift then
			if canAct() then startSprint() end
		elseif input.KeyCode == Enum.KeyCode.One then equipSlot(1)
		elseif input.KeyCode == Enum.KeyCode.Two then equipSlot(2)
		elseif input.KeyCode == Enum.KeyCode.Three then equipSlot(3)
		elseif input.KeyCode == Enum.KeyCode.Four then equipSlot(4)
		elseif input.KeyCode == Enum.KeyCode.Five then equipSlot(5)
		elseif input.KeyCode == Enum.KeyCode.Six then equipSlot(6)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if Weapons.drawing then releaseBow() end
			Weapons.firing = false
		elseif input.KeyCode == Enum.KeyCode.LeftShift then
			stopSprint()
		end
	end)

	UserInputService.InputChanged:Connect(function(input, processed)
		if processed then return end
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			if canAct() then
				cycleSlot(input.Position.Z > 0 and 1 or -1)
			end
		end
	end)

	RunService.RenderStepped:Connect(function(dt)
		Viewmodel.update(dt)
		if Weapons.firing and canAct() then
			local w, def = equipped()
			if w and def and (def.kind == "gun" or def.kind == "laser") then
				fireOnce()
			end
		end
		local now = os.clock()
		if now - Weapons.lastSpreadAt > 0.15 then
			Weapons.lastSpreadAt = now
			local hum = humanoid()
			local speed = 0
			if hum then
				speed = hum.MoveDirection.Magnitude * (hum.WalkSpeed or 16)
			end
			if not Weapons.firing and not Weapons.drawing then
				HUD.setSpread(8 + speed * 0.45)
			end
		end
	end)
end

return Weapons
