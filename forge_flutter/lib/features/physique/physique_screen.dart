import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../shared/widgets/widgets.dart';

/// Physique screen.
///
/// The physique module (progress photos, body measurements, weight tracking)
/// is on the roadmap (see CHANGELOG.md). For now this screen is a
/// clearly-marked placeholder so navigation has no dead ends.
class PhysiqueScreen extends ConsumerWidget {
  const PhysiqueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physique')),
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
                    color: fc.magenta.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.camera_alt_rounded,
                      color: fc.magenta, size: 26),
                ),
                const SizedBox(height: 16),
                Text('Physique module — on the roadmap',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Progress photos and body measurements will be stored '
                  'locally on your device. No cloud uploads, no AI analysis.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/nutrition'),
                  icon: const Icon(Icons.restaurant_rounded),
                  label: const Text('Log nutrition'),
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
                _PlannedItem(
                    'Front / side / back progress photos (local-only)'),
                _PlannedItem('Body weight chart'),
                _PlannedItem('Body measurements (chest, waist, arms, legs)'),
                _PlannedItem('Body fat estimate (US Navy formula)'),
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
