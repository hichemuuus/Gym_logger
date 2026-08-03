import 'package:collection/collection.dart';
import 'package:isar/isar.dart';

import '../../core/constants.dart';
import '../models/isar/food_model.dart';
import '../models/isar/meal_item_model.dart';
import '../models/isar/meal_model.dart';
import 'nutrition_repository.dart';

export '../models/isar/food_model.dart' show FoodModel;

/// Input used when creating or updating a meal item via [MealRepository].
///
/// We use a dedicated input class instead of passing a [MealItemModel]
/// directly so the UI never has to deal with the parent [mealId] field —
/// the repository injects it.
class MealItemInput {
  final int? foodId;
  final String name;
  final String serving;
  final double grams;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final String? notes;

  const MealItemInput({
    this.foodId,
    required this.name,
    required this.serving,
    required this.grams,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.notes,
  });

  factory MealItemInput.fromFood(FoodModel food, {double? gramsOverride}) {
    final grams = gramsOverride ?? food.servingGrams;
    final scale = food.servingGrams <= 0 ? 1.0 : grams / food.servingGrams;
    return MealItemInput(
      foodId: food.id,
      name: food.name,
      serving: food.serving,
      grams: grams,
      calories: food.calories * scale,
      proteinG: food.proteinG * scale,
      carbsG: food.carbsG * scale,
      fatG: food.fatG * scale,
      notes: food.notes,
    );
  }
}

/// A meal with its items, returned by [MealRepository.getMealWithItems].
class MealWithItems {
  final MealModel meal;
  final List<MealItemModel> items;

  const MealWithItems({required this.meal, required this.items});

  /// Sum of all item calories.
  int get totalCalories => items.fold<int>(0, (s, i) => s + i.calories.round());

  /// Sum of all item protein.
  double get totalProteinG => items.fold(0.0, (s, i) => s + i.proteinG);

  /// Sum of all item carbs.
  double get totalCarbsG => items.fold(0.0, (s, i) => s + i.carbsG);

  /// Sum of all item fat.
  double get totalFatG => items.fold(0.0, (s, i) => s + i.fatG);
}

/// Read and mutate meals + their items.
///
/// Every mutation that changes totals also refreshes the
/// [DailyNutritionSummaryModel] row for the affected date, so daily totals
/// are always O(1) to read.
class MealRepository {
  MealRepository(this._isar, this._nutrition);

  final Isar _isar;
  final NutritionRepository _nutrition;

  // ─── Queries ────────────────────────────────────────────────────────────

  /// Find a meal by (date, type), or null.
  Future<MealModel?> findMeal({
    required String dateIso,
    required MealType mealType,
  }) async {
    return _isar.mealModels
        .where()
        .dateIsoEqualTo(dateIso)
        .filter()
        .mealTypeKeyEqualTo(mealType.key)
        .findFirst();
  }

  /// Get a meal and all its items. If the meal does not exist, returns null.
  Future<MealWithItems?> getMealWithItems(int mealId) async {
    final meal = await _isar.mealModels.get(mealId);
    if (meal == null) return null;
    final items = await _isar.mealItemModels
        .where()
        .mealIdEqualTo(mealId)
        .sortByCreatedAt()
        .findAll();
    return MealWithItems(meal: meal, items: items);
  }

  /// Get a meal for (date, type) with its items, or null.
  Future<MealWithItems?> getMealByDateAndType({
    required String dateIso,
    required MealType mealType,
  }) async {
    final meal = await findMeal(dateIso: dateIso, mealType: mealType);
    if (meal == null) return null;
    return getMealWithItems(meal.id!);
  }

  /// Get all four meals for a date, with their items. Meals with no items
  /// are returned as empty [MealWithItems] (synthetic, unsaved meal rows)
  /// so the UI always has a slot to render into.
  Future<List<MealWithItems>> getMealsForDate(String dateIso) async {
    final meals =
        await _isar.mealModels.where().dateIsoEqualTo(dateIso).findAll();

    final byType = {for (final m in meals) m.mealTypeKey: m};

    final result = <MealWithItems>[];
    for (final type in MealType.values) {
      final meal = byType[type.key];
      if (meal == null) {
        // Synthetic placeholder — not persisted until first item is added.
        final placeholder = MealModel.create(
          mealTypeKey: type.key,
          dateIso: dateIso,
        );
        result.add(MealWithItems(meal: placeholder, items: const []));
      } else {
        final items = await _isar.mealItemModels
            .where()
            .mealIdEqualTo(meal.id!)
            .sortByCreatedAt()
            .findAll();
        result.add(MealWithItems(meal: meal, items: items));
      }
    }
    return result;
  }

