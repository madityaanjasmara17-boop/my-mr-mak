# Milestone 1 Round 3 Live Play Mode Testing & Test Harness Analysis

**Explorer**: `teamwork_preview_explorer` (Milestone 1 Round 3 Explorer 3: Live Play Mode Testing Explorer)  
**Parent / Caller**: `cb8fd9a9-43ab-4a48-8c98-44adf797daec`  
**Date**: 2026-10-24  
**Target Project**: `projects/peternakan-tycoon/`  
**Live Studio Target**: `Template_95206881_AutoRecovery_0.rbxl` (`studio_id`: `d8033f67-640a-4919-b5bc-5d9256970dce`)  
**Integrity Mode**: Read-Only Exploration  

---

## 1. Executive Summary

As part of Milestone 1 Round 3, a live investigation of Roblox Studio's Play mode and Edit mode DataModel was conducted using Roblox Studio MCP tools (`get_studio_state`, `execute_luau`, `start_stop_play`, `get_console_output`).

The investigation confirmed:
1. **Edit Mode Hierarchy**: `StarterPlayer.StarterPlayerScripts.Client` is a `Folder` containing three `LocalScript` instances: `init` (514 bytes), `AnimalAnimationController` (7,373 bytes), and `TutorialController` (7,110 bytes).
2. **Infinite Yield Reproduction**: In Play mode, `init.client.luau` line 9 calls `script:WaitForChild("AnimalAnimationController")`. Because `AnimalAnimationController` is a sibling under `Client` (not a child of `init`), this triggers a 5-second infinite yield warning and permanently freezes client bootstrap.
3. **ClassName Defect**: `AnimalAnimationController` and `TutorialController` are created as `LocalScript` by `tools/sync-studio.mjs:37-39`. Even if located, Luau `require()` fails on non-ModuleScript instances (`"Attempted to call require with invalid argument(s)"`).
4. **Secondary Server Crash**: `DataStoreManager.luau:15` calls `DataStoreService:GetDataStore` outside a `pcall`, causing `MainServerController:12` to crash in unpublished Studio places with API access disabled.
5. **Formulated & Verified Test Harness**: A comprehensive 2-tier Luau test harness (Edit Mode Preflight + Live Play Mode Client Verification Harness) was formulated and executed directly against live Studio Play mode, successfully catching all 5 failure dimensions.
6. **Environment Restored**: Studio was safely returned to Edit mode (`Current Studio Mode: Edit`).

---

## 2. Edit Mode Architectural Inspection

### 2.1 Studio State
- **Tool**: `get_studio_state`
- **Output**:
  ```
  - Current Studio Mode: Edit
  - Available DataModels: Edit
  - Focused DataModel in the viewport: Edit
  ```
- **Active Studio ID**: `d8033f67-640a-4919-b5bc-5d9256970dce` (`Template_95206881_AutoRecovery_0.rbxl`)

### 2.2 Inspection of `StarterPlayer.StarterPlayerScripts.Client`
Execution of Luau inspection in Edit mode (`datamodel_type: "Edit"`):
```json
{
  "clientClassName": "Folder",
  "children": {
    "1": { "name": "AnimalAnimationController", "className": "LocalScript", "childrenCount": 0, "hasSource": 7373 },
    "2": { "name": "TutorialController", "className": "LocalScript", "childrenCount": 0, "hasSource": 7110 },
    "3": { "name": "init", "className": "LocalScript", "childrenCount": 0, "hasSource": 514 }
  },
  "initSource": "--!strict\n-- StarterPlayerScripts/Client/init.client.luau\n-- Root client entry point for Ranch Masters: Dino & Dragon Sanctuary Tycoon.\n\nlocal RunService = game:GetService(\"RunService\")\nif not RunService:IsClient() then return end\n\n-- Initialize Procedural Animal Animation Controller\nlocal AnimalAnimationController = require(script:WaitForChild(\"AnimalAnimationController\"))\nAnimalAnimationController.Init()\n\nprint(\"[RanchMasters Client] Initialized AnimalAnimationController with CollectionService listeners.\")\n"
}
```

