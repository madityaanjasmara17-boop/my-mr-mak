-- Customer kinds: regulars, random buyers and anomalies. Orders, answers to the three
-- questions (TANYA) and the lines they say are taken from the GDD bestiary.

local Customers = {}

Customers.QUESTIONS = { "Dari mana, Mas?", "Biasanya pesan apa?", "Garamnya gimana?" }
Customers.QUESTION_KEYS = { "dari", "biasa", "garam" }

export type Def = {
	id: string,
	name: string,
	human: boolean,
	from: string, -- S1, S2, Halte, Banyan, Makam, Side, Bus
	step: string, -- footstep style heard while walking
	speed: number?,
	order: { [string]: any },
	subtle: { [string]: any }?, -- order used after the introduction
	answers: { [string]: string },
	served: string?,
	closed: string?,
	mirror: string?,
	eatHere: boolean?,
	patience: number?,
}

local KINDS: { [string]: Def } = {}

-- Regulars -----------------------------------------------------------------------------
KINDS.PakRT = {
	id = "PakRT",
	name = "Pak RT Joko",
	human = true,
	from = "S2",
	step = "step",
	order = { menu = "biasa", extras = { garam = true }, text = "Nasi goreng biasa satu, Mas Dimas. Garamnya dikit aja, darah tinggi." },
	answers = {
		dari = "Dari rumah, Mas. Habis ronda keliling.",
		biasa = "Biasa, nasi goreng biasa. Garamnya dikit.",
		garam = "Dikit aja, Mas. Darah tinggi saya kambuh terus.",
	},
	served = "Makasih, Mas. Salam buat ibumu, ya.",
}

KINDS.BangUcok = {
	id = "BangUcok",
	name = "Bang Ucok",
	human = true,
	from = "S1",
	step = "step",
	order = { menu = "spesial", qty = 2, bungkus = true, text = "Spesial dua bungkus, Mas! Uangnya pas, nih." },
	answers = {
		dari = "Dari pelabuhan, Mas. Bawa truk sampai pagi.",
		biasa = "Spesial dua bungkus, kayak biasa! Satu buat kernet.",
		garam = "Normal aja, Mas. Asin itu enak, hahaha!",
	},
	served = "Mantap! Hahaha... hati-hati, Mas. Jalan ini sepi banget.",
}

KINDS.MbakSari = {
	id = "MbakSari",
	name = "Mbak Sari",
	human = true,
	from = "S2",
	step = "step",
	eatHere = true,
	order = { menu = "spesial", extras = { sayur = true }, text = "Spesial satu, makan sini ya, Mas. Tanpa sayur." },
	answers = {
		dari = "Dari rumah sakit, baru selesai shift malam.",
		biasa = "Spesial, makan di sini. Capek kalau dibungkus.",
		garam = "Biasa aja, Mas.",
	},
	served = "Makasih... Pasien di bangsal tiga ngigau terus soal bus. Serem, deh.",
}

KINDS.Rendi = {
	id = "Rendi",
	name = "Rendi",
	human = true,
	from = "S1",
	step = "step",
	order = { menu = "biasa", extras = { telur = true }, text = "Biasa pakai telur satu, Mas. Orderan lagi sepi." },
	answers = {
		dari = "Lagi narik, Mas. JekNesia sepi banget malam ini.",
		biasa = "Biasa pakai telur. Helmnya saya lepas dulu, ya.",
		garam = "Garam biasa aja.",
	},
	served = "Makasih, Mas. Bapakmu dulu sering ngasih makan Ucup... tapi belakangan Bapakmu kelihatan takut sama apa-apa.",
}

KINDS.Tio = {
	id = "Tio",
	name = "Tio",
	human = true,
	from = "S2",
	step = "step",
	order = { menu = "biasa", extras = { pedas = true }, text = "Nasi goreng pedas satu, Mas. Biar melek ngerjain skripsi." },
	answers = {
		dari = "Dari kampus, Mas. Revisi skripsi lagi, bab tiga.",
		biasa = "Pedas, Mas. Yang bikin melek.",
		garam = "Garam normal aja.",
	},
	served = "Hahaha, makasih. Dosen pembimbingku hilang, katanya. Revisi nggak kelar-kelar.",
}

KINDS.PakDarto = {
	id = "PakDarto",
	name = "Pak Darto",
	human = true,
	from = "S1",
	step = "step",
	order = { menu = "spesial", text = "Spesial satu, Mas. Jam satu tepat, kayak biasa." },
	answers = {
		dari = "Dari pos satpam, Mas. Jaga malam.",
		biasa = "Spesial, jam satu tepat. Dari dulu begitu.",
		garam = "Garam biasa.",
	},
	served = "Tahun '98 saya jaga di pos dekat sini. Dengar rem bus berdecit... lalu hening. Sejak itu saya nggak suka lewat KM 13.",
}

