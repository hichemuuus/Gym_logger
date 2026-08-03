# FORGE — Flutter port (Android APK)

A production-grade Flutter port of the FORGE AI Gym Logger & Nutrition Coach.
This directory contains the complete Flutter source code. It talks to the
existing Next.js backend (in the parent directory) for all API and AI calls.

> **Status:** All 8 screens implemented (Dashboard, Workout, Nutrition,
> Progress, Physique, AI Coach, Achievements, Settings), AI food recognition,
> AI physique analysis, and AI coach chat all wired through the Next.js API.
> Design system matches the web app (dark-first, lime accent, glassmorphism).

---

## Architecture

```
forge_flutter/
├── android/                  Android shell (manifest, gradle, MainActivity)
├── lib/
│   ├── main.dart             Entry point — locks portrait, sets up overlays
│   ├── app.dart              MaterialApp + router + theme
│   ├── core/
│   │   ├── constants.dart    🔧 API_BASE_URL — change this for your setup
│   │   ├── theme.dart        ForgeColors ThemeExtension + Material 3 theme
│   │   ├── router.dart       GoRouter routes + nav items
│   │   └── api_client.dart   Dio provider + fetchJson helper
│   ├── data/
│   │   ├── models/models.dart         Plain Dart models with fromJson
│   │   └── providers/providers.dart   Riverpod FutureProvider for each domain
│   ├── services/
│   │   ├── ai_service.dart            Wraps /api/ai/* endpoints
│   │   ├── auth_service.dart          Secure token storage + AuthController
│   │   └── storage_service.dart       SharedPreferences (water, draft workout)
│   ├── shared/
│   │   ├── widgets/widgets.dart       GlassCard, RingProgress, AnimatedCounter…
│   │   └── layout/app_shell.dart      Sidebar + bottom nav + rest timer overlay
│   └── features/
│       ├── auth/login_screen.dart     Login / register + token handling
│       ├── dashboard/dashboard_screen.dart
│       ├── workout/workout_screen.dart
│       ├── nutrition/nutrition_screen.dart
│       ├── progress/progress_screen.dart
│       ├── physique/physique_screen.dart
│       ├── coach/coach_screen.dart
│       ├── achievements/achievements_screen.dart
│       └── settings/settings_screen.dart
├── pubspec.yaml
└── README.md  ← you are here
```

---

## Prerequisites

Install Flutter **3.22+** (stable channel) on your dev machine:

- **macOS / Linux**: `brew install --cask flutter` or download from
  https://docs.flutter.dev/get-started/install
- **Windows**: download the installer from the same URL.

Verify with:
```bash
flutter doctor
```
You need ✓ for at least: Flutter, Android toolchain, Android Studio (or VS Code).
Accept Android licenses:
```bash
flutter doctor --android-licenses
```

---

## 1. Start the backend (Next.js API)

The Flutter app is a client — it needs the Next.js API running somewhere
reachable from the Android device/emulator.

### Option A — Run the bundled Next.js backend locally
From the parent project root (`/home/z/my-project/`):
```bash
bun install      # already done in this sandbox
bun run dev      # starts on http://localhost:3000
```

### Option B — Deploy to production
Deploy the parent Next.js project to Vercel / Render / Railway / your own
server. Note the HTTPS URL, e.g. `https://api.your-forge.app`.

---

## 2. Configure the API URL

Edit `lib/core/constants.dart`:

```dart
static const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:3000',  // ← change this
);
```

Choose the right value for your setup:

| Setup                              | API_BASE_URL                      |
|------------------------------------|-----------------------------------|
| Android emulator + local backend   | `http://10.0.2.2:3000`            |
| Physical device + local backend    | `http://192.168.1.50:3000` (your PC's LAN IP) |
| Production backend                 | `https://api.your-forge.app`      |

You can also override at build time without editing the file:
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:3000
```

---

## 3. Install Flutter dependencies

```bash
cd forge_flutter
flutter pub get
```

---

## 4. Run on a device / emulator

> **First launch:** the app opens on the login screen. Log in with the seed
> demo user (`alex@forge.app` / `password` — see the parent README) or create
> an account with Register. The token is stored in `flutter_secure_storage`
> and the app stays logged in across restarts.

### Android emulator
1. Open Android Studio → Device Manager → create a Pixel 7 emulator (API 34).
2. Start the emulator.
3. Make sure your Next.js backend is running on `localhost:3000` on your PC.
4. Run:
   ```bash
   flutter run
   ```

### Physical Android device
1. Enable Developer Options → USB debugging on the device.
2. Plug it in via USB. Verify with `flutter devices`.
3. Make sure both the device and your PC are on the same Wi-Fi.
4. Set the API URL to your PC's LAN IP (see step 2).
5. Run:
   ```bash
   flutter run --dart-define=API_BASE_URL=http://YOUR_PC_IP:3000
   ```

---

## 5. Build a downloadable APK

### Debug APK (fast, no signing setup needed)
```bash
flutter build apk --debug
```
Output: `build/app/outputs/flutter-apk/app-debug.apk`
Install on a device:
```bash
adb install build/app/outputs/flutter-apk/app-debug.apk
```

### Release APK (smaller, optimized, ready to share)
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

This is configured to use the debug signing key by default (so the build
doesn't fail on a fresh machine). To publish on the Play Store, generate
your own upload keystore and configure it in
`android/app/build.gradle` → `signingConfigs`.

### Split per ABI (smaller APKs, one per CPU architecture)
```bash
flutter build apk --release --split-per-abi
```
Outputs three APKs:
- `app-armeabi-v7a-release.apk` (32-bit ARM — older devices)
- `app-arm64-v8a-release.apk` (64-bit ARM — most modern phones)
- `app-x86_64-release.apk` (emulators)

For most users, share the `arm64-v8a` APK.

### Build with a production API URL
```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://api.your-forge.app
```

---

## 6. Troubleshooting

**`No connected devices`**
Run `flutter devices` to confirm an emulator is running or a physical device
is detected via USB.

**`SocketException: Connection refused` (emulator)**
Make sure the Next.js dev server is running on your PC's port 3000, and that
you're using `http://10.0.2.2:3000` (not `localhost` or `127.0.0.1` — those
refer to the emulator itself).

