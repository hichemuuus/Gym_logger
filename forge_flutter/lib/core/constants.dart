/// App-wide constants & configuration.
///
/// 🔧 **API_BASE_URL** — change this to point at your running Next.js backend:
///   • Android emulator:  `http://10.0.2.2:3000`
///   • Physical device:   `http://192.168.1.50:3000` (your dev machine's LAN IP)
///   • Production:        `https://api.your-forge-app.com`
///
/// The backend code lives in the parent Next.js project (`/api/...`).
class ForgeConstants {
  ForgeConstants._();

  /// Base URL for all API requests. Adjust for your environment.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  // Animation durations
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 540);

  // XP thresholds
  static const int xpPerLevel = 600;

  // Default macro targets (used if user has none set)
  static const int defaultCalorieTarget = 2400;
  static const int defaultProteinTarget = 180;
  static const int defaultCarbTarget = 260;
  static const int defaultFatTarget = 75;
  static const int defaultWaterTargetMl = 3500;
}

/// Epley 1RM estimate.
double estimate1RM(double weight, int reps) {
  if (reps <= 1) return weight;
  return (weight * (1 + reps / 30) * 10).roundToDouble() / 10;
}
