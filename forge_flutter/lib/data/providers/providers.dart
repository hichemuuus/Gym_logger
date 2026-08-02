import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// USER
// ─────────────────────────────────────────────────────────────────────────────

final userProvider = FutureProvider<User>((ref) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/user');
  return User.fromJson(j);
});

final updateUserProvider = FutureProvider.family<User, Map<String, dynamic>>((ref, patch) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/user', method: 'PATCH', body: patch);
  ref.invalidate(userProvider);
  return User.fromJson(j);
});

// ─────────────────────────────────────────────────────────────────────────────
// EXERCISES
// ─────────────────────────────────────────────────────────────────────────────

final exercisesProvider = FutureProvider<List<Exercise>>((ref) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/exercises');
  return (j['exercises'] as List).map((e) => Exercise.fromJson(e)).toList();
});

// ─────────────────────────────────────────────────────────────────────────────
// WORKOUTS
// ─────────────────────────────────────────────────────────────────────────────

final workoutsProvider = FutureProvider.family<List<WorkoutSession>, int>((ref, range) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/workouts', query: {'range': range});
  return (j['sessions'] as List).map((s) => WorkoutSession.fromJson(s)).toList();
});

final saveWorkoutProvider = FutureProvider.family<SaveWorkoutResult, SaveWorkoutPayload>((ref, payload) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/workouts', method: 'POST', body: payload.toJson());
  ref.invalidate(workoutsProvider(30));
  ref.invalidate(progressProvider(30));
  ref.invalidate(exercisesProvider);
  ref.invalidate(userProvider);
  return SaveWorkoutResult.fromJson(j);
});

class SaveWorkoutPayload {
  final String name, split;
  final List<_SaveSet> sets;
  const SaveWorkoutPayload({required this.name, required this.split, required this.sets});
  Map<String, dynamic> toJson() => {
    'name': name, 'split': split,
    'sets': sets.map((s) => s.toJson()).toList(),
  };
}

class _SaveSet {
  final String exerciseId;
  final int setNumber;
  final String setType;
  final double weightKg;
  final int reps;
  final double? rpe;
  final int? rir;
  final int? restSec;
  final bool completed;
  const _SaveSet({required this.exerciseId, required this.setNumber, required this.setType, required this.weightKg, required this.reps, this.rpe, this.rir, this.restSec, required this.completed});
  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId, 'setNumber': setNumber, 'setType': setType,
    'weightKg': weightKg, 'reps': reps, 'rpe': rpe, 'rir': rir, 'restSec': restSec,
    'completed': completed,
  };
}

// Convert draft sets → payload
SaveWorkoutPayload buildSavePayload(String name, String split, List<DraftSet> draftSets) {
  return SaveWorkoutPayload(
    name: name, split: split,
    sets: draftSets.map((s) => _SaveSet(
      exerciseId: s.exerciseId, setNumber: s.setNumber, setType: s.setType,
      weightKg: s.weightKg, reps: s.reps, rpe: s.rpe, rir: s.rir,
      restSec: s.restSec, completed: s.completed,
    )).toList(),
  );
}

class SaveWorkoutResult {
  final int xpGain, newStreak, level;
  const SaveWorkoutResult({required this.xpGain, required this.newStreak, required this.level});
  factory SaveWorkoutResult.fromJson(Map<String, dynamic> j) => SaveWorkoutResult(
    xpGain: j['xpGain'] ?? 0, newStreak: j['newStreak'] ?? 0, level: j['level'] ?? 1,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// MEALS
// ─────────────────────────────────────────────────────────────────────────────

final mealsProvider = FutureProvider.family<List<Meal>, int>((ref, range) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/meals', query: {'range': range});
  return (j['meals'] as List).map((m) => Meal.fromJson(m)).toList();
});

final saveMealProvider = FutureProvider.family<Meal, SaveMealPayload>((ref, payload) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/meals', method: 'POST', body: payload.toJson());
  ref.invalidate(mealsProvider(14));
  ref.invalidate(progressProvider(30));
  ref.invalidate(userProvider);
  return Meal.fromJson(j['meal']);
});

final deleteMealProvider = FutureProvider.family<bool, String>((ref, id) async {
  final dio = ref.watch(dioProvider);
  await fetchJson(dio, path: '/api/meals', method: 'DELETE', query: {'id': id});
  ref.invalidate(mealsProvider(14));
  ref.invalidate(progressProvider(30));
  return true;
});