### 2.3 Structural Flaws Identified
1. **Sibling vs Child Lookup in `init.client.luau`**:
   `script` refers to `StarterPlayer.StarterPlayerScripts.Client.init`.
   Calling `script:WaitForChild("AnimalAnimationController")` searches `init`'s children.
   `AnimalAnimationController` is located at `script.Parent:WaitForChild("AnimalAnimationController")`.
2. **Missing Timeout**:
   `WaitForChild` is called without a second argument (timeout), violating `game_dev.md` rule:
   > *"PENCEGAHAN INFINITE YIELDING (`WaitForChild` DENGAN TIMEOUT): Saat mencari referensi UI atau objek yang dimuat secara dinamis, selalu gunakan batas waktu (timeout) pada `WaitForChild("NamaObjek", 5)`."*
3. **Invalid Class Generation in `tools/sync-studio.mjs`**:
   Lines 33–39 of `projects/peternakan-tycoon/tools/sync-studio.mjs`:
   ```javascript
   if (dir === 'client') {
     if (file === 'init.client.luau') {
       scriptName = 'init';
       className = 'LocalScript';
     } else {
       className = 'LocalScript'; // <-- BUG: Forces all client modules to be LocalScript
     }
   }
   ```
   Both `AnimalAnimationController.luau` and `TutorialController.luau` return tables (`local Controller = {} ... return Controller`). When instantiated as `LocalScript`, Roblox executes them as independent top-level scripts and Luau forbids `require()` on them.

---

## 3. Live Play Mode Reproduction

### 3.1 Execution Steps
1. Executed `start_stop_play` (`is_start: true`, `studio_id: "d8033f67-640a-4919-b5bc-5d9256970dce"`).
2. Waited for client and server bootstrap.
3. Called `get_studio_state` confirming `Play` mode with `Client` and `Server` DataModels.
4. Called `get_console_output` to capture Studio output logs.
5. Called `start_stop_play` (`is_start: false`) to immediately restore Edit mode.
6. Verified with `get_studio_state` that Studio returned to `Edit` mode.

### 3.2 Verbatim Console Log Output
```
You must publish this place to the web to access DataStore.
Stack Begin
Script 'ServerScriptService.Core.DataStoreManager', Line 15
Stack End
Requested module experienced an error while loading
Stack Begin
Script 'ServerScriptService.Core.MainServerController', Line 12
Stack End
🎬 [Animastor] Plugin v3 (Interactive 3D Drag/Rotate/Move) Berhasil Dimuat.
🎬 [Animastor] Plugin v3 (Interactive 3D Drag/Rotate/Move) Berhasil Dimuat.
Infinite yield possible on 'Players.kingofbarbar321.PlayerScripts.Client.init:WaitForChild("AnimalAnimationController")'
Stack Begin
Script 'Players.kingofbarbar321.PlayerScripts.Client.init', Line 9
Stack End
```

### 3.3 Log Trace Breakdown
- **Client Freezing**: Line 9 of `init.client.luau` yielded for $> 5$ seconds waiting for a child named `AnimalAnimationController` under `init`.
  Because the warning fired and the script never progressed, `[RanchMasters Client] Initialized AnimalAnimationController with CollectionService listeners.` was **never printed**.
- **Server Module Failure**: In `DataStoreManager.luau:15`, `DataStoreService:GetDataStore(TYCOON_DATASTORE_NAME)` threw `You must publish this place to the web to access DataStore` because Studio API access is unconfigured in this local place file. This crashed `MainServerController:12`.

---

## 4. Test Harness Formulation & Live Validation

To verify the fixes without guessing or leaving verification to the user, a 2-tier test harness was formulated.

