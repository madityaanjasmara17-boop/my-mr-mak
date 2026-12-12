# Teknis & Animasi

> **Ringkasan.** Pembeli manusia dan hantu berwujud manusia memakai **rig R6** dengan **animasi bawaan milik Roblox** (jalan, idle, lambai, duduk). Hantu non-manusia (Pocong, Kuntilanak, Tuyul, Genderuwo, Mbah Beringin) dibangun dari part data `ghost-parts.json` dan digerakkan **dengan kode**: lompat, melayang, napas, akar berayun. Tab ini berisi daftar ID animasi, potongan kode Luau inti, dan aturan teknis yang dibutuhkan untuk mulai membangun di Roblox Studio. Semua kode adalah rancangan awal dan belum diuji di Studio.

## 1. Arsitektur proyek

Disarankan memakai Rojo agar data dan skrip bisa disimpan di Git. Folder kode nanti: `projects/nasgor-km13/src/`.

```
ReplicatedStorage
├─ Shared
│  ├─ GhostParts        ← ghost-parts.json (Rojo mengubah .json menjadi ModuleScript)
│  ├─ GhostBuilder      ← membangun model dari data
│  ├─ GhostMotion       ← gaya gerak prosedural
│  ├─ NightSchedule     ← jadwal pembeli & anomali per malam
│  └─ CutsceneData      ← daftar shot tiap cutscene
├─ Remotes              ← RemoteEvent: CustomerAtCounter, PlayCutscene, Mark, ...
├─ MirrorForms          ← wujud asli untuk cermin gerobak
└─ CutsceneActors       ← aktor cutscene (Pak Karto, Ibu, Bang Jago, bus, ...)

ServerScriptService
├─ NightManager         ← jam game, setoran, checkpoint
├─ CustomerDirector     ← antrean pembeli, spawn hantu, anomali lingkungan
├─ StallService         ← layani/tutup, Tanda, validasi masak
├─ EndingService        ← keputusan ending, badge
└─ DataService          ← DataStore

StarterPlayerScripts
├─ ClientController     ← input lewat ContextActionService
├─ GhostMotionRunner    ← menjalankan GhostMotion di client
├─ MirrorView           ← ViewportFrame cermin gerobak
├─ CutscenePlayer       ← kamera, letterbox, subtitle
└─ Hud

Workspace
├─ KM13                 ← level (jalan, gerobak, beringin, halte, patok)
├─ CameraPoints         ← Part tak terlihat C1–C8 + titik close-up
├─ Customers            ← pembeli aktif
└─ CutsceneStage        ← aktor cutscene sementara
```

**Pengaturan place:** `Players.MaxPlayers = 4` (satu party lobi per reserved server), `Workspace.StreamingEnabled = false` (peta kecil, dan semua model hantu harus utuh saat ditandai), `StarterPlayer.CameraMode = LockFirstPerson`.

## 2. ID animasi bawaan Roblox

ID di bawah adalah animasi **milik Roblox** yang dipakai skrip `Animate` bawaan, jadi boleh diputar di game mana pun. Animasi milik pengguna lain **tidak bisa** diputar di game kita kecuali pemilik game sama dengan pemilik animasinya.

**Cara memverifikasi:** tekan Play di Studio → Explorer → `Workspace > [karakter] > Animate`. Setiap `StringValue` (idle, walk, wave, ...) berisi objek `Animation` dengan `AnimationId` resmi untuk rig tersebut. Cocokkan dengan tabel ini sebelum produksi.

### R6 (dipakai pembeli dan hantu berwujud manusia)

| Gerak | ID | Dipakai untuk |
|---|---|---|
| idle | `180435571` (alternatif `180435792`) | Pembeli menunggu pesanan |
| walk / run | `180426354` | Semua pembeli R6; Bus 98 dengan kecepatan 0,7 |
| jump | `125750702` | — |
| fall | `180436148` | — |
| climb | `180436334` | — |
| sit | `178130996` | Makan di bangku (Mbak Sari, E7) |
| wave | `128777973` | Pelanggan langganan menyapa |
| point | `128853357` | Bang Jago menunjuk gerobak (E2) |
| laugh | `129423131` | Bang Ucok, Tio |
| cheer | `129423030` | Ucup saat diberi makan gratis |
| dance 1 | `182435998`, `182491037`, `182491065` | Tidak dipakai |

### R15 (jika nanti pindah rig)

| Gerak | ID |
|---|---|
| idle | `507766666`, `507766951` |
| walk | `507777826` |
| run | `507767714` |
| jump | `507765000` |
| fall | `507767968` |
| climb | `507765644` |
| sit | `2506281703` |
| wave | `507770239` |
| point | `507770453` |
| laugh | `507770818` |
| cheer | `507770677` |

