-- SULUR: 100 Hari di Hutan Kelabu
-- Shared tuning. Server and client both read this module.

local Config = {}

Config.Version = "0.1.0"
Config.Title = "SULUR: 100 Hari di Hutan Kelabu"

Config.Day = {
	Length = 360,
	DawnLength = 14,
	DuskWarning = 30,
	MaxMultiplier = 11,
	StartDay = 1,
	StartClock = 8,
}

Config.World = {
	MapSize = 2000,
	BaseHalf = 100,
	Cell = 50,
	MaxEnemies = 100,
	SpawnPerSecond = 3,
	NightSearchRadius = 260,
	StreamRadius = 320,
	SafeZoneColor = Color3.fromRGB(255, 214, 120),
}

Config.Player = {
	MaxHealth = 100,
	MaxHunger = 100,
	MaxThirst = 100,
	MaxStamina = 100,
	MaxInfection = 100,
	WalkSpeed = 16,
	SprintSpeed = 24,
	JumpPower = 50,
	HungerRate = 0.55,
	ThirstRate = 0.75,
	StaminaDrain = 9,
	StaminaRegen = 7,
	InfectionRate = 1.1,
	InfectionSafeRegen = 2.5,
	StarveDamage = 1.2,
	DehydrateDamage = 1.6,
	RespawnTime = 30,
	ReviveTime = 6,
	DropKeep = 0.5,
}

Config.Genset = {
	[1] = {
		Range = 600, SafeRadius = 35, MaxHP = 1000, FuelMax = 100, FuelRate = 0.35,
		Name = "Genset Rusak", Req = {}, Core = 0,
		Features = { "Lampu Base", "Meja Kerja", "Zona Aman r35" },
	},
	[2] = {
		Range = 800, SafeRadius = 35, MaxHP = 1400, FuelMax = 120, FuelRate = 0.4,
		Name = "Genset Lv2", Req = { Iron = 20, Cable = 10 }, Core = 1,
		Features = { "Bengkel", "Pagar Listrik" },
	},
	[3] = {
		Range = 1000, SafeRadius = 40, MaxHP = 1900, FuelMax = 140, FuelRate = 0.45,
		Name = "Genset Lv3", Req = { Iron = 40, Fuel = 20 }, Core = 2,
		Features = { "Turret", "Kasur Jerami" },
	},
	[4] = {
		Range = 1200, SafeRadius = 45, MaxHP = 2500, FuelMax = 170, FuelRate = 0.5,
		Name = "Genset Lv4", Req = { Electronic = 15 }, Core = 3,
		Features = { "Pandai Besi", "Lab Amunisi", "Mesin Hari Mk1" },
	},
	[5] = {
		Range = 1400, SafeRadius = 50, MaxHP = 3200, FuelMax = 200, FuelRate = 0.55,
		Name = "Genset Lv5", Req = { Electronic = 30, Fuel = 30 }, Core = 4,
		Features = { "Radar", "Kasur Nyaman", "Mesin Hari Mk2" },
	},
	[6] = {
		Range = 1600, SafeRadius = 55, MaxHP = 4000, FuelMax = 240, FuelRate = 0.6,
		Name = "Genset Lv6", Req = { Iron = 60, Electronic = 20 }, Core = 5,
		Features = { "Lampu Sorot", "Menara Jaga", "Mesin Hari Mk3" },
	},
	[7] = {
		Range = 1800, SafeRadius = 65, MaxHP = 5000, FuelMax = 280, FuelRate = 0.65,
		Name = "Genset Lv7", Req = { Electronic = 40, Fuel = 50 }, Core = 6,
		Features = { "Pembersih Kabut", "Zona Aman r80", "Mesin Hari Mk4" },
	},
	[8] = {
		Range = 2000, SafeRadius = 80, MaxHP = 6200, FuelMax = 320, FuelRate = 0.7,
		Name = "Genset Lv8", Req = { Iron = 80, Electronic = 60 }, Core = 7,
		Features = { "Mercusuar Sinyal" },
	},
}

Config.Multiplier = {
	Base = 1,
	ObjectiveMax = 4,
	BedStraw = 1,
	BedComfort = 2,
	DayMachineMax = 4,
	Max = 11,
}

