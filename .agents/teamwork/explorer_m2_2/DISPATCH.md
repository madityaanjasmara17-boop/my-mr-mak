# Task Assignment: explorer_m2_2

## Milestone
Milestone 2: Offline Local Auth & Per-User Favorites Isolation

## Objective
Investigate and design:
1. `lib/data/datasources/local_favorite_source.dart`: Local favorite storage strictly isolating favorites by userId (`user_favorites_<userId>` stored as `Set<String>` of food IDs in `SharedPreferences`), toggleFavorite, isFavorite, getFavoriteIds.
2. `lib/data/datasources/local_food_source.dart`: Loading and parsing `assets/data/foods.json` into `List<FoodModel>`.
3. `lib/logic/favorite_provider.dart`: State provider managing user-specific favorites, reactive updates across screens, and clear on logout.
4. `lib/logic/food_provider.dart`: State provider managing loaded culinary dataset, category/island filtering, and curated recommendations.

## Inputs
- Authoritative User Request: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
- PROJECT.md: D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md
- Existing App: workspace/2026-11-10_nusa-food/app

## Outputs
- Analysis Report: .agents/teamwork/explorer_m2_2/analysis.md
- Handoff Report: .agents/teamwork/explorer_m2_2/handoff.md


## 2026-11-10T05:57:33Z
You are explorer_m2_2. Your state folder is: .agents/teamwork/explorer_m2_2/
Read DISPATCH.md in your state folder and ORIGINAL_REQUEST.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\ORIGINAL_REQUEST.md
Also read PROJECT.md at:
D:\Data Dari C\1.projek\claude projek\mr-mak-workspace - update\.agents\teamwork\PROJECT.md

Investigate Milestone 2 Favorites Isolation & Food Providers:
1. Design `lib/data/datasources/local_favorite_source.dart` with per-user key prefixing (`user_favorites_${userId}`) storing Set<String> of favorited food IDs in SharedPreferences.
2. Design `lib/data/datasources/local_food_source.dart` that loads and decodes `assets/data/foods.json` into List<FoodModel>.
3. Design `lib/logic/favorite_provider.dart` conforming to `IFavoriteProvider` in PROJECT.md.
4. Design `lib/logic/food_provider.dart` with island category filtering and recommendation carousel selections.
Provide complete code templates in your analysis report.

Write analysis.md and handoff.md, then send a message to orchestrator.