Animasi R6 hanya bekerja di rig R6, dan animasi R15 hanya di rig R15.

### Animasi buatan sendiri (opsional)

Buat di **Animation Editor** (tab Avatar → Rig Builder → *Block Rig* R6), lalu *Publish to Roblox* dengan akun atau grup yang sama dengan pemilik game. Daftar animasi kecil yang berguna:

| Animasi | Durasi | Keyframe sederhana |
|---|---|---|
| `Mengaduk` (Dimas, cutscene) | 0,6 dtk loop | lengan kanan maju-mundur 30°, badan condong 5° |
| `Makan` (pembeli, E7) | 1,2 dtk loop | lengan kanan naik ke mulut, turun |
| `JalanMundur` (Nenek) | 1 dtk loop | salinan walk R6 dengan urutan keyframe dibalik |
| `Membungkuk` (Nenek, idle) | statis | torso condong 20°, kepala menunduk 10° |

## 3. Pembeli R6 berjalan dengan animasi bawaan

```lua
local ANIM = {
	walk = "rbxassetid://180426354",
	idle = "rbxassetid://180435571",
	wave = "rbxassetid://128777973",
}

local function play(humanoid: Humanoid, id: string, speed: number?): AnimationTrack
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	local track = animator:LoadAnimation(animation)
	track:Play(0.2, 1, speed or 1)
	return track
end

-- Walks an NPC to the counter. R6's Animate script scales walk by WalkSpeed / 14.5.
local function walkTo(npc: Model, target: Vector3, reverse: boolean?)
	local humanoid = npc:FindFirstChildOfClass("Humanoid") :: Humanoid
	local speed = humanoid.WalkSpeed / 14.5
	local walk = play(humanoid, ANIM.walk, if reverse then -speed else speed)
	humanoid:MoveTo(target)
	humanoid.MoveToFinished:Wait()
	walk:Stop(0.2)
	play(humanoid, ANIM.idle)
end
```

- Jalankan di **server** agar animasi tereplikasi; panggil `npc.HumanoidRootPart:SetNetworkOwner(nil)` setelah spawn supaya gerak tetap halus.
- `reverse = true` dipakai **Nenek Kaki Terbalik**: kecepatan negatif memutar animasi jalan mundur. Uji di Studio; jika hasilnya tidak sesuai, pakai animasi `JalanMundur` buatan sendiri.
- **Bus 98**: tiga penumpang memanggil `walkTo` pada frame yang sama dengan `WalkSpeed` sama, sehingga langkah mereka serempak sempurna.

## 4. Membangun hantu dari data

Data part ada di `projects/nasgor-km13/data/ghost-parts.json` (tabelnya ditampilkan di tab **Model Hantu**). Rig **Parts** menempelkan setiap part ke `Root` yang di-anchor memakai `Motor6D`, sehingga grup (kepala, lengan, akar) bisa digerakkan cukup dengan mengubah `C0`.

