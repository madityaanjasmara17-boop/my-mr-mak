# Model Hantu — Spesifikasi Blok Roblox

> Tab ini dibuat otomatis oleh `projects/nasgor-km13/tools/render-model-sheets.mjs` dari `projects/nasgor-km13/data/ghost-parts.json`. Ubah data JSON-nya, lalu jalankan skrip lagi; gambar dan tabel akan ikut berubah.

## Cara membaca

- **Satuan stud.** Titik asal (0, 0, 0) ada di tanah, tepat di tengah kaki. Model menghadap **-Z** (sama dengan `LookVector` Roblox), jadi `X` negatif adalah sisi **kiri** karakter.
- **Ukuran** = `Part.Size`, **Posisi** = pusat part relatif ke titik asal, **Rotasi** = `CFrame.Angles` dalam derajat.
- **Rig Parts**: semua part ditempel ke satu `Root` lewat `Motor6D` supaya bisa digerakkan dengan kode (lihat tab Teknis & Animasi). **Rig R6**: pakai rig R6 standar agar animasi jalan bawaan Roblox bisa dipakai; kolom *Tempel ke* menunjukkan part R6 tempat aksesori dilas.
- Baris bertanda **⚠** adalah *tell*: petunjuk visual yang harus dikenali pemain sebelum memutuskan Layani atau Tutup Warung.
- Semua material bawaan Roblox (`SmoothPlastic`, `Fabric`, `Wood`, `Grass`, `Metal`, `Glass`, `Neon`). Tidak ada mesh atau decal yang wajib diunggah.

![Lineup semua hantu pada skala yang sama](assets/lineup-hantu.svg)

## Ringkasan

| # | Hantu | Julukan | Rig | Gerak | Tinggi | Part | Malam |
|---|---|---|---|---|---|---|---|
| 1 | Pocong | Mas Bungkus | Parts | lompat (kode) | 6.9 | 16 | 1 |
| 2 | Kuntilanak | Mbak Kunti | Parts | melayang (kode) | 7.34 | 19 | 2 |
| 3 | Tuyul | Si Botak | Parts | lari kecil (kode) | 3.38 | 18 | 3 |
| 4 | Genderuwo | Bang Gede | Parts | napas berat (kode) | 8.52 | 22 | 3 |
| 5 | Ojol Tanpa Kepala | Driver Pesanan Makam | R6 | helm melayang (kode) + walk R6 | 5.92 | 18 | 4 |
| 6 | Nenek Kaki Terbalik | Mbah Sumi | R6 | walk R6 diputar mundur | 5.41 | 28 | 4 |
| 7 | Penumpang Bus 98 | Rombongan Sinar Kemuning | R6 | walk R6 + tetes air | 5.31 | 25 | 5 |
| 8 | Mbak Sari Palsu | Sundel Berseragam | R6 | idle kaku (kode) | 5.62 | 22 | 5 |
| 9 | Kembaran | Si Kembar | R6 | kepala patah-patah (kode) | 5.25 | 13 | 6 |
| 10 | Bapak Palsu | Pak Karto yang Bukan Pak Karto | R6 | idle kaku (kode) | 5.67 | 24 | 7 |
| 11 | Mbah Beringin | Penunggu KM 13 | Parts | goyang akar (kode) | 9.7 | 37 | 7 |

## 1. Pocong

**"Mas Bungkus"** · Rig: Parts · Gerak: lompat (kode) · Tinggi ≈ 6.9 stud · Muncul: Malam 1

![Model sheet Pocong](assets/model-pocong.svg)

**Tell pada model:** `SimpulBawah`, `NodaTanah`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| Kafan | 2.2, 4, 1.4 | 0, 2.4, 0 | - | 238, 234, 222 | Fabric | Root |
| ⚠ SimpulBawah | 1.1, 0.4, 1 | 0, 0.2, 0 | - | 214, 208, 192 | Fabric | Root |
| Tali1 | 2.26, 0.18, 1.46 | 0, 1.3, 0 | - | 196, 188, 170 | Fabric | Root |
| Tali2 | 2.26, 0.18, 1.46 | 0, 2.5, 0 | - | 196, 188, 170 | Fabric | Root |
| Tali3 | 2.26, 0.18, 1.46 | 0, 3.7, 0 | - | 196, 188, 170 | Fabric | Root |
| ⚠ NodaTanah | 0.55, 0.45, 0.05 | -0.5, 0.95, -0.72 | - | 150, 128, 102 | Fabric | Root |
| KafanKepala | 1.8, 1.7, 1.5 | 0, 5.25, 0 | - | 238, 234, 222 | Fabric | grup head |
| Wajah | 1.2, 1, 0.1 | 0, 5.2, -0.78 | - | 150, 160, 138 | SmoothPlastic | grup head |
| RonggaMataKiri | 0.34, 0.28, 0.06 | -0.3, 5.38, -0.85 | - | 22, 18, 18 | SmoothPlastic | grup head |
| RonggaMataKanan | 0.34, 0.28, 0.06 | 0.3, 5.38, -0.85 | - | 22, 18, 18 | SmoothPlastic | grup head |
| PupilKiri | 0.09, 0.09, 0.03 | -0.3, 5.38, -0.89 | - | 235, 235, 220 | Neon | grup head |
| PupilKanan | 0.09, 0.09, 0.03 | 0.3, 5.38, -0.89 | - | 235, 235, 220 | Neon | grup head |
| Mulut | 0.46, 0.08, 0.05 | 0, 4.92, -0.85 | - | 70, 58, 52 | SmoothPlastic | grup head |
| SimpulAtas | 0.6, 0.45, 0.6 | 0, 6.32, 0 | - | 214, 208, 192 | Fabric | grup head |
| UjungTaliKiri | 0.22, 0.55, 0.22 | -0.36, 6.62, 0 | 0, 0, 25 | 214, 208, 192 | Fabric | grup head |
| UjungTaliKanan | 0.22, 0.55, 0.22 | 0.36, 6.62, 0 | 0, 0, -25 | 214, 208, 192 | Fabric | grup head |

