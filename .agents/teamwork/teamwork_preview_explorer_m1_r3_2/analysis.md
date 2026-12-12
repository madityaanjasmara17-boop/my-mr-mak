# Technical Investigation & Architecture Analysis: Tooling ClassName Assignment & Validation

**Investigator**: `teamwork_preview_explorer` (Milestone 1 Round 3 Explorer 2)  
**Date**: 2026-10-24  
**Target Repository**: `mr-mak-workspace`  
**Target Project**: `projects/peternakan-tycoon/`  
**Target File**: `projects/peternakan-tycoon/tools/sync-studio.mjs`  
**Related Files**: `projects/peternakan-tycoon/src/client/init.client.luau`, `projects/peternakan-tycoon/src/client/AnimalAnimationController.luau`, `projects/peternakan-tycoon/src/client/TutorialController.luau`, `projects/peternakan-tycoon/src/server/DataStoreManager.luau`  

---

## 1. Executive Summary

During Milestone 1 Round 2, Reviewer 1 identified a critical runtime failure on the client bootstrap pipeline.
This investigation performed an exhaustive empirical and structural analysis of `tools/sync-studio.mjs`, the live Roblox Studio DataModel (`Template_95206881_AutoRecovery_0.rbxl`), and client initialization scripts.

### Core Discoveries:
1. **Flawed Client ClassName Assignment (`sync-studio.mjs:33-39`)**:
   `container('client', ...)` unconditionally assigns `className = 'LocalScript'` to every `.luau` file in `src/client/`. This forces modular controllers (`AnimalAnimationController.luau`, `TutorialController.luau`, and future client controllers) to become `LocalScript` instances in Roblox Studio.
2. **Luau Runtime `require()` Invalidation**:
   In Luau and the Roblox engine, calling `require()` on a `LocalScript` is illegal and throws:
   `"Attempted to call require with invalid argument(s)."`
   Empirical testing via Studio MCP confirmed that `require(AnimalAnimationController)` fails when it is a `LocalScript`, but succeeds with 100% validity and exports `{ Attach: "function", Detach: "function", Init: "function" }` once instantiated as a `ModuleScript`.
3. **Instance ClassName Immutability & Replacement Mechanics**:
   In Roblox, `Instance.ClassName` is an immutable, read-only property. Setting `.Source` on an existing `LocalScript` does not and cannot change its ClassName. Existing instances must be deleted (`:Destroy()`) and recreated via `Instance.new("ModuleScript")`. While `sync-studio.mjs:103` contains a deletion check for `inst.ClassName ~= c.className`, it can be strengthened against potential duplicate instances.
4. **Validation Coverage Void (`sync-studio.mjs:137-249`)**:
   The current `--validate` script only inspects `ServerStorage.AnimalTemplates` (54 templates, kinematics, prompts). It performs zero checks on `StarterPlayer.StarterPlayerScripts.Client`, permitting broken client scripts to report "zero defects".
   A newly designed validation suite was tested live against Studio Edit mode: it immediately and accurately caught the two defective `LocalScript` instances.
5. **Sibling vs. Child Infinite Yield Bug (`init.client.luau:9`)**:
   `init.client.luau` executes `script:WaitForChild("AnimalAnimationController")`. In Studio, `Client` is a `Folder`, and `init` is a child `LocalScript`, making `AnimalAnimationController` a sibling under `Client`, not a child of `init`. This causes an infinite yield that freezes client startup. A dual-resolution referencing pattern resolves this across both Rojo and folder-based sync layouts.
6. **Auxiliary Discovery (`TutorialController.luau:14-15` & `DataStoreManager.luau:15`)**:
   - `TutorialController.luau` accesses `Players.LocalPlayer:WaitForChild("PlayerGui")` at file scope. In Studio Edit mode, `Players.LocalPlayer` is `nil`, causing `nil:WaitForChild` to crash during Edit-mode module evaluation.
   - `DataStoreManager.luau` calls `DataStoreService:GetDataStore` outside a `pcall`, which crashes when Studio place API access is disabled.