```lua
-- GhostBuilder (ModuleScript)
local Players = game:GetService("Players")

local GhostBuilder = {}

local function vec(t)
	return Vector3.new(t[1], t[2], t[3])
end

local function rotation(t)
	if not t then
		return CFrame.identity
	end
	return CFrame.Angles(math.rad(t[1]), math.rad(t[2]), math.rad(t[3]))
end

local function makePart(spec, def): Part
	local part = Instance.new("Part")
	part.Name = spec.name
	part.Size = vec(spec.size)
	part.Color = Color3.fromRGB(spec.color[1], spec.color[2], spec.color[3])
	part.Material = Enum.Material[spec.material or "SmoothPlastic"]
	part.Transparency = spec.transparency or 0
	part.CastShadow = not def.noShadow
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	if spec.shape then
		part.Shape = Enum.PartType[spec.shape]
	end
	return part
end

-- Joins `part` to `part0` and stores the group and its pivot in part0 space,
-- which is everything GhostMotionRunner needs.
local function join(part0: BasePart, part: BasePart, world: CFrame, spec, def)
	local group = spec.group or "body"
	local pivot = def.groups[group]
	local motor = Instance.new("Motor6D")
	motor.Name = spec.name
	motor.Part0 = part0
	motor.Part1 = part
	motor.C0 = part0.CFrame:ToObjectSpace(world)
	motor:SetAttribute("Group", group)
	motor:SetAttribute("Pivot", if pivot then part0.CFrame:PointToObjectSpace(vec(pivot.pivot)) else Vector3.zero)
	motor.Parent = part0
end

function GhostBuilder.build(def): Model
	local model = Instance.new("Model")
	model.Name = def.id
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.Parent = model
	model.PrimaryPart = root

	for _, spec in def.parts do
		local world = CFrame.new(vec(spec.pos)) * rotation(spec.rot)
		local part = makePart(spec, def)
		part.CFrame = world
		part.Parent = model
		join(root, part, world, spec, def)
	end
	model:SetAttribute("Motion", def.motion)
	return model
end

-- R6 ghosts: limbs come from a real R6 rig (so Roblox walk animations work);
-- every other part is an accessory joined to Head, an arm, or Torso.
local LIMBS = { KakiKiri = "Left Leg", KakiKanan = "Right Leg", LenganKiri = "Left Arm", LenganKanan = "Right Arm", Kepala = "Head" }
local COLOR_FIELD = {
	["Left Leg"] = "LeftLegColor", ["Right Leg"] = "RightLegColor",
	["Left Arm"] = "LeftArmColor", ["Right Arm"] = "RightArmColor",
	Head = "HeadColor", Torso = "TorsoColor",
}
local ATTACH = { head = "Head", armL = "Left Arm", armR = "Right Arm" }

local function limbOf(spec): string?
	if LIMBS[spec.name] then
		return LIMBS[spec.name]
	end
	local s, p = spec.size, spec.pos
	if s[1] == 2 and s[2] == 2 and s[3] == 1 and p[1] == 0 then
		return "Torso"
	end
	return nil
end

function GhostBuilder.buildR6(def, description: HumanoidDescription?): Model
	if not description then
		-- Without a player's avatar, the limb colours come from the data.
		description = Instance.new("HumanoidDescription")
		for _, spec in def.parts do
			local limb = limbOf(spec)
			if limb then
				description[COLOR_FIELD[limb]] = Color3.fromRGB(spec.color[1], spec.color[2], spec.color[3])
			end
		end
	end
	local rig = Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R6)
	rig.Name = def.id
	rig:PivotTo(CFrame.new(0, 3, 0)) -- HumanoidRootPart centre, so feet sit on Y = 0 like the data
	local face = rig.Head:FindFirstChild("face")
	if face then
		face:Destroy()
	end

	for _, spec in def.parts do
		if limbOf(spec) then
			continue
		end
		local world = CFrame.new(vec(spec.pos)) * rotation(spec.rot)
		local part = makePart(spec, def)
		part.CFrame = world
		part.Parent = rig
		join(rig[ATTACH[spec.group] or "Torso"], part, world, spec, def)
	end
	rig:SetAttribute("Motion", def.motion)
	return rig
end

return GhostBuilder
```

```lua
-- CustomerDirector (server): spawn hantu sesuai rig-nya.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local GhostParts = require(ReplicatedStorage.Shared.GhostParts)
local GhostBuilder = require(ReplicatedStorage.Shared.GhostBuilder)

local byId = {}
for _, def in GhostParts.models do
	byId[def.id] = def
end

local function spawnGhost(id: string, at: CFrame, player: Player?): Model
	local def = byId[id]
	local ghost
	if def.rig == "R6" then
		-- Kembaran copies the player's own avatar; the data colours are the fallback.
		local description = nil
		if id == "kembaran" and player then
			local ok, result = pcall(Players.GetHumanoidDescriptionFromUserId, Players, player.UserId)
			description = if ok then result else nil
		end
		ghost = GhostBuilder.buildR6(def, description)
	else
		ghost = GhostBuilder.build(def)
	end
	ghost:PivotTo(at)
	CollectionService:AddTag(ghost, "Ghost")
	ghost.Parent = workspace.Customers
	return ghost
end
```

- Hantu **Parts** dipindahkan oleh server dengan men-tween `Root.CFrame` (Root di-anchor; part lain ikut lewat `Motor6D`).
- Model referensi dengan `variantOf` (Pak Karto asli, Mbak Sari asli) diselesaikan dulu seperti di skrip render: hapus part `tell`, terapkan `overrides`, lalu tambahkan `add`.
- Posisi fitur wajah (z ≈ −0,64) disetel untuk kepala R6 standar. Jika mata tampak tenggelam atau melayang, geser sedikit di Studio lalu perbarui JSON-nya.
- Untuk **Kembaran**, `Torso.Neck` dipakai untuk efek kepala patah (lihat §5). `GetHumanoidDescriptionFromUserId` dibungkus `pcall` karena bisa gagal saat layanan avatar sibuk; cadangannya adalah warna avatar klasik dari data. Aksesori katalog avatar pemain ikut tersalin, jadi wajah buatan (mata dan senyum) bisa tertutup topi atau rambut tertentu — uji dengan beberapa avatar.

## 5. Gerak prosedural (GhostMotion)

Setiap gaya mengembalikan dua hal: **offset seluruh badan** (hanya untuk rig Parts) dan **pose per grup** yang diputar di sekitar pivot grup. Berjalan di client, sehingga server tetap memegang posisi hantu.

