--!strict
--[[
	HUDController.client.luau
	Target: StarterPlayer.StarterPlayerScripts.InunakiClient.HUDController
	Place 2: Pos Jaga: Terowongan Inunaki — Kompleks Terowongan Lama Inunaki

	Crafted 1988 Japanese Mountain-Tunnel Industrial Guard-Post HUD:
	1. Top-Right Smart Objective & Free [H] 3D Golden Compass Helper HUD (all 28 OBJ-01..28, CP-1..7, 10s 3D golden arrow+Beam+beacon, 12s cooldown)
	2. Exploration HUD: Shift Clock & Day badge, Saluran Radio 4 live waveform, Ketenangan (Composure) gauge, Stamina & Flashlight Battery gauges,
	   4-slot Equipment/Key-Item Hotbar rendered with real Studio-native 3D Part models inside lit ViewportFrames (ZERO emoji / ZERO raw snake_case!),
	   Hiding badge, Co-Op Party Status strip & Downed/Revive progress bar
	3. Indonesian Subtitle Bar (ON by default)
	4. Settings Modal ([Tab] / gear button): Reduce Flashing / Comfort Mode, Subtitles ON/OFF, Master & BGM Volume sliders
]]

local ContextActionService = game:GetService("ContextActionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- Disable default Roblox PlayerList & Backpack CoreGuis so they NEVER overlap our Top-Right Objective HUD,
-- custom 4-slot Equipment Hotbar, or [Tab] Settings keybind!
task.spawn(function()
	for _ = 1, 12 do
		local ok1 = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
		end)
		if ok1 then
			break
		end
		task.wait(0.25)
	end
end)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Shared Client Event Bus (local-only BindableEvent under LocalPlayer for clean cross-script sync)
local function getClientBus(): BindableEvent
	local existing = localPlayer:FindFirstChild("InunakiClientBus")
	if existing and existing:IsA("BindableEvent") then
		return existing
	end
	local bus = Instance.new("BindableEvent")
	bus.Name = "InunakiClientBus"
	bus.Parent = localPlayer
	return bus
end

local clientBus = getClientBus()

-- Default player attributes (read by CutsceneAudioController, InteractiveUIs, PlayerControls)
local function initAttr(name: string, defaultValue: any)
	if localPlayer:GetAttribute(name) == nil then
		localPlayer:SetAttribute(name, defaultValue)
	end
end

initAttr("Inunaki_ComfortMode", false)
initAttr("Inunaki_SubtitlesOn", true)
initAttr("Inunaki_MasterVol", 0.85)
initAttr("Inunaki_BgmVol", 1.0)
initAttr("Inunaki_FlashlightOn", false)
initAttr("Inunaki_Battery", 100)
initAttr("Inunaki_Stamina", 100)
initAttr("Inunaki_Composure", 100)
initAttr("Inunaki_IsHiding", false)
initAttr("Inunaki_IsCrouching", false)
initAttr("Inunaki_IsDowned", false)
initAttr("Inunaki_DownedTimer", 0)
initAttr("Inunaki_NoiseLevel", 0)
initAttr("Inunaki_InCutscene", false)
initAttr("Inunaki_CurrentDay", 1)
initAttr("Inunaki_CurrentObj", "OBJ-01")
initAttr("Inunaki_OfudaCount", 0)
initAttr("Inunaki_EquippedSlot", 0)

-- Industrial 1988 Guard-Post Palette
local PALETTE = {
	SteelBg = Color3.fromRGB(19, 21, 24),
	SteelElevated = Color3.fromRGB(28, 30, 35),
	SteelRecessed = Color3.fromRGB(12, 13, 15),
	SteelBorder = Color3.fromRGB(64, 60, 52),
	Amber = Color3.fromRGB(234, 174, 72),
	AmberBright = Color3.fromRGB(252, 208, 112),
	AmberMuted = Color3.fromRGB(142, 104, 46),
	Phosphor = Color3.fromRGB(78, 224, 118),
	PhosphorDim = Color3.fromRGB(22, 54, 30),
	Crimson = Color3.fromRGB(204, 70, 64),
	CrimsonDark = Color3.fromRGB(68, 22, 22),
	Ivory = Color3.fromRGB(242, 236, 222),
	Ash = Color3.fromRGB(184, 178, 166),
	Muted = Color3.fromRGB(134, 129, 120),
	GoldBeam = Color3.fromRGB(255, 208, 92),
}

-- Complete 28-Objective Catalog (exact GDD P2 titles, checklists, hints, rooms, checkpoints)
type ObjectiveDef = {
	id: string,
	day: number,
	cp: number,
	room: string,
	title: string,
	maxCount: number,
	steps: { string },
	hint: string,
	clock: string,
}

local OBJECTIVES: { [string]: ObjectiveDef } = {
	["OBJ-01"] = {
		id = "OBJ-01", day = 1, cp = 1, room = "R01", clock = "23:00",
		title = "DENGARKAN BRIEFING RADIO MANDOR KENJI", maxCount = 1,
		steps = { "Ambil Walkie-Talkie di meja Pos Jaga R01", "Dengarkan briefing Saluran 4 & cek monitor CCTV" },
		hint = "Walkie-talkie berkedip hijau di meja kayu sebelah lampu R01.",
	},
	["OBJ-02"] = {
		id = "OBJ-02", day = 1, cp = 1, room = "R02", clock = "23:30",
		title = "TEMUI KAKEK GENJI DI POS POM BENSIN", maxCount = 1,
		steps = { "Keluar ke Gerbang Palang & Pos Pom Bensin R02", "Turunkan palang malam & bicara dengan Kakek Genji" },
		hint = "Keluar pintu depan R01 menuju pos pom bensin berlampu neon di R02.",
	},
	["OBJ-03"] = {
		id = "OBJ-03", day = 1, cp = 1, room = "R05", clock = "00:15",
		title = "PATROLI AWAL MULUT TEROWONGAN & CATAT PLAT", maxCount = 2,
		steps = { "Periksa kamera CCTV-01 di Mulut Terowongan R05", "Cek panel listrik B1 & catat anomali di R06" },
		hint = "Ikuti jalur aspal menuju mulut terowongan R05, lalu cek panel B1 di R06.",
	},
	["OBJ-04"] = {
		id = "OBJ-04", day = 1, cp = 1, room = "R03", clock = "01:00",
		title = "LAPOR SHIFT MALAM & ISTIRAHAT HARI 1", maxCount = 2,
		steps = { "Kirim laporan aman via Radio Ch-4 di R01", "Istirahat di ranjang Mess Petugas R03 (Auto-Save)" },
		hint = "Masuk pintu samping dari R01 ke Mess Petugas R03 dan tekan [E] di ranjang.",
	},
	["OBJ-05"] = {
		id = "OBJ-05", day = 2, cp = 2, room = "R04", clock = "23:10",
		title = "ISI BAHAN BAKAR & GANTI SEKERING GENSET", maxCount = 2,
		steps = { "Tuang jeriken BBM merah ke genset diesel R04", "Pasang sekering cadangan dari meja kerja R04" },
		hint = "Gudang Genset R04 berada di sisi kanan belakang Pos Pom Bensin R02.",
	},
	["OBJ-06"] = {
		id = "OBJ-06", day = 2, cp = 2, room = "R02", clock = "23:50",
		title = "BANTU TURIS RINA YANG TERSESAT DI GERBANG", maxCount = 1,
		steps = { "Temui Turis Rina di dekat palang gerbang R02", "Terima potongan Peta Lama 1988 darinya" },
		hint = "Turis Rina berdiri dekat palang merah-putih di R02 membawa kamera.",
	},
	["OBJ-07"] = {
		id = "OBJ-07", day = 2, cp = 2, room = "R06", clock = "00:35",
		title = "BERSIHKAN PUING R06 & CEK POMPA DRAINASE", maxCount = 2,
		steps = { "Singkirkan 3 batu longsoran di Koridor Barat R06", "Putar 2 katup tekanan pompa drainase di R08" },
		hint = "Pintu menuju Ruang Pompa R08 ada di dinding selatan Koridor Barat R06.",
	},
	["OBJ-08"] = {
		id = "OBJ-08", day = 2, cp = 2, room = "R09", clock = "01:20",
		title = "SELIDIKI SUARA LANGKAH R09 & TUTUP HARI 2", maxCount = 2,
		steps = { "Periksa pintu besi Lorong Servis R09", "Lapor Kakek Genji & istirahat di ranjang R03" },
		hint = "Cek pintu besi bertanda 'SERVIS' di sisi utara R06, lalu kembali ke R03.",
	},
	["OBJ-09"] = {
		id = "OBJ-09", day = 3, cp = 3, room = "R08", clock = "23:15",
		title = "BUKA BRANKAS RUANG POMPA KODE 0417", maxCount = 1,
		steps = { "Baca tanggal insiden di Buku Harian R03 (04/17)", "Buka brankas R08 (0417) untuk Kunci Arsip R11" },
		hint = "Kode brankas R08 tertera di halaman terakhir buku harian meja R03: 0417.",
	},
	["OBJ-10"] = {
		id = "OBJ-10", day = 3, cp = 3, room = "R11", clock = "00:05",
		title = "MASUK RUANG ARSIP 1988 & AMBIL CETAK BIRU", maxCount = 2,
		steps = { "Buka pintu Ruang Arsip R11 dengan Kunci Arsip", "Periksa Cetak Biru 1988 & foto pekerja hilang" },
		hint = "Ruang Arsip R11 terhubung langsung dari pintu timur Ruang Pompa R08.",
	},
	["OBJ-11"] = {
		id = "OBJ-11", day = 3, cp = 3, room = "R12", clock = "00:55",
		title = "PERIKSA MOBIL TERBENGKALAI DI SIMPANG R12", maxCount = 1,
		steps = { "Susuri koridor menuju Simpang Tiga R12", "Periksa sedan putih berlampu hazard di tengah simpang" },
		hint = "Ikuti koridor dari R11 ke selatan menuju Simpang Tiga R12.",
	},
	["OBJ-12"] = {
		id = "OBJ-12", day = 3, cp = 3, room = "R01", clock = "01:40",
		title = "KONFIRMASI RADIO MANDOR KENJI & TUTUP HARI 3", maxCount = 2,
		steps = { "Hubungi Mandor Kenji melalui radio di R01", "Kunci pintu Pos Jaga & istirahat di R03" },
		hint = "Kembali ke R01 lewat R09/R06, tekan [E] pada radio, lalu tidur di R03.",
	},
	["OBJ-13"] = {
		id = "OBJ-13", day = 4, cp = 4, room = "R02", clock = "01:30",
		title = "DENGARKAN PERINGATAN KAKEK GENJI & 3 ATURAN", maxCount = 1,
		steps = { "Temui Kakek Genji di kios Pom Bensin R02", "Pelajari 3 Aturan Bertahan Terowongan Inunaki" },
		hint = "Kakek Genji menunggu di bawah lampu neon kios Pom Bensin R02.",
	},
	["OBJ-14"] = {
		id = "OBJ-14", day = 4, cp = 4, room = "R11", clock = "01:45",
		title = "BUKA BRANKAS UTAMA 1988 & AMBIL KODE SOS", maxCount = 1,
		steps = { "Masukkan kode 1988 pada brankas besar di R11", "Ambil Kartu Verifikasi SOS & Peta Kuil R14" },
		hint = "Brankas besar R11 memakai tahun tragedi proyek: 1988.",
	},
	["OBJ-15"] = {
		id = "OBJ-15", day = 4, cp = 4, room = "R07", clock = "02:00",
		title = "JAWAB TELEPON SOS R07 & PICU CUTSCENE CS-02", maxCount = 1,
		steps = { "Bawa Kartu Verifikasi SOS ke Bilik Telepon R07", "Verifikasi kartu & angkat gagang telepon merah" },
		hint = "Bilik Telepon R07 berada di ceruk utara Koridor Barat R06.",
	},
	["OBJ-16"] = {
		id = "OBJ-16", day = 4, cp = 4, room = "R13", clock = "02:35",
		title = "PERIKSA RETAKAN DINDING SEGEL R13 & HINDARI PATROLI", maxCount = 2,
		steps = { "Periksa retakan berasap hitam di Dinding Segel R13", "Hindari Penjaga Bayangan & kembali istirahat di R03" },
		hint = "Dinding Segel R13 ada di ujung timur R09/R12. Matikan senter saat sembunyi.",
	},
	["OBJ-17"] = {
		id = "OBJ-17", day = 5, cp = 5, room = "R10", clock = "01:15",
		title = "TARIK TUAS WESEL REL R10 UNTUK AKSES GARDU", maxCount = 1,
		steps = { "Baca Buku Jadwal Rel di meja Pos Sinyal R10", "Atur tuas wesel ke ATAS - BAWAH - ATAS" },
		hint = "Pos Sinyal R10 terletak di sisi utara Ruang Arsip R11.",
	},
	["OBJ-18"] = {
		id = "OBJ-18", day = 5, cp = 5, room = "R14", clock = "01:55",
		title = "KUNJUNGI KUIL SHINTO R14 & AMBIL JIMAT #2 + KUNCI", maxCount = 2,
		steps = { "Bunyikan lonceng Kuil Shinto R14 satu kali", "Ambil Jimat Ofuda #2 & Kunci Bunker R16" },
		hint = "Pintu jalur hutan ke Kuil R14 berada di sisi utara Dinding Segel R13.",
	},
	["OBJ-19"] = {
		id = "OBJ-19", day = 5, cp = 5, room = "R16", clock = "02:30",
		title = "MASUK BUNKER ISOLASI R16 & PUTAR KASET 1988", maxCount = 2,
		steps = { "Buka Bunker R16 & putar Kaset Dokter 1988", "Ambil Jimat Ofuda #3 sambil hindari Warga Berkabut" },
		hint = "Bunker R16 terhubung dari pintu selatan Ruang Gardu R15.",
	},
	["OBJ-20"] = {
		id = "OBJ-20", day = 5, cp = 5, room = "R12", clock = "03:05",
		title = "AMBIL JIMAT #1 DI BAGASI R12 & ABAIKAN RADIO PALSU", maxCount = 2,
		steps = { "Buka bagasi sedan R12 (kode 7392) untuk Ofuda #1", "Abaikan radio palsu & istirahat di Mess R03" },
		hint = "Kunci bagasi R12 memakai kode 7392 dari buku jadwal R10.",
	},
	["OBJ-21"] = {
		id = "OBJ-21", day = 6, cp = 6, room = "R13", clock = "02:00",
		title = "SAKSIKAN DINDING JEBOL (CS-03) & MASUKI R17", maxCount = 1,
		steps = { "Dekati Dinding Beton Segel R13 yang runtuh", "Melangkah masuk melewati Gerbang Kayu Desa R17" },
		hint = "Menuju R13 di Sektor D; celah beton kini terbuka lebar ke Sektor E.",
	},
	["OBJ-22"] = {
		id = "OBJ-22", day = 6, cp = 6, room = "R18", clock = "02:30",
		title = "SUSUPI RUMAH KEPALA DESA R18 (STEALTH BOSS)", maxCount = 1,
		steps = { "Menyelinap melewati patroli Sesepuh Inunaki", "Masuk ke Rumah Kepala Desa R18 (sembunyi di tatami)" },
		hint = "Rumah Kepala Desa R18 berada di sisi timur laut Gerbang Desa R17.",
	},
	["OBJ-23"] = {
		id = "OBJ-23", day = 6, cp = 6, room = "R18", clock = "03:00",
		title = "AMBIL DOKUMEN TRAGEDI 1988 & KUNCI TEBING R20", maxCount = 2,
		steps = { "Buka kotak altar kayu bervernis di R18", "Ambil Dokumen Tragedi 1988 & Kunci Gerbang R20" },
		hint = "Kotak kayu berada di meja rendah depan altar berlilin merah R18.",
	},
	["OBJ-24"] = {
		id = "OBJ-24", day = 6, cp = 6, room = "R12", clock = "03:40",
		title = "EVAKUASI RINA (OPSIONAL SECRET) & TUTUP HARI 6", maxCount = 2,
		steps = { "Antar Turis Rina dari R12 kembali aman ke R02", "Kembali ke Mess Petugas R03 untuk tidur terakhir" },
		hint = "Temui Rina di balik mobil R12 sebelum kembali ke Sektor A R03.",
	},
	["OBJ-25"] = {
		id = "OBJ-25", day = 7, cp = 7, room = "R15", clock = "03:15",
		title = "AKTIFKAN 3 SAKELAR GARDU R15 (URUTAN 2-1-3)", maxCount = 3,
		steps = { "Tarik Sakelar DAYA 2 di Gardu R15", "Tarik Sakelar DAYA 1 sesuai Cetak Biru", "Tarik Sakelar DAYA 3 untuk pulihkan daya" },
		hint = "Urutan sakelar tercetak di cetak biru R11: DAYA 2, lalu DAYA 1, terakhir DAYA 3.",
	},
	["OBJ-26"] = {
		id = "OBJ-26", day = 7, cp = 7, room = "R19", clock = "03:50",
		title = "PILIH JALUR AKHIR: SEGEL R13 ATAU RITUAL SUMUR R19", maxCount = 1,
		steps = { "Normal: segel R13 & kabur lewat R02", "True/Secret: bawa 3 Ofuda ke Lapangan Sumur R19" },
		hint = "Gunakan R13 untuk Normal Ending, atau lanjut ke R19 untuk True/Secret Ending.",
	},
	["OBJ-27"] = {
		id = "OBJ-27", day = 7, cp = 7, room = "R19", clock = "04:20",
		title = "PASANG 4 BATU SEGEL DI SUMUR R19 (BOSS CLIMAX)", maxCount = 4,
		steps = { "Pasang Batu Segel 1/4 (Jimat Ofuda #1)", "Pasang Batu Segel 2/4 (Boss Fase 2!)", "Pasang Batu Segel 3/4 (Jimat Ofuda #3)", "Pasang Segel Pusat 4/4 untuk kunci Boss" },
		hint = "4 pedestal bercahaya merah mengelilingi sumur berantai di tengah R19.",
	},
	["OBJ-28"] = {
		id = "OBJ-28", day = 7, cp = 7, room = "R20", clock = "05:00",
		title = "BUKA GERBANG TEBING UTARA R20 & PICU ENDING CS-04", maxCount = 1,
		steps = { "Gunakan Kunci Gerbang Tebing Utara di R20", "Naiki truk evakuasi di sinar fajar Hari 7" },
		hint = "Gerbang baja R20 berada di ujung utara Lapangan Ritual R19.",
	},
}

