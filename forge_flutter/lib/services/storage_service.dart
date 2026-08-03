import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local persistent state for small UI flags and the water counter.
///
/// Larger / relational data lives in Isar; SharedPreferences is reserved for
/// primitive key-value flags that we don't want to round-trip through Isar
/// (e.g. "today's water count", which is updated very frequently).
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _keyWater = 'forge_water_ml';
  static const _keyWaterTarget = 'forge_water_target_ml';
  static const _keyWaterDate = 'forge_water_date';
  static const _keyThemeMode = 'forge_theme_mode';

  // ─── Water tracking ───────────────────────────────────────────────────────

  int get _waterMl => _prefs.getInt(_keyWater) ?? 0;
  int get waterTargetMl => _prefs.getInt(_keyWaterTarget) ?? 3500;
  String get _waterDate => _prefs.getString(_keyWaterDate) ?? '';

  void _checkReset() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (_waterDate != today) {
      _prefs.setInt(_keyWater, 0);
      _prefs.setString(_keyWaterDate, today);
    }
  }

  int get todaysWaterMl {
    _checkReset();
    return _waterMl;
  }

  void addWater(int ml) {
    _checkReset();
    _prefs.setInt(_keyWater, _waterMl + ml);
  }

  void setWater(int ml) {
    _checkReset();
    _prefs.setInt(_keyWater, ml);
  }

  Future<void> setWaterTarget(int ml) => _prefs.setInt(_keyWaterTarget, ml);

  // ─── Theme mode ───────────────────────────────────────────────────────────

  /// 'system' | 'light' | 'dark'
  String get themeMode => _prefs.getString(_keyThemeMode) ?? 'system';
  Future<void> setThemeMode(String mode) =>
      _prefs.setString(_keyThemeMode, mode);
}

final storageProvider = FutureProvider<StorageService>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return StorageService(prefs);
});

/// Notifier that exposes today's water count and lets the UI mutate it.
///
/// Initialized to 0 until the underlying SharedPreferences instance is ready,
/// then refreshes itself from storage. This avoids deadlocks where the UI
/// needs a synchronous value but the storage Future hasn't resolved yet.
class WaterNotifier extends StateNotifier<int> {
  WaterNotifier(this._storage) : super(_storage.todaysWaterMl);
  final StorageService _storage;

  void add(int ml) {
    _storage.addWater(ml);
    state = _storage.todaysWaterMl;
  }

  void set(int ml) {
    _storage.setWater(ml);
    state = _storage.todaysWaterMl;
  }

  void refresh() => state = _storage.todaysWaterMl;
}

final waterProvider = StateNotifierProvider<WaterNotifier, int>((ref) {
  // We watch the storageProvider so that when the Future resolves, this
  // provider re-runs and the WaterNotifier is rebuilt with the real value.
  final storageAsync = ref.watch(storageProvider);
  return storageAsync.maybeWhen(
    data: (s) => WaterNotifier(s),
    orElse: () => WaterNotifier(_EmptyStorage()),
  );
});

/// Empty storage used only while the real SharedPreferences future is in
/// flight. Returns 0 for water and 3500 for the target so the UI can render
/// without crashing.
class _EmptyStorage extends StorageService {
  _EmptyStorage() : super(_EmptyPrefs());
  @override
  int get todaysWaterMl => 0;
  @override
  int get waterTargetMl => 3500;
}

class _EmptyPrefs implements SharedPreferences {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
