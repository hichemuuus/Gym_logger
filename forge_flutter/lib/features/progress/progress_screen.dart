import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/isar/models.dart';
import '../../features/nutrition/providers/nutrition_providers.dart';
import '../../shared/widgets/widgets.dart';

/// Progress screen — shows the last 7 days of nutrition tracking using the
/// real local data we already have (DailyNutritionSummary rows).
///
/// No placeholder data; if there's no history yet, an empty state is shown.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 6));
    final startDateIso = dateIso(start);
    final endDateIso = dateIso(now);
    final historyAsync = ref.watch(
        dailyNutritionRangeProvider((start: startDateIso, end: endDateIso)));
    final streakAsync = ref.watch(nutritionStreakProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (history) {
          final streak = streakAsync.maybeWhen(data: (s) => s, orElse: () => 0);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Streak card
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: ForgeColors.of(context)
                            .orange
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(Icons.local_fire_department_rounded,
                          color: ForgeColors.of(context).orange, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Nutrition streak',
                              style: Theme.of(context).textTheme.labelSmall),
                          Text('$streak day${streak == 1 ? '' : 's'}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const SectionHeader(
                title: 'Last 7 days',
                subtitle: 'Calories logged per day',
              ),
              const SizedBox(height: 8),

              // Simple bar chart
              if (history.isEmpty)
                _EmptyWeek()
              else
                _WeekBars(history: history),
              const SizedBox(height: 16),

              // Detail list
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Day-by-day'),
                    ...history.reversed.map((s) => _DayRow(summary: s)),
                    if (history.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                              'No history yet — log a meal to get started.',
                              style: Theme.of(context).textTheme.bodySmall),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () => context.go('/nutrition'),
                icon: const Icon(Icons.restaurant_rounded),
                label: const Text('Log a meal'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  final List<DailyNutritionSummaryModel> history;
  const _WeekBars({required this.history});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final maxCal =
        history.fold<int>(0, (m, s) => s.calories > m ? s.calories : m);
    final displayMax = maxCal <= 0 ? 1 : maxCal;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 160,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: history.map((s) {
            final height = (s.calories / displayMax).clamp(0.0, 1.0);
            final date = DateTime.tryParse(s.dateIso);
            final label = date == null
                ? ''
                : [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                    'Sat',
                    'Sun'
                  ][date.weekday - 1];
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      s.calories.toString(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: FractionallySizedBox(
                        widthFactor: 0.6,
                        child: Container(
                          decoration: BoxDecoration(
                            color: fc.primary
                                .withValues(alpha: 0.2 + 0.8 * height),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(label, style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final DailyNutritionSummaryModel summary;
  const _DayRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(summary.dateIso);
    final label = date == null ? summary.dateIso : formatShortDate(date);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            '${summary.calories} kcal',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(width: 16),
          Text(
            '${summary.itemCount} items',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _EmptyWeek extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.show_chart_rounded,
                size: 40, color: ForgeColors.of(context).muted),
            const SizedBox(height: 8),
            Text('No data yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Log a meal and your 7-day chart will appear here.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