Pivot grup animasi: `head` (0, 4.4, 0).

## 2. Kuntilanak

**"Mbak Kunti"** · Rig: Parts · Gerak: melayang (kode) · Tinggi ≈ 7.34 stud · Muncul: Malam 2

![Model sheet Kuntilanak](assets/model-kuntilanak.svg)

**Tell pada model:** `UjungGaun2`, `MataMerah`, `KelopakKamboja`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| Gaun | 2.2, 4.4, 1.3 | 0, 3, 0 | - | 236, 236, 229 | Fabric | Root |
| UjungGaun1 | 0.62, 0.5, 1.2 | -0.78, 0.6, 0 | - | 224, 223, 214 | Fabric | Root |
| ⚠ UjungGaun2 | 0.62, 0.7, 1.2 | 0, 0.5, 0 | - | 224, 223, 214 | Fabric | Root |
| UjungGaun3 | 0.62, 0.45, 1.2 | 0.78, 0.62, 0 | - | 224, 223, 214 | Fabric | Root |
| LenganKiri | 0.55, 3.4, 0.55 | -1.38, 3.55, 0 | - | 204, 210, 198 | SmoothPlastic | grup armL |
| LenganKanan | 0.55, 3.4, 0.55 | 1.38, 3.55, 0 | - | 204, 210, 198 | SmoothPlastic | grup armR |
| KukuKiri | 0.5, 0.35, 0.5 | -1.38, 1.68, 0 | - | 55, 50, 48 | SmoothPlastic | grup armL |
| KukuKanan | 0.5, 0.35, 0.5 | 1.38, 1.68, 0 | - | 55, 50, 48 | SmoothPlastic | grup armR |
| Leher | 0.6, 0.3, 0.6 | 0, 5.35, 0 | - | 204, 210, 198 | SmoothPlastic | grup head |
| Kepala | 1.3, 1.3, 1.3 | 0, 6.15, 0 | - | 204, 210, 198 | SmoothPlastic | grup head |
| RambutBelakang | 1.9, 5.4, 0.5 | 0, 4.25, 0.72 | - | 18, 16, 22 | Fabric | grup hair |
| RambutAtas | 1.6, 0.45, 1.55 | 0, 6.95, 0.05 | - | 18, 16, 22 | Fabric | grup head |
| RambutSampingKiri | 0.25, 2.4, 1.3 | -0.78, 5.6, 0 | - | 18, 16, 22 | Fabric | grup head |
| RambutSampingKanan | 0.25, 2.4, 1.3 | 0.78, 5.6, 0 | - | 18, 16, 22 | Fabric | grup head |
| RambutDepanKiri | 0.66, 2.7, 0.2 | -0.48, 5.55, -0.75 | - | 18, 16, 22 | Fabric | grup head |
| RambutDepanKanan | 0.66, 2.5, 0.2 | 0.48, 5.65, -0.75 | - | 18, 16, 22 | Fabric | grup head |
| ⚠ MataMerah | 0.18, 0.13, 0.04 | 0, 6.25, -0.67 | - | 255, 40, 40 | Neon | grup head |
| ⚠ KelopakKamboja | 0.4, 0.12, 0.4 | -0.55, 7.2, -0.3 | - | 246, 240, 225 | SmoothPlastic | grup head |
| PutikKamboja | 0.16, 0.14, 0.16 | -0.55, 7.27, -0.3 | - | 240, 200, 80 | SmoothPlastic | grup head |

Pivot grup animasi: `head` (0, 5.2, 0), `hair` (0, 6.6, 0.72), `armL` (-1.38, 5.2, 0), `armR` (1.38, 5.2, 0).

## 3. Tuyul

**"Si Botak"** · Rig: Parts · Gerak: lari kecil (kode) · Tinggi ≈ 3.38 stud · Muncul: Malam 3 · `CastShadow = false` di semua part

![Model sheet Tuyul](assets/model-tuyul.svg)

**Tell pada model:** `Koin`, `Kepala`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| KakiKiri | 0.45, 0.75, 0.5 | -0.27, 0.38, 0 | - | 138, 158, 128 | SmoothPlastic | Root |
| KakiKanan | 0.45, 0.75, 0.5 | 0.27, 0.38, 0 | - | 138, 158, 128 | SmoothPlastic | Root |
| Cawat | 1.1, 0.45, 0.66 | 0, 0.95, 0 | - | 232, 230, 220 | Fabric | Root |
| Badan | 1, 0.85, 0.6 | 0, 1.6, 0 | - | 138, 158, 128 | SmoothPlastic | Root |
| Perut | 0.7, 0.5, 0.1 | 0, 1.45, -0.33 | - | 150, 170, 140 | SmoothPlastic | Root |
| LenganKiri | 0.36, 0.85, 0.36 | -0.68, 1.55, 0 | - | 138, 158, 128 | SmoothPlastic | grup armL |
| LenganKanan | 0.36, 0.85, 0.36 | 0.68, 1.55, 0 | - | 138, 158, 128 | SmoothPlastic | grup armR |
| ⚠ Koin | 0.08, 0.38, 0.38 | 0.68, 0.98, -0.22 | 0, 90, 0 | 235, 192, 60 | Metal (Cylinder) | grup armR |
| ⚠ Kepala | 1.5, 1.35, 1.3 | 0, 2.7, 0 | - | 150, 170, 140 | SmoothPlastic | grup head |
| TelingaKiri | 0.3, 0.6, 0.16 | -0.88, 2.8, 0 | - | 138, 158, 128 | SmoothPlastic | grup head |
| TelingaKanan | 0.3, 0.6, 0.16 | 0.88, 2.8, 0 | - | 138, 158, 128 | SmoothPlastic | grup head |
| MataKiri | 0.38, 0.38, 0.05 | -0.36, 2.82, -0.67 | - | 12, 12, 12 | SmoothPlastic | grup head |
| MataKanan | 0.38, 0.38, 0.05 | 0.36, 2.82, -0.67 | - | 12, 12, 12 | SmoothPlastic | grup head |
| PupilKiri | 0.11, 0.11, 0.03 | -0.36, 2.82, -0.7 | - | 255, 214, 70 | Neon | grup head |
| PupilKanan | 0.11, 0.11, 0.03 | 0.36, 2.82, -0.7 | - | 255, 214, 70 | Neon | grup head |
| Seringai | 0.7, 0.12, 0.05 | 0, 2.3, -0.67 | - | 70, 30, 30 | SmoothPlastic | grup head |
| GigiKiri | 0.12, 0.1, 0.04 | -0.18, 2.32, -0.7 | - | 235, 232, 220 | SmoothPlastic | grup head |
| GigiKanan | 0.12, 0.1, 0.04 | 0.18, 2.32, -0.7 | - | 235, 232, 220 | SmoothPlastic | grup head |