KINDS.Ucup = {
	id = "Ucup",
	name = "Ucup",
	human = true,
	from = "Halte",
	step = "small",
	order = { menu = "biasa", free = true, text = "Mas... Ucup cuma punya dua ribu. Boleh setengah porsi aja?" },
	answers = {
		dari = "Dari halte, Mas. Ucup tidur sama Bapak di sana.",
		biasa = "Ucup... apa aja, Mas. Yang penting kenyang.",
		garam = "Ucup suka asin, Mas!",
	},
	served = "Makasih, Mas! Nanti Ucup bilangin Bapak. Pak Karto juga dulu baik.",
	closed = "...nggak apa-apa, Mas.",
}

-- Random human buyers.
KINDS.Acak = {
	id = "Acak",
	name = "Pembeli",
	human = true,
	from = "S1",
	step = "step",
	order = {},
	answers = {},
	served = "Makasih, Mas.",
}

Customers.RANDOM_ANSWERS = {
	dari = {
		"Dari pabrik, Mas, baru pulang shift.",
		"Dari kota, mau pulang kampung.",
		"Habis nganter barang, Mas.",
		"Dari rumah saudara di bawah.",
		"Nyari angin, Mas. Nggak bisa tidur.",
	},
	biasa = {
		"Biasa aja, Mas. Jarang ke sini.",
		"Apa aja yang cepet.",
		"Baru pertama kali lewat sini, Mas.",
	},
	garam = { "Garam biasa aja.", "Normal, Mas.", "Agak asin boleh." },
}
Customers.RANDOM_SERVED = {
	"Makasih, Mas.",
	"Wah, wangi. Makasih, ya.",
	"Mantap. Laris terus, Mas.",
	"Makasih. Hati-hati jaga malam sendirian.",
}

-- Anomalies ----------------------------------------------------------------------------
KINDS.pocong = {
	id = "pocong",
	name = "Pembeli",
	human = false,
	from = "S1",
	step = "hop",
	speed = 3,
	order = { menu = "biasa", bungkus = true, text = "Nasi goreng... dibungkus... yang rapat ya, Mas. Jangan pakai garam." },
	subtle = { menu = "biasa", bungkus = true, text = "Nasi goreng... bungkus... satu." },
	answers = {
		dari = "Dari... bawah.",
		biasa = "Yang... dibungkus... rapat.",
		garam = "Jangan... pakai... garam.",
	},
	served = "...",
}

KINDS.kuntilanak = {
	id = "kuntilanak",
	name = "Mbak-mbak",
	human = false,
	from = "Halte",
	step = "silent",
	speed = 4,
	order = { menu = "biasa", text = "Nasinya jangan pakai garam, Mas. Taburi kembang saja... hihihi." },
	subtle = { menu = "biasa", text = "Nasi goreng satu, Mas..." },
	answers = {
		dari = "Dari pohon kamboja, Mas... hihihi.",
		biasa = "Nasi... taburi kembang.",
		garam = "Jangan garam... nanti perih... hihihi.",
	},
	served = "Hihihi...",
}

KINDS.tuyul = {
	id = "tuyul",
	name = "Anak kecil",
	human = false,
	from = "Side",
	step = "small",
	speed = 9,
	order = { menu = "biasa", free = true, text = "Mas... aku lapar... ini ada koin emas." },
	subtle = { menu = "biasa", free = true, text = "Mas... lapar..." },
	answers = {
		dari = "Dari... sana. Gelap.",
		biasa = "Apa aja, Mas. Nanti dibayar koin emas.",
		garam = "Nggak usah garam...",
	},
	served = "Hihihihi...",
}

KINDS.genderuwo = {
	id = "genderuwo",
	name = "Pembeli",
	human = false,
	from = "S2",
	step = "heavy",
	speed = 5,
	order = { menu = "biasa", qty = 10, text = "SEPULUH PORSI. MAKAN SINI. AKU MASUK KE DALAM, YA." },
	subtle = { menu = "biasa", qty = 10, text = "Sepuluh porsi. Aku masuk, ya." },
	answers = {
		dari = "DARI DALAM.",
		biasa = "SEPULUH PORSI.",
		garam = "TANPA GARAM.",
	},
	served = "...",
}

KINDS.ojol = {
	id = "ojol",
	name = "Driver JekNesia",
	human = false,
	from = "S1",
	step = "step",
	order = { menu = "biasa", bungkus = true, text = "Satu bungkus, Mas. Antar ke Makam Kemuning, Blok C nomor 13." },
	subtle = { menu = "biasa", bungkus = true, text = "Satu bungkus, Mas. Diantar." },
	answers = {
		dari = "Antar pesanan, Mas. Yang pesan sudah nunggu lama sekali.",
		biasa = "Pesanan buat Makam Kemuning, Blok C nomor 13.",
		garam = "Yang pesan nggak suka garam.",
	},
	served = "...",
}

KINDS.nenek = {
	id = "nenek",
	name = "Nenek",
	human = false,
	from = "Makam",
	step = "drag",
	speed = 4,
	order = { menu = "biasa", bungkus = true, text = "Satu bungkus, Nak. Buat cucu saya yang tinggal di pohon." },
	subtle = { menu = "biasa", bungkus = true, text = "Satu bungkus, Nak." },
	answers = {
		dari = "Dari sana, Nak... dari makam.",
		biasa = "Buat cucu saya. Dia tinggal di pohon.",
		garam = "Jangan pakai garam, Nak. Cucu saya nggak suka.",
	},
	served = "Makasih, Nak... ini buat kamu.",
}

