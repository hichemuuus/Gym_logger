/// Data models for the FORGE app.
///
/// Plain Dart classes with fromJson/toJson — no codegen dependency,
/// so `flutter pub get && flutter build apk` works without running build_runner.
library;

import 'package:collection/collection.dart';

// ─────────────────────────────────────────────────────────────────────────────
// USER
// ─────────────────────────────────────────────────────────────────────────────

class User {
  final String id;
  final String email;
  final String? name;
  final String sex;
  final DateTime? birthDate;
  final double? heightCm;
  final String unitSystem;
  final String activityLevel;
  final String goal;
  final int? dailyCalorieTarget;
  final int? dailyProteinTarget;
  final int? dailyCarbTarget;
  final int? dailyFatTarget;
  final int dailyWaterTargetMl;
  final int level;
  final int xp;
  final int totalXp;
  final int workoutStreak;
  final int nutritionStreak;
  final int longestStreak;
  final String theme;
  final bool notifyWorkout;
  final bool notifyMeal;
  final bool notifyHydration;
  final bool notifySleep;
  final bool notifyRecovery;

  const User({
    required this.id,
    required this.email,
    this.name,
    required this.sex,
    this.birthDate,
    this.heightCm,
    required this.unitSystem,
    required this.activityLevel,
    required this.goal,
    this.dailyCalorieTarget,
    this.dailyProteinTarget,
    this.dailyCarbTarget,
    this.dailyFatTarget,
    required this.dailyWaterTargetMl,
    required this.level,
    required this.xp,
    required this.totalXp,
    required this.workoutStreak,
    required this.nutritionStreak,
    required this.longestStreak,
    required this.theme,
    required this.notifyWorkout,
    required this.notifyMeal,
    required this.notifyHydration,
    required this.notifySleep,
    required this.notifyRecovery,
  });

  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['id'],
    email: j['email'],
    name: j['name'],
    sex: j['sex'] ?? 'male',
    birthDate: j['birthDate'] != null ? DateTime.parse(j['birthDate']) : null,
    heightCm: (j['heightCm'] as num?)?.toDouble(),
    unitSystem: j['unitSystem'] ?? 'metric',
    activityLevel: j['activityLevel'] ?? 'moderate',
    goal: j['goal'] ?? 'recomp',
    dailyCalorieTarget: j['dailyCalorieTarget']?.toInt(),
    dailyProteinTarget: j['dailyProteinTarget']?.toInt(),
    dailyCarbTarget: j['dailyCarbTarget']?.toInt(),
    dailyFatTarget: j['dailyFatTarget']?.toInt(),
    dailyWaterTargetMl: j['dailyWaterTargetMl'] ?? 3500,
    level: j['level'] ?? 1,
    xp: j['xp'] ?? 0,
    totalXp: j['totalXp'] ?? 0,
    workoutStreak: j['workoutStreak'] ?? 0,
    nutritionStreak: j['nutritionStreak'] ?? 0,
    longestStreak: j['longestStreak'] ?? 0,
    theme: j['theme'] ?? 'dark',
    notifyWorkout: j['notifyWorkout'] ?? true,
    notifyMeal: j['notifyMeal'] ?? true,
    notifyHydration: j['notifyHydration'] ?? true,
    notifySleep: j['notifySleep'] ?? false,
    notifyRecovery: j['notifyRecovery'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'name': name, 'sex': sex, 'heightCm': heightCm,
    'unitSystem': unitSystem, 'activityLevel': activityLevel, 'goal': goal,
    'dailyCalorieTarget': dailyCalorieTarget, 'dailyProteinTarget': dailyProteinTarget,
    'dailyCarbTarget': dailyCarbTarget, 'dailyFatTarget': dailyFatTarget,
    'dailyWaterTargetMl': dailyWaterTargetMl,
    'notifyWorkout': notifyWorkout, 'notifyMeal': notifyMeal,
    'notifyHydration': notifyHydration, 'notifySleep': notifySleep,
    'notifyRecovery': notifyRecovery,
  };