**`SocketException: Connection refused` (physical device)**
- Both device and PC must be on the same Wi-Fi.
- Use your PC's LAN IP, e.g. `http://192.168.1.50:3000`.
- On macOS: System Settings → Network → Wi-Fi → Details → IP address.
- On Windows: `ipconfig` in cmd.
- Make sure your PC firewall allows inbound on port 3000.

**`Cleartext HTTP traffic not permitted`**
Cleartext HTTP is only allowed for local development hosts (`10.0.2.2`,
`localhost`, `127.0.0.1`) via `android:networkSecurityConfig`
(`android/app/src/main/res/xml/network_security_config.xml`). If you connect
to a dev backend on your PC's LAN IP, add that IP to the config file's
domain list. Production backends must use HTTPS (enforced by default).

**Camera permission denied**
On Android 13+ the user is prompted at runtime. The manifest requests
`android.permission.CAMERA`. If you skipped the prompt, go to system settings
and grant camera permission to FORGE.

**Image picker crashes on Android 13+**
Make sure you're using `image_picker: ^1.1.2` or newer (already in pubspec).
The manifest includes the required `<queries>` block for gallery apps.

**Build fails on `minSdk`**
The pubspec requires `minSdk = 23` (Android 6.0). 99% of devices in 2025
support this. If you need to support older devices, lower it in
`android/app/build.gradle` and test that all plugins still work.

**Release APK won't install**
The release build is signed with the debug keystore, which works for sideloading
but not for upgrading over a previous install signed with a different key.
Uninstall the old version first: `adb uninstall com.forge.app`.

---

## 7. Going to production / Play Store

1. **Generate a release keystore** (one-time):
   ```bash
   keytool -genkey -v -keystore ~/forge-upload.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias forge
   ```

2. **Add `android/key.properties`**:
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=forge
   storeFile=/Users/YOU/forge-upload.jks
   ```
   (this file is gitignored)

3. **Update `android/app/build.gradle`** signing config:
   ```gradle
   def keystoreProperties = new Properties()
   def keystorePropertiesFile = rootProject.file("key.properties")
   if (keystorePropertiesFile.exists()) {
       keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
   }
   android {
       // ...
       signingConfigs {
           release {
               keyAlias keystoreProperties['keyAlias']
               keyPassword keystoreProperties['keyPassword']
               storeFile file(keystoreProperties['storeFile'])
               storePassword keystoreProperties['storePassword']
           }
       }
       buildTypes {
           release {
               signingConfig signingConfigs.release
               minifyEnabled true
               shrinkResources true
           }
       }
   }
   ```

4. **Build the App Bundle** (preferred by Play Store):
   ```bash
   flutter build appbundle --release \
     --dart-define=API_BASE_URL=https://api.your-forge.app
   ```
   Output: `build/app/outputs/bundle/release/app-release.aab`

5. Upload to the Play Console.

6. **Lock down the manifest**: HTTPS-only is enforced by the network security
   config; make sure your production `API_BASE_URL` starts with `https://`.

---

## 8. Feature parity with the web app

