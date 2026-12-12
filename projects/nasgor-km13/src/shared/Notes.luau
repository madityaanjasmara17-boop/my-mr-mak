-- Catatan Bapak, the laminated rules card and other in-game documents (text from the
-- "Cerita & Catatan" tab of the GDD).

local Notes = {}

Notes.PAGES = {
	{
		title = "Catatan #1 — Laci gerobak",
		where = "laci gerobak",
		hint = "Laci gerobak (otomatis).",
		unlocks = { 1, 2, 3, 6, 7 },
		text = "Le,\n\nKalau buku ini sampai di tanganmu, berarti Bapak belum pulang. Jangan cari Bapak dulu. Jualan saja; ibumu butuh obat.\n\nWarung ini punya aturan. Hafalkan.\n\n1. Buka jam sepuluh, tutup sebelum subuh. Jangan lewat subuh.\n2. Kalau jangkrik tiba-tiba diam, tanganmu harus sudah di tali terpal.\n3. Lampu jalan kedip tiga kali, turunkan terpal. Jangan tunggu kedip keempat.\n\nKalau terpal sudah turun, diam. Dengarkan. Buka lagi kalau si Belang sudah mengeong.\n\nPembeli itu rezeki, Le. Tapi tidak semua yang datang ke warung ini pembeli.\n\n— Bapak",
	},
	{
		title = "Catatan #2 — Di bawah bangku",
		where = "di bawah bangku panjang",
		hint = "Ada halaman terselip di dekat tempat duduk pembeli.",
		unlocks = { 4 },
		text = "Le, garam itu pagar. Orang hidup tidak takut garam; yang lain takut. Kalau ada yang bilang jangan pakai garam, tutup.\n\nTapi Pak RT memang darah tinggi. Dia cuma minta sedikit. Bedakan sedikit dan jangan.\n\nKalau tercium kamboja padahal di sini tidak ada pohon kamboja, lihat kakinya. Yang melayang tidak menapak kerikil.\n\nAda anak kecil, namanya Ucup, tidur di halte sama bapaknya. Kalau dia datang, kasih makan. Jangan dihitung. Bapak sudah lama lupa caranya memberi tanpa menghitung.",
	},
	{
		title = "Catatan #3 — Tiang lampu jalan",
		where = "terselip di tiang lampu jalan",
		hint = "Kertas terlipat terselip di tiang lampu jalan.",
		unlocks = { 5 },
		text = "Tuyul suka meniru anak yang lapar, Le. Bedanya: Ucup punya bayangan, Ucup pakai sandal, Ucup selalu sebut namanya.\n\nKalau tanah bergetar dan kepalanya lebih tinggi dari terpal, jangan lama-lama mendongak. Tutup. Dia akan minta masuk. Jangan pernah izinkan siapa pun masuk ke belakang gerobak.\n\nMalam Satu Suro tahun 1998, bus Sinar Kemuning jatuh di jurang depan itu. Dua puluh tiga orang. Kata orang, mereka belum sempat makan malam. Radio warung kadang masih memutar beritanya. Kalau itu terjadi, tutup.",
	},
	{
		title = "Catatan #4 — Kaleng di halte",
		where = "kaleng di dalam halte",
		hint = "Halte tua di barat. Ucup tidur di sana.",
		unlocks = {},
		text = "Le, Bapak harus jujur.\n\nTahun 2005 kamu sakit paru-paru. Umurmu dua tahun. Rumah sakit minta uang yang Bapak tidak punya. Warung sepi. Malam Satu Suro itu, ada yang bicara dari pohon beringin. Dia janji warung Bapak laris kalau Bapak memasak untuk \"anak-anaknya\" setiap malam dan menyetor sepiring nasi goreng kembang tiap Satu Suro. Dua puluh satu tahun.\n\nBapak setuju. Kamu sembuh. Warung laris.\n\nYang tidak Bapak pahami: sesudah dua puluh satu tahun, yang menyetor harus ikut dia. Kalau Bapak tidak bisa, darah Bapak yang dia ambil. Darah Bapak itu kamu, Le.\n\nBapak sedang mencari cara memutusnya. Kalau Bapak hilang, Bapak ada di dalam pohon itu.",
	},
	{
		title = "Catatan #5 — Di bawah Patok KM 13",
		where = "di bawah Patok KM 13",
		hint = "Patok KM 13 di timur, setelah lampu jalan.",
		unlocks = { 10 },
		text = "\"Anak-anaknya\" itu bukan anaknya, Le. Mereka penumpang bus 1998. Pohon itu menahan mereka di sini. Setiap piring yang Bapak sajikan untuk mereka di malam hari dimakan pohon itu, bukan mereka. Itu sebabnya mereka tidak pernah kenyang dan tidak pernah pergi.\n\nJangan layani mereka di malam hari. Itu cuma memberi makan beringin.\n\nSatu lagi: jangan tek-tek setelah jam dua. Bunyi wajan itu panggilan. Jam segitu, yang menjawab bukan orang.",
	},
	{
		title = "Catatan #6 — Di balik cermin gerobak",
		where = "di balik cermin gerobak",
		hint = "Periksa cermin di tiang kiri gerobak, dari depan.",
		unlocks = { 8, 9 },
		text = "Cermin ini Bapak pasang supaya bisa melihat yang tidak mau terlihat. Yang palsu bisa meniru wajah, tapi tidak bisa meniru pantulan.\n\nKalau ada yang mirip kamu, Le, jangan dilayani. Jangan bicara lama-lama dengannya.\n\nDan ingat: Bapak selalu memanggilmu Le, sejak kamu lahir. Kalau ada \"Bapak\" yang memanggil nama lengkapmu, itu bukan Bapak. Sekalipun dia menangis. Sekalipun suaranya persis.\n\nTutup terpalnya.",
	},
	{
		title = "Catatan #7 — Lubang batang beringin",
		where = "lubang batang beringin",
		hint = "Lubang di batang beringin. Ambil sebelum jam 02:00.",
		unlocks = {},
		text = "Le, kalau kamu membaca ini, kamu sudah sampai di malam terakhir. Bapak bangga.\n\nPerjanjian ini dibuat dengan rakus, jadi hanya bisa diputus dengan ikhlas.\n\nMasak Nasi Goreng Penebus menjelang subuh: nasi sisa malam ini, segenggam garam kasar, bawang putih tunggal, dan masaklah tanpa menghitung untung. Sajikan gratis untuk penumpang bus itu, di luar terpal, tepat saat langit mulai putih. Lalu bakar surat perjanjian di laci rahasia gerobak (di bawah papan sebelah kiri) di api kompor.\n\nKalau mereka makan sampai kenyang, mereka pergi. Kalau mereka pergi, pohon itu kehilangan pegangannya.\n\nKalau hatimu belum ikhlas, jangan coba. Pulanglah. Biar Bapak yang menanggung.\n\nBapak sayang kamu, Le.",
	},
}

