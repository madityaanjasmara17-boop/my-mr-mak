# Mak Buddy

A character who lives on the desktop, talks back through the AI CLI you pick
(Antigravity, Claude Code, OpenCode, Command Code, Codex or your own command)
and speaks with a local voice. Her animations are GIFs made in Google Vids.

## Start

Double-click `Start Mak Buddy.cmd`, or:

```bash
npm install
node tools/install-voice.mjs          # Supertonic 3 voice, ~120 MB, once
node bin/buddy.mjs start
```

## Use

- **Tap** her: chat box. **Double tap**: pat.
- **Long press**: settings (characters, animations, voice, AI, more).
- **Long press and drag**: pick her up; let go and she falls to the taskbar.
- Tray icon: characters, settings, hide, quit.

## For AI agents

- Make her speak: `node bin/buddy.mjs say "…" --mood senang [--anim <id>]`
  (skill `mak-buddy-talk`).
- New animation: skill `mak-buddy-gif` (Google Vids → `tools/make-gif.mjs`),
  motion direction in `mak-buddy-cute-motion`. Never animate in code.
- How she answers: `brain/reply-contract.md`.

## Files

| Path | What |
| --- | --- |
| `characters/<id>/character.json` | name, persona, voice, fixed lines, animations |
| `characters/<id>/ref/` | reference picture and its cutout |
| `characters/<id>/anim/` | the GIFs she plays |
| `characters/<id>/src/` | Vids start frames, source videos, contact sheets |
| `data/` (not in Git) | settings, voice models, cloned voices, chat history |

`npm test` runs the checks that need no Electron.