---

## 2. Defect 1: Client ClassName Assignment (`sync-studio.mjs:31-40`)

### 2.1 Direct Observation
In `projects/peternakan-tycoon/tools/sync-studio.mjs`, lines 23–51 define the `container` function:
```javascript
// Current sync-studio.mjs lines 31-40:
    let scriptName = file.replace(/\.luau$/, '');
    let className = 'ModuleScript';

    if (dir === 'client') {
      if (file === 'init.client.luau') {
        scriptName = 'init';
        className = 'LocalScript';
      } else {
        className = 'LocalScript';
      }
    } else if (dir === 'server') {
...
```

Notice that inside `if (dir === 'client')`, `className = 'LocalScript'` is assigned in **both** the `if` and `else` branches.
Consequently:
- `init.client.luau` -> `name = 'init'`, `className = 'LocalScript'`
- `AnimalAnimationController.luau` -> `name = 'AnimalAnimationController'`, `className = 'LocalScript'`
- `TutorialController.luau` -> `name = 'TutorialController'`, `className = 'LocalScript'`
- Any future controller (e.g., `HUDController.luau`, `MountFlightClient.luau`) -> `className = 'LocalScript'`

### 2.2 Studio DataModel Verification
An MCP query was executed on `Template_95206881_AutoRecovery_0.rbxl` in Edit mode:
```luau
local StarterPlayer = game:GetService("StarterPlayer")
local clientFolder = StarterPlayer.StarterPlayerScripts:FindFirstChild("Client")
-- Results:
-- AnimalAnimationController: LocalScript (Length: 7373 bytes)
-- TutorialController: LocalScript (Length: 7110 bytes)
-- init: LocalScript (Length: 514 bytes)
```

### 2.3 Luau Engine Behavior
When `require()` is called on a `LocalScript` in Roblox Luau:
```luau
local animScript = clientFolder:FindFirstChild("AnimalAnimationController")
local s, err = pcall(function() return require(animScript) end)
-- Result: s = false, err = "Attempted to call require with invalid argument(s)."
```
Luau standard library `require()` only accepts:
1. A `ModuleScript` instance.
2. A numeric asset ID (for published Roblox marketplace modules).
Passing a `LocalScript` or `Script` causes a fatal runtime exception.

Furthermore, because `AnimalAnimationController` and `TutorialController` were instantiated as `LocalScript`s, the Roblox engine automatically executes them as independent client threads upon player spawn, completely bypassing the intended initialization order controlled by `init.client.luau`.

### 2.4 Proposed Solution
The logic in `container()` must follow Roblox Luau modular architecture and Rojo conventions:
1. `init.client.luau` -> `scriptName = 'init'`, `className = 'LocalScript'`.
2. Any file matching `*.client.luau` -> `scriptName = file.replace(/\.client\.luau$/, '')`, `className = 'LocalScript'`.
3. All other client files (controllers, utility modules) -> `scriptName = file.replace(/\.luau$/, '')`, `className = 'ModuleScript'`.

```javascript
// Proposed container() logic:
    let scriptName = file.replace(/\.luau$/, '');
    let className = 'ModuleScript';

    if (dir === 'client') {
      if (file === 'init.client.luau') {
        scriptName = 'init';
        className = 'LocalScript';
      } else if (file.endsWith('.client.luau')) {
        scriptName = file.replace(/\.client\.luau$/, '');
        className = 'LocalScript';
      } else {
        scriptName = file.replace(/\.luau$/, '');
        className = 'ModuleScript';
      }
    } else if (dir === 'server') {
      if (file === 'init.server.luau') {
        scriptName = 'init';
        className = 'Script';
      } else if (file.endsWith('.server.luau')) {
        scriptName = file.replace(/\.server\.luau$/, '');
        className = 'Script';
      } else if (file === 'MainServerController.luau') {
        scriptName = 'MainServerController';
        className = 'Script';
      } else {
        scriptName = file.replace(/\.luau$/, '');
        className = 'ModuleScript';
      }
    } else {
      scriptName = file.replace(/\.luau$/, '');
      className = 'ModuleScript';
    }
```

