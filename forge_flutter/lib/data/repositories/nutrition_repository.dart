import 'package:isar/isar.dart';

import '../../core/constants.dart';
import '../models/isar/daily_nutrition_summary_model.dart';
import '../models/isar/meal_item_model.dart';
import '../models/isar/meal_model.dart';

/// Read and recompute daily nutrition summaries.
///
/// Summaries are denormalized caches: the source of truth is the
/// [MealModel] + [MealItemModel] rows. [recomputeForDate] re-derives the
/// summary for a single date inside a write transaction; it is called by
/// [MealRepository] after every mutation so reads are always O(1).
class NutritionRepository {
  NutritionRepository(this._isar);

  final Isar _isar;

  /// Get the summary for one date, or an empty summary if none exists yet.
  Future<DailyNutritionSummaryModel> getForDate(String dateIso) async {
    final s = await _isar.dailyNutritionSummaryModels
        .where()
        .dateIsoEqualTo(dateIso)
        .findFirst();
    return s ?? DailyNutritionSummaryModel.empty(dateIso);
  }

  /// Get summaries for a date range (inclusive), ordered ascending by date.
  Future<List<DailyNutritionSummaryModel>> getForDateRange(
    String startDateIso,
    String endDateIso,
  ) async {
    return _isar.dailyNutritionSummaryModels
        .filter()
        .dateIsoBetween(startDateIso, endDateIso)
        .sortByDateIso()
        .findAll();
  }

  /// Recompute the summary for [dateIso] from scratch by aggregating all
  /// meal items for that date. Idempotent and safe to call after every
  /// meal mutation.
  Future<DailyNutritionSummaryModel> recomputeForDate(String dateIso) async {
    late DailyNutritionSummaryModel summary;
    await _isar.writeTxn(() async {
      final meals =
          await _isar.mealModels.where().dateIsoEqualTo(dateIso).findAll();
      final mealIds = meals.map((m) => m.id!).toList();
      final items = mealIds.isEmpty
          ? <MealItemModel>[]
          : await _isar.mealItemModels
              .where()
              .anyOf(mealIds, (q, int id) => q.mealIdEqualTo(id))
              .findAll();

      final mealsWithItems = <int, List<MealItemModel>>{};
      for (final item in items) {
        (mealsWithItems[item.mealId] ??= <MealItemModel>[]).add(item);
      }

      final calories = items.fold<int>(0, (s, i) => s + i.calories.round());
      final protein = items.fold<double>(0, (s, i) => s + i.proteinG);
      final carbs = items.fold<double>(0, (s, i) => s + i.carbsG);
      final fat = items.fold<double>(0, (s, i) => s + i.fatG);
      final mealCount =
          mealsWithItems.entries.where((e) => e.value.isNotEmpty).length;

      final existing = await _isar.dailyNutritionSummaryModels
          .where()
          .dateIsoEqualTo(dateIso)
          .findFirst();

      summary = (existing ?? DailyNutritionSummaryModel.empty(dateIso))
        ..calories = calories
        ..proteinG = protein
        ..carbsG = carbs
        ..fatG = fat
        ..itemCount = items.length
        ..mealCount = mealCount
        ..updatedAt = DateTime.now();

      await _isar.dailyNutritionSummaryModels.put(summary);
    });
    return summary;
  }

  /// Current nutrition streak: number of consecutive days (ending today or
  /// yesterday) with at least one logged item.
  Future<int> currentStreak({DateTime? today}) async {
    final now = today ?? DateTime.now();
    var streak = 0;
    for (var i = 0; i < ForgeConstants.streakWindowDays; i++) {
      final date = now.subtract(Duration(days: i));
      final iso = _dateIso(date);
      final s = await getForDate(iso);
      if (s.itemCount > 0) {
        streak++;
      } else {
        // Allow a "grace" today: if today has 0 items yet, keep counting
        // from yesterday without breaking the streak.
        if (i == 0) continue;
        break;
      }
    }
    return streak;
  }

  /// Format a DateTime as yyyy-MM-dd (the storage format for dateIso).
  static String _dateIso(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  /// Format a DateTime as yyyy-MM-dd (the storage format for dateIso).
  static String dateIso(DateTime d) => _dateIso(d);
}
