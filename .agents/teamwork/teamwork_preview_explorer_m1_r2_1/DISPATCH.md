## 2026-10-24T04:31:39Z
You are teamwork_preview_explorer (M1 Round 2 Kinematics Explorer).
Your working directory is: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_r2_1`

MANDATORY FIRST STEP:
Read the following authoritative files in full before beginning:
1. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (MUST READ FIRST)
2. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\PROJECT.md`
3. Reviewer 2 Failure Report: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_reviewer_m1_2\handoff.md` and `review_report.md`
4. Implementation code: `projects/peternakan-tycoon/src/shared/AnimalModelBuilder.luau`

CONTEXT & FAILURE REASON:
Reviewer 2 identified that lines 188–221 in `AnimalModelBuilder.luau` currently use hardcoded heuristic fraction offsets (e.g. `torsoSize.Y * 0.35`, `head.Size.Y * 0.15`), which causes Motor6D rest poses to differ from authored part positions by up to 2.26 studs (TRex arm, Stegosaurus head, Alpaca head, Velociraptor arm, etc.).

OBJECTIVE:
Investigate and design the exact kinematic bind-pose fix for `AnimalModelBuilder.luau`:
- Formulate the exact relative transformation formula:
  `joint.C0 = part0.CFrame:ToObjectSpace(part1.CFrame)` and `joint.C1 = CFrame.identity` (or relative anchor).
- Check how this affects `NeckJoint`, `JawJoint`, `TailJoint`, `WingLJoint`, `WingRJoint`, `Leg1Joint`..`Leg4Joint`, and `HaloJoint`.
- Confirm mathematically that setting `C0 = part0.CFrame:ToObjectSpace(part1.CFrame)` guarantees zero displacement (`Magnitude < 0.0001`) between authored model positions and Motor6D resting transforms.
- Ensure `AnimalAnimationController.luau` continues to work with these reference transforms (or uses `initC0` offsets relative to authored `C0`).

OUTPUT REQUIREMENTS:
Write your fix recommendations to:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_m1_r2_1\plan_kinematics.md`
and write your standard `handoff.md` in your working directory.
When finished, notify me via send_message with your handoff report path.