KINDS.penumpang98 = {
	id = "penumpang98",
	name = "Penumpang",
	human = false,
	from = "Bus",
	step = "drip",
	speed = 5.6,
	order = { menu = "biasa", qty = 3, text = "Tiga porsi. Cepat ya, Mas. Busnya mau berangkat." },
	answers = {
		dari = "Dari Sinar Kemuning. Kami mau pulang.",
		biasa = "Tiga porsi. Busnya mau berangkat.",
		garam = "Garam?... Kami lupa rasanya.",
	},
	served = "Terima kasih...",
}

KINDS.sari_palsu = {
	id = "sari_palsu",
	name = "Mbak Sari",
	human = false,
	from = "S2",
	step = "step",
	mirror = "SariPunggung",
	order = { menu = "spesial", text = "Nasi goreng satu, Mas. Shiftku belum selesai... sudah lama sekali." },
	answers = {
		dari = "Dari rumah sakit. Shiftku belum selesai, Mas. Sudah lama sekali.",
		biasa = "Seperti biasa.",
		garam = "Tanpa garam.",
	},
	served = "...",
}

KINDS.kembaran = {
	id = "kembaran",
	name = "???",
	human = false,
	from = "S2",
	step = "step",
	mirror = "KembaranTanpaWajah",
	order = { menu = "biasa", text = "Nasi goreng seperti biasa, ya, {name}." },
	answers = {
		dari = "Dari sini. Sama sepertimu.",
		biasa = "Seperti biasa, {name}. Kamu tahu.",
		garam = "Jangan pakai garam. Kamu tahu itu.",
	},
	served = "Sekarang giliranku.",
}

KINDS.pakrt_palsu = {
	id = "pakrt_palsu",
	name = "Pak RT Joko",
	human = false,
	from = "S2",
	step = "step",
	mirror = "Kosong",
	order = { menu = "biasa", text = "Nasi goreng biasa satu, Mas. Jangan pakai garam." },
	answers = {
		dari = "Dari rumah, Mas.",
		biasa = "Biasa.",
		garam = "Jangan pakai garam.",
	},
	served = "...",
}

KINDS.tio_palsu = {
	id = "tio_palsu",
	name = "Tio",
	human = false,
	from = "S2",
	step = "step",
	mirror = "Kosong",
	order = { menu = "biasa", extras = { pedas = true }, text = "Pedas satu. Skripsiku sudah selesai... tahun 1998." },
	answers = {
		dari = "Dari kampus. Dulu.",
		biasa = "Pedas. Seperti dulu.",
		garam = "Garam? Terserah.",
	},
	served = "...",
}

KINDS.bapak_palsu = {
	id = "bapak_palsu",
	name = "Bapak",
	human = false,
	from = "Banyan",
	step = "step",
	mirror = "BapakKayu",
	patience = 50,
	order = { menu = "biasa", text = "Dimas. Bapak pulang. Masakkan nasi goreng seperti biasa, ya." },
	answers = {
		dari = "Dari rumah, Dimas. Bapak pulang.",
		biasa = "Nasi goreng seperti biasa, Dimas.",
		garam = "Jangan pakai garam, Dimas.",
	},
	served = "Makasih, Dimas.",
}

Customers.KINDS = KINDS

Customers.ANOMALIES = {
	"pocong",
	"kuntilanak",
	"tuyul",
	"genderuwo",
	"ojol",
	"nenek",
	"penumpang98",
	"sari_palsu",
	"kembaran",
	"pakrt_palsu",
	"tio_palsu",
	"bapak_palsu",
}

-- A random order for "Acak" buyers. ~20% ask for "garam sedikit" (rule 4's trap).
function Customers.randomOrder(rng: Random): { [string]: any }
	local spesial = rng:NextNumber() < 0.4
	local extras = {
		telur = (not spesial) and rng:NextNumber() < 0.3 or nil,
		pedas = rng:NextNumber() < 0.35 or nil,
		sayur = rng:NextNumber() < 0.2 or nil,
		garam = rng:NextNumber() < 0.2 or nil,
	}
	local bungkus = rng:NextNumber() < 0.5
	local parts = { if spesial then "Nasi goreng spesial satu" else "Nasi goreng satu" }
	if extras.telur then
		table.insert(parts, "pakai telur")
	end
	if extras.pedas then
		table.insert(parts, "pedas")
	end
	if extras.sayur then
		table.insert(parts, "tanpa sayur")
	end
	if extras.garam then
		table.insert(parts, "garamnya sedikit aja")
	end
	local text = table.concat(parts, ", ") .. (if bungkus then ". Dibungkus, Mas." else ". Makan sini, Mas.")
	return { menu = if spesial then "spesial" else "biasa", extras = extras, bungkus = bungkus, text = text }
end

function Customers.get(kind: string): Def
	return KINDS[kind]
end

return Customers
