-- Malam Nol (GDD 12): the first night in Rumah Petak with Mandor Udin on the radio. Each
-- step teaches one thing by doing it, with no long text screens:
--   1. take the alarm clock and put it in the bed        -> only the bed is safe
--   2. lift the ceramic plate and drop it on purpose     -> fragile things and noise
--   3. hear three knocks, shut the door, Bu Kos passes   -> Penunggu have rules
--   4. hide in a wardrobe and hold your breath           -> hiding
--   5. see the candle-lit jewellery box: "not yet"       -> the Pusaka and its pull
--   6. go home, appraise, meet a haunted item            -> Jual / Ruwat / Simpan
-- Nobody can be caught in Malam Nol, and the house never hunts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Items)
local Crew = require(script.Parent.Crew)
local Loot = require(script.Parent.Loot)

local Tutorial = {}

local V = Vector3.new
local CF = CFrame.new

local ctx: any = nil
Tutorial.active = false
Tutorial.step = 0
local token = 0
local plate: any = nil

function Tutorial.init(c: any)
	ctx = c
end

local function say(text: string)
	Crew.pushAll("Radio", { from = "Mandor Udin", text = text })
end

local function place(id: string, localPos: Vector3, verdict: string?): any
	local house = ctx.Night.house
	local rec = Loot.makeRecord(id, Random.new(), {})
	rec.verdict = verdict or "Bersih"
	rec.room = ctx.Night.house.def.id
	Loot.placeRecord(rec, CF(house.origin + localPos))
	return rec
end

local function anyone(pred: (any) -> boolean): any
	for _, s in Crew.list() do
		if pred(s) then
			return s
		end
	end
	return nil
end

local function doorBetween(a: string, b: string): Model?
	for _, d in ctx.Night.house.doors do
		if (d.a == a and d.b == b) or (d.a == b and d.b == a) then
			return d.model
		end
	end
	return nil
end

local function waitUntil(my: number, cond: () -> boolean, timeout: number?): boolean
	local t0 = os.clock()
	while token == my and ctx.Night.active do
		if cond() then
			return true
		end
		if timeout and os.clock() - t0 > timeout then
			return true
		end
		task.wait(0.4)
	end
	return false
end

local function run(my: number)
	task.wait(3)
	local house = ctx.Night.house
	-- 1. only the bed is safe
	Tutorial.step = 1
	local clock = place("JamWeker", V(8, 2.75, 28.4))
	say("Selamat datang di kru, anak baru. Ambil jam weker di meja ruang tamu (E), lalu bawa keluar dan masukkan ke bak pick-up.")
	if not waitUntil(my, function()
		return clock.banked
	end) then
		return
	end
	-- 2. fragile things and noise
	Tutorial.step = 2
	plate = place("PiringKeramik", V(11.5, 2.75, 7.4))
	say("Bagus. Barang hanya aman kalau sudah di bak. Sekarang angkat piring keramik di meja dapur, lalu jatuhkan dengan Q. Dengarkan suaranya.")
	if not waitUntil(my, function()
		return plate.cracks > 0 or plate.broken or plate.lastRelease == "drop" or plate.lastRelease == "throw"
	end) then
		return
	end
	-- 3. Penunggu have rules
	Tutorial.step = 3
	say("Barang rapuh retak kalau jatuh, dan suaranya memanggil. Sst... dengar ketukan tiga kali? Itu Bu Kos. Masuk ke Kamar 1 dan TUTUP pintunya, pelan-pelan.")
	local bukos = ctx.Haunt.ghosts[1]
	if bukos then
		bukos.active = true
		bukos.nextRound = 0
		bukos:setState("Patrol")
	end
	local door = doorBetween("A", "L")
	if not waitUntil(my, function()
		return anyone(function(s)
			local char = s.player.Character
			local room = char and ctx.Night.house and require(script.Parent.HouseBuilder).roomAt(house, char:GetPivot().Position)
			return room == "A" and door ~= nil and not door:GetAttribute("Open")
		end) ~= nil
	end, 60) then
		return
	end
	say("Dia memeriksa kamar yang pintunya terbuka. Pintu tertutup, kamu aman. Tunggu sampai gemerincing kuncinya menjauh...")
	task.wait(7)
	-- 4. hiding
	Tutorial.step = 4
	say("Kalau dia mendekat, sembunyi. Masuk ke lemari di kamar ini (E), lalu tahan napas dengan SPASI saat dia dekat. Jangan kelamaan, nanti batuk.")
	if not waitUntil(my, function()
		return anyone(function(s)
			return s.hide ~= nil and s.holding
		end) ~= nil
	end, 90) then
		return
	end
	task.wait(2)
	-- 5. the Pusaka
	Tutorial.step = 5
	say("Keluar dari lemari (E). Lihat kotak perhiasan bercahaya lilin di meja pojok itu? Itu Pusaka. Harganya mahal, tapi rumah akan murka. Itu jangan dulu.")
	local pusaka = Loot.pusaka
	waitUntil(my, function()
		if not pusaka or not pusaka.model then
			return true
		end
		local p = pusaka.model:GetPivot().Position
		return anyone(function(s)
			local char = s.player.Character
			return char ~= nil and s.hide == nil and (char:GetPivot().Position - p).Magnitude < 9
		end) ~= nil
	end, 40)
	-- 6. home and the appraisal
	Tutorial.step = 6
	say("Cukup untuk latihan. Kembali ke pick-up, masuk kabin (E pada pintu mobil), lalu tahan E untuk menyalakan mesin. Kita taksir barangnya di gudang.")
end

function Tutorial.start()
	token += 1
	Tutorial.active = true
	Tutorial.step = 0
	plate = nil
	-- Bu Kos rests until step 3
	local bukos = ctx.Haunt.ghosts[1]
	if bukos then
		bukos.nextRound = os.clock() + 9999
	end
	task.spawn(run, token)
end

-- Loot: the Pusaka stays where it is in Malam Nol.
function Tutorial.blocksPickup(rec: any, s: any): boolean
	if Tutorial.active and rec.class == "Pusaka" then
		say("Itu jangan dulu! Pusaka membuat seisi rumah memburumu. Nanti, kalau kru sudah siap.")
		Crew.toast(s.player, "Pusaka: jangan dulu (Malam Nol).", "warn")
		return true
	end
	return false
end

-- The appraisal after Malam Nol always shows one haunted item.
function Tutorial.fixBed(bed: { any })
	for _, rec in bed do
		if rec.verdict == "Berpenghuni" then
			return
		end
	end
	local best = nil
	for _, rec in bed do
		if Items.CLASSES[rec.class] and rec.class ~= "Rongsok" then
			best = rec
		end
	end
	best = best or bed[1]
	if best then
		best.verdict = "Berpenghuni"
	end
end

function Tutorial.finish()
	token += 1
	Tutorial.active = false
	Tutorial.step = 0
end

return Tutorial
