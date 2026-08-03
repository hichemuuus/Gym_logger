import 'package:isar/isar.dart';

part 'food_model.g.dart';

/// Reusable food entry in the local food database.
///
/// Stores per-100g macros so the same food can be added to different meals
/// with different serving sizes. The UI converts to actual grams at the
/// moment a [MealItemModel] is created.
///
/// Created either manually by the user (Food Editor) or implicitly the first
/// time they log a custom food in a meal — see [FoodRepository.getOrCreate].
@collection
class FoodModel {
  Id? id;

  /// Lower-cased name used for case-insensitive search and de-duplication.
  @Index(unique: false)
  String nameLower;

  /// Display name (original casing the user typed).
  String name;

  /// Human-readable serving description, e.g. "1 cup (150g)" or "100g".
  String serving;

  /// Default grams for one serving — used as a starting value when the food
  /// is added to a meal; the user can override it per meal item.
  double servingGrams;

  /// Macros per [servingGrams] grams (NOT per 100g).
  double calories;
  double proteinG;
  double carbsG;
  double fatG;

  /// Optional free-form notes (e.g. "Greek yogurt, plain, non-fat").
  String? notes;

  /// ISO timestamp of creation; used to sort "recently used" foods.
  @Index()
  DateTime createdAt;

  /// ISO timestamp of last use; updated whenever a meal item references this
  /// food. Lets us surface "recently used" foods at the top of search.
  @Index()
  DateTime lastUsedAt;

  FoodModel({
    this.id,
    required this.name,
    required this.nameLower,
    required this.serving,
    required this.servingGrams,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.notes,
    required this.createdAt,
    required this.lastUsedAt,
  });

  /// Helper to construct a FoodModel from a display name.
  /// Macros default to 0 and must be filled in by the Food Editor.
  factory FoodModel.create({
    required String name,
    String serving = '100g',
    double servingGrams = 100,
    double calories = 0,
    double proteinG = 0,
    double carbsG = 0,
    double fatG = 0,
    String? notes,
  }) {
    final now = DateTime.now();
    return FoodModel(
      name: name,
      nameLower: name.trim().toLowerCase(),
      serving: serving,
      servingGrams: servingGrams,
      calories: calories,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      notes: notes,
      createdAt: now,
      lastUsedAt: now,
    );
  }
}
