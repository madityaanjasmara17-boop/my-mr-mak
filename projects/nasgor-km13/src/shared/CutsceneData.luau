-- Shot lists for the prologue and the seven endings ("7 Ending & Cutscene" tab).
-- cam: a Config.CAMERA point, "Black", or "Keep" (an event places the camera).
-- to: camera point to tween to during the shot. event: a CutsceneEvents handler.
-- caption: narration; line = { speaker, text }; scary shots are skipped in gentle mode.

local CutsceneData = {}

CutsceneData.Prolog = {
	title = "NASI GORENG KM 13",
	shots = {
		{ dur = 5, cam = "Black", event = "PrologSetup", caption = "Jalan Lintas Kemuning, KM 13. Tiga bulan lalu.", sfx = "crickets" },
		{ dur = 7, cam = "C7", to = "C1", event = "TarpGlow" },
		{ dur = 6, cam = "C3", event = "KartoCook" },
		{ dur = 8, cam = "Hands", event = "KartoWrite", line = { "Pak Karto", "(berbisik) Maafin Bapak, Le." } },
		{ dur = 6, cam = "C4", event = "BanyanEyes" },
		{ dur = 6, cam = "C5", event = "LampFlicker3" },
		{ dur = 4, cam = "C3", event = "KartoTurn" },
		{ dur = 2, cam = "Black", sfx = "creak", scary = true },
		{ dur = 8, cam = "C1", event = "MorningEmpty", caption = "Sukarto, 52 tahun. Hilang." },
		{ dur = 8, cam = "C6", to = "C5", event = "DimasArrives", lines = {
			{ "Ibu (telepon)", "Kalau capek, pulang ya, Mas." },
			{ "Dimas", "Iya, Bu. Cuma sampai subuh. Dimas janji pulang." },
		} },
		{ dur = 8, cam = "C3", event = "DimasDrawer", caption = "Di laci gerobak: sebuah buku. \"Untuk Le.\"" },
		{ dur = 6, cam = "C3", to = "Gameplay", event = "Title" },
	},
}

CutsceneData.E1 = {
	title = "ENDING 1/7 — PELANGGAN TERAKHIR",
	tagline = "Kamu tidak pulang.",
	badge = "Tidak Pulang",
	shots = {
		{ dur = 3, cam = "Gameplay", event = "LightsOut" },
		{ dur = 4, cam = "Gameplay", to = "Behind", event = "TurnAround", scary = true },
		{ dur = 2, cam = "Black", sfx = "stinger", scary = true },
		{ dur = 8, cam = "C1", event = "DawnEmptyCart" },
		{ dur = 6, cam = "Phone", event = "PhoneBuzz", caption = "IBU memanggil..." },
		{ dur = 10, cam = "C3", event = "NewSeller", caption = "Malam berikutnya." },
		{ dur = 10, cam = "C1", to = "C1Near", event = "PlayerGhostWalks" },
		{ dur = 7, cam = "Keep", event = "AvatarFace", line = { "???", "Mas... nasi goreng satu. Jangan pakai garam." } },
		{ dur = 4, cam = "Black", endCard = true },
	},
}

CutsceneData.E2 = {
	title = "ENDING 2/7 — GULUNG TIKAR",
	tagline = "Warungnya pindah. Pembelinya ikut.",
	badge = "Disita",
	shots = {
		{ dur = 6, cam = "C1", event = "PickupArrives" },
		{ dur = 8, cam = "C3", event = "JagoPoints", line = { "Bang Jago", "Dua kali nunggak, Mas. Perjanjian ya perjanjian." } },
		{ dur = 6, cam = "Keep", event = "DimasHugsBook", line = { "Dimas", "Ini gerobak Bapak saya, Bang..." } },
		{ dur = 8, cam = "C5", event = "CartTaken" },
		{ dur = 8, cam = "C8", event = "DimasSitsPatok" },
		{ dur = 6, cam = "C4", event = "BanyanNods" },
		{ dur = 10, cam = "Warehouse", event = "WarehouseCart" },
		{ dur = 4, cam = "WokWarehouse", event = "WarehouseWok", scary = true },
		{ dur = 4, cam = "Black", endCard = true },
	},
}

CutsceneData.E3 = {
	title = "ENDING 3/7 — JALAN TANPA UJUNG",
	tagline = "Dari KM 13 tidak ada jalan pulang. Hanya jalan kembali.",
	badge = "KM 13 Selamanya",
	shots = {
		{ dur = 6, cam = "C8", event = "DimasPassesPatok" },
		{ dur = 8, cam = "Keep", event = "DimasRunsFog" },
		{ dur = 8, cam = "C1", event = "DoubleCooks", line = { "\"Dimas\"", "Mau pesan, Mas?" } },
		{ dur = 8, cam = "Keep", event = "DimasLooksBack" },
		{ dur = 10, cam = "C7", to = "C7High", event = "RibbonRoad" },
		{ dur = 10, cam = "C6", event = "UcupWatches", line = { "Ucup", "Mas Dimas mau ke mana?" } },
		{ dur = 12, cam = "C7High", event = "TinyDimas" },
		{ dur = 8, cam = "Patok", event = "PatokNumbers" },
		{ dur = 4, cam = "Black", endCard = true },
	},
}