local ROOM_LABELS: { [string]: string } = {
	R01 = "Pos Jaga Utama",
	R02 = "Gerbang & Pom Bensin",
	R03 = "Mess Petugas",
	R04 = "Gudang Genset",
	R05 = "Mulut Terowongan",
	R06 = "Koridor Barat 1",
	R07 = "Bilik Telepon SOS",
	R08 = "Ruang Pompa Drainase",
	R09 = "Lorong Servis",
	R10 = "Pos Sinyal Rel",
	R11 = "Ruang Arsip 1988",
	R12 = "Simpang Mobil Tua",
	R13 = "Dinding Segel Lama",
	R14 = "Kuil Shinto Hutan",
	R15 = "Gardu Listrik",
	R16 = "Bunker Isolasi Medis",
	R17 = "Gerbang Desa Inunaki",
	R18 = "Rumah Kepala Desa",
	R19 = "Sumur Lapangan Ritual",
	R20 = "Tebing Keluar Utara",
}

local ITEM_DISPLAY_NAMES: { [string]: string } = {
	Key_ArchiveR11 = "KUNCI ARSIP R11",
	Card_SOSVerify = "KARTU SOS R07",
	Key_BunkerR16 = "KUNCI BUNKER R16",
	Key_CliffGateR20 = "KUNCI TEBING R20",
	Lore_Doc1988 = "BERKAS 1988",
	Cassette_1988 = "KASET 1988",
	FuelCan = "JERIKEN BBM",
	SpareFuse = "SEKERING CADANGAN",
	Map_ShrineR14 = "PETA KUIL R14",
}

-- UI Helper Factories
local function corner(p: Instance, px: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = p
end

local function stroke(p: Instance, color: Color3, thickness: number, transparency: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
	return s
end

-- Signature riveted industrial frame (outer dark gunmetal + inner amber hairline + 4 corner bolts)
local function addIndustrialRivets(parent: Frame, insetPx: number?)
	local inset = insetPx or 6
	local innerBorder = Instance.new("Frame")
	innerBorder.Name = "InnerAmberBezel"
	innerBorder.BackgroundTransparency = 1
	innerBorder.Position = UDim2.fromOffset(3, 3)
	innerBorder.Size = UDim2.new(1, -6, 1, -6)
	innerBorder.ZIndex = parent.ZIndex + 1
	innerBorder.Parent = parent
	corner(innerBorder, 3)
	stroke(innerBorder, PALETTE.AmberMuted, 1, 0.35)

	local corners = {
		{ Vector2.new(0, 0), UDim2.new(0, inset, 0, inset) },
		{ Vector2.new(1, 0), UDim2.new(1, -inset, 0, inset) },
		{ Vector2.new(0, 1), UDim2.new(0, inset, 1, -inset) },
		{ Vector2.new(1, 1), UDim2.new(1, -inset, 1, -inset) },
	}
	for i, spec in ipairs(corners) do
		local rivet = Instance.new("Frame")
		rivet.Name = "Rivet" .. tostring(i)
		rivet.AnchorPoint = spec[1]
		rivet.Position = spec[2]
		rivet.Size = UDim2.fromOffset(4, 4)
		rivet.BackgroundColor3 = Color3.fromRGB(92, 86, 76)
		rivet.BorderSizePixel = 0
		rivet.ZIndex = parent.ZIndex + 2
		rivet.Parent = parent
		corner(rivet, 2)
	end
end

-- Build Studio-native 3D Part assemblies inside ViewportFrames (zero emoji / zero flat icons!)
local viewportModels: { { model: Model, baseCFrame: CFrame, phase: number } } = {}

local function createViewportItem(parent: Frame, kind: string): ViewportFrame
	local old = parent:FindFirstChild("ItemViewport")
	if old then
		old:Destroy()
	end

	local vp = Instance.new("ViewportFrame")
	vp.Name = "ItemViewport"
	vp.BackgroundTransparency = 1
	vp.Size = UDim2.new(1, -10, 1, -22)
	vp.Position = UDim2.fromOffset(5, 4)
	vp.Ambient = Color3.fromRGB(165, 155, 140)
	vp.LightColor = Color3.fromRGB(255, 224, 168)
	vp.LightDirection = Vector3.new(-0.6, -0.7, -0.8)
	vp.ZIndex = parent.ZIndex + 2
	vp.Parent = parent

	local world = Instance.new("WorldModel")
	world.Parent = vp

	local model = Instance.new("Model")
	model.Name = "Prop3D"
	model.Parent = world

	local function addPart(
		size: Vector3,
		cf: CFrame,
		color: Color3,
		material: Enum.Material?,
		shape: Enum.PartType?
	): Part
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.Metal
		if shape then
			p.Shape = shape
		end
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end

	local rootPart: Part
	if kind == "flashlight" then
		-- Yellow-black industrial night-shift lantern flashlight
		rootPart = addPart(Vector3.new(1.5, 0.45, 0.45), CFrame.Angles(0, 0, math.rad(18)), Color3.fromRGB(218, 158, 36), Enum.Material.Metal, Enum.PartType.Cylinder)
		addPart(Vector3.new(0.42, 0.66, 0.66), rootPart.CFrame * CFrame.new(0.72, 0, 0), Color3.fromRGB(36, 38, 42), Enum.Material.Metal, Enum.PartType.Cylinder)
		addPart(Vector3.new(0.08, 0.54, 0.54), rootPart.CFrame * CFrame.new(0.92, 0, 0), Color3.fromRGB(255, 232, 164), Enum.Material.Neon, Enum.PartType.Cylinder)
		addPart(Vector3.new(0.28, 0.5, 0.5), rootPart.CFrame * CFrame.new(-0.35, 0, 0), Color3.fromRGB(28, 30, 34), Enum.Material.Rubber, Enum.PartType.Cylinder)
	elseif kind == "walkie" then
		-- Heavy 1988 guard walkie-talkie Ch-4 with antenna + green LED
		rootPart = addPart(Vector3.new(0.85, 1.35, 0.42), CFrame.Angles(0, math.rad(-22), 0), Color3.fromRGB(40, 43, 47), Enum.Material.Plastic)
		addPart(Vector3.new(0.09, 1.15, 0.09), rootPart.CFrame * CFrame.new(0.26, 1.15, 0), Color3.fromRGB(24, 24, 26), Enum.Material.Metal, Enum.PartType.Cylinder)
		addPart(Vector3.new(0.64, 0.42, 0.06), rootPart.CFrame * CFrame.new(0, 0.25, 0.22), Color3.fromRGB(22, 24, 27), Enum.Material.Metal)
		addPart(Vector3.new(0.14, 0.14, 0.08), rootPart.CFrame * CFrame.new(-0.24, 0.54, 0.21), PALETTE.Phosphor, Enum.Material.Neon)
		addPart(Vector3.new(0.56, 0.28, 0.06), rootPart.CFrame * CFrame.new(0, -0.34, 0.22), Color3.fromRGB(72, 74, 78), Enum.Material.Metal)
	elseif kind == "ofuda" then
		-- Shinto Ofuda paper talisman with vermilion seal & golden glow edge
		rootPart = addPart(Vector3.new(0.76, 1.52, 0.06), CFrame.Angles(math.rad(-8), math.rad(16), math.rad(-6)), Color3.fromRGB(234, 218, 178), Enum.Material.SmoothPlastic)
		addPart(Vector3.new(0.18, 0.96, 0.08), rootPart.CFrame * CFrame.new(0, 0.06, 0.01), Color3.fromRGB(40, 32, 28), Enum.Material.SmoothPlastic)
		addPart(Vector3.new(0.32, 0.32, 0.085), rootPart.CFrame * CFrame.new(0, -0.44, 0.015), Color3.fromRGB(192, 46, 40), Enum.Material.Neon)
		addPart(Vector3.new(0.82, 0.07, 0.08), rootPart.CFrame * CFrame.new(0, 0.72, 0), Color3.fromRGB(198, 52, 44), Enum.Material.SmoothPlastic)
	elseif kind == "card" then
		-- SOS Verification Badge Card
		rootPart = addPart(Vector3.new(1.38, 0.92, 0.07), CFrame.Angles(math.rad(-10), math.rad(-18), 0), Color3.fromRGB(222, 216, 200), Enum.Material.SmoothPlastic)
		addPart(Vector3.new(1.38, 0.24, 0.08), rootPart.CFrame * CFrame.new(0, 0.34, 0), Color3.fromRGB(186, 46, 42), Enum.Material.SmoothPlastic)
		addPart(Vector3.new(0.34, 0.34, 0.085), rootPart.CFrame * CFrame.new(-0.4, -0.06, 0.01), Color3.fromRGB(228, 178, 72), Enum.Material.Metal)
	elseif kind == "doc" then
		-- 1988 Tragedy Archive Dossier Folder
		rootPart = addPart(Vector3.new(1.22, 1.48, 0.16), CFrame.Angles(math.rad(-12), math.rad(20), 0), Color3.fromRGB(178, 146, 98), Enum.Material.Fabric)
		addPart(Vector3.new(1.06, 1.32, 0.18), rootPart.CFrame * CFrame.new(0.03, 0, 0), Color3.fromRGB(234, 224, 198), Enum.Material.SmoothPlastic)
		addPart(Vector3.new(0.66, 0.24, 0.2), rootPart.CFrame * CFrame.new(0, 0.14, 0.01) * CFrame.Angles(0, 0, math.rad(14)), Color3.fromRGB(188, 44, 40), Enum.Material.SmoothPlastic)
	else
		-- Heavy brass industrial key (default Key Item)
		rootPart = addPart(Vector3.new(0.55, 0.55, 0.12), CFrame.new(-0.42, 0, 0) * CFrame.Angles(0, math.rad(18), 0), Color3.fromRGB(220, 174, 78), Enum.Material.Metal)
		addPart(Vector3.new(1.15, 0.16, 0.1), rootPart.CFrame * CFrame.new(0.75, 0, 0), Color3.fromRGB(220, 174, 78), Enum.Material.Metal)
		addPart(Vector3.new(0.14, 0.32, 0.1), rootPart.CFrame * CFrame.new(1.1, -0.18, 0), Color3.fromRGB(204, 156, 64), Enum.Material.Metal)
		addPart(Vector3.new(0.14, 0.24, 0.1), rootPart.CFrame * CFrame.new(0.86, -0.14, 0), Color3.fromRGB(204, 156, 64), Enum.Material.Metal)
	end

	model.PrimaryPart = rootPart
	local cam = Instance.new("Camera")
	cam.FieldOfView = 34
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 0.35, 3.7), Vector3.new(0, 0, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam

	-- Prune any previously destroyed ViewportFrame models before adding new one
	for idx = #viewportModels, 1, -1 do
		local entry = viewportModels[idx]
		if not entry.model or not entry.model.Parent then
			table.remove(viewportModels, idx)
		end
	end
	table.insert(viewportModels, {
		model = model,
		baseCFrame = model:GetPivot(),
		phase = #viewportModels * 1.4,
	})
	return vp
end

-- Create Root HUD ScreenGui
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "InunakiHUD"
hudGui.IgnoreGuiInset = true
hudGui.ResetOnSpawn = false
hudGui.DisplayOrder = 10
hudGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
hudGui.Parent = playerGui

local hudContainer = Instance.new("CanvasGroup")
hudContainer.Name = "HUDContainer"
hudContainer.Size = UDim2.fromScale(1, 1)
hudContainer.BackgroundTransparency = 1
hudContainer.GroupTransparency = 0
hudContainer.Parent = hudGui

-- =========================================================================
-- 1. TOP-RIGHT SMART OBJECTIVE & FREE [H] 3D GOLDEN COMPASS HELPER HUD
-- =========================================================================
local objPanel = Instance.new("Frame")
objPanel.Name = "ObjectiveHelperPanel"
objPanel.AnchorPoint = Vector2.new(1, 0)
objPanel.Position = UDim2.new(1, -18, 0, 16)
objPanel.Size = UDim2.new(0, 328, 0, 244)
objPanel.BackgroundColor3 = PALETTE.SteelBg
objPanel.BackgroundTransparency = 0.08
objPanel.BorderSizePixel = 0
objPanel.ZIndex = 10
objPanel.Parent = hudContainer
corner(objPanel, 6)
stroke(objPanel, PALETTE.Amber, 2, 0.12)
addIndustrialRivets(objPanel, 7)

-- Subtle metallic sheen via UIGradient frame
local objSheen = Instance.new("Frame")
objSheen.Size = UDim2.fromScale(1, 1)
objSheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
objSheen.BackgroundTransparency = 0.92
objSheen.BorderSizePixel = 0
objSheen.ZIndex = 10
objSheen.Parent = objPanel
corner(objSheen, 6)
local objGrad = Instance.new("UIGradient")
objGrad.Rotation = 125
objGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 224, 160)),
	ColorSequenceKeypoint.new(0.4, Color3.fromRGB(60, 62, 68)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 14)),
})
objGrad.Parent = objSheen

