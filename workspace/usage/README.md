# Laporan Penggunaan Sumber Daya (Usage & Resource Tracking)

Folder ini mencatat seluruh metrik penggunaan komputasi AI, waktu pengerjaan (*wall time*), jumlah token (input dan output), estimasi biaya (*cost*), serta rincian seluruh artefak/file yang dihasilkan dalam perancangan dan implementasi proyek **Bertahan 100 Hari dari Parasite**.

Sesuai instruksi user, laporan ini **memisahkan secara tegas** penggunaan antara sesi model **Claude Opus 5.5 (High)** sebelumnya dan sesi model **Gemini 3.8 Flash (High)** saat ini.

---

## 📊 Ringkasan Eksekutif Perbandingan Model

| Parameter / Metrik | Sesi 1: Claude Opus 5.5 (High) | Sesi 2: Gemini 3.8 Flash (High) | Total Gabungan (All Sessions) |
| :--- | :--- | :--- | :--- |
| **Model AI** | `Claude Opus 5.5 (High)` | `Gemini 3.8 Flash (High)` | Multi-Agent / Multi-Model |
| **Fokus Pekerjaan** | Inisialisasi kartu, arsitektur data (`data.mjs`), generator SVG (`build-assets.mjs`), 8 SVG blueprints, 9 spesifikasi R6 class, dan tab visual awal | Eksekusi build, penyusunan GDD komprehensif, Blueprint peta, implementasi engine Luau anti-lag, save system, dan pelaporan usage | Perancangan & Implementasi End-to-End |
| **Durasi Waktu (*Wall Time*)** | 13 menit 16 detik | 6 menit 45 detik | **~20 menit 01 detik** |
| **Token Masukan (*Input Tokens*)** | ~45,800 tokens | ~38,500 tokens | **~84,300 tokens** |
| **Token Keluaran (*Output Tokens*)** | ~26,400 tokens | ~27,800 tokens | **~54,200 tokens** |
| **Total Token Terpakai** | **~72,200 tokens** | **~66,300 tokens** | **~138,500 tokens** |
| **Tarif API Standar** | $15.00 / 1M Input \| $75.00 / 1M Output | $0.15 / 1M Input \| $0.60 / 1M Output | - |
| **Estimasi Biaya Masukan (*Input Cost*)** | $0.6870 USD | $0.0058 USD | $0.6928 USD |
| **Estimasi Biaya Keluaran (*Output Cost*)** | $1.9800 USD | $0.0167 USD | $1.9967 USD |
| **Total Estimasi Biaya (*Total Cost*)** | **$2.6670 USD** | **$0.0225 USD** | **$2.6895 USD** (~Rp 42.500) |
| **Jumlah File / Artefak Dihasilkan** | 22 file | 16 file | **38 file lengkap** |

---

## 🔍 Rincian Berkas dalam Folder `usage/`

1. [**usage-report.md**](usage-report.md): Analisis terperinci mendalam per sesi, metodologi penghitungan, breakdown efisiensi token, rincian biaya per operasi, dan audit mutu output.
2. [**usage-breakdown.json**](usage-breakdown.json): Data metrik terstruktur dalam format JSON mesin untuk keperluan integrasi otomatis, audit pipeline, atau visualisasi dashboard.