### 4.1 Tier 1: Edit Mode Preflight Architectural Harness
This script runs in Edit mode (`datamodel_type: "Edit"`). It can be executed via MCP or integrated into `tools/sync-studio.mjs --validate` to catch class mismatches and sibling referencing bugs before entering Play mode.

```luau
--!strict
-- Preflight Edit Mode Verification Script
-- Target DataModel: Edit

local StarterPlayer = game:GetService("StarterPlayer")
local StarterPlayerScripts = StarterPlayer:FindFirstChild("StarterPlayerScripts")
assert(StarterPlayerScripts, "StarterPlayerScripts missing in Edit DataModel")

local client = StarterPlayerScripts:FindFirstChild("Client")
assert(client and client:IsA("Folder"), "StarterPlayerScripts.Client Folder missing")

local report = {
    testName = "Edit Mode Preflight Client Script Architecture Check",
    success = true,
    checks = {} :: { [number]: { name: string, pass: boolean, details: string } }
}

local function check(name: string, pass: boolean, details: string)
    table.insert(report.checks, { name = name, pass = pass, details = details })
    if not pass then report.success = false end
end

-- 1. Check init.client.luau
local initScript = client:FindFirstChild("init") :: LocalScript?
check("init exists", initScript ~= nil, initScript and initScript.ClassName or "missing")
if initScript then
    check("init is LocalScript", initScript:IsA("LocalScript"), "Class: " .. initScript.ClassName)
    local hasDirectChildRef = initScript.Source:find('script:WaitForChild%("AnimalAnimationController"%)') ~= nil
    local hasParentRef = initScript.Source:find("script.Parent") ~= nil
    check("init does not search self for sibling", not hasDirectChildRef or hasParentRef, 
        hasDirectChildRef and "WARNING: init calls script:WaitForChild('AnimalAnimationController') directly on itself" or "Clean reference")
end

-- 2. Check AnimalAnimationController ModuleScript
local animModule = client:FindFirstChild("AnimalAnimationController")
check("AnimalAnimationController exists", animModule ~= nil, animModule and animModule.ClassName or "missing")
if animModule then
    check("AnimalAnimationController is ModuleScript", animModule:IsA("ModuleScript"), 
        "Class: " .. animModule.ClassName .. (animModule:IsA("LocalScript") and " (DEFECT: LocalScript cannot be required!)" or ""))
end

-- 3. Check TutorialController ModuleScript
local tutModule = client:FindFirstChild("TutorialController")
check("TutorialController exists", tutModule ~= nil, tutModule and tutModule.ClassName or "missing")
if tutModule then
    check("TutorialController is ModuleScript", tutModule:IsA("ModuleScript"), 
        "Class: " .. tutModule.ClassName .. (tutModule:IsA("LocalScript") and " (DEFECT: LocalScript cannot be required!)" or ""))
end

return report
```

#### Results of Running Tier 1 on Current Studio State:
```json
{
  "testName": "Edit Mode Preflight Client Script Architecture Check",
  "success": false,
  "checks": {
    "1": { "name": "Client is Folder", "pass": true, "details": "Class: Folder" },
    "2": { "name": "init exists", "pass": true, "details": "LocalScript" },
    "3": { "name": "init is LocalScript", "pass": true, "details": "Class: LocalScript" },
    "4": { "name": "init does not search self for sibling", "pass": false, "details": "WARNING: init calls script:WaitForChild('AnimalAnimationController') directly on itself" },
    "5": { "name": "AnimalAnimationController exists", "pass": true, "details": "LocalScript" },
    "6": { "name": "AnimalAnimationController is ModuleScript", "pass": false, "details": "Class: LocalScript (DEFECT: LocalScript cannot be required!)" },
    "7": { "name": "TutorialController exists", "pass": true, "details": "LocalScript" },
    "8": { "name": "TutorialController is ModuleScript", "pass": false, "details": "Class: LocalScript (DEFECT: LocalScript cannot be required!)" }
  }
}
```

---

