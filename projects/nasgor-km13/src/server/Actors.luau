-- Prebuilt models the client clones: cutscene actors (ReplicatedStorage.CutsceneActors)
-- and the true forms shown in the cart mirror (ReplicatedStorage.MirrorForms), copied from
-- the stored NPC models (ServerStorage.KM13Models, see Npc) so an edit there shows up in
-- cutscenes too. Actors made from a player's avatar are built when they join, into that
-- player's own folder ("U<UserId>") in both holders, so every client casts its own avatar
-- as Dimas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local GhostBuilder = require(ReplicatedStorage.Shared.GhostBuilder)

local Level = require(script.Parent.Level)
local Npc = require(script.Parent.Npc)

local Actors = {}

local function holder(name: string): Folder
	local existing = ReplicatedStorage:FindFirstChild(name)
	if existing then
		existing:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = ReplicatedStorage
	return f
end

local function store(folder: Instance, name: string, build: () -> Model)
	local ok, model = pcall(build)
	if not ok then
		warn("[KM13] actor", name, model)
		return
	end
	model.Name = name
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = d.Name == "HumanoidRootPart" or d.Name == "Root"
			d.CanCollide = false
		end
	end
	model.Parent = folder
end

function Actors.build()
	local actors = holder("CutsceneActors")
	store(actors, "PakKarto", function()
		return Npc.stored("PakKarto") or GhostBuilder.buildR6("bapak_asli")
	end)
	store(actors, "BapakPalsu", function()
		return Npc.build("bapak_palsu", {}, nil)
	end)
	store(actors, "Ibu", function()
		return Npc.build("Ibu", {}, nil)
	end)
	store(actors, "BangJago", function()
		return Npc.build("BangJago", {}, nil)
	end)
	store(actors, "AnakBuah", function()
		return Npc.build("AnakBuah", {}, nil)
	end)
	store(actors, "Bima", function()
		local m = Npc.build("Bima", {}, nil)
		m:SetAttribute("Scale", 0.65)
		return m
	end)
	store(actors, "PakMin", function()
		return Npc.build("PakMin", {}, nil)
	end)
	store(actors, "Ucup", function()
		return Npc.build("Ucup", {}, nil)
	end)
	store(actors, "Seller", function()
		return Npc.build("Acak", { seed = 77 }, nil)
	end)
	for i = 1, 3 do
		store(actors, "Penumpang" .. i, function()
			return Npc.buildPassenger(i)
		end)
	end
	for _, id in { "pocong", "kuntilanak", "tuyul", "genderuwo", "mbah_beringin", "ojol", "nenek", "sari_palsu" } do
		store(actors, id, function()
			return Npc.build(id, {}, nil)
		end)
	end
	-- replaced with the player's face in buildForPlayer
	store(actors, "kembaran", function()
		return GhostBuilder.buildR6("kembaran")
	end)
	store(actors, "Bus", Level.buildBus)
	store(actors, "Pikap", Level.buildPickup)

	-- Mirror forms: what the cart mirror shows instead of the customer.
	local forms = holder("MirrorForms")
	store(forms, "SariPunggung", function()
		local m = Npc.build("sari_palsu", {}, nil)
		m:SetAttribute("Flip", true)
		return m
	end)
	store(forms, "BapakKayu", function()
		local m = Npc.build("bapak_palsu", {}, nil)
		local head = m:FindFirstChild("Head") :: BasePart?
		if head then
			head.Material = Enum.Material.Wood
			head.Color = Color3.fromRGB(96, 70, 44)
		end
		for _, name in { "PupilKuningKiri", "PupilKuningKanan" } do
			local p = m:FindFirstChild(name) :: BasePart?
			if p then
				p.Size = Vector3.new(0.16, 0.16, 0.03)
			end
		end
		return m
	end)
	store(forms, "Kosong", function()
		local m = Instance.new("Model")
		local p = Instance.new("Part")
		p.Name = "Root"
		p.Transparency = 1
		p.Size = Vector3.one
		p.Parent = m
		m.PrimaryPart = p
		return m
	end)

	-- Vehicles used by the server.
	for _, name in { "BusSinarKemuning", "PikapJago" } do
		local old = ServerStorage:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	Level.buildBus().Parent = ServerStorage
	Level.buildPickup().Parent = ServerStorage
end

local function playerFolder(root: string, player: Player): Folder
	local parent = ReplicatedStorage:FindFirstChild(root) or holder(root)
	local name = "U" .. player.UserId
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

-- Actors that need a player's avatar.
function Actors.buildForPlayer(player: Player, batik: boolean?)
	local actors = playerFolder("CutsceneActors", player)
	local forms = playerFolder("MirrorForms", player)
	store(actors, "Dimas", function()
		return Npc.buildDimas(player, { batik = batik })
	end)
	store(actors, "DimasTua", function()
		return Npc.buildDimas(player, { old = true, batik = batik })
	end)
	store(actors, "DimasPucat", function()
		local m = Npc.buildDimas(player, { batik = batik })
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
				d.Color = d.Color:Lerp(Color3.fromRGB(200, 210, 220), 0.55)
				d.CastShadow = false
			elseif d:IsA("Decal") then
				d.Transparency = 0.6
			end
		end
		return m
	end)
	store(forms, "KembaranTanpaWajah", function()
		local m = Npc.build("kembaran", {}, player)
		for _, name in { "MataKiri", "MataKanan", "PupilKiri", "PupilKanan", "SenyumLebar", "UjungSenyumKiri", "UjungSenyumKanan" } do
			local p = m:FindFirstChild(name)
			if p then
				p:Destroy()
			end
		end
		for _, d in m:GetDescendants() do
			if d:IsA("Decal") then
				d:Destroy()
			end
		end
		return m
	end)
	store(actors, "kembaran", function()
		return Npc.build("kembaran", {}, player)
	end)
end

function Actors.removePlayer(player: Player)
	for _, root in { "CutsceneActors", "MirrorForms" } do
		local parent = ReplicatedStorage:FindFirstChild(root)
		local f = parent and parent:FindFirstChild("U" .. player.UserId)
		if f then
			f:Destroy()
		end
	end
end

return Actors
