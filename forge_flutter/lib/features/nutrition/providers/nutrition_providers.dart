import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/constants.dart';
import '../../../data/datasources/local/isar_database.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/models/isar/models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Core providers: Isar instance + repositories
// ─────────────────────────────────────────────────────────────────────────────

/// Opens (or reuses) the singleton Isar instance.
final isarProvider = FutureProvider<Isar>((ref) => IsarDatabase.get());

/// Watchable stream provider — emits whenever any meal or summary mutation
/// happens. Other providers depend on this to auto-refresh.
///
/// We use a [StateNotifier] that exposes a monotonically increasing counter
/// (the "generation"). After every mutation we call `bump()` and every
/// `watch`-based provider re-runs its `future`.
class _GenerationNotifier extends StateNotifier<int> {
  _GenerationNotifier() : super(0);
  void bump() => state = state + 1;
}

final _generationProvider = StateNotifierProvider<_GenerationNotifier, int>(
    (ref) => _GenerationNotifier());

// ─────────────────────────────────────────────────────────────────────────────
// Repository providers
// ─────────────────────────────────────────────────────────────────────────────

final userRepositoryProvider = FutureProvider<UserRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return UserRepository(isar);
});

final foodRepositoryProvider = FutureProvider<FoodRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return FoodRepository(isar);
});

final favoriteFoodRepositoryProvider =
    FutureProvider<FavoriteFoodRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return FavoriteFoodRepository(isar);
});

final nutritionRepositoryProvider =
    FutureProvider<NutritionRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  return NutritionRepository(isar);
});

final mealRepositoryProvider = FutureProvider<MealRepository>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final nutrition = await ref.watch(nutritionRepositoryProvider.future);
  return MealRepository(isar, nutrition);
});

// ─────────────────────────────────────────────────────────────────────────────
// User profile
// ─────────────────────────────────────────────────────────────────────────────

/// The singleton user profile. Re-fetched when the generation counter bumps.
final userProvider = FutureProvider<UserModel>((ref) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(userRepositoryProvider.future);
  return repo.get();
});

// ─────────────────────────────────────────────────────────────────────────────
// Mutations
// ─────────────────────────────────────────────────────────────────────────────

/// Bump the generation counter to refresh all [watch]-based providers.
void _bump(Ref ref) => ref.read(_generationProvider.notifier).bump();

/// Save the user profile and refresh [userProvider].
class SaveUserAction {
  SaveUserAction(this._ref);
  final Ref _ref;

  Future<UserModel> call(UserModel user) async {
    final repo = await _ref.read(userRepositoryProvider.future);
    final saved = await repo.save(user);
    _bump(_ref);
    return saved;
  }
}

final saveUserActionProvider =
    Provider<SaveUserAction>((ref) => SaveUserAction(ref));

/// Patch user fields.
class PatchUserAction {
  PatchUserAction(this._ref);
  final Ref _ref;

  Future<UserModel> call({
    String? name,
    String? sex,
    double? heightCm,
    String? unitSystem,
    String? activityLevel,
    String? goal,
    int? dailyCalorieTarget,
    int? dailyProteinTarget,
    int? dailyCarbTarget,
    int? dailyFatTarget,
    int? dailyWaterTargetMl,
    bool? notifyWorkout,
    bool? notifyMeal,
    bool? notifyHydration,
    bool? notifySleep,
    bool? notifyRecovery,
    String? theme,
  }) async {
    final repo = await _ref.read(userRepositoryProvider.future);
    final saved = await repo.patch(
      name: name,
      sex: sex,
      heightCm: heightCm,
      unitSystem: unitSystem,
      activityLevel: activityLevel,
      goal: goal,
      dailyCalorieTarget: dailyCalorieTarget,
      dailyProteinTarget: dailyProteinTarget,
      dailyCarbTarget: dailyCarbTarget,
      dailyFatTarget: dailyFatTarget,
      dailyWaterTargetMl: dailyWaterTargetMl,
      notifyWorkout: notifyWorkout,
      notifyMeal: notifyMeal,
      notifyHydration: notifyHydration,
      notifySleep: notifySleep,
      notifyRecovery: notifyRecovery,
      theme: theme,
    );
    _bump(_ref);
    return saved;
  }
}

final patchUserActionProvider =
    Provider<PatchUserAction>((ref) => PatchUserAction(ref));

// ─────────────────────────────────────────────────────────────────────────────
// Food database
// ─────────────────────────────────────────────────────────────────────────────

