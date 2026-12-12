---
name: roblox-open-cloud
description: >-
  Mandatory whenever a Roblox game task can be automated, verified, or sped up
  through the user's full-access Roblox Open Cloud API key (stored in .env as
  ROBLOX_OPEN_CLOUD_API_KEY) — uploading Audio/Decal/Model assets AND
  immediately granting Experience Use permissions (asset-permissions:write),
  verifying creator/universe ownership so audio never fails with 403,
  publishing places, configuring universes, icons and thumbnails, managing Game
  Passes, Developer Products and regional pricing, inspecting or editing
  DataStores, OrderedDataStores and MemoryStores, publishing MessagingService
  broadcasts, running headless Luau Execution sessions, reading analytics,
  localization, badges, user restrictions, or inventory. Use proactively for
  every Roblox production, audio upload, asset-permission fix, DataStore check,
  live ops, or release task, even when the user does not mention Open Cloud.
card-type: game
---

# Roblox Open Cloud — Full-Access Automation Skill

The owner has provisioned a **full-access Roblox Open Cloud API key** in `.env`
(`ROBLOX_OPEN_CLOUD_API_KEY`, `ROBLOX_CREATOR_ID`, `ROBLOX_CREATOR_TYPE`) with
all Open Cloud API systems enabled. Use it proactively via
`scripts/roblox-opencloud.mjs` (and `scripts/roblox-upload.mjs` /
`scripts/roblox-release.mjs` / Studio MCP `open_cloud_invoke`) to eliminate
manual Creator Hub bottlenecks, prevent cross-account asset errors, and automate
end-to-end Roblox production.

---

## 0. Security & Safety Rules (Never Break)

1. **Never disclose or commit the API key.** Always read
   `ROBLOX_OPEN_CLOUD_API_KEY` from `.env` (gitignored) or Windows DPAPI via
   scripts. Never print, log, embed in Luau, paste into chat, or write into
   skills/cards/reports.
2. **Never spend Robux, buy ads/sponsorships, change payouts, or touch
   unrelated universes/places** without explicit user confirmation.
3. **Never bypass Studio for 3D building.** Open Cloud automates uploads,
   permissions, publishing, monetization, DataStores, cloud Luau, and live ops;
   all Roblox NPCs, maps, and animations still live 100% inside Roblox Studio
   (`roblox-npc-only`).

---

## 1. Mandatory Rule: Creator Match & Instant Experience Audio Permissions

The #1 silent bug in Roblox audio pipelines is uploading Audio under the wrong
creator ID or forgetting Experience `Use` permission — causing every `Sound` to
fail with `User is not authorized to access Asset`.

Before uploading any Audio/Decal/Model for a Universe, ALWAYS verify creator
ownership and grant Experience access immediately:

```powershell
# 1. Confirm ROBLOX_CREATOR_ID matches the target Universe owner
node scripts/roblox-opencloud.mjs whoami --universe <universeId>

# 2. Upload an audio/image/model AND auto-grant Use permission to the Universe
node scripts/roblox-opencloud.mjs upload `
  --file "assets/<game>/audio/bgm/track.mp3" `
  --type Audio `
  --name "Game_BGM_Main" `
  --universe <universeId>

# 3. Or batch-grant Experience Use permission to existing owned assets
node scripts/roblox-opencloud.mjs grant-access `
  --universe <universeId> `
  --assets "123456789,987654321"
```

- Always check `creatorMatchesUniverseOwner === true`. If false, STOP and tell
  the user with `BLOCKED:` which creator owns the Universe vs `.env` — never
  silently upload audio under a mismatched user account.
- After uploading Audio, verify `moderation` (`Approved` / `Reviewing`) and
  `permissionGranted: true`, then verify in Studio Playtest that `get_console_output`
  shows **0** `Failed to load sound` / `not authorized to access Asset` errors.

---

## 2. Maximize Every Enabled Open Cloud Capability

Pick the fastest API route instead of slow manual web clicking whenever a task
fits one of these enabled API systems (full endpoint reference in
[references/endpoints.md](references/endpoints.md)):

