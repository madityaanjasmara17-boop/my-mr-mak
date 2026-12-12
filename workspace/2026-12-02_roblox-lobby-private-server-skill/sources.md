# Roblox Lobby Private Server Skill · Sources

| Source | What it is | What it gave | Checked |
| --- | --- | --- | --- |
| `.agents/skills/roblox-gdd-ship/SKILL.md` | Mandatory Roblox shipping skill | Instant-entry rule, "one player is enough", Studio-only admin panel, release gate rules | Yes |
| `.agents/skills/roblox-game/SKILL.md` & `references/multiplayer-networking.md` | Roblox dev skill & networking ref | Existing TeleportService patterns, sharp edges (SE-1 session locking), Studio MCP modes | Yes |
| `.agents/skills/skill-creator/SKILL.md` | Workspace skill authoring guide | Frontmatter rules (`card-type`), sync/check/template requirements | Yes |
| `scripts/skills.mjs`, `scripts/sync-skills.mjs`, `scripts/check-template.mjs` | Skill validation & template test scripts | Exact checks for YAML frontmatter, sibling links, `.claude/skills` parity, and skill count (`83 -> 84`) | Yes |
| `scripts/roblox-release.mjs` | Open Cloud Roblox release CLI | How `release.json` maps `universeId` and `placeId` for publish & status checks | Yes |
| `create.roblox.com` (`TeleportOptions`, `TeleportAsync`, `GetJoinData`, `Access Settings`) | Official Roblox Creator Docs | Current `TeleportOptions.ReservedServerId` + GUID workflow, `PrivateServerId`/`PrivateServerOwnerId` detection, `GetJoinData` security properties, sub-place Direct Access Control | Yes |