| Feature                     | Web (Next.js) | Flutter |
|-----------------------------|:---:|:---:|
| Dashboard with rings        | ✓   | ✓   |
| Quick actions               | ✓   | ✓   |
| AI Coach insight preview    | ✓   | ✓   |
| Consistency bars            | ✓   | ✓   |
| 30-day volume sparkline     | ✓   | ✓   |
| Active workout logger       | ✓   | ✓   |
| Exercise library + search   | ✓   | ✓   |
| Muscle filter               | ✓   | ✓   |
| Set tracking (weight/reps/RPE) | ✓ | ✓ |
| PR detection + badge        | ✓   | ✓   |
| Rest timer overlay          | ✓   | ✓   |
| Workout history (expandable)| ✓   | ✓   |
| AI food recognition (camera)| ✓   | ✓   |
| Manual meal entry           | ✓   | ✓   |
| Water tracker               | ✓   | ✓   |
| Today's meals               | ✓   | ✓   |
| Recent meals history        | ✓   | ✓   |
| Body composition chart      | ✓   | ✓   |
| Calories + protein area     | ✓   | ✓   |
| 1RM progression (multi-line)| ✓   | ✓   |
| Volume bars                 | ✓   | ✓   |
| Muscle radar                | ✓   | ✓   |
| Plateau detection           | ✓   | ✓   |
| Physique photo timeline     | ✓   | ✓   |
| AI physique analysis        | ✓   | ✓   |
| Body stats with deltas      | ✓   | ✓   |
| AI coach chat (markdown)    | ✓   | ✓   |
| Suggested prompts           | ✓   | ✓   |
| Optimistic message rendering| ✓   | ✓   |
| Achievements grid           | ✓   | ✓   |
| Level + XP card             | ✓   | ✓   |
| Settings (profile, targets) | ✓   | ✓   |
| Notification toggles        | ✓   | ✓   |
| Dark mode (default)         | ✓   | ✓   |
| Glassmorphism cards         | ✓   | ✓   |
| Animated rings + counters   | ✓   | ✓   |
| Mobile bottom nav           | ✓   | ✓   |
| Tablet sidebar              | ✓   | ✓   |

---

## 9. Distributing the APK (GitHub Releases)

The repo ships a CI workflow (`.github/workflows/release-apk.yml`) that builds
signed release APKs and attaches them to a GitHub Release. This is the
recommended distribution channel — no MediaFire links, versioned, free.

### One-time setup (do this before your first release)

1. **Back up the keystore.** `android/app/forge-release.keystore` and
   `android/key.properties` are gitignored and never leave your machine. If
   they are lost, existing installs can never be updated — store a copy in a
   password manager / private storage.
2. **Add the keystore to GitHub Secrets** (repo → Settings → Secrets and
   variables → Actions):
   - `ANDROID_KEYSTORE_BASE64` — contents of `forge-release.keystore` encoded
     as base64: `certutil -encode forge-release.keystore out.b64` (Windows) or
     `base64 -w0 forge-release.keystore` (Linux/macOS), then paste the one-line
     output (without the `BEGIN CERTIFICATE` wrappers if using certutil — the
     workflow expects raw base64 of the file).
   - `KEYSTORE_PASSWORD` / `KEY_PASSWORD` / `KEY_ALIAS` — the values from
     `android/key.properties`.

### Releasing

1. Point the app at your public backend by setting the repo **variable**
   `API_BASE_URL` (Settings → Secrets and variables → Actions → Variables)
   to your hosted HTTPS API, e.g. `https://api.forge.app`. The workflow
   injects it via `--dart-define`; until you set it, builds fall back to the
   emulator default (`http://10.0.2.2:3000`).
2. Bump `version:` in `pubspec.yaml` (e.g. `1.1.0+2`).
3. Tag and push:
   `git tag v1.1.0 && git push origin v1.1.0`
4. The workflow builds the universal APK plus per-ABI splits, uploads them to
   the Release, and users install by enabling "Install unknown apps" for their
   browser/downloader. Play Protect may warn — expected for sideloaded apps.

> For Google Play, replace this with an AAB (`flutter build appbundle`) and
> the Play Console upload — the same keystore is used.

---

## 10. Notes & limitations

- **Offline-first**: not implemented in this port. The Flutter app makes live
  HTTP calls to the backend. Adding Drift (SQLite) for offline caching is a
  future enhancement — the web app uses TanStack Query for a similar purpose
  but is also online-only.
- **Authentication**: JWT auth is implemented end to end — login/register
  screens, Bearer token interceptor in `core/api_client.dart`, token persisted
  in `flutter_secure_storage`, router guard redirecting to `/login`, and a
  Log out button in the settings screen. A 401 on any request clears the
  token and returns you to the login screen.
- **Push notifications**: the settings screen exposes toggles but no
  `flutter_local_notifications` scheduling is wired. Add this if you want
  real workout/hydration reminders.
- **Camera capture** (vs gallery): the sheets currently use
  `ImageSource.gallery` for reliability across Android versions. To let users
  take a photo directly, switch to `ImageSource.camera` — the CAMERA permission
  is already in the manifest.
- **Image transmission**: photos are sent as base64 data URLs to the Next.js
  API, which forwards them to the VLM. This works but uses more bandwidth than
  a multipart upload. If you have many photos, consider uploading to S3 /
  Cloudflare R2 first and passing the resulting URL.
