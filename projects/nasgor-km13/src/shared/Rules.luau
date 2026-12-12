-- Pure game rules: pricing, quota and ending decisions. No Instances, so they are easy
-- to test from the command bar.

local Config = require(script.Parent.Config)

local Rules = {}

export type Extras = { telur: boolean?, pedas: boolean?, sayur: boolean?, garam: boolean? }
export type Order = { menu: string, qty: number?, extras: Extras?, bungkus: boolean?, free: boolean? }

Rules.EXTRA_KEYS = { "telur", "pedas", "sayur", "garam" }
Rules.EXTRA_LABEL = { telur = "Telur", pedas = "Pedas", sayur = "Tanpa sayur", garam = "Garam sedikit" }

-- Order value used for the quota (before tips and mistakes).
function Rules.orderValue(order: Order): number
	if order.free then
		return 0
	end
	local base = if order.menu == "spesial" then Config.PRICE.spesial else Config.PRICE.biasa
	local extras = order.extras or {}
	if extras.telur then
		base += Config.PRICE.telur
	end
	return base * (order.qty or 1)
end

function Rules.extrasMatch(wanted: Extras?, given: Extras?): boolean
	local a, b = wanted or {}, given or {}
	for _, key in Rules.EXTRA_KEYS do
		if ((a :: any)[key] == true) ~= ((b :: any)[key] == true) then
			return false
		end
	end
	return true
end

-- Money paid for a served order: value, + tip if fast, - penalty if the extras are wrong.
function Rules.payment(order: Order, given: Extras?, cookSeconds: number): (number, boolean, boolean)
	if order.free then
		return 0, true, false
	end
	local value = Rules.orderValue(order)
	local correct = Rules.extrasMatch(order.extras, given)
	local tip = correct and cookSeconds < Config.TIP_SECONDS
	if tip then
		value += Config.PRICE.tip
	end
	if not correct then
		value = math.max(0, value - Config.PRICE.wrongExtras)
	end
	return value, correct, tip
end

-- Setoran = 70% of the value of every normal order tonight, rounded down to Rp 5.000.
function Rules.quotaFor(values: { number }): number
	local total = 0
	for _, v in values do
		total += v
	end
	return math.floor(total * Config.QUOTA_RATE / 5000) * 5000
end

-- Ending 1 is checked first, whenever a Tanda is given.
function Rules.afterMark(marks: number): string?
	if marks >= 3 then
		return "E1"
	end
	return nil
end

-- End-of-night quota check (nights 2-6). Returns the new arrears and the ending, if any.
function Rules.endOfNight(night: number, money: number, quota: number, arrears: number): (number, boolean, string?)
	if night >= 2 and night <= 6 and money < quota then
		arrears += 1
		if arrears >= 2 then
			return arrears, false, "E2"
		end
		return arrears, false, nil
	end
	return arrears, true, nil
end

-- Options at 04:15 on night 7, best first.
export type Option = { id: string, label: string, ending: string?, locked: boolean?, reason: string? }

function Rules.finalOptions(noteCount: number, kindness: number): { Option }
	local options: { Option } = {}
	if noteCount >= 7 then
		if kindness >= 2 then
			table.insert(options, { id = "Penebus", label = "Masak Nasi Goreng Penebus", ending = "E7" })
		else
			table.insert(options, { id = "Penebus", label = "Masak Nasi Goreng Penebus", locked = true, reason = "Hatimu belum ikhlas." })
		end
	end
	if noteCount >= 4 then
		table.insert(options, { id = "TukarNyawa", label = "\"Ambil aku. Lepaskan Bapak.\"", ending = "E6" })
	end
	table.insert(options, { id = "Lari", label = "Lari", ending = "E3" })
	return options
end

-- Marks for serving each kind of anomaly (nil = no Tanda; "E1"/"E4" = instant ending).
Rules.SERVE_MARKS = {
	pocong = 1,
	kuntilanak = 1,
	genderuwo = 2,
	ojol = 1,
	nenek = 1,
	penumpang98 = 1,
	sari_palsu = 1,
	pakrt_palsu = 1,
	tio_palsu = 1,
	tuyul = 0,
	kembaran = "E1",
	bapak_palsu = "E4",
}

return Rules
