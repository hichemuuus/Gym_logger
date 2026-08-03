import 'package:isar/isar.dart';

import 'food_model.dart';

part 'favorite_food_model.g.dart';

/// A user-saved favorite food.
///
/// Favorites are a thin reference to a [FoodModel] plus a snapshot of the
/// macros at the time the favorite was saved — so the favorites list renders
/// instantly without an extra join, and remains correct even if the
/// underlying FoodModel is later edited or deleted.
///
/// A unique index on [foodId] ensures each food can only be favorited once.
/// Trying to re-favorite an already-favorited food is a no-op (see
/// [FavoriteFoodRepository.toggleFavorite]).
@collection
class FavoriteFoodModel {
  Id? id;

  @Index(unique: true, replace: true)
  final int foodId;

  /// Snapshot of the food's display name at favorite-time.
  String name;

  /// Snapshot of the food's serving description at favorite-time.
  String serving;

  /// Snapshot of serving grams at favorite-time.
  double servingGrams;

  /// Snapshot of macros per serving at favorite-time.
  double calories;
  double proteinG;
  double carbsG;
  double fatG;

  /// Snapshot of optional notes at favorite-time.
  String? notes;

  @Index()
  DateTime favoritedAt;

  FavoriteFoodModel({
    this.id,
    required this.foodId,
    required this.name,
    required this.serving,
    required this.servingGrams,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.notes,
    required this.favoritedAt,
  });

  /// Build a favorite snapshot from a [FoodModel].
  factory FavoriteFoodModel.fromFood(FoodModel food) => FavoriteFoodModel(
        foodId: food.id!,
        name: food.name,
        serving: food.serving,
        servingGrams: food.servingGrams,
        calories: food.calories,
        proteinG: food.proteinG,
        carbsG: food.carbsG,
        fatG: food.fatG,
        notes: food.notes,
        favoritedAt: DateTime.now(),
      );
}
