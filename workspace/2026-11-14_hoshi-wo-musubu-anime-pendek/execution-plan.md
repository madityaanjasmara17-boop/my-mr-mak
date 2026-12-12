# Hoshi wo Musubu - anime pendek · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Keep every phase until the project is finished.

Route table (hyper3d-blender-studio-router): no 3D models are delivered in this film.
- Characters and places in the picture · Google Flow images + Google Vids video · 2D anime film, no meshes needed
- Blocking (grey boxes, cameras) · Blender · every camera and timing is decided in Blender first
- Voices · Vids own sound while generating; final stage: UVR5 + Seed-VC ([film-voice-cast](../../.agents/skills/film-voice-cast/SKILL.md)) · character dialogue route
- Music and SFX · ElevenLabs API · audio route

## Phase 1 · Design
- [x] Story, theme, jo-ha-kyu, e-konte with 7 cuts, `konte.mjs check` passes (33.5 s, avg 4.8 s)
- [x] Storyboard `konte.md` and one director plan per cut (`plans`)
- [x] Design document (gdd.html)
- [x] Map blueprint (tower top, positions, camera places)
- [x] Visuals document with every image and its prompt

## Phase 2 · Reference images (Google Flow, AdFree Browser)
- [x] Batch 01: 3-panel character sheet on #808080, side views, detail sheet (from the user's image)
- [x] Check the sheet against the user's image (face, hair, hairpin, earrings, costume)
- [x] ~~Batch 02 environment masters~~ — dropped: the user asked for the Blender blocking video to be the AI video input, not photos; the place is described in each Vids prompt

## Phase 3 · Blocking (Blender, open app with the MCP)
- [x] Stage 1 for each cut C001-C007 (`blocking_scene.py` with its plan)
- [x] Check each: visibility problems empty, stills, camera side, timing
- [x] `director.mjs prompts` for each cut

## Phase 4 · Video (Google Vids Edit tab, AdFree Browser)
- [x] C001 take(s), checked against the blocking and purpose
- [x] C002
- [x] C003 (lips move only on her line)
- [x] C004
- [x] C005
- [x] C006
- [x] C007
- [x] Watermark removed from every accepted take

## Phase 5 · Audio
- [x] Shizuku's two lines in Japanese (MiniMax Audio website, voice elaina) — swapped into the final
- [ ] Music cue 34 s (ElevenLabs API) — BLOCKED: Music API needs a paid plan (402)
- [x] SFX: wind, bell toll, crystal chime, shimmer, bell ring + chimes (ElevenLabs API)

## Phase 6 · Edit and verify
- [x] Edit: cuts with trims, SFX, subtitles (ja + id) — done with the repo ffmpeg (filters in mr_mak/productions/hoshi_wo_musubu/edit/); voice re-mixed; music pending
- [x] Watch the final from start to end; every cut does its purpose; no halo outside C005-C006
- [ ] Export final + clean version; cleanup (director.mjs cleanup)

## Phase 7 · Voice cast (final stage, after the join)
- [x] `voicecast prep` on `final/hoshi_wo_musubu_vidsvoice_clean.mp4`; Shizuku's anchor = the user's chosen MiniMax "elaina" take (6.45 s), copied to `voice/samples_user/shizuku.wav`
- [x] Colab notebooks created: `tools/colab/ai-penjernih-suara/ai-penjernih-suara.ipynb` (UVR5 auto-clean) and `tools/colab/ai-voice-changer/ai-voice-changer.ipynb` (Seed-VC)
- [x] UVR5 Colab notebook: `film_audio.flac` (30.42 s) → `BS-Roformer-Viperx-1297` (vocals + background) → `Mel-Roformer-Denoise-Aufr33` (`vocals_clean.wav`); history #3, `stems.zip` downloaded and extracted
- [x] `voicecast split`: Shizuku's two lines, 3 s between C003 and C007; track 7.06 s, no missing line
- [ ] Seed-VC Colab notebook: Shizuku's track → `converted/shizuku_track_vc.wav`, Length Adjust 1.0 — BLOCKED: both Colab accounts (authuser=0 and Poel) have compute unit balance 0; the T4 runtime disconnects during Seed-VC
- [ ] `voicecast assemble`: every line back at its original time
- [x] `voicecast cast`: preliminary `cast/01_shizuku/` (photo from the sheet, description, personality, playable MiniMax sample) and the `Cast & voices` tab
- [ ] Replace the preliminary sample with the Seed-VC final sample after the Colab notebooks run
- [ ] Check the cast tab in Mr. Mak at desktop, 768 px and 390 px
