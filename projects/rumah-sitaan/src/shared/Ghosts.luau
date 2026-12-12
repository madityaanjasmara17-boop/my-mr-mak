-- The Penunggu (GDD 6): briefing hint, signs, rule, counters, the one-line death causes
-- (8.2.5) and the four pages of the Buku Penunggu (10). Every ghost follows the same
-- formula: one sound sign + one visual sign + one environment sign -> one rule -> counters.

local Ghosts = {}

export type GhostDef = {
	id: string,
	name: string,
	hint: string,
	signs: { string },
	rule: string,
	counter: string,
	story: string,
	causes: { [string]: string },
}

Ghosts.list = {
	{
		id = "BuKos",
		name = "Bu Kos",
		hint = "Pemilik kos, hilang 2017 saat menagih.",
		signs = { "Ketukan 3× dan \"Bayar kos!\"", "Gemerincing kunci", "Uap hijau samar berbau minyak kayu putih" },
		rule = "Memeriksa kamar yang pintunya terbuka. Melihat pemain berlari = langsung mengejar.",
		counter = "Tutup pintu di belakangmu. Jalan, jangan lari.",
		story = "Bu Sumi menagih uang kos setiap tanggal satu, tanpa pernah lupa. Pada malam terakhirnya ia mengetuk pintu kamar nomor tiga, dan pintu itu terbuka dari dalam.",
		causes = {
			run = "Bu Kos melihatmu berlari.",
			room = "Bu Kos memeriksa kamar yang pintunya terbuka.",
			follow = "Bu Kos mengikutimu di lorong terlalu lama.",
			noise = "Bu Kos mendengar suara dan datang menagih.",
			hide = "Bu Kos memeriksa tempat sembunyi yang sudah dipakai berkali-kali.",
			breath = "Bu Kos mendengar napasmu dari balik persembunyian.",
			hunt = "Bu Kos menemukanmu saat Perburuan.",
			close = "Rumah menutup sebelum kamu keluar.",
		},
	},
	{
		id = "Penjahit",
		name = "Pak Darsa, Penjahit",
		hint = "Penjahit, buta sejak muda, hilang 2019.",
		signs = { "Ritme mesin jahit dari jauh — saat ritme berhenti, ia sedang berjalan", "Benang merah melintang di lorong", "Potongan kain berserakan" },
		rule = "Buta. Hanya berburu dengan suara, tetapi pendengarannya 2× lebih tajam.",
		counter = "Jongkok, lempar barang sebagai umpan, tahan napas. Senter tidak berpengaruh.",
		story = "Pak Darsa menjahit kebaya pengantin untuk separuh kampung, hanya dengan meraba. Utangnya pada Sentosa hanya untuk satu mesin baru. Mesin itu kini berbunyi sendiri setiap malam.",
		causes = {
			noise = "Pak Darsa mendengar langkahmu.",
			door = "Pak Darsa mendengar pintu yang dibuka cepat.",
			run = "Pak Darsa mendengar kamu berlari.",
			breath = "Pak Darsa mendengar napasmu.",
			hide = "Pak Darsa meraba tempat sembunyi yang sudah dipakai berkali-kali.",
			hunt = "Pak Darsa menemukanmu saat Perburuan.",
			close = "Rumah menutup sebelum kamu keluar.",
		},
	},
	{
		id = "Plafon",
		name = "Anak di Plafon",
		hint = "Anak bungsu yang tidak pernah ditemukan.",
		signs = { "Garukan dan tawa kecil di atas kepala", "Debu jatuh dari plafon", "Tingkap plafon terbuka" },
		rule = "Saat Murka, menyerang pemain yang sendirian (tidak ada teman dalam 10 stud) dan diam lebih dari 6 detik.",
		counter = "Bergerak berpasangan. Lonceng. Tarik tali untuk menutup tingkap plafon (solo).",
		story = "Dimas kecil suka bersembunyi di loteng ketika ayahnya ditagih. Suatu malam ia tidak turun lagi. Ia masih bermain petak umpet, dan ia masih menunggu ada yang mencarinya.",
		causes = {
			alone = "Anak di Plafon menarikmu saat kamu sendirian dan diam.",
			noise = "Anak di Plafon mengikuti suaramu.",
			hide = "Anak di Plafon menemukan tempat sembunyimu.",
			breath = "Anak di Plafon mendengar napasmu.",
			hunt = "Anak di Plafon menemukanmu saat Perburuan.",
			close = "Rumah menutup sebelum kamu keluar.",
		},
	},
	{
		id = "Cermin",
		name = "Nyonya di Cermin",
		hint = "Istri pemilik, tidak pernah keluar rumah.",
		signs = { "Cermin berembun", "Bisikan memanggil namamu", "Pantulan bergerak terlambat" },
		rule = "Muncul di permukaan memantul. Menatap pantulannya lebih dari 2 detik membuatnya keluar dan berburu.",
		counter = "Jangan menatap. Tutupi cermin dengan kain (3 detik). Blitz Polaroid mengembalikannya ke cermin.",
		story = "Nyonya Wirya berdandan setiap sore menunggu suaminya pulang dari Balai Lelang. Suaminya tidak pernah pulang. Ia masih berdandan, dan ia ingin tahu siapa yang menatapnya.",
		causes = {
			stare = "Kamu menatap pantulan Nyonya terlalu lama.",
			noise = "Nyonya mendengar langkahmu.",
			hide = "Nyonya menemukan tempat sembunyimu.",
			breath = "Nyonya mendengar napasmu.",
			hunt = "Nyonya menemukanmu saat Perburuan.",
			close = "Rumah menutup sebelum kamu keluar.",
		},
	},
	{
		id = "Hitam",
		name = "Si Hitam",
		hint = "Rumah ini sering mati lampu sejak 1998.",
		signs = { "Senter berkedip saat ia dekat", "Udara dingin, napasmu berembun", "Bayangan tanpa sumber" },
		rule = "Hanya bergerak saat tidak terkena cahaya. Disorot cahaya = membeku.",
		counter = "Senter (baterai jadi sumber daya), nyalakan sekering, berdiri di area lampu.",
		story = "Waktu listrik padam berminggu-minggu pada 1998, keluarga ini menyalakan lilin terakhir mereka. Ada yang meniupnya dari belakang.",
		causes = {
			dark = "Si Hitam menyentuhmu dalam gelap.",
			battery = "Baterai sentermu habis dan Si Hitam sudah dekat.",
			noise = "Si Hitam mengikuti suaramu dalam gelap.",
			hide = "Si Hitam menemukan tempat sembunyimu.",
			hunt = "Si Hitam menemukanmu saat Perburuan.",
			close = "Rumah menutup sebelum kamu keluar.",
		},
	},
	{
		id = "Juragan",
		name = "Juragan Tanah",
		hint = "Selalu ada di rumah yang memiliki Pusaka berat.",
		signs = { "Tidur di kursi goyang di samping Pusaka", "Dengkur berat", "Kursi goyang berderit sendiri" },
		rule = "Tidur sampai Pusaka diangkat, lalu mengejar pembawa Pusaka tanpa henti. Lambat, mendobrak pintu, tidak terkecoh umpan.",
		counter = "Oper Pusaka antarpemain (ia berganti target). Garam (5 detik). Rencanakan rute sebelum mengangkat.",
		story = "Juragan Kusno menjaminkan keris warisan kakeknya kepada Sentosa. Ia bersumpah tidak akan ada yang mengambilnya selama ia masih duduk di kursi itu. Ia masih duduk di sana.",
		causes = {
			pusaka = "Juragan Tanah mengejar siapa pun yang membawa Pusaka.",
			hunt = "Juragan Tanah menemukanmu saat Perburuan.",
			close = "Rumah menutup sebelum kamu keluar.",
		},
	},
}