local objDayHeader = Instance.new("TextLabel")
objDayHeader.Name = "DayCheckpointHeader"
objDayHeader.BackgroundTransparency = 1
objDayHeader.Position = UDim2.new(0, 16, 0, 10)
objDayHeader.Size = UDim2.new(1, -32, 0, 18)
objDayHeader.Font = Enum.Font.RobotoMono
objDayHeader.Text = "HARI 1 • CHECKPOINT 1 (CP-1)"
objDayHeader.TextColor3 = PALETTE.Amber
objDayHeader.TextSize = 12
objDayHeader.TextXAlignment = Enum.TextXAlignment.Left
objDayHeader.ZIndex = 12
objDayHeader.Parent = objPanel

local objHeaderDivider = Instance.new("Frame")
objHeaderDivider.Position = UDim2.new(0, 16, 0, 31)
objHeaderDivider.Size = UDim2.new(1, -32, 0, 1)
objHeaderDivider.BackgroundColor3 = PALETTE.AmberMuted
objHeaderDivider.BackgroundTransparency = 0.4
objHeaderDivider.BorderSizePixel = 0
objHeaderDivider.ZIndex = 12
objHeaderDivider.Parent = objPanel

local objTitleLabel = Instance.new("TextLabel")
objTitleLabel.Name = "ObjectiveTitle"
objTitleLabel.BackgroundTransparency = 1
objTitleLabel.Position = UDim2.new(0, 16, 0, 35)
objTitleLabel.Size = UDim2.new(1, -32, 0, 40)
objTitleLabel.Font = Enum.Font.GothamBold
objTitleLabel.Text = "DENGARKAN BRIEFING RADIO MANDOR KENJI (0/1)"
objTitleLabel.TextColor3 = PALETTE.Ivory
objTitleLabel.TextSize = 13
objTitleLabel.TextScaled = true
objTitleLabel.TextWrapped = true
objTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
objTitleLabel.TextYAlignment = Enum.TextYAlignment.Top
objTitleLabel.ZIndex = 12
objTitleLabel.Parent = objPanel

local objTitleConstraint = Instance.new("UITextSizeConstraint")
objTitleConstraint.MinTextSize = 11
objTitleConstraint.MaxTextSize = 14
objTitleConstraint.Parent = objTitleLabel

-- Live checklist rows (supports up to 4 dynamic steps: OBJ-25 has 3 steps, OBJ-27 has 4 steps!)
local checklistFrame = Instance.new("Frame")
checklistFrame.Name = "Checklist"
checklistFrame.BackgroundTransparency = 1
checklistFrame.Position = UDim2.new(0, 16, 0, 80)
checklistFrame.Size = UDim2.new(1, -32, 0, 52)
checklistFrame.AutomaticSize = Enum.AutomaticSize.Y
checklistFrame.ZIndex = 12
checklistFrame.Parent = objPanel

local checkListLayout = Instance.new("UIListLayout")
checkListLayout.Padding = UDim.new(0, 4)
checkListLayout.SortOrder = Enum.SortOrder.LayoutOrder
checkListLayout.Parent = checklistFrame

type CheckRow = { row: Frame, box: Frame, mark: TextLabel, text: TextLabel }
local checkRows: { CheckRow } = {}

for i = 1, 4 do
	local row = Instance.new("Frame")
	row.Name = "Step" .. tostring(i)
	row.Size = UDim2.new(1, 0, 0, 20)
	row.BackgroundTransparency = 1
	row.LayoutOrder = i
	row.Visible = i <= 2
	row.ZIndex = 12
	row.Parent = checklistFrame

	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0, 0.5)
	box.Position = UDim2.new(0, 0, 0.5, 0)
	box.Size = UDim2.fromOffset(14, 14)
	box.BackgroundColor3 = PALETTE.SteelRecessed
	box.BorderSizePixel = 0
	box.ZIndex = 13
	box.Parent = row
	corner(box, 7)
	stroke(box, PALETTE.Amber, 1.4, 0.15)

	local mark = Instance.new("TextLabel")
	mark.BackgroundTransparency = 1
	mark.Size = UDim2.fromScale(1, 1)
	mark.Font = Enum.Font.GothamBold
	mark.Text = ""
	mark.TextColor3 = PALETTE.Phosphor
	mark.TextSize = 11
	mark.ZIndex = 14
	mark.Parent = box

	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.new(0, 22, 0, 0)
	lbl.Size = UDim2.new(1, -22, 1, 0)
	lbl.Font = Enum.Font.GothamMedium
	lbl.Text = ""
	lbl.TextColor3 = PALETTE.Ash
	lbl.TextSize = 12
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 13
	lbl.Parent = row

	table.insert(checkRows, { row = row, box = box, mark = mark, text = lbl })
end

-- Contextual Tip line (anchored cleanly above [H] CTA so 3-4 checklist rows never overlap!)
local objTipLabel = Instance.new("TextLabel")
objTipLabel.Name = "ContextualTip"
objTipLabel.AnchorPoint = Vector2.new(0, 1)
objTipLabel.BackgroundTransparency = 1
objTipLabel.Position = UDim2.new(0, 16, 1, -60)
objTipLabel.Size = UDim2.new(1, -32, 0, 34)
objTipLabel.Font = Enum.Font.GothamMedium
objTipLabel.Text = "TIPS: Walkie-talkie berkedip hijau di meja kayu sebelah lampu R01."
objTipLabel.TextColor3 = PALETTE.Muted
objTipLabel.TextSize = 11
objTipLabel.TextWrapped = true
objTipLabel.TextXAlignment = Enum.TextXAlignment.Left
objTipLabel.TextYAlignment = Enum.TextYAlignment.Top
objTipLabel.ZIndex = 12
objTipLabel.Parent = objPanel

-- FREE [H] 3D Golden Compass CTA Button + 12s Cooldown Fill
local hintBtn = Instance.new("TextButton")
hintBtn.Name = "CompassHintButton"
hintBtn.Position = UDim2.new(0, 14, 1, -54)
hintBtn.Size = UDim2.new(1, -28, 0, 42)
hintBtn.BackgroundColor3 = Color3.fromRGB(36, 30, 18)
hintBtn.AutoButtonColor = false
hintBtn.BorderSizePixel = 0
hintBtn.Text = ""
hintBtn.ClipsDescendants = true
hintBtn.ZIndex = 13
hintBtn.Parent = objPanel
corner(hintBtn, 5)
local hintBtnStroke = stroke(hintBtn, PALETTE.AmberBright, 1.8, 0.05)

local hintCooldownFill = Instance.new("Frame")
hintCooldownFill.Name = "CooldownFill"
hintCooldownFill.Size = UDim2.new(0, 0, 1, 0)
hintCooldownFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
hintCooldownFill.BackgroundTransparency = 0.72
hintCooldownFill.BorderSizePixel = 0
hintCooldownFill.ZIndex = 14
hintCooldownFill.Parent = hintBtn
local cdGrad = Instance.new("UIGradient")
cdGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, PALETTE.Amber),
	ColorSequenceKeypoint.new(1, PALETTE.AmberBright),
})
cdGrad.Parent = hintCooldownFill

-- Keycap badge [H]
local hKeyCap = Instance.new("TextLabel")
hKeyCap.AnchorPoint = Vector2.new(0, 0.5)
hKeyCap.Position = UDim2.new(0, 10, 0.5, 0)
hKeyCap.Size = UDim2.fromOffset(26, 26)
hKeyCap.BackgroundColor3 = PALETTE.Amber
hKeyCap.Font = Enum.Font.RobotoMono
hKeyCap.Text = "H"
hKeyCap.TextColor3 = PALETTE.SteelRecessed
hKeyCap.TextSize = 14
hKeyCap.ZIndex = 15
hKeyCap.Parent = hintBtn
corner(hKeyCap, 4)

local hintTitleLbl = Instance.new("TextLabel")
hintTitleLbl.BackgroundTransparency = 1
hintTitleLbl.Position = UDim2.new(0, 44, 0, 4)
hintTitleLbl.Size = UDim2.new(1, -52, 0, 18)
hintTitleLbl.Font = Enum.Font.GothamBold
hintTitleLbl.Text = "BANTUAN KOMPAS EMAS 3D"
hintTitleLbl.TextColor3 = PALETTE.AmberBright
hintTitleLbl.TextSize = 12
hintTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
hintTitleLbl.ZIndex = 15
hintTitleLbl.Parent = hintBtn

local hintSubLbl = Instance.new("TextLabel")
hintSubLbl.BackgroundTransparency = 1
hintSubLbl.Position = UDim2.new(0, 44, 0, 21)
hintSubLbl.Size = UDim2.new(1, -52, 0, 16)
hintSubLbl.Font = Enum.Font.RobotoMono
hintSubLbl.Text = "GRATIS • 10 DETIK (DPadUp / Y)"
hintSubLbl.TextColor3 = PALETTE.Ivory
hintSubLbl.TextSize = 10
hintSubLbl.TextXAlignment = Enum.TextXAlignment.Left
hintSubLbl.ZIndex = 15
hintSubLbl.Parent = hintBtn

-- =========================================================================
-- 2. TOP-LEFT EXPLORATION TELEMETRY (Clock, Radio Ch-4 Waveform, Composure, Settings)
-- =========================================================================
-- Top-Left stack offset cleanly below Roblox's native 58px TopBar (zero overlap on PC/Mobile!)
local topLeftStack = Instance.new("Frame")
topLeftStack.Name = "TopLeftTelemetry"
topLeftStack.Position = UDim2.new(0, 18, 0, 58)
topLeftStack.Size = UDim2.new(0, 276, 0, 128)
topLeftStack.BackgroundTransparency = 1
topLeftStack.ZIndex = 10
topLeftStack.Parent = hudContainer

local tlLayout = Instance.new("UIListLayout")
tlLayout.Padding = UDim.new(0, 7)
tlLayout.SortOrder = Enum.SortOrder.LayoutOrder
tlLayout.Parent = topLeftStack

-- Row 1: Shift Clock + Settings Button
local clockRow = Instance.new("Frame")
clockRow.Size = UDim2.new(1, 0, 0, 34)
clockRow.BackgroundTransparency = 1
clockRow.LayoutOrder = 1
clockRow.ZIndex = 10
clockRow.Parent = topLeftStack

local clockPill = Instance.new("Frame")
clockPill.Size = UDim2.new(1, -44, 1, 0)
clockPill.BackgroundColor3 = PALETTE.SteelBg
clockPill.BackgroundTransparency = 0.08
clockPill.BorderSizePixel = 0
clockPill.ZIndex = 11
clockPill.Parent = clockRow
corner(clockPill, 5)
stroke(clockPill, PALETTE.Amber, 1.5, 0.22)

local clockLabel = Instance.new("TextLabel")
clockLabel.BackgroundTransparency = 1
clockLabel.Position = UDim2.new(0, 12, 0, 0)
clockLabel.Size = UDim2.new(1, -24, 1, 0)
clockLabel.Font = Enum.Font.RobotoMono
clockLabel.Text = "HARI 1  |  23:00 WIB"
clockLabel.TextColor3 = PALETTE.AmberBright
clockLabel.TextSize = 15
clockLabel.TextXAlignment = Enum.TextXAlignment.Left
clockLabel.ZIndex = 12
clockLabel.Parent = clockPill

local settingsBtn = Instance.new("TextButton")
settingsBtn.Name = "SettingsButton"
settingsBtn.AnchorPoint = Vector2.new(1, 0)
settingsBtn.Position = UDim2.new(1, 0, 0, 0)
settingsBtn.Size = UDim2.fromOffset(38, 34)
settingsBtn.BackgroundColor3 = PALETTE.SteelBg
settingsBtn.BackgroundTransparency = 0.08
settingsBtn.BorderSizePixel = 0
settingsBtn.Font = Enum.Font.RobotoMono
settingsBtn.Text = "TAB"
settingsBtn.TextColor3 = PALETTE.Ivory
settingsBtn.TextSize = 11
settingsBtn.ZIndex = 11
settingsBtn.Parent = clockRow
corner(settingsBtn, 5)
stroke(settingsBtn, PALETTE.SteelBorder, 1.4, 0.15)

-- Row 2: Saluran Radio 4 + Animated Waveform Bars
local radioPill = Instance.new("Frame")
radioPill.Size = UDim2.new(1, 0, 0, 34)
radioPill.BackgroundColor3 = PALETTE.SteelBg
radioPill.BackgroundTransparency = 0.1
radioPill.BorderSizePixel = 0
radioPill.LayoutOrder = 2
radioPill.ZIndex = 11
radioPill.Parent = topLeftStack
corner(radioPill, 5)
local radioStroke = stroke(radioPill, PALETTE.SteelBorder, 1.2, 0.2)

local radioLed = Instance.new("Frame")
radioLed.AnchorPoint = Vector2.new(0, 0.5)
radioLed.Position = UDim2.new(0, 11, 0.5, 0)
radioLed.Size = UDim2.fromOffset(8, 8)
radioLed.BackgroundColor3 = PALETTE.Phosphor
radioLed.BorderSizePixel = 0
radioLed.ZIndex = 12
radioLed.Parent = radioPill
corner(radioLed, 4)

local radioLabel = Instance.new("TextLabel")
radioLabel.BackgroundTransparency = 1
radioLabel.Position = UDim2.new(0, 26, 0, 0)
radioLabel.Size = UDim2.new(0, 150, 1, 0)
radioLabel.Font = Enum.Font.GothamBold
radioLabel.Text = "SALURAN RADIO 4"
radioLabel.TextColor3 = PALETTE.Ivory
radioLabel.TextSize = 12
radioLabel.TextXAlignment = Enum.TextXAlignment.Left
radioLabel.ZIndex = 12
radioLabel.Parent = radioPill

local waveContainer = Instance.new("Frame")
waveContainer.AnchorPoint = Vector2.new(1, 0.5)
waveContainer.Position = UDim2.new(1, -12, 0.5, 0)
waveContainer.Size = UDim2.fromOffset(58, 18)
waveContainer.BackgroundTransparency = 1
waveContainer.ZIndex = 12
waveContainer.Parent = radioPill

local waveBars: { Frame } = {}
for i = 1, 7 do
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.Position = UDim2.new(0, (i - 1) * 8, 0.5, 0)
	bar.Size = UDim2.fromOffset(5, 4)
	bar.BackgroundColor3 = PALETTE.Phosphor
	bar.BorderSizePixel = 0
	bar.ZIndex = 13
	bar.Parent = waveContainer
	corner(bar, 2)
	table.insert(waveBars, bar)
