# Roblox Open Cloud API Endpoint Reference

Base host: `https://apis.roblox.com`
Auth header: `x-api-key: <ROBLOX_OPEN_CLOUD_API_KEY>` (loaded from `.env` by `scripts/roblox-opencloud.mjs`).

## 1. Assets & Asset Permissions
- **Upload Asset (multipart/form-data):** `POST /assets/v1/assets`
  - Poll operation: `GET /assets/v1/operations/{operationId}`
- **Get Asset:** `GET /assets/v1/assets/{assetId}`
- **Update Asset:** `PATCH /assets/v1/assets/{assetId}?updateMask=...`
- **Grant Experience `Use` Permission (`asset-permissions:write`):**
  `PATCH /asset-permissions-api/v1/assets/permissions`
  ```json
  { "subjectType": "Universe", "subjectId": "<universeId>", "action": "Use", "requests": [{ "assetId": 123456789, "grantToDependencies": true }] }
  ```

## 2. Universes, Places & Instances
- **Get / Patch Universe:** `GET|PATCH /cloud/v2/universes/{universeId}` (`updateMask=displayName,description,voiceChatEnabled,...`)
- **Restart All Servers:** `POST /cloud/v2/universes/{universeId}:restartServers`
- **Get / Patch Place:** `GET|PATCH /cloud/v2/universes/{universeId}/places/{placeId}`
- **Publish Place Binary (`.rbxl`/`.rbxlx`):**
  `POST /universes/v1/{universeId}/places/{placeId}/versions?versionType=Published`
- **Read / Update Place Instances (Cloud):**
  `GET|PATCH /cloud/v2/universes/{universeId}/places/{placeId}/instances/{instanceId}`

## 3. DataStores, OrderedDataStores & MemoryStores
- **List DataStores:** `GET /cloud/v2/universes/{universeId}/data-stores`
- **List Entries:** `GET /cloud/v2/universes/{universeId}/data-stores/{store}/scopes/{scope}/entries`
- **Get / Patch / Delete Entry:**
  `GET|PATCH|DELETE /cloud/v2/universes/{universeId}/data-stores/{store}/scopes/{scope}/entries/{entryId}`
- **OrderedDataStores:**
  `GET|POST|PATCH|DELETE /cloud/v2/universes/{universeId}/ordered-data-stores/{store}/scopes/{scope}/entries`
- **MemoryStore SortedMap:**
  `GET|POST|PATCH|DELETE /cloud/v2/universes/{universeId}/memory-store/sorted-maps/{map}/items`
- **MemoryStore Queue:**
  `POST /cloud/v2/universes/{universeId}/memory-store/queues/{queue}/items`

## 4. Messaging, Luau Cloud Execution & Moderation
- **Publish MessagingService Topic:** `POST /cloud/v2/universes/{universeId}:publishMessage`
- **Create Luau Execution Task:**
  `POST /cloud/v2/universes/{universeId}/places/{placeId}/luau-execution-session-tasks`
  - Poll: `GET /cloud/v2/{task.path}`
- **User Restrictions (Ban / Unban):**
  `GET|PATCH /cloud/v2/universes/{universeId}/user-restrictions/{userId}`
- **Secrets:**
  `GET|POST|PATCH|DELETE /cloud/v2/universes/{universeId}/secrets`

## 5. Monetization, Badges & Social
- **Game Passes (Creator):**
  - List: `GET /game-passes/v1/universes/{universeId}/game-passes/creator`
  - Create: `POST /game-passes/v1/universes/{universeId}/game-passes`
  - Patch (price / regional pricing): `PATCH /game-passes/v1/universes/{universeId}/game-passes/{passId}`
- **Developer Products (Creator):**
  - List: `GET /developer-products/v2/universes/{universeId}/developer-products/creator`
  - Create: `POST /developer-products/v2/universes/{universeId}/developer-products`
  - Patch: `PATCH /developer-products/v2/universes/{universeId}/developer-products/{productId}`
- **Users & Inventory:**
  - `GET /cloud/v2/users/{userId}`
  - `GET /cloud/v2/users/{userId}/inventory-items`
- **Groups:**
  - `GET /cloud/v2/groups/{groupId}`
  - `GET /cloud/v2/groups/{groupId}/memberships`
- **Localization & Notifications:**
  - `GET /cloud/v2/universes/{universeId}/localization-tables/...`
  - `POST /cloud/v2/users/{userId}/notifications`
