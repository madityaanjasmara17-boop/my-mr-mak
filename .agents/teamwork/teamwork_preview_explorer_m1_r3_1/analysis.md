# Architectural Analysis: Client Bootstrap Infinite Yield & Controller Resolution

**Author**: Explorer 1 (Client Bootstrap Explorer)  
**Date**: 2026-10-24  
**Target File**: `projects/peternakan-tycoon/src/client/init.client.luau`  
**Related Components**: `projects/peternakan-tycoon/tools/sync-studio.mjs`, `default.project.json`, `StarterPlayer.StarterPlayerScripts.Client`

---

## 1. Executive Summary

During Milestone 1 Round 2 review, a critical defect was detected during Roblox Studio Play mode: the client entry point `src/client/init.client.luau` hangs indefinitely on line 9 with an `Infinite yield possible` warning, freezing client bootstrap and preventing procedural animal animations from initializing.

Physical inspection of the Roblox Studio DataModel and source code reveals two compound root causes:
1. **Hierarchy Mismatch (Sibling vs Child)**: `init.client.luau` calls `script:WaitForChild("AnimalAnimationController")`. In Studio, `Client` is instantiated as a `Folder`, making `init` and `AnimalAnimationController` siblings. `script` (which is `init`) searches only among its own children, never finding its sibling. Because `WaitForChild` lacks a timeout parameter, the engine suspends the thread indefinitely.
2. **ClassName Mismatch (`LocalScript` vs `ModuleScript`)**: `tools/sync-studio.mjs` assigned `className = 'LocalScript'` to all `.luau` files in `src/client/`. Even if `init` resolved `AnimalAnimationController`, calling `require()` on a `LocalScript` throws a fatal Luau runtime error: `"Attempted to call require with invalid argument(s)"`.

This analysis provides the exact, production-grade Luau formulation to resolve `AnimalAnimationController` cleanly across both Rojo and custom Folder synchronization layouts, with strict 5-second timeouts, class assertions, and `pcall` self-healing protections.

---

## 2. Evidence Chain & Observations

### Observation 1: Live Roblox Studio DataModel Hierarchy
Inspecting `StarterPlayer.StarterPlayerScripts` in the live Studio session (`Template_95206881_AutoRecovery_0.rbxl`, ID `d8033f67-640a-4919-b5bc-5d9256970dce`) via `execute_luau`:
```json
{
  "children": [
    {
      "children": [
        {"children": [], "name": "AnimalAnimationController", "className": "LocalScript"},
        {"children": [], "name": "TutorialController", "className": "LocalScript"},
        {"children": [], "name": "init", "className": "LocalScript"}
      ],
      "name": "Client",
      "className": "Folder"
    }
  ],
  "name": "StarterPlayerScripts",
  "className": "StarterPlayerScripts"
}
```
- `Client` is an `Instance` of class `Folder`.
- `init`, `AnimalAnimationController`, and `TutorialController` are all direct children of `Client` (siblings of each other).
- Both controllers were instantiated as `LocalScript`.

### Observation 2: Existing Code in `src/client/init.client.luau`
Lines 1–13 of `projects/peternakan-tycoon/src/client/init.client.luau`:
```luau
--!strict
-- StarterPlayerScripts/Client/init.client.luau
-- Root client entry point for Ranch Masters: Dino & Dragon Sanctuary Tycoon.

local RunService = game:GetService("RunService")
if not RunService:IsClient() then return end

-- Initialize Procedural Animal Animation Controller
local AnimalAnimationController = require(script:WaitForChild("AnimalAnimationController"))
AnimalAnimationController.Init()

print("[RanchMasters Client] Initialized AnimalAnimationController with CollectionService listeners.")
```
Line 9 explicitly calls `script:WaitForChild("AnimalAnimationController")`:
- Since `script` is `init` (`LocalScript`), it expects `AnimalAnimationController` to be a child of `init`.
- No timeout argument is provided (e.g. `WaitForChild(name)` without `timeOut` waits indefinitely).
- The engine logs:
  `Infinite yield possible on 'Players.<User>.PlayerScripts.Client.init:WaitForChild("AnimalAnimationController")'`

### Observation 3: Rojo Compilation vs Studio-Sync Compilation
In `default.project.json`:
```json
"StarterPlayer": {
  "StarterPlayerScripts": {
    "Client": {
      "$path": "src/client"
    }
  }
}
```
- Under a pure Rojo build, having `init.client.luau` inside `src/client` converts `Client` into a single `LocalScript`, and other files in `src/client` become child instances of `Client`. In that scenario, `script` is `Client`, and `script:FindFirstChild("AnimalAnimationController")` is a child.
- Under `tools/sync-studio.mjs` (and manual Studio organization), `Client` is a `Folder`, and `init` is a child `LocalScript`. Sibling files reside under `script.Parent`.

A robust client bootstrap must support **both** representations seamlessly.

---

## 3. Detailed Root Cause Analysis