end

-- Row 3: Ketenangan (Composure) Gauge
local composurePill = Instance.new("Frame")
composurePill.Size = UDim2.new(1, 0, 0, 38)
composurePill.BackgroundColor3 = PALETTE.SteelBg
composurePill.BackgroundTransparency = 0.1
composurePill.BorderSizePixel = 0
composurePill.LayoutOrder = 3
composurePill.ZIndex = 11
composurePill.Parent = topLeftStack
corner(composurePill, 5)
stroke(composurePill, PALETTE.CrimsonDark, 1.3, 0.15)

local compTitle = Instance.new("TextLabel")
compTitle.BackgroundTransparency = 1
compTitle.Position = UDim2.new(0, 12, 0, 3)
compTitle.Size = UDim2.new(0.6, 0, 0, 15)
compTitle.Font = Enum.Font.GothamBold
compTitle.Text = "KETENANGAN"
compTitle.TextColor3 = PALETTE.Ash
compTitle.TextSize = 11
compTitle.TextXAlignment = Enum.TextXAlignment.Left
compTitle.ZIndex = 12
compTitle.Parent = composurePill

local compValLbl = Instance.new("TextLabel")
compValLbl.BackgroundTransparency = 1
compValLbl.AnchorPoint = Vector2.new(1, 0)
compValLbl.Position = UDim2.new(1, -12, 0, 3)
compValLbl.Size = UDim2.new(0.35, 0, 0, 15)
compValLbl.Font = Enum.Font.RobotoMono
compValLbl.Text = "100%"
compValLbl.TextColor3 = PALETTE.Ivory
compValLbl.TextSize = 11
compValLbl.TextXAlignment = Enum.TextXAlignment.Right
compValLbl.ZIndex = 12
compValLbl.Parent = composurePill

local compTrack = Instance.new("Frame")
compTrack.Position = UDim2.new(0, 12, 0, 22)
compTrack.Size = UDim2.new(1, -24, 0, 9)
compTrack.BackgroundColor3 = PALETTE.SteelRecessed
compTrack.BorderSizePixel = 0
compTrack.ClipsDescendants = true
compTrack.ZIndex = 12
compTrack.Parent = composurePill
corner(compTrack, 3)

local compFill = Instance.new("Frame")
compFill.Size = UDim2.new(1, 0, 1, 0)
compFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
compFill.BorderSizePixel = 0
compFill.ZIndex = 13
compFill.Parent = compTrack
corner(compFill, 3)
local compGrad = Instance.new("UIGradient")
compGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(142, 36, 36)),
	ColorSequenceKeypoint.new(1, PALETTE.Crimson),
})
compGrad.Parent = compFill

-- =========================================================================
-- 3. CO-OP PARTY STATUS STRIP (Left-Mid) & HIDING INDICATOR PILL (Top-Center)
-- =========================================================================
local partyContainer = Instance.new("Frame")
partyContainer.Name = "CoopPartyStrip"
partyContainer.Position = UDim2.new(0, 18, 0, 196)
partyContainer.Size = UDim2.new(0, 236, 0, 160)
partyContainer.BackgroundTransparency = 1
partyContainer.Visible = false
partyContainer.ZIndex = 10
partyContainer.Parent = hudContainer

local partyLayout = Instance.new("UIListLayout")
partyLayout.Padding = UDim.new(0, 6)
partyLayout.SortOrder = Enum.SortOrder.LayoutOrder
partyLayout.Parent = partyContainer

local hidingPill = Instance.new("Frame")
hidingPill.Name = "HidingIndicator"
hidingPill.AnchorPoint = Vector2.new(0.5, 0)
hidingPill.Position = UDim2.new(0.5, 0, 0, 58)
hidingPill.Size = UDim2.fromOffset(332, 34)
hidingPill.BackgroundColor3 = PALETTE.SteelBg
hidingPill.BackgroundTransparency = 0.1
hidingPill.BorderSizePixel = 0
hidingPill.Visible = false
hidingPill.ZIndex = 14
hidingPill.Parent = hudContainer
corner(hidingPill, 17)
stroke(hidingPill, PALETTE.Phosphor, 1.5, 0.2)

local hidingLabel = Instance.new("TextLabel")
hidingLabel.BackgroundTransparency = 1
hidingLabel.Size = UDim2.fromScale(1, 1)
hidingLabel.Font = Enum.Font.GothamBold
hidingLabel.Text = "TERSEMBUNYI — Matikan Senter [F] • [C]/[E] Keluar"
hidingLabel.TextColor3 = PALETTE.Phosphor
hidingLabel.TextSize = 12
hidingLabel.ZIndex = 15
hidingLabel.Parent = hidingPill

-- =========================================================================
-- 4. BOTTOM-LEFT SURVIVAL GAUGES (Stamina + Baterai Senter + Suara/Stealth)
-- =========================================================================
local gaugesPanel = Instance.new("Frame")
gaugesPanel.Name = "SurvivalGauges"
gaugesPanel.AnchorPoint = Vector2.new(0, 1)
gaugesPanel.Position = UDim2.new(0, 18, 1, -18)
gaugesPanel.Size = UDim2.new(0, 246, 0, 134)
gaugesPanel.BackgroundColor3 = PALETTE.SteelBg
gaugesPanel.BackgroundTransparency = 0.1
gaugesPanel.BorderSizePixel = 0
gaugesPanel.ZIndex = 10
gaugesPanel.Parent = hudContainer
corner(gaugesPanel, 6)
stroke(gaugesPanel, PALETTE.SteelBorder, 1.4, 0.15)
addIndustrialRivets(gaugesPanel, 6)

local function createGaugeRow(yOffset: number, labelText: string, rightText: string, gradStart: Color3, gradEnd: Color3)
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.new(0, 14, 0, yOffset)
	lbl.Size = UDim2.new(0.62, 0, 0, 16)
	lbl.Font = Enum.Font.GothamBold
	lbl.Text = labelText
	lbl.TextColor3 = PALETTE.Ivory
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 12
	lbl.Parent = gaugesPanel

	local val = Instance.new("TextLabel")
	val.BackgroundTransparency = 1
	val.AnchorPoint = Vector2.new(1, 0)
	val.Position = UDim2.new(1, -14, 0, yOffset)
	val.Size = UDim2.new(0.36, 0, 0, 16)
	val.Font = Enum.Font.RobotoMono
	val.Text = rightText
	val.TextColor3 = PALETTE.AmberBright
	val.TextSize = 11
	val.TextXAlignment = Enum.TextXAlignment.Right
	val.ZIndex = 12
	val.Parent = gaugesPanel

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 14, 0, yOffset + 19)
	track.Size = UDim2.new(1, -28, 0, 11)
	track.BackgroundColor3 = PALETTE.SteelRecessed
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.ZIndex = 12
	track.Parent = gaugesPanel
	corner(track, 3)
	stroke(track, Color3.fromRGB(48, 50, 56), 1, 0.25)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	fill.BorderSizePixel = 0
	fill.ZIndex = 13
	fill.Parent = track
	corner(fill, 2)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, gradStart),
		ColorSequenceKeypoint.new(1, gradEnd),
	})
	g.Parent = fill

	return val, fill
end

local staminaValLbl, staminaFill = createGaugeRow(12, "STAMINA [SHIFT]", "100%", Color3.fromRGB(168, 112, 34), PALETTE.AmberBright)
local batteryValLbl, batteryFill = createGaugeRow(52, "BATERAI SENTER [F]", "100% OFF", Color3.fromRGB(186, 134, 42), Color3.fromRGB(255, 224, 128))
local noiseValLbl, noiseFill = createGaugeRow(92, "SUARA / STEALTH [C]", "SENYAP", Color3.fromRGB(48, 146, 84), PALETTE.Amber)
noiseFill.Size = UDim2.new(0.06, 0, 1, 0)

-- =========================================================================
-- 5. BOTTOM-CENTER 4-SLOT INDUSTRIAL HOTBAR (Real 3D ViewportFrame Models)
-- =========================================================================
local hotbarFrame = Instance.new("Frame")
hotbarFrame.Name = "EquipmentHotbar"
hotbarFrame.AnchorPoint = Vector2.new(0.5, 1)
hotbarFrame.Position = UDim2.new(0.5, 0, 1, -16)
hotbarFrame.Size = UDim2.fromOffset(368, 86)
hotbarFrame.BackgroundTransparency = 1
hotbarFrame.ZIndex = 10
hotbarFrame.Parent = hudContainer

local hbLayout = Instance.new("UIListLayout")
hbLayout.FillDirection = Enum.FillDirection.Horizontal
hbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
hbLayout.Padding = UDim.new(0, 8)
hbLayout.Parent = hotbarFrame

type HotbarSlot = { frame: TextButton, stroke: UIStroke, title: TextLabel, badge: TextLabel, topBar: Frame }
local hotbarSlots: { HotbarSlot } = {}

local SLOT_DEFS = {
	{ num = "1", name = "SENTER", kind = "flashlight", badge = "" },
	{ num = "2", name = "WALKIE CH-4", kind = "walkie", badge = "CH-4" },
	{ num = "3", name = "JIMAT OFUDA", kind = "ofuda", badge = "0/3" },
	{ num = "4", name = "ITEM KUNCI", kind = "key", badge = "KOSONG" },
}

for idx, def in ipairs(SLOT_DEFS) do
	local slot = Instance.new("TextButton")
	slot.Name = "Slot" .. def.num
	slot.Size = UDim2.fromOffset(86, 86)
	slot.BackgroundColor3 = PALETTE.SteelBg
	slot.BackgroundTransparency = 0.08
	slot.BorderSizePixel = 0
	slot.AutoButtonColor = false
	slot.Text = ""
	slot.LayoutOrder = idx
	slot.ZIndex = 11
	slot.Parent = hotbarFrame
	corner(slot, 6)
	local sStroke = stroke(slot, PALETTE.SteelBorder, 1.6, 0.1)

	local topBar = Instance.new("Frame")
	topBar.Name = "EquippedIndicator"
	topBar.AnchorPoint = Vector2.new(0.5, 0)
	topBar.Position = UDim2.new(0.5, 0, 0, 0)
	topBar.Size = UDim2.new(0.7, 0, 0, 3)
	topBar.BackgroundColor3 = PALETTE.AmberBright
	topBar.BorderSizePixel = 0
	topBar.Visible = false
	topBar.ZIndex = 16
	topBar.Parent = slot
	corner(topBar, 2)

	local numBadge = Instance.new("TextLabel")
	numBadge.Position = UDim2.fromOffset(5, 4)
	numBadge.Size = UDim2.fromOffset(18, 16)
	numBadge.BackgroundColor3 = PALETTE.SteelRecessed
	numBadge.Font = Enum.Font.RobotoMono
	numBadge.Text = def.num
	numBadge.TextColor3 = PALETTE.Amber
	numBadge.TextSize = 11
	numBadge.ZIndex = 15
	numBadge.Parent = slot
	corner(numBadge, 3)

	local statusBadge = Instance.new("TextLabel")
	statusBadge.AnchorPoint = Vector2.new(1, 0)
	statusBadge.Position = UDim2.new(1, -5, 0, 4)
	statusBadge.Size = UDim2.fromOffset(52, 16)
	statusBadge.BackgroundTransparency = 1
	statusBadge.Font = Enum.Font.RobotoMono
	statusBadge.Text = def.badge
	statusBadge.TextColor3 = PALETTE.Ash
	statusBadge.TextSize = 10
	statusBadge.TextXAlignment = Enum.TextXAlignment.Right
	statusBadge.ZIndex = 15
	statusBadge.Parent = slot

	createViewportItem(slot :: any, def.kind)

	local title = Instance.new("TextLabel")
	title.AnchorPoint = Vector2.new(0.5, 1)
	title.Position = UDim2.new(0.5, 0, 1, -4)
	title.Size = UDim2.new(1, -8, 0, 15)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.Text = def.name
	title.TextColor3 = PALETTE.Ivory
	title.TextSize = 9
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.ZIndex = 15
	title.Parent = slot

	local slotIdx = idx
	slot.MouseButton1Click:Connect(function()
		clientBus:Fire("EquipSlot", { slot = slotIdx })
	end)

	table.insert(hotbarSlots, { frame = slot, stroke = sStroke, title = title, badge = statusBadge, topBar = topBar })
end

-- =========================================================================
-- 6. CO-OP REVIVE PROGRESS BAR (Center-Bottom when reviving / near downed player)
-- =========================================================================
local revivePanel = Instance.new("Frame")
revivePanel.Name = "ReviveProgressPanel"
revivePanel.AnchorPoint = Vector2.new(0.5, 1)
revivePanel.Position = UDim2.new(0.5, 0, 1, -196)
revivePanel.Size = UDim2.fromOffset(310, 52)
revivePanel.BackgroundColor3 = PALETTE.SteelBg
revivePanel.BackgroundTransparency = 0.06
revivePanel.BorderSizePixel = 0
revivePanel.Visible = false
revivePanel.ZIndex = 18
revivePanel.Parent = hudContainer
corner(revivePanel, 6)
stroke(revivePanel, PALETTE.Phosphor, 1.8, 0.1)

local reviveLabel = Instance.new("TextLabel")
reviveLabel.BackgroundTransparency = 1
reviveLabel.Position = UDim2.new(0, 12, 0, 6)
reviveLabel.Size = UDim2.new(1, -24, 0, 18)
reviveLabel.Font = Enum.Font.GothamBold
reviveLabel.Text = "TAHAN [R] / [F] UNTUK PULIHKAN REKAN"
reviveLabel.TextColor3 = PALETTE.Ivory
reviveLabel.TextSize = 12
reviveLabel.ZIndex = 19
reviveLabel.Parent = revivePanel

local reviveTrack = Instance.new("Frame")
reviveTrack.Position = UDim2.new(0, 12, 0, 30)
reviveTrack.Size = UDim2.new(1, -24, 0, 11)
reviveTrack.BackgroundColor3 = PALETTE.SteelRecessed
reviveTrack.BorderSizePixel = 0
reviveTrack.ClipsDescendants = true
reviveTrack.ZIndex = 19
reviveTrack.Parent = revivePanel
corner(reviveTrack, 3)

local reviveFill = Instance.new("Frame")
reviveFill.Size = UDim2.new(0, 0, 1, 0)
reviveFill.BackgroundColor3 = PALETTE.Phosphor
reviveFill.BorderSizePixel = 0
reviveFill.ZIndex = 20
reviveFill.Parent = reviveTrack
corner(reviveFill, 3)

-- Local Player Downed Alert Banner (visible whenever LocalPlayer is Downed in Co-Op)
local downedBanner = Instance.new("Frame")
downedBanner.Name = "LocalDownedBanner"
downedBanner.AnchorPoint = Vector2.new(0.5, 1)
downedBanner.Position = UDim2.new(0.5, 0, 1, -196)
downedBanner.Size = UDim2.fromOffset(368, 46)
downedBanner.BackgroundColor3 = PALETTE.CrimsonDark
downedBanner.BackgroundTransparency = 0.08
downedBanner.BorderSizePixel = 0
downedBanner.Visible = false
downedBanner.ZIndex = 21
downedBanner.Parent = hudContainer
corner(downedBanner, 6)
stroke(downedBanner, PALETTE.Crimson, 1.8, 0.05)

