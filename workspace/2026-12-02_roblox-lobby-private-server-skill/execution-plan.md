# Roblox Lobby Private Server Skill · Execution plan

## Phase 1 · Understand
- [x] Read user requirement, workspace skill conventions, and existing Roblox skills (`roblox-gdd-ship`, `roblox-game`, `roblox-npc-map-design`)
- [x] Verify current Roblox `TeleportOptions.ReservedServerId`, `PrivateServerId`, `GetJoinData()`, and multi-place Access Control docs on `create.roblox.com`

## Phase 2 · Build skill, templates, and verifier
- [x] Write `.agents/skills/roblox-lobby-private-server/SKILL.md` and `references/creator-hub-multiplace.md`
- [x] Write Luau templates (`PlaceConfig.luau`, `PlaceIdentity.Lobby.luau`, `PlaceIdentity.Play.luau`, `PlaceGuard.server.luau`, `PrivatePlayTeleport.luau`) and `places.example.json`
- [x] Write `scripts/verify-places.mjs` and test it against valid and swapped fixtures
- [x] Add `.claude/commands/roblox-lobby-private-server.md` and cross-links in `roblox-gdd-ship`, `roblox-game`, `roblox-npc-map-design`, `docs/skills.md`, and `scripts/check-template.mjs`

## Phase 3 · Check
- [x] Run `node scripts/sync-skills.mjs --prune` and `node scripts/sync-skills.mjs --check`
- [x] Run `node scripts/skills.mjs --check` and `node scripts/new-project-card.mjs --check roblox-lobby-private-server-skill`
- [x] Update execution log with all verified results
