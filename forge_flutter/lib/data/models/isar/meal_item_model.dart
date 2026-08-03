import 'package:isar/isar.dart';

part 'meal_item_model.g.dart';

/// One food entry inside a [MealModel].
///
/// A meal item stores the food's macros **as actually consumed** (i.e. scaled
/// to the [grams] the user ate), NOT a reference to [FoodModel] with a
/// multiplier. This is intentional:
///
///   - It keeps meal history immutable: editing or deleting the underlying
///     FoodModel later does not retroactively change past meals.
///   - It allows ad-hoc items that have no FoodModel at all (the user typed
///     them in once and never saved them to the food database).
///
/// When the user wants to "Save as favorite" or "Add to food database", the
/// UI can promote a MealItem to a FoodModel — see [FoodRepository.getOrCreate].
@collection
class MealItemModel {
  Id? id;

  /// Parent meal id. Indexed for fast per-meal queries.
  @Index()
  int mealId;

  /// Optional reference to the source FoodModel. May be null for ad-hoc items.
  @Index()
  int? foodId;

  /// Snapshot of the food name at the time of logging.
  String name;

  /// Snapshot of the serving description (e.g. "1 cup", "100g").
  String serving;

  /// The actual grams consumed for this item.
  double grams;

  /// Macros for this item, scaled to [grams].
  double calories;
  double proteinG;
  double carbsG;
  double fatG;

  /// Optional free-form note for this specific item.
  String? notes;

  /// ISO timestamp of creation (used for stable ordering inside a meal).
  DateTime createdAt;

  MealItemModel({
    this.id,
    required this.mealId,
    this.foodId,
    required this.name,
    required this.serving,
    required this.grams,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.notes,
    required this.createdAt,
  });
}