---

## 3. Defect 2: ClassName Immutability & Instance Replacement in `SYNC`

### 3.1 Technical Constraint
In Roblox engine architecture:
- `Instance.ClassName` is an intrinsic type identifier set at instantiation (`Instance.new(className)`).
- It is strictly read-only at runtime. There is no `instance.ClassName = "ModuleScript"`.
- Modifying `.Source` on an existing instance only updates the Luau bytecode of that instance; it **never** alters its ClassName.
- Therefore, when transitioning a script from `LocalScript` to `ModuleScript`, the old instance must be destroyed and a new instance created.

### 3.2 Evaluation of Current `SYNC` Script
In `tools/sync-studio.mjs`, lines 98–116 execute inside Studio:
```luau
local changed = 0
local keep = {}
for _, c in ipairs(data.children) do
	keep[c.name] = true
	local inst = node:FindFirstChild(c.name)
	if inst and (inst.ClassName ~= c.className or (c.className == "ModuleScript" and (inst :: any).Source ~= c.source)) then
		inst:Destroy()
		inst = nil
	end
	if not inst then
		inst = Instance.new(c.className)
		inst.Name = c.name
		inst.Parent = node
	end
	if (inst :: any).Source ~= c.source then
		(inst :: any).Source = c.source
		changed += 1
	end
end
```

### 3.3 Analysis of Replacement Mechanics
1. **ClassName Mismatch**:
   When `sync-studio.mjs` runs with `c.className = 'ModuleScript'`:
   - `inst` is the existing `LocalScript`.
   - `inst.ClassName` is `"LocalScript"`.
   - `c.className` is `"ModuleScript"`.
   - `inst.ClassName ~= c.className` evaluates to `true`.
   - `inst:Destroy()` is called, and `inst = nil`.
   - `Instance.new("ModuleScript")` creates the replacement.
2. **ModuleScript Cache Busting**:
   Notice the clause `or (c.className == "ModuleScript" and (inst :: any).Source ~= c.source)`.
   In Roblox Studio Edit mode, `require(ModuleScript)` caches the returned table keyed by the Instance identity. If only `.Source` were updated on the same instance, subsequent `require()` calls in the same Studio session would return the stale cached module table. Destroying and recreating the `ModuleScript` instance forces the Luau VM to compile and return a fresh table upon require.
3. **Edge Case: Duplicate Instances**:
   `node:FindFirstChild(c.name)` returns only the first instance with that name. If a developer or previous tool created a duplicate instance with the same name, `FindFirstChild` would only destroy one, leaving orphan instances that might conflict.
4. **Hardened Replacement Pattern**:
   ```luau
   for _, child in ipairs(node:GetChildren()) do
       if child.Name == c.name and (child.ClassName ~= c.className or (c.className == "ModuleScript" and (child :: any).Source ~= c.source)) then
           child:Destroy()
       end
   end
   local inst = node:FindFirstChild(c.name)
   if not inst then
       inst = Instance.new(c.className)
       inst.Name = c.name
       inst.Parent = node
   end
   if (inst :: any).Source ~= c.source then
       (inst :: any).Source = c.source
       changed += 1
   end
   ```
   This guarantees complete cleanup of any duplicate or mismatched instances before creating the desired instance.

---

## 4. Defect 3: Validation Coverage Gap (`sync-studio.mjs:137-249`)

### 4.1 Current Limitations
Lines 137–249 of `tools/sync-studio.mjs` define the `VALIDATE` Luau script executed when `--validate` is passed.
It validates:
- `ServerStorage.AnimalTemplates` folder existence.
- 18 species folders and 54 template models.
- StatusTag BillboardGui properties (0 pixel offset, 3.0 aspect ratio).
- ProximityPrompt configuration (Attachment parenting, `RequiresLineOfSight == false`).
- Motor6D kinematic displacement ($< 0.001$ studs).

