import 'package:isar/isar.dart';

import '../models/isar/food_model.dart';
import '../models/isar/meal_item_model.dart';

/// Local food database CRUD + search.
///
/// The food database holds reusable food entries the user has created via
/// the Food Editor or implicitly the first time they log a custom meal item.
/// Each entry stores macros **per serving** (see [FoodModel]).
class FoodRepository {
  FoodRepository(this._isar);

  final Isar _isar;

  // ─── Queries ────────────────────────────────────────────────────────────

  /// All foods, most-recently-used first.
  Future<List<FoodModel>> all() async {
    return _isar.foodModels.where().sortByLastUsedAtDesc().findAll();
  }

  /// Recently used foods (capped at [limit]).
  Future<List<FoodModel>> recent({int limit = 50}) async {
    return _isar.foodModels
        .where()
        .sortByLastUsedAtDesc()
        .limit(limit)
        .findAll();
  }

  /// Case-insensitive substring search on food name.
  Future<List<FoodModel>> search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return recent();
    return _isar.foodModels
        .filter()
        .nameLowerContains(q)
        .sortByLastUsedAtDesc()
        .findAll();
  }

  /// Get a food by id. Returns null if missing or id is null.
  Future<FoodModel?> byId(int? id) async {
    if (id == null) return null;
    return _isar.foodModels.get(id);
  }

  // ─── Mutations ──────────────────────────────────────────────────────────

  /// Insert or update a food. Returns the saved row (with id assigned).
  Future<FoodModel> upsert(FoodModel food) async {
    food.nameLower = food.name.trim().toLowerCase();
    food.lastUsedAt = DateTime.now();
    await _isar.writeTxn(() async {
      await _isar.foodModels.put(food);
    });
    return food;
  }

  /// Delete a food by id. Returns true if a row was deleted.
  Future<bool> delete(int id) async {
    late bool removed;
    await _isar.writeTxn(() async {
      removed = await _isar.foodModels.delete(id);
    });
    return removed;
  }

  /// Find an existing food by case-insensitive exact name match, or create
  /// a new one. Used by "promote meal item to food" flows.
  Future<FoodModel> getOrCreate({
    required String name,
    required double grams,
    required double calories,
    required double proteinG,
    required double carbsG,
    required double fatG,
    String serving = '',
    String? notes,
  }) async {
    final lower = name.trim().toLowerCase();
    final existing =
        await _isar.foodModels.where().nameLowerEqualTo(lower).findFirst();
    if (existing != null) {
      // Touch last-used timestamp so it bubbles to the top of recents.
      existing.lastUsedAt = DateTime.now();
      return upsert(existing);
    }
    final serving_ = serving.isEmpty ? '${grams.toStringAsFixed(0)}g' : serving;
    final food = FoodModel.create(
      name: name.trim(),
      serving: serving_,
      servingGrams: grams,
      calories: calories,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      notes: notes,
    );
    return upsert(food);
  }

  /// Mark a food as just-used (e.g. when added to a meal). Cheap no-op write
  /// that bumps the recents ordering.
  Future<void> touch(int foodId) async {
    final food = await _isar.foodModels.get(foodId);
    if (food == null) return;
    food.lastUsedAt = DateTime.now();
    await _isar.writeTxn(() async {
      await _isar.foodModels.put(food);
    });
  }

  /// Promote a [MealItemModel] into a [FoodModel]. Macros are taken as-is
  /// from the item (already scaled to the item's [MealItemModel.grams]).
  Future<FoodModel> promoteFromMealItem(MealItemModel item) {
    return getOrCreate(
      name: item.name,
      grams: item.grams,
      calories: item.calories,
      proteinG: item.proteinG,
      carbsG: item.carbsG,
      fatG: item.fatG,
      serving: item.serving,
      notes: item.notes,
    );
  }
}