```lua
-- GhostMotion (ModuleScript)
local function wave(t: number, speed: number, phase: number?): number
	return math.sin(t * speed + (phase or 0))
end

local rad = math.rad
local STYLES = {}

-- Pocong: 1,5 lompatan per detik, miring sedikit saat mendarat.
function STYLES.hop(t)
	local h = math.abs(wave(t, math.pi * 1.5))
	return CFrame.new(0, h, 0) * CFrame.Angles(0, 0, rad(wave(t, math.pi * 3) * 4)), {
		head = CFrame.Angles(rad(-h * 6), 0, 0),
	}
end

-- Kuntilanak: melayang naik-turun, badan bergoyang, kepala miring.
function STYLES.float(t)
	return CFrame.new(0, wave(t, 1.6) * 0.15, 0) * CFrame.Angles(0, rad(wave(t, 0.7) * 5), 0), {
		head = CFrame.Angles(0, 0, rad(10 + wave(t, 0.5) * 5)),
		hair = CFrame.Angles(rad(wave(t, 1.1) * 3), 0, 0),
		armL = CFrame.Angles(rad(wave(t, 1.3) * 6), 0, 0),
		armR = CFrame.Angles(rad(wave(t, 1.3, math.pi) * 6), 0, 0),
	}
end

-- Tuyul: lari kecil, badan memantul cepat.
function STYLES.scurry(t)
	return CFrame.new(0, math.abs(wave(t, 14)) * 0.15, 0), {
		armL = CFrame.Angles(rad(wave(t, 14) * 40), 0, 0),
		armR = CFrame.Angles(rad(-wave(t, 14) * 40), 0, 0),
		head = CFrame.Angles(0, rad(wave(t, 3) * 10), 0),
	}
end

-- Genderuwo: napas berat, lengan berayun lambat, kepala menunduk.
function STYLES.heavy(t)
	local breath = wave(t, 1.2)
	return CFrame.new(0, breath * 0.05, 0), {
		head = CFrame.Angles(rad(8 + breath * 3), 0, 0),
		armL = CFrame.Angles(rad(wave(t, 0.9) * 8), 0, rad(-4)),
		armR = CFrame.Angles(rad(wave(t, 0.9, math.pi) * 8), 0, rad(4)),
	}
end

-- Ojol: helm terayun, tidak sinkron dengan badan yang memakai walk R6.
function STYLES.helmetBob(t)
	return CFrame.identity, {
		helmet = CFrame.new(0, wave(t, 2.1) * 0.06, 0) * CFrame.Angles(0, rad(wave(t, 0.8) * 6), rad(wave(t, 1.7) * 3)),
	}
end

-- Mbak Sari Palsu, Bapak Palsu: sengaja tidak bergerak sama sekali, bahkan tidak bernapas.
function STYLES.stiffIdle()
	return CFrame.identity, {}
end

-- Kembaran (R6): kepala patah 90° selama 0,4 detik setiap 3 detik.
function STYLES.mirrorSnap(t)
	return CFrame.identity, { neckYaw = if (t % 3) < 0.4 then rad(90) else 0 }
end

-- Mbah Beringin: akar gantung berayun dengan fase berbeda, cabang mengayun pelan.
function STYLES.treeSway(t)
	local pose = {
		head = CFrame.Angles(rad(6 + wave(t, 0.6) * 4), rad(wave(t, 0.4) * 8), 0),
		armL = CFrame.Angles(rad(wave(t, 0.8) * 10), 0, rad(-6)),
		armR = CFrame.Angles(rad(wave(t, 0.8, 1.3) * 10), 0, rad(6)),
	}
	for i = 1, 4 do
		pose["root" .. i] = CFrame.Angles(rad(wave(t, 1.2, i * 1.7) * 12), 0, rad(wave(t, 0.9, i) * 8))
	end
	return CFrame.Angles(0, 0, rad(wave(t, 0.5) * 1.5)), pose
end

return STYLES
```

