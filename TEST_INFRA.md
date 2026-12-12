# E2E Test Infra: Ranch Masters Tycoon

## Test Philosophy
- Opaque-box, requirement-driven derived from `ORIGINAL_REQUEST.md` and `GDD.md`.
- No dependency on internal implementation design.
- Methodology: Category-Partition + Boundary Value Analysis (BVA) + Pairwise Combinatorial Testing + Real-World Workload Testing.

## Feature Inventory
| # | Feature | Source (Requirement) | Tier 1 | Tier 2 | Tier 3 |
|---|---------|----------------------|:------:|:------:|:------:|
| 1 | 18 Species & 54 Templates | ORIGINAL_REQUEST §R1 | 5 | 5 | ✓ |
| 2 | Procedural Motor6D Animation | ORIGINAL_REQUEST §R1 | 5 | 5 | ✓ |
| 3 | Central Grand Plaza BP-01 to BP-04 | ORIGINAL_REQUEST §R2 | 5 | 5 | ✓ |
| 4 | 8 Player 4-Era Plots BP-05 | ORIGINAL_REQUEST §R2 | 5 | 5 | ✓ |
| 5 | 4 Outer Exploration Biomes | ORIGINAL_REQUEST §R2 | 5 | 5 | ✓ |
| 6 | 3 Acquisition Flows | ORIGINAL_REQUEST §R3 | 5 | 5 | ✓ |
| 7 | Feeding, Growth & 9 Mutations | ORIGINAL_REQUEST §R3 | 5 | 5 | ✓ |
| 8 | Adult Breeding & Inheritance | ORIGINAL_REQUEST §R3 | 5 | 5 | ✓ |
| 9 | 3 Monetization Methods | ORIGINAL_REQUEST §R3 | 5 | 5 | ✓ |
| 10 | 10 Tamer Ranks & 4 Skill Trees | ORIGINAL_REQUEST §R3 | 5 | 5 | ✓ |
| 11 | Responsive UI & Controls | ORIGINAL_REQUEST §R4 | 5 | 5 | ✓ |
| 12 | 8-Step Interactive Tutorial | ORIGINAL_REQUEST §R4 | 5 | 5 | ✓ |

## Test Architecture
- Test runner: `tools/verify-ranch.mjs` and Studio headless runner `ServerStorage.RanchDebug`.
- Test case format: Automated unit and scenario assertions in Node.js test harness + Luau simulation bindings.
- Directory layout: `projects/peternakan-tycoon/tests/` and `projects/peternakan-tycoon/tools/`.

## Real-World Application Scenarios (Tier 4)
| # | Scenario | Features Exercised | Complexity |
|---|----------|--------------------|------------|
| 1 | First-Time User Experience (FTUE) | Claim plot, starter pig, 10s fast growth to SpottedGold (3.2x), sale, Rank 1 skill, InfernoDragon trial | High |
| 2 | Full 4-Era Progression Loop | Farmstead -> Safari -> Jurassic Incubator -> Dragon Sanctum Altar hatching | High |
| 3 | High-Stakes Weighbridge & Bounty Economy | Maximum weight roll, CosmicVoid mutation (65x), Royal Bounty 3.0x match + 2 SP | High |
| 4 | Genetic Breeding Lineage | PureGold + Magma breeding, inheritance roll, super-baby weight bonus | High |
| 5 | Flight & Exploration Circuit | Leash 3 animals, mount InfernoDragon, fly through West Dragonspine aerial rings | High |

## Coverage Thresholds
- Tier 1 (Feature Coverage): ≥5 per feature (12 features × 5 = ≥60 test cases)
- Tier 2 (Boundary & Corner Cases): ≥5 per feature (≥60 test cases)
- Tier 3 (Cross-Feature Combinations): ≥12 pairwise test cases
- Tier 4 (Real-World Workloads): ≥5 application scenarios
- **Total Minimum**: ≥137 test cases
- Success condition: `TEST_READY.md` published with 100% passing tests