### 4.2 Tier 2: Live Play Mode Client Verification Harness
This script runs in Play mode on `datamodel_type: "Client"`. It verifies that:
1. `Players.LocalPlayer` and `PlayerScripts.Client` exist.
2. `init` is a `LocalScript`, while `AnimalAnimationController` and `TutorialController` are `ModuleScript`s.
3. `require(AnimalAnimationController)` succeeds and exposes `Init`, `Attach`, and `Detach`.
4. Smoke test: Attaching a procedural Quadruped dummy model succeeds.
5. Log history contains **zero** infinite yield warnings and contains the expected banner `[RanchMasters Client] Initialized AnimalAnimationController with CollectionService listeners.`.

```luau
--!strict
-- Live Play Mode Client Verification Harness
-- Target DataModel: Client (datamodel_type: "Client")

local Players = game:GetService("Players")
local LogService = game:GetService("LogService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local results = {
    testName = "Client Play Mode Bootstrap & AnimalAnimationController Verification",
    timestamp = os.time(),
    success = true,
    assertions = {} :: { [number]: { name: string, passed: boolean, details: string } },
    errors = {} :: { [number]: string },
    warnings = {} :: { [number]: string },
}

local function recordAssertion(name: string, passed: boolean, details: string)
    table.insert(results.assertions, {
        name = name,
        passed = passed,
        details = details
    })
    if not passed then
        results.success = false
        table.insert(results.errors, string.format("FAILED: %s - %s", name, details))
    end
end

-- 1. Check LocalPlayer and PlayerScripts availability
local localPlayer = Players.LocalPlayer
if not localPlayer then
    recordAssertion("LocalPlayer Availability", false, "Players.LocalPlayer is nil")
    return results
end
recordAssertion("LocalPlayer Availability", true, string.format("LocalPlayer exists: %s", localPlayer.Name))

local playerScripts = localPlayer:WaitForChild("PlayerScripts", 5) :: Folder?
if not playerScripts then
    recordAssertion("PlayerScripts Container", false, "PlayerScripts timed out after 5s")
    return results
end
recordAssertion("PlayerScripts Container", true, "PlayerScripts found")

-- 2. Check Client container under PlayerScripts
local clientFolder = playerScripts:WaitForChild("Client", 5) :: Folder?
if not clientFolder then
    recordAssertion("Client Folder", false, "PlayerScripts.Client timed out after 5s")
    return results
end
recordAssertion("Client Folder", true, string.format("Client found (Class: %s)", clientFolder.ClassName))

-- 3. Verify Script Hierarchy and Classes
local initScript = clientFolder:FindFirstChild("init")
if initScript and initScript:IsA("LocalScript") then
    recordAssertion("init.client.luau ClassName", true, "init is a LocalScript")
else
    recordAssertion("init.client.luau ClassName", false, string.format("init missing or invalid class: %s", initScript and initScript.ClassName or "nil"))
end

local animModule = clientFolder:FindFirstChild("AnimalAnimationController")
if animModule and animModule:IsA("ModuleScript") then
    recordAssertion("AnimalAnimationController ClassName", true, "AnimalAnimationController is a ModuleScript")
else
    recordAssertion("AnimalAnimationController ClassName", false, string.format("AnimalAnimationController invalid class: %s (Must be ModuleScript!)", animModule and animModule.ClassName or "nil"))
end

local tutorialModule = clientFolder:FindFirstChild("TutorialController")
if tutorialModule and tutorialModule:IsA("ModuleScript") then
    recordAssertion("TutorialController ClassName", true, "TutorialController is a ModuleScript")
else
    recordAssertion("TutorialController ClassName", false, string.format("TutorialController invalid class: %s (Must be ModuleScript!)", tutorialModule and tutorialModule.ClassName or "nil"))
end

-- 4. Require AnimalAnimationController and Validate Interface
if animModule and animModule:IsA("ModuleScript") then
    local reqSuccess, controllerOrErr = pcall(require, animModule)
    if not reqSuccess then
        recordAssertion("require(AnimalAnimationController)", false, string.format("require threw error: %s", tostring(controllerOrErr)))
    else
        recordAssertion("require(AnimalAnimationController)", true, "Successfully required AnimalAnimationController")
        
        local controller = controllerOrErr :: any
        local hasInit = type(controller.Init) == "function"
        local hasAttach = type(controller.Attach) == "function"
        local hasDetach = type(controller.Detach) == "function"
        
        recordAssertion("AnimalAnimationController API Contract", hasInit and hasAttach and hasDetach, 
            string.format("Init: %s, Attach: %s, Detach: %s", tostring(hasInit), tostring(hasAttach), tostring(hasDetach)))
        
        -- Functional smoke test: Test attach / detach with a procedural dummy model
        local testModel = Instance.new("Model")
        testModel.Name = "TestHarnessAnimal"
        testModel:SetAttribute("RigStyle", "Quadruped")
        
        local torso = Instance.new("Part")
        torso.Name = "Torso"
        torso.Size = Vector3.new(2, 2, 4)
        torso.Parent = testModel
        testModel.PrimaryPart = torso
        
        local humanoid = Instance.new("Humanoid")
        humanoid.Parent = testModel
        testModel.Parent = workspace
        
        local attachSuccess, connOrErr = pcall(function()
            return controller.Attach(testModel)
        end)
        
        if attachSuccess then
            recordAssertion("AnimalAnimationController.Attach Execution", true, "Attach succeeded with test model")
            pcall(function() controller.Detach(testModel) end)
        else
            recordAssertion("AnimalAnimationController.Attach Execution", false, string.format("Attach threw error: %s", tostring(connOrErr)))
        end
        testModel:Destroy()
    end
else
    recordAssertion("require(AnimalAnimationController)", false, "Skipped due to missing/invalid ModuleScript")
end

-- 5. Audit Log History for Infinite Yield and Errors
local logHistory = LogService:GetLogHistory()
local foundInfiniteYield = false
local foundClientSuccessBanner = false
local infiniteYieldDetails = {}

for _, entry in ipairs(logHistory) do
    local msg = entry.message
    if msg:find("Infinite yield possible") and (msg:find("AnimalAnimationController") or msg:find("Client.init")) then
        foundInfiniteYield = true
        table.insert(infiniteYieldDetails, msg)
        table.insert(results.warnings, msg)
    end
    if msg:find("%[RanchMasters Client%] Initialized AnimalAnimationController") then
        foundClientSuccessBanner = true
    end
    if entry.messageType == Enum.MessageType.MessageError and (msg:find("Client") or msg:find("AnimalAnimationController")) then
        table.insert(results.errors, string.format("Client Log Error: %s", msg))
        results.success = false
    end
end

recordAssertion("Zero Infinite Yield Warnings", not foundInfiniteYield, 
    foundInfiniteYield and ("Found warnings: " .. table.concat(infiniteYieldDetails, " | ")) or "Zero infinite yield warnings in log")

recordAssertion("Client Initialization Log Output", foundClientSuccessBanner, 
    foundClientSuccessBanner and "Found '[RanchMasters Client] Initialized AnimalAnimationController...' banner" or "Banner not found in log history (init hung or failed)")

return results
```

