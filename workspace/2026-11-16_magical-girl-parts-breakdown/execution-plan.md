# Magical Girl Parts Breakdown · Execution plan

Tick an item (`- [x]`) only after it works and is checked.
Scope (user, 2026-11-16):
Pisahkan gambar turnaround "Magical_girl_turnaround_views_4b19f0de_2K.jpg" menjadi:
1. 3 sudut (front, side, back)
2. Kepala karakter tanpa rambut dan badan (mannequin head / face)
3. Rambut (hair)
4. Badan karakter dengan bra dan dalaman putih (base body in white underwear)
5. Baju (outfit top / corset)
6. Rok (skirt)
7. Sepatu (boots)
8. Sarung tangan (gloves)
9. Jubah (cloak / cape)
10. Tongkat sihir (magic wand)

## Phase 1 · Setup & Direct Asset Extraction
- [x] Create project card `workspace/2026-11-16_magical-girl-parts-breakdown/`
- [x] Save original reference turnaround image
- [x] Crop 3 primary orthographic angles (Front, Side, Back) vertically aligned for 3D modeling
- [x] Extract high-res detail crops of all visible parts (Wand, Boots, Gloves, Cape, Top, Skirt, Hair, Face)
- [x] Export copies directly to `C:\Users\Admin\Downloads\magical_girl_parts\` for immediate user access

## Phase 2 · Isolated Parts Generation (Google Flow)
- [x] Upload reference turnaround image as ingredient into Google Flow
- [x] Formulate master batch prompts (Image 1 - Image 9) for occluded/clean parts
- [x] Inject & execute generation batch in Google Flow (AdFree Browser)
- [x] Monitor generation and verify image outputs
- [x] Save generated part sheets to `visuals/parts/` and `C:\Users\Admin\Downloads\magical_girl_parts\generated_parts\`

## Phase 3 · Verification & Delivery
- [x] Verify detail matching against original character design (colours, stars, crescent moon, trim)
- [x] Compile complete `visuals.html` gallery displaying crops, angles, prompts, and results
- [x] Update `execution-log.md`
