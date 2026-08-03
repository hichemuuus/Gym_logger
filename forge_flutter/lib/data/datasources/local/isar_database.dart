import 'package:isar/isar.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/isar/models.dart';

/// Initializes and provides the singleton [Isar] instance for the app.
///
/// The database file is stored in the app's documents directory so it
/// survives app restarts and is included in user backups on both iOS and
/// Android. There is no encryption key — all data is local and owned by
/// the user.
class IsarDatabase {
  IsarDatabase._();

  static Isar? _instance;

  /// Open (or reuse) the singleton Isar instance.
  ///
  /// All collections must be registered up-front; adding a new collection
  /// later requires a schema migration. Isar 3.x handles additive schema
  /// changes automatically (new fields / new collections) but does not
  /// support removing or renaming fields without a manual migration.
  static Future<Isar> get() async {
    if (_instance != null) return _instance!;

    final dir = await getApplicationDocumentsDirectory();
    _instance = await Isar.open(
      [
        UserModelSchema,
        FoodModelSchema,
        FavoriteFoodModelSchema,
        MealModelSchema,
        MealItemModelSchema,
        DailyNutritionSummaryModelSchema,
      ],
      directory: dir.path,
      inspector: false,
    );
    return _instance!;
  }

  /// Test-only: inject a custom Isar instance (e.g. an in-memory one).
  static void setForTesting(Isar instance) {
    _instance = instance;
  }

  /// Test-only: reset the singleton.
  @visibleForTesting
  static void reset() {
    _instance = null;
  }
}