  User copyWith({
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
  }) => User(
    id: id,
    email: email,
    name: name ?? this.name,
    sex: sex ?? this.sex,
    birthDate: birthDate,
    heightCm: heightCm ?? this.heightCm,
    unitSystem: unitSystem ?? this.unitSystem,
    activityLevel: activityLevel ?? this.activityLevel,
    goal: goal ?? this.goal,
    dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
    dailyProteinTarget: dailyProteinTarget ?? this.dailyProteinTarget,
    dailyCarbTarget: dailyCarbTarget ?? this.dailyCarbTarget,
    dailyFatTarget: dailyFatTarget ?? this.dailyFatTarget,
    dailyWaterTargetMl: dailyWaterTargetMl ?? this.dailyWaterTargetMl,
    level: level,
    xp: xp,
    totalXp: totalXp,
    workoutStreak: workoutStreak,
    nutritionStreak: nutritionStreak,
    longestStreak: longestStreak,
    theme: theme,
    notifyWorkout: notifyWorkout ?? this.notifyWorkout,
    notifyMeal: notifyMeal ?? this.notifyMeal,
    notifyHydration: notifyHydration ?? this.notifyHydration,
    notifySleep: notifySleep ?? this.notifySleep,
    notifyRecovery: notifyRecovery ?? this.notifyRecovery,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// EXERCISE
// ─────────────────────────────────────────────────────────────────────────────

class Exercise {
  final String id;
  final String name;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String equipment;
  final String category;
  final String difficulty;
  final String? instructions;
  final String? tips;
  final String? commonMistakes;
  final bool isCompound;
  final ExerciseStats stats;

  const Exercise({
    required this.id,
    required this.name,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.equipment,
    required this.category,
    required this.difficulty,
    this.instructions,
    this.tips,
    this.commonMistakes,
    required this.isCompound,
    required this.stats,
  });

  factory Exercise.fromJson(Map<String, dynamic> j) => Exercise(
    id: j['id'],
    name: j['name'],
    primaryMuscles: List<String>.from(j['primaryMuscles'] ?? []),
    secondaryMuscles: List<String>.from(j['secondaryMuscles'] ?? []),
    equipment: j['equipment'] ?? '',
    category: j['category'] ?? '',
    difficulty: j['difficulty'] ?? 'intermediate',
    instructions: j['instructions'],
    tips: j['tips'],
    commonMistakes: j['commonMistakes'],
    isCompound: j['isCompound'] ?? false,
    stats: ExerciseStats.fromJson(j['stats'] ?? {}),
  );
}

class ExerciseStats {
  final double best1RM;
  final double totalVolume;
  final int sessions;
  final List<LastSet> lastSets;

  const ExerciseStats({
    required this.best1RM,
    required this.totalVolume,
    required this.sessions,
    required this.lastSets,
  });

  factory ExerciseStats.fromJson(Map<String, dynamic> j) => ExerciseStats(
    best1RM: (j['best1RM'] as num?)?.toDouble() ?? 0,
    totalVolume: (j['totalVolume'] as num?)?.toDouble() ?? 0,
    sessions: j['sessions'] ?? 0,
    lastSets: ((j['lastSets'] as List?) ?? []).map((s) => LastSet.fromJson(s)).toList(),
  );
}

class LastSet {
  final double weight;
  final int reps;
  final double? rpe;
  final DateTime date;
  final double? e1rm;

  const LastSet({required this.weight, required this.reps, this.rpe, required this.date, this.e1rm});

  factory LastSet.fromJson(Map<String, dynamic> j) => LastSet(
    weight: (j['weight'] as num).toDouble(),
    reps: j['reps'],
    rpe: (j['rpe'] as num?)?.toDouble(),
    date: DateTime.parse(j['date']),
    e1rm: (j['e1rm'] as num?)?.toDouble(),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// WORKOUT
// ─────────────────────────────────────────────────────────────────────────────

class WorkoutSession {
  final String id;
  final String name;
  final String split;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int? durationSec;
  final double totalVolumeKg;
  final int totalSets;
  final int totalReps;
  final int? perceivedExertion;
  final int? mood;
  final List<WorkoutSet> sets;

  const WorkoutSession({
    required this.id, required this.name, required this.split,
    required this.startedAt, this.endedAt, this.durationSec,
    required this.totalVolumeKg, required this.totalSets, required this.totalReps,
    this.perceivedExertion, this.mood, required this.sets,
  });

  factory WorkoutSession.fromJson(Map<String, dynamic> j) => WorkoutSession(
    id: j['id'], name: j['name'], split: j['split'],
    startedAt: DateTime.parse(j['startedAt']),
    endedAt: j['endedAt'] != null ? DateTime.parse(j['endedAt']) : null,
    durationSec: j['durationSec'],
    totalVolumeKg: (j['totalVolumeKg'] as num).toDouble(),
    totalSets: j['totalSets'], totalReps: j['totalReps'],
    perceivedExertion: j['perceivedExertion'], mood: j['mood'],
    sets: ((j['sets'] as List?) ?? []).map((s) => WorkoutSet.fromJson(s)).toList(),
  );
}

class WorkoutSet {
  final String id;
  final String exerciseId;
  final int setNumber;
  final String setType;
  final double weightKg;
  final int reps;
  final double? rpe;
  final int? rir;
  final int? restSec;
  final double volumeKg;
  final double? estimated1RM;
  final bool isPR;
  final String exerciseName;
  final String exerciseMuscles;

  const WorkoutSet({
    required this.id, required this.exerciseId, required this.setNumber,
    required this.setType, required this.weightKg, required this.reps,
    this.rpe, this.rir, this.restSec,
    required this.volumeKg, this.estimated1RM, required this.isPR,
    required this.exerciseName, required this.exerciseMuscles,
  });

  factory WorkoutSet.fromJson(Map<String, dynamic> j) => WorkoutSet(
    id: j['id'], exerciseId: j['exerciseId'], setNumber: j['setNumber'],
    setType: j['setType'] ?? 'working',
    weightKg: (j['weightKg'] as num).toDouble(),
    reps: j['reps'],
    rpe: (j['rpe'] as num?)?.toDouble(),
    rir: j['rir'], restSec: j['restSec'],
    volumeKg: (j['volumeKg'] as num).toDouble(),
    estimated1RM: (j['estimated1RM'] as num?)?.toDouble(),
    isPR: j['isPR'] ?? false,
    exerciseName: (j['exercise'] ?? const {})['name'] ?? '',
    exerciseMuscles: (j['exercise'] ?? const {})['primaryMuscles'] ?? '',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// MEAL
// ─────────────────────────────────────────────────────────────────────────────

class Meal {
  final String id;
  final String mealType;
  final String name;
  final DateTime consumedAt;
  final int totalCalories;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatG;
  final double totalFiberG;
  final double totalSodiumMg;
  final String? imageUrl;
  final String source;
  final double? confidence;
  final List<MealItem> items;

  const Meal({
    required this.id, required this.mealType, required this.name,
    required this.consumedAt, required this.totalCalories,
    required this.totalProteinG, required this.totalCarbsG, required this.totalFatG,
    required this.totalFiberG, required this.totalSodiumMg,
    this.imageUrl, required this.source, this.confidence,
    required this.items,
  });

  factory Meal.fromJson(Map<String, dynamic> j) => Meal(
    id: j['id'], mealType: j['mealType'], name: j['name'],
    consumedAt: DateTime.parse(j['consumedAt']),
    totalCalories: j['totalCalories'],
    totalProteinG: (j['totalProteinG'] as num).toDouble(),
    totalCarbsG: (j['totalCarbsG'] as num).toDouble(),
    totalFatG: (j['totalFatG'] as num).toDouble(),
    totalFiberG: (j['totalFiberG'] as num?)?.toDouble() ?? 0,
    totalSodiumMg: (j['totalSodiumMg'] as num?)?.toDouble() ?? 0,
    imageUrl: j['imageUrl'], source: j['source'] ?? 'manual',
    confidence: (j['confidence'] as num?)?.toDouble(),
    items: ((j['items'] as List?) ?? []).map((i) => MealItem.fromJson(i)).toList(),
  );
}

class MealItem {
  final String id;
  final String name;
  final double quantityG;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double? fiberG;
  final double? sodiumMg;

  const MealItem({
    required this.id, required this.name, required this.quantityG,
    required this.calories, required this.proteinG, required this.carbsG, required this.fatG,
    this.fiberG, this.sodiumMg,
  });

  factory MealItem.fromJson(Map<String, dynamic> j) => MealItem(
    id: j['id'], name: j['name'],
    quantityG: (j['quantityG'] as num?)?.toDouble() ?? 100,
    calories: j['calories'],
    proteinG: (j['proteinG'] as num).toDouble(),
    carbsG: (j['carbsG'] as num).toDouble(),
    fatG: (j['fatG'] as num).toDouble(),
    fiberG: (j['fiberG'] as num?)?.toDouble(),
    sodiumMg: (j['sodiumMg'] as num?)?.toDouble(),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// PROGRESS
// ─────────────────────────────────────────────────────────────────────────────

class ProgressData {
  final int range;
  final List<DayNutrition> dailyNutrition;
  final List<WeightPoint> weightTrend;
  final List<VolumePoint> workoutVolume;
  final Map<String, List<E1RMPoint>> oneRMProgress;
  final List<MuscleVolume> muscleDistribution;
  final Consistency consistency;
  final ProgressSummary summary;
  final TodaySnapshot today;

  const ProgressData({
    required this.range, required this.dailyNutrition, required this.weightTrend,
    required this.workoutVolume, required this.oneRMProgress,
    required this.muscleDistribution, required this.consistency,
    required this.summary, required this.today,
  });

  factory ProgressData.fromJson(Map<String, dynamic> j) {
    final oneRM = <String, List<E1RMPoint>>{};
    (j['oneRMProgress'] as Map?)?.forEach((k, v) {
      oneRM[k] = (v as List).map((p) => E1RMPoint.fromJson(p)).toList();
    });
    return ProgressData(
      range: j['range'],
      dailyNutrition: (j['dailyNutrition'] as List).map((d) => DayNutrition.fromJson(d)).toList(),
      weightTrend: (j['weightTrend'] as List).map((d) => WeightPoint.fromJson(d)).toList(),
      workoutVolume: (j['workoutVolume'] as List).map((d) => VolumePoint.fromJson(d)).toList(),
      oneRMProgress: oneRM,
      muscleDistribution: (j['muscleDistribution'] as List).map((d) => MuscleVolume.fromJson(d)).toList(),
      consistency: Consistency.fromJson(j['consistency']),
      summary: ProgressSummary.fromJson(j['summary']),
      today: TodaySnapshot.fromJson(j['today']),
    );
  }
}

class DayNutrition {
  final String date;
  final int calories;
  final double protein, carbs, fat, fiber;
  const DayNutrition({required this.date, required this.calories, required this.protein, required this.carbs, required this.fat, required this.fiber});
  factory DayNutrition.fromJson(Map<String, dynamic> j) => DayNutrition(
    date: j['date'], calories: j['calories'],
    protein: (j['protein'] as num).toDouble(), carbs: (j['carbs'] as num).toDouble(),
    fat: (j['fat'] as num).toDouble(), fiber: (j['fiber'] as num).toDouble(),
  );
}

class WeightPoint {
  final String date;
  final double? weight, bodyFat, muscleMass, waist, shoulders;
  const WeightPoint({required this.date, this.weight, this.bodyFat, this.muscleMass, this.waist, this.shoulders});
  factory WeightPoint.fromJson(Map<String, dynamic> j) => WeightPoint(
    date: j['date'],
    weight: (j['weight'] as num?)?.toDouble(),
    bodyFat: (j['bodyFat'] as num?)?.toDouble(),
    muscleMass: (j['muscleMass'] as num?)?.toDouble(),
    waist: (j['waist'] as num?)?.toDouble(),
    shoulders: (j['shoulders'] as num?)?.toDouble(),
  );
}

class VolumePoint {
  final String date;
  final double volume;
  final int sets, duration;
  const VolumePoint({required this.date, required this.volume, required this.sets, required this.duration});
  factory VolumePoint.fromJson(Map<String, dynamic> j) => VolumePoint(
    date: j['date'], volume: (j['volume'] as num).toDouble(),
    sets: j['sets'], duration: j['duration'] ?? 0,
  );
}

class E1RMPoint {
  final String date;
  final double e1rm;
  const E1RMPoint({required this.date, required this.e1rm});
  factory E1RMPoint.fromJson(Map<String, dynamic> j) => E1RMPoint(date: j['date'], e1rm: (j['e1rm'] as num).toDouble());
}

class MuscleVolume {
  final String muscle;
  final double volume;
  const MuscleVolume({required this.muscle, required this.volume});
  factory MuscleVolume.fromJson(Map<String, dynamic> j) => MuscleVolume(muscle: j['muscle'], volume: (j['volume'] as num).toDouble());
}

class Consistency {
  final int workoutDays, nutritionDays, workoutPct, nutritionPct, range;
  const Consistency({required this.workoutDays, required this.nutritionDays, required this.workoutPct, required this.nutritionPct, required this.range});
  factory Consistency.fromJson(Map<String, dynamic> j) => Consistency(
    workoutDays: j['workoutDays'], nutritionDays: j['nutritionDays'],
    workoutPct: j['workoutPct'], nutritionPct: j['nutritionPct'], range: j['range'],
  );
}

class ProgressSummary {
  final int avgCalories, avgProtein, totalVolume, workoutCount;
  final double weightChange;
  final double? latestWeight;
  final List<String> plateaus;
  const ProgressSummary({required this.avgCalories, required this.avgProtein, required this.totalVolume, required this.workoutCount, required this.weightChange, this.latestWeight, required this.plateaus});
  factory ProgressSummary.fromJson(Map<String, dynamic> j) => ProgressSummary(
    avgCalories: j['avgCalories'], avgProtein: j['avgProtein'],
    totalVolume: j['totalVolume'], workoutCount: j['workoutCount'],
    weightChange: (j['weightChange'] as num).toDouble(),
    latestWeight: (j['latestWeight'] as num?)?.toDouble(),
    plateaus: List<String>.from(j['plateaus'] ?? []),
  );
}

class TodaySnapshot {
  final int calories, protein, carbs, fat, fiber, workouts;
  const TodaySnapshot({required this.calories, required this.protein, required this.carbs, required this.fat, required this.fiber, required this.workouts});
  factory TodaySnapshot.fromJson(Map<String, dynamic> j) => TodaySnapshot(
    calories: j['calories'], protein: (j['protein'] as num).toInt(),
    carbs: (j['carbs'] as num).toInt(), fat: (j['fat'] as num).toInt(),
    fiber: (j['fiber'] as num).toInt(), workouts: j['workouts'],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// PHYSIQUE
// ─────────────────────────────────────────────────────────────────────────────

class PhysiquePhoto {
  final String id;
  final String pose;
  final String imageUrl;
  final DateTime takenAt;
  final double? estimatedBodyFatPct, estimatedWaistCm, shoulderToWaistRatio;
  final double? muscleFullnessScore, fatDistributionScore, symmetryScore;
  final double? aiConfidence;
  final String? aiAnalysis;
  const PhysiquePhoto({
    required this.id, required this.pose, required this.imageUrl, required this.takenAt,
    this.estimatedBodyFatPct, this.estimatedWaistCm, this.shoulderToWaistRatio,
    this.muscleFullnessScore, this.fatDistributionScore, this.symmetryScore,
    this.aiConfidence, this.aiAnalysis,
  });
  factory PhysiquePhoto.fromJson(Map<String, dynamic> j) => PhysiquePhoto(
    id: j['id'], pose: j['pose'], imageUrl: j['imageUrl'],
    takenAt: DateTime.parse(j['takenAt']),
    estimatedBodyFatPct: (j['estimatedBodyFatPct'] as num?)?.toDouble(),
    estimatedWaistCm: (j['estimatedWaistCm'] as num?)?.toDouble(),
    shoulderToWaistRatio: (j['shoulderToWaistRatio'] as num?)?.toDouble(),
    muscleFullnessScore: (j['muscleFullnessScore'] as num?)?.toDouble(),
    fatDistributionScore: (j['fatDistributionScore'] as num?)?.toDouble(),
    symmetryScore: (j['symmetryScore'] as num?)?.toDouble(),
    aiConfidence: (j['aiConfidence'] as num?)?.toDouble(),
    aiAnalysis: j['aiAnalysis'],
  );
}

class BodyMeasurement {
  final String id;
  final DateTime measuredAt;
  final double? weightKg, bodyFatPct, muscleMassKg, waistCm, hipCm, chestCm, armCm, thighCm, neckCm, shouldersCm;
  const BodyMeasurement({
    required this.id, required this.measuredAt,
    this.weightKg, this.bodyFatPct, this.muscleMassKg, this.waistCm, this.hipCm,
    this.chestCm, this.armCm, this.thighCm, this.neckCm, this.shouldersCm,
  });
  factory BodyMeasurement.fromJson(Map<String, dynamic> j) => BodyMeasurement(
    id: j['id'],
    measuredAt: DateTime.parse(j['measuredAt']),
    weightKg: (j['weightKg'] as num?)?.toDouble(),
    bodyFatPct: (j['bodyFatPct'] as num?)?.toDouble(),
    muscleMassKg: (j['muscleMassKg'] as num?)?.toDouble(),
    waistCm: (j['waistCm'] as num?)?.toDouble(),
    hipCm: (j['hipCm'] as num?)?.toDouble(),
    chestCm: (j['chestCm'] as num?)?.toDouble(),
    armCm: (j['armCm'] as num?)?.toDouble(),
    thighCm: (j['thighCm'] as num?)?.toDouble(),
    neckCm: (j['neckCm'] as num?)?.toDouble(),
    shouldersCm: (j['shouldersCm'] as num?)?.toDouble(),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ACHIEVEMENTS
// ─────────────────────────────────────────────────────────────────────────────

class Achievement {
  final String id, code, name, description, icon, category, tier;
  final int xpReward, threshold;
  final bool unlocked;
  final int progress;
  final DateTime? unlockedAt;
  const Achievement({
    required this.id, required this.code, required this.name, required this.description,
    required this.icon, required this.category, required this.tier,
    required this.xpReward, required this.threshold,
    required this.unlocked, required this.progress, this.unlockedAt,
  });
  factory Achievement.fromJson(Map<String, dynamic> j) => Achievement(
    id: j['id'], code: j['code'], name: j['name'], description: j['description'],
    icon: j['icon'], category: j['category'], tier: j['tier'],
    xpReward: j['xpReward'], threshold: j['threshold'],
    unlocked: j['unlocked'] ?? false, progress: j['progress'] ?? 0,
    unlockedAt: j['unlockedAt'] != null ? DateTime.parse(j['unlockedAt']) : null,
  );
}

class AchievementData {
  final List<Achievement> achievements;
  final int level, xp, totalXp, xpToNext, xpInLevel;
  const AchievementData({
    required this.achievements, required this.level, required this.xp,
    required this.totalXp, required this.xpToNext, required this.xpInLevel,
  });
  factory AchievementData.fromJson(Map<String, dynamic> j) => AchievementData(
    achievements: (j['achievements'] as List).map((a) => Achievement.fromJson(a)).toList(),
    level: j['level'], xp: j['xp'], totalXp: j['totalXp'],
    xpToNext: j['xpToNext'], xpInLevel: j['xpInLevel'],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// COACH
// ─────────────────────────────────────────────────────────────────────────────

class CoachThread {
  final String id;
  final String title;
  final List<CoachMessage> messages;
  const CoachThread({required this.id, required this.title, required this.messages});
  factory CoachThread.fromJson(Map<String, dynamic> j) => CoachThread(
    id: j['id'], title: j['title'],
    messages: ((j['messages'] as List?) ?? []).map((m) => CoachMessage.fromJson(m)).toList(),
  );
}

class CoachMessage {
  final String id;
  final String role;
  final String content;
  final String? insights;
  final DateTime createdAt;
  const CoachMessage({required this.id, required this.role, required this.content, this.insights, required this.createdAt});
  factory CoachMessage.fromJson(Map<String, dynamic> j) => CoachMessage(
    id: j['id'] ?? '', role: j['role'], content: j['content'],
    insights: j['insights'],
    createdAt: j['createdAt'] != null ? DateTime.parse(j['createdAt']) : DateTime.now(),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// AI RESPONSES
// ─────────────────────────────────────────────────────────────────────────────

class FoodRecognitionResult {
  final List<FoodItem> items;
  final double overallConfidence;
  final bool needsClarification;
  final List<String> clarificationQuestions;
  final String summary;
  const FoodRecognitionResult({
    required this.items, required this.overallConfidence,
    required this.needsClarification, required this.clarificationQuestions,
    required this.summary,
  });
  factory FoodRecognitionResult.fromJson(Map<String, dynamic> j) => FoodRecognitionResult(
    items: (j['items'] as List).map((i) => FoodItem.fromJson(i)).toList(),
    overallConfidence: (j['overallConfidence'] as num).toDouble(),
    needsClarification: j['needsClarification'] ?? false,
    clarificationQuestions: List<String>.from(j['clarificationQuestions'] ?? []),
    summary: j['summary'] ?? '',
  );
}

class FoodItem {
  final String name, portion;
  final double portionGrams, calories, proteinG, carbsG, fatG, fiberG, sodiumMg, confidence;
  const FoodItem({
    required this.name, required this.portion, required this.portionGrams,
    required this.calories, required this.proteinG, required this.carbsG,
    required this.fatG, required this.fiberG, required this.sodiumMg,
    required this.confidence,
  });
  factory FoodItem.fromJson(Map<String, dynamic> j) => FoodItem(
    name: j['name'], portion: j['portion'],
    portionGrams: (j['portionGrams'] as num).toDouble(),
    calories: (j['calories'] as num).toDouble(),
    proteinG: (j['proteinG'] as num).toDouble(),
    carbsG: (j['carbsG'] as num).toDouble(),
    fatG: (j['fatG'] as num).toDouble(),
    fiberG: (j['fiberG'] as num?)?.toDouble() ?? 0,
    sodiumMg: (j['sodiumMg'] as num?)?.toDouble() ?? 0,
    confidence: (j['confidence'] as num).toDouble(),
  );
}

class PhysiqueAnalysis {
  final double estimatedBodyFatPct, estimatedWaistCm, shoulderToWaistRatio;
  final double muscleFullnessScore, fatDistributionScore, symmetryScore;
  final List<String> visibleMuscleGroups;
  final double aiConfidence;
  final String analysis;
  final List<String> limitations;
  const PhysiqueAnalysis({
    required this.estimatedBodyFatPct, required this.estimatedWaistCm,
    required this.shoulderToWaistRatio, required this.muscleFullnessScore,
    required this.fatDistributionScore, required this.symmetryScore,
    required this.visibleMuscleGroups, required this.aiConfidence,
    required this.analysis, required this.limitations,
  });
  factory PhysiqueAnalysis.fromJson(Map<String, dynamic> j) => PhysiqueAnalysis(
    estimatedBodyFatPct: (j['estimatedBodyFatPct'] as num).toDouble(),
    estimatedWaistCm: (j['estimatedWaistCm'] as num).toDouble(),
    shoulderToWaistRatio: (j['shoulderToWaistRatio'] as num).toDouble(),
    muscleFullnessScore: (j['muscleFullnessScore'] as num).toDouble(),
    fatDistributionScore: (j['fatDistributionScore'] as num).toDouble(),
    symmetryScore: (j['symmetryScore'] as num).toDouble(),
    visibleMuscleGroups: List<String>.from(j['visibleMuscleGroups'] ?? []),
    aiConfidence: (j['aiConfidence'] as num).toDouble(),
    analysis: j['analysis'],
    limitations: List<String>.from(j['limitations'] ?? []),
  );
}

class CoachReply {
  final String reply;
  final Map<String, dynamic>? insights;
  const CoachReply({required this.reply, this.insights});
}

// ─────────────────────────────────────────────────────────────────────────────
// Draft workout (local-only) state
// ─────────────────────────────────────────────────────────────────────────────

class DraftSet {
  final String exerciseId;
  final String exerciseName;
  final int setNumber;
  final String setType;
  final double weightKg;
  final int reps;
  final double? rpe;
  final int? rir;
  final int? restSec;
  final bool completed;
  const DraftSet({
    required this.exerciseId, required this.exerciseName, required this.setNumber,
    required this.setType, required this.weightKg, required this.reps,
    this.rpe, this.rir, this.restSec, required this.completed,
  });
  DraftSet copyWith(Map<String, dynamic> patch) => DraftSet(
    exerciseId: exerciseId,
    exerciseName: exerciseName,
    setNumber: setNumber,
    setType: (patch['setType'] as String?) ?? setType,
    weightKg: (patch['weightKg'] as num?)?.toDouble() ?? weightKg,
    reps: (patch['reps'] as num?)?.toInt() ?? reps,
    rpe: patch.containsKey('rpe') ? (patch['rpe'] as num?)?.toDouble() : rpe,
    rir: patch.containsKey('rir') ? (patch['rir'] as num?)?.toInt() : rir,
    restSec: patch.containsKey('restSec') ? (patch['restSec'] as num?)?.toInt() : restSec,
    completed: (patch['completed'] as bool?) ?? completed,
  );
}
