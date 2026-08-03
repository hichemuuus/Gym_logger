import 'package:isar/isar.dart';

part 'meal_model.g.dart';

/// A meal is one of the four daily meal "slots" (breakfast, lunch, dinner,
/// snacks) on a given date. Each meal contains zero or more [MealItemModel]
/// rows.
///
/// Why a Meal row (vs. just storing items with a type)?
///   1. Lets us attach an optional photo to a whole meal (the meal photo).
///   2. Lets us render meal cards with totals without re-aggregating items.
///   3. Lets us delete an entire meal (and its items) in one transaction.
///
/// We deliberately do NOT cascade-delete MealItems via Isar links — links are
/// tricky to migrate; we manage the parent-child relationship manually in
/// [MealRepository] inside a single write transaction.
@collection
class MealModel {
  Id? id;

  /// 'breakfast' | 'lunch' | 'dinner' | 'snacks' (see [MealType] enum).
  @Index()
  String mealTypeKey;

  /// The calendar date this meal belongs to (yyyy-MM-dd).
  /// Stored as a string so we can range-query with simple string comparison.
  @Index()
  String dateIso;

  /// Optional local file path for the meal photo (stored under the app's
  /// documents directory; null if no photo was attached).
  String? photoPath;

  /// Optional free-form note for the whole meal (e.g. "post-workout").
  String? note;

  /// Creation / last-edit timestamps for debugging and ordering.
  @Index()
  DateTime createdAt;
  DateTime updatedAt;

  MealModel({
    this.id,
    required this.mealTypeKey,
    required this.dateIso,
    this.photoPath,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MealModel.create({
    required String mealTypeKey,
    required String dateIso,
    String? photoPath,
    String? note,
  }) {
    final now = DateTime.now();
    return MealModel(
      mealTypeKey: mealTypeKey,
      dateIso: dateIso,
      photoPath: photoPath,
      note: note,
      createdAt: now,
      updatedAt: now,
    );
  }
}