Pivot grup animasi: `head` (0, 2, 0), `armL` (-0.68, 1.95, 0), `armR` (0.68, 1.95, 0).

## 4. Genderuwo

**"Bang Gede"** · Rig: Parts · Gerak: napas berat (kode) · Tinggi ≈ 8.52 stud · Muncul: Malam 3

![Model sheet Genderuwo](assets/model-genderuwo.svg)

**Tell pada model:** `Badan`, `MataKiri`, `MataKanan`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| KakiKiri | 1.4, 2.6, 1.4 | -0.85, 1.7, 0 | - | 46, 37, 32 | Fabric | Root |
| KakiKanan | 1.4, 2.6, 1.4 | 0.85, 1.7, 0 | - | 46, 37, 32 | Fabric | Root |
| TelapakKiri | 1.6, 0.4, 1.9 | -0.85, 0.2, -0.2 | - | 34, 27, 24 | SmoothPlastic | Root |
| TelapakKanan | 1.6, 0.4, 1.9 | 0.85, 0.2, -0.2 | - | 34, 27, 24 | SmoothPlastic | Root |
| ⚠ Badan | 3.6, 3, 1.8 | 0, 4.4, 0 | - | 52, 42, 36 | Fabric | Root |
| Perut | 2, 1.8, 0.1 | 0, 4.2, -0.93 | - | 72, 60, 52 | Fabric | Root |
| BuluBahuKiri | 1.3, 0.6, 2 | -1.45, 6, 0 | - | 36, 29, 25 | Fabric | Root |
| BuluBahuKanan | 1.3, 0.6, 2 | 1.45, 6, 0 | - | 36, 29, 25 | Fabric | Root |
| LenganKiri | 1.2, 3.6, 1.2 | -2.4, 3.9, 0 | - | 46, 37, 32 | Fabric | grup armL |
| LenganKanan | 1.2, 3.6, 1.2 | 2.4, 3.9, 0 | - | 46, 37, 32 | Fabric | grup armR |
| TanganKiri | 1.35, 0.85, 1.35 | -2.4, 1.75, 0 | - | 34, 27, 24 | SmoothPlastic | grup armL |
| TanganKanan | 1.35, 0.85, 1.35 | 2.4, 1.75, 0 | - | 34, 27, 24 | SmoothPlastic | grup armR |
| Kepala | 2.2, 2, 1.8 | 0, 6.9, 0 | - | 46, 37, 32 | Fabric | grup head |
| Alis | 2, 0.35, 0.3 | 0, 7.35, -0.95 | - | 28, 22, 19 | SmoothPlastic | grup head |
| ⚠ MataKiri | 0.42, 0.24, 0.05 | -0.5, 7.05, -0.93 | - | 255, 45, 30 | Neon | grup head |
| ⚠ MataKanan | 0.42, 0.24, 0.05 | 0.5, 7.05, -0.93 | - | 255, 45, 30 | Neon | grup head |
| Mulut | 1.1, 0.22, 0.05 | 0, 6.45, -0.92 | - | 18, 10, 8 | SmoothPlastic | grup head |
| TaringKiri | 0.16, 0.28, 0.05 | -0.32, 6.3, -0.95 | - | 232, 226, 210 | SmoothPlastic | grup head |
| TaringKanan | 0.16, 0.28, 0.05 | 0.32, 6.3, -0.95 | - | 232, 226, 210 | SmoothPlastic | grup head |
| BuluKepala1 | 0.6, 0.5, 0.6 | -0.6, 8.1, 0 | - | 28, 22, 19 | Fabric | grup head |
| BuluKepala2 | 0.6, 0.65, 0.6 | 0, 8.2, 0.1 | - | 28, 22, 19 | Fabric | grup head |
| BuluKepala3 | 0.6, 0.5, 0.6 | 0.6, 8.1, 0 | - | 28, 22, 19 | Fabric | grup head |

Pivot grup animasi: `head` (0, 5.9, 0), `armL` (-2.4, 5.6, 0), `armR` (2.4, 5.6, 0).

## 5. Ojol Tanpa Kepala

**"Driver Pesanan Makam"** · Rig: R6 · Gerak: helm melayang (kode) + walk R6 · Tinggi ≈ 5.92 stud · Muncul: Malam 4

![Model sheet Ojol Tanpa Kepala](assets/model-ojol.svg)

