# Orchestration Plan — Ranch Masters: From Farmstead to Dino & Dragon Sanctuary

## 1. Survey Phase (Phase 0)
- Dispatch 3 parallel Explorers to thoroughly investigate:
  - Explorer 1 (Specification & Requirements): `ORIGINAL_REQUEST.md`, `projects/peternakan-tycoon/GDD.md`, `workspace/2026-10-20_peternakan-tycoon/index.html` & `bestiary.html`. Focus on mapping all features, rules, formulas, tiers, and user-facing requirements.
  - Explorer 2 (Existing Codebase & Data Assets): `projects/peternakan-tycoon/src/`, `data/animal-parts.json`, `default.project.json`, `tools/`. Focus on current implementation status, missing modules, broken references, and structural alignment.
  - Explorer 3 (Verification & Architecture Reference): `projects/nasgor-km13/` (sibling architecture, test harness pattern, Studio sync), verification scripts (`verify-ranch.mjs`, `build-gdd-pages.mjs`), and GEMINI/game_dev standards.
- Synthesize all reports into `PROJECT.md` Feature Inventory & Architecture.

## 2. Decomposition & Architecture Setup (Phase 1)
- Formulate 3-7 modular milestones linked by clear interface contracts in `PROJECT.md`.
- Set up E2E Testing Track requirements in `TEST_INFRA.md`.
- Define Code Layout and write ownership per milestone.

## 3. Dual-Track Execution (Phase 2)
- Track 1 (Implementation): Dispatch sub-orchestrators for milestones in dependency order.
- Track 2 (E2E Testing): Dispatch E2E Testing Orchestrator to build the automated opaque-box test suite.

## 4. Final Milestone & Hardening (Phase 3)
- Phase 1: 100% pass of E2E tests (Tiers 1-4).
- Phase 2: Adversarial coverage hardening (Tier 5 with Challengers, Workers, Reviewers).
- Forensic Integrity Audit (`teamwork_preview_auditor`).

## 5. Delivery & Reporting (Phase 4)
- Verification check across all modules, tests, and Workspace deliverables (`workspace/2026-10-20_peternakan-tycoon/`).
- Human report & final handoff.
