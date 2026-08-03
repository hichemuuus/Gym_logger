import 'package:isar/isar.dart';

import '../models/isar/user_model.dart';

/// Read and update the singleton user profile.
///
/// The class is intentionally tiny — most user-facing logic lives in the
/// Riverpod providers that consume it. The repository's only job is to
/// abstract the Isar reads/writes so the rest of the app never touches
/// Isar directly (SOLID: dependency inversion).
class UserRepository {
  UserRepository(this._isar);

  final Isar _isar;

  /// Returns the singleton user row, creating it with defaults on first launch.
  Future<UserModel> get() async {
    final user = await _isar.userModels.get(UserModel.kSingletonId);
    if (user != null) return user;

    final fresh = UserModel.defaultProfile();
    await _isar.writeTxn(() async {
      await _isar.userModels.put(fresh);
    });
    return fresh;
  }

  /// Synchronous variant for use inside a transaction or after [get] has
  /// been called at least once (e.g. in providers that already awaited [get]).
  UserModel getSync() {
    final user = _isar.userModels.getSync(UserModel.kSingletonId);
    return user ?? UserModel.defaultProfile();
  }

  /// Persist an updated user row. Returns the row that was saved.
  Future<UserModel> save(UserModel user) async {
    user.id = UserModel.kSingletonId;
    await _isar.writeTxn(() async {
      await _isar.userModels.put(user);
    });
    return user;
  }

  /// Patch a subset of fields on the singleton user. Pass null to skip a
  /// field (it won't be cleared).
  Future<UserModel> patch({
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
    final current = await get();
    if (name != null) current.name = name;
    if (sex != null) current.sex = sex;
    if (heightCm != null) current.heightCm = heightCm;
    if (unitSystem != null) current.unitSystem = unitSystem;
    if (activityLevel != null) current.activityLevel = activityLevel;
    if (goal != null) current.goal = goal;
    if (dailyCalorieTarget != null) {
      current.dailyCalorieTarget = dailyCalorieTarget;
    }
    if (dailyProteinTarget != null) {
      current.dailyProteinTarget = dailyProteinTarget;
    }
    if (dailyCarbTarget != null) current.dailyCarbTarget = dailyCarbTarget;
    if (dailyFatTarget != null) current.dailyFatTarget = dailyFatTarget;
    if (dailyWaterTargetMl != null) {
      current.dailyWaterTargetMl = dailyWaterTargetMl;
    }
    if (notifyWorkout != null) current.notifyWorkout = notifyWorkout;
    if (notifyMeal != null) current.notifyMeal = notifyMeal;
    if (notifyHydration != null) current.notifyHydration = notifyHydration;
    if (notifySleep != null) current.notifySleep = notifySleep;
    if (notifyRecovery != null) current.notifyRecovery = notifyRecovery;
    if (theme != null) current.theme = theme;
    return save(current);
  }
}