  /// Get meals across a date range (inclusive), most-recent first.
  /// Used by history / streak views.
  Future<List<MealWithItems>> getMealsForDateRange(
    String startDateIso,
    String endDateIso,
  ) async {
    final meals = await _isar.mealModels
        .filter()
        .dateIsoBetween(startDateIso, endDateIso)
        .sortByDateIsoDesc()
        .thenByCreatedAtDesc()
        .findAll();

    final allItems = await _isar.mealItemModels.where().findAll();

    final itemsByMeal = allItems.groupListsBy((i) => i.mealId);
    return meals.map((m) {
      final items = (itemsByMeal[m.id!] ?? const <MealItemModel>[]).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return MealWithItems(meal: m, items: items);
    }).toList();
  }

  // ─── Mutations ──────────────────────────────────────────────────────────

  /// Add an item to a meal, creating the meal row if it doesn't exist yet.
  /// Returns the updated [MealWithItems].
  Future<MealWithItems> addItem({
    required String dateIso,
    required MealType mealType,
    required MealItemInput input,
  }) async {
    late final MealWithItems result;
    await _isar.writeTxn(() async {
      var meal = await findMeal(dateIso: dateIso, mealType: mealType);
      if (meal == null) {
        meal = MealModel.create(
          mealTypeKey: mealType.key,
          dateIso: dateIso,
        );
        await _isar.mealModels.put(meal);
      } else {
        meal.updatedAt = DateTime.now();
        await _isar.mealModels.put(meal);
      }
      final item = MealItemModel(
        mealId: meal.id!,
        foodId: input.foodId,
        name: input.name,
        serving: input.serving,
        grams: input.grams,
        calories: input.calories,
        proteinG: input.proteinG,
        carbsG: input.carbsG,
        fatG: input.fatG,
        notes: input.notes,
        createdAt: DateTime.now(),
      );
      await _isar.mealItemModels.put(item);
      final items = await _isar.mealItemModels
          .where()
          .mealIdEqualTo(meal.id!)
          .sortByCreatedAt()
          .findAll();
      result = MealWithItems(meal: meal, items: items);
    });
    await _nutrition.recomputeForDate(dateIso);
    return result;
  }

  /// Edit an existing meal item. Returns the updated [MealWithItems] for the
  /// item's parent meal, or null if the item was not found.
  Future<MealWithItems?> editItem(int itemId, MealItemInput input) async {
    late final MealWithItems? result;
    await _isar.writeTxn(() async {
      final item = await _isar.mealItemModels.get(itemId);
      if (item == null) {
        result = null;
        return;
      }
      item
        ..foodId = input.foodId
        ..name = input.name
        ..serving = input.serving
        ..grams = input.grams
        ..calories = input.calories
        ..proteinG = input.proteinG
        ..carbsG = input.carbsG
        ..fatG = input.fatG
        ..notes = input.notes;
      await _isar.mealItemModels.put(item);

      final meal = await _isar.mealModels.get(item.mealId);
      if (meal == null) {
        result = null;
        return;
      }
      meal.updatedAt = DateTime.now();
      await _isar.mealModels.put(meal);
      final items = await _isar.mealItemModels
          .where()
          .mealIdEqualTo(meal.id!)
          .sortByCreatedAt()
          .findAll();
      result = MealWithItems(meal: meal, items: items);
    });
    final dateIso = result?.meal.dateIso;
    if (dateIso != null) {
      await _nutrition.recomputeForDate(dateIso);
    }
    return result;
  }