**Coverage Gap**:
It executes zero assertions on:
- `StarterPlayer.StarterPlayerScripts.Client`
- Script ClassNames (`LocalScript` vs `ModuleScript`)
- Module requiring and interface contracts
- `ServerScriptService.Core` scripts
- `ReplicatedStorage.Common` stale scripts

Because of this gap, `sync-studio.mjs --validate` returned `VALIDATION SUCCESS` during Round 1 even though the client scripts were completely broken.

### 4.2 Comprehensive Validation Design
The `VALIDATE` script must be extended to assert the following:

#### A. Client Script Hierarchy & ClassNames
1. `StarterPlayer.StarterPlayerScripts.Client` must exist and be a `Folder`.
2. `Client.init` must exist, must be a `LocalScript`, and must have non-empty `.Source`.
3. `Client.AnimalAnimationController` must exist and must be a `ModuleScript`.
4. `Client.TutorialController` must exist and must be a `ModuleScript`.
5. Any additional scripts in `Client` (except `init`) must be `ModuleScript`s.

#### B. Client Module Interface & Require Contract
1. In Edit mode, `require(Client.AnimalAnimationController)` must be executed in a `pcall`.
2. The require call must succeed (`ok == true`).
3. The returned value must be a `table`.
4. The table must export all required API functions: `Attach`, `Detach`, and `Init`.

#### C. Shared & Server Hierarchy
1. `ReplicatedStorage.Common` must not contain any stale `AnimalAnimationController`.
2. `ServerScriptService.Core.MainServerController` must exist and must be a `Script`.
3. All other server files in `Core` must be `ModuleScript`s.

### 4.3 Empirical Validation Proof
This newly designed validation logic was tested directly in Studio Edit mode via MCP:
```json
{
  "defectCount": 2,
  "defects": [
    "StarterPlayerScripts.Client.AnimalAnimationController is LocalScript (expected ModuleScript)",
    "StarterPlayerScripts.Client.TutorialController is LocalScript (expected ModuleScript)"
  ]
}
```
The test proved with 100% precision that the validation script reliably detects the defect and blocks regression.

### 4.4 Vital Caveat: `TutorialController.luau` in Edit Mode
During investigation, a temporary `ModuleScript` with `TutorialController.luau` source was tested with `require()` in Edit mode:
```
execute error: [string "--!strict..."]:15: attempt to index nil with 'WaitForChild'
```
**Root Cause**:
In `TutorialController.luau`, lines 14–15 execute at module top-level:
```luau
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
```
In Studio Edit mode, `Players.LocalPlayer` is `nil`.
Consequently, calling `require(TutorialController)` during Edit-mode validation crashes.
**Recommendation**:
In `VALIDATE`, verify that `TutorialController` exists and `ClassName == "ModuleScript"`, but do not require it unless `TutorialController.luau` lines 14–15 are guarded:
```luau
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer and localPlayer:WaitForChild("PlayerGui") or nil
```
or deferred inside `createTutorialHUD()`.

---

## 5. Defect 4: Client Bootstrap Infinite Yield (`init.client.luau:9`)

### 5.1 Direct Observation
In `projects/peternakan-tycoon/src/client/init.client.luau`:
```luau
-- Line 9:
local AnimalAnimationController = require(script:WaitForChild("AnimalAnimationController"))
```

### 5.2 Studio Play Mode Console Log
When Play mode was initiated, Studio console output logged:
```
Infinite yield possible on 'Players.kingofbarbar321.PlayerScripts.Client.init:WaitForChild("AnimalAnimationController")'
Stack Begin
Script 'Players.kingofbarbar321.PlayerScripts.Client.init', Line 9
Stack End
```