local downedBannerLabel = Instance.new("TextLabel")
downedBannerLabel.BackgroundTransparency = 1
downedBannerLabel.Position = UDim2.new(0, 12, 0, 0)
downedBannerLabel.Size = UDim2.new(1, -24, 1, 0)
downedBannerLabel.Font = Enum.Font.Oswald
downedBannerLabel.Text = "TUMBANG — MENUNGGU REKAN MENAHAN [F] (35 DTK)"
downedBannerLabel.TextColor3 = PALETTE.Ivory
downedBannerLabel.TextSize = 16
downedBannerLabel.ZIndex = 22
downedBannerLabel.Parent = downedBanner

-- =========================================================================
-- 7. INDONESIAN SUBTITLE BAR (Bottom-Center above Hotbar, ON by default)
-- =========================================================================
local subtitleBox = Instance.new("CanvasGroup")
subtitleBox.Name = "IndonesianSubtitleBar"
subtitleBox.AnchorPoint = Vector2.new(0.5, 1)
subtitleBox.Position = UDim2.new(0.5, 0, 1, -112)
subtitleBox.Size = UDim2.new(0.62, 0, 0, 70)
subtitleBox.BackgroundColor3 = Color3.fromRGB(12, 13, 15)
subtitleBox.BackgroundTransparency = 0.12
subtitleBox.BorderSizePixel = 0
subtitleBox.GroupTransparency = 1
subtitleBox.Visible = false
subtitleBox.ZIndex = 30
subtitleBox.Parent = hudGui -- Parented to hudGui so it stays visible during cutscenes too!
corner(subtitleBox, 6)
stroke(subtitleBox, PALETTE.AmberMuted, 1.4, 0.25)

local subSizeLimit = Instance.new("UISizeConstraint")
subSizeLimit.MaxSize = Vector2.new(720, 96)
subSizeLimit.MinSize = Vector2.new(290, 58)
subSizeLimit.Parent = subtitleBox

local subSpeaker = Instance.new("TextLabel")
subSpeaker.Name = "Speaker"
subSpeaker.BackgroundTransparency = 1
subSpeaker.Position = UDim2.new(0, 16, 0, 7)
subSpeaker.Size = UDim2.new(1, -32, 0, 16)
subSpeaker.Font = Enum.Font.RobotoMono
subSpeaker.Text = "MANDOR KENJI • SALURAN 4"
subSpeaker.TextColor3 = PALETTE.AmberBright
subSpeaker.TextSize = 12
subSpeaker.TextXAlignment = Enum.TextXAlignment.Center
subSpeaker.ZIndex = 31
subSpeaker.Parent = subtitleBox

local subText = Instance.new("TextLabel")
subText.Name = "Caption"
subText.BackgroundTransparency = 1
subText.Position = UDim2.new(0, 18, 0, 24)
subText.Size = UDim2.new(1, -36, 1, -30)
subText.Font = Enum.Font.GothamMedium
subText.Text = ""
subText.TextColor3 = PALETTE.Ivory
subText.TextSize = 15
subText.TextWrapped = true
subText.TextXAlignment = Enum.TextXAlignment.Center
subText.TextYAlignment = Enum.TextYAlignment.Center
subText.ZIndex = 31
subText.Parent = subtitleBox

-- Notification Toast banner (checkpoint saved / item acquired)
local toastFrame = Instance.new("CanvasGroup")
toastFrame.Name = "CheckpointToast"
toastFrame.AnchorPoint = Vector2.new(0.5, 0)
toastFrame.Position = UDim2.new(0.5, 0, 0, 62)
toastFrame.Size = UDim2.fromOffset(370, 44)
toastFrame.BackgroundColor3 = PALETTE.SteelBg
toastFrame.BackgroundTransparency = 0.08
toastFrame.GroupTransparency = 1
toastFrame.Visible = false
toastFrame.ZIndex = 25
toastFrame.Parent = hudGui
corner(toastFrame, 6)
stroke(toastFrame, PALETTE.AmberBright, 1.5, 0.1)

local toastLabel = Instance.new("TextLabel")
toastLabel.BackgroundTransparency = 1
toastLabel.Position = UDim2.new(0, 14, 0, 0)
toastLabel.Size = UDim2.new(1, -28, 1, 0)
toastLabel.Font = Enum.Font.GothamBold
toastLabel.Text = ""
toastLabel.TextColor3 = PALETTE.AmberBright
toastLabel.TextSize = 13
toastLabel.ZIndex = 26
toastLabel.Parent = toastFrame

local toastVersion = 0
local function showToast(msg: string, duration: number?)
	toastVersion += 1
	local myVer = toastVersion
	toastLabel.Text = msg
	toastFrame.Visible = true
	toastFrame.GroupTransparency = 1
	TweenService:Create(toastFrame, TweenInfo.new(0.25), { GroupTransparency = 0 }):Play()
	task.delay(duration or 3.2, function()
		if toastVersion ~= myVer then
			return
		end
		local tw = TweenService:Create(toastFrame, TweenInfo.new(0.35), { GroupTransparency = 1 })
		tw:Play()
		tw.Completed:Wait()
		if toastVersion == myVer then
			toastFrame.Visible = false
		end
	end)
end

-- =========================================================================
-- 8. SETTINGS MODAL ([Tab] / Gear Button) — Comfort Mode, Subtitles, Volumes
-- =========================================================================
local settingsBackdrop = Instance.new("Frame")
settingsBackdrop.Name = "SettingsBackdrop"
settingsBackdrop.Size = UDim2.fromScale(1, 1)
settingsBackdrop.BackgroundColor3 = Color3.fromRGB(6, 7, 9)
settingsBackdrop.BackgroundTransparency = 0.35
settingsBackdrop.Visible = false
settingsBackdrop.ZIndex = 60
settingsBackdrop.Parent = hudGui

local settingsModal = Instance.new("Frame")
settingsModal.Name = "SettingsModal"
settingsModal.AnchorPoint = Vector2.new(0.5, 0.5)
settingsModal.Position = UDim2.fromScale(0.5, 0.5)
settingsModal.Size = UDim2.fromOffset(440, 396)
settingsModal.BackgroundColor3 = PALETTE.SteelBg
settingsModal.BorderSizePixel = 0
settingsModal.ZIndex = 61
settingsModal.Parent = settingsBackdrop
corner(settingsModal, 8)
stroke(settingsModal, PALETTE.Amber, 2, 0.1)
addIndustrialRivets(settingsModal, 8)

local smTitle = Instance.new("TextLabel")
smTitle.BackgroundTransparency = 1
smTitle.Position = UDim2.new(0, 22, 0, 16)
smTitle.Size = UDim2.new(1, -80, 0, 26)
smTitle.Font = Enum.Font.Oswald
smTitle.Text = "PENGATURAN SHIFT & AKSESIBILITAS"
smTitle.TextColor3 = PALETTE.AmberBright
smTitle.TextSize = 22
smTitle.TextXAlignment = Enum.TextXAlignment.Left
smTitle.ZIndex = 63
smTitle.Parent = settingsModal

local smCloseBtn = Instance.new("TextButton")
smCloseBtn.AnchorPoint = Vector2.new(1, 0)
smCloseBtn.Position = UDim2.new(1, -18, 0, 16)
smCloseBtn.Size = UDim2.fromOffset(66, 28)
smCloseBtn.BackgroundColor3 = PALETTE.SteelElevated
smCloseBtn.Font = Enum.Font.RobotoMono
smCloseBtn.Text = "TUTUP"
smCloseBtn.TextColor3 = PALETTE.Ivory
smCloseBtn.TextSize = 12
smCloseBtn.ZIndex = 64
smCloseBtn.Parent = settingsModal
corner(smCloseBtn, 4)
stroke(smCloseBtn, PALETTE.SteelBorder, 1.2, 0.1)

local settingsRefreshers: { () -> () } = {}

local function persistSettingsToServer()
	local sf = ReplicatedStorage:FindFirstChild("InunakiShared")
	local rf = sf and sf:FindFirstChild("Remotes")
	local pa = rf and rf:FindFirstChild("PlayerAction") :: RemoteEvent?
	if pa then
		pa:FireServer({
			action = "UpdateSettings",
			settings = {
				ComfortMode = localPlayer:GetAttribute("Inunaki_ComfortMode") == true,
				SubtitleEnabled = localPlayer:GetAttribute("Inunaki_SubtitlesOn") ~= false,
				MasterVolume = tonumber(localPlayer:GetAttribute("Inunaki_MasterVol")) or 0.85,
				BgmVolume = tonumber(localPlayer:GetAttribute("Inunaki_BgmVol")) or 1.0,
			},
		})
	end
end

local function buildToggleRow(yPos: number, titleText: string, descText: string, attrName: string)
	local row = Instance.new("Frame")
	row.Position = UDim2.new(0, 22, 0, yPos)
	row.Size = UDim2.new(1, -44, 0, 56)
	row.BackgroundColor3 = PALETTE.SteelElevated
	row.BorderSizePixel = 0
	row.ZIndex = 63
	row.Parent = settingsModal
	corner(row, 5)
	stroke(row, PALETTE.SteelBorder, 1, 0.25)

	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.new(0, 12, 0, 7)
	t.Size = UDim2.new(1, -96, 0, 18)
	t.Font = Enum.Font.GothamBold
	t.Text = titleText
	t.TextColor3 = PALETTE.Ivory
	t.TextSize = 13
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 64
	t.Parent = row

	local d = Instance.new("TextLabel")
	d.BackgroundTransparency = 1
	d.Position = UDim2.new(0, 12, 0, 26)
	d.Size = UDim2.new(1, -96, 0, 24)
	d.Font = Enum.Font.GothamMedium
	d.Text = descText
	d.TextColor3 = PALETTE.Muted
	d.TextSize = 11
	d.TextWrapped = true
	d.TextXAlignment = Enum.TextXAlignment.Left
	d.ZIndex = 64
	d.Parent = row

	local btn = Instance.new("TextButton")
	btn.AnchorPoint = Vector2.new(1, 0.5)
	btn.Position = UDim2.new(1, -12, 0.5, 0)
	btn.Size = UDim2.fromOffset(70, 28)
	btn.Font = Enum.Font.RobotoMono
	btn.TextSize = 12
	btn.ZIndex = 65
	btn.Parent = row
	corner(btn, 4)
	local bStroke = stroke(btn, PALETTE.Amber, 1.2, 0.2)

	local function refresh()
		local on = localPlayer:GetAttribute(attrName) == true
		btn.Text = if on then "AKTIF" else "MATI"
		btn.BackgroundColor3 = if on then PALETTE.PhosphorDim else PALETTE.SteelRecessed
		btn.TextColor3 = if on then PALETTE.Phosphor else PALETTE.Ash
		bStroke.Color = if on then PALETTE.Phosphor else PALETTE.SteelBorder
	end
	refresh()
	table.insert(settingsRefreshers, refresh)

	btn.MouseButton1Click:Connect(function()
		local nextVal = not (localPlayer:GetAttribute(attrName) == true)
		localPlayer:SetAttribute(attrName, nextVal)
		refresh()
		clientBus:Fire("SettingsChanged", { key = attrName, value = nextVal })
		persistSettingsToServer()
	end)
end