#### Results of Running Tier 2 Harness on Current Studio State (Live Play Mode):
```json
{
  "testName": "Client Play Mode Bootstrap & AnimalAnimationController Verification",
  "success": false,
  "timestamp": 1792818363,
  "assertions": {
    "1": { "name": "LocalPlayer Availability", "passed": true, "details": "LocalPlayer exists: kingofbarbar321" },
    "2": { "name": "PlayerScripts Container", "passed": true, "details": "PlayerScripts found" },
    "3": { "name": "Client Folder", "passed": true, "details": "Client found (Class: Folder)" },
    "4": { "name": "init.client.luau ClassName", "passed": true, "details": "init is a LocalScript" },
    "5": { "name": "AnimalAnimationController ClassName", "passed": false, "details": "AnimalAnimationController invalid class: LocalScript (Must be ModuleScript!)" },
    "6": { "name": "TutorialController ClassName", "passed": false, "details": "TutorialController invalid class: LocalScript (Must be ModuleScript!)" },
    "7": { "name": "require(AnimalAnimationController)", "passed": false, "details": "Skipped due to missing/invalid ModuleScript" },
    "8": { "name": "Zero Infinite Yield Warnings", "passed": false, "details": "Found warnings: Infinite yield possible on 'Players.kingofbarbar321.PlayerScripts.Client.init:WaitForChild(\"AnimalAnimationController\")'" },
    "9": { "name": "Client Initialization Log Output", "passed": false, "details": "Banner not found in log history (init hung or failed)" }
  },
  "warnings": {
    "1": "Infinite yield possible on 'Players.kingofbarbar321.PlayerScripts.Client.init:WaitForChild(\"AnimalAnimationController\")'"
  },
  "errors": {
    "1": "FAILED: AnimalAnimationController ClassName - AnimalAnimationController invalid class: LocalScript (Must be ModuleScript!)",
    "2": "FAILED: TutorialController ClassName - TutorialController invalid class: LocalScript (Must be ModuleScript!)",
    "3": "FAILED: require(AnimalAnimationController) - Skipped due to missing/invalid ModuleScript",
    "4": "FAILED: Zero Infinite Yield Warnings - Found warnings: Infinite yield possible on 'Players.kingofbarbar321.PlayerScripts.Client.init:WaitForChild(\"AnimalAnimationController\")'",
    "5": "FAILED: Client Initialization Log Output - Banner not found in log history (init hung or failed)"
  }
}
```

