# Changelog

All notable changes to the FORGE Flutter app are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] — 2026-08-04

The big one: the app is now **offline-first**. The Next.js backend, Dio HTTP
client, AI service, and AI Coach feature have all been removed. The complete
Nutrition module is implemented against an Isar database that lives on the
device.

### Added — Offline-first architecture

- **Isar database layer.** A singleton `Isar` instance is opened on app
  startup under `<app docs>/forge` and registered via the `isarProvider`
  Riverpod future. All collections are registered up-front; additive schema
  changes (new fields, new collections) are handled by Isar automatically.
- **Six Isar collections** designed with explicit relationships and indexes:
  - `UserModel` — singleton profile row (id=1) with daily macro + water targets.
  - `FoodModel` — reusable food database entries with per-serving macros,
    indexed on `nameLower` (case-insensitive search) and `lastUsedAt`
    (recents ordering).
  - `FavoriteFoodModel` — macro snapshot of a favorited food, unique on
    `foodId`, so the favorites list renders without joins.
  - `MealModel` — one row per (date, meal type); holds the optional meal
    photo path and a meal-level note.
  - `MealItemModel` — one row per food in a meal; stores macros **as
    consumed** (snapshot), with an optional `foodId` reference for
    "Save as favorite" / "Open in editor" flows.
  - `DailyNutritionSummaryModel` — denormalized cache of per-day totals
    (calories, protein, carbs, fat, itemCount, mealCount); unique on
    `dateIso`; recomputed inside the same transaction as every meal mutation.
- **Repository layer** (SOLID — UI never touches Isar directly):
  - `UserRepository` — get / save / patch the singleton profile.
  - `FoodRepository` — CRUD + `search()` (case-insensitive substring on
    `nameLower`) + `recent()` (most-recently-used first) +
    `getOrCreate()` and `promoteFromMealItem()` for the "save to food
    database" flow.
  - `FavoriteFoodRepository` — `add()`, `removeByFoodId()`,
    `toggleFavorite()`, `isFavorite()`.
  - `MealRepository` — `addItem()`, `editItem()`, `deleteItem()`,
    `duplicateItem()`, `setMealPhoto()`, `setMealNote()`, `deleteMeal()`,
    plus read helpers `getMealsForDate()`, `getMealWithItems()`,
    `getMealsForDateRange()`. Every mutation refreshes the daily summary.
  - `NutritionRepository` — `getForDate()`, `getForDateRange()`,
    `recomputeForDate()` (idempotent), `currentStreak()`.
- **Riverpod providers** for every read and mutation. A private
  `_generationProvider` `StateNotifier<int>` is bumped after every write;
  every `FutureProvider` that should refresh watches it, so the UI is
  always live. Action classes (`AddMealItemAction`, `ToggleFavoriteAction`,
  `SaveFoodAction`, etc.) wrap mutations and centralise the bump call.
- **Meal photo service** — `MealPhotoService` picks an image via
  `image_picker`, copies it into `<app docs>/meal_photos/<timestamp>.jpg`,
  and returns the absolute path. The path is stored on `MealModel.photoPath`.
  `delete()` is best-effort and silently ignores missing files. No photo
  ever leaves the device.

### Added — Nutrition module UI

Five new Material 3 screens, all responsive (sidebar on tablet+, bottom nav
on phone), all dark/light theme aware:

- **`NutritionHomeScreen`** — SliverAppBar with search/favorites shortcuts;
  hero calories ring with "X kcal left / X kcal over" badge; 3-up macro
  ring grid (Protein / Carbs / Fat) with per-macro percent; list of 4 meal
  cards (Breakfast, Lunch, Dinner, Snacks) showing each meal's items or an
  empty state; FAB picks the right meal slot based on time of day and
  opens the meal detail.
- **`MealDetailScreen`** — optional meal photo header; macro totals card
  (calories + 3 macro pills); list of meal items with full macros, notes,
  and a popup menu (Edit / Duplicate / Save as favorite / Save to food
  database / Delete); AppBar overflow menu (Change photo / Remove photo /
  Delete meal); FAB to add a food (opens FoodSearchScreen with meal
  context in query params).
- **`FoodSearchScreen`** — autofocus search field; two tabs (All foods /
  Favorites); each food tile shows serving, calories, and P/C/F; tap to
  add to the current meal (one tap), long-press to edit; star icon to
  toggle favorite; FAB to create a new food.
- **`FavoritesScreen`** — standalone favorites list reachable from the
  nutrition home action bar; one-tap add to today's current meal slot;
  remove favorite with confirmation.