**Tell pada model:** `LubangLeher`, `Helm`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| KakiKiri | 1, 2, 1 | -0.5, 1, 0 | - | 42, 56, 86 | Fabric | **Left Leg** (bagian rig) |
| KakiKanan | 1, 2, 1 | 0.5, 1, 0 | - | 42, 56, 86 | Fabric | **Right Leg** (bagian rig) |
| SepatuKiri | 1.04, 0.35, 1.15 | -0.5, 0.17, -0.05 | - | 25, 25, 28 | SmoothPlastic | Torso |
| SepatuKanan | 1.04, 0.35, 1.15 | 0.5, 0.17, -0.05 | - | 25, 25, 28 | SmoothPlastic | Torso |
| Jaket | 2, 2, 1 | 0, 3, 0 | - | 28, 150, 138 | Fabric | **Torso** (bagian rig) |
| StripReflektif | 2.04, 0.16, 1.04 | 0, 2.55, 0 | - | 225, 225, 215 | SmoothPlastic | Torso |
| LogoJaket | 0.6, 0.35, 0.05 | -0.5, 3.5, -0.53 | - | 245, 245, 240 | SmoothPlastic | Torso |
| Kerah | 1.3, 0.32, 0.95 | 0, 4.16, 0 | - | 20, 120, 110 | Fabric | Torso |
| ⚠ LubangLeher | 0.75, 0.05, 0.55 | 0, 4.33, 0 | - | 8, 6, 6 | SmoothPlastic | Torso |
| LenganKiri | 1, 2, 1 | -1.5, 3, 0 | - | 28, 150, 138 | Fabric | **Left Arm** (bagian rig) |
| LenganKanan | 1, 2, 1 | 1.5, 3, 0 | - | 28, 150, 138 | Fabric | **Right Arm** (bagian rig) |
| SarungTanganKiri | 1.02, 0.45, 1.02 | -1.5, 2.2, 0 | - | 25, 25, 28 | SmoothPlastic | Left Arm |
| SarungTanganKanan | 1.02, 0.45, 1.02 | 1.5, 2.2, 0 | - | 25, 25, 28 | SmoothPlastic | Right Arm |
| ⚠ Helm | 1.6, 1.45, 1.6 | 0, 5.2, 0 | - | 28, 150, 138 | SmoothPlastic | Torso |
| Visor | 1.32, 0.62, 0.08 | 0, 5.15, -0.82 | - | 12, 12, 18 | Glass (transp. 0.15) | Torso |
| KilauVisor | 0.3, 0.08, 0.03 | -0.35, 5.35, -0.87 | - | 200, 220, 230 | SmoothPlastic | Torso |
| KotakAntar | 1.7, 1.6, 1.3 | 0, 3.3, 1.25 | - | 28, 150, 138 | SmoothPlastic | Torso |
| TutupKotak | 1.75, 0.2, 1.35 | 0, 4.15, 1.25 | - | 20, 120, 110 | SmoothPlastic | Torso |

Pivot grup animasi: `helmet` (0, 4.45, 0), `armL` (-1.5, 4, 0), `armR` (1.5, 4, 0).

## 6. Nenek Kaki Terbalik

**"Mbah Sumi"** · Rig: R6 · Gerak: walk R6 diputar mundur · Tinggi ≈ 5.41 stud · Muncul: Malam 4

![Model sheet Nenek Kaki Terbalik](assets/model-nenek.svg)

**Tell pada model:** `SandalKiri`, `SandalKanan`, `JariKakiKiri`, `JariKakiKanan`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| Jarik | 2.05, 1.95, 1.1 | 0, 1.08, 0 | - | 122, 82, 46 | Fabric | Torso |
| MotifJarik1 | 2.07, 0.14, 1.12 | 0, 0.5, 0 | - | 86, 56, 30 | Fabric | Torso |
| MotifJarik2 | 2.07, 0.14, 1.12 | 0, 1.1, 0 | - | 86, 56, 30 | Fabric | Torso |
| MotifJarik3 | 2.07, 0.14, 1.12 | 0, 1.7, 0 | - | 86, 56, 30 | Fabric | Torso |
| ⚠ SandalKiri | 0.62, 0.14, 1.1 | -0.45, 0.07, 0.25 | - | 92, 64, 40 | SmoothPlastic | Torso |
| ⚠ SandalKanan | 0.62, 0.14, 1.1 | 0.45, 0.07, 0.25 | - | 92, 64, 40 | SmoothPlastic | Torso |
| ⚠ JariKakiKiri | 0.5, 0.16, 0.2 | -0.45, 0.16, 0.72 | - | 168, 128, 98 | SmoothPlastic | Torso |
| ⚠ JariKakiKanan | 0.5, 0.16, 0.2 | 0.45, 0.16, 0.72 | - | 168, 128, 98 | SmoothPlastic | Torso |
| TumitKiri | 0.45, 0.2, 0.25 | -0.45, 0.18, -0.18 | - | 168, 128, 98 | SmoothPlastic | Torso |
| TumitKanan | 0.45, 0.2, 0.25 | 0.45, 0.18, -0.18 | - | 168, 128, 98 | SmoothPlastic | Torso |
| Kebaya | 2, 2, 1 | 0, 3.05, 0 | - | 206, 190, 162 | Fabric | **Torso** (bagian rig) |
| Selendang | 0.45, 2.05, 1.06 | 0.55, 3.05, 0 | - | 128, 38, 44 | Fabric | Torso |
| Bros | 0.2, 0.2, 0.05 | -0.1, 3.7, -0.53 | - | 210, 170, 70 | Metal | Torso |
| LenganKiri | 1, 2, 1 | -1.5, 3.05, 0 | - | 206, 190, 162 | Fabric | **Left Arm** (bagian rig) |
| LenganKanan | 1, 2, 1 | 1.5, 3.05, 0 | - | 206, 190, 162 | Fabric | **Right Arm** (bagian rig) |
| TanganKiri | 1.02, 0.45, 1.02 | -1.5, 2.27, 0 | - | 168, 128, 98 | SmoothPlastic | Left Arm |
| TanganKanan | 1.02, 0.45, 1.02 | 1.5, 2.27, 0 | - | 168, 128, 98 | SmoothPlastic | Right Arm |
| Bakul | 1, 0.62, 0.8 | -1.6, 1.72, -0.35 | - | 182, 142, 82 | Wood | Left Arm |
| KembangPutih | 0.3, 0.18, 0.3 | -1.8, 2.1, -0.4 | - | 246, 240, 226 | SmoothPlastic | Left Arm |
| KembangKuning | 0.3, 0.18, 0.3 | -1.45, 2.1, -0.3 | - | 236, 196, 70 | SmoothPlastic | Left Arm |
| KembangMerah | 0.28, 0.16, 0.28 | -1.62, 2.1, -0.08 | - | 190, 40, 50 | SmoothPlastic | Left Arm |
| Kepala | 1.25, 1.25, 1.25 | 0, 4.67, 0 | - | 168, 128, 98 | SmoothPlastic | **Head** (bagian rig) |
| RambutAtas | 1.35, 0.42, 1.35 | 0, 5.2, 0.04 | - | 168, 168, 170 | Fabric | Head |
| Konde | 0.85, 0.7, 0.6 | 0, 4.95, 0.88 | - | 160, 160, 162 | Fabric | Head |
| TusukKonde | 1.2, 0.08, 0.08 | 0, 5.05, 0.95 | - | 210, 170, 70 | Metal | Head |
| MataKiri | 0.3, 0.06, 0.04 | -0.28, 4.78, -0.64 | - | 40, 30, 28 | SmoothPlastic | Head |
| MataKanan | 0.3, 0.06, 0.04 | 0.28, 4.78, -0.64 | - | 40, 30, 28 | SmoothPlastic | Head |
| MulutSirih | 0.42, 0.1, 0.04 | 0, 4.38, -0.64 | - | 150, 22, 28 | SmoothPlastic | Head |