### Mechanism of the Infinite Yield
1. When Roblox loads a player, `StarterPlayerScripts` is cloned into `Players.LocalPlayer.PlayerScripts`.
2. Any `LocalScript` directly within `PlayerScripts` or its child folders begins execution.
3. `Players.LocalPlayer.PlayerScripts.Client.init` starts executing.
4. Line 9 executes: `script:WaitForChild("AnimalAnimationController")`.
5. `WaitForChild` creates an internal listener on `script.ChildAdded`.
6. Because no script or system ever parents `AnimalAnimationController` into `init`, the condition is never met.
7. After 5 seconds of yielding on the main Luau thread without completion, Roblox engine outputs the standard `Infinite yield possible` diagnostic warning to the console.
8. The thread remains suspended permanently; line 10 (`AnimalAnimationController.Init()`) is never executed, halting all subsequent client bootstrapping.

### The Hidden ClassName Hazard
Even if `script.Parent:WaitForChild("AnimalAnimationController")` were called, running `require()` on `AnimalAnimationController` while it is a `LocalScript` results in:
```json
{"requireSuccess": false, "requireError": "Attempted to call require with invalid argument(s)."}
```
Luau's `require()` builtin only accepts `ModuleScript` (or numeric asset IDs). If `sync-studio.mjs` or another tool has populated it as a `LocalScript`, `require` immediately throws an uncatchable syntax error unless wrapped in `pcall` or validated with `:IsA("ModuleScript")`.

---

## 4. Proposed Solution Architecture

### Key Design Principles
1. **Dual-Hierarchy Resolution**: Check `script:FindFirstChild("AnimalAnimationController")` first (handles Rojo layout where `script` is the `Client` LocalScript). If not found, check `script.Parent:WaitForChild("AnimalAnimationController", 5)` (handles Folder layout where `init` is a child).
2. **Strict 5-Second Timeout**: Under no circumstances should `WaitForChild` be called without an explicit timeout. 5 seconds is standard for client asset replication.
3. **Class Verification (`assert`)**: Explicitly assert `inst and inst:IsA("ModuleScript")`. If an invalid instance type is encountered (such as `LocalScript`), a clear, actionable diagnostic error is thrown instead of a cryptic Luau runtime crash.
4. **Self-Healing `pcall` Execution**:
   - Wrap `require(controllerModule)` in `pcall`.
   - Wrap `controller.Init()` in `pcall`.
   - Log descriptive warnings on failure rather than allowing a single controller failure to kill the entire client script thread.
5. **Preserve Coding Standards**: Adhere to `--!strict`, exact naming conventions, and non-blocking architecture.

---

## 5. Exact Proposed Luau Code (`src/client/init.client.luau`)

```luau
--!strict
-- StarterPlayerScripts/Client/init.client.luau
-- Root client entry point for Ranch Masters: Dino & Dragon Sanctuary Tycoon.

local RunService = game:GetService("RunService")
if not RunService:IsClient() then return end

-- 1. Locate AnimalAnimationController ModuleScript
-- Supports both Rojo project compilation (where 'Client' is the LocalScript and modules are children)
-- and custom folder synchronization (where 'Client' is a Folder and 'init' is a child LocalScript).
local container = script.Parent
local controllerInstance: Instance? = script:FindFirstChild("AnimalAnimationController")
if not controllerInstance and container then
	controllerInstance = container:WaitForChild("AnimalAnimationController", 5)
end

assert(
	controllerInstance and controllerInstance:IsA("ModuleScript"),
	string.format(
		"[RanchMasters Client] AnimalAnimationController must be an existing ModuleScript! (Found: %s of class %s)",
		tostring(controllerInstance),
		controllerInstance and controllerInstance.ClassName or "nil"
	)
)

-- 2. Robust Require & Initialization with pcall
local requireSuccess, controllerResult = pcall(require, controllerInstance)
if not requireSuccess then
	warn(string.format("[RanchMasters Client] CRITICAL: Failed to require AnimalAnimationController: %s", tostring(controllerResult)))
	return
end

local AnimalAnimationController = controllerResult :: any
local initSuccess, initError = pcall(function()
	if type(AnimalAnimationController) == "table" and type(AnimalAnimationController.Init) == "function" then
		AnimalAnimationController.Init()
	end
end)

if not initSuccess then
	warn(string.format("[RanchMasters Client] Error executing AnimalAnimationController.Init(): %s", tostring(initError)))
else
	print("[RanchMasters Client] Initialized AnimalAnimationController with CollectionService listeners.")
end
```

---

## 6. Sibling Tooling Recommendation (`tools/sync-studio.mjs`)

For the implementer's awareness:
In `projects/peternakan-tycoon/tools/sync-studio.mjs`, lines 33–39 currently assign:
```javascript
if (dir === 'client') {
  if (file === 'init.client.luau') {
    scriptName = 'init';
    className = 'LocalScript';
  } else {
    className = 'LocalScript'; // <-- BUG: Needs to be ModuleScript
  }
}
```
This should be corrected to:
```javascript
if (dir === 'client') {
  if (file === 'init.client.luau' || file.endsWith('.client.luau')) {
    scriptName = file === 'init.client.luau' ? 'init' : file.replace(/\.client\.luau$/, '');
    className = 'LocalScript';
  } else {
    className = 'ModuleScript';
  }
}
```
This ensures `AnimalAnimationController` and `TutorialController` are created as `ModuleScript` inside Roblox Studio, satisfying the `assert(controllerInstance:IsA("ModuleScript"))` check.
