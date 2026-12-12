-- Malam Pelunasan (GDD 9): the last night, in the auction warehouse.
--   Ending A "Mandor Baru": leave with enough cash and goods in the bed to settle the debt.
--   Ending B "Lelang Terakhir": burn the kept haunted items (at least five) in the furnace.
--   Ending C "Barang No. 47": the whole crew is lost, or the debt is not paid.
-- The four hall sections go dark one at a time; Juragan Sentosa moves only in the dark.
-- Each section has a light switch that brings its lamps back early.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)
local Campaign = require(ReplicatedStorage.Shared.Campaign)
local Items = require(ReplicatedStorage.Shared.Items)
local Crew = require(script.Parent.Crew)
local Noise = require(script.Parent.Noise)
local Loot = require(script.Parent.Loot)

local Final = {}

local V = Vector3.new
local CF = CFrame.new

local ctx: any = nil
Final.active = false
Final.dark = {} :: { [string]: boolean }
Final.burnt = 0
Final.needed = Campaign.ENDING_B_ITEMS
local SECTIONS = { "A", "B", "C", "D" }
local switchCooldown: { [Instance]: number } = {}
local token = 0

function Final.init(c: any)
	ctx = c
end

function Final.isDark(roomId: string): boolean
	return Final.active and Final.dark[roomId] == true
end

function Final.target(): number
	local crew = math.clamp(Crew.count(), 1, 4)
	return math.floor(Campaign.PELUNASAN_TARGET * Config.SCALE[crew].target + 0.5)
end

local function setDark(roomId: string, on: boolean)
	Final.dark[roomId] = on or nil
	ctx.Night.setRoomLamps(roomId, not on)
	local room = ctx.Night.house.rooms[roomId]
	if room then
		Crew.cue(if on then "doorLocked" else "fuse", room.center + V(0, 8, 0))
	end
	Crew.pushAll("Fx", { kind = "section", room = roomId, dark = on })
end

