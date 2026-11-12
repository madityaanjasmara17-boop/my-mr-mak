# Mak Buddy · Execution plan

Tick an item (`- [x]`) only after it works and is checked. Keep every phase until the project is finished.

## Phase 1 · Design
- [x] Design document (gdd.html)
- [x] Visuals: reference, cutout, Google Vids start frame, app screenshots (visuals.html)
- [x] Screen blueprint (map-blueprint.html)

## Phase 2 · App
- [x] Transparent always-on-top character window, clicks pass through empty pixels
- [x] Tap = chat, double tap = pat, long press = settings, long press + drag = lift, fall and land
- [x] Idle scheduler: fidget, dance, walk, sleep, always back to idle; only types that have clips
- [x] Clip player: GIF / WebP / APNG / WebM, one-shot then idle, talk pauses between words
- [x] No code-driven motion (all motion from Google Vids clips)
- [x] Character list and add character (background removed automatically)
- [x] Settings: animations (preview, type, moods, import, ask AI, remove), voice, AI, interactions, size, autostart
- [x] Tray icon, single instance, saved position

## Phase 3 · Brain and voice
- [x] AI CLI choice: Antigravity, Claude Code, OpenCode, Command Code, Codex, custom command
- [x] Model chosen from a list read from the CLI, fast default
- [x] Reply contract: human, short, JSON with mood, animation, walk target; conversation memory
- [x] Antigravity chat without the global MCP servers (no more hangs)
- [x] Local voice Supertonic 3 (Indonesian), separate process, unloads when quiet
- [x] Moods as voice types, editable and addable
- [x] Voice clone (record or file, per mood) with Pocket TTS
- [x] First sentence spoken while the rest is made
- [x] Control API + `bin/buddy.mjs` for every AI CLI

## Phase 4 · Skills
- [x] `mak-buddy-gif`: Google Vids → GIF with no background → registered
- [x] `mak-buddy-cute-motion`: cute, funny, pretty beats for every type
- [x] `mak-buddy-talk`: talk like a human and drive her from any CLI
- [x] `tools/make-gif.mjs` with contact sheet and measurements
- [x] Skills synced to `.claude/skills`

## Phase 5 · Vampire animations (Google Vids)
- [x] Google sign-in in AdFree Browser (user)
- [x] idle ×2
- [x] fidget: stretch, hair twirl, peek, bat-wink
- [x] dance
- [x] walk
- [x] talk
- [x] think, greet, pat
- [x] emotes: senang, ngambek, marah, sedih, malu, kaget
- [x] drag, land, sleep
- [x] Each checked on its contact sheet and on the desktop

## Phase 5b · Voice (template lines)
- [x] Local voice AI removed; chat is text + animation only
- [x] Lines in Indonesian, English and Japanese (tsundere)
- [x] Voice candidates per language shortlisted and measured
- [x] Teen tsundere voice: the user's own "elaina" on MiniMax Audio (web), all three languages
- [x] All lines recorded in three languages and checked (54 files)

## Phase 6 · Verify
- [x] Unit tests (`npm test`, 5 pass)
- [x] Chat end to end with Antigravity and voice
- [x] Gestures on the real window
- [ ] Full day of use with every clip in place; fix what feels repetitive
