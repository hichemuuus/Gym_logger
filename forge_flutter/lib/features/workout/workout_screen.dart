import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/widgets.dart';

/// Workout screen.
///
/// The workout module is on the roadmap (see CHANGELOG.md). For now this
/// screen is a clearly-marked placeholder so navigation has no dead ends.
class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Train')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: fc.violet.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.fitness_center_rounded,
                      color: fc.violet, size: 26),
                ),
                const SizedBox(height: 16),
                Text('Workout module — coming next',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'This phase of the offline-first rewrite focuses on the '
                  'Nutrition module. The workout flow (exercises, sets, rest '
                  'timer, session history) is on the roadmap and will land in '
                  'the next release.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  'In the meantime, log today\'s calories from the Nutrition tab.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.go('/nutrition'),
                  icon: const Icon(Icons.restaurant_rounded),
                  label: const Text('Open Nutrition'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const GlassCard(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: 'Planned features'),
                _PlannedItem('Exercise database (offline, seeded)'),
                _PlannedItem('Set logging with reps, weight, RPE, RIR'),
                _PlannedItem('Rest timer overlay'),
                _PlannedItem('Workout session history & PRs'),
                _PlannedItem('Volume progression charts'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlannedItem extends StatelessWidget {
  final String text;
  const _PlannedItem(this.text);

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, size: 16, color: fc.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