CutsceneData.E4 = {
	title = "ENDING 4/7 — WAJAH BAPAK",
	tagline = "Yang pulang bukan kamu.",
	badge = "Bukan Bapak",
	shots = {
		{ dur = 6, cam = "C3", event = "PlateToBapak", line = { "Bapak", "Makasih, Dimas." } },
		{ dur = 4, cam = "Keep", event = "BapakWood", scary = true },
		{ dur = 6, cam = "C2", event = "RootsWrap", scary = true },
		{ dur = 6, cam = "C1", event = "DimasSmiles" },
		{ dur = 10, cam = "House", event = "IbuHugs", line = { "Ibu", "Mas... kamu pulang." } },
		{ dur = 8, cam = "HouseIn", event = "YellowEyes", line = { "Dimas", "Iya, Bu. Bapak titip salam." } },
		{ dur = 12, cam = "C4", event = "FaceInTrunk", caption = "(bisikan dari batang: \"Bu... Bu...\")" },
		{ dur = 10, cam = "C3", event = "GhostQueue" },
		{ dur = 4, cam = "Black", endCard = true },
	},
}

CutsceneData.E5 = {
	title = "ENDING 5/7 — LARIS MANIS",
	tagline = "Rezeki yang dipinjam selalu ditagih.",
	badge = "Pedagang Pintar",
	shots = {
		{ dur = 8, cam = "C4", event = "MbahOffersPlate", line = { "Mbah Beringin", "Satu suap. Itu tanda tanganmu." } },
		{ dur = 6, cam = "Keep", event = "DimasEats" },
		{ dur = 6, cam = "C2", event = "KartoFalls", line = { "Pak Karto", "Le... apa yang kamu lakukan..." } },
		{ dur = 14, cam = "C1", event = "BusyMontage", caption = "Bulan-bulan berikutnya." },
		{ dur = 8, cam = "C3", event = "KartoSilent" },
		{ dur = 6, cam = "Black", caption = "Dua puluh satu tahun kemudian." },
		{ dur = 12, cam = "Restaurant", event = "Restaurant" },
		{ dur = 10, cam = "C3", event = "BimaRuns", line = { "Bima", "Yah, pohonnya manggil Bima!" } },
		{ dur = 8, cam = "Keep", event = "OldDimas", line = { "Mbah Beringin", "(berbisik) Sudah waktunya." } },
		{ dur = 4, cam = "Black", endCard = true },
	},
}

CutsceneData.E6 = {
	title = "ENDING 6/7 — PENJAGA KM 13",
	tagline = "Ada yang harus menjaga mereka sampai pulang.",
	badge = "Penjaga",
	shots = {
		{ dur = 8, cam = "C2", event = "DimasToTree", line = { "Dimas", "Ambil aku. Lepaskan Bapak." } },
		{ dur = 6, cam = "C4", event = "TrunkOpens", line = { "Pak Karto", "Le! Jangan, Le!" } },
		{ dur = 8, cam = "Keep", event = "ApronSlips" },
		{ dur = 8, cam = "C4", event = "DimasEnters", line = { "Dimas", "Bilang Ibu, Dimas pulang telat." } },
		{ dur = 10, cam = "C1", event = "KartoHugsApron" },
		{ dur = 10, cam = "C3", event = "DaySale", caption = "BUKA SIANG. MALAM TUTUP." },
		{ dur = 14, cam = "C4", event = "SpiritStall" },
		{ dur = 10, cam = "C2", event = "PassengersRise", line = { "Penumpang", "Terima kasih, Mas." } },
		{ dur = 6, cam = "Keep", event = "SpiritSmile" },
		{ dur = 4, cam = "Black", endCard = true },
	},
}

CutsceneData.E7 = {
	title = "ENDING 7/7 — BAPAK PULANG",
	tagline = "Utang lunas. Subuh pertama yang tenang.",
	badge = "Subuh Pertama",
	shots = {
		{ dur = 8, cam = "C3", event = "PenebusCook", line = { "Dimas", "Ini gratis. Buat Bapak-Ibu semua." } },
		{ dur = 8, cam = "C1", event = "PassengersWait" },
		{ dur = 10, cam = "C2", event = "PassengersEat", line = { "Penumpang tua", "Akhirnya... makan malam." } },
		{ dur = 8, cam = "C4", event = "MbahRages", line = { "Mbah Beringin", "ITU BUKAN UNTUK MEREKA!" } },
		{ dur = 8, cam = "Stove", event = "BurnLetter" },
		{ dur = 8, cam = "C2", event = "PassengersAscend" },
		{ dur = 8, cam = "C4", event = "MbahCollapses" },
		{ dur = 8, cam = "Keep", event = "KartoReturns", lines = { { "Pak Karto", "Le..." }, { "Dimas", "Bapak." } } },
		{ dur = 14, cam = "C1", event = "BreakfastTogether", line = { "Pak Karto", "Mulai besok kita buka siang saja, Le." } },
		{ dur = 10, cam = "C6", event = "Plaque", caption = "\"Mengenang 23 penumpang Sinar Kemuning, 1998.\"" },
		{ dur = 10, cam = "House", event = "HomeTogether", line = { "Ibu", "Pulang juga kalian." } },
		{ dur = 6, cam = "Black", endCard = true },
		{ dur = 4, cam = "Keep", event = "CatBlink", sfx = "meow", postCredit = true },
	},
}

CutsceneData.ORDER = { "E1", "E2", "E3", "E4", "E5", "E6", "E7" }

return CutsceneData