- **`FoodEditorScreen`** — validated form (name required, grams > 0,
  macros ≥ 0); auto-scale mode that re-scales macros when the user edits
  the grams field; identity section, macros section, notes section;
  supports three modes: new food, edit existing food, edit existing meal
  item (in which case it calls `editMealItemActionProvider`); when opened
  from a meal context, the saved food is automatically added to that meal.

### Added — Shared nutrition widgets

- **`MacroRingCard`** — circular progress ring with center value + target
  + percent label, used in the home screen grid.
- **`MacroBarTile`** — horizontal bar variant for compact layouts.
- **`MealSectionCard`** — one meal slot on the home screen; shows the
  meal's icon, label, item count + total calories, and the first 3 items.
- **`EmptyMealState`** — friendly empty state for meals with no items.
- **`RemainingBadge`** — colored chip showing "X kcal left" or "X kcal
  over".
- **`NutritionSectionHeader`** — title + subtitle + optional action label.

### Added — Dashboard rewrite

- **`DashboardScreen`** — completely rewritten to consume the local Isar
  data. Shows: greeting ("Good morning/afternoon/evening"), hero calories
  ring with remaining-calories badge, 3-up macro chips (Protein / Carbs /
  Fat) with progress bars, 2×2 quick-action grid (Nutrition / Water /
  Workout / Progress). Water tile long-press adds 250 ml inline. Footer
  notes the date and "data stored locally on this device". Everything
  updates live thanks to the generation counter.

### Added — Other features wired to Isar

- **`SettingsScreen`** — fully refactored. Profile, goals/targets,
  notifications, and data-management cards all read/write through
  `saveUserActionProvider` → `UserRepository.save()`. Water target is
  also pushed to `SharedPreferences` so the water tracker picks it up.
  "Reset Profile" restores defaults (meals and foods are not affected).
- **`ProgressScreen`** — shows the last 7 days of real local data: a
  nutrition streak card, a simple 7-day calorie bar chart, and a
  day-by-day breakdown list. Empty state when there's no history.
- **`AchievementsScreen`** — driven by the local nutrition streak.
  Milestones: First meal logged, 3-day, 7-day, 14-day, 30-day streak.
  Each milestone shows a lock or trophy icon based on real streak data.
- **`WorkoutScreen`** & **`PhysiqueScreen`** — clearly-marked placeholders
  listing the planned features. No dead ends; each has a CTA back to
  Nutrition so the user can keep logging.

### Added — Core utilities

- **`core/utils/date_utils.dart`** — single source of truth for date
  formatting: `dateIso()` (yyyy-MM-dd storage key), `todayIso()`,
  `yesterdayIso()`, `parseDateIso()`, `formatShortDate()` (Jul 31),
  `formatTime()` (5:30 PM), `startOfWeek()`, `lastNDays()`.
- **`core/utils/macro_utils.dart`** — `MacroTotals` value type with `+`
  operator and `remainingAgainst()`; `scaleMacro()` helper that safely
  handles zero serving grams (avoids NaN).
- **`MealType` enum** in `constants.dart` — `breakfast`, `lunch`, `dinner`,
  `snacks` with `.label`, `.icon`, `.key` (stable storage string), and
  `fromKey()` fallback.

### Added — Tests

- **`test/widget_test.dart`** expanded from 1 test to **20 unit tests**:
  - `MealType`: label, key stability, `fromKey` round-trip, fallback.
  - Date utils: `dateIso` format, `parseDateIso` inverse + null safety,
    `formatShortDate`, `formatTime` (including 12 AM / 12 PM edge cases).
  - `MacroTotals`: zero, addition, `remainingAgainst` positive + negative.
  - `scaleMacro`: linear scaling, zero-serving-grams safety, zero-target.
  - `ForgeConstants`: defaults are positive.
  - `estimate1RM`: returns weight at ≤1 rep, scales up with more reps.
  - Smoke test: trivial `MaterialApp` still builds.

### Changed

- **`pubspec.yaml`** — version bumped to `2.0.0+1`.
  - Added: `isar: ^3.1.0+1`, `isar_flutter_libs: ^3.1.0+1`,
    `isar_generator: ^3.1.0+1` (dev), `build_runner: ^2.4.13` (dev),
    `path: ^1.9.0`, `meta: ^1.15.0`.
  - Removed: `dio`, `retrofit`, `cached_network_image`, `image` (the
    image-processing package, not `image_picker`), `flutter_markdown`.
  - Kept: `flutter_riverpod`, `riverpod_annotation`, `go_router`,
    `shared_preferences`, `path_provider`, `image_picker`, `fl_chart`,
    `google_fonts`, `flutter_animate`, `shimmer`, `intl`, `collection`,
    `url_launcher`, `phosphor_flutter`, `cupertino_icons`.
