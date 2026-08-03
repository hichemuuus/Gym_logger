/// Repository layer — abstracts all Isar reads/writes.
///
/// The rest of the app (providers, services, UI) should depend on these
/// repository interfaces and never touch Isar directly.
library;

export 'favorite_food_repository.dart';
export 'food_repository.dart';
export 'meal_repository.dart';
export 'nutrition_repository.dart';
export 'user_repository.dart';
