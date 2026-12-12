# Bongkar Pasang · Rencana eksekusi

> Tycoon pasar malam keliling untuk Roblox. Satu tempat, satu jalan lingkar, dua belas petak.
> Centang (`- [x]`) hanya setelah benar-benar berjalan dan diperiksa. Jangan hapus fase mana pun sampai proyek selesai.

## Fase 1 · Desain
- [x] GDD — pitch, satu pembeda dengan jarak klon (7/8, 5 inti), 10 detik pertama, cek satu pemain, alur inti, tutorial, kontrol, UI, audio, monetisasi, catatan teknis, admin, halaman rilis
- [x] Visual untuk setiap NPC, lapak, properti truk, dan kota (28 gambar Flow, prompt tercatat)
- [x] Blueprint peta — gambaran lingkar, satu petak 220 × 220 dengan koordinat, hookup, jalur kerumunan, 4 arketipe, penempatan properti, urutan bangun
- [x] Tinjauan kreatif: default yang dilarang, kalimat pembeda, `generic-check --gdd` 0 FAIL
- [x] Angka ekonomi dicek di atas kertas (harga, stok, bensin, kurva Nama, rute 12 kota)

## Fase 2 · Aset (Roblox Studio saja)
- [x] Semua karakter dibangun dari Parts di Studio, R6 blok: 8 NPC khusus bernama + 14 warga kerumunan
- [x] Rute jelajah NPC + animasi R6 bawaan (idle `180435571`, jalan `180435792`) lewat script server
- [x] 8 lapak dari Parts: kanopi miring, papan nama di tepi kanopi, rak barang, bohlam hangat
- [x] Truk pikap dari Parts (59 bagian, roda diperbaiki) + spawn di bak truk
- [x] Properti kota: masjid, 2 rumah panggung, warung tutup, genset, tandon, wastafel, pos Pak Darto, lapak Bu Lastri, truk Koh Ahong, fasad gang
- [x] Peti, papan nama pasar, hookup, dan rambu kota dari Parts
- [ ] Panel admin khusus Studio dipasang sebelum uji sistem pertama, ditandai `STUDIO_ONLY_ADMIN_PANEL`

## Fase 3 · Dunia
- [x] Blockout: jalan lingkar r 1.150 (96 segmen + garis tengah), 12 petak 220 × 220
- [x] Arketipe A Kampung Melati: gang, rumah, masjid, warung, lampu, parkir truk, lantai pasar
- [x] Arketipe B Pasar Lama (balai tua + kanal + ruko + beringin), C Terminal (kanopi + 3 angkot + loket), D Pantai (pasir, dermaga, mercusuar, perahu, kelapa)
- [x] 12 petak dipasang dengan papan nama kota dan lampu masing-masing
- [x] 8 hookup per petak dengan atribut `HookupType` / `Premium` dan label warna
- [x] Jalur spawn kerumunan: 14 warga di 6 rute, diperiksa bergerak di play mode
- [x] Pencahayaan: senja, lampu tungsten lapak, string light, umbul-umbul
- [x] Depot di tengah lingkar (gudang, tangki bensin, kontainer, crane, kantor)
- [ ] StreamingEnabled dan anggaran part / NPC terverifikasi
- [ ] Mode mati lampu, volume hujan dan angin

## Fase 4 · Sistem
- [ ] State machine server: Bongkar → Jalan → Pasang → Jualan → Tutup, satu jam bersama
- [ ] Truk: tingkat, slot, berat, modul, 5 model, panel muat dan atribut peti
- [ ] Penempatan: grid 4 stud, raycast, cocok hookup, pratinjau hantu, satu lapak per hookup
- [ ] Lapak: stok, harga 2–12, jendela layan, antrean, kesabaran, 3 tingkat upgrade
- [ ] Kerumunan: NPC di-pool, batas 90, antrean, pengali selera, 6 titik spawn NPC
- [ ] Regular: 8 state, stempel pesanan tepat, keunggulan 3 stempel, data Buku Tamu
- [ ] Ekonomi: uang, Nama, bensin, izin, utang, 8 ambang Nama (6 lapak, hookup premium, Pasar Akbar)
- [ ] Simpan: profil terkunci sesi, autosave saat Tutup dan saat keluar, join ulang menjaga truk
- [ ] Event: hujan, mati lampu, pesaing, vlogger, anak hilang, angin, banjir, razia — satu per malam, diberi tanda lebih dulu
- [ ] HUD: Uang, bulan sabit, stempel Nama, bilah muatan truk, satu tombol kontekstual
- [ ] Kartu janji Papan Nama dan bentang Buku Tamu
- [ ] Tutorial 1–7, hanya pemain baru, tersimpan, bisa dilanjutkan, lolos otomatis kalau langkah sudah selesai
- [ ] Perintah admin: satu per sistem, masing-masing memanggil fungsi server yang sebenarnya

## Fase 5 · Audio
- [ ] Musik: gamelan/bass + lapisan kendang antrean, satu varian per arketipe (ElevenLabs API)
- [ ] SFX: klik ratchet, diesel diam, desis gorengan, hentakan stempel, hujan di terpal, kaleng koin, peluit (ElevenLabs API)
- [ ] Suara: 8 regular, 40+ bark Indonesia di MiniMax Audio, satu take per karakter dipotong jadi baris
- [ ] Mix: lapisan kerumunan, musik menurun saat bark, cek kenyaringan di HP

## Fase 6 · Verifikasi
- [ ] Playtest satu rute 12 kota penuh dengan keyboard; setiap fase, event, dan pembelian
- [ ] Tutorial sebagai pemain baru; join ulang sebagai pemain lama dan pastikan tidak muncul lagi
- [ ] Emulator sentuh: setiap kata kerja, setiap langkah tutorial, 8 pemain dalam satu server
- [ ] Join ulang di tengah malam dan di tengah perjalanan: tidak ada truk hilang, tidak ada stempel hilang
- [ ] Performa: 60 fps di HP menengah, 90 NPC, 8 petak, streaming
- [ ] Perbaiki setiap bug yang ditemukan dan jalankan rute lagi
- [ ] Bandingkan hasil build dengan GDD bagian demi bagian

## Fase 7 · Rilis
- [ ] Ikon persegi 512 × 512 dan 3 thumbnail lewat Flow
- [ ] Game pass: Truk Kedua, Buku Tamu Emas, Terpal Biru
- [ ] Developer product: Bensin Penuh, Kotak Bungkus, Uang Receh, Sewa Lapak
- [ ] Harga regional aktif, setiap item dibaca balik dari Roblox
- [ ] Harga di layar dari MarketplaceService, tidak pernah ditulis mati
- [ ] Gerbang rilis: panel admin dicabut, 0 tersisa; `.rbxlx` bersih dari penanda
- [ ] Terbitkan, deskripsi halaman, device, maksimal 8 pemain, publik
- [ ] Setiap cek di release.md §7 lolos, lalu pasang lagi panel di Studio