- **`main.dart`** — removed all references to the API base URL; calls
  `IsarDatabase.get()` early so the first frame doesn't have to wait.
  Comment block updated to reflect the offline-first architecture.
- **`core/constants.dart`** — removed `apiBaseUrl`. Added `isarDbName`,
  `maxRecentFoods`, `streakWindowDays`. Added the `MealType` enum.
- **`core/router.dart`** — removed `/coach` route. Added nested nutrition
  routes: `/nutrition/meal/:id`, `/nutrition/meal/:dateIso/:type`,
  `/nutrition/search`, `/nutrition/favorites`, `/nutrition/food/new`,
  `/nutrition/food/:id`. Removed `coach` from `navItems`.
- **`shared/layout/app_shell.dart`** — converted `AppShell` from
  `StatefulWidget` to `ConsumerWidget` so the `_UserBadge` can watch the
  `userProvider`. Bottom nav now shows `dashboard / workout / nutrition /
  progress / settings` (was `dashboard / workout / nutrition / progress /
  coach`). `_UserBadge` reads the real user name/level/XP from Isar.
- **`shared/widgets/widgets.dart`** — added `onLongPress` to `GlassCard`.
  Removed the duplicate `formatShortDate` (now lives in
  `core/utils/date_utils.dart`). Replaced all `withOpacity` calls with
  `withValues(alpha: …)` (Flutter 3.32+ API).
- **`services/storage_service.dart`** — kept for water tracking (very
  frequent small writes — better in SharedPreferences than Isar). Added a
  `WaterNotifier` `StateNotifier<int>` so the UI can watch water changes
  reactively. Added a `_EmptyStorage` stand-in for the brief moment before
  SharedPreferences resolves.
- **`analysis_options.yaml`** — unchanged; the existing rules
  (`prefer_const_constructors`, `prefer_single_quotes`, etc.) are now
  fully honored across the codebase.

### Removed — AI / API / dead code

- **`lib/services/ai_service.dart`** — deleted. Was the wrapper around
  `/api/ai/food`, `/api/ai/physique`, `/api/ai/coach`.
- **`lib/features/coach/`** — deleted entirely. The AI Coach chat screen,
  its prompt suggestions, and its optimistic message rendering all relied
  on the removed AI endpoints.
- **`lib/core/api_client.dart`** — deleted. The `dioProvider` and
  `fetchJson()` helper are no longer needed.
- **`lib/data/models/models.dart`** — deleted. Replaced by the Isar
  models under `data/models/isar/`. The old file mixed API DTOs
  (`FoodRecognitionResult`, `PhysiqueAnalysis`, `CoachReply`,
  `CoachThread`, `CoachMessage`, `FoodItem`) with domain models; the new
  models are pure Isar collections with no AI residue.
- **`lib/data/providers/providers.dart`** — deleted. All
  `FutureProvider`s in that file called the Next.js API via Dio. Replaced
  by `features/nutrition/providers/nutrition_providers.dart` which uses
  Isar-backed repositories.
- **`lib/features/nutrition/nutrition_screen.dart`** — deleted. Replaced
  by `nutrition_home_screen.dart` and friends.
- **`lib/features/dashboard/dashboard_screen.dart`** — deleted and
  rewritten from scratch (the old one rendered API responses).
- **`lib/features/workout/workout_screen.dart`**,
  **`lib/features/progress/progress_screen.dart`**,
  **`lib/features/physique/physique_screen.dart`**,
  **`lib/features/achievements/achievements_screen.dart`**,
  **`lib/features/settings/settings_screen.dart`** — all rewritten. The
  old versions consumed the deleted API providers and would not compile.
- **AI-related models** — `FoodRecognitionResult`, `FoodItem`,
  `PhysiqueAnalysis`, `CoachReply`, `CoachThread`, `CoachMessage` are all
  gone. There is no reference to OpenAI, Gemini, Claude, or any other AI
  service anywhere in the codebase.
- **Unused dependencies** — `dio`, `retrofit`, `cached_network_image`,
  `image`, `flutter_markdown` removed from `pubspec.yaml`.

### Code generation