/// All foods, most-recently-used first. Refreshes on generation bump.
final foodsProvider = FutureProvider<List<FoodModel>>((ref) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(foodRepositoryProvider.future);
  return repo.recent();
});

/// Search results for a query. Empty query → recent foods.
final foodSearchProvider =
    FutureProvider.family<List<FoodModel>, String>((ref, query) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(foodRepositoryProvider.future);
  return repo.search(query);
});

/// Upsert a food. Returns the saved row (with id assigned).
class SaveFoodAction {
  SaveFoodAction(this._ref);
  final Ref _ref;

  Future<FoodModel> call(FoodModel food) async {
    final repo = await _ref.read(foodRepositoryProvider.future);
    final saved = await repo.upsert(food);
    _bump(_ref);
    return saved;
  }
}

final saveFoodActionProvider =
    Provider<SaveFoodAction>((ref) => SaveFoodAction(ref));

/// Delete a food by id.
class DeleteFoodAction {
  DeleteFoodAction(this._ref);
  final Ref _ref;

  Future<bool> call(int id) async {
    final repo = await _ref.read(foodRepositoryProvider.future);
    final ok = await repo.delete(id);
    _bump(_ref);
    return ok;
  }
}

final deleteFoodActionProvider =
    Provider<DeleteFoodAction>((ref) => DeleteFoodAction(ref));

// ─────────────────────────────────────────────────────────────────────────────
// Favorites
// ─────────────────────────────────────────────────────────────────────────────

/// All favorites, most-recently-favorited first.
final favoritesProvider = FutureProvider<List<FavoriteFoodModel>>((ref) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(favoriteFoodRepositoryProvider.future);
  return repo.all();
});

/// Returns true if [foodId] is currently favorited.
final isFavoriteProvider =
    FutureProvider.family<bool, int>((ref, foodId) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(favoriteFoodRepositoryProvider.future);
  return repo.isFavorite(foodId);
});

/// Toggle favorite state for a food.
class ToggleFavoriteAction {
  ToggleFavoriteAction(this._ref);
  final Ref _ref;

  /// Returns true if the food is now favorited.
  Future<bool> call(FoodModel food) async {
    final repo = await _ref.read(favoriteFoodRepositoryProvider.future);
    final nowFav = await repo.toggleFavorite(food);
    _bump(_ref);
    return nowFav;
  }
}

final toggleFavoriteActionProvider =
    Provider<ToggleFavoriteAction>((ref) => ToggleFavoriteAction(ref));

// ─────────────────────────────────────────────────────────────────────────────
// Daily nutrition (today + history)
// ─────────────────────────────────────────────────────────────────────────────

/// Today's date as yyyy-MM-dd.
final todayDateIsoProvider = Provider<String>((ref) {
  final now = DateTime.now();
  return NutritionRepository.dateIso(now);
});

/// Today's daily nutrition summary.
final todayNutritionProvider =
    FutureProvider<DailyNutritionSummaryModel>((ref) async {
  ref.watch(_generationProvider);
  final dateIso = ref.watch(todayDateIsoProvider);
  final repo = await ref.watch(nutritionRepositoryProvider.future);
  return repo.getForDate(dateIso);
});

/// Daily summary for an arbitrary date.
final dailyNutritionProvider =
    FutureProvider.family<DailyNutritionSummaryModel, String>(
        (ref, dateIso) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(nutritionRepositoryProvider.future);
  return repo.getForDate(dateIso);
});

/// Summaries for a date range (inclusive).
final dailyNutritionRangeProvider = FutureProvider.family<
    List<DailyNutritionSummaryModel>,
    ({String start, String end})>((ref, range) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(nutritionRepositoryProvider.future);
  return repo.getForDateRange(range.start, range.end);
});

/// Current nutrition streak (consecutive days with ≥1 logged item).
final nutritionStreakProvider = FutureProvider<int>((ref) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(nutritionRepositoryProvider.future);
  return repo.currentStreak();
});

// ─────────────────────────────────────────────────────────────────────────────
// Meals
// ─────────────────────────────────────────────────────────────────────────────

/// All four meals for today (with items).
final todayMealsProvider = FutureProvider<List<MealWithItems>>((ref) async {
  ref.watch(_generationProvider);
  final dateIso = ref.watch(todayDateIsoProvider);
  final repo = await ref.watch(mealRepositoryProvider.future);
  return repo.getMealsForDate(dateIso);
});

