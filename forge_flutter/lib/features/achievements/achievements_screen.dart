import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/providers/providers.dart';
import '../../shared/widgets/widgets.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(achievementsProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Achievements', style: Theme.of(context).textTheme.displayMedium),
        Text('Level up · earn XP · unlock badges', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 20),
        async.when(
          loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
          error: (e, _) => Text('Error: $e'),
          data: (data) => Column(
            children: [
              _LevelCard(data: data),
              const SizedBox(height: 16),
              ..._groupByCategory(data.achievements).entries.map((e) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: e.key[0].toUpperCase() + e.key.substring(1),
                    subtitle: '${e.value.where((a) => a.unlocked).length} / ${e.value.length} unlocked',
                  ),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.1,
                    children: e.value.map((a) => _AchCard(achievement: a)).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              )),
            ],
          ),
        ),
      ],
    );
  }

  Map<String, List<Achievement>> _groupByCategory(List<Achievement> list) {
    final m = <String, List<Achievement>>{};
    for (final a in list) {
      m.putIfAbsent(a.category, () => []).add(a);
    }
    return m;
  }
}

class _LevelCard extends StatelessWidget {
  final AchievementData data;
  const _LevelCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final xpPct = data.xpInLevel / ForgeConstants.xpPerLevel;
    final unlocked = data.achievements.where((a) => a.unlocked).length;
    return GlassCard(
      child: Row(
        children: [
          RingProgress(value: xpPct, size: 120, strokeWidth: 10, child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('LEVEL', style: Theme.of(context).textTheme.labelSmall),
              AnimatedCounter(value: data.level, style: Theme.of(context).textTheme.displayMedium),
            ],
          )),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('XP Progress', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    Text('${data.xpInLevel} / ${ForgeConstants.xpPerLevel}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 8),
                BarProgress(value: xpPct, height: 10),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _Stat('Total XP', data.totalXp.toString())),
                    Expanded(child: _Stat('Unlocked', '$unlocked/${data.achievements.length}')),
                    Expanded(child: _Stat('To Next', '${data.xpToNext}XP')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 2),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _AchCard extends StatelessWidget {
  final Achievement achievement;
  const _AchCard({required this.achievement});

  static const _tierColors = {
    'bronze': (Color(0xFFCD7F32), Color(0x33CD7F32)),
    'silver': (Color(0xFFC0C0C0), Color(0x33C0C0C0)),
    'gold': (Color(0xFFFFD700), Color(0x33FFD700)),
    'platinum': (Color(0xFFE5E4E2), Color(0x33E5E4E2)),
  };

  static const _icons = {
    'dumbbell': Icons.fitness_center,
    'flame': Icons.local_fire_department,
    'medal': Icons.military_tech,
    'trophy': Icons.emoji_events,
    'star': Icons.star,
    'camera': Icons.camera_alt,
    'apple': Icons.restaurant,
    'utensils': Icons.restaurant,
  };

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final tier = _tierColors[achievement.tier] ?? _tierColors['bronze']!;
    final icon = _icons[achievement.icon] ?? Icons.emoji_events;
    final pct = (achievement.progress / achievement.threshold).clamp(0.0, 1.0);

    return GlassCard(
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: achievement.unlocked ? tier.$2 : Theme.of(context).colorScheme.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: achievement.unlocked
                        ? Icon(icon, color: tier.$1, size: 22)
                        : Icon(Icons.lock, color: fc.muted.withOpacity(0.5), size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(achievement.name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(achievement.description, style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bolt, size: 12, color: fc.primary),
                      const SizedBox(width: 4),
                      Text('+${achievement.xpReward} XP', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Text(achievement.tier[0].toUpperCase() + achievement.tier.substring(1),
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: tier.$1)),
                ],
              ),
              if (!achievement.unlocked && achievement.threshold > 1) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${achievement.progress} / ${achievement.threshold}', style: Theme.of(context).textTheme.bodySmall),
                    Text('${(pct * 100).round()}%', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 2),
                BarProgress(value: pct, height: 4),
              ],
            ],
          ),
          if (achievement.unlocked)
            Positioned(
              top: 0, right: 0,
              child: Container(
                width: 18, height: 18,
                decoration: BoxDecoration(color: fc.primary, shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 12, color: Colors.black),
              ),
            ),
        ],
      ),
    );
  }
}