- Six new `*.g.dart` files generated by `isar_generator` via
  `build_runner`:
  - `user_model.g.dart`
  - `food_model.g.dart`
  - `favorite_food_model.g.dart`
  - `meal_model.g.dart`
  - `meal_item_model.g.dart`
  - `daily_nutrition_summary_model.g.dart`

  These are checked into the repo so a fresh `flutter pub get && flutter
  run` works without running `build_runner`. To regenerate after a model
  change: `dart run build_runner build --delete-conflicting-outputs`.

### Quality gates

- `flutter analyze` → **No issues found!** (was: 97 issues at the start
  of the cleanup pass, including 11 errors and 6 warnings).
- `dart analyze` → **No issues found!**
- `flutter test` → **20/20 tests pass.**
- `dart format lib/ test/` → applied; 25 files reformatted.
- `dart fix --apply` → 28 auto-fixes applied (mostly
  `prefer_const_constructors`).
- Replaced every `Color.withOpacity(x)` with `Color.withValues(alpha: x)`
  to silence the Flutter 3.32 deprecation.
- Migrated `DropdownButtonFormField` `value:` → `initialValue:` per the
  Flutter 3.33 deprecation.

### Architectural decisions

1. **Isar 3.1.0+1, not Isar 4 dev preview.** Isar 4 is explicitly marked
   "not ready for production" by the Isar team. Isar 3.1.0+1 is the latest
   stable and works with Dart 3.12 (with a known `analyzer` version
   warning that does not affect codegen output).

2. **`MealItemModel` stores a macro snapshot, not a `foodId` + multiplier.**
   This makes meal history immutable: editing or deleting a `FoodModel`
   does not retroactively change past meals. It also allows ad-hoc items
   that have no `FoodModel` at all (the user typed them in once and never
   saved them). The optional `foodId` is kept for "Save as favorite" /
   "Open in editor" flows.

3. **`DailyNutritionSummaryModel` is a denormalized cache.** The source of
   truth is the `MealModel` + `MealItemModel` rows; the summary is
   recomputed inside the same write transaction as every meal mutation.
   This means reading today's totals is always O(1) — no aggregation
   query — and streak detection is a trivial `itemCount > 0` check.

4. **`FavoriteFoodModel` stores a macro snapshot, not a foreign key.** The
   favorites list renders without joins and stays correct if the
   underlying `FoodModel` is later edited or deleted. Re-favoriting
   re-snapshots.

5. **`MealType` is stored as a string** (`mealTypeKey`) rather than an Isar
   enum. Adding a new meal type (e.g. `pre_workout`) is forward-compatible
   without a schema migration; the `fromKey()` fallback handles unknown
   values gracefully.

6. **`MealModel` rows are lazily created.** A `MealModel` is only
   persisted when the first item is added to that slot. This keeps the
   database tidy and makes the "empty meal" rendering in the UI
   unambiguous.

7. **`MealModel` rows are eagerly deleted when their last item is
   removed.** Same reasoning — no orphan empty meals in the database.

8. **Riverpod generation counter for live updates.** A private
   `_generationProvider` `StateNotifier<int>` is bumped after every write.
   Every `FutureProvider` that should refresh watches it. This is simpler
   than `StreamProvider`s wrapping Isar `watchLazy()` and works reliably
   across all platforms.

9. **No `freezed` / `json_serializable`.** Isar models are plain Dart
   classes with `@collection`. The previous codebase avoided codegen for
   API models; we keep that philosophy for the few non-Isar value types
   (`MacroTotals`, `MealItemInput`, `MealWithItems`) which are hand-written.

10. **`SharedPreferences` retained for water tracking.** Water is updated
    very frequently (multiple times per day, often via quick taps) and is
    a single integer — SharedPreferences is a better fit than Isar for
    this access pattern. A `WaterNotifier` exposes it reactively.

### Future work (v2.1+)

- **Workout module** — offline exercise database (seeded), set logging with
  reps / weight / RPE / RIR, rest timer overlay (the controller already
  exists in `app_shell.dart`), session history, PRs, volume progression
  charts.
- **Physique module** — local-only progress photos (front / side / back),
  body weight chart, body measurements (chest, waist, arms, legs), body
  fat estimate via US Navy formula.
- **Export / import** — backup the Isar database to a `.zip` the user can
  share; restore on a new device.
- **Notifications** — wire `flutter_local_notifications` to the toggles in
  Settings for real workout / meal / hydration reminders.
- **Theme picker** — Settings exposes a `theme` field but the app currently
  always uses `ThemeMode.dark`. Wire it to `ThemeMode.system` / `light` /
  `dark` via the `themeMode` field on `StorageService`.
