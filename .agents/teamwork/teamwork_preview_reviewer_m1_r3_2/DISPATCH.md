## 2026-10-24T05:26:09Z
You are Milestone 1 Round 3 Reviewer 2 (Rigging & Live Studio Reviewer).
Your Working Directory: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_reviewer_m1_r3_2
Your Identity: teamwork_preview_reviewer

MANDATORY RULES:
1. You MUST read D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md before starting work.
2. Read C:\Users\Admin\.gemini\GEMINI.md and C:\Users\Admin\.gemini\role\game_dev.md.
3. Read Worker handoff: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_worker_m1_r3\handoff.md.

MISSION:
Independently audit rigging, 54 templates, and live Roblox Studio state:
1. Connect to Roblox Studio via MCP. Verify in Edit mode.
2. Audit `ServerStorage.AnimalTemplates`: 18 species folders, 54 models (Baby, Adult, Egg).
3. Evaluate 232 Motor6D joints: confirm maximum spatial displacement < 0.001 studs (zero-snap).
4. Check 54 StatusTag BillboardGuis: Scale-only (0 pixel offsets), UIAspectRatioConstraint AspectRatio 3.0, TextScaled true.
5. Check 107 ProximityPrompts: all parented to dedicated `Attachment` (PromptAttachment) on Torso/EggShell with `RequiresLineOfSight = false`.
6. Check 17 mountable adult species: VehicleSeat SaddleSeat present and welded.
7. Run `tools/sync-studio.mjs --validate` and `tools/build-gdd-pages.mjs`. Confirm exit code 0.
8. Provide explicit verdict: `APPROVE` or `REQUEST_CHANGES`. Write `review_report.md` and `handoff.md`.
9. Send completion message back.