Pivot grup animasi: `head` (0, 4.05, 0), `armL` (-1.5, 4, 0), `armR` (1.5, 4, 0).

## 7. Penumpang Bus 98

**"Rombongan Sinar Kemuning"** · Rig: R6 · Gerak: walk R6 + tetes air · Tinggi ≈ 5.31 stud · Muncul: Malam 5

![Model sheet Penumpang Bus 98](assets/model-penumpang98.svg)

**Tell pada model:** `TanganKiri`, `TanganKanan`, `TiketBus`, `Kepala`, `MataKiri`, `MataKanan`, `TetesAir1`, `TetesAir2`, `TetesAir3`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| KakiKiri | 1, 2, 1 | -0.5, 1, 0 | - | 96, 78, 60 | Fabric | **Left Leg** (bagian rig) |
| KakiKanan | 1, 2, 1 | 0.5, 1, 0 | - | 96, 78, 60 | Fabric | **Right Leg** (bagian rig) |
| SepatuKiri | 1.04, 0.32, 1.12 | -0.5, 0.16, -0.04 | - | 40, 32, 28 | SmoothPlastic | Torso |
| SepatuKanan | 1.04, 0.32, 1.12 | 0.5, 0.16, -0.04 | - | 40, 32, 28 | SmoothPlastic | Torso |
| Kemeja | 2, 2, 1 | 0, 3, 0 | - | 88, 108, 140 | Fabric | **Torso** (bagian rig) |
| KotakH1 | 2.02, 0.18, 1.02 | 0, 2.5, 0 | - | 60, 76, 104 | Fabric | Torso |
| KotakH2 | 2.02, 0.18, 1.02 | 0, 3.1, 0 | - | 60, 76, 104 | Fabric | Torso |
| KotakH3 | 2.02, 0.18, 1.02 | 0, 3.7, 0 | - | 60, 76, 104 | Fabric | Torso |
| KotakV1 | 0.18, 2.02, 1.02 | -0.5, 3, 0 | - | 60, 76, 104 | Fabric | Torso |
| KotakV2 | 0.18, 2.02, 1.02 | 0.5, 3, 0 | - | 60, 76, 104 | Fabric | Torso |
| Kerah | 1.1, 0.25, 1.04 | 0, 3.9, 0 | - | 230, 230, 225 | Fabric | Torso |
| LenganKiri | 1, 2, 1 | -1.5, 3, 0 | - | 88, 108, 140 | Fabric | **Left Arm** (bagian rig) |
| LenganKanan | 1, 2, 1 | 1.5, 3, 0 | - | 88, 108, 140 | Fabric | **Right Arm** (bagian rig) |
| ⚠ TanganKiri | 1.02, 0.45, 1.02 | -1.5, 2.2, 0 | - | 158, 174, 180 | SmoothPlastic | Left Arm |
| ⚠ TanganKanan | 1.02, 0.45, 1.02 | 1.5, 2.2, 0 | - | 158, 174, 180 | SmoothPlastic | Right Arm |
| ⚠ TiketBus | 0.5, 0.32, 0.04 | 1.5, 2, -0.55 | - | 226, 206, 150 | SmoothPlastic | Right Arm |
| ⚠ Kepala | 1.25, 1.25, 1.25 | 0, 4.62, 0 | - | 158, 174, 180 | SmoothPlastic | **Head** (bagian rig) |
| RambutBasah | 1.32, 0.38, 1.32 | 0, 5.12, 0.03 | - | 24, 24, 30 | SmoothPlastic | Head |
| PoniBasah | 1.1, 0.35, 0.08 | 0, 4.95, -0.62 | - | 24, 24, 30 | SmoothPlastic | Head |
| ⚠ MataKiri | 0.26, 0.2, 0.04 | -0.28, 4.72, -0.64 | - | 232, 238, 242 | SmoothPlastic | Head |
| ⚠ MataKanan | 0.26, 0.2, 0.04 | 0.28, 4.72, -0.64 | - | 232, 238, 242 | SmoothPlastic | Head |
| Mulut | 0.36, 0.07, 0.04 | 0, 4.32, -0.64 | - | 80, 90, 100 | SmoothPlastic | Head |
| ⚠ TetesAir1 | 0.1, 0.18, 0.06 | 0.62, 3.6, -0.56 | - | 150, 200, 230 | SmoothPlastic (transp. 0.2) | Torso |
| ⚠ TetesAir2 | 0.1, 0.18, 0.06 | -0.35, 1.7, -0.56 | - | 150, 200, 230 | SmoothPlastic (transp. 0.2) | Torso |
| ⚠ TetesAir3 | 0.1, 0.18, 0.06 | -1.5, 1.75, -0.56 | - | 150, 200, 230 | SmoothPlastic (transp. 0.2) | Torso |

Pivot grup animasi: `head` (0, 4, 0), `armL` (-1.5, 4, 0), `armR` (1.5, 4, 0).

## 8. Mbak Sari Palsu

**"Sundel Berseragam"** · Rig: R6 · Gerak: idle kaku (kode) · Tinggi ≈ 5.62 stud · Muncul: Malam 5

![Model sheet Mbak Sari Palsu](assets/model-sari_palsu.svg)

