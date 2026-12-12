-- SULUR genset: level, fuel, power, safe zone, boundary.
local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local Util = require(script.Parent.Util)
local State = require(script.Parent.State)
local PlayerData = require(script.Parent.PlayerData)
local World = require(script.Parent.World)

local Genset = {}
Genset.parts = {}
Genset.safeZone = nil
Genset.fuelAccum = 0

local MAX_WALL_RADIUS = 1350

function Genset.init()
	local base = World.refs.base
	if not base then return end
	local folder = base:FindFirstChild("Genset")
	Genset.parts.folder = folder
	Genset.parts.body = folder and folder:FindFirstChild("GensetBody")
	Genset.parts.light = Genset.parts.body and Genset.parts.body:FindFirstChildOfClass("PointLight")
	Genset.parts.gauge = folder and folder:FindFirstChild("GensetGauge")
	Genset.parts.smoke = folder and folder:FindFirstChild("GensetPipe1") and folder.GensetPipe1:FindFirstChildOfClass("Smoke")
	Genset.parts.sign = folder and folder:FindFirstChild("Sign")

	local level = State.data.genset.level
	local cfg = Config.Genset[level]
	State.data.genset.maxHp = cfg.MaxHP
	State.data.genset.hp = cfg.MaxHP
	State.data.genset.fuelMax = cfg.FuelMax
	State.data.genset.on = true

	-- safe zone light pool
	local pad = base:FindFirstChild("BaseGround")
	local y = base:GetAttribute("GroundY") or 8
	if not Genset.safeZone then
		Genset.safeZone = Instance.new("Part")
		Genset.safeZone.Name = "SafeZone"
		Genset.safeZone.Shape = Enum.PartType.Cylinder
		Genset.safeZone.Anchored = true
		Genset.safeZone.CanCollide = false
		Genset.safeZone.CanQuery = false
		Genset.safeZone.CanTouch = false
		Genset.safeZone.CastShadow = false
		Genset.safeZone.Material = Enum.Material.Neon
		Genset.safeZone.Color = Color3.fromRGB(255, 208, 120)
		Genset.safeZone.Transparency = 0.93
		Genset.safeZone.Parent = base
	end
	Genset.updateSafeZone()
	Genset.applyPower()
	State.push()
end

function Genset.updateSafeZone()
	local cfg = Config.Genset[State.data.genset.level]
	local r = cfg.SafeRadius
	local y = (World.refs.base and World.refs.base:GetAttribute("GroundY")) or 8
	if Genset.safeZone then
		Genset.safeZone.Size = Vector3.new(0.3, r * 2, r * 2)
		Genset.safeZone.CFrame = CFrame.new(0, y + 0.22, 0) * CFrame.Angles(0, 0, math.rad(90))
		Genset.safeZone.Transparency = State.data.genset.on and 0.93 or 1
	end
end

function Genset.applyPower()
	local on = State.data.genset.on and State.data.genset.hp > 0
	local base = World.refs.base
	if base then
		for _, d in ipairs(base:GetDescendants()) do
			if d:IsA("PointLight") and d ~= Genset.parts.light then
				d.Enabled = on
			end
		end
	end
	if Genset.parts.light then Genset.parts.light.Enabled = on end
	if Genset.parts.smoke then Genset.parts.smoke.Enabled = on end
	if Genset.parts.gauge then
		Genset.parts.gauge.Color = on and Color3.fromRGB(120, 255, 170) or Color3.fromRGB(255, 90, 80)
	end
	Genset.updateSafeZone()
	Net.pushAll("Genset", State.data.genset)
end

function Genset.toggle(player)
	local g = State.data.genset
	if g.hp <= 0 then
		Net.push(player, "Notify", { text = "Genset rusak. Perbaiki dengan 10 Besi.", kind = "warn" })
		return
	end
	if not g.on and g.fuel <= 0 then
		Net.push(player, "Notify", { text = "Tangki kosong. Isi bensin dulu.", kind = "warn" })
		return
	end
	g.on = not g.on
	Genset.applyPower()
	Net.push(player, "Notify", { text = g.on and "Genset menyala." or "Genset dimatikan.", kind = "info" })
	State.push()
end