class SaveMealPayload {
  final String mealType, name;
  final String? imageUrl, source;
  final double? confidence;
  final List<MealItemInput> items;
  const SaveMealPayload({required this.mealType, required this.name, this.imageUrl, this.source, this.confidence, required this.items});
  Map<String, dynamic> toJson() => {
    'mealType': mealType, 'name': name, 'imageUrl': imageUrl,
    'source': source ?? 'manual', 'confidence': confidence,
    'items': items.map((i) => i.toJson()).toList(),
  };
}

class MealItemInput {
  final String name;
  final double quantityG, calories, proteinG, carbsG, fatG;
  final double? fiberG, sodiumMg;
  const MealItemInput({required this.name, required this.quantityG, required this.calories, required this.proteinG, required this.carbsG, required this.fatG, this.fiberG, this.sodiumMg});
  Map<String, dynamic> toJson() => {
    'name': name, 'quantityG': quantityG, 'calories': calories.toInt(),
    'proteinG': proteinG, 'carbsG': carbsG, 'fatG': fatG,
    'fiberG': fiberG, 'sodiumMg': sodiumMg,
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// PROGRESS
// ─────────────────────────────────────────────────────────────────────────────

final progressProvider = FutureProvider.family<ProgressData, int>((ref, range) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/progress', query: {'range': range});
  return ProgressData.fromJson(j);
});

// ─────────────────────────────────────────────────────────────────────────────
// PHYSIQUE
// ─────────────────────────────────────────────────────────────────────────────

final physiqueProvider = FutureProvider<PhysiqueData>((ref) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/physique');
  return PhysiqueData(
    photos: (j['photos'] as List).map((p) => PhysiquePhoto.fromJson(p)).toList(),
    measurements: (j['measurements'] as List).map((m) => BodyMeasurement.fromJson(m)).toList(),
  );
});

class PhysiqueData {
  final List<PhysiquePhoto> photos;
  final List<BodyMeasurement> measurements;
  const PhysiqueData({required this.photos, required this.measurements});
}

final savePhysiqueProvider = FutureProvider.family<PhysiquePhoto, SavePhysiquePayload>((ref, payload) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/physique', method: 'POST', body: payload.toJson());
  ref.invalidate(physiqueProvider);
  ref.invalidate(userProvider);
  return PhysiquePhoto.fromJson(j['photo']);
});

class SavePhysiquePayload {
  final String pose, imageUrl;
  final double? estimatedBodyFatPct, estimatedWaistCm, shoulderToWaistRatio;
  final double? muscleFullnessScore, fatDistributionScore, symmetryScore;
  final double? aiConfidence;
  final String? aiAnalysis;
  const SavePhysiquePayload({
    required this.pose, required this.imageUrl,
    this.estimatedBodyFatPct, this.estimatedWaistCm, this.shoulderToWaistRatio,
    this.muscleFullnessScore, this.fatDistributionScore, this.symmetryScore,
    this.aiConfidence, this.aiAnalysis,
  });
  Map<String, dynamic> toJson() => {
    'pose': pose, 'imageUrl': imageUrl,
    'estimatedBodyFatPct': estimatedBodyFatPct, 'estimatedWaistCm': estimatedWaistCm,
    'shoulderToWaistRatio': shoulderToWaistRatio,
    'muscleFullnessScore': muscleFullnessScore,
    'fatDistributionScore': fatDistributionScore, 'symmetryScore': symmetryScore,
    'aiConfidence': aiConfidence, 'aiAnalysis': aiAnalysis,
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// ACHIEVEMENTS
// ─────────────────────────────────────────────────────────────────────────────

final achievementsProvider = FutureProvider<AchievementData>((ref) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/achievements');
  return AchievementData.fromJson(j);
});

// ─────────────────────────────────────────────────────────────────────────────
// COACH
// ─────────────────────────────────────────────────────────────────────────────

final coachThreadProvider = FutureProvider<CoachThread?>((ref) async {
  final dio = ref.watch(dioProvider);
  final j = await fetchJson<Map<String, dynamic>>(dio, path: '/api/coach', query: {'threadId': 'first'});
  return j['thread'] != null ? CoachThread.fromJson(j['thread']) : null;
});

// ─────────────────────────────────────────────────────────────────────────────
// XP — helper for level math
// ─────────────────────────────────────────────────────────────────────────────
int levelFromTotalXp(int totalXp) => (totalXp ~/ ForgeConstants.xpPerLevel) + 1;
int xpInLevel(int totalXp) => totalXp % ForgeConstants.xpPerLevel;