```lua
-- GhostMotionRunner (LocalScript)
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local STYLES = require(ReplicatedStorage.Shared.GhostMotion)

local rigs = {}

local function track(model: Model)
	local motors = {}
	for _, motor in model:GetDescendants() do
		if motor:IsA("Motor6D") and motor:GetAttribute("Group") then
			table.insert(motors, {
				motor = motor,
				base = motor.C0,
				group = motor:GetAttribute("Group"),
				pivot = CFrame.new(motor:GetAttribute("Pivot") or Vector3.zero),
				body = motor.Part0 ~= nil and motor.Part0.Name == "Root",
			})
		end
	end
	local torso = model:FindFirstChild("Torso")
	local neck = torso and torso:FindFirstChild("Neck")
	rigs[model] = {
		motors = motors,
		style = STYLES[model:GetAttribute("Motion")],
		neck = neck,
		neckBase = neck and neck.C0,
		started = os.clock(),
	}
end

CollectionService:GetInstanceAddedSignal("Ghost"):Connect(track)
CollectionService:GetInstanceRemovedSignal("Ghost"):Connect(function(model)
	rigs[model] = nil
end)
for _, model in CollectionService:GetTagged("Ghost") do
	track(model)
end

RunService.RenderStepped:Connect(function()
	local now = os.clock()
	for _, rig in rigs do
		if not rig.style then
			continue
		end
		local body, pose = rig.style(now - rig.started)
		for _, m in rig.motors do
			local c0 = m.base
			local groupPose = pose[m.group]
			if groupPose then
				c0 = m.pivot * groupPose * m.pivot:Inverse() * c0
			end
			if m.body then
				c0 = body * c0
			end
			m.motor.C0 = c0
		end
		-- R6 neck frames are rotated, so a head turn is a rotation around Z.
		if rig.neck and pose.neckYaw then
			rig.neck.C0 = rig.neckBase * CFrame.Angles(0, 0, pose.neckYaw)
		end
	end
end)
```

| Gaya | Hantu | Rig | Sumber gerak |
|---|---|---|---|
| `hop` | Pocong | Parts | kode |
| `float` | Kuntilanak | Parts | kode |
| `scurry` | Tuyul | Parts | kode |
| `heavy` | Genderuwo | Parts | kode |
| `treeSway` | Mbah Beringin | Parts | kode |
| `helmetBob` | Ojol Tanpa Kepala | R6 | walk R6 + kode pada helm |
| `reverseWalk` | Nenek | R6 | walk R6 diputar mundur (§3) |
| `drip` | Penumpang Bus 98 | R6 | walk R6 + `ParticleEmitter` tetes air |
| `stiffIdle` | Mbak Sari Palsu, Bapak Palsu | R6 | sengaja tanpa idle |
| `mirrorSnap` | Kembaran | R6 | walk R6 + kode pada `Neck` |

**Efek pendukung:** kelopak kamboja (`ParticleEmitter` putih-kuning, Rate 3, Lifetime 3, Acceleration (0, −2, 0)), asap kemenyan/kretek (Rate 4, Transparency 0.6 → 1), tetes air (Rate 8, Speed 0, Acceleration (0, −20, 0)), mata `Neon` + `PointLight` kecil Range 4.

## 6. Cermin gerobak

Roblox tidak punya pantulan cermin sungguhan. Cermin dibuat dengan `ViewportFrame` di `SurfaceGui` yang menampilkan **wujud asli** pembeli dari kamera tetap di samping cermin. Karena pembeli selalu berdiri di titik yang sama, kamera tetap sudah cukup meyakinkan.

```lua
-- MirrorView (LocalScript)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local mirror = Workspace.KM13.Gerobak.Cermin
local counterSpot = Workspace.KM13.TitikPembeli.Position

local gui = Instance.new("SurfaceGui")
gui.Face = Enum.NormalId.Back -- sisi yang menghadap pemain; sesuaikan di Studio
gui.LightInfluence = 0
gui.Parent = mirror

local viewport = Instance.new("ViewportFrame")
viewport.Size = UDim2.fromScale(1, 1)
viewport.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
viewport.Ambient = Color3.fromRGB(90, 90, 110)
viewport.LightColor = Color3.fromRGB(255, 214, 150)
viewport.Parent = gui

local world = Instance.new("WorldModel")
world.Parent = viewport
local camera = Instance.new("Camera")
camera.FieldOfView = 40
camera.Parent = viewport
viewport.CurrentCamera = camera

-- Anomalies name a model in MirrorForms (their true form); humans are cloned as they are.
local function show(customer: Model?)
	world:ClearAllChildren()
	if not customer then
		return
	end
	local formName = customer:GetAttribute("MirrorForm")
	local source = if formName then ReplicatedStorage.MirrorForms:FindFirstChild(formName) else customer
	local clone = source and source:Clone()
	if not clone then
		return -- Clone() returns nil when Archivable is false
	end
	clone:PivotTo(customer:GetPivot())
	clone.Parent = world
	camera.CFrame = CFrame.lookAt(mirror.Position + Vector3.new(0, 0.5, 0), counterSpot + Vector3.new(0, 4, 0))
end

ReplicatedStorage.Remotes.CustomerAtCounter.OnClientEvent:Connect(show)
```

