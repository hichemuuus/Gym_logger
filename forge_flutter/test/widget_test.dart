import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:forge_flutter/core/constants.dart';
import 'package:forge_flutter/core/utils/date_utils.dart';
import 'package:forge_flutter/core/utils/macro_utils.dart';

void main() {
  group('MealType', () {
    test('label is human-readable', () {
      expect(MealType.breakfast.label, 'Breakfast');
      expect(MealType.lunch.label, 'Lunch');
      expect(MealType.dinner.label, 'Dinner');
      expect(MealType.snacks.label, 'Snacks');
    });

    test('key is stable across versions', () {
      // The key is persisted in Isar — changing it would break old data.
      expect(MealType.breakfast.key, 'breakfast');
      expect(MealType.lunch.key, 'lunch');
      expect(MealType.dinner.key, 'dinner');
      expect(MealType.snacks.key, 'snacks');
    });

    test('fromKey round-trips', () {
      for (final t in MealType.values) {
        expect(MealType.fromKey(t.key), t);
      }
    });

    test('fromKey falls back to snacks on unknown value', () {
      expect(MealType.fromKey('unknown'), MealType.snacks);
    });
  });

  group('date utils', () {
    test('dateIso formats as yyyy-MM-dd', () {
      expect(dateIso(DateTime(2026, 8, 4)), '2026-08-04');
      expect(dateIso(DateTime(2026, 12, 31)), '2026-12-31');
      expect(dateIso(DateTime(2026, 1, 1)), '2026-01-01');
    });

    test('parseDateIso is the inverse of dateIso', () {
      final d = DateTime(2026, 8, 4);
      final iso = dateIso(d);
      final parsed = parseDateIso(iso);
      expect(parsed, isNotNull);
      expect(parsed!.year, 2026);
      expect(parsed.month, 8);
      expect(parsed.day, 4);
    });

    test('parseDateIso returns null on malformed input', () {
      expect(parseDateIso(null), isNull);
      expect(parseDateIso(''), isNull);
      expect(parseDateIso('not-a-date'), isNull);
    });

    test('formatShortDate is "Mon D"', () {
      expect(formatShortDate(DateTime(2026, 7, 31)), 'Jul 31');
    });

    test('formatTime is "H:MM AM/PM"', () {
      expect(formatTime(DateTime(2026, 1, 1, 17, 30)), '5:30 PM');
      expect(formatTime(DateTime(2026, 1, 1, 9, 5)), '9:05 AM');
      expect(formatTime(DateTime(2026, 1, 1, 0, 0)), '12:00 AM');
      expect(formatTime(DateTime(2026, 1, 1, 12, 0)), '12:00 PM');
    });
  });

  group('MacroTotals', () {
    test('zero is all zeros', () {
      expect(MacroTotals.zero.calories, 0);
      expect(MacroTotals.zero.proteinG, 0);
      expect(MacroTotals.zero.carbsG, 0);
      expect(MacroTotals.zero.fatG, 0);
    });

    test('add sums componentwise', () {
      const a = MacroTotals(
        calories: 100,
        proteinG: 10,
        carbsG: 20,
        fatG: 5,
      );
      const b = MacroTotals(
        calories: 200,
        proteinG: 15,
        carbsG: 25,
        fatG: 10,
      );
      final sum = a + b;
      expect(sum.calories, 300);
      expect(sum.proteinG, 25);
      expect(sum.carbsG, 45);
      expect(sum.fatG, 15);
    });

    test('remainingAgainst subtracts eaten from target', () {
      const eaten = MacroTotals(
        calories: 1800,
        proteinG: 120,
        carbsG: 200,
        fatG: 60,
      );
      const target = MacroTotals(
        calories: 2400,
        proteinG: 180,
        carbsG: 260,
        fatG: 75,
      );
      final remaining = eaten.remainingAgainst(target);
      expect(remaining.calories, 600);
      expect(remaining.proteinG, 60);
      expect(remaining.carbsG, 60);
      expect(remaining.fatG, 15);
    });

    test('remainingAgainst goes negative when over budget', () {
      const eaten = MacroTotals(
        calories: 2600,
        proteinG: 200,
        carbsG: 0,
        fatG: 0,
      );
      const target = MacroTotals(
        calories: 2400,
        proteinG: 180,
        carbsG: 0,
        fatG: 0,
      );
      final remaining = eaten.remainingAgainst(target);
      expect(remaining.calories, -200);
      expect(remaining.proteinG, -20);
    });
  });

  group('scaleMacro', () {
    test('scales linearly for positive serving grams', () {
      final scaled = scaleMacro(
        foodValue: 200,
        foodGrams: 100,
        targetGrams: 50,
      );
      expect(scaled, 100);
    });

    test('returns the original value when foodGrams is 0 (avoid NaN)', () {
      final scaled = scaleMacro(
        foodValue: 200,
        foodGrams: 0,
        targetGrams: 100,
      );
      expect(scaled, 200);
    });

    test('returns 0 when target is 0', () {
      final scaled = scaleMacro(
        foodValue: 200,
        foodGrams: 100,
        targetGrams: 0,
      );
      expect(scaled, 0);
    });
  });

  group('ForgeConstants', () {
    test('defaults are positive', () {
      expect(ForgeConstants.defaultCalorieTarget, greaterThan(0));
      expect(ForgeConstants.defaultProteinTarget, greaterThan(0));
      expect(ForgeConstants.defaultCarbTarget, greaterThan(0));
      expect(ForgeConstants.defaultFatTarget, greaterThan(0));
      expect(ForgeConstants.defaultWaterTargetMl, greaterThan(0));
    });
  });

  group('estimate1RM', () {
    test('returns weight when reps <= 1', () {
      expect(estimate1RM(100, 1), 100);
      expect(estimate1RM(100, 0), 100);
    });

    test('scales up with more reps', () {
      final one = estimate1RM(100, 1);
      final five = estimate1RM(100, 5);
      final ten = estimate1RM(100, 10);
      expect(five, greaterThan(one));
      expect(ten, greaterThan(five));
    });
  });

  // Smoke test: a trivial MaterialApp still builds.
  testWidgets('App builds without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('FORGE'))),
      ),
    );
    expect(find.text('FORGE'), findsOneWidget);
  });
}
