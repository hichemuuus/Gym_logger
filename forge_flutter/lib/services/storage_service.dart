import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local persistent state — theme, water tracking, draft workout, rest timer.
///
/// Mirrors the web app's zustand store. Uses SharedPreferences for persistence.
class StorageService {
  static const _keyWater = 'forge_water_ml';
  static const _keyWaterTarget = 'forge_water_target_ml';
  static const _keyWaterDate = 'forge_water_date';
  static const _keyDraftWorkout = 'forge_draft_workout';

  final SharedPreferences _prefs;
  StorageService(this._prefs);

  // ─── Water ─────────────────────────────────────────────────────────────────
  int get waterMl => _prefs.getInt(_keyWater) ?? 0;
  int get waterTargetMl => _prefs.getInt(_keyWaterTarget) ?? 3500;
  String get waterDate => _prefs.getString(_keyWaterDate) ?? '';

  void _checkReset() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (waterDate != today) {
      _prefs.setInt(_keyWater, 0);
      _prefs.setString(_keyWaterDate, today);
    }
  }

  int get todaysWaterMl {
    _checkReset();
    return waterMl;
  }

  void addWater(int ml) {
    _checkReset();
    _prefs.setInt(_keyWater, waterMl + ml);
  }

  void setWaterTarget(int ml) => _prefs.setInt(_keyWaterTarget, ml);
}

final storageProvider = FutureProvider<StorageService>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return StorageService(prefs);
});