| Pembeli | `MirrorForm` |
|---|---|
| Mbak Sari Palsu | `SariPunggung` — berdiri membelakangi, lubang terlihat |
| Kembaran | `KembaranTanpaWajah` — kepala polos tanpa mata dan mulut |
| Bapak Palsu | `BapakKayu` — kepala bermaterial `Wood` dengan mata kuning |
| Pak RT Palsu, Tio Palsu | `Kosong` — cermin tidak menampilkan siapa pun |
| Manusia dan hantu lain | tidak diisi (dikloning apa adanya) |

## 7. Cutscene

### Format data

Setiap cutscene adalah daftar shot dari tab **7 Ending & Cutscene**. `cam` adalah nama Part di `Workspace.CameraPoints` (C1–C8 dan titik close-up yang dipasang event ke aktor). `"Gameplay"` berarti kamera tetap di posisinya, dan `"Black"` berarti layar hitam.

```lua
-- CutsceneData (ModuleScript) — contoh E1; prolog dan E2–E7 mengikuti tabel shot.
return {
	E1 = {
		title = "ENDING 1/7 — PELANGGAN TERAKHIR",
		tagline = "Kamu tidak pulang.",
		badge = "TidakPulang",
		shots = {
			{ dur = 3, cam = "Gameplay", event = "LightsOut" },
			{ dur = 4, cam = "Gameplay", event = "TurnAround", scary = true },
			{ dur = 2, cam = "Black", sfx = "Stinger", scary = true },
			{ dur = 8, cam = "C1", event = "DawnEmptyCart" },
			{ dur = 6, cam = "PhoneCloseUp", event = "PhoneBuzz" },
			{ dur = 10, cam = "C3", event = "NewSeller", caption = "Malam berikutnya." },
			{ dur = 10, cam = "C1", to = "C1Near", event = "PlayerGhostWalks" },
			{ dur = 7, cam = "AvatarFace", line = { "Avatar", "Mas... nasi goreng satu. Jangan pakai garam." } },
			{ dur = 5, cam = "Black", endCard = true },
		},
	},
}
```

### Pemutar

```lua
-- CutscenePlayer (LocalScript)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local CutsceneData = require(ReplicatedStorage.Shared.CutsceneData)
local camera = Workspace.CurrentCamera
local points = Workspace.CameraPoints
local ui = Players.LocalPlayer.PlayerGui:WaitForChild("Cutscene") -- ScreenGui: Bars, Black, Caption, EndCard

local Events = {} -- nama event -> function(shot); diisi oleh skrip set/aktor

local function pointCFrame(name: string): CFrame?
	local point = points:FindFirstChild(name)
	return if point then point.CFrame else nil
end

local function typeCaption(shot)
	local text = shot.caption or (shot.line and `{shot.line[1]}: {shot.line[2]}`) or ""
	ui.Caption.Text = text
	ui.Caption.MaxVisibleGraphemes = 0
	task.spawn(function()
		for i = 1, utf8.len(text) or #text do
			if ui.Caption.Text ~= text then
				return
			end
			ui.Caption.MaxVisibleGraphemes = i
			task.wait(1 / 40)
		end
	end)
end

local function play(id: string, gentle: boolean)
	local scene = CutsceneData[id]
	camera.CameraType = Enum.CameraType.Scriptable
	ui.Enabled = true
	for _, shot in scene.shots do
		if gentle and shot.scary then
			continue -- Mode Lembut melewati shot jumpscare
		end
		ui.Black.Visible = shot.cam == "Black"
		local from = pointCFrame(shot.cam)
		if from then
			camera.CFrame = from
			local to = shot.to and pointCFrame(shot.to)
			if to then
				TweenService:Create(camera, TweenInfo.new(shot.dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { CFrame = to }):Play()
			end
		end
		if shot.event and Events[shot.event] then
			task.spawn(Events[shot.event], shot)
		end
		typeCaption(shot)
		task.wait(shot.dur)
	end
	ui.EndCard.Title.Text = scene.title
	ui.EndCard.Tagline.Text = scene.tagline
	ui.EndCard.Visible = true
end

ReplicatedStorage.Remotes.PlayCutscene.OnClientEvent:Connect(play)
```

- Tombol lewati (tahan Spasi / ketuk 1 detik) memakai `ContextActionService` dan hanya diikat jika server mengirim bahwa ending itu sudah pernah dilihat.
- Setelah tombol *Main Lagi* atau *Ke Lobi* ditekan: `camera.CameraType = Enum.CameraType.Custom`, `ui.Enabled = false`, dan aktor di `CutsceneStage` dihapus.
- Badge diberikan oleh **server** (`BadgeService:AwardBadge`) saat ending diputuskan, bukan oleh client.

## 8. Logika ending dan jalan tanpa ujung

