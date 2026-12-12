## 2026-10-24T03:47:35Z
You are teamwork_preview_explorer (Architecture Explorer).
Your working directory is: `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_3`

MANDATORY FIRST STEP:
Read the following authoritative files in full before beginning:
1. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\ORIGINAL_REQUEST.md` (MUST READ FIRST)
2. `C:\Users\Admin\.gemini\GEMINI.md` and `C:\Users\Admin\.gemini\role\game_dev.md`
3. Sibling project reference in `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\projects\nasgor-km13\` (especially `default.project.json`, `src/`, test harnesses, and sync scripts)
4. `D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\workspace\2026-10-20_peternakan-tycoon\codebase.html` and `workspace.json`

OBJECTIVE:
Investigate and enumerate architecture best practices, sibling design patterns, verification harness requirements, and compliance constraints:
- Sibling patterns in `nasgor-km13`: How does it organize server services, client controllers, network events, state management, and debug test harnesses?
- Debug test harness pattern: Requirements for `ServerStorage.RanchDebug` BindableFunction (how it allows automated inspection and end-to-end simulation of buying, incubating, feeding, growing, mutating, breeding, harvesting, selling, ranking up, mounting, and tutorial).
- Roblox mandatory compliance rules from `GEMINI.md` and `role/game_dev.md`:
  - UI rules: Scale only (0 offset), TextScaled=true, UIAspectRatioConstraint, physical UI in StarterGui (no script-generated UI), explicit close buttons, visual/audio error feedback, camera/character recovery.
  - Interactive objects: Attachment-parented ProximityPrompts (anti-camera culling), BillboardGui NameTag.
  - Script placement: ServerScriptService folders, StarterPlayerScripts/StarterGui, no floating scripts.
  - Studio mode handling: Edit vs Play mode rules, MCP priority.
- Node.js automated verification scripts (`verify-ranch.mjs`, `build-gdd-pages.mjs`) and how Workspace deliverables (`workspace/2026-10-20_peternakan-tycoon/`) must be kept in sync.

SCOPE BOUNDARIES:
- Read-only investigation. DO NOT write or edit source code files or tests.
- DO NOT make any code changes.

OUTPUT REQUIREMENTS:
Write your comprehensive analysis and structured findings to:
`D:\Data Dari C\1.projek\claude projek\mr-mak-workspace\.agents\teamwork\teamwork_preview_explorer_survey_3\survey_architecture.md`
and write your standard `handoff.md` in your working directory.
When finished, notify me with send_message including your handoff report path and high-level summary.