/// All four meals for an arbitrary date.
final mealsForDateProvider =
    FutureProvider.family<List<MealWithItems>, String>((ref, dateIso) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(mealRepositoryProvider.future);
  return repo.getMealsForDate(dateIso);
});

/// A specific meal with its items.
final mealWithItemsProvider =
    FutureProvider.family<MealWithItems?, int>((ref, mealId) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(mealRepositoryProvider.future);
  return repo.getMealWithItems(mealId);
});

/// Find a meal for (date, type). Returns null if no meal row exists yet.
final mealByDateAndTypeProvider = FutureProvider.family<MealWithItems?,
    ({String dateIso, MealType mealType})>((ref, args) async {
  ref.watch(_generationProvider);
  final repo = await ref.watch(mealRepositoryProvider.future);
  return repo.getMealByDateAndType(
      dateIso: args.dateIso, mealType: args.mealType);
});

// ─────────────────────────────────────────────────────────────────────────────
// Meal mutations
// ─────────────────────────────────────────────────────────────────────────────

class AddMealItemAction {
  AddMealItemAction(this._ref);
  final Ref _ref;

  Future<MealWithItems> call({
    required String dateIso,
    required MealType mealType,
    required MealItemInput input,
  }) async {
    final repo = await _ref.read(mealRepositoryProvider.future);
    final result = await repo.addItem(
      dateIso: dateIso,
      mealType: mealType,
      input: input,
    );
    _bump(_ref);
    return result;
  }
}

final addMealItemActionProvider =
    Provider<AddMealItemAction>((ref) => AddMealItemAction(ref));

class EditMealItemAction {
  EditMealItemAction(this._ref);
  final Ref _ref;

  Future<MealWithItems?> call(int itemId, MealItemInput input) async {
    final repo = await _ref.read(mealRepositoryProvider.future);
    final result = await repo.editItem(itemId, input);
    _bump(_ref);
    return result;
  }
}

final editMealItemActionProvider =
    Provider<EditMealItemAction>((ref) => EditMealItemAction(ref));

class DeleteMealItemAction {
  DeleteMealItemAction(this._ref);
  final Ref _ref;

  Future<MealWithItems?> call(int itemId) async {
    final repo = await _ref.read(mealRepositoryProvider.future);
    final result = await repo.deleteItem(itemId);
    _bump(_ref);
    return result;
  }
}

final deleteMealItemActionProvider =
    Provider<DeleteMealItemAction>((ref) => DeleteMealItemAction(ref));

class DuplicateMealItemAction {
  DuplicateMealItemAction(this._ref);
  final Ref _ref;

  Future<MealWithItems?> call(int itemId) async {
    final repo = await _ref.read(mealRepositoryProvider.future);
    final result = await repo.duplicateItem(itemId);
    _bump(_ref);
    return result;
  }
}

final duplicateMealItemActionProvider =
    Provider<DuplicateMealItemAction>((ref) => DuplicateMealItemAction(ref));

class SetMealPhotoAction {
  SetMealPhotoAction(this._ref);
  final Ref _ref;

  Future<MealWithItems?> call({required int mealId, String? photoPath}) async {
    final repo = await _ref.read(mealRepositoryProvider.future);
    final result =
        await repo.setMealPhoto(mealId: mealId, photoPath: photoPath);
    _bump(_ref);
    return result;
  }
}

final setMealPhotoActionProvider =
    Provider<SetMealPhotoAction>((ref) => SetMealPhotoAction(ref));

class SetMealNoteAction {
  SetMealNoteAction(this._ref);
  final Ref _ref;

  Future<MealWithItems?> call({required int mealId, String? note}) async {
    final repo = await _ref.read(mealRepositoryProvider.future);
    final result = await repo.setMealNote(mealId: mealId, note: note);
    _bump(_ref);
    return result;
  }
}

final setMealNoteActionProvider =
    Provider<SetMealNoteAction>((ref) => SetMealNoteAction(ref));

class DeleteMealAction {
  DeleteMealAction(this._ref);
  final Ref _ref;

  Future<void> call(int mealId) async {
    final repo = await _ref.read(mealRepositoryProvider.future);
    await repo.deleteMeal(mealId);
    _bump(_ref);
  }
}

final deleteMealActionProvider =
    Provider<DeleteMealAction>((ref) => DeleteMealAction(ref));
