-- The seven nights (GDD §6), the environment anomalies L01-L14 and the seeded schedule.
-- New anomalies always appear once in the first third of the night with every tell
-- ("intro"); later appearances use the subtler variant.

local Config = require(script.Parent.Config)
local Customers = require(script.Parent.Customers)
local Rules = require(script.Parent.Rules)
local Util = require(script.Parent.Util)

local Nights = {}

Nights.TITLES = {
	"Buka Lapak",
	"Bau Kamboja",
	"Tamu Besar",
	"Pesanan Antar",
	"Bus Terakhir",
	"Wajah yang Sama",
	"Malam Satu Suro",
}

-- Environment anomalies. `limit` = seconds to close the tarp; `leave` = seconds it takes
-- to clear once the tarp is down.
Nights.ENV = {
	L01 = { name = "Lampu kedip 3×", night = 1, limit = 12, leave = 6, start = "[lampu jalan berkedip]", late = "Kepala terbalik muncul di atas lampu jalan." },
	L02 = { name = "Tek-tek dari gelap", night = 2, limit = 15, leave = 7, start = "[tek-tek... dari arah halte]", late = "Ada gerobak kedua di halte." },
	L03 = { name = "Papan menu berubah", night = 3, limit = 15, leave = 6, start = "[papan menu berderit]", late = "Papan menu jatuh." },
	L04 = { name = "Patok KM 31", night = 4, limit = 20, leave = 6, start = "[angin berhenti]", late = "Ada langkah di belakangmu." },
	L05 = { name = "Wajan berisi kembang", night = 4, limit = 10, leave = 5, start = "[wajan berdesis aneh]", late = "Masakanmu berubah jadi kembang." },
	L06 = { name = "Kucing berdiri", night = 2, limit = 15, leave = 6, start = "[kucing mendesis]", late = "\"Bapakmu titip salam.\"" },
	L07 = { name = "Radio 1998", night = 3, limit = 15, leave = 6, start = "[radio berganti siaran sendiri]", late = "Penyiar menyebut nama: \"...Sukarto.\"" },
	L08 = { name = "Kursi menghadap beringin", night = 4, limit = 20, leave = 6, start = "[kursi plastik bergeser]", late = "Kursi-kursi menunggu tamu dari pohon." },
	L09 = { name = "Bus tanpa sopir", night = 5, limit = 12, leave = 8, start = "[bus lewat tanpa suara mesin]", late = "Penumpang di jendela melambai." },
	L10 = { name = "Lampu jalan merah", night = 5, limit = 10, leave = 6, start = "[dengung listrik berubah]", late = "Sesuatu jatuh di atas terpal." },
	L11 = { name = "Hujan di atas tenda", night = 5, limit = 15, leave = 7, start = "[hujan... hanya di atas tenda]", late = "Air merah muda menetes dari terpal." },
	L12 = { name = "Bayangan ganda", night = 6, limit = 15, leave = 6, start = "[sesuatu meniru gerakanmu]", late = "Bayanganmu yang kedua tersenyum." },
	L13 = { name = "Telepon dari Bapak", night = 6, limit = 15, leave = 5, start = "[ponsel berdering: BAPAK]", late = "\"Le... jangan buka terpal...\"" },
	L14 = { name = "Dimas kedua", night = 6, limit = 15, leave = 6, start = "[ada yang berdiri di ujung jalan]", late = "Sosok itu tiba-tiba ada di depan gerobak." },
}