| Task | Enabled API System | Command / Endpoint |
| --- | --- | --- |
| Upload Audio, Decal, Model | `assets` (`asset:read/write`) | `roblox-opencloud.mjs upload --file ... --universe <uId>` |
| Share Audio/Asset with Experience | `asset-permissions` (`asset-permissions:write`) | `roblox-opencloud.mjs grant-access --universe <uId> --assets <ids>` |
| Inspect/Configure Universe (voice chat, visibility, metadata) | `universe` (`universe:read/write/publish`, `universe.place:*`) | `universe-get` / `universe-patch --mask ... --body ...` |
| Publish `.rbxl`/`.rbxlx` to Start Place or Sub-Place | `universe-places` (`universe-places:write`) | `POST /universes/v1/{uId}/places/{pId}/versions?versionType=Published` (`scripts/roblox-release.mjs`) |
| Set Experience Icon & Thumbnails | `universe-thumbnail` (`read/write`) | `POST /cloud/v2/universes/{uId}/thumbnails` / `roblox-release.mjs` |
| Inspect / Patch / Wipe / Seed DataStores | `universe-datastores` (`objects:read/create/update/delete/list`) | `datastore-list`, `datastore-get`, `datastore-set` |
| Inspect / Seed Leaderboards | `ordered-data-stores` (`entry:read/write`) | `request --endpoint /cloud/v2/universes/{uId}/ordered-data-stores/...` |
| Live MemoryStore SortedMap / Queue | `memory-stores` (`hash-map:*`, `queue:*`) | `request --endpoint /cloud/v2/universes/{uId}/memory-store/...` |
| Broadcast Live Server Events / Hotfixes | `messaging-service` (`publish`) | `messaging-publish --universe <uId> --topic <t> --message <m>` |
| Headless Cloud Luau QA / Data Migration | `luau-execution-sessions` (`read/write`) | `luau-exec --universe <uId> --place <pId> --script '<luau>'` |
| Game Passes & Dev Products (+ Regional Pricing) | `game-passes`, `developer-products` (`read/write`) | `passes-list`, `products-list`, `scripts/roblox-release.mjs monetize` |
| Badges, Localization, Events, Analytics | `legacy-badges`, `universe-localization`, `universe-events`, `universe-analytics` | `request --method ... --endpoint ...` |
| Moderation / Bans & Secret Store | `user-restrictions`, `secret-store` | `request --endpoint /cloud/v2/universes/{uId}/user-restrictions` |
| Inspect Users, Groups, Inventory, Creator Store | `users`, `groups`, `inventory`, `creator-store-products` | `request --endpoint /cloud/v2/users/{id}` |

---

## 3. When to Use CLI vs Studio MCP `open_cloud_invoke`

- **Use `node scripts/roblox-opencloud.mjs` (uses `.env` full-access key)** when:
  - Uploading local files (no MCP folder-permission prompts needed),
  - Granting `asset-permissions` (uses `asset-permissions:write` directly),
  - Running batch operations (uploading 10+ sounds/decals, auditing DataStores,
    patching universe/monetization/localization in a loop),
  - Studio MCP `open_cloud_invoke` returns `401` / scope-not-granted.
- **Use Studio MCP `open_cloud_invoke`** for quick single-call queries when
  already inside a Studio MCP flow and the needed scope is granted.
- **Note on Node path on Windows:** if `node` is not in default `PATH`, resolve
  the bundled runtime from Mr. Mak Workspace or system Node installation.

---

## 4. Verification Gate

Before finishing any Open Cloud task:
- [ ] Confirmed `whoami` creator matches target Universe owner before asset uploads.
- [ ] All uploaded Audio assets have `permissionGranted: true` for the target Universe AND pass Studio Playtest with **0** `not authorized to access Asset` errors.
- [ ] Every created/updated resource (asset ID, pass/product, DataStore key, universe setting) was read back from Roblox and recorded in the project's config + `execution-log.md`.
- [ ] Zero API keys printed in logs, scripts, or workspace reports.
