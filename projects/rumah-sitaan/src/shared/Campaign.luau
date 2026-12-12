-- Houses, contracts, modifiers and Mandor tiers (GDD 7 and 8.3).

local Campaign = {}

-- 7.1 Houses. `ghosts` = the pool one main Penunggu is drawn from (`fixed` always comes).
Campaign.HOUSES = {
	Petak = {
		id = "Petak", name = "Rumah Petak Gang Mawar", size = "Kecil, 1 lantai, 7 ruang",
		ghosts = { "BuKos" }, value = 450,
		owner = "Keluarga Pak Harun menyewakan tiga kamar kos. Bu Sumi, pemilik kos, hilang tahun 2017 saat menagih.",
		feature = "Lorong lurus, banyak pintu.",
	},
	Jahit = {
		id = "Jahit", name = "Rumah Jahit Pak Darsa", size = "Sedang, 2 lantai",
		ghosts = { "Penjahit", "Cermin" }, value = 800,
		owner = "Toko jahit di depan, rumah di belakang dan di atas. Pak Darsa buta sejak muda; istrinya jarang terlihat keluar.",
		feature = "Tangga kayu berderit (suara ×1,5).",
	},
	Ruko = {
		id = "Ruko", name = "Ruko Toko Emas Cahaya", size = "Sempit, 3 lantai, tangga putar",
		ghosts = { "Hitam", "Plafon", "Penjahit" }, value = 1100,
		owner = "Toko emas yang tutup sejak kerusuhan 1998. Listrik sering padam; anak bungsu pemilik tidak pernah ditemukan.",
		feature = "Sekering di lantai 3, plafon rendah.",
	},
	Loji = {
		id = "Loji", name = "Loji Kebon Jati", size = "Besar, 2 lantai + ruang bawah",
		ghosts = { "Cermin", "Hitam" }, fixed = "Juragan", value = 1600,
		owner = "Rumah kolonial Juragan Kusno, pemilik kebun jati. Keris warisannya dijaminkan kepada Sentosa.",
		feature = "Banyak cermin. Pusaka keris di ruang bawah.",
	},
	Rusun = {
		id = "Rusun", name = "Rusun Blok C", size = "4 lantai, 6 unit (3 terkunci acak)",
		ghosts = { "BuKos", "Penjahit", "Plafon", "Cermin", "Hitam" }, count = 2, value = 2000,
		owner = "Enam keluarga peminjam Sentosa tinggal di satu blok. Semuanya hilang dalam satu bulan.",
		feature = "Vertikal; pick-up di bawah, setiap trip terasa jauh.",
	},
	Gudang = {
		id = "Gudang", name = "Gudang Lelang Sentosa", size = "Khusus",
		ghosts = {}, value = 0,
		owner = "Semua barang terbaik dikirim ke sini, bukan ke balai lelang.",
		feature = "Malam Pelunasan.",
	},
}

-- 7.2 Contracts. Targets are for a crew of three (scaled by Config.SCALE).
Campaign.CONTRACTS = {
	{ id = 1, name = "Minggu Pertama", target = 450, offer = { "Petak", "Jahit" }, modifiers = 0 },
	{ id = 2, name = "Musim Hujan", target = 900, offer = { "Jahit", "Ruko" }, modifiers = 0, rainNight = true },
	{ id = 3, name = "Bulan Mati", target = 1500, offer = { "Ruko", "Loji" }, modifiers = 1, doubleGhost = true },
	{ id = 4, name = "Jatuh Tempo", target = 2200, offer = { "Loji", "Rusun" }, modifiers = 2, doubleGhost = true },
}
Campaign.NIGHTS_PER_CONTRACT = 3
Campaign.PELUNASAN_TARGET = 1000
Campaign.ENDING_B_ITEMS = 5
Campaign.ENDLESS_GROWTH = 0.25

-- 6.3 Pairings used when a large house has two main Penunggu.
Campaign.PAIRS = {
	{ "Penjahit", "Hitam" },
	{ "Plafon", "Cermin" },
	{ "Juragan", "Hitam" },
	{ "BuKos", "Plafon" },
	{ "Penjahit", "Cermin" },
}

-- 7.5 Cursed-night modifiers
Campaign.MODIFIERS = {
	{ id = "Hujan", name = "Hujan Deras", desc = "Suara −30%, jendela kabur, petir menerangi sesaat." },
	{ id = "Padam", name = "Listrik Padam", desc = "Sekering rusak; Si Hitam lebih sering muncul." },
	{ id = "Tamu", name = "Tamu Kedua", desc = "Tambah 1 Penunggu Utama acak." },
	{ id = "Lapar", name = "Rumah Lapar", desc = "Amarah ×1,3, nilai barang ×1,3." },
	{ id = "Kabut", name = "Kabut", desc = "Senter hanya 60% jarak." },
	{ id = "Kliwon", name = "Malam Jumat Kliwon", desc = "Pusaka ×2 nilai, Perburuan 2× lebih sering." },
	{ id = "Kunci", name = "Kunci Hilang", desc = "2 pintu tambahan terkunci; kunci tersebar di rumah." },
}
Campaign.MODIFIER_BY_ID = {}
for _, m in Campaign.MODIFIERS do
	Campaign.MODIFIER_BY_ID[m.id] = m
end

-- 8.3 Mandor tiers (each adds its rule on top of the ones below it)
Campaign.MANDOR = {
	{ tier = 1, desc = "Target +10%." },
	{ tier = 2, desc = "Lingkar suara tidak terlihat." },
	{ tier = 3, desc = "Penunggu belajar tempat sembunyi setelah 2 kali, bukan 3." },
	{ tier = 4, desc = "Barang rapuh pecah pada benturan ketiga." },
	{ tier = 5, desc = "Arwah hanya bisa mengetuk tiap 40 detik, bukan 20." },
	{ tier = 6, desc = "Selalu ada 1 modifier." },
	{ tier = 7, desc = "Rumah Menutup hanya 40 detik." },
	{ tier = 8, desc = "Taksir Palsu 20%." },
	{ tier = 9, desc = "Briefing tidak memberi petunjuk riwayat rumah." },
	{ tier = 10, desc = "Satu nyawa: Hilang = keluar dari kontrak." },
}

-- Reputation level unlocks (10): tools come from Tools.rep, the rest from here.
Campaign.UNLOCKS = {
	[2] = "Cat pick-up Hijau Toska",
	[3] = "Kamera Polaroid di toko",
	[4] = "Troli Lipat di toko",
	[5] = "Kain Kafan Bekas di toko, seragam Kru Senior",
	[6] = "Tingkat Mandor",
	[7] = "Cat pick-up Merah Marun",
	[8] = "Mode Tanpa Akhir",
	[10] = "Seragam Mandor",
}

return Campaign
