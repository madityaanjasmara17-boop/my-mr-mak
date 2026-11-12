# Release, step by step

Everything goes into `assets/<game>/`: `release.json`, `roblox-ids.json` (written by
the script), `release/` for the art. Log each step in the execution log.

## 1. API key

`ROBLOX_OPEN_CLOUD_API_KEY` (API keys button in Mr. Mak) needs, for this experience:
`game-pass:read`, `game-pass:write`, `developer-product:read`,
`developer-product:write`, `universe-places:write`, `universe:read`,
`universe:write`, `legacy-universe:manage`. Missing one: the script stops with a
`BLOCKED:` line that names it. Creating and changing keys is the user's job:
https://create.roblox.com/dashboard/credentials

## 2. Manifest and art

Take the IDs from the open Studio: `game.GameId` is the `universeId`, `game.PlaceId`
the `placeId`.

```json
{
  "universeId": 1234567890,
  "placeId": 9876543210,
  "experience": { "displayName": "Game name", "description": "What the player does, in two lines." },
  "gamePasses": [
    { "name": "VIP", "description": "Double coins, forever.", "price": 199, "image": "release/pass-vip.png" }
  ],
  "developerProducts": [
    { "name": "500 Coins", "description": "Adds 500 coins.", "price": 49, "image": "release/product-500-coins.png" }
  ]
}
```

- **Prices:** choose them yourself from what the item gives
  (`roblox-game/references/monetization-systems.md`). Say why in the GDD's Store.
- **Art through Flow** (made by you in AdFree Browser, numbered batch messages of at most 24 items each): icon
  512×512, at least 3 thumbnails 1920×1080 showing real gameplay moments, one
  512×512 icon per pass and product. Keep the subject inside the centre circle of an
  icon. No fake prices, Robux symbols or real brands, no promises the game does not
  keep. Check each image yourself and add it to `visuals.html`.
- A screenshot of the real game from Studio (`screen_capture`) is often the most
  honest thumbnail. Use it when it looks good.

## 3. The release gate: before every publish

Run in the Edit DataModel with `execute_luau`:

```luau
local CS = game:GetService("CollectionService")
for _, item in CS:GetTagged("StudioOnly") do
	item:Destroy()
end
local left = {}
for _, service in game:GetChildren() do
	pcall(function()
		for _, item in service:GetDescendants() do
			local marked = CS:HasTag(item, "StudioOnly")
			if not marked and item:IsA("LuaSourceContainer") then
				local ok, source = pcall(function() return item.Source end)
				marked = ok and source:find("STUDIO_ONLY_ADMIN_PANEL", 1, true) ~= nil
			end
			if marked then table.insert(left, item:GetFullName()) end
		end
	end)
end
return left
```

It must return an empty list. Anything else → delete those items and run it again.
The marker also finds a copy that lost its tag. Do not publish before the list is
empty.

## 4. Passes, products and regional pricing

```bash
node scripts/roblox-release.mjs monetize assets/<game>/release.json --dry-run
```

```bash
node scripts/roblox-release.mjs monetize assets/<game>/release.json
```

The second command creates or updates each item by name (running it twice makes no
duplicate), with `isForSale`, `isRegionalPricingEnabled` and
`isManagedPricingEnabled` true, then **reads each item back** and fails on anything
Roblox does not confirm. IDs land in `roblox-ids.json`.

Then in the game:

- Put the IDs in the game's config.
- **Prices on screen come from `MarketplaceService:GetProductInfoAsync`**, never a
  fixed number, or buyers in a cheaper region see the wrong price. Roblox requires
  this for regional pricing on developer products.
- A game with trading or gifting: `GetUsersPriceLevelsAsync` regulates them, because
  regional prices can go up to 70% below the default.
- `ProcessReceipt` grants first and only then returns `PurchaseGranted`.
- Playtest every purchase in Studio (test purchases cost nothing).

Regional pricing is a setting of each item, not of the whole game: a new item needs
this step again. Roblox has also re-enabled or changed this setting on its own
before, so `status` is run again at the end.

If Roblox rejects the regional fields (`InvalidRegionalPricing`,
`InvalidManagedPricing`), set them in Creator Hub: Creations → the game →
Monetization → Passes or Developer Products → select → Enable Managed Pricing. Then
run `status` to confirm.

## 5. Publish

First the release gate (§3). Then either route, and **check the new version in
Creator Hub → the place → Version History**:

| Route | When | How |
| --- | --- | --- |
| **Studio** | Default. Required when the place has SurfaceAppearance, EditableMesh, EditableImage, PartOperation or BaseWrap, which Open Cloud publishing does not update | File → Publish to Roblox (Alt+P) in the Studio window |
| **Open Cloud** | The whole game builds from source, or you have a saved file | `node scripts/roblox-release.mjs publish assets/<game>/release.json --file <place.rbxlx>` |

- Prefer `.rbxlx`: the script scans it and refuses one holding the panel. A `.rbxl`
  is compressed and needs `--strip-verified`, only after §3 returned an empty list.
- A 409 usually means Team Create is on: use the Studio route.
- An identical file makes no new version. That is not an error.

## 6. The page and going public

```bash
node scripts/roblox-release.mjs experience assets/<game>/release.json
```

In Creator Hub (the signed-in AdFree Browser, adfree-live tools), Creations → the game:

1. **Icon and thumbnails:** upload the art. There is no verified Open Cloud route, so
   this is the browser's job. Remove the default thumbnail.
2. **Genre, devices, max players:** from the GDD.
3. **Maturity & Compliance questionnaire:** answer from what is really in the game
   and list your answers in the log. Never guess in the game's favour.
4. **Public:**

```bash
node scripts/roblox-release.mjs public assets/<game>/release.json
```

The script reads `visibility` back. If it refuses, or it is not `PUBLIC`, use the
Public switch in Creator Hub. An ineligible game: finish what Roblox lists, then try
again.

## 7. Done means all of these pass

```bash
node scripts/roblox-release.mjs status assets/<game>/release.json
```

| Check | How |
| --- | --- |
| Every pass and product for sale, right price, `RegionalPricing` on | `status` exits 0, no problems listed |
| `visibility` is `PUBLIC` | `status` |
| New version is live, and the gate returned 0 for it | Version History, log |
| Joining lands in play, nothing to click | Play in Studio, doing nothing |
| New player gets the whole tutorial, returning player never does | Play in Studio on keyboard and touch emulator, then rejoin |
| Every purchase grants its item | Studio playtest |
| Page: name, description, icon, every thumbnail, Store | Open the public page in the browser and look |
| Art passed moderation | Page and Creator Hub show it, no "under review" or rejection |
| Five documents, `roblox-ids.md` and log updated | Read them |

Something fails → fix it and run the check again. Keep going until all pass.
Then **reinstall the admin panel in Studio**, because the gate removed it. Saving the
place keeps working; only the next publish needs the gate again.

**A live join by a real player is not something the agent can drive.** Report that
one as not tested, and ask the user to join once and try one purchase.