-- Night definitions. counts = {normals, anomalies}; `regulars` are the named normals, the
-- rest are random buyers. Anomalies listed in `new` get an introduction.
Nights.DEF = {
	[1] = {
		finish = Config.NIGHT1_END,
		authored = {
			{ at = 22.2, kind = "PakRT" },
			{ at = 22.6, kind = "BangUcok" },
			{ at = 23.1, kind = "Acak" },
			{ at = 23.5, kind = "pocong", intro = true },
			{ at = 24.0, kind = "Acak" },
			{ at = 24.45, kind = "Acak" },
		},
		env = { { at = 23.85, id = "L01" } },
	},
	[2] = {
		normals = 7,
		regulars = { "PakRT", "BangUcok", "MbakSari", "Rendi", "Tio", "Ucup" },
		anomalies = { "kuntilanak", "pocong" },
		new = { "kuntilanak" },
		env = { "L02", "L06" },
	},
	[3] = {
		normals = 7,
		regulars = { "PakRT", "BangUcok", "MbakSari", "Rendi", "Tio", "PakDarto" },
		anomalies = { "genderuwo", "tuyul", "kuntilanak" },
		new = { "genderuwo", "tuyul" },
		env = { "L03", "L07" },
		gas = true,
	},
	[4] = {
		normals = 7,
		regulars = { "PakRT", "BangUcok", "MbakSari", "Rendi", "Tio", "PakDarto", "Ucup" },
		anomalies = { "ojol", "nenek", "tuyul", "pocong" },
		new = { "ojol", "nenek" },
		env = { "L04", "L05", "L08" },
		gas = true,
	},
	[5] = {
		normals = 7,
		regulars = { "PakRT", "BangUcok", "Rendi", "Tio", "PakDarto" },
		anomalies = { "penumpang98", "sari_palsu", "genderuwo", "kuntilanak", "nenek" },
		new = { "penumpang98", "sari_palsu" },
		env = { "L09", "L10", "L11" },
		gas = true,
		jago = 23,
	},
	[6] = {
		normals = 6,
		regulars = { "PakRT", "Tio", "BangUcok", "Rendi", "PakDarto", "Ucup" },
		anomalies = { "kembaran", "pakrt_palsu", "tio_palsu", "ojol", "tuyul", "sari_palsu" },
		new = { "kembaran", "pakrt_palsu", "tio_palsu" },
		env = { "L12", "L13", "L14" },
		gas = true,
	},
	[7] = {
		normals = 5,
		regulars = { "PakRT", "BangUcok", "Rendi", "Tio", "PakDarto" },
		anomalies = { "pocong", "kuntilanak", "genderuwo", "tuyul", "nenek", "ojol", "sari_palsu" },
		new = {},
		env = { "L01", "L06", "L10", "L12" },
		gas = true,
		last = Config.NIGHT7.lastCustomer,
	},
}

export type Entry = { at: number, kind: string, intro: boolean?, order: { [string]: any }?, seed: number? }
export type Schedule = {
	night: number,
	title: string,
	finish: number,
	customers: { Entry },
	env: { { at: number, id: string } },
	gasAt: number?,
	jagoAt: number?,
	quota: number,
	values: { number },
}

-- The order a customer places. Random buyers draw from the night's seed so the quota
-- shown at the briefing matches what will happen.
function Nights.orderFor(entry: Entry, rng: Random): { [string]: any }
	local def = Customers.get(entry.kind)
	if entry.kind == "Acak" then
		return Customers.randomOrder(rng)
	end
	if def.subtle and not entry.intro and not def.human then
		return Util.copy(def.subtle)
	end
	return Util.copy(def.order)
end