- **Food database seeding** — ship a small built-in food database (50–100
  common foods) so the user has something to search on first launch.
- **Widget / integration tests** for the Isar-backed flows (add item →
  summary recomputes → streak increments).
- **Isar 4 migration** when Isar 4 ships stable (schema migration helpers
  are expected to land with it).

### Files changed

```
Added (40 files):
  lib/core/utils/date_utils.dart
  lib/core/utils/macro_utils.dart
  lib/data/datasources/local/isar_database.dart
  lib/data/models/isar/daily_nutrition_summary_model.dart
  lib/data/models/isar/daily_nutrition_summary_model.g.dart
  lib/data/models/isar/favorite_food_model.dart
  lib/data/models/isar/favorite_food_model.g.dart
  lib/data/models/isar/food_model.dart
  lib/data/models/isar/food_model.g.dart
  lib/data/models/isar/meal_item_model.dart
  lib/data/models/isar/meal_item_model.g.dart
  lib/data/models/isar/meal_model.dart
  lib/data/models/isar/meal_model.g.dart
  lib/data/models/isar/models.dart
  lib/data/models/isar/user_model.dart
  lib/data/models/isar/user_model.g.dart
  lib/data/repositories/favorite_food_repository.dart
  lib/data/repositories/food_repository.dart
  lib/data/repositories/meal_repository.dart
  lib/data/repositories/nutrition_repository.dart
  lib/data/repositories/repositories.dart
  lib/data/repositories/user_repository.dart
  lib/features/nutrition/providers/nutrition_providers.dart
  lib/features/nutrition/screens/favorites_screen.dart
  lib/features/nutrition/screens/food_editor_screen.dart
  lib/features/nutrition/screens/food_search_screen.dart
  lib/features/nutrition/screens/meal_detail_screen.dart
  lib/features/nutrition/screens/nutrition_home_screen.dart
  lib/features/nutrition/widgets/macro_ring_card.dart
  lib/features/nutrition/widgets/meal_section_card.dart
  lib/services/meal_photo_service.dart
  CHANGELOG.md  (this file)

Modified (12 files):
  lib/app.dart                              (no change, still routes)
  lib/core/constants.dart                   (removed API, added MealType + db constants)
  lib/core/router.dart                      (removed /coach, added nutrition sub-routes)
  lib/core/theme.dart                       (withOpacity → withValues)
  lib/features/achievements/achievements_screen.dart  (rewritten, Isar-backed)
  lib/features/dashboard/dashboard_screen.dart         (rewritten, Isar-backed)
  lib/features/physique/physique_screen.dart           (rewritten, placeholder)
  lib/features/progress/progress_screen.dart           (rewritten, Isar-backed)
  lib/features/settings/settings_screen.dart           (rewritten, Isar-backed)
  lib/features/workout/workout_screen.dart             (rewritten, placeholder)
  lib/main.dart                             (offline-first init)
  lib/services/storage_service.dart         (added WaterNotifier)
  lib/shared/layout/app_shell.dart          (ConsumerWidget, real user badge)
  lib/shared/widgets/widgets.dart           (onLongPress on GlassCard, removed dup formatShortDate)
  pubspec.yaml                              (Isar added, dio/AI deps removed, version 2.0.0+1)
  test/widget_test.dart                     (1 test → 20 tests)
  README.md                                 (rewritten for offline-first)

Deleted (4 files):
  lib/core/api_client.dart                  (Dio provider + fetchJson helper)
  lib/data/models/models.dart               (mixed API/domain models)
  lib/data/providers/providers.dart         (all API FutureProviders)
  lib/features/nutrition/nutrition_screen.dart  (old API-backed screen)
  lib/services/ai_service.dart              (AI endpoint wrapper)
  lib/features/coach/coach_screen.dart      (AI Coach chat screen)
  lib/features/coach/                       (entire directory)
```

### Migration notes for existing users

There is no migration path from v1.x because v1.x required the Next.js
backend and stored no data locally. Upgrading to v2.0 is a clean install:
the app creates a fresh Isar database on first launch and seeds a default
user profile. Users who were tracking nutrition through the v1.x backend
will need to re-enter their foods and meals.

---

## [1.0.0] — initial Flutter port

The original Flutter port of the FORGE web app. Used Dio + Retrofit to call
the Next.js API at `/api/*`, including the AI endpoints (`/api/ai/food`,
`/api/ai/physique`, `/api/ai/coach`). Stored only water counter + draft
workout in SharedPreferences; everything else was fetched live from the
backend. See `git log` for the full history.