```lua
-- EndingService (ModuleScript, server). Satu tempat untuk semua keputusan ending.
local EndingService = {}

EndingService.NIGHT7 = { LayaniBapak = "E4", TerimaPerjanjian = "E5" }
EndingService.FINAL = { Penebus = "E7", TukarNyawa = "E6", Lari = "E3" }

function EndingService.afterMark(run, servedId: string?): string?
	if servedId == "kembaran" or run.marksTonight >= 3 then
		return "E1"
	end
	return nil
end

function EndingService.endOfNight(run): string?
	if run.night >= 2 and run.night <= 6 and run.money < run.quota then
		run.arrears += 1
		if run.arrears >= 2 then
			return "E2"
		end
	end
	return nil
end

-- Opsi pukul 04:15 Malam 7. "PenebusTerkunci" tampil abu-abu: "Hatimu belum ikhlas."
function EndingService.finalOptions(run): { string }
	local options = { "Lari" }
	if run.noteCount >= 4 then
		table.insert(options, 1, "TukarNyawa")
	end
	if run.noteCount >= 7 then
		table.insert(options, 1, if run.kindness >= 2 then "Penebus" else "PenebusTerkunci")
	end
	return options
end

-- Setoran = 70% nilai pesanan pembeli normal, dibulatkan ke bawah ke Rp 5.000.
function EndingService.quotaFor(normalOrderPrices: { number }): number
	local total = 0
	for _, price in normalOrderPrices do
		total += price
	end
	return math.floor(total * 0.7 / 5000) * 5000
end

return EndingService
```

```lua
-- Jalan tanpa ujung (server, setiap Heartbeat selama run.loopActive).
local LOOP_EDGE = 150
local TENT_MIN, TENT_MAX = Vector3.new(-8, -10, -5), Vector3.new(8, 20, 7)

local function insideTent(p: Vector3): boolean
	return p.X > TENT_MIN.X and p.X < TENT_MAX.X and p.Z > TENT_MIN.Z and p.Z < TENT_MAX.Z
end

local function updateEndlessRoad(run, root: BasePart): string?
	local position = root.Position
	if math.abs(position.X) >= LOOP_EDGE then
		run.direction = math.sign(position.X)
		root.CFrame -= Vector3.new(run.direction * LOOP_EDGE * 2, 0, 0)
		run.loops += 1
		run.setStallVariant(run.loops) -- 1: kosong, 2: siluet Pak Karto, 3: kembaran pemain memasak
	elseif run.loops >= 3 and position.X * run.direction >= 0 then
		return "E3" -- pemain sudah melewati warung pada putaran ketiga
	elseif run.loops > 0 and insideTent(position) then
		run.loops = 0
		run.loopActive = false
		return "Batal" -- pemanggil memberi +1 Tanda dan memulihkan warung
	end
	return nil
end
```

Loop dimulai saat jam game ≥ 02:00 dan pemain melewati Patok KM 13 (x > 20) atau ujung barat yang setara (x < −40). Kabut Atmosphere menyembunyikan teleport di x = ±150.

## 9. Penyimpanan data

```lua
-- DataStore "NasgorKM13_v1", key "u_<UserId>". Simpan dengan UpdateAsync + retry
-- di setiap checkpoint, saat PlayerRemoving, dan di game:BindToClose().
local DEFAULT_SAVE = {
	version = 1,
	reachedNight = 1,
	checkpoints = {}, -- [malam] = { money, arrears, notes = { [1] = true, ... }, kindness }
	endings = {}, -- ["E1"] = true, ... (juga menentukan apakah cutscene boleh di-skip)
	settings = { gentle = false, subtitles = true, sensitivity = 0.5 },
	stats = { served = 0, perfectNights = 0 },
}
```

Catatan disimpan sebagai himpunan `notes[n] = true`, sehingga mengulang malam tidak menggandakan hitungan. `noteCount` dihitung saat malam dimulai.

## 10. Jadwal malam (contoh Malam 1)

```lua
-- NightSchedule (ModuleScript). Jam game: 25 = 01:00. intro = kemunculan pertama dengan semua tanda.
return {
	[1] = {
		start = 22,
		finish = 25,
		customers = {
			{ at = 22.2, kind = "PakRT" },
			{ at = 22.6, kind = "BangUcok" },
			{ at = 23.1, kind = "Acak" },
			{ at = 23.5, kind = "pocong", intro = true },
			{ at = 24.0, kind = "Acak" },
			{ at = 24.5, kind = "Acak" },
		},
		environment = { { at = 23.8, id = "L01" } },
		note = 1,
	},
}
```

## 11. Performa dan checklist teknis

