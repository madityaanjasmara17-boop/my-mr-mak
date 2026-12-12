-- Tools bought in the warehouse before a night (GDD 5.7). Each player carries at most
-- three tools; the flashlight is free and does not count. Prices are in thousands.
-- `uses` = charges per night (nil = unlimited), `rep` = Reputation level that unlocks it.

local Tools = {}

export type ToolDef = {
	id: string,
	name: string,
	price: number,
	desc: string,
	weak: string,
	uses: number?,
	rep: number?,
	icon: string,
}

Tools.list = {
	{ id = "Baterai", name = "Baterai Cadangan", price = 15, uses = 1, icon = "🔋",
		desc = "+180 detik baterai senter.", weak = "Mengganti butuh 2 detik." },
	{ id = "SenterKuat", name = "Senter Kuat", price = 60, icon = "🔦",
		desc = "Membekukan Si Hitam dan menyilaukan Penunggu lain 2 detik.", weak = "Baterai hanya 120 detik." },
	{ id = "Garam", name = "Garam Kasar", price = 25, uses = 1, icon = "🧂",
		desc = "Tabur di ambang pintu: menahan Penunggu 15 detik.", weak = "Juragan Tanah hanya tertahan 5 detik." },
	{ id = "Lonceng", name = "Lonceng Kuningan", price = 40, uses = 3, icon = "🔔",
		desc = "Penunggu dalam 12 stud mundur 3 detik.", weak = "Radius suara 30." },
	{ id = "Polaroid", name = "Kamera Polaroid", price = 70, uses = 4, rep = 3, icon = "📷",
		desc = "Blitz menampakkan Penunggu dan mengembalikan Nyonya ke cermin.", weak = "Butuh 1 detik membidik." },
	{ id = "HT", name = "HT", price = 30, icon = "📻",
		desc = "Bicara dan ping lintas lantai; lihat posisi teman.", weak = "Suara Palsu bisa meniru ping HT." },
	{ id = "Troli", name = "Troli Lipat", price = 80, rep = 4, icon = "🛒",
		desc = "Membawa 1 barang Langka sendirian.", weak = "Radius suara 14 di ubin." },
	{ id = "KacaPembesar", name = "Kaca Pembesar", price = 35, icon = "🔍",
		desc = "Cek Palsu atau Berpenghuni di tempat (4 detik).", weak = "Kamu diam selama mengecek." },
	{ id = "KainKafan", name = "Kain Kafan Bekas", price = 45, uses = 1, rep = 5, icon = "🧣",
		desc = "Bungkus barang Berpenghuni: Amarah saat diangkat ÷2.", weak = "Sekali pakai." },
	{ id = "Jimat", name = "Jimat Cadangan", price = 90, uses = 1, icon = "🧿",
		desc = "Lolos sekali dari tangkapan.", weak = "Maksimal 1 per pemain per malam." },
}

Tools.byId = {} :: { [string]: ToolDef }
for _, def in Tools.list do
	Tools.byId[def.id] = def
end

return Tools