local function buildStepSliderRow(yPos: number, titleText: string, attrName: string)
	local row = Instance.new("Frame")
	row.Position = UDim2.new(0, 22, 0, yPos)
	row.Size = UDim2.new(1, -44, 0, 52)
	row.BackgroundColor3 = PALETTE.SteelElevated
	row.BorderSizePixel = 0
	row.ZIndex = 63
	row.Parent = settingsModal
	corner(row, 5)
	stroke(row, PALETTE.SteelBorder, 1, 0.25)

	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.new(0, 12, 0, 6)
	t.Size = UDim2.new(0.65, 0, 0, 18)
	t.Font = Enum.Font.GothamBold
	t.Text = titleText
	t.TextColor3 = PALETTE.Ivory
	t.TextSize = 12
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 64
	t.Parent = row

	local pctLbl = Instance.new("TextLabel")
	pctLbl.BackgroundTransparency = 1
	pctLbl.AnchorPoint = Vector2.new(1, 0)
	pctLbl.Position = UDim2.new(1, -12, 0, 6)
	pctLbl.Size = UDim2.new(0.3, 0, 0, 18)
	pctLbl.Font = Enum.Font.RobotoMono
	pctLbl.TextColor3 = PALETTE.AmberBright
	pctLbl.TextSize = 12
	pctLbl.TextXAlignment = Enum.TextXAlignment.Right
	pctLbl.ZIndex = 64
	pctLbl.Parent = row

	local minusBtn = Instance.new("TextButton")
	minusBtn.Position = UDim2.new(0, 12, 0, 27)
	minusBtn.Size = UDim2.fromOffset(26, 18)
	minusBtn.BackgroundColor3 = PALETTE.SteelRecessed
	minusBtn.Font = Enum.Font.RobotoMono
	minusBtn.Text = "-"
	minusBtn.TextColor3 = PALETTE.Ivory
	minusBtn.TextSize = 14
	minusBtn.ZIndex = 65
	minusBtn.Parent = row
	corner(minusBtn, 3)

	local plusBtn = Instance.new("TextButton")
	plusBtn.AnchorPoint = Vector2.new(1, 0)
	plusBtn.Position = UDim2.new(1, -12, 0, 27)
	plusBtn.Size = UDim2.fromOffset(26, 18)
	plusBtn.BackgroundColor3 = PALETTE.SteelRecessed
	plusBtn.Font = Enum.Font.RobotoMono
	plusBtn.Text = "+"
	plusBtn.TextColor3 = PALETTE.Ivory
	plusBtn.TextSize = 14
	plusBtn.ZIndex = 65
	plusBtn.Parent = row
	corner(plusBtn, 3)

	local track = Instance.new("TextButton")
	track.Position = UDim2.new(0, 46, 0, 30)
	track.Size = UDim2.new(1, -92, 0, 12)
	track.BackgroundColor3 = PALETTE.SteelRecessed
	track.AutoButtonColor = false
	track.Text = ""
	track.ZIndex = 64
	track.Parent = row
	corner(track, 3)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = PALETTE.Amber
	fill.BorderSizePixel = 0
	fill.ZIndex = 65
	fill.Parent = track
	corner(fill, 3)

	local function refreshFromAttr()
		local cur = math.clamp(tonumber(localPlayer:GetAttribute(attrName)) or 0.85, 0, 1)
		fill.Size = UDim2.new(cur, 0, 1, 0)
		pctLbl.Text = string.format("%d%%", math.floor(cur * 100 + 0.5))
	end

	local function setVal(v: number, syncServer: boolean?)
		local clamped = math.clamp(math.floor(v * 20 + 0.5) / 20, 0, 1)
		localPlayer:SetAttribute(attrName, clamped)
		refreshFromAttr()
		clientBus:Fire("SettingsChanged", { key = attrName, value = clamped })
		if syncServer then
			persistSettingsToServer()
		end
	end

	refreshFromAttr()
	table.insert(settingsRefreshers, refreshFromAttr)

	minusBtn.MouseButton1Click:Connect(function()
		setVal((tonumber(localPlayer:GetAttribute(attrName)) or 0.85) - 0.1, true)
	end)
	plusBtn.MouseButton1Click:Connect(function()
		setVal((tonumber(localPlayer:GetAttribute(attrName)) or 0.85) + 0.1, true)
	end)
	track.MouseButton1Down:Connect(function(x: number)
		local rel = (x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
		setVal(rel, true)
	end)
end

buildToggleRow(
	58,
	"Reduce Flashing / Comfort Mode",
	"Nonaktifkan kilatan lampu ekstrem, lembutkan jumpscare & batas guncangan kamera.",
	"Inunaki_ComfortMode"
)
buildToggleRow(
	124,
	"Subtitle Bahasa Indonesia",
	"Tampilkan terjemahan bahasa Indonesia untuk seluruh dialog en-US & radio.",
	"Inunaki_SubtitlesOn"
)
buildStepSliderRow(190, "VOLUME MASTER", "Inunaki_MasterVol")
buildStepSliderRow(252, "VOLUME MUSIK LATAR (BGM)", "Inunaki_BgmVol")

local controlsLegend = Instance.new("TextLabel")
controlsLegend.BackgroundColor3 = PALETTE.SteelRecessed
controlsLegend.Position = UDim2.new(0, 22, 0, 316)
controlsLegend.Size = UDim2.new(1, -44, 0, 62)
controlsLegend.Font = Enum.Font.RobotoMono
controlsLegend.Text = "KONTROL: [F] Senter  •  [Shift] Lari  •  [C] Jongkok/Sembunyi\n[E] Interaksi  •  [H] Kompas Emas Gratis  •  [R/F] Pulihkan Rekan"
controlsLegend.TextColor3 = PALETTE.Ash
controlsLegend.TextSize = 11
controlsLegend.TextWrapped = true
controlsLegend.ZIndex = 63
controlsLegend.Parent = settingsModal
corner(controlsLegend, 5)
stroke(controlsLegend, PALETTE.SteelBorder, 1, 0.35)

local function toggleSettings(forceState: boolean?)
	local nextOpen = if forceState ~= nil then forceState else not settingsBackdrop.Visible
	settingsBackdrop.Visible = nextOpen
end

settingsBtn.MouseButton1Click:Connect(function()
	toggleSettings()
end)
smCloseBtn.MouseButton1Click:Connect(function()
	toggleSettings(false)
end)

ContextActionService:BindAction("InunakiToggleSettings", function(_, state)
	if state == Enum.UserInputState.Begin then
		toggleSettings()
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.Tab)

-- =========================================================================
-- 9. SUBTITLE ENGINE & RADIO WAVEFORM STATE
-- =========================================================================
local subtitleVersion = 0
local radioSpeakingUntil = 0

local function showSubtitle(speaker: string, text: string, duration: number?)
	if localPlayer:GetAttribute("Inunaki_SubtitlesOn") == false then
		return
	end
	if type(text) ~= "string" or text == "" then
		return
	end
	subtitleVersion += 1
	local myVer = subtitleVersion
	local dur = duration or math.clamp(#text * 0.055, 3.0, 9.5)

	subSpeaker.Text = string.upper(speaker ~= "" and speaker or "RADIO SALURAN 4")
	subText.Text = text
	subtitleBox.Visible = true
	TweenService:Create(subtitleBox, TweenInfo.new(0.22), { GroupTransparency = 0 }):Play()

	if string.find(string.upper(speaker), "KENJI") or string.find(string.upper(speaker), "RADIO") then
		radioSpeakingUntil = os.clock() + dur
	end

	task.delay(dur, function()
		if subtitleVersion ~= myVer then
			return
		end
		local fade = TweenService:Create(subtitleBox, TweenInfo.new(0.35), { GroupTransparency = 1 })
		fade:Play()
		fade.Completed:Wait()
		if subtitleVersion == myVer then
			subtitleBox.Visible = false
		end
	end)
end

-- =========================================================================
-- 10. 3D GOLDEN COMPASS PATH & BEACON ([H] FREE 10s DURATION / 12s COOLDOWN)
-- =========================================================================
local COMPASS_DURATION = 10.0
local COMPASS_COOLDOWN = 12.0
local compassCooldownEnd = 0
local compassToken = 0
local activeCompassFolder: Folder? = nil
local compassConnection: RBXScriptConnection? = nil
local currentObjectiveId = "OBJ-01"
local currentObjectiveCount = 0
local currentTargetVector: Vector3? = nil
local currentTargetRoom = "R01"

local function cleanupCompass()
	compassToken += 1
	if compassConnection then
		compassConnection:Disconnect()
		compassConnection = nil
	end
	if activeCompassFolder then
		activeCompassFolder:Destroy()
		activeCompassFolder = nil
	end
end

local function resolveTargetPosition(overridePos: Vector3?, roomCode: string?): Vector3?
	if typeof(overridePos) == "Vector3" then
		return overridePos
	end
	if typeof(currentTargetVector) == "Vector3" then
		return currentTargetVector
	end
	local code = roomCode or currentTargetRoom
	local complex = workspace:FindFirstChild("InunakiComplex")
	if complex then
		local rooms = complex:FindFirstChild("Rooms")
		if rooms then
			local roomObj = rooms:FindFirstChild(code)
			if not roomObj then
				for _, child in ipairs(rooms:GetChildren()) do
					if string.sub(child.Name, 1, #code) == code then
						roomObj = child
						break
					end
				end
			end
			if roomObj then
				if roomObj:IsA("Model") then
					return roomObj:GetPivot().Position + Vector3.new(0, 3, 0)
				elseif roomObj:IsA("BasePart") then
					return roomObj.Position + Vector3.new(0, 3, 0)
				else
					local floorPart = roomObj:FindFirstChildWhichIsA("BasePart", true)
					if floorPart then
						return floorPart.Position + Vector3.new(0, 4, 0)
					end
				end
			end
		end
	end
	return nil
end

local function spawnGoldenCompass(targetPos: Vector3, roomCode: string, serverWaypoints: { Vector3 }?)
	cleanupCompass()
	local myToken = compassToken

	local char = localPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return
	end

	-- Compute waypoints BEFORE creating Workspace instances so yielding ComputeAsync can NEVER cause a stale RenderStepped to wipe a newer compass!
	local points: { Vector3 } = { hrp.Position + Vector3.new(0, 1.4, 0) }
	if type(serverWaypoints) == "table" and #serverWaypoints >= 1 then
		for _, wp in ipairs(serverWaypoints) do
			if typeof(wp) == "Vector3" then
				table.insert(points, wp)
			end
		end
	else
		local okPath, waypoints = pcall(function()
			local path = PathfindingService:CreatePath({
				AgentRadius = 2.0,
				AgentHeight = 5.0,
				AgentCanJump = false,
			})
			path:ComputeAsync(hrp.Position, targetPos)
			if path.Status == Enum.PathStatus.Success or path.Status == Enum.PathStatus.ClosestNoPath then
				return path:GetWaypoints()
			end
			return nil
		end)

		-- CRITICAL: Abort if a newer compass call (e.g. server reply) already superseded this call!
		if myToken ~= compassToken then
			return
		end

		if okPath and waypoints and #waypoints >= 2 then
			for i = 2, #waypoints do
				local wp = waypoints[i].Position + Vector3.new(0, 2.2, 0)
				if (wp - points[#points]).Magnitude >= 4.5 or i == #waypoints then
					table.insert(points, wp)
				end
			end
		else
			local mid = hrp.Position:Lerp(targetPos, 0.5) + Vector3.new(0, 2.6, 0)
			table.insert(points, mid)
			table.insert(points, targetPos + Vector3.new(0, 2.2, 0))
		end
	end

	if myToken ~= compassToken then
		return
	end

	local folder = Instance.new("Folder")
	folder.Name = "InunakiGoldenCompass3D"
	folder.Parent = workspace
	activeCompassFolder = folder

	-- Create anchor nodes + glowing golden Beam segments + golden dust ParticleEmitter
	local prevAttachment: Attachment? = nil
	local firstNodeAttachment: Attachment? = nil

	for idx, pt in ipairs(points) do
		local node = Instance.new("Part")
		node.Name = "CompassNode_" .. tostring(idx)
		node.Anchored = true
		node.CanCollide = false
		node.CanQuery = false
		node.CanTouch = false
		node.Transparency = 1
		node.Size = Vector3.new(0.4, 0.4, 0.4)
		node.Position = pt
		node.Parent = folder

		local att = Instance.new("Attachment")
		att.Parent = node

		if idx == 1 then
			firstNodeAttachment = att
		end

		if prevAttachment then
			local beam = Instance.new("Beam")
			beam.Attachment0 = prevAttachment
			beam.Attachment1 = att
			beam.Width0 = 0.85
			beam.Width1 = 0.85
			beam.FaceCamera = true
			beam.LightEmission = 0.85
			beam.LightInfluence = 0
			beam.Brightness = 1.35
			beam.Segments = 10
			beam.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, PALETTE.Amber),
				ColorSequenceKeypoint.new(0.5, PALETTE.GoldBeam),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 224, 130)),
			})
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.35),
				NumberSequenceKeypoint.new(0.5, 0.18),
				NumberSequenceKeypoint.new(1, 0.30),
			})
			beam.Parent = node
		end

		if idx % 2 == 0 or idx == #points then
			local emitter = Instance.new("ParticleEmitter")
			emitter.Color = ColorSequence.new(PALETTE.GoldBeam, Color3.fromRGB(255, 244, 198))
			emitter.LightEmission = 1
			emitter.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.25),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(1, 0),
			})
			emitter.Lifetime = NumberRange.new(0.6, 1.1)
			emitter.Rate = if idx == #points then 18 else 6
			emitter.Speed = NumberRange.new(0.5, 1.8)
			emitter.SpreadAngle = Vector2.new(30, 30)
			emitter.Parent = node
		end

		prevAttachment = att
	end

	-- Floating 3D Golden Directional Arrow hovering directly in front of player's camera view (impossible to miss!)
	local arrowShaft = Instance.new("Part")
	arrowShaft.Name = "CompassArrowShaft"
	arrowShaft.Anchored = true
	arrowShaft.CanCollide = false
	arrowShaft.CanQuery = false
	arrowShaft.CanTouch = false
	arrowShaft.Material = Enum.Material.Neon
	arrowShaft.Color = PALETTE.GoldBeam
	arrowShaft.Size = Vector3.new(0.42, 0.22, 2.0)
	arrowShaft.Parent = folder

	local arrowHeadL = Instance.new("Part")
	arrowHeadL.Name = "CompassArrowTipL"
	arrowHeadL.Anchored = true
	arrowHeadL.CanCollide = false
	arrowHeadL.CanQuery = false
	arrowHeadL.Material = Enum.Material.Neon
	arrowHeadL.Color = Color3.fromRGB(255, 248, 195)
	arrowHeadL.Size = Vector3.new(0.32, 0.24, 1.25)
	arrowHeadL.Parent = folder

	local arrowHeadR = arrowHeadL:Clone()
	arrowHeadR.Name = "CompassArrowTipR"
	arrowHeadR.Parent = folder

	local arrowLight = Instance.new("PointLight")
	arrowLight.Color = PALETTE.GoldBeam
	arrowLight.Range = 14
	arrowLight.Brightness = 2.0
	arrowLight.Parent = arrowShaft

	-- Destination Golden Beacon Ring + Tall Vertical Sky-Pillar + AlwaysOnTop Billboard Distance Marker
	local beacon = Instance.new("Part")
	beacon.Name = "CompassDestinationBeacon"
	beacon.Anchored = true
	beacon.CanCollide = false
	beacon.CanQuery = false
	beacon.Shape = Enum.PartType.Cylinder
	beacon.Material = Enum.Material.Neon
	beacon.Color = PALETTE.GoldBeam
	beacon.Transparency = 0.15
	beacon.Size = Vector3.new(0.35, 4.2, 4.2)
	beacon.CFrame = CFrame.new(targetPos + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.rad(90))
	beacon.Parent = folder

	local pillar = Instance.new("Part")
	pillar.Name = "CompassSkyPillar"
	pillar.Anchored = true
	pillar.CanCollide = false
	pillar.CanQuery = false
	pillar.Shape = Enum.PartType.Cylinder
	pillar.Material = Enum.Material.Neon
	pillar.Color = PALETTE.GoldBeam
	pillar.Transparency = 0.52
	pillar.Size = Vector3.new(20, 0.9, 0.9)
	pillar.CFrame = CFrame.new(targetPos + Vector3.new(0, 10, 0)) * CFrame.Angles(0, 0, math.rad(90))
	pillar.Parent = folder

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(190, 46)
	bill.StudsOffset = Vector3.new(0, 3.2, 0)
	bill.AlwaysOnTop = true
	bill.MaxDistance = 420
	bill.Parent = beacon

	local billFrame = Instance.new("Frame")
	billFrame.Size = UDim2.fromScale(1, 1)
	billFrame.BackgroundColor3 = PALETTE.SteelBg
	billFrame.BackgroundTransparency = 0.12
	billFrame.Parent = bill
	corner(billFrame, 6)
	stroke(billFrame, PALETTE.GoldBeam, 1.6, 0.05)

	local billText = Instance.new("TextLabel")
	billText.BackgroundTransparency = 1
	billText.Size = UDim2.fromScale(1, 1)
	billText.Font = Enum.Font.RobotoMono
	billText.TextColor3 = PALETTE.AmberBright
	billText.TextSize = 12
	billText.TextWrapped = true
	billText.Parent = billFrame

	local roomPretty = ROOM_LABELS[roomCode] or roomCode
	local initDistMeters = math.floor((targetPos - hrp.Position).Magnitude * 0.28 + 0.5)
	showToast(string.format("KOMPAS EMAS AKTIF → %s: %s (%dm)", roomCode, roomPretty, initDistMeters), 3.6)

	local expireTime = os.clock() + COMPASS_DURATION
	local wpCursor = 2

	compassConnection = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		if myToken ~= compassToken or now >= expireTime or not folder.Parent then
			if myToken == compassToken then
				cleanupCompass()
			end
			return
		end
		local c = localPlayer.Character
		local rootPart = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not rootPart then
			return
		end

		local bob = math.sin(now * 4.5) * 0.22
		while wpCursor < #points and (rootPart.Position - points[wpCursor]).Magnitude < 8.5 do
			wpCursor += 1
		end
		local lookTarget = if wpCursor <= #points then points[wpCursor] else targetPos
		local flatDir = Vector3.new(lookTarget.X - rootPart.Position.X, 0, lookTarget.Z - rootPart.Position.Z)
		if flatDir.Magnitude < 0.1 then
			flatDir = Vector3.new(targetPos.X - rootPart.Position.X, 0, targetPos.Z - rootPart.Position.Z)
		end
		if flatDir.Magnitude < 0.05 then
			flatDir = rootPart.CFrame.LookVector
		end
		local unitDir = flatDir.Unit

		-- Anchor arrow right in front of the player's current camera sightline so it's ALWAYS immediately visible!
		local cam = workspace.CurrentCamera
		local camFwd = if cam then Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z) else unitDir
		if camFwd.Magnitude < 0.05 then
			camFwd = unitDir
		else
			camFwd = camFwd.Unit
		end
		local arrowPos = rootPart.Position + camFwd * 3.6 + Vector3.new(0, 2.7 + bob, 0)
		local arrowCf = CFrame.lookAt(arrowPos, arrowPos + unitDir)

		arrowShaft.CFrame = arrowCf
		arrowHeadL.CFrame = arrowCf * CFrame.new(-0.42, 0, -0.78) * CFrame.Angles(0, math.rad(-38), 0)
		arrowHeadR.CFrame = arrowCf * CFrame.new(0.42, 0, -0.78) * CFrame.Angles(0, math.rad(38), 0)

		if firstNodeAttachment and firstNodeAttachment.Parent and firstNodeAttachment.Parent:IsA("BasePart") then
			(firstNodeAttachment.Parent :: BasePart).Position = rootPart.Position + Vector3.new(0, 1.4, 0)
		end

		beacon.CFrame = CFrame.new(targetPos + Vector3.new(0, 1.8 + bob * 1.4, 0))
			* CFrame.Angles(0, now * 1.8, math.rad(90))
		pillar.CFrame = CFrame.new(targetPos + Vector3.new(0, 10.5 + bob, 0))
			* CFrame.Angles(0, now * 0.8, math.rad(90))

		local distMeters = math.floor((targetPos - rootPart.Position).Magnitude * 0.28 + 0.5)
		billText.Text = string.format("%s • %s\n%dm", roomCode, string.upper(roomPretty), distMeters)
	end)
