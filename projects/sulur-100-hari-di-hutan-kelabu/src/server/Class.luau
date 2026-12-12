-- SULUR class selection (diamonds) and passives.
local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Net = require(script.Parent.Net)
local PlayerData = require(script.Parent.PlayerData)

local Class = {}

function Class.find(classId)
	for _, c in ipairs(Config.Classes) do
		if c.id == classId then return c end
	end
	return nil
end

function Class.select(player, classId)
	local def = Class.find(classId)
	if not def then return false, "class tidak ada" end
	local p = PlayerData.get(player)
	if p.class == classId then return false, "sudah memakai class ini" end
	if p.diamonds < def.price then
		return false, "butuh " .. def.price .. " Diamond (punya " .. p.diamonds .. ")"
	end
	p.diamonds -= def.price
	p.class = classId

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		local base = Config.Player.MaxHealth + (classId == "Prajurit Karantina" and 30 or 0)
		hum.MaxHealth = base
		hum.Health = math.min(hum.Health, base)
	end

	Net.push(player, "Notify", { text = "Class: " .. classId .. " · " .. def.passive, kind = "levelup" })
	PlayerData.push(player)
	return true
end

return Class
