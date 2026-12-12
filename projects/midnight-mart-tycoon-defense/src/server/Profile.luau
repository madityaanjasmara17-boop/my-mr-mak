-- DataStore profile: cash, tier, reputation, checkpoint, layout, tutorial.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Catalogs = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Catalogs"))

local Profile = {}
local okStore, store = pcall(function()
	return DataStoreService:GetDataStore("MidnightMart_v1")
end)
if not okStore then
	store = nil
	warn("[Midnight Mart] DataStore unavailable, playing without a save")
end

function Profile.load(player)
	if not store then return nil end
	local ok, result = pcall(function()
		return store:GetAsync("p_" .. player.UserId)
	end)
	if ok and type(result) == "table" then
		return result
	end
	return nil
end

function Profile.save(player, data)
	if not store or not data then return false end
	if player:GetAttribute("StudioAdminUsed") then return false end
	local ok = pcall(function()
		store:SetAsync("p_" .. player.UserId, data)
	end)
	return ok
end

function Profile.snapshot(plot)
	local shelves = {}
	for slotId, shelf in pairs(plot.shelves) do
		shelves[slotId] = { id = shelf.id, level = shelf.level, stock = shelf.stock }
	end
	local towers = {}
	for padId, tower in pairs(plot.towers) do
		towers[tostring(padId)] = { id = tower.id, level = tower.level }
	end
	return {
		cash = plot.cash,
		tier = plot.tier,
		rep = plot.rep,
		checkpoint = plot.checkpoint,
		tutorialDone = plot.tutorialDone,
		tutorialStep = plot.tutorialStep,
		shelves = shelves,
		towers = towers,
		savedAt = os.time(),
	}
end

function Profile.restore(plot, data)
	if not data then return false end
	plot.cash = tonumber(data.cash) or plot.cash
	plot.tier = math.clamp(tonumber(data.tier) or 1, 1, 5)
	plot.rep = tonumber(data.rep) or 0
	plot.checkpoint = math.clamp(tonumber(data.checkpoint) or 1, 1, 20)
	plot.tutorialDone = data.tutorialDone == true
	plot.tutorialStep = tonumber(data.tutorialStep) or 1
	plot.tutorialPaused = not plot.tutorialDone

	if type(data.shelves) == "table" then
		for slotId in pairs(plot.shelves) do plot.shelves[slotId] = nil end
		for slotId, shelf in pairs(data.shelves) do
			if shelf and shelf.id and Catalogs.ShelfById[shelf.id] then
				plot.shelves[slotId] = {
					id = shelf.id,
					level = math.clamp(tonumber(shelf.level) or 1, 1, 5),
					slot = slotId,
					stock = math.max(0, tonumber(shelf.stock) or 0),
					maxStock = 0,
				}
				plot:refreshShelf(slotId)
			end
		end
	end
	if type(data.towers) == "table" then
		for padId in pairs(plot.towers) do
			if plot.towers[padId].model then plot.towers[padId].model:Destroy() end
			plot.towers[padId] = nil
		end
		for padId, tower in pairs(data.towers) do
			local number = tonumber(padId)
			if number and tower and tower.id then
				local ok = require(script.Parent:WaitForChild("Towers")).place(plot, number, tower.id)
				if ok and plot.towers[number] then
					plot.towers[number].level = math.clamp(tonumber(tower.level) or 1, 1, 3)
					plot.towers[number].model:Destroy()
					plot.towers[number].model = plot:buildTowerModel(number, tower.id, plot.towers[number].level)
				end
			end
		end
	end
	return true
end

return Profile
