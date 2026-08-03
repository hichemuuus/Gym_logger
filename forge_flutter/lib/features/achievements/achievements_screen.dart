import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../features/nutrition/providers/nutrition_providers.dart';
import '../../shared/widgets/widgets.dart';

/// Achievements screen.
///
/// With the AI coach removed, achievements are now driven purely by local
/// streak data. We surface the current nutrition streak and a small set of
/// upcoming milestones the user can work toward.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakAsync = ref.watch(nutritionStreakProvider);
    final fc = ForgeColors.of(context);
    final streak = streakAsync.maybeWhen(data: (s) => s, orElse: () => 0);

    final milestones = [
      _Milestone(
          label: 'First meal logged',
          achieved: streak >= 0 || _hasAnyMeals(ref)),
      _Milestone(label: '3-day nutrition streak', achieved: streak >= 3),
      _Milestone(label: '7-day nutrition streak', achieved: streak >= 7),
      _Milestone(label: '14-day nutrition streak', achieved: streak >= 14),
      _Milestone(label: '30-day nutrition streak', achieved: streak >= 30),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: fc.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.local_fire_department_rounded,
                      color: fc.orange, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Current streak',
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
            title: 'Milestones',
            subtitle: 'Tracked locally from your meal history',
          ),
          const SizedBox(height: 8),
          ...milestones.map((m) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: (m.achieved ? fc.primary : fc.muted)
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          m.achieved
                              ? Icons.emoji_events_rounded
                              : Icons.lock_outline,
                          color: m.achieved ? fc.primary : fc.muted,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          m.label,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: m.achieved ? null : fc.muted,
                                  ),
                        ),
                      ),
                      if (m.achieved)
                        Icon(Icons.check_circle, color: fc.primary, size: 20),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: () => context.go('/nutrition'),
            icon: const Icon(Icons.restaurant_rounded),
            label: const Text('Log a meal'),
          ),
        ],
      ),
    );
  }

  bool _hasAnyMeals(WidgetRef ref) {
    // Cheap check — today's meals; if there are any items, "First meal logged"
    // is achieved. We don't need to await; the provider's maybeWhen handles
    // the un-awaited case.
    return ref.read(todayMealsProvider).maybeWhen(
          data: (meals) => meals.any((m) => m.items.isNotEmpty),
          orElse: () => false,
        );
  }
}

class _Milestone {
  final String label;
  final bool achieved;
  const _Milestone({required this.label, required this.achieved});
}
