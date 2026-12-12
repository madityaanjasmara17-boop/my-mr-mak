-- Game passes and developer products. IDs are filled in at release; until then
-- the STORE panel says the item is not available and nothing is charged.
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local Catalogs = require(shared:WaitForChild("Catalogs"))

local Store = {}
local Data = Catalogs.Data

local IDS = {
	vip = 0,
	stocker = 0,
	pad = 0,
	cash1000 = 0,
	cash6000 = 0,
	repair = 0,
	double = 0,
}

Store.Ids = IDS

function Store.item(id)
	for _, item in ipairs(Data.StoreItems) do
		if item.id == id then return item end
	end
	return nil
end

function Store.priceText(id)
	local productId = IDS[id]
	if not productId or productId == 0 then return "Belum tersedia" end
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(productId)
	end)
	if ok and info then
		return info.PriceInRobux and ("Rp" .. tostring(info.PriceInRobux)) or "Rp" .. tostring(Store.item(id).price)
	end
	return "Rp" .. tostring(Store.item(id).price)
end

function Store.grantPlot(plot, id)
	local item = Store.item(id)
	if not item then return false end
	if id == "vip" then plot.hasVip = true
	elseif id == "stocker" then plot.hasStocker = true
	elseif id == "pad" then plot.hasPadPass = true
	elseif id == "cash1000" then plot:addCash(1000, "product")
	elseif id == "cash6000" then plot:addCash(6000, "product")
	elseif id == "repair" then plot:healRating(50)
	elseif id == "double" then plot.doubleUntil = os.clock() + 600
	else return false end
	return true
end

function Store.ownsPass(player, id)
	local passId = IDS[id]
	if not passId or passId == 0 then return false end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
	end)
	return ok and owns == true
end

function Store.prompt(player, id)
	local item = Store.item(id)
	if not item then return end
	local productId = IDS[id]
	if not productId or productId == 0 then
		return false, "Belum tersedia"
	end
	if item.type == "pass" then
		MarketplaceService:PromptGamePassPurchase(player, productId)
	else
		MarketplaceService:PromptProductPurchase(player, productId)
	end
	return true
end

function Store.setup(getPlotForPlayer)
	MarketplaceService.ProcessReceipt = function(receipt)
		local player = game.Players:GetPlayerByUserId(receipt.PlayerId)
		if not player then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local plot = getPlotForPlayer(player)
		if not plot then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local id = nil
		for key, value in pairs(IDS) do
			if value == receipt.ProductId then id = key end
		end
		if id and Store.grantPlot(plot, id) then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then return end
		local plot = getPlotForPlayer(player)
		if not plot then return end
		for key, value in pairs(IDS) do
			if value == passId then Store.grantPlot(plot, key) end
		end
	end)
end

return Store
