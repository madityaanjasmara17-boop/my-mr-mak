## 2026-10-24T13:50:54Z

You are an expert Luau Systems Engineer for Milestone 3 of the project "Apex Drift GP: Open-Top Rush".

Your Working Directory:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_worker_apex_m3\

Mandatory Input Files:
1. Authoritative Request:
   `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (read section timestamped 2026-10-24T12:50:23Z)
2. Project Blueprint:
   `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_orchestrator_2\PROJECT.md`
3. Canonical Vehicle Data:
   `projects/apex-drift-gp/data/car-parts.json`
4. Reference Code in GDD:
   `workspace/2026-10-24_apex-drift-gp/codebase.html`
5. Survey Architecture & Specifications:
   `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_3\survey_architecture.md`
   `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_apex_survey_1\survey_specs.md`
6. Mandatory Roblox Rules:
   `C:\Users\Admin\.gemini\GEMINI.md`
   `C:\Users\Admin\.gemini\role\game_dev.md`

Mandatory Integrity Warning:
DO NOT CHEAT. All implementations must be genuine. DO NOT hardcode test results, create dummy/facade implementations, or circumvent the intended task. A teamwork_preview_auditor will independently verify your work. Integrity violations WILL be detected and your work WILL be rejected.

Write Ownership (You own these files exclusively):
- `projects/apex-drift-gp/src/shared/CarConfig.luau`
- `projects/apex-drift-gp/src/shared/CarModelBuilder.luau`
- `projects/apex-drift-gp/src/client/RaycastVehicleController.luau`
- `projects/apex-drift-gp/src/server/RaceAndRecoveryService.luau`
- `projects/apex-drift-gp/tools/verify-apex.mjs`

Objective & Deliverables for Milestone 3:
1. Implement `projects/apex-drift-gp/src/shared/CarConfig.luau`:
   - `--!strict`
   - Complete data table for all 10 open-top cars (`solaris_roadster` through `hyperion_astral`) matching `car-parts.json` and `survey_specs.md` § 2.1.
   - 10 Mystery Skills definitions with durations, telegraphs, and effects.
   - Position-weighted rubber-banding RNG table for skills (1st-2nd, 3rd-5th, 6th-8th).
   - 5 Track definitions + 1 Grand Lobby, with track lengths, lap counts, hazards, and 10 detailed shortcuts (A & B) with entry reqs and time deltas.
   - 10 Racer License ranks, garage upgrade progression, and economy formulas.
   - Recovery configuration constants: `FlipThreshold = 0.25`, `FlipDuration = 0.85`, `StuckTime = 2.0`, `WrongWayDot = -0.5`, `WrongWayWarning = 1.5`, `WrongWayAutoCorrect = 3.5`, `GhostDuration = 2.5`, `RollingStartBoost = 1.25`.

2. Implement `projects/apex-drift-gp/src/shared/CarModelBuilder.luau`:
   - `--!strict`
   - Procedural 3D open-top car builder that constructs physical models matching `car-parts.json`.
   - Populates `ServerStorage.CarTemplates` with all 10 templates.
   - Rigging: `ChassisBase` as PrimaryPart, open `VehicleSeat`, `SteeringWheel` rigged via `Motor6D`, 4 wheels (`WheelFL`, `WheelFR`, `WheelRL`, `WheelRR`) rigged via `Motor6D` with zero snap, roll-bar/visor, dual neon thruster parts, headlights, and underglow.
   - Strict open-top design (no roof parts, driver avatar clearly visible seated and uninhibited).
   - ProximityPrompts placed inside `Attachment` per `game_dev.md` Rule 38-40.
   - CollisionGroups: `VehicleChassis` for normal driving, `GhostRacer` for recovery ghost mode.

3. Implement `projects/apex-drift-gp/src/client/RaycastVehicleController.luau`:
   - `--!strict`
   - 4-Wheel Raycast Suspension hooked to `RunService.PreSimulation`: Hooke's Law spring-damper calculations ($F = k \cdot (L_0 - L) - c \cdot v_{rel}$), wheel compression, tire rotation.
   - 3-Tier Drift Physics: Hop trigger via `Space`/`Shift`/Mobile button, slip angle calculation, counter-steer multiplier up to 1.45x, 3 Spark stages (Blue Mini-Turbo +15% for 0.8s, Orange Super-Turbo +25% for 1.4s, Purple-Gold Ultra-Turbo +38% for 2.2s).
   - Multi-Bar Nitro Chaining: Boost, Overboost, Hyper-Sonic Rush.
   - Controls & UX:
     - PC (`ContextActionService`: WASD/Arrows, Space drift, Q nitro, E skill, C rearview, R reset).
     - Mobile (HP UX First): Auto-Accelerate toggle, 3 selectable steering modes (Touch Split, Dynamic Thumbstick, Tilt Gyro), radial arc button layout using pure `Scale`, `UIAspectRatioConstraint`, `TextScaled = true`, zero exit traps.
   - Driver avatar procedural leaning into drifts (Motor6D `RootJoint` and `Neck` angle adjustment).
   - Spring Chase Camera (`CameraType.Scriptable` with dynamic FOV $70^\circ \to 84^\circ \to 94^\circ$, and automatic recovery to `Custom` when dismounting per `game_dev.md` Rule 45).

4. Implement `projects/apex-drift-gp/src/server/RaceAndRecoveryService.luau`:
   - `--!strict`
   - Server-authoritative checkpoint spline tracking, lap counting (3 laps standard), finish line detection.
   - Floating Mystery Skill Box management: row spawning, 4.0s respawn timer, server-authoritative position-weighted RNG rolls using `os.time()` / `time()` timestamps per `game_dev.md` Rule 53.
   - Instant Auto-Recovery System ("Holo-Drone Rescue"):
     - 4 Automatic triggers:
       1. Flipped (`Chassis.CFrame.UpVector:Dot(Vector3.yAxis) < 0.25` for 0.85s).
       2. Out-of-Bounds (`BoundaryKillVolume` touch or max spline deviation).
       3. High-Center / Wedged (Throttle active for 2.0s while velocity < 3 studs/s with 0 grounded wheels).
       4. Wrong-Way (`Velocity:Dot(TrackForwardVector) < -0.5` for 1.5s warning, 3.5s auto-correct).
     - 1 Manual trigger: `RemoteEvent` from client pressing [R] / Reset button.
     - Execution: zeroes linear/angular velocity, teleports to `LastValidTrackNode.CFrame + Vector3.new(0, 3.5, 0)` aligned to track tangent, sets `CollisionGroup = "GhostRacer"` for 2.5s, applies +25% rolling start impulse. Total downtime < 0.6s.
   - Anti-lag compliance: zero spamming of `GetDescendants()` in fast loops (`game_dev.md` Rule 9), network ownership assigned to client for driving (`game_dev.md` Rule 12).

5. Implement `projects/apex-drift-gp/tools/verify-apex.mjs`:
   - Automated end-to-end test verification script that runs:
     - Canonical data verification (`car-parts.json`).
     - SVG asset verification (all 18 SVGs exist, valid XML, > 3 KB).
     - HTML GDD card verification (all 4 tabs exist, valid structure, zero broken image references).
     - Workspace registry verification (`workspace.json` contains `apex-drift-gp`).
     - Luau codebase verification (all 4 `.luau` files exist, have `--!strict`, export expected tables/functions, adhere to `GEMINI.md` / `game_dev.md`).
   - Run `node projects/apex-drift-gp/tools/verify-apex.mjs` and ensure exit code 0 and 100% checks pass.

6. Report & Handoff:
   - Write `handoff.md` with Observation, Logic Chain, Caveats, Conclusion, and Verification Method.
   - Notify orchestrator via `send_message`.