**Tell pada model:** `PapanNama`, `RimLubang`, `LubangPunggung`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| KakiKiri | 1, 2, 1 | -0.5, 1, 0 | - | 205, 165, 135 | SmoothPlastic | **Left Leg** (bagian rig) |
| KakiKanan | 1, 2, 1 | 0.5, 1, 0 | - | 205, 165, 135 | SmoothPlastic | **Right Leg** (bagian rig) |
| SepatuKiri | 1.02, 0.3, 1.08 | -0.5, 0.15, -0.03 | - | 245, 245, 245 | SmoothPlastic | Torso |
| SepatuKanan | 1.02, 0.3, 1.08 | 0.5, 0.15, -0.03 | - | 245, 245, 245 | SmoothPlastic | Torso |
| Rok | 2.06, 1.15, 1.06 | 0, 1.52, 0 | - | 242, 242, 240 | Fabric | Torso |
| Seragam | 2, 2, 1 | 0, 3, 0 | - | 242, 242, 240 | Fabric | **Torso** (bagian rig) |
| ⚠ PapanNama | 0.7, 0.25, 0.05 | -0.5, 3.55, -0.53 | - | 252, 252, 252 | SmoothPlastic | Torso |
| LenganKiri | 1, 2, 1 | -1.5, 3, 0 | - | 242, 242, 240 | Fabric | **Left Arm** (bagian rig) |
| LenganKanan | 1, 2, 1 | 1.5, 3, 0 | - | 242, 242, 240 | Fabric | **Right Arm** (bagian rig) |
| TanganKiri | 1.02, 0.5, 1.02 | -1.5, 2.25, 0 | - | 205, 165, 135 | SmoothPlastic | Left Arm |
| TanganKanan | 1.02, 0.5, 1.02 | 1.5, 2.25, 0 | - | 205, 165, 135 | SmoothPlastic | Right Arm |
| RambutPanjang | 1.4, 3, 0.35 | 0, 3.8, 0.65 | - | 22, 18, 20 | Fabric | Torso |
| ⚠ RimLubang | 0.95, 1.1, 0.04 | 0, 3.4, 0.83 | - | 120, 40, 150 | Neon (transp. 0.3) | Torso |
| ⚠ LubangPunggung | 0.85, 1, 0.06 | 0, 3.4, 0.85 | - | 10, 6, 12 | SmoothPlastic | Torso |
| Kepala | 1.25, 1.25, 1.25 | 0, 4.62, 0 | - | 205, 165, 135 | SmoothPlastic | **Head** (bagian rig) |
| RambutAtas | 1.35, 0.35, 1.3 | 0, 5.18, 0.05 | - | 22, 18, 20 | Fabric | Head |
| Poni | 1.2, 0.3, 0.08 | 0, 5, -0.63 | - | 22, 18, 20 | Fabric | Head |
| TopiPerawat | 1.3, 0.4, 1 | 0, 5.42, -0.1 | - | 245, 245, 245 | Fabric | Head |
| GarisTopi | 1.32, 0.1, 1.02 | 0, 5.35, -0.1 | - | 60, 110, 200 | SmoothPlastic | Head |
| MataKiri | 0.22, 0.2, 0.04 | -0.28, 4.72, -0.64 | - | 20, 16, 16 | SmoothPlastic | Head |
| MataKanan | 0.22, 0.2, 0.04 | 0.28, 4.72, -0.64 | - | 20, 16, 16 | SmoothPlastic | Head |
| Mulut | 0.3, 0.07, 0.04 | 0, 4.32, -0.64 | - | 170, 80, 80 | SmoothPlastic | Head |

Pivot grup animasi: `head` (0, 4, 0), `armL` (-1.5, 4, 0), `armR` (1.5, 4, 0).

## 9. Kembaran

**"Si Kembar"** · Rig: R6 · Gerak: kepala patah-patah (kode) · Tinggi ≈ 5.25 stud · Muncul: Malam 6

![Model sheet Kembaran](assets/model-kembaran.svg)

> Warna tubuh di sheet ini memakai palet avatar klasik Roblox sebagai placeholder. Di game, tubuhnya disalin dari HumanoidDescription avatar pemain.

**Tell pada model:** `MataKiri`, `MataKanan`, `SenyumLebar`, `UjungSenyumKiri`, `UjungSenyumKanan`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| KakiKiri | 1, 2, 1 | -0.5, 1, 0 | - | 164, 189, 71 | SmoothPlastic | **Left Leg** (bagian rig) |
| KakiKanan | 1, 2, 1 | 0.5, 1, 0 | - | 164, 189, 71 | SmoothPlastic | **Right Leg** (bagian rig) |
| Badan | 2, 2, 1 | 0, 3, 0 | - | 13, 105, 172 | SmoothPlastic | **Torso** (bagian rig) |
| LenganKiri | 1, 2, 1 | -1.5, 3, 0 | - | 245, 205, 48 | SmoothPlastic | **Left Arm** (bagian rig) |
| LenganKanan | 1, 2, 1 | 1.5, 3, 0 | - | 245, 205, 48 | SmoothPlastic | **Right Arm** (bagian rig) |
| Kepala | 1.25, 1.25, 1.25 | 0, 4.62, 0 | - | 245, 205, 48 | SmoothPlastic | **Head** (bagian rig) |
| ⚠ MataKiri | 0.3, 0.38, 0.04 | -0.27, 4.75, -0.64 | - | 10, 10, 10 | SmoothPlastic | Head |
| ⚠ MataKanan | 0.3, 0.38, 0.04 | 0.27, 4.75, -0.64 | - | 10, 10, 10 | SmoothPlastic | Head |
| PupilKiri | 0.08, 0.08, 0.03 | -0.27, 4.75, -0.67 | - | 255, 255, 255 | Neon | Head |
| PupilKanan | 0.08, 0.08, 0.03 | 0.27, 4.75, -0.67 | - | 255, 255, 255 | Neon | Head |
| ⚠ SenyumLebar | 1, 0.1, 0.04 | 0, 4.32, -0.64 | - | 10, 10, 10 | SmoothPlastic | Head |
| ⚠ UjungSenyumKiri | 0.1, 0.2, 0.04 | -0.5, 4.4, -0.64 | - | 10, 10, 10 | SmoothPlastic | Head |
| ⚠ UjungSenyumKanan | 0.1, 0.2, 0.04 | 0.5, 4.4, -0.64 | - | 10, 10, 10 | SmoothPlastic | Head |