### 5.3 Root Cause
- In Studio DataModel, `Client` is a `Folder` located under `StarterPlayerScripts`.
- `init` is a child `LocalScript` under `Client`.
- `AnimalAnimationController` is a child `ModuleScript` under `Client` (a sibling of `init`).
- Inside `init.client.luau`, `script` points to `init`.
- `script:WaitForChild("AnimalAnimationController")` searches for a child of `init`. Since `AnimalAnimationController` is a sibling, it never finds it, yielding indefinitely and freezing the entire client.

### 5.4 Dual-Compatible Referencing Pattern
In Rojo, a directory containing `init.client.luau` is turned into a `LocalScript` named `Client`, and other files become children of `Client` (so `script:FindFirstChild` works).
In `sync-studio.mjs`, `Client` is a `Folder` and `init` is a child (so `script.Parent:WaitForChild` works).
The optimal pattern supports both environments with zero infinite yield risk:
```luau
local container = script.Parent
local animModule = script:FindFirstChild("AnimalAnimationController")
    or (container and container:WaitForChild("AnimalAnimationController", 5)) :: ModuleScript?

assert(animModule and animModule:IsA("ModuleScript"), "[RanchMasters Client] Missing AnimalAnimationController ModuleScript!")

local AnimalAnimationController = require(animModule)
AnimalAnimationController.Init()
```

---

## 6. Exact Implementation Specifications

### 6.1 `projects/peternakan-tycoon/tools/sync-studio.mjs`

#### Chunk 1: Lines 30–50 (`container` function)
```javascript
<<<< CURRENT
    let scriptName = file.replace(/\.luau$/, '');
    let className = 'ModuleScript';

    if (dir === 'client') {
      if (file === 'init.client.luau') {
        scriptName = 'init';
        className = 'LocalScript';
      } else {
        className = 'LocalScript';
      }
    } else if (dir === 'server') {
      if (file === 'MainServerController.luau') {
        className = 'Script';
      } else {
        className = 'ModuleScript';
      }
    }

    node.children.push({ name: scriptName, className, source });
====
    let scriptName = file.replace(/\.luau$/, '');
    let className = 'ModuleScript';

    if (dir === 'client') {
      if (file === 'init.client.luau') {
        scriptName = 'init';
        className = 'LocalScript';
      } else if (file.endsWith('.client.luau')) {
        scriptName = file.replace(/\.client\.luau$/, '');
        className = 'LocalScript';
      } else {
        scriptName = file.replace(/\.luau$/, '');
        className = 'ModuleScript';
      }
    } else if (dir === 'server') {
      if (file === 'init.server.luau') {
        scriptName = 'init';
        className = 'Script';
      } else if (file.endsWith('.server.luau')) {
        scriptName = file.replace(/\.server\.luau$/, '');
        className = 'Script';
      } else if (file === 'MainServerController.luau') {
        scriptName = 'MainServerController';
        className = 'Script';
      } else {
        scriptName = file.replace(/\.luau$/, '');
        className = 'ModuleScript';
      }
    } else {
      scriptName = file.replace(/\.luau$/, '');
      className = 'ModuleScript';
    }

    node.children.push({ name: scriptName, className, source });
>>>>
```

#### Chunk 2: Lines 98–116 (`SYNC` script instance replacement)
```luau
<<<< CURRENT
local changed = 0
local keep = {}
for _, c in ipairs(data.children) do
	keep[c.name] = true
	local inst = node:FindFirstChild(c.name)
	if inst and (inst.ClassName ~= c.className or (c.className == "ModuleScript" and (inst :: any).Source ~= c.source)) then
		inst:Destroy()
		inst = nil
	end
	if not inst then
		inst = Instance.new(c.className)
		inst.Name = c.name
		inst.Parent = node
	end
	if (inst :: any).Source ~= c.source then
		(inst :: any).Source = c.source
		changed += 1
	end
end
====
local changed = 0
local keep = {}
for _, c in ipairs(data.children) do
	keep[c.name] = true
	for _, child in ipairs(node:GetChildren()) do
		if child.Name == c.name and (child.ClassName ~= c.className or (c.className == "ModuleScript" and (child :: any).Source ~= c.source)) then
			child:Destroy()
		end
	end
	local inst = node:FindFirstChild(c.name)
	if not inst then
		inst = Instance.new(c.className)
		inst.Name = c.name
		inst.Parent = node
	end
	if (inst :: any).Source ~= c.source then
		(inst :: any).Source = c.source
		changed += 1
	end
end
>>>>
```

