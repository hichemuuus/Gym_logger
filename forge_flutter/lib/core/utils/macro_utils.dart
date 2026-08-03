/// Macro helpers shared across the nutrition feature.
library;

/// A bundle of macro totals for one meal or one day.
class MacroTotals {
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;

  const MacroTotals({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });

  static const MacroTotals zero = MacroTotals(
    calories: 0,
    proteinG: 0,
    carbsG: 0,
    fatG: 0,
  );

  MacroTotals operator +(MacroTotals other) => MacroTotals(
        calories: calories + other.calories,
        proteinG: proteinG + other.proteinG,
        carbsG: carbsG + other.carbsG,
        fatG: fatG + other.fatG,
      );

  /// Remaining = target - eaten. Negative means over budget.
  MacroTotals remainingAgainst(MacroTotals target) => MacroTotals(
        calories: target.calories - calories,
        proteinG: target.proteinG - proteinG,
        carbsG: target.carbsG - carbsG,
        fatG: target.fatG - fatG,
      );

  /// Progress 0..1 (clamped) for a given target.
  double progressFor(double target, double value) {
    if (target <= 0) return 0;
    return (value / target).clamp(0.0, 1.0);
  }
}

/// Scale per-serving macros to a different gram amount.
///
/// [foodCalories] / [foodGrams] is the per-gram calorie density; multiply
/// by [targetGrams] to get the scaled value. Returns 0 when the food's
/// serving grams is 0 (avoids NaN).
double scaleMacro({
  required double foodValue,
  required double foodGrams,
  required double targetGrams,
}) {
  if (foodGrams <= 0) return foodValue;
  return foodValue * (targetGrams / foodGrams);
}