Pivot grup animasi: `head` (0, 4, 0), `armL` (-1.5, 4, 0), `armR` (1.5, 4, 0).

## 10. Bapak Palsu

**"Pak Karto yang Bukan Pak Karto"** · Rig: R6 · Gerak: idle kaku (kode) · Tinggi ≈ 5.67 stud · Muncul: Malam 7

![Model sheet Bapak Palsu](assets/model-bapak_palsu.svg)

**Tell pada model:** `BayanganAkar1`, `BayanganAkar2`, `BayanganAkar3`, `Celemek`, `PupilKuningKiri`, `PupilKuningKanan`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| ⚠ BayanganAkar1 | 2.6, 0.02, 0.3 | 0.4, 0.01, 1.4 | 0, 25, 0 | 20, 15, 10 | SmoothPlastic (transp. 0.35) | Torso |
| ⚠ BayanganAkar2 | 2, 0.02, 0.25 | -0.6, 0.01, 1.6 | 0, -30, 0 | 20, 15, 10 | SmoothPlastic (transp. 0.35) | Torso |
| ⚠ BayanganAkar3 | 1.6, 0.02, 0.2 | 0.2, 0.01, 2.4 | 0, 5, 0 | 20, 15, 10 | SmoothPlastic (transp. 0.35) | Torso |
| KakiKiri | 1, 2, 1 | -0.5, 1, 0 | - | 38, 38, 44 | Fabric | **Left Leg** (bagian rig) |
| KakiKanan | 1, 2, 1 | 0.5, 1, 0 | - | 38, 38, 44 | Fabric | **Right Leg** (bagian rig) |
| SandalKiri | 1.04, 0.18, 1.15 | -0.5, 0.09, -0.05 | - | 30, 60, 120 | SmoothPlastic | Torso |
| SandalKanan | 1.04, 0.18, 1.15 | 0.5, 0.09, -0.05 | - | 30, 60, 120 | SmoothPlastic | Torso |
| Kaos | 2, 2, 1 | 0, 3, 0 | - | 236, 236, 230 | Fabric | **Torso** (bagian rig) |
| ⚠ Celemek | 1.6, 2, 0.08 | 0, 2.6, -0.55 | 0, 0, 4 | 118, 70, 40 | Fabric | Torso |
| TaliCelemek | 1.7, 0.12, 0.05 | 0, 3.55, -0.6 | 0, 0, 4 | 90, 52, 30 | Fabric | Torso |
| LenganKiri | 1, 2, 1 | -1.5, 3, 0 | - | 170, 126, 92 | SmoothPlastic | **Left Arm** (bagian rig) |
| LenganKanan | 1, 2, 1 | 1.5, 3, 0 | - | 170, 126, 92 | SmoothPlastic | **Right Arm** (bagian rig) |
| LenganKaosKiri | 1.04, 0.6, 1.04 | -1.5, 3.7, 0 | - | 236, 236, 230 | Fabric | Left Arm |
| LenganKaosKanan | 1.04, 0.6, 1.04 | 1.5, 3.7, 0 | - | 236, 236, 230 | Fabric | Right Arm |
| HandukBahu | 0.6, 0.25, 1.1 | 0.55, 4.08, 0 | - | 240, 240, 236 | Fabric | Torso |
| HandukDepan | 0.5, 1, 0.06 | 0.55, 3.5, -0.6 | - | 240, 240, 236 | Fabric | Torso |
| GarisHanduk | 0.52, 0.1, 0.07 | 0.55, 3.2, -0.64 | - | 190, 40, 40 | Fabric | Torso |
| Kepala | 1.25, 1.25, 1.25 | 0, 4.62, 0 | - | 170, 126, 92 | SmoothPlastic | **Head** (bagian rig) |
| Peci | 1.3, 0.5, 1.3 | 0, 5.42, 0 | - | 52, 48, 50 | Fabric | Head |
| Kumis | 0.62, 0.13, 0.04 | 0, 4.45, -0.64 | - | 24, 22, 22 | SmoothPlastic | Head |
| MataKiri | 0.24, 0.2, 0.04 | -0.28, 4.75, -0.64 | - | 24, 20, 18 | SmoothPlastic | Head |
| MataKanan | 0.24, 0.2, 0.04 | 0.28, 4.75, -0.64 | - | 24, 20, 18 | SmoothPlastic | Head |
| ⚠ PupilKuningKiri | 0.07, 0.07, 0.03 | -0.28, 4.75, -0.67 | - | 255, 210, 60 | Neon | Head |
| ⚠ PupilKuningKanan | 0.07, 0.07, 0.03 | 0.28, 4.75, -0.67 | - | 255, 210, 60 | Neon | Head |

Pivot grup animasi: `head` (0, 4, 0), `armL` (-1.5, 4, 0), `armR` (1.5, 4, 0).

## 11. Mbah Beringin

**"Penunggu KM 13"** · Rig: Parts · Gerak: goyang akar (kode) · Tinggi ≈ 9.7 stud · Muncul: Malam 7

![Model sheet Mbah Beringin](assets/model-mbah_beringin.svg)

**Tell pada model:** `LubangBatang`, `MataKiri`, `MataKanan`.

