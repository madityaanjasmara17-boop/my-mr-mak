-- Optional, ethical monetization (GDD §14): cosmetic game passes and the "Traktir Ucup"
-- developer product. Nothing here changes gameplay. Every item stays hidden until its id
-- is filled in Config.GAMEPASSES / Config.PRODUCTS. Passes are kept per player: the cart,
-- wok and lamp show what any player in the warung owns, the batik apron each player's own
-- Dimas.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local Data = require(script.Parent.Data)
local State = require(script.Parent.State)

local Shop = {}

Shop.ITEMS = {
	{ key = "GerobakBiru", kind = "pass", title = "Skin Gerobak Biru", text = "Gerobak biru klasik." },
	{ key = "CelemekBatik", kind = "pass", title = "Celemek Batik", text = "Celemek batik untuk Dimas (terlihat di cutscene)." },
	{ key = "WajanKuningan", kind = "pass", title = "Wajan Kuningan", text = "Wajan kuningan mengkilap." },
	{ key = "LampuPetromaks", kind = "pass", title = "Lampu Petromaks", text = "Lampu petromaks menggantikan bohlam." },
	{ key = "TraktirUcup", kind = "product", title = "Traktir Ucup", text = "Donasi kosmetik: stiker terima kasih di gerobak. Tanpa efek permainan." },
}

local ownedBy: { [number]: { [string]: boolean } } = {}