-- the lights die one section at a time
local function rotation(my: number)
	task.wait(12)
	while Final.active and token == my and ctx.Night.active do
		local lit = {}
		for _, id in SECTIONS do
			if not Final.dark[id] then
				table.insert(lit, id)
			end
		end
		if #lit > 1 then
			local id = lit[math.random(1, #lit)]
			setDark(id, true)
			local duration = math.random(15, 22)
			task.delay(duration, function()
				if Final.active and token == my and Final.dark[id] then
					setDark(id, false)
				end
			end)
		end
		task.wait(math.random(14, 22))
	end
end

-- The Penunggu the crew has met this campaign (at most two besides Sentosa).
local function finalGhosts(): { string }
	local out = { "Sentosa" }
	local met = ctx.Run.state.met or {}
	local pool = {}
	for id in met do
		if id ~= "Juragan" and ctx.GhostModules[id] then
			table.insert(pool, id)
		end
	end
	pool = Util.shuffle(pool, Random.new())
	for i = 1, math.min(2, #pool) do
		table.insert(out, pool[i])
	end
	return out
end

function Final.start()
	local st = ctx.Run.state
	st.phase = "Night"
	st.pelunasan = true
	token += 1
	Final.active = true
	Final.dark = {}
	Final.burnt = 0
	switchCooldown = {}
	ctx.Night.start({
		house = "Gudang",
		seed = os.time(),
		ghosts = finalGhosts(),
		pusaka = false,
		fakeRate = 0,
		finale = true,
	})
	local house = ctx.Night.house
	ctx.Night.setAllLamps(true)
	-- the kept haunted items wait in the locker room
	local spots = {}
	for _, spot in house.lootSpots do
		if table.find(spot.classes, "Simpan") then
			table.insert(spots, spot)
		end
	end
	for i, id in st.simpan do
		local spot = spots[((i - 1) % math.max(#spots, 1)) + 1]
		if spot and Items.byId[id] then
			local rec = Loot.makeRecord(id, Random.new(), {})
			rec.verdict = "Berpenghuni"
			rec.kept = true
			rec.room = "L"
			Loot.placeRecord(rec, CF(spot.pos + V(0, (math.floor((i - 1) / #spots)) * 2.5, 0)))
			if rec.model then
				rec.model:SetAttribute("Checked", "Disimpan")
			end
		end
	end
	for _, f in house.model.Furniture:GetChildren() do
		if f.Name == "BrankasBesar" then
			f:SetAttribute("Opened", false)
		end
	end
	local target = Final.target()
	Crew.pushAll("Radio", { from = "Mandor Udin", text = string.format(
		"Malam Pelunasan. Bawa uang dari brankas ke bak pick-up: kas dan bak harus mencapai %s. Atau bakar %d barang simpanan di tungku ruang bawah. Jangan di bagian yang gelap!",
		Util.money(target), Final.needed) })
	Crew.pushAll("Pelunasan", { target = target, kas = st.kas, kept = #st.simpan, needed = Final.needed })
	task.spawn(rotation, token)
end

-- A light switch: the section comes back on (each switch rests 15 s).
function Final.switch(s: any, inst: Instance)
	if not Final.active then
		return
	end
	local model = inst:FindFirstAncestorOfClass("Model")
	local roomId = model and model:GetAttribute("Room")
	if not roomId then
		return
	end
	if (switchCooldown[inst] or 0) > os.clock() then
		Crew.toast(s.player, "Saklarnya macet. Tunggu sebentar.", "warn")
		return
	end
	switchCooldown[inst] = os.clock() + 15
	Crew.cue("flashOn", inst:IsA("BasePart") and inst.Position or nil)
	if Final.dark[roomId] then
		setDark(roomId, false)
		Crew.toast(s.player, "Lampu bagian " .. roomId .. " menyala lagi.", "good")
	else
		Crew.toast(s.player, "Lampu bagian ini sudah menyala.", "info")
	end
end

-- Hold E on a safe: three bundles of cash.
function Final.safe(s: any, held: number)
	if not Final.active or s.status ~= "alive" or held < 3.6 then
		return
	end
	local char = s.player.Character
	if not char then
		return
	end
	local best, bestD = nil, math.huge
	for _, f in ctx.Night.house.model.Furniture:GetChildren() do
		if f.Name == "BrankasBesar" then
			local d = (f:GetPivot().Position - char:GetPivot().Position).Magnitude
			if d < bestD then
				best, bestD = f, d
			end
		end
	end
	if not best or bestD > 12 then
		return
	end
	if best:GetAttribute("Opened") then
		Crew.toast(s.player, "Brankas ini sudah kosong.", "info")
		return
	end
	best:SetAttribute("Opened", true)
	local pos = best:GetPivot().Position
	Crew.cue("doorFast", pos)
	Noise.emit(pos, 14, { kind = "safe", player = s.player })
	ctx.Night.addWrath(6, { source = "safe" })
	local front = best:GetPivot() * CF(0, 0, -2.6)
	for i = 1, 3 do
		local rec = Loot.makeRecord("UangTunai", Random.new(), {})
		Loot.placeRecord(rec, CF(front.Position + V((i - 2) * 1.2, 0, 0)))
	end
	Crew.toast(s.player, "Brankas terbuka: tiga gepok uang!", "good")
end

-- E at the furnace with an item in your hands: a kept haunted item is burnt.
function Final.burn(s: any)
	if not Final.active then
		return
	end
	local rec = s.hands
	if not rec then
		Crew.toast(s.player, "Bawa barang Berpenghuni simpananmu ke sini.", "info")
		return
	end
	if rec.verdict ~= "Berpenghuni" then
		Crew.toast(s.player, "Tungku hanya menerima barang yang berpenghuni.", "warn")
		return
	end
	Loot.release(s, "place")
	if rec.model then
		rec.model:Destroy()
		rec.model = nil
	end
	Loot.items[rec.uid] = nil
	Final.burnt += 1
	local furnace = ctx.Night.house.model.Furniture:FindFirstChild("Tungku")
	local pos = furnace and furnace:GetPivot().Position or V()
	Crew.cue("breakAll", pos)
	Crew.cue("whisperName", pos)
	Crew.toast(nil, string.format("Barang dibakar (%d/%d). Arwah pemiliknya pulang.", Final.burnt, Final.needed), "good")
	if Final.burnt >= Final.needed then
		Final.active = false
		ctx.Night.finish("burn")
	end
end

-- Called instead of the appraisal when the last night ends.
function Final.result(result: any)
	local st = ctx.Run.state
	Final.active = false
	token += 1
	st.pelunasan = false
	if result.reason == "burn" then
		ctx.Run.ending("B")
		return
	end
	if result.allLost then
		ctx.Run.ending("C")
		return
	end
	local total = st.kas
	for _, rec in result.bed do
		total += Loot.estimate(rec)
	end
	if total >= Final.target() then
		st.kas = total - Final.target()
		ctx.Run.ending("A")
	else
		ctx.Run.ending("C")
	end
end

return Final