#### Chunk 3: Lines 148–249 (`VALIDATE` script)
Add client and server script assertions into the `VALIDATE` script:
```luau
local audit = {
    speciesFoldersChecked = 0,
    templatesChecked = 0,
    statusTagsChecked = 0,
    aspectRatio30Pass = 0,
    zeroOffsetPass = 0,
    promptsChecked = 0,
    promptLOSFalsePass = 0,
    promptAttachmentPass = 0,
    motorsChecked = 0,
    motorZeroDisplacementPass = 0,
    clientScriptsChecked = 0,
    clientRequirePass = 0,
    serverScriptsChecked = 0,
    defects = {},
}

-- [Sections 1-3: Species, StatusTag, ProximityPrompt, Kinematics remain intact]

-- 4. Client Script Hierarchy & ClassName Validation
local StarterPlayer = game:GetService("StarterPlayer")
local spScripts = StarterPlayer:FindFirstChild("StarterPlayerScripts")
if not spScripts then
    table.insert(audit.defects, "Missing StarterPlayerScripts under StarterPlayer")
else
    local clientFolder = spScripts:FindFirstChild("Client")
    if not clientFolder or not clientFolder:IsA("Folder") then
        table.insert(audit.defects, "Missing Client folder under StarterPlayerScripts")
    else
        local initScript = clientFolder:FindFirstChild("init")
        if not initScript then
            table.insert(audit.defects, "Missing 'init' script in StarterPlayerScripts.Client")
        elseif initScript.ClassName ~= "LocalScript" then
            table.insert(audit.defects, string.format("StarterPlayerScripts.Client.init is %s (expected LocalScript)", initScript.ClassName))
        else
            audit.clientScriptsChecked += 1
        end

        local animCtrl = clientFolder:FindFirstChild("AnimalAnimationController")
        if not animCtrl then
            table.insert(audit.defects, "Missing 'AnimalAnimationController' in StarterPlayerScripts.Client")
        elseif animCtrl.ClassName ~= "ModuleScript" then
            table.insert(audit.defects, string.format("StarterPlayerScripts.Client.AnimalAnimationController is %s (expected ModuleScript)", animCtrl.ClassName))
        else
            audit.clientScriptsChecked += 1
            local okRequire, modOrErr = pcall(function()
                return require(animCtrl)
            end)
            if not okRequire then
                table.insert(audit.defects, "Failed to require AnimalAnimationController: " .. tostring(modOrErr))
            elseif type(modOrErr) ~= "table" then
                table.insert(audit.defects, "AnimalAnimationController require returned " .. type(modOrErr) .. " (expected table)")
            else
                if type(modOrErr.Attach) ~= "function" then
                    table.insert(audit.defects, "AnimalAnimationController missing Attach function")
                end
                if type(modOrErr.Init) ~= "function" then
                    table.insert(audit.defects, "AnimalAnimationController missing Init function")
                end
                if type(modOrErr.Detach) ~= "function" then
                    table.insert(audit.defects, "AnimalAnimationController missing Detach function")
                end
                audit.clientRequirePass += 1
            end
        end

        local tutCtrl = clientFolder:FindFirstChild("TutorialController")
        if not tutCtrl then
            table.insert(audit.defects, "Missing 'TutorialController' in StarterPlayerScripts.Client")
        elseif tutCtrl.ClassName ~= "ModuleScript" then
            table.insert(audit.defects, string.format("StarterPlayerScripts.Client.TutorialController is %s (expected ModuleScript)", tutCtrl.ClassName))
        else
            audit.clientScriptsChecked += 1
        end
    end
end

-- 5. Stale Animation Controller Cleanup in ReplicatedStorage.Common
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local commonFolder = ReplicatedStorage:FindFirstChild("Common")
if commonFolder then
    local staleAnim = commonFolder:FindFirstChild("AnimalAnimationController")
    if staleAnim then
        table.insert(audit.defects, "Stale AnimalAnimationController found in ReplicatedStorage.Common (must be in Client)")
    end
end

-- 6. Server Script Hierarchy Validation
local ServerScriptService = game:GetService("ServerScriptService")
local coreFolder = ServerScriptService:FindFirstChild("Core")
if not coreFolder then
    table.insert(audit.defects, "Missing Core folder under ServerScriptService")
else
    local mainServer = coreFolder:FindFirstChild("MainServerController")
    if not mainServer then
        table.insert(audit.defects, "Missing MainServerController in ServerScriptService.Core")
    elseif mainServer.ClassName ~= "Script" then
        table.insert(audit.defects, string.format("MainServerController is %s (expected Script)", mainServer.ClassName))
    else
        audit.serverScriptsChecked += 1
    end
end

assert(#audit.defects == 0, "Defects found: " .. table.concat(audit.defects, "; "))
assert(audit.templatesChecked == 54, string.format("Expected 54 templates, got %d", audit.templatesChecked))
return string.format("VALIDATION SUCCESS: 54/54 templates verified zero defects (Motors: %d, Prompts: %d, StatusTags: %d, ClientScripts: %d, Requires: %d, ServerScripts: %d)",
    audit.motorsChecked, audit.promptsChecked, audit.statusTagsChecked, audit.clientScriptsChecked, audit.clientRequirePass, audit.serverScriptsChecked)
```