end

-- Remote bindings (WaitForChild guarantees zero startup race conditions)
local sharedFolder = ReplicatedStorage:WaitForChild("InunakiShared", 12)
local remotesFolder = if sharedFolder then sharedFolder:WaitForChild("Remotes", 12) else nil

local stateSyncRemote = if remotesFolder then remotesFolder:WaitForChild("StateSync", 10) :: RemoteEvent? else nil
local hintRemote = if remotesFolder then remotesFolder:WaitForChild("ObjectiveHintRequest", 10) :: RemoteEvent? else nil
local subtitleRemote = if remotesFolder then remotesFolder:WaitForChild("SubtitleEvent", 10) :: RemoteEvent? else nil
local playerActionRemote = if remotesFolder then remotesFolder:WaitForChild("PlayerAction", 10) :: RemoteEvent? else nil
local getInitialRemote = if remotesFolder then remotesFolder:WaitForChild("GetInitialState", 10) :: RemoteFunction? else nil

local latestPartySnapshot: { { [string]: any } }? = nil

local function triggerCompassHint()
	local now = os.clock()
	if now < compassCooldownEnd then
		return
	end
	if localPlayer:GetAttribute("Inunaki_InCutscene") == true then
		return
	end

	compassCooldownEnd = now + COMPASS_COOLDOWN
	clientBus:Fire("PlaySFX", { key = "sfx_hint_ping" })

	local tokenBeforeRequest = compassToken
	if hintRemote then
		hintRemote:FireServer({ objectiveId = currentObjectiveId })
	end

	-- Fallback ONLY if server hasn't already responded with exact room-graph waypoints within 0.22s
	task.delay(0.22, function()
		if compassToken == tokenBeforeRequest then
			local target = resolveTargetPosition(nil, currentTargetRoom)
			if target then
				spawnGoldenCompass(target, currentTargetRoom)
			end
		end
	end)
end

hintBtn.MouseButton1Click:Connect(triggerCompassHint)

ContextActionService:BindAction("InunakiCompassHint", function(_, state)
	if state == Enum.UserInputState.Begin then
		triggerCompassHint()
	end
	return Enum.ContextActionResult.Sink
end, false, Enum.KeyCode.H, Enum.KeyCode.DPadUp, Enum.KeyCode.ButtonY)

-- =========================================================================
-- 11. STATE SYNC HANDLER (Updates Top-Right HUD, Clock, Hotbar, Party, Key Items)
-- =========================================================================
local lastKeyKind = "key"

local function applyGameState(data: any)
	if type(data) ~= "table" then
		return
	end

	local day = data.day or data.Day or data.currentDay
	local rawCp = data.checkpoint or data.Checkpoint or data.cp or day
	local objId = data.objectiveId or data.objId or data.currentObjective or data.objective
	local objCount = data.objectiveProgress or data.progress or data.count or data.stepCount
	local objMax = data.objectiveMaxProgress or data.objectiveMax or data.maxCount or data.requiredCount
	local objTitleOverride = data.objectiveTitle or data.title
	local objHintOverride = data.objectiveHint or data.hint
	local targetRoom = data.targetRoom or data.room or data.roomCode
	local targetPos = data.targetPosition or data.targetPos or data.position

	if type(objId) == "string" and OBJECTIVES[objId] then
		currentObjectiveId = objId
		localPlayer:SetAttribute("Inunaki_CurrentObj", objId)
	end

	local def = OBJECTIVES[currentObjectiveId] or OBJECTIVES["OBJ-01"]
	local finalDay = if type(day) == "number" then math.clamp(math.floor(day), 1, 7) else def.day
	local finalCp = def.cp
	if type(rawCp) == "number" then
		finalCp = math.clamp(math.floor(rawCp), 1, 7)
	elseif type(rawCp) == "string" then
		local parsed = tonumber(string.match(rawCp, "%d+"))
		if parsed then
			finalCp = math.clamp(parsed, 1, 7)
		end
	end

	if finalDay ~= localPlayer:GetAttribute("Inunaki_CurrentDay") then
		localPlayer:SetAttribute("Inunaki_CurrentDay", finalDay)
		clientBus:Fire("DayChanged", { day = finalDay })
	end

	currentTargetRoom = if type(targetRoom) == "string" and targetRoom ~= "" then targetRoom else def.room
	if typeof(targetPos) == "Vector3" then
		currentTargetVector = targetPos
	elseif type(targetPos) == "table" and targetPos.x and targetPos.y and targetPos.z then
		currentTargetVector = Vector3.new(targetPos.x, targetPos.y, targetPos.z)
	end

	local maxC = if type(objMax) == "number" and objMax > 0 then objMax else def.maxCount
	local curC = if type(objCount) == "number" then math.clamp(objCount, 0, maxC) else currentObjectiveCount
	currentObjectiveCount = curC

	-- Update Top-Right Helper HUD (dynamically resizes panel height for 2, 3, or 4 checklist steps!)
	objDayHeader.Text = string.format("HARI %d • CHECKPOINT %d (CP-%d)", finalDay, finalCp, finalCp)
	local baseTitle = if type(objTitleOverride) == "string" and objTitleOverride ~= "" then objTitleOverride else def.title
	objTitleLabel.Text = string.format("%s (%d/%d)", string.upper(baseTitle), curC, maxC)
	objTipLabel.Text = "TIPS: " .. (if type(objHintOverride) == "string" and objHintOverride ~= "" then objHintOverride else def.hint)

	local steps = if type(data.steps) == "table" and #data.steps > 0 then data.steps else def.steps
	local visibleCount = math.min(#steps, #checkRows)
	for i = 1, #checkRows do
		local row = checkRows[i]
		local stepText = steps[i]
		if stepText then
			row.row.Visible = true
			row.text.Text = stepText
			local isDone = (curC >= maxC) or (i <= curC and maxC > 1)
			row.mark.Text = if isDone then "✓" else ""
			row.box.BackgroundColor3 = if isDone then PALETTE.PhosphorDim else PALETTE.SteelRecessed
			local bStroke = row.box:FindFirstChildOfClass("UIStroke")
			if bStroke then
				bStroke.Color = if isDone then PALETTE.Phosphor else PALETTE.Amber
			end
			row.text.TextColor3 = if isDone then PALETTE.Phosphor else PALETTE.Ash
		else
			row.row.Visible = false
		end
	end
	objPanel.Size = UDim2.new(0, 328, 0, 196 + visibleCount * 24)

	-- Update Top-Left Shift Clock
	local clockStr = data.shiftClock or data.clock or def.clock or "23:00"
	clockLabel.Text = string.format("HARI %d  |  %s WIB", finalDay, tostring(clockStr))

	-- Sync per-player server-authoritative fields (composure, isHidden, isDowned, party list)
	if type(data.players) == "table" then
		latestPartySnapshot = data.players
		for _, pSnap in ipairs(data.players) do
			if pSnap.userId == localPlayer.UserId then
				if type(pSnap.composure) == "number" then
					localPlayer:SetAttribute("Inunaki_Composure", math.clamp(pSnap.composure, 0, 100))
				end
				if pSnap.isHidden ~= nil then
					localPlayer:SetAttribute("Inunaki_IsHiding", pSnap.isHidden == true)
				end
				if pSnap.isDowned ~= nil then
					localPlayer:SetAttribute("Inunaki_IsDowned", pSnap.isDowned == true)
				end
				if type(pSnap.bleedoutRemaining) == "number" then
					localPlayer:SetAttribute("Inunaki_DownedTimer", pSnap.bleedoutRemaining)
				end
				break
			end
		end
	end

	-- Update Composure if server provides top-level field
	local comp = data.composure or data.Composure
	if type(comp) == "number" then
		localPlayer:SetAttribute("Inunaki_Composure", math.clamp(comp, 0, 100))
	end

	-- Update Ofuda count & Key Items hotbar (Slot 3 & Slot 4)
	local ofudaCount = data.ofudaCount or data.ofudas
	local inventory = data.itemsMap or data.inventory or data.items or data.keyItems
	if type(ofudaCount) == "number" then
		localPlayer:SetAttribute("Inunaki_OfudaCount", math.clamp(ofudaCount, 0, 3))
	elseif type(inventory) == "table" then
		local cnt = 0
		for k, v in pairs(inventory) do
			local nameStr = if type(k) == "string" and v then k elseif type(v) == "string" then v else ""
			if string.find(nameStr, "Ofuda") then
				cnt += 1
			end
		end
		localPlayer:SetAttribute("Inunaki_OfudaCount", math.clamp(cnt, 0, 3))
	end

	local finalOfuda = tonumber(localPlayer:GetAttribute("Inunaki_OfudaCount")) or 0
	hotbarSlots[3].badge.Text = string.format("%d/3", finalOfuda)
	hotbarSlots[3].badge.TextColor3 = if finalOfuda > 0 then PALETTE.AmberBright else PALETTE.Ash
	hotbarSlots[3].stroke.Color = if finalOfuda >= 3 then PALETTE.AmberBright else PALETTE.SteelBorder

	-- Determine primary active key item for Slot 4 (human-readable Indonesian label + matching 3D model)
	local activeKeyId: string? = data.activeKeyItem
	if not activeKeyId and type(inventory) == "table" then
		local priority = {
			"Key_CliffGateR20",
			"Lore_Doc1988",
			"Key_BunkerR16",
			"Card_SOSVerify",
			"Key_ArchiveR11",
			"Cassette_1988",
			"FuelCan",
			"SpareFuse",
		}
		for _, itemKey in ipairs(priority) do
			if inventory[itemKey] == true then
				activeKeyId = itemKey
				break
			end
			for _, v in ipairs(inventory) do
				if v == itemKey then
					activeKeyId = itemKey
					break
				end
			end
			if activeKeyId then
				break
			end
		end
	end
	-- Fallback to collected key Lore_Doc1988 if no higher-priority physical key is present
	if not activeKeyId and type(data.lore) == "table" then
		for _, loreEntry in ipairs(data.lore) do
			if loreEntry == "Lore_Doc1988" then
				activeKeyId = "Lore_Doc1988"
				break
			end
		end
	end

	if activeKeyId then
		local pretty = ITEM_DISPLAY_NAMES[activeKeyId] or "ITEM KUNCI"
		hotbarSlots[4].title.Text = pretty
		hotbarSlots[4].badge.Text = "SIAP"
		hotbarSlots[4].badge.TextColor3 = PALETTE.Phosphor
		hotbarSlots[4].stroke.Color = PALETTE.Amber

		local desiredKind = "key"
		if string.find(activeKeyId, "Card") then
			desiredKind = "card"
		elseif string.find(activeKeyId, "Doc") or string.find(activeKeyId, "Map") then
			desiredKind = "doc"
		end
		if desiredKind ~= lastKeyKind then
			lastKeyKind = desiredKind
			createViewportItem(hotbarSlots[4].frame, desiredKind)
		end
	else
		hotbarSlots[4].title.Text = "ITEM KUNCI"
		hotbarSlots[4].badge.Text = "KOSONG"
		hotbarSlots[4].badge.TextColor3 = PALETTE.Muted
		hotbarSlots[4].stroke.Color = PALETTE.SteelBorder
	end

	-- Toast notification on Checkpoint Save or Item Acquired
	if type(data.toast) == "string" and data.toast ~= "" then
		showToast(data.toast, 3.5)
	elseif data.checkpointSaved == true then
		showToast(string.format("CHECKPOINT CP-%d TERSIMPAN OTOMATIS", finalCp), 3.6)
	end

	-- Update hiding state if sent by server
	if data.isHiding ~= nil then
		localPlayer:SetAttribute("Inunaki_IsHiding", data.isHiding == true)
	end
end

if stateSyncRemote then
	stateSyncRemote.OnClientEvent:Connect(applyGameState)
end

if hintRemote then
	hintRemote.OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" then
			return
		end
		if payload.ok == false then
			if type(payload.cooldownRemaining) == "number" then
				compassCooldownEnd = os.clock() + payload.cooldownRemaining
			end
			return
		end
		local pos: Vector3? = nil
		if typeof(payload.targetPosition) == "Vector3" then
			pos = payload.targetPosition
		elseif typeof(payload.targetPos) == "Vector3" then
			pos = payload.targetPos
		elseif typeof(payload.position) == "Vector3" then
			pos = payload.position
		elseif type(payload.targetPosition) == "table" then
			pos = Vector3.new(payload.targetPosition.x or 0, payload.targetPosition.y or 0, payload.targetPosition.z or 0)
		end
		local roomCode = payload.targetRoom or payload.room or currentTargetRoom
		local resolved = resolveTargetPosition(pos, roomCode)
		if resolved then
			currentTargetVector = resolved
			spawnGoldenCompass(resolved, roomCode, payload.waypoints)
		end
		if type(payload.hintText) == "string" and payload.hintText ~= "" then
			objTipLabel.Text = "TIPS: " .. payload.hintText
		end
	end)
end

if subtitleRemote then
	subtitleRemote.OnClientEvent:Connect(function(payload: any)
		if type(payload) == "table" then
			showSubtitle(
				tostring(payload.speaker or payload.Speaker or "RADIO"),
				tostring(payload.text or payload.Text or payload.subtitle or ""),
				tonumber(payload.duration or payload.Duration)
			)
			if type(payload.voiceKey) == "string" and payload.voiceKey ~= "" then
				clientBus:Fire("PlayVoice", { key = payload.voiceKey, suppressSubtitle = true })
			end
			if type(payload.sfxKey) == "string" and payload.sfxKey ~= "" then
				clientBus:Fire("PlaySFX", { key = payload.sfxKey })
			end
		elseif type(payload) == "string" then
			showSubtitle("NARASI", payload, 4.5)
		end
	end)
end