- Hantu paling kompleks (Mbah Beringin) punya 37 part; pembeli R6 ±20 part. Maksimal 3 pembeli aktif, jadi beban render kecil.
- `CastShadow` dimatikan untuk part wajah dan aksesori kecil; hanya badan utama yang membuat bayangan, kecuali hantu `noShadow`.
- Partikel ≤ 30 per emitter, dan emitter dimatikan saat warung ditutup.
- Uji di HP kelas menengah dengan *Device Emulator* dan perangkat asli; target ≥ 30 FPS.
- Semua `RemoteEvent` dari client divalidasi di server: client hanya mengirim niat (*Layani*, *Tutup*, *Tanya*), server yang menentukan hasil, uang, dan Tanda.
- Audio hanya dari Creator Store berlisensi atau unggahan sendiri; cek tiap ID di Studio sebelum dirilis.

## 12. Lobi & party

Lobi adalah start place experience ("horor mr,mark", PlaceId 94201898220606). Kodenya ada di `projects/nasgor-km13/lobby/` dan di-sync dengan `sync-studio.mjs --lobby`. Isinya pelataran pinggir jalan di malam hari: gerobak Pak Karto, papan besar NASI GORENG KM 13, beringin di sudut, dan **empat tenda party**.

| Aturan | Isi |
|---|---|
| Membuat party | Masuk ke tenda kosong, pilih jumlah pemain dan akses, lalu tekan BUAT PARTY: kamu menjadi host. Orang lain yang sedang berdiri di tenda itu otomatis dipindah keluar, dan boleh masuk lagi untuk ikut |
| Ikut party | Masuk ke tenda yang sudah ada party-nya, jika masih ada tempat |
| Keluar | Keluar dari tenda, atau tombol KELUAR |
| Dinding | Terpal tenda turun dan menjadi padat bagi pemain yang tidak boleh masuk (penuh, khusus teman host, dikeluarkan, sedang berangkat), dengan alasannya tertulis di terpal depan |
| Jumlah pemain | 1–4, diatur host, tidak bisa di bawah jumlah anggota sekarang |
| Akses | Publik, atau Teman saja (hanya teman host) |
| Host | Bisa mengeluarkan anggota dan BUBARKAN. Jika host keluar, anggota berikutnya menjadi host |
| Berangkat | Otomatis: 30 detik setelah party dibuat, atau 5 detik setelah party penuh. Seluruh party di-teleport bersama ke satu reserved server di place 125743505115813 dan bermain di satu warung, mulai dari malam terakhir anggota yang paling sedikit malamnya |

Warna garis lantai tenda: putih = kosong, kuning = terbuka, biru = teman saja, merah = penuh, hijau = berangkat.

### Main bareng di game

| Aturan | Isi |
|---|---|
| Tanpa host | Di dalam game tidak ada host: semua pemain setara. Tidak ada menu awal dan tidak ada pilih malam |
| Malam & save | Malam dan checkpoint diambil dari save anggota yang paling sedikit malamnya, supaya tidak ada yang melompati cerita. Semua yang dicapai bersama (checkpoint, ending, badge, pembeli dilayani, rekor Lembur) tersimpan untuk setiap anggota |
| Mulai | Malam mulai setelah seluruh party tiba dan selesai memuat (paling lama 25 detik, lalu jalan dengan yang sudah ada) |
| Menunggu | MULAI, LANJUT KE MALAM, MAIN LAGI dan prolog menunggu semua pemain yang masih ada, dengan banner "Menunggu pemain lain (1/2)". Yang keluar atau menekan KE LOBI tidak ditunggu. LANJUT tetap jalan setelah 60 detik dan MAIN LAGI setelah 120 detik, supaya pemain yang AFK tidak menahan yang lain |
| Cutscene | Diputar serempak. Karakter semua pemain disembunyikan, dan tiap pemain melihat Dimas dengan avatarnya sendiri, jadi Dimas tidak pernah dobel. Skip dan mode lembut mengikuti save masing-masing |
| Melayani | Siapa pun bisa melayani, menutup/membuka terpal, ganti gas dan menjaga api. Mini-game masak hanya untuk yang menekan LAYANI; yang lain mendapat "Temanmu sedang memasak" |
| Anomali | Kembaran dan bayangan di jalan meniru pemain yang berdiri di gerobak. Pocong merayap diam selama ada pemain yang melihatnya. Jalan tanpa ujung hanya untuk pemain pertama yang melewati garis; layarnya menyembunyikan pemain lain |
| Dialog Mbah Beringin | Pemain pertama yang memilih menentukan untuk semua |
| Catatan Bapak | Buku terbuka untuk yang memungut; yang lain mendapat keterangan |
| Jeda | Dalam party malam tetap berjalan, dan galeri ending tidak ada |
| Keluar | Pemain lain jalan terus; warung tutup saat pemain terakhir keluar. Pemain bisa saling tembus |