-- The laminated card (GDD §7). Entry 10 is the tek-tek warning from Catatan #5.
Notes.RULES = {
	"Buka jam sepuluh malam. Tutup sebelum subuh.",
	"Kalau jangkrik berhenti, siapkan tangan di terpal.",
	"Lampu jalan berkedip tiga kali = turunkan terpal.",
	"Yang tidak mau garam, bukan manusia. (Yang minta garam sedikit belum tentu.)",
	"Pembeli tanpa bayangan jangan dilayani.",
	"Jangan menoleh ke beringin setelah jam dua.",
	"Jangan buka terpal sebelum kucing mengeong.",
	"Kalau ada yang pesan \"seperti biasa\" dan kamu tidak kenal dia, tutup.",
	"Bapak selalu memanggilmu Le.",
	"Jangan tek-tek setelah jam dua.",
}

function Notes.rulesFor(notes: { [number]: boolean }): { number }
	local seen = {}
	for n, owned in notes do
		if owned and Notes.PAGES[n] then
			for _, r in Notes.PAGES[n].unlocks do
				seen[r] = true
			end
		end
	end
	local out = {}
	for i = 1, #Notes.RULES do
		if seen[i] then
			table.insert(out, i)
		end
	end
	return out
end

Notes.PERJANJIAN = {
	title = "Surat Perjanjian",
	text = "Aku, Sukarto, menerima laris dari Penunggu KM 13. Aku memasak untuk anak-anaknya setiap malam dan menyetor sepiring nasi goreng kembang tiap Satu Suro, dua puluh satu tahun lamanya. Sesudahnya, aku atau darahku menjadi abdinya.\n\n(cap tangan hitam dari getah)",
}

Notes.KLIPING = "BUS SINAR KEMUNING MASUK JURANG DI KM 13 — 23 PENUMPANG TEWAS. Polisi menduga sopir mengantuk. Warga sekitar menyebut tikungan KM 13 \"angker\" sejak jalan dibuka."

Notes.SMS = {
	[1] = "Hati2 Mas. Bawa jaket.",
	[4] = "Bapakmu dulu suka minta maaf sama pohon itu. Ibu kira dia cuma capek.",
	[7] = "Pulang ya Mas. Apa pun yang terjadi, pulang.",
}

return Notes
