# FORGE — Offline-first Gym & Nutrition Tracker (Flutter)

A clean, fast, modern fitness tracker. **No backend, no AI, no account, no
network dependency** — every byte of data lives locally on the device in an
[Isar](https://isar.dev) database.

This directory contains the complete Flutter app. The parent directory still
contains the original Next.js project (kept for history) but the Flutter app
no longer depends on it in any way.

> **Status (v2.0):** Offline-first architecture landed. Complete Nutrition
> module (food database, meals, favorites, daily summaries, meal photos).
> Dashboard, Settings, Progress, and Achievements are wired to the local
> Isar database. Workout and Physique modules are clearly-marked
> placeholders so navigation has no dead ends — they will land in v2.1.

---

## Architecture

```
forge_flutter/
├── android/                      Android shell (manifest, gradle, MainActivity)
├── lib/
│   ├── main.dart                 Entry point — opens Isar, runs ProviderScope
│   ├── app.dart                  MaterialApp.router + theme
│   ├── core/
│   │   ├── constants.dart        App constants + MealType enum
│   │   ├── theme.dart            ForgeColors ThemeExtension + Material 3 theme
│   │   ├── router.dart           GoRouter routes + nav items
│   │   └── utils/
│   │       ├── date_utils.dart   dateIso / formatShortDate / formatTime / …
│   │       └── macro_utils.dart  MacroTotals + scaleMacro
│   ├── data/
│   │   ├── datasources/local/
│   │   │   └── isar_database.dart  Singleton Isar instance
│   │   ├── models/isar/           Isar @collection classes
│   │   │   ├── user_model.dart
│   │   │   ├── food_model.dart
│   │   │   ├── favorite_food_model.dart
│   │   │   ├── meal_model.dart
│   │   │   ├── meal_item_model.dart
│   │   │   └── daily_nutrition_summary_model.dart
│   │   └── repositories/          CRUD + queries (SOLID: UI never touches Isar)
│   │       ├── user_repository.dart
│   │       ├── food_repository.dart
│   │       ├── favorite_food_repository.dart
│   │       ├── meal_repository.dart
│   │       └── nutrition_repository.dart
│   ├── services/
│   │   ├── storage_service.dart        SharedPreferences (water, theme)
│   │   └── meal_photo_service.dart     Local meal photo storage
│   ├── shared/
│   │   ├── widgets/widgets.dart        GlassCard, RingProgress, AnimatedCounter…
│   │   └── layout/app_shell.dart       Sidebar + bottom nav
│   └── features/
│       ├── dashboard/                  Live nutrition + shortcuts
│       ├── nutrition/
│       │   ├── providers/nutrition_providers.dart  All Riverpod providers
│       │   ├── screens/
│       │   │   ├── nutrition_home_screen.dart      Today's macros + meal cards
│       │   │   ├── meal_detail_screen.dart         Items, totals, photo, CRUD
│       │   │   ├── food_search_screen.dart         Search + favorites tab
│       │   │   ├── favorites_screen.dart           One-tap add to today
│       │   │   └── food_editor_screen.dart         Validated form, auto-scale
│       │   └── widgets/
│       │       ├── macro_ring_card.dart            Macro progress ring
│       │       └── meal_section_card.dart          Meal slot card + helpers
│       ├── workout/                    Clearly-marked placeholder
│       ├── progress/                  Last 7 days calories chart (real data)
│       ├── physique/                  Clearly-marked placeholder
│       ├── achievements/              Streak + milestone list (real data)
│       └── settings/                  Profile + targets + notifications
├── test/
│   └── widget_test.dart               20 unit tests for date/macro/enum logic
├── pubspec.yaml
├── analysis_options.yaml
├── CHANGELOG.md
└── README.md  ← you are here
```

### Design principles

- **Clean Architecture, feature-first.** Each feature owns its `screens/`,
  `widgets/`, and (when needed) `providers/`. Cross-feature dependencies go
  through `data/repositories/`, never through Isar directly.
- **SOLID.** Repositories depend on Isar (DIP); UI depends on repositories
  via Riverpod providers. Each repository has one responsibility (SRP).
  New repositories can be substituted without touching UI (OCP/LSP).
- **Offline-first.** There is no network layer. `dio`, `retrofit`, and the
  Next.js API client were removed. Every read/write goes through Isar.
- **Strong typing & null safety.** All models are typed; nullable fields
  are explicit. The `MealType` enum centralises meal-type strings.
- **Live updates.** A `_generationProvider` StateNotifier is bumped after
  every mutation; all `FutureProvider`s that watch it re-run automatically.
- **No duplicate widgets.** Shared building blocks (`GlassCard`,
  `RingProgress`, `MacroRingCard`, `MealSectionCard`, …) live in
  `shared/widgets/` and `features/nutrition/widgets/`.

### Data model

```
UserModel (singleton, id=1)
   ↳ daily macro + water targets

FoodModel                         FavoriteFoodModel
   name, serving, grams, macros     snapshot of FoodModel at favorite-time
   createdAt, lastUsedAt            unique on foodId

MealModel                         MealItemModel
   mealTypeKey, dateIso             mealId (parent), foodId? (optional ref)
   photoPath?, note?                name, serving, grams, macros (snapshot)
   createdAt, updatedAt             notes?, createdAt

DailyNutritionSummaryModel
   dateIso (unique), calories, proteinG, carbsG, fatG
   itemCount, mealCount, updatedAt
```

**Key decisions:**

1. **MealItem stores macros as consumed, not as a FoodModel reference.** This
   keeps meal history immutable — editing or deleting a FoodModel later does
   not retroactively change past meals. The optional `foodId` is kept for
   "Save as favorite" / "Open in editor" flows.
2. **DailyNutritionSummary is a denormalized cache.** It is recomputed inside
   the same write transaction as the meal mutation, so reads are O(1) and
   streak detection is trivial (`itemCount > 0`).
3. **FavoriteFood stores a macro snapshot** so the favorites list renders
   without joins and stays correct if the underlying FoodModel is later
   edited or deleted.
4. **MealType is stored as a string** (`mealTypeKey`) rather than an Isar
   enum, so adding a new meal type (e.g. `pre_workout`) is forward-compatible
   without a schema migration.
5. **Meal photos are stored under `<app docs>/meal_photos/`** as plain files.
   The path is stored on `MealModel.photoPath`. Photos are deleted when the
   meal is deleted or the photo is replaced.

---

## Prerequisites

- Flutter **3.22+** (stable channel)
- Dart **3.4+**
- Android SDK (for Android builds) — `flutter doctor` will tell you what's missing

```bash
flutter doctor
flutter doctor --android-licenses  # accept Android licenses
```

---

## Run

```bash
cd forge_flutter
flutter pub get
flutter run                   # pick a device when prompted
```

The first launch creates the Isar database under the app's documents
directory and seeds a default user profile.

---

## Code generation

Isar models use `@collection` annotations. The generated `*.g.dart` files
are checked into the repo so a fresh `flutter pub get && flutter run` works
without running `build_runner`. If you change a model:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Test

```bash
flutter test
```

The test suite covers date formatting, macro math, the `MealType` enum, and
`estimate1RM`. Widget/integration tests for the Isar-backed flows will land
with v2.1.

---

## Build a release APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# Per-ABI splits (smaller per-device download):
flutter build apk --release --split-per-abi
```

For Play Store distribution, build an App Bundle:

```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

See the [Play Store signing guide](https://docs.flutter.dev/deployment/android)
for keystore setup.

---

## Feature parity

| Feature                          | Status   |
|----------------------------------|:--------:|
| Dashboard with live macros       | ✅       |
| Nutrition — daily tracking       | ✅       |
| Nutrition — 4 meal types         | ✅       |
| Nutrition — add / edit / delete  | ✅       |
| Nutrition — duplicate item       | ✅       |
| Nutrition — favorites            | ✅       |
| Nutrition — food database        | ✅       |
| Nutrition — food search          | ✅       |
| Nutrition — food editor (validation) | ✅   |
| Nutrition — meal photo (local)   | ✅       |
| Nutrition — remaining calories   | ✅       |
| Progress — 7-day calories chart  | ✅       |
| Achievements — streak milestones | ✅       |
| Settings — profile + targets     | ✅       |
| Dark + light themes              | ✅       |
| Responsive (sidebar / bottom nav)| ✅       |
| Workout module                   | 🚧 v2.1  |
| Physique module                  | 🚧 v2.1  |

---

## Notes & limitations

- **No cloud sync.** All data is local. Use the (planned) Export feature to
  back up before uninstalling.
- **Single-user.** The profile is a singleton row in Isar; there is no
  login or multi-account support.
- **Notifications.** The toggles in Settings are stored but no
  `flutter_local_notifications` scheduling is wired yet.
- **Isar 3.1.0+1** is used because Isar 4 is still in dev preview and not
  recommended for production by the Isar team. Migration to Isar 4 stable
  when it ships should be straightforward (the API is similar).