-- Minor disturbances (6.2) and the final boss.
Ghosts.disturbances = {
	Usil = { name = "Si Usil", effect = "Mencuri 1 barang dari tas pemain yang diam lebih dari 10 detik.", response = "Kejar dan senter — ia menjatuhkan barangnya." },
	PintuHidup = { name = "Pintu Hidup", effect = "Pintu terbanting sendiri (suara radius 16).", response = "Penunggu bergerak ke arah pintu itu — manfaatkan." },
	SuaraPalsu = { name = "Suara Palsu", effect = "Meniru suara atau ping HT teman.", response = "Ping asli berwarna; ping palsu selalu putih." },
	Ikutan = { name = "Ikutan", effect = "Arwah barang Berpenghuni yang dijual ikut ke malam berikutnya.", response = "Ruwat barangnya, atau terima Amarah +15." },
}

Ghosts.Sentosa = {
	id = "Sentosa",
	name = "Juragan Sentosa",
	rule = "Hanya bergerak saat lampu gudang di bagiannya padam.",
	causes = { dark = "Juragan Sentosa menangkapmu saat lampu gudang padam." },
}

Ghosts.byId = {} :: { [string]: GhostDef }
for _, def in Ghosts.list do
	Ghosts.byId[def.id] = def
end

-- Buku Penunggu pages, unlocked in order.
Ghosts.PAGES = { "Tanda", "Aturan", "Cara Lawan", "Kisah Pemilik" }

return Ghosts