if playerActionRemote then
	playerActionRemote.OnClientEvent:Connect(function(payload: any)
		if type(payload) ~= "table" then
			return
		end
		local act = payload.action
		if act == "Notification" and type(payload.text) == "string" then
			showToast(payload.text, 3.6)
			if type(payload.sfxKey) == "string" and payload.sfxKey ~= "" then
				clientBus:Fire("PlaySFX", { key = payload.sfxKey })
			end
		elseif act == "SoloReviveEvent" and type(payload.message) == "string" then
			showToast(payload.message, 5.5)
		elseif act == "DamageFlash" then
			if type(payload.composure) == "number" then
				localPlayer:SetAttribute("Inunaki_Composure", math.clamp(payload.composure, 0, 100))
			end
			clientBus:Fire("SoftScare", { intensity = 0.65 })
		elseif act == "DownedState" then
			local downed = payload.isDowned == true
			localPlayer:SetAttribute("Inunaki_IsDowned", downed)
			if type(payload.bleedoutRemaining) == "number" then
				localPlayer:SetAttribute("Inunaki_DownedTimer", payload.bleedoutRemaining)
			end
			if downed then
				showToast("KAMU TUMBANG! Menunggu rekan menahan [F] 3 detik...", 4.5)
			else
				showToast("Kamu berhasil dipulihkan!", 3.0)
			end
		elseif act == "EntityProximity" and type(payload.distance) == "number" then
			clientBus:Fire("ServerEntityProximity", {
				entity = payload.entity,
				distance = payload.distance,
				tension = payload.tension,
				chasing = payload.chasing == true,
				bossPhase = payload.bossPhase,
			})
		end
	end)
end

-- ClientBus listener (from CutsceneAudioController, InteractiveUIs, PlayerControls)
clientBus.Event:Connect(function(eventType: string, payload: any)
	if eventType == "ShowSubtitle" and type(payload) == "table" then
		showSubtitle(tostring(payload.speaker or "RADIO"), tostring(payload.text or ""), tonumber(payload.duration))
	elseif eventType == "ShowToast" and type(payload) == "table" then
		showToast(tostring(payload.text or ""), tonumber(payload.duration))
	elseif eventType == "CutsceneState" and type(payload) == "table" then
		local inCut = payload.active == true
		localPlayer:SetAttribute("Inunaki_InCutscene", inCut)
		TweenService:Create(
			hudContainer,
			TweenInfo.new(0.35),
			{ GroupTransparency = if inCut then 1 else 0 }
		):Play()
	elseif eventType == "ReviveUI" and type(payload) == "table" then
		local visible = payload.visible == true
		revivePanel.Visible = visible
		if visible then
			reviveLabel.Text = tostring(payload.label or "TAHAN [R]/[F] PULIHKAN REKAN")
			local pct = math.clamp(tonumber(payload.progress) or 0, 0, 1)
			reviveFill.Size = UDim2.new(pct, 0, 1, 0)
		end
	elseif eventType == "RadioActive" and type(payload) == "table" then
		radioSpeakingUntil = os.clock() + (tonumber(payload.duration) or 4.0)
	elseif eventType == "CompassTrigger" then
		triggerCompassHint()
	end
end)

-- Fetch initial state + saved player profile settings once remotes exist
task.spawn(function()
	if getInitialRemote then
		local ok, res = pcall(function()
			return getInitialRemote:InvokeServer()
		end)
		if ok and type(res) == "table" then
			if type(res.profile) == "table" then
				local p = res.profile
				if type(p.ComfortMode) == "boolean" then
					localPlayer:SetAttribute("Inunaki_ComfortMode", p.ComfortMode)
				end
				if type(p.SubtitleEnabled) == "boolean" then
					localPlayer:SetAttribute("Inunaki_SubtitlesOn", p.SubtitleEnabled)
				end
				if type(p.MasterVolume) == "number" then
					localPlayer:SetAttribute("Inunaki_MasterVol", math.clamp(p.MasterVolume, 0, 1))
				end
				if type(p.BgmVolume) == "number" then
					localPlayer:SetAttribute("Inunaki_BgmVol", math.clamp(p.BgmVolume, 0, 1))
				end
				for _, refreshFn in ipairs(settingsRefreshers) do
					refreshFn()
				end
				clientBus:Fire("SettingsChanged", { key = "Inunaki_MasterVol", value = localPlayer:GetAttribute("Inunaki_MasterVol") })
			end
			applyGameState(if type(res.state) == "table" then res.state else res)
		end
	end
end)

-- =========================================================================
-- 12. CO-OP PARTY STATUS REFRESH + LIVE HUD RENDER LOOP
-- =========================================================================
local function refreshCoopPartyUI()
	local allPlayers = Players:GetPlayers()
	local showParty = #allPlayers > 1 or (localPlayer:GetAttribute("Inunaki_IsDowned") == true) or (localPlayer:GetAttribute("IsDowned") == true)
	partyContainer.Visible = showParty
	if not showParty then
		return
	end

	local snapById: { [number]: { [string]: any } } = {}
	if latestPartySnapshot then
		for _, entry in ipairs(latestPartySnapshot) do
			if type(entry.userId) == "number" then
				snapById[entry.userId] = entry
			end
		end
	end

	for _, child in ipairs(partyContainer:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	for idx, plr in ipairs(allPlayers) do
		local snap = snapById[plr.UserId]
		local card = Instance.new("Frame")
		card.Name = "PartyMember_" .. tostring(plr.UserId)
		card.Size = UDim2.new(1, 0, 0, 34)
		card.BackgroundColor3 = PALETTE.SteelBg
		card.BackgroundTransparency = 0.14
		card.LayoutOrder = idx
		card.ZIndex = 11
		card.Parent = partyContainer
		corner(card, 4)

		local isDowned = (snap and snap.isDowned == true)
			or plr:GetAttribute("Inunaki_IsDowned") == true
			or plr:GetAttribute("IsDowned") == true
		local bleed = (snap and tonumber(snap.bleedoutRemaining))
			or tonumber(plr:GetAttribute("Inunaki_DownedTimer") or plr:GetAttribute("DownedTimer"))
			or 35
		stroke(card, if isDowned then PALETTE.Crimson else PALETTE.SteelBorder, 1.2, 0.15)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.BackgroundTransparency = 1
		nameLbl.Position = UDim2.new(0, 10, 0, 2)
		nameLbl.Size = UDim2.new(0.65, 0, 0, 16)
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.Text = plr.DisplayName
		nameLbl.TextColor3 = if isDowned then PALETTE.Crimson else PALETTE.Ivory
		nameLbl.TextSize = 11
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.ZIndex = 12
		nameLbl.Parent = card

		local statusLbl = Instance.new("TextLabel")
		statusLbl.BackgroundTransparency = 1
		statusLbl.AnchorPoint = Vector2.new(1, 0)
		statusLbl.Position = UDim2.new(1, -10, 0, 2)
		statusLbl.Size = UDim2.new(0.32, 0, 0, 16)
		statusLbl.Font = Enum.Font.RobotoMono
		statusLbl.Text = if isDowned then string.format("JATUH %ds", math.ceil(bleed)) else "SIAGA"
		statusLbl.TextColor3 = if isDowned then PALETTE.Crimson else PALETTE.Phosphor
		statusLbl.TextSize = 10
		statusLbl.TextXAlignment = Enum.TextXAlignment.Right
		statusLbl.ZIndex = 12
		statusLbl.Parent = card

		local hpTrack = Instance.new("Frame")
		hpTrack.Position = UDim2.new(0, 10, 0, 22)
		hpTrack.Size = UDim2.new(1, -20, 0, 6)
		hpTrack.BackgroundColor3 = PALETTE.SteelRecessed
		hpTrack.BorderSizePixel = 0
		hpTrack.ZIndex = 12
		hpTrack.Parent = card
		corner(hpTrack, 2)

		local hpRatio = 1
		if snap and type(snap.health) == "number" and type(snap.maxHealth) == "number" and snap.maxHealth > 0 then
			hpRatio = math.clamp(snap.health / snap.maxHealth, 0, 1)
		else
			local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.MaxHealth > 0 then
				hpRatio = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
			end
		end

		local hpFill = Instance.new("Frame")
		hpFill.Size = UDim2.new(if isDowned then 0.15 else hpRatio, 0, 1, 0)
		hpFill.BackgroundColor3 = if isDowned then PALETTE.Crimson elseif hpRatio < 0.35 then PALETTE.Amber else PALETTE.Phosphor
		hpFill.BorderSizePixel = 0
		hpFill.ZIndex = 13
		hpFill.Parent = hpTrack
		corner(hpFill, 2)
	end
end

local lastPartyTick = 0
RunService.RenderStepped:Connect(function(dt: number)
	local now = os.clock()

	-- 1. Gently animate 3D ViewportFrame item showcase models
	for _, entry in ipairs(viewportModels) do
		if entry.model and entry.model.Parent then
			local sway = math.sin(now * 1.15 + entry.phase) * math.rad(16)
			local bob = math.sin(now * 2.0 + entry.phase) * 0.05
			entry.model:PivotTo(entry.baseCFrame * CFrame.new(0, bob, 0) * CFrame.Angles(0, sway, 0))
		end
	end

	-- 2. Sync Stamina, Battery, Noise/Stealth, Composure, Hiding, Downed, Hotbar Flashlight badge
	local stam = math.clamp(tonumber(localPlayer:GetAttribute("Inunaki_Stamina")) or 100, 0, 100)
	local batt = math.clamp(tonumber(localPlayer:GetAttribute("Inunaki_Battery")) or 100, 0, 100)
	local comp = math.clamp(tonumber(localPlayer:GetAttribute("Inunaki_Composure")) or 100, 0, 100)
	local noiseLevel = math.clamp(tonumber(localPlayer:GetAttribute("Inunaki_NoiseLevel")) or 0, 0, 40)
	local flashOn = localPlayer:GetAttribute("Inunaki_FlashlightOn") == true
	local crouching = localPlayer:GetAttribute("Inunaki_IsCrouching") == true
	local hiding = localPlayer:GetAttribute("Inunaki_IsHiding") == true or localPlayer:GetAttribute("IsHidden") == true
	local localDowned = localPlayer:GetAttribute("Inunaki_IsDowned") == true or localPlayer:GetAttribute("IsDowned") == true
	local bleedRemain = math.max(0, math.ceil(tonumber(localPlayer:GetAttribute("Inunaki_DownedTimer")) or 0))

	staminaFill.Size = UDim2.new(stam / 100, 0, 1, 0)
	staminaValLbl.Text = string.format("%d%%", math.floor(stam + 0.5))

	batteryFill.Size = UDim2.new(batt / 100, 0, 1, 0)
	batteryValLbl.Text = string.format("%d%% %s", math.floor(batt + 0.5), if flashOn then "ON" else "OFF")
	batteryValLbl.TextColor3 = if batt <= 15 then PALETTE.Crimson elseif flashOn then PALETTE.AmberBright else PALETTE.Ash

	local noiseRatio = math.clamp(noiseLevel / 32, 0.05, 1)
	noiseFill.Size = UDim2.new(noiseRatio, 0, 1, 0)
	if hiding then
		noiseValLbl.Text = "SEMBUNYI"
		noiseValLbl.TextColor3 = PALETTE.Phosphor
	elseif noiseLevel >= 30 then
		noiseValLbl.Text = "BISING!"
		noiseValLbl.TextColor3 = PALETTE.Crimson
	elseif noiseLevel >= 18 then
		noiseValLbl.Text = if flashOn and noiseLevel == 18 then "SENTER" else "TERDENGAR"
		noiseValLbl.TextColor3 = PALETTE.AmberBright
	elseif crouching then
		noiseValLbl.Text = "JONGKOK"
		noiseValLbl.TextColor3 = PALETTE.Phosphor
	else
		noiseValLbl.Text = "SENYAP"
		noiseValLbl.TextColor3 = PALETTE.Ash
	end

	compFill.Size = UDim2.new(comp / 100, 0, 1, 0)
	compValLbl.Text = string.format("%d%%", math.floor(comp + 0.5))

	-- Hotbar equipped highlight (NO ON/OFF toggle badge on Slot 1 — normal hand-hold equip!)
	local equippedSlot = math.floor(tonumber(localPlayer:GetAttribute("Inunaki_EquippedSlot")) or 0)
	hotbarSlots[1].badge.Text = if equippedSlot == 1 then "[F]" else ""
	hotbarSlots[1].badge.TextColor3 = if flashOn then PALETTE.AmberBright else PALETTE.Ash

	for i = 1, 4 do
		local isEq = (equippedSlot == i)
		hotbarSlots[i].topBar.Visible = isEq
		hotbarSlots[i].frame.BackgroundColor3 = if isEq then PALETTE.SteelElevated else PALETTE.SteelBg
		hotbarSlots[i].stroke.Thickness = if isEq then 2.4 else 1.6
		if isEq then
			hotbarSlots[i].stroke.Color = PALETTE.AmberBright
		elseif i == 1 then
			hotbarSlots[i].stroke.Color = PALETTE.SteelBorder
		end
	end

	hidingPill.Visible = hiding
	downedBanner.Visible = localDowned
	if localDowned then
		downedBannerLabel.Text = string.format("TUMBANG — MENUNGGU REKAN MENAHAN [F] (%d DTK)", bleedRemain)
	end

	-- 3. Compass [H] Cooldown Bar Animation
	local cdRemain = compassCooldownEnd - now
	if cdRemain > 0 then
		local frac = math.clamp(1 - (cdRemain / COMPASS_COOLDOWN), 0, 1)
		hintCooldownFill.Size = UDim2.new(frac, 0, 1, 0)
		hintTitleLbl.Text = string.format("KOMPAS AKTIF / SIAP %.0f DTK", math.ceil(cdRemain))
		hintBtnStroke.Color = PALETTE.AmberMuted
		hKeyCap.BackgroundColor3 = PALETTE.SteelBorder
	else
		hintCooldownFill.Size = UDim2.new(0, 0, 1, 0)
		hintTitleLbl.Text = "BANTUAN KOMPAS EMAS 3D"
		hintBtnStroke.Color = PALETTE.AmberBright
		hKeyCap.BackgroundColor3 = PALETTE.Amber
	end

	-- 4. Radio Saluran 4 live waveform animation
	local speaking = now < radioSpeakingUntil
	radioStroke.Color = if speaking then PALETTE.Phosphor else PALETTE.SteelBorder
	hotbarSlots[2].badge.Text = if speaking then "LIVE" else "CH-4"
	hotbarSlots[2].badge.TextColor3 = if speaking then PALETTE.Phosphor else PALETTE.Ash
	for i, bar in ipairs(waveBars) do
		local h = if speaking
			then 4 + math.floor(math.abs(math.sin(now * 9.5 + i * 0.9)) * 13)
			else 3 + math.floor(math.abs(math.sin(now * 1.6 + i * 0.7)) * 3)
		bar.Size = UDim2.fromOffset(5, h)
		bar.BackgroundColor3 = if speaking then PALETTE.Phosphor else PALETTE.AmberMuted
	end

	-- 5. Refresh Co-Op Party strip every 0.5s
	if now - lastPartyTick >= 0.5 then
		lastPartyTick = now
		refreshCoopPartyUI()
	end
end)

-- Responsive viewport scaling for smaller / mobile screens
local function updateResponsiveScale()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local scale = 1
	if vp.X < 920 or vp.Y < 540 then
		scale = math.clamp(math.min(vp.X / 960, vp.Y / 580), 0.68, 0.95)
	end
	local uiScale = hudGui:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Parent = hudGui
	end
	uiScale.Scale = scale
end

local viewportSizeConn: RBXScriptConnection? = nil
local function bindCameraViewport()
	if viewportSizeConn then
		viewportSizeConn:Disconnect()
		viewportSizeConn = nil
	end
	local cam = workspace.CurrentCamera
	if cam then
		viewportSizeConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
		updateResponsiveScale()
	end
end

task.defer(bindCameraViewport)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport)
