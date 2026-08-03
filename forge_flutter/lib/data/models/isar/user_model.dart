import 'package:isar/isar.dart';

part 'user_model.g.dart';

/// Single-row user profile collection.
///
/// The app is offline-first and single-user; we always read the row with
/// [id] == [kSingletonId]. Storing the profile in Isar (rather than only in
/// SharedPreferences) lets us query it together with nutrition data and
/// keep referential consistency for daily targets.
@collection
class UserModel {
  /// Singleton id — there is exactly one user row in the database.
  static const Id kSingletonId = 1;

  Id id = kSingletonId;

  String? name;
  String email;

  /// 'male' | 'female' | 'other'
  String sex;

  /// ISO date string (yyyy-MM-dd) or null.
  String? birthDateIso;

  double? heightCm;

  /// 'metric' | 'imperial'
  String unitSystem;

  /// 'sedentary' | 'light' | 'moderate' | 'active' | 'very_active'
  String activityLevel;

  /// 'lose' | 'gain' | 'maintain' | 'recomp'
  String goal;

  int? dailyCalorieTarget;
  int? dailyProteinTarget;
  int? dailyCarbTarget;
  int? dailyFatTarget;
  int dailyWaterTargetMl;

  /// Gamification state (kept simple — no XP server).
  int level;
  int xp;
  int totalXp;
  int workoutStreak;
  int nutritionStreak;
  int longestStreak;

  /// 'dark' | 'light' | 'system'
  String theme;

  bool notifyWorkout;
  bool notifyMeal;
  bool notifyHydration;
  bool notifySleep;
  bool notifyRecovery;

  UserModel({
    this.id = kSingletonId,
    this.name,
    required this.email,
    required this.sex,
    this.birthDateIso,
    this.heightCm,
    required this.unitSystem,
    required this.activityLevel,
    required this.goal,
    this.dailyCalorieTarget,
    this.dailyProteinTarget,
    this.dailyCarbTarget,
    this.dailyFatTarget,
    required this.dailyWaterTargetMl,
    this.level = 1,
    this.xp = 0,
    this.totalXp = 0,
    this.workoutStreak = 0,
    this.nutritionStreak = 0,
    this.longestStreak = 0,
    this.theme = 'dark',
    this.notifyWorkout = true,
    this.notifyMeal = true,
    this.notifyHydration = true,
    this.notifySleep = false,
    this.notifyRecovery = true,
  });

  /// Build the default profile row used on first launch.
  factory UserModel.defaultProfile() => UserModel(
        email: 'athlete@forge.local',
        name: 'Athlete',
        sex: 'male',
        unitSystem: 'metric',
        activityLevel: 'moderate',
        goal: 'recomp',
        dailyCalorieTarget: 2400,
        dailyProteinTarget: 180,
        dailyCarbTarget: 260,
        dailyFatTarget: 75,
        dailyWaterTargetMl: 3500,
      );

  /// Returns a copy of this user with the given fields replaced.
  ///
  /// The [id] is intentionally NOT a parameter — the singleton id is
  /// immutable. Email is also not patchable here (treat it as an identity
  /// field for the local profile).
  UserModel copyWith({
    String? name,
    String? sex,
    String? birthDateIso,
    double? heightCm,
    String? unitSystem,
    String? activityLevel,
    String? goal,
    int? dailyCalorieTarget,
    int? dailyProteinTarget,
    int? dailyCarbTarget,
    int? dailyFatTarget,
    int? dailyWaterTargetMl,
    int? level,
    int? xp,
    int? totalXp,
    int? workoutStreak,
    int? nutritionStreak,
    int? longestStreak,
    String? theme,
    bool? notifyWorkout,
    bool? notifyMeal,
    bool? notifyHydration,
    bool? notifySleep,
    bool? notifyRecovery,
  }) =>
      UserModel(
        id: id,
        email: email,
        name: name ?? this.name,
        sex: sex ?? this.sex,
        birthDateIso: birthDateIso ?? this.birthDateIso,
        heightCm: heightCm ?? this.heightCm,
        unitSystem: unitSystem ?? this.unitSystem,
        activityLevel: activityLevel ?? this.activityLevel,
        goal: goal ?? this.goal,
        dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
        dailyProteinTarget: dailyProteinTarget ?? this.dailyProteinTarget,
        dailyCarbTarget: dailyCarbTarget ?? this.dailyCarbTarget,
        dailyFatTarget: dailyFatTarget ?? this.dailyFatTarget,
        dailyWaterTargetMl: dailyWaterTargetMl ?? this.dailyWaterTargetMl,
        level: level ?? this.level,
        xp: xp ?? this.xp,
        totalXp: totalXp ?? this.totalXp,
        workoutStreak: workoutStreak ?? this.workoutStreak,
        nutritionStreak: nutritionStreak ?? this.nutritionStreak,
        longestStreak: longestStreak ?? this.longestStreak,
        theme: theme ?? this.theme,
        notifyWorkout: notifyWorkout ?? this.notifyWorkout,
        notifyMeal: notifyMeal ?? this.notifyMeal,
        notifyHydration: notifyHydration ?? this.notifyHydration,
        notifySleep: notifySleep ?? this.notifySleep,
        notifyRecovery: notifyRecovery ?? this.notifyRecovery,
      );
}