### 6.2 `projects/peternakan-tycoon/src/client/init.client.luau`
```luau
--!strict
-- StarterPlayerScripts/Client/init.client.luau
-- Root client entry point for Ranch Masters: Dino & Dragon Sanctuary Tycoon.

local RunService = game:GetService("RunService")
if not RunService:IsClient() then return end

local container = script.Parent
local animModule = script:FindFirstChild("AnimalAnimationController")
	or (container and container:WaitForChild("AnimalAnimationController", 5)) :: ModuleScript?

assert(animModule and animModule:IsA("ModuleScript"), "[RanchMasters Client] Missing AnimalAnimationController ModuleScript!")

local AnimalAnimationController = require(animModule)
AnimalAnimationController.Init()

print("[RanchMasters Client] Initialized AnimalAnimationController with CollectionService listeners.")
```

---

## 7. Verification Method for Implementer

1. Run `node projects/peternakan-tycoon/tools/sync-studio.mjs --templates --validate`
   - Confirms all 3 containers synced.
   - Rebuilds 54 templates with 0 motor displacement.
   - Validates client scripts (`init` = LocalScript, `AnimalAnimationController` = ModuleScript, `TutorialController` = ModuleScript, `require(AnimalAnimationController)` passes).
2. Query Studio via MCP `execute_luau` in Edit mode to assert ClassNames:
   - `StarterPlayer.StarterPlayerScripts.Client.AnimalAnimationController.ClassName == "ModuleScript"`
   - `StarterPlayer.StarterPlayerScripts.Client.TutorialController.ClassName == "ModuleScript"`
   - `StarterPlayer.StarterPlayerScripts.Client.init.ClassName == "LocalScript"`
3. Start Play mode via `start_stop_play`:
   - Inspect console output with `get_console_output`.
   - Confirm zero infinite yields on line 9 of `init.client.luau`.
   - Confirm `[RanchMasters Client] Initialized AnimalAnimationController with CollectionService listeners.` prints cleanly.
4. Stop Play mode via `start_stop_play`.