-- What anyone in the warung owns (the cart is everyone's).
local function ownedByAnyone(): { [string]: boolean }
	local all = {}
	for _, player in State.players do
		for key, on in ownedBy[player.UserId] or {} do
			all[key] = all[key] or on
		end
	end
	return all
end

local function ownedOf(player: Player?): { [string]: boolean }
	if not player then
		return {}
	end
	local t = ownedBy[player.UserId]
	if not t then
		t = {}
		ownedBy[player.UserId] = t
	end
	return t
end

local function idFor(item: any): number
	if item.kind == "pass" then
		return Config.GAMEPASSES[item.key] or 0
	end
	return Config.PRODUCTS[item.key] or 0
end

local function warung(): Instance?
	local km = Workspace:FindFirstChild("KM13")
	return km and km:FindFirstChild("Warung")
end

-- Applies (or removes) every cosmetic to the level.
function Shop.apply()
	local stall = warung()
	if not stall then
		return
	end
	local owned = ownedByAnyone()
	local cart = stall:FindFirstChild("Gerobak")
	if cart then
		local body = cart:FindFirstChild("Badan") :: BasePart?
		local front = cart:FindFirstChild("PapanDepan") :: BasePart?
		if body then
			body:SetAttribute("BaseColor", body:GetAttribute("BaseColor") or body.Color)
			body.Color = if owned.GerobakBiru then Color3.fromRGB(40, 90, 170) else body:GetAttribute("BaseColor") :: Color3
		end
		if front then
			front:SetAttribute("BaseColor", front:GetAttribute("BaseColor") or front.Color)
			front.Color = if owned.GerobakBiru then Color3.fromRGB(30, 70, 140) else front:GetAttribute("BaseColor") :: Color3
		end
		local wok = cart:FindFirstChild("Wajan") :: BasePart?
		if wok then
			wok:SetAttribute("BaseColor", wok:GetAttribute("BaseColor") or wok.Color)
			wok.Color = if owned.WajanKuningan then Color3.fromRGB(196, 150, 60) else wok:GetAttribute("BaseColor") :: Color3
			wok.Reflectance = if owned.WajanKuningan then 0.25 else 0
		end
		-- Thank-you sticker from Traktir Ucup: everyone's treats together.
		local count = 0
		for _, player in State.players do
			local profile = Data.get(player)
			count += profile and profile.traktir or 0
		end
		local sticker = cart:FindFirstChild("StikerUcup") :: BasePart?
		if count > 0 and not sticker then
			local part = Instance.new("Part")
			part.Name = "StikerUcup"
			part.Anchored = true
			part.CanCollide = false
			part.Size = Vector3.new(1.4, 0.7, 0.05)
			part.CFrame = CFrame.new(2.4, 1.2, -1.62)
			part.Color = Color3.fromRGB(250, 240, 200)
			part.Parent = cart
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Front
			gui.Parent = part
			local t = Instance.new("TextLabel")
			t.Name = "Text"
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundTransparency = 1
			t.TextScaled = true
			t.Font = Enum.Font.PatrickHand
			t.TextColor3 = Color3.fromRGB(150, 40, 30)
			t.Parent = gui
			sticker = part
		end
		if sticker then
			local label = sticker:FindFirstChild("Text", true) :: TextLabel?
			if label then
				label.Text = `Makasih, Mas! — Ucup ({count}×)`
			end
		end
	end
	local bulb = stall:FindFirstChild("Bohlam") :: BasePart?
	if bulb then
		local lantern = stall:FindFirstChild("Petromaks")
		if owned.LampuPetromaks and not lantern then
			local m = Instance.new("Model")
			m.Name = "Petromaks"
			local glass = Instance.new("Part")
			glass.Name = "Kaca"
			glass.Shape = Enum.PartType.Cylinder
			glass.Size = Vector3.new(0.8, 0.7, 0.7)
			glass.CFrame = bulb.CFrame * CFrame.Angles(0, 0, math.rad(90))
			glass.Material = Enum.Material.Glass
			glass.Transparency = 0.4
			glass.Color = Color3.fromRGB(255, 240, 200)
			glass.Anchored = true
			glass.CanCollide = false
			glass.Parent = m
			local cap = Instance.new("Part")
			cap.Name = "Tutup"
			cap.Size = Vector3.new(0.9, 0.2, 0.9)
			cap.CFrame = bulb.CFrame * CFrame.new(0, 0.5, 0)
			cap.Material = Enum.Material.Metal
			cap.Color = Color3.fromRGB(180, 40, 40)
			cap.Anchored = true
			cap.CanCollide = false
			cap.Parent = m
			m.Parent = stall
		elseif not owned.LampuPetromaks and lantern then
			lantern:Destroy()
		end
	end
end

function Shop.owns(key: string, player: Player): boolean
	return ownedOf(player)[key] == true
end

-- What a player's menu shows: only items with an id.
function Shop.catalog(player: Player): { any }
	local owned = ownedOf(player)
	local list = {}
	for _, item in Shop.ITEMS do
		local id = idFor(item)
		if id > 0 then
			table.insert(list, { key = item.key, kind = item.kind, id = id, title = item.title, text = item.text, owned = owned[item.key] == true })
		end
	end
	return list
end

function Shop.onPlayer(player: Player)
	local owned = ownedOf(player)
	table.clear(owned)
	for _, item in Shop.ITEMS do
		local id = idFor(item)
		if item.kind == "pass" and id > 0 then
			local ok, has = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, id)
			owned[item.key] = ok and has == true
		end
	end
	Shop.apply()
end

function Shop.onLeave(player: Player)
	ownedBy[player.UserId] = nil
	Shop.apply()
end

function Shop.init(onChanged: (Player) -> ())
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased or not State.isMember(player) then
			return
		end
		local owned = ownedOf(player)
		for _, item in Shop.ITEMS do
			if item.kind == "pass" and idFor(item) == passId then
				owned[item.key] = true
			end
		end
		Shop.apply()
		onChanged(player)
	end)

	-- Receipts are granted once and recorded in the profile before confirming.
	MarketplaceService.ProcessReceipt = function(receipt)
		local player = Players:GetPlayerByUserId(receipt.PlayerId)
		local profile = player and Data.get(player)
		if not player or not profile then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		profile.receipts = profile.receipts or {}
		if profile.receipts[receipt.PurchaseId] then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		if receipt.ProductId == Config.PRODUCTS.TraktirUcup then
			profile.traktir = (profile.traktir or 0) + 1
		end
		profile.receipts[receipt.PurchaseId] = true
		Data.save(player)
		Shop.apply()
		onChanged(player)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
end

-- Tests: pretend a pass is owned.
function Shop.debugOwn(key: string, on: boolean)
	ownedOf(State.players[1])[key] = on
	Shop.apply()
end

return Shop