Config.Objectives = {
	{ id = "wood30", text = "Kumpulkan 30 Kayu", goal = 30 },
	{ id = "iron15", text = "Kumpulkan 15 Besi", goal = 15 },
	{ id = "nest1", text = "Bakar 1 Sarang Sulur", goal = 1 },
	{ id = "genset50", text = "Genset tetap di atas 50% HP semalam", goal = 1 },
	{ id = "nodeath", text = "Tidak ada pemain mati semalam", goal = 1 },
	{ id = "kill20", text = "Bunuh 20 musuh", goal = 20 },
	{ id = "craft5", text = "Rakit 5 item", goal = 5 },
	{ id = "fuel20", text = "Isi 20 bensin ke genset", goal = 20 },
}

Config.Classes = {
	{ id = "Penyintas", price = 0, passive = "Stamina +10%", skill = "Perban Cepat", weakness = "Tanpa keunggulan khusus", color = Color3.fromRGB(200, 200, 190) },
	{ id = "Penebang", price = 100, passive = "Panen kayu x2, kapak +30%", skill = "Tebasan Putar", weakness = "Lambat", color = Color3.fromRGB(210, 150, 80) },
	{ id = "Pemulung", price = 100, passive = "Loot +25%, tas +5 slot", skill = "Pindai Peti", weakness = "HP kecil", color = Color3.fromRGB(150, 200, 120) },
	{ id = "Pemburu", price = 100, passive = "Busur +25%, senyap", skill = "Panah Pelacak", weakness = "Lemah jarak dekat", color = Color3.fromRGB(140, 180, 110) },
	{ id = "Teknisi", price = 500, passive = "Turret & pagar -30% biaya", skill = "Turret Portabel", weakness = "Senjata api lemah", color = Color3.fromRGB(110, 190, 210) },
	{ id = "Medis", price = 500, passive = "Penawar +50%, revive cepat", skill = "Suar Penyembuh", weakness = "Damage rendah", color = Color3.fromRGB(230, 230, 240) },
	{ id = "Penembak Jitu", price = 500, passive = "Headshot +50%, zoom", skill = "Tembakan Tembus", weakness = "Reload lambat", color = Color3.fromRGB(180, 150, 90) },
	{ id = "Prajurit Karantina", price = 1000, passive = "HP +30%, senjata api +15%", skill = "Tameng Rentetan", weakness = "Berisik", color = Color3.fromRGB(120, 140, 90) },
	{ id = "Botanis", price = 1000, passive = "Kebal Kabut Spora", skill = "Sulur Sekutu", weakness = "Fisik lemah", color = Color3.fromRGB(110, 180, 120) },
	{ id = "Bayangan", price = 1000, passive = "Senyap, serangan belakang x3", skill = "Lenyap di Kabut", weakness = "HP rendah", color = Color3.fromRGB(120, 100, 150) },
}

Config.Radio = {
	Day1 = "Radio Sari: Helikopter kalian jatuh di Zona Karantina 7. Evakuasi hanya datang di Hari 100. Nyalakan genset sebelum malam.",
	Dawn1 = "Radio Sari: Bagus, kalian masih hidup. Kumpulkan bahan, bangun pertahanan. Malam pertama belum apa-apa.",
	Dusk = "Radio Sari: Sirene genset berbunyi. Kembali ke base dan pasang pertahanan.",
	NightClear = "Radio Sari: Kalian bertahan. Fajar datang.",
	Bloodmoon = "Radio Sari: PERINGATAN. Bulan Darah malam ini. Musuh akan jauh lebih banyak.",
	LevelUp = "Radio Sari: Sektor baru terbuka. Dinding awan mundur.",
	Zone1 = "Radio Sari: Kamp Penebang. Brankas zona menyimpan Inti Daya untuk genset kalian.",
	Boss1 = "Radio Sari: Komandan Karantina terdeteksi. Hati-hati, dia membawa peluncur roket.",
	Boss2 = "Radio Sari: Induk Sulur bangun. Ini jantung hutan. Kalahkan dia untuk membatalkan Protokol Api.",
	EndingA = "Radio Sari: Helikopter evakuasi mendarat. Naik sekarang.",
	EndingB = "Radio Sari: Kode pembatalan diterima. Api dibatalkan. Hutan ini sekarang rumah kalian.",
}

Config.AdminCommands = {
	"setday <n>", "setgenset <n>", "give <item> <count>", "spawn <enemy> [count]",
	"killall", "god", "heal", "time <day|night>", "drop", "bloodmoon", "objective",
	"tptozone <1-7>", "tpbase", "adddiamond <n>", "unlockall", "clearinventory",
	"help",
}

return Config