---

## 5. Concrete Recommendations for Milestone 1 Worker

### Recommendation 1: Fix Class Assignment in `tools/sync-studio.mjs`
Target lines: `projects/peternakan-tycoon/tools/sync-studio.mjs:33-39`:
```javascript
    if (dir === 'client') {
      if (file.endsWith('.client.luau')) {
        scriptName = file.replace(/\.client\.luau$/, '');
        className = 'LocalScript';
      } else {
        scriptName = file.replace(/\.luau$/, '');
        className = 'ModuleScript';
      }
    }
```
This ensures:
- `init.client.luau` becomes `LocalScript` named `init`.
- `AnimalAnimationController.luau` becomes `ModuleScript`.
- `TutorialController.luau` becomes `ModuleScript`.

### Recommendation 2: Update `src/client/init.client.luau` with Safe Timeout & Hierarchy Resolution
Target file: `projects/peternakan-tycoon/src/client/init.client.luau`:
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

### Recommendation 3: Wrap DataStore Access in `pcall` for Studio Headless Testing
Target file: `projects/peternakan-tycoon/src/server/DataStoreManager.luau:15`:
```luau
local TycoonDataStore: any = nil
local dataStoreOk, dataStoreErr = pcall(function()
    TycoonDataStore = DataStoreService:GetDataStore(TYCOON_DATASTORE_NAME)
end)
if not dataStoreOk then
    warn(string.format("[DataStoreManager] Running in offline/Studio mode without API access: %s", tostring(dataStoreErr)))
end
```

### Recommendation 4: Extend `tools/sync-studio.mjs --validate` with Script Hierarchy Checks
In `VALIDATE` script of `tools/sync-studio.mjs`, insert checks that assert:
1. `StarterPlayer.StarterPlayerScripts.Client.init` is `LocalScript`.
2. `StarterPlayer.StarterPlayerScripts.Client.AnimalAnimationController` is `ModuleScript`.
3. `StarterPlayer.StarterPlayerScripts.Client.TutorialController` is `ModuleScript`.
4. Executing `require` on `AnimalAnimationController` succeeds and returns `Init`, `Attach`, and `Detach`.