  /// Delete a meal item by id. Returns the parent meal's updated
  /// [MealWithItems], or null if the item was not found.
  Future<MealWithItems?> deleteItem(int itemId) async {
    late final MealWithItems? result;
    await _isar.writeTxn(() async {
      final item = await _isar.mealItemModels.get(itemId);
      if (item == null) {
        result = null;
        return;
      }
      final mealId = item.mealId;
      await _isar.mealItemModels.delete(itemId);

      final meal = await _isar.mealModels.get(mealId);
      if (meal == null) {
        result = null;
        return;
      }
      // If the meal has no remaining items, delete the meal row too — keeps
      // the database tidy and the UI's "empty meal" rendering consistent.
      final remaining =
          await _isar.mealItemModels.where().mealIdEqualTo(mealId).count();
      if (remaining == 0) {
        await _isar.mealModels.delete(mealId);
        result = MealWithItems(
          meal: MealModel.create(
            mealTypeKey: meal.mealTypeKey,
            dateIso: meal.dateIso,
          ),
          items: const [],
        );
        return;
      }
      meal.updatedAt = DateTime.now();
      await _isar.mealModels.put(meal);
      final items = await _isar.mealItemModels
          .where()
          .mealIdEqualTo(mealId)
          .sortByCreatedAt()
          .findAll();
      result = MealWithItems(meal: meal, items: items);
    });
    final dateIso = result?.meal.dateIso;
    if (dateIso != null) {
      await _nutrition.recomputeForDate(dateIso);
    }
    return result;
  }

  /// Duplicate a meal item (same macros, new row). Returns the updated
  /// [MealWithItems] for the parent meal.
  Future<MealWithItems?> duplicateItem(int itemId) async {
    late final MealWithItems? result;
    await _isar.writeTxn(() async {
      final original = await _isar.mealItemModels.get(itemId);
      if (original == null) {
        result = null;
        return;
      }
      final copy = MealItemModel(
        mealId: original.mealId,
        foodId: original.foodId,
        name: original.name,
        serving: original.serving,
        grams: original.grams,
        calories: original.calories,
        proteinG: original.proteinG,
        carbsG: original.carbsG,
        fatG: original.fatG,
        notes: original.notes,
        createdAt: DateTime.now(),
      );
      await _isar.mealItemModels.put(copy);

      final meal = await _isar.mealModels.get(original.mealId);
      if (meal == null) {
        result = null;
        return;
      }
      meal.updatedAt = DateTime.now();
      await _isar.mealModels.put(meal);
      final items = await _isar.mealItemModels
          .where()
          .mealIdEqualTo(meal.id!)
          .sortByCreatedAt()
          .findAll();
      result = MealWithItems(meal: meal, items: items);
    });
    final dateIso = result?.meal.dateIso;
    if (dateIso != null) {
      await _nutrition.recomputeForDate(dateIso);
    }
    return result;
  }

  /// Attach or replace the meal photo. Pass null to clear the existing photo.
  Future<MealWithItems?> setMealPhoto({
    required int mealId,
    String? photoPath,
  }) async {
    late final MealWithItems? result;
    await _isar.writeTxn(() async {
      final meal = await _isar.mealModels.get(mealId);
      if (meal == null) {
        result = null;
        return;
      }
      meal.photoPath = photoPath;
      meal.updatedAt = DateTime.now();
      await _isar.mealModels.put(meal);
      final items = await _isar.mealItemModels
          .where()
          .mealIdEqualTo(meal.id!)
          .sortByCreatedAt()
          .findAll();
      result = MealWithItems(meal: meal, items: items);
    });
    return result;
  }

  /// Set or clear the meal-level note.
  Future<MealWithItems?> setMealNote({
    required int mealId,
    String? note,
  }) async {
    late final MealWithItems? result;
    await _isar.writeTxn(() async {
      final meal = await _isar.mealModels.get(mealId);
      if (meal == null) {
        result = null;
        return;
      }
      meal.note = note;
      meal.updatedAt = DateTime.now();
      await _isar.mealModels.put(meal);
      final items = await _isar.mealItemModels
          .where()
          .mealIdEqualTo(meal.id!)
          .sortByCreatedAt()
          .findAll();
      result = MealWithItems(meal: meal, items: items);
    });
    return result;
  }

  /// Delete an entire meal and all its items. Used by the "clear meal" action.
  Future<void> deleteMeal(int mealId) async {
    late MealModel? meal;
    await _isar.writeTxn(() async {
      meal = await _isar.mealModels.get(mealId);
      await _isar.mealItemModels.where().mealIdEqualTo(mealId).deleteAll();
      await _isar.mealModels.delete(mealId);
    });
    final date = meal?.dateIso;
    if (date != null) {
      await _nutrition.recomputeForDate(date);
    }
  }
}
