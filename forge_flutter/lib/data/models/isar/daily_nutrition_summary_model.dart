import 'package:isar/isar.dart';

part 'daily_nutrition_summary_model.g.dart';

/// Cached daily macro totals for one calendar date.
///
/// The summary is a denormalized cache of the totals computed from all
/// [MealModel] + [MealItemModel] rows for a given date. We recompute it
/// inside the same transaction whenever a meal or item is created/edited/
/// deleted, so reading today's totals is always O(1) (no aggregation query
/// needed).
///
/// Storing one summary row per day also makes historical charts cheap and
/// makes streak detection trivial (a day with > 0 calories counts as a
/// "tracked" day).
@collection
class DailyNutritionSummaryModel {
  Id? id;

  /// Calendar date (yyyy-MM-dd). Unique so we can upsert.
  @Index(unique: true, replace: true)
  String dateIso;

  /// Sum of all calories consumed that day across all meals.
  int calories;

  /// Sum of all protein grams.
  double proteinG;

  /// Sum of all carbohydrate grams.
  double carbsG;

  /// Sum of all fat grams.
  double fatG;

  /// Number of meal items logged that day (used for streak / "did I track
  /// today" checks).
  int itemCount;

  /// Number of meals (slots) that have at least one item.
  int mealCount;

  /// Last time this summary was recomputed.
  DateTime updatedAt;

  DailyNutritionSummaryModel({
    this.id,
    required this.dateIso,
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.itemCount = 0,
    this.mealCount = 0,
    required this.updatedAt,
  });

  /// A fresh, zeroed summary for a given date.
  factory DailyNutritionSummaryModel.empty(String dateIso) =>
      DailyNutritionSummaryModel(
        dateIso: dateIso,
        updatedAt: DateTime.now(),
      );
}
