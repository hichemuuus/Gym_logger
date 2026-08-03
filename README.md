# FORGE — Offline-first Gym & Nutrition Tracker

A clean, fast, modern fitness tracker. **No backend, no AI, no account, no
network dependency** — every byte of data lives locally on the device.

> **Status (v2.0):** The Flutter app in `forge_flutter/` has been rewritten
> as an offline-first application. The Next.js backend in `src/` is kept
> for historical reference but is **no longer required** and no longer
> referenced by the Flutter app. The AI service, AI Coach, AI food
> recognition, and AI physique analysis have all been removed.

## What's new in v2.0

- **Offline-first architecture.** All data is stored in an Isar database
  on the device. No HTTP client, no remote API, no account.
- **Complete Nutrition module.** Daily tracking, 4 meal types
  (Breakfast/Lunch/Dinner/Snacks), food database, favorites, meal photos
  (local only), remaining calories, daily macro calculations.
- **Live dashboard** with calories ring, macro chips, water / workout /
  nutrition / progress shortcuts. Everything updates reactively.
- **Material 3** with dark + light themes, responsive (sidebar on tablet+,
  bottom nav on phone).
- **Clean Architecture, feature-first**, SOLID, strong typing, null safety.
- **Zero analyzer issues. 20 unit tests passing.**

See `forge_flutter/CHANGELOG.md` for the full changelog.

## Repo layout

| Path | Purpose |
| --- | --- |
| `forge_flutter/` | **The app.** Flutter + Riverpod + GoRouter + Isar. |
| `src/` | (Deprecated) Next.js backend from v1.x. Kept for reference. |
| `prisma/schema.prisma` | (Deprecated) v1.x database schema. |
| `scripts/` | (Deprecated) v1.x build and seed scripts. |
| `public/` | Static assets (logo, robots.txt, physique placeholders). |

## Quick start

```bash
cd forge_flutter
flutter pub get
flutter run                  # pick a device when prompted
```

The first launch creates the Isar database under the app's documents
directory and seeds a default user profile.

## Run the tests

```bash
cd forge_flutter
flutter test                 # 20 unit tests
```

## Build a release APK

```bash
cd forge_flutter
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

For the Play Store, build an App Bundle:

```bash
flutter build appbundle --release
```

## Roadmap

- **v2.1 — Workout module.** Offline exercise database, set logging
  (reps / weight / RPE / RIR), rest timer overlay, session history, PRs.
- **v2.1 — Physique module.** Local-only progress photos (front / side /
  back), body weight chart, body measurements, US Navy body fat estimate.
- **v2.2 — Export / import.** Backup the Isar database to a `.zip` the
  user can share; restore on a new device.
- **v2.2 — Notifications.** Wire `flutter_local_notifications` to the
  toggles in Settings.
- **v2.2 — Theme picker.** Wire the `theme` field to actually switch
  between system / light / dark.
- **v2.3 — Food database seeding.** Ship a small built-in food database
  (50–100 common foods) so the user has something to search on first launch.

## License

See `LICENSE`.