function Genset.fuel(player)
	local g = State.data.genset
	if g.fuel >= g.fuelMax then
		Net.push(player, "Notify", { text = "Tangki penuh.", kind = "info" })
		return
	end
	local have = PlayerData.count(player, "Fuel")
	if have <= 0 then
		Net.push(player, "Notify", { text = "Butuh Bensin.", kind = "warn" })
		return
	end
	local space = math.floor(g.fuelMax - g.fuel)
	local take = math.min(have, space, 25)
	PlayerData.removeItem(player, "Fuel", take)
	g.fuel += take
	State.setGenset({ fuel = g.fuel })
	Net.push(player, "Notify", { text = "Isi bensin +" .. take .. " (" .. math.floor(g.fuel) .. "/" .. g.fuelMax .. ")", kind = "info" })
end

function Genset.repair(player)
	local g = State.data.genset
	if g.hp >= g.maxHp then
		Net.push(player, "Notify", { text = "Genset masih utuh.", kind = "info" })
		return
	end
	local have = PlayerData.count(player, "Iron")
	if have < 10 then
		Net.push(player, "Notify", { text = "Perbaikan butuh 10 Besi.", kind = "warn" })
		return
	end
	PlayerData.removeItem(player, "Iron", 10)
	g.hp = math.min(g.maxHp, g.hp + g.maxHp * 0.5)
	State.setGenset({ hp = g.hp })
	Net.push(player, "Notify", { text = "Genset diperbaiki (" .. math.floor(g.hp) .. "/" .. g.maxHp .. ")", kind = "info" })
end

function Genset.upgrade(player)
	local g = State.data.genset
	if g.level >= 8 then
		Net.push(player, "Notify", { text = "Genset sudah Lv8 (maksimum).", kind = "info" })
		return
	end
	local nextCfg = Config.Genset[g.level + 1]
	local ok, missing = PlayerData.hasAll(player, nextCfg.Req)
	if not ok then
		Net.push(player, "Notify", { text = "Kurang: " .. (Data.Items[missing] and Data.Items[missing].name or missing), kind = "warn" })
		return
	end
	if nextCfg.Core > 0 and PlayerData.count(player, "PowerCore") < nextCfg.Core then
		Net.push(player, "Notify", { text = "Butuh Inti Daya dari Brankas Zona.", kind = "warn" })
		return
	end
	PlayerData.pay(player, nextCfg.Req)
	if nextCfg.Core > 0 then
		PlayerData.removeItem(player, "PowerCore", nextCfg.Core)
	end

	g.level += 1
	g.maxHp = nextCfg.MaxHP
	g.hp = nextCfg.MaxHP
	g.fuelMax = nextCfg.FuelMax
	g.on = true
	State.setGenset(g)

	-- open the sector
	local radius = math.min(nextCfg.Range, MAX_WALL_RADIUS)
	World.setRadius(radius)
	Genset.applyPower()

	Net.pushAll("LevelUp", { level = g.level, features = nextCfg.Features, radius = radius })
	Net.pushAll("Radio", { text = Config.Radio.LevelUp })
	Net.pushAll("Notify", {
		text = "GENSET Lv" .. g.level .. " · " .. table.concat(nextCfg.Features, ", "),
		kind = "levelup",
	})
	PlayerData.push(player)
end

function Genset.damage(amount)
	local g = State.data.genset
	if g.hp <= 0 then return end
	g.hp = math.max(0, g.hp - amount)
	if g.hp <= 0 then
		g.on = false
		Net.pushAll("Notify", { text = "GENSET HANCUR! Listrik padam.", kind = "danger" })
		Genset.applyPower()
	end
	State.setGenset({ hp = g.hp, on = g.on })
end

function Genset.update(dt)
	local g = State.data.genset
	if g.on and g.fuel > 0 then
		local rate = Config.Genset[g.level].FuelRate
		Genset.fuelAccum += rate * dt
		if Genset.fuelAccum >= 1 then
			local take = math.floor(Genset.fuelAccum)
			Genset.fuelAccum -= take
			g.fuel = math.max(0, g.fuel - take)
			State.setGenset({ fuel = g.fuel })
			if g.fuel <= 0 then
				g.on = false
				Genset.applyPower()
				Net.pushAll("Notify", { text = "Genset kehabisan bensin.", kind = "warn" })
			end
		end
	end
end

return Genset