function Nights.generate(night: number, seed: number): Schedule
	local def = Nights.DEF[night]
	local rng = Random.new(seed + night * 7919)
	local finish = def.finish or Config.NIGHT_END
	local customers: { Entry } = {}
	local env = {}

	if def.authored then
		for _, e in def.authored do
			table.insert(customers, { at = e.at, kind = e.kind, intro = e.intro })
		end
		for _, e in def.env do
			table.insert(env, { at = e.at, id = e.id })
		end
	else
		-- Slots spread evenly from 22:12 to the last arrival, with a little jitter.
		local lastArrival = if def.last then def.last - 0.2 else 27.6
		local normals: { string } = {}
		for _, kind in def.regulars do
			table.insert(normals, kind)
		end
		while #normals < def.normals do
			table.insert(normals, "Acak")
		end
		-- Pak Darto always comes at 01:00 sharp; Ucup's visit is a fixed beat too.
		local fixed: { Entry } = {}
		local pool: { string } = {}
		for _, kind in normals do
			if kind == "PakDarto" then
				table.insert(fixed, { at = 25.0, kind = kind })
			else
				table.insert(pool, kind)
			end
		end
		local olds: { string } = {}
		local intros: { string } = {}
		for _, kind in def.anomalies do
			if table.find(def.new, kind) then
				table.insert(intros, kind)
			else
				table.insert(olds, kind)
			end
		end
		Util.shuffle(pool, rng)
		Util.shuffle(olds, rng)
		local slotCount = #pool + #olds + #intros
		local first = 22.2
		local step = (lastArrival - first) / math.max(1, slotCount - 1)
		local slots: { number } = {}
		for i = 0, slotCount - 1 do
			local at = first + step * i + rng:NextNumber(-0.06, 0.06)
			-- leave room for Pak Darto at 01:00
			if #fixed > 0 and math.abs(at - 25.0) < 0.2 then
				at = if at < 25.0 then 24.78 else 25.22
			end
			table.insert(slots, at)
		end
		-- Introductions go in the first third (never the very first customer).
		-- wide enough for every introduction even on nights with three new anomalies
		local third = math.max(#intros + 1, math.floor(#slots / 3))
		local order: { string? } = table.create(#slots)
		local introSlots = {}
		for i = 2, third do
			table.insert(introSlots, i)
		end
		Util.shuffle(introSlots, rng)
		local introAt = {}
		for i, kind in intros do
			local slot = introSlots[i] or (third + i)
			order[slot] = kind
			introAt[slot] = true
		end
		local rest: { string } = {}
		for _, k in pool do
			table.insert(rest, k)
		end
		for _, k in olds do
			table.insert(rest, k)
		end
		Util.shuffle(rest, rng)
		-- Keep repeated anomalies out of the first slot so the night opens gently.
		if #rest > 1 and not Customers.get(rest[1]).human then
			for i = 2, #rest do
				if Customers.get(rest[i]).human then
					rest[1], rest[i] = rest[i], rest[1]
					break
				end
			end
		end
		local r = 1
		for i = 1, #slots do
			if not order[i] then
				order[i] = rest[r]
				r += 1
			end
		end
		for i, at in slots do
			local kind = order[i]
			if kind then
				table.insert(customers, { at = at, kind = kind, intro = introAt[i] == true })
			end
		end
		for _, f in fixed do
			table.insert(customers, f)
		end
		table.sort(customers, function(a, b)
			return a.at < b.at
		end)

		-- Environment anomalies spread over the night, at least ~40 game minutes apart.
		local envFirst, envLast = 23.0, math.min(lastArrival + 0.3, finish - 0.6)
		local envStep = (envLast - envFirst) / math.max(1, #def.env)
		for i, id in def.env do
			local at = envFirst + envStep * (i - 0.5) + rng:NextNumber(-0.15, 0.15)
			table.insert(env, { at = at, id = id })
		end
		table.sort(env, function(a, b)
			return a.at < b.at
		end)
	end

	-- Orders and the quota.
	local values = {}
	for _, entry in customers do
		entry.seed = rng:NextInteger(1, 1e6)
		entry.order = Nights.orderFor(entry, rng)
		local cdef = Customers.get(entry.kind)
		if cdef.human and not (entry.order :: any).free then
			table.insert(values, Rules.orderValue(entry.order :: any))
		end
	end

	local gasAt = nil
	if def.gas then
		gasAt = rng:NextNumber(23.4, 25.5)
	end

	return {
		night = night,
		title = Nights.TITLES[night],
		finish = finish,
		customers = customers,
		env = env,
		gasAt = gasAt,
		jagoAt = def.jago,
		quota = Rules.quotaFor(values),
		values = values,
	}
end

-- Mode Lembur: endless random customers. Returns a fresh entry.
function Nights.lemburEntry(rng: Random, at: number): Entry
	local entry: Entry
	if rng:NextNumber() < 0.55 then
		local pool = { "pocong", "kuntilanak", "tuyul", "genderuwo", "ojol", "nenek", "sari_palsu", "pakrt_palsu", "tio_palsu", "kembaran" }
		entry = { at = at, kind = pool[rng:NextInteger(1, #pool)], intro = rng:NextNumber() < 0.3 }
	else
		local pool = { "PakRT", "BangUcok", "MbakSari", "Rendi", "Tio", "Acak", "Acak", "Acak" }
		entry = { at = at, kind = pool[rng:NextInteger(1, #pool)] }
	end
	entry.seed = rng:NextInteger(1, 1e6)
	entry.order = Nights.orderFor(entry, rng)
	return entry
end

Nights.LEMBUR_ENV = { "L01", "L02", "L03", "L04", "L06", "L07", "L08", "L09", "L10", "L11", "L12", "L13", "L14" }

return Nights
