# 🍲 Nusa Food — Eksplorasi Kuliner Nusantara

> **Aplikasi Eksplorasi & Reservasi Kuliner Tradisional Nusantara Berbasis Flutter**  
> Proyek Pemrograman Aplikasi Bergerak (PAB) — Offline-First, Luxury Design & Fully Responsive Multi-Device.

---

## 🌟 Tentang Proyek

**Nusa Food** adalah aplikasi katalog dan panduan kuliner tradisional Indonesia yang mencakup 35 hidangan legendaris dari 6 wilayah kepulauan (Sumatera, Jawa, Bali & Nusa Tenggara, Kalimantan, Sulawesi, serta Maluku & Papua). 

Aplikasi dirancang dengan filosofi **Offline-First**, mengadopsi standar arsitektur *Clean Architecture* dengan manajemen state *Provider*, autentikasi lokal aman (*Salted SHA-256*), dan desain modern adaptif yang nyaman digunakan di berbagai perangkat (Smartphone, Tablet, Laptop, MacBook, hingga Desktop PC).

---

## ✨ Fitur Utama

1. **35+ Ensiklopedia Kuliner Nusantara**:
   - Detail lengkap narasi sejarah, filosofi rempah leluhur, karakteristik rasa, racikan bumbu otentik, dan langkah memasak terstruktur.
   - Filter kepulauan (*Island Category Chips*) dan filter karakteristik rasa / kategori hidangan.
2. **Desain Responsif Multi-Device**:
   - **HP / Smartphone**: Pengalaman mobile native 2-kolom dengan floating navigation bar.
   - **Tablet / iPad**: Grid adaptif 3-kolom dengan aspect ratio proporsional.
   - **Laptop / MacBook / Desktop**: Kontainer tengah estetis (*max-width 1140px*), 4-kolom grid, carousel sinematik, floating dock bar ala macOS, dan form login card luxury obsidian (*max-width 500px*).
3. **Autentikasi Lokal Aman (Tanpa Cloud / Firebase)**:
   - Registrasi dan login offline dengan enkripsi password *Salted SHA-256*.
   - Validasi email *case-insensitive* dan perlindungan duplikasi akun.
   - Fitur *Quick Demo Login* 1-klik untuk kemudahan pengujian dan demonstrasi.
4. **Koleksi Favorit Terisolasi**:
   - Fitur bookmark / favorit hidangan tersimpan aman di penyimpanan lokal perangkat, terisolasi secara unik per akun pengguna (`user_favorites_<userId>`).
5. **Pencarian Cerdas Real-time**:
   - Pencarian instan dengan algoritma *Debounce 300ms* (60 FPS smooth typing).
   - Pencarian multi-parameter berdasarkan nama makanan, kota asal, provinsi, kepulauan, dan bumbu/bahan.
6. **Micro-Interactions & Estetika Visual**:
   - Parallax cover header 340dp–400dp dengan *Hero Photo Transition*.
   - Animasi detak jantung (*Heartbeat Bounce 1.35x*) pada tombol favorit.
   - Haptic feedback dan tactile click scale (0.96x).

---

## 📁 Struktur Direktori Proyek

```text
nusa-food-projek-pab-/
├── app/                                # Source Code Utama Proyek Flutter
│   ├── android/                        # Konfigurasi platform Android
│   ├── assets/                         # Aset foto kuliner & database lokal foods.json
│   │   ├── data/foods.json
│   │   └── images/
│   ├── ios/                            # Konfigurasi platform iOS
│   ├── lib/                            # Kode sumber Dart (Clean Architecture)
│   │   ├── core/                       # Konstanta, tema, tipografi, & utilitas responsif
│   │   ├── data/                       # Models & Local Data Sources (Auth, Food, Favorite)
│   │   ├── logic/                      # State Management (Auth, Food, Favorite, Search, Theme)
│   │   ├── presentation/               # Layar UI (Splash, Onboarding, Auth, Home, Detail, dll.)
│   │   └── main.dart                   # Entry point aplikasi
│   ├── test/                           # 251 Automated Unit & Widget Test Suites
│   ├── web/                            # Web runner configuration
│   └── pubspec.yaml                    # Dependensi paket Flutter
├── visuals/                            # Kurasi 36 foto masakan asli Nusantara
├── gdd.html                            # Product Requirement Document (PRD) & Desain Sistem
├── map-blueprint.html                  # Cetak biru alur navigasi & wireframe UI
├── visuals.html                        # Visual catalog interaktif dengan palette tokens
├── execution-plan.md                   # Roadmap pengerjaan & milestone
├── execution-log.md                    # Log audit aktivitas pengerjaan
├── JALANKAN_NUSA_FOOD.bat              # Batch launcher web server lokal otomatis
└── serve.mjs                           # Node.js static SPA server untuk pratinjau web
```

---

## 🚀 Cara Menjalankan Aplikasi

### Opsi 1: Menjalankan via Flutter CLI / IDE (Rekomendasi untuk Mobile & Emulator)

1. Pastikan **Flutter SDK** telah terpasang di komputer Anda.
2. Masuk ke direktori `app`:
   ```bash
   cd app
   ```
3. Unduh seluruh dependensi paket:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi pada perangkat/emulator yang terhubung:
   ```bash
   flutter run
   ```
   *(Pilih perangkat Chrome, Android Emulator, Windows Desktop, atau Perangkat Fisik).*

---

### Opsi 2: Menjalankan Versi Web Instan (Windows Launcher)

1. Cukup klik ganda (double-click) file **`JALANKAN_NUSA_FOOD.bat`** di direktori utama proyek.
2. Skrip akan otomatis memeriksa build web, menjalankan server lokal, dan membuka browser ke:
   ```text
   http://localhost:8085/
   ```

---

## 🧪 Pengujian & Kualitas Kode

Proyek ini telah melalui verifikasi kualitas yang ketat:

- **Static Code Analysis**:
  ```bash
  cd app && flutter analyze
  ```
  *Hasil: `No issues found! (0 errors, 0 warnings)`*

- **Automated Test Suite**:
  ```bash
  cd app && flutter test
  ```
  *Hasil: `All 251 tests passed!` (100% Pass Rate mencakup unit model, encryption, state provider, dan widget test).*

---

## 🛠️ Teknologi & Pustaka

- **Framework**: [Flutter](https://flutter.dev/) (Channel Stable, Dart SDK >= 3.0.0)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Local Persistence**: [shared_preferences](https://pub.dev/packages/shared_preferences)
- **Cryptography**: [crypto](https://pub.dev/packages/crypto) (Salted SHA-256 Hash)
- **Typography**: [google_fonts](https://pub.dev/packages/google_fonts) (Playfair Display & Plus Jakarta Sans)

---

## 👤 Pengembang

- **Repositori**: [nusa-food-projek-pab-](https://github.com/madityaanjasmara17-boop/nusa-food-projek-pab-)
- **Mata Kuliah**: Pemrograman Aplikasi Bergerak (PAB)
