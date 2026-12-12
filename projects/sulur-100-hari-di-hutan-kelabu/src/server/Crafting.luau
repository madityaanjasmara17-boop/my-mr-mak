-- SULUR crafting: stations, recipes, weapon output.
local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local PlayerData = require(script.Parent.PlayerData)
local State = require(script.Parent.State)

local Crafting = {}

local STATION_LEVEL = {
	Workbench = 1,
	Workshop = 2,
	Smithy = 4,
	AmmoLab = 4,
}

function Crafting.stationOpen(station)
	local need = STATION_LEVEL[station] or 1
	return State.data.genset.level >= need
end

function Crafting.recipeById(id)
	for _, r in ipairs(Data.Recipes) do
		if r.id == id then return r end
	end
	return nil
end

function Crafting.list(player)
	local out = {}
	for _, r in ipairs(Data.Recipes) do
		local can = Crafting.stationOpen(r.station)
		local has, missing = PlayerData.hasAll(player, r.req)
		local outName = Data.Items[r.out] and Data.Items[r.out].name or (Data.Weapons[r.out] and Data.Weapons[r.out].name) or r.out
		local req = {}
		for itemId, count in pairs(r.req) do
			table.insert(req, {
				id = itemId,
				name = Data.Items[itemId] and Data.Items[itemId].name or itemId,
				count = count,
				have = PlayerData.count(player, itemId),
			})
		end
		table.sort(req, function(a, b) return a.name < b.name end)
		table.insert(out, {
			id = r.id,
			out = r.out,
			outName = outName,
			count = r.count,
			station = r.station,
			stationOpen = can,
			canCraft = can and has,
			req = req,
		})
	end
	return out
end

function Crafting.craft(player, recipeId)
	local r = Crafting.recipeById(recipeId)
	if not r then return false, "resep tidak ada" end
	if not Crafting.stationOpen(r.station) then
		return false, "stasiun " .. r.station .. " belum terbuka (genset Lv" .. (STATION_LEVEL[r.station] or 1) .. ")"
	end
	local has, missing = PlayerData.hasAll(player, r.req)
	if not has then
		return false, "kurang " .. (Data.Items[missing] and Data.Items[missing].name or missing)
	end
	PlayerData.pay(player, r.req)

	if Data.Weapons[r.out] then
		local ok = PlayerData.giveWeapon(player, r.out)
		if not ok then
			-- refund
			for itemId, count in pairs(r.req) do
				PlayerData.addItem(player, itemId, count, true)
			end
			return false, "slot senjata penuh"
		end
		-- starter ammo for bows
		if r.out == "Bow" then PlayerData.addItem(player, "Arrow", 5, true) end
		if r.out == "Crossbow" then PlayerData.addItem(player, "Bolt", 5, true) end
	else
		PlayerData.addItem(player, r.out, r.count, true)
	end

	Net.push(player, "Notify", { text = "Dirakit: " .. (Data.Items[r.out] and Data.Items[r.out].name or (Data.Weapons[r.out] and Data.Weapons[r.out].name) or r.out) .. " x" .. r.count, kind = "craft" })
	PlayerData.push(player)
	require(script.Parent.DayNight).objective("craft5", 1)
	return true
end

return Crafting
