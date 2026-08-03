/// App-wide constants & configuration for the offline-first FORGE app.
///
/// All data is stored locally on-device using Isar. There is no remote
/// backend, no AI service, and no network dependency.
library;

import 'package:flutter/material.dart' show IconData, Icons;

class ForgeConstants {
  ForgeConstants._();

  // Animation durations
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 540);

  // XP thresholds
  static const int xpPerLevel = 600;

  // Default macro targets (used until the user sets their own)
  static const int defaultCalorieTarget = 2400;
  static const int defaultProteinTarget = 180;
  static const int defaultCarbTarget = 260;
  static const int defaultFatTarget = 75;
  static const int defaultWaterTargetMl = 3500;

  /// Isar database file name.
  static const String isarDbName = 'forge';

  /// Maximum number of recent foods the food database will return by default.
  static const int maxRecentFoods = 50;

  /// Maximum number of days of meal history used to compute streaks.
  static const int streakWindowDays = 30;
}

/// Supported meal types. Stored as a string in Isar for forward compatibility
/// (avoids needing a schema migration when a new meal type is added).
enum MealType {
  breakfast,
  lunch,
  dinner,
  snacks;

  String get label {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snacks:
        return 'Snacks';
    }
  }

  IconData get icon {
    switch (this) {
      case MealType.breakfast:
        return Icons.egg_outlined;
      case MealType.lunch:
        return Icons.lunch_dining_outlined;
      case MealType.dinner:
        return Icons.dinner_dining_outlined;
      case MealType.snacks:
        return Icons.cookie_outlined;
    }
  }

  /// Stable storage key — never change the order or rename, it is persisted.
  String get key => name;

  static MealType fromKey(String key) {
    return MealType.values.firstWhere(
      (t) => t.key == key,
      orElse: () => MealType.snacks,
    );
  }
}

/// Epley 1RM estimate (used by workout feature, kept here for shared use).
double estimate1RM(double weight, int reps) {
  if (reps <= 1) return weight;
  return (weight * (1 + reps / 30) * 10).roundToDouble() / 10;
}
