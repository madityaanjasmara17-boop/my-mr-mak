# Anime Malam di Menara · Execution plan

Anime 1 menit, 16:9, 8 segmen × 7,5 dtk. Alur: blender-flow-vids-director
(produksi `mr_mak/productions/malam_menara_s01/`). Tick an item (`- [x]`) only
after it works and is checked.

Route per asset (hyper3d-blender-studio-router): tidak ada model 3D final —
balkon menara · Blender blocking · hanya layout & kamera; Seren · Google Flow
lembar karakter · video 2D dari Vids, bukan mesh; semua gerak · Google Vids per
segmen dari blocking Blender (permintaan user: anime video).

## Phase 1 · Design
- [x] Cerita & shot list 8 segmen (plan.json)
- [x] Dokumen cerita (gdd.html), visuals, map blueprint (denah balkon)

## Phase 2 · Blocking (Blender)
- [x] Scene `BLK_malam_menara_s01`: balkon silinder, menara atas, pintu, meja, lentera, cangkir (kuning), Seren (hitam)
- [x] Kamera di rail + target di rail, kunci arc-length per batas segmen
- [x] Render layout frame 1 + 8 blocking chunk, dicek tiap segmen
- [x] Master room `.blend` + `.py`

## Phase 3 · Referensi (Google Flow, oleh Gemini lewat /switch)
- [x] flow_brief.md: A. environment master dari frame 1, B. lembar karakter Seren 3 panel (#808080) dari gambar asli
- [x] Hasil dicek: ruangan cocok dengan layout, 3 panel orang yang sama dengan referensi

## Phase 4 · Segmen (Google Vids, dengan suara)
- [x] vids_prompts.md (environment lock verbatim, mapping BLACK → Seren)
- [x] Seg 1–8 satu per satu, chain frame dari segmen sebelumnya, tiap segmen dicek
- [x] Dialog diucapkan di layar (seg 2, 4, 7) agar gerak bibir & timing dari Vids

## Phase 5 · Audio
- [x] 3 baris suara Seren di MiniMax Audio web, satu suara tetap, satu take dipotong per baris
- [ ] Musik 60 dtk + SFX (angin, cangkir, bintang jatuh) lewat ElevenLabs API
- [x] Klip Studio: suara Vids dimatikan/diganti baris MiniMax, disinkronkan ke bibir; musik & SFX dimix

## Phase 6 · Final
- [x] Gabung 8 segmen (crossfade 0) → `final_renders/malam_menara_s01_final.mp4`, ditonton penuh
- [x] Ekspor final dari Klip Studio dengan audio, dicek
- [ ] Cleanup: keeper ke `assets_vault/`, file sementara dihapus
