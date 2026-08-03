import 'package:isar/isar.dart';

import '../models/isar/favorite_food_model.dart';
import '../models/isar/food_model.dart';

/// CRUD for the user's saved favorite foods.
///
/// Favorites store a macro snapshot at favorite-time (see
/// [FavoriteFoodModel] docs), so the favorites list renders without joins.
/// Each food can only be favorited once (enforced by a unique index on
/// [FavoriteFoodModel.foodId]).
class FavoriteFoodRepository {
  FavoriteFoodRepository(this._isar);

  final Isar _isar;

  /// All favorites, most-recently-favorited first.
  Future<List<FavoriteFoodModel>> all() async {
    return _isar.favoriteFoodModels.where().sortByFavoritedAtDesc().findAll();
  }

  /// Get a favorite by its food id, or null if not favorited.
  Future<FavoriteFoodModel?> byFoodId(int foodId) async {
    return _isar.favoriteFoodModels.where().foodIdEqualTo(foodId).findFirst();
  }

  /// Returns true if the given food is already favorited.
  Future<bool> isFavorite(int foodId) async => (await byFoodId(foodId)) != null;

  /// Add [food] to favorites. If already favorited, the existing entry is
  /// updated with the food's current macros (re-snapshot). Returns the
  /// resulting favorite row.
  Future<FavoriteFoodModel> add(FoodModel food) async {
    final fav = FavoriteFoodModel.fromFood(food);
    await _isar.writeTxn(() async {
      await _isar.favoriteFoodModels.put(fav);
    });
    return fav;
  }

  /// Remove a favorite by its food id. Returns true if a row was deleted.
  Future<bool> removeByFoodId(int foodId) async {
    late bool removed;
    await _isar.writeTxn(() async {
      final fav = await _isar.favoriteFoodModels
          .where()
          .foodIdEqualTo(foodId)
          .findFirst();
      removed = fav != null && await _isar.favoriteFoodModels.delete(fav.id!);
    });
    return removed;
  }

  /// Toggle the favorite state for [food]. Returns `true` if the food is
  /// now favorited, `false` if it was just un-favorited.
  Future<bool> toggleFavorite(FoodModel food) async {
    final existing = await byFoodId(food.id!);
    if (existing != null) {
      await removeByFoodId(food.id!);
      return false;
    }
    await add(food);
    return true;
  }
}