| Part | Ukuran (X, Y, Z) | Posisi (X, Y, Z) | Rotasi | Warna RGB | Material | Tempel ke |
|---|---|---|---|---|---|---|
| AkarDasar | 4.4, 0.8, 3 | 0, 0.4, 0 | - | 78, 58, 40 | Wood | Root |
| AkarKiri | 1.9, 0.6, 0.9 | -2.6, 0.3, -0.5 | - | 72, 54, 37 | Wood | Root |
| AkarKanan | 1.9, 0.6, 0.9 | 2.6, 0.3, -0.3 | - | 72, 54, 37 | Wood | Root |
| AkarDepan | 0.9, 0.5, 1.6 | 0.6, 0.25, -1.9 | - | 72, 54, 37 | Wood | Root |
| Batang | 3, 6, 2.4 | 0, 3.8, 0 | - | 96, 73, 51 | Wood | Root |
| Kulit1 | 0.3, 5.6, 0.15 | -1, 3.8, -1.25 | - | 70, 52, 36 | Wood | Root |
| Kulit2 | 0.3, 2.6, 0.15 | -0.15, 5.2, -1.25 | - | 70, 52, 36 | Wood | Root |
| Kulit3 | 0.3, 5.4, 0.15 | 0.8, 3.9, -1.25 | - | 70, 52, 36 | Wood | Root |
| ⚠ LubangBatang | 1.1, 1.6, 0.1 | 0, 2.6, -1.24 | - | 18, 12, 9 | SmoothPlastic | Root |
| LenganKiri | 0.8, 5, 0.8 | -1.95, 4.2, -0.1 | - | 86, 65, 45 | Wood | grup armL |
| LenganKanan | 0.8, 5, 0.8 | 1.95, 4.2, -0.1 | - | 86, 65, 45 | Wood | grup armR |
| JariKiri1 | 0.18, 1, 0.18 | -2.2, 1.25, -0.1 | - | 86, 65, 45 | Wood | grup armL |
| JariKiri2 | 0.18, 1.15, 0.18 | -1.95, 1.18, -0.1 | - | 86, 65, 45 | Wood | grup armL |
| JariKiri3 | 0.18, 0.95, 0.18 | -1.7, 1.28, -0.1 | - | 86, 65, 45 | Wood | grup armL |
| JariKanan1 | 0.18, 1, 0.18 | 2.2, 1.25, -0.1 | - | 86, 65, 45 | Wood | grup armR |
| JariKanan2 | 0.18, 1.15, 0.18 | 1.95, 1.18, -0.1 | - | 86, 65, 45 | Wood | grup armR |
| JariKanan3 | 0.18, 0.95, 0.18 | 1.7, 1.28, -0.1 | - | 86, 65, 45 | Wood | grup armR |
| DaunBahuKiri | 1.7, 0.8, 1.7 | -1.7, 7.1, 0.2 | - | 40, 72, 36 | Grass | Root |
| DaunBahuKanan | 1.7, 0.8, 1.7 | 1.7, 7.1, 0.2 | - | 40, 72, 36 | Grass | Root |
| Kepala | 2.6, 2.4, 2.2 | 0, 8, 0 | - | 96, 73, 51 | Wood | grup head |
| RonggaWajah | 1.8, 1.4, 0.1 | 0, 7.9, -1.12 | - | 20, 14, 10 | SmoothPlastic | grup head |
| ⚠ MataKiri | 0.36, 0.36, 0.05 | -0.45, 8.1, -1.17 | - | 255, 212, 64 | Neon | grup head |
| ⚠ MataKanan | 0.36, 0.36, 0.05 | 0.45, 8.1, -1.17 | - | 255, 212, 64 | Neon | grup head |
| SenyumBara | 0.9, 0.14, 0.05 | 0, 7.5, -1.17 | - | 255, 150, 40 | Neon (transp. 0.3) | grup head |
| DaunKepala | 2.8, 0.5, 2.4 | 0, 9.45, 0.3 | - | 40, 72, 36 | Grass | grup head |
| Kamboja1 | 0.5, 0.2, 0.5 | -1, 9.3, -0.4 | - | 246, 242, 230 | SmoothPlastic | grup head |
| Kamboja2 | 0.5, 0.2, 0.5 | -0.35, 9.35, -0.6 | - | 246, 242, 230 | SmoothPlastic | grup head |
| Kamboja3 | 0.5, 0.2, 0.5 | 0.35, 9.35, -0.6 | - | 246, 242, 230 | SmoothPlastic | grup head |
| Kamboja4 | 0.5, 0.2, 0.5 | 1, 9.3, -0.4 | - | 246, 242, 230 | SmoothPlastic | grup head |
| Putik1 | 0.2, 0.22, 0.2 | -1, 9.35, -0.4 | - | 240, 196, 72 | SmoothPlastic | grup head |
| Putik2 | 0.2, 0.22, 0.2 | -0.35, 9.4, -0.6 | - | 240, 196, 72 | SmoothPlastic | grup head |
| Putik3 | 0.2, 0.22, 0.2 | 0.35, 9.4, -0.6 | - | 240, 196, 72 | SmoothPlastic | grup head |
| Putik4 | 0.2, 0.22, 0.2 | 1, 9.35, -0.4 | - | 240, 196, 72 | SmoothPlastic | grup head |
| AkarGantung1 | 0.14, 3, 0.14 | -1, 5.3, -1.35 | - | 104, 82, 60 | Wood | grup root1 |
| AkarGantung2 | 0.14, 2.2, 0.14 | -0.35, 5.7, -1.35 | - | 104, 82, 60 | Wood | grup root2 |
| AkarGantung3 | 0.14, 2.6, 0.14 | 0.4, 5.5, -1.35 | - | 104, 82, 60 | Wood | grup root3 |
| AkarGantung4 | 0.14, 3.2, 0.14 | 1.05, 5.2, -1.35 | - | 104, 82, 60 | Wood | grup root4 |

Pivot grup animasi: `head` (0, 6.8, 0), `armL` (-1.95, 6.6, -0.1), `armR` (1.95, 6.6, -0.1), `root1` (-1, 6.8, -1.35), `root2` (-0.35, 6.8, -1.35), `root3` (0.4, 6.8, -1.35), `root4` (1.05, 6.8, -1.35).

## Perbandingan asli vs palsu

Anomali terbaik adalah yang *hampir* normal. Tiga lembar ini dipakai tim art dan QA untuk memastikan perbedaannya terbaca, tapi tidak mencolok.

![Ucup vs Tuyul](assets/banding-ucup-tuyul.svg)

![Pak Karto asli vs Bapak Palsu](assets/banding-bapak.svg)

![Mbak Sari asli vs palsu](assets/banding-sari.svg)
