import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/providers/providers.dart';
import '../../services/storage_service.dart';
import '../../shared/widgets/widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final progressAsync = ref.watch(progressProvider(30));
    final coachAsync = ref.watch(coachThreadProvider);
    final storageAsync = ref.watch(storageProvider);

    return userAsync.when(
      loading: () => const _Skeleton(),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (user) => progressAsync.when(
        loading: () => const _Skeleton(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (progress) {
          final waterMl = storageAsync.maybeWhen(
            data: (s) => s.todaysWaterMl,
            orElse: () => 0,
          );
          final waterTarget = storageAsync.maybeWhen(
            data: (s) => s.waterTargetMl,
            orElse: () => user.dailyWaterTargetMl,
          );
          return _Dashboard(
            user: user,
            progress: progress,
            coachMessage: coachAsync.maybeWhen(
              data: (t) => t?.messages.isNotEmpty == true ? t!.messages.first.content : '',
              orElse: () => '',
            ),
            waterMl: waterMl,
            waterTargetMl: waterTarget,
          );
        },
      ),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  final User user;
  final ProgressData progress;
  final String coachMessage;
  final int waterMl, waterTargetMl;

  const _Dashboard({
    required this.user, required this.progress, required this.coachMessage,
    required this.waterMl, required this.waterTargetMl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening';

    final calPct = progress.today.calories / (user.dailyCalorieTarget ?? 1);
    final protPct = progress.today.protein / (user.dailyProteinTarget ?? 1);
    final carbPct = progress.today.carbs / (user.dailyCarbTarget ?? 1);
    final fatPct = progress.today.fat / (user.dailyFatTarget ?? 1);
    final waterPct = waterMl / (waterTargetMl == 0 ? 1 : waterTargetMl);
    final xpInLvl = user.totalXp % ForgeConstants.xpPerLevel;
    final xpPct = xpInLvl / ForgeConstants.xpPerLevel;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Greeting
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting, style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: ForgeColors.of(context).muted,
                  )),
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.displayMedium,
                      children: [
                        TextSpan(text: '${user.name?.split(' ').first ?? 'Athlete'} '),
                        TextSpan(text: '·', style: TextStyle(color: ForgeColors.of(context).primary)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.local_fire_department, size: 16, color: ForgeColors.of(context).primary),
                      const SizedBox(width: 4),
                      Text(
                        '${user.workoutStreak} day streak',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.emoji_events, size: 16, color: ForgeColors.of(context).primary),
                      const SizedBox(width: 4),
                      Text(
                        'Level ${user.level}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  RingProgress(value: xpPct, size: 56, strokeWidth: 6, showGlow: false,
                    child: Text('${user.level}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('XP PROGRESS', style: Theme.of(context).textTheme.labelSmall),
                      Text('$xpInLvl / ${ForgeConstants.xpPerLevel}', style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        '${ForgeConstants.xpPerLevel - xpInLvl} XP to level ${user.level + 1}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Hero rings row
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: [
            _RingTile(
              value: calPct,
              center: _RingCenter(
                value: progress.today.calories.toString(),
                subtitle: '/ ${user.dailyCalorieTarget} kcal',
              ),
              label: 'Calories',
              icon: Icons.restaurant,
              caption: calPct > 1
                  ? '${((calPct - 1) * 100).round()}% over'
                  : '${((1 - calPct) * 100).round()}% left',
              onTap: () => context.go('/nutrition'),
            ),
            _RingTile(
              value: protPct,
              color: ForgeColors.of(context).orange,
              center: _RingCenter(
                value: progress.today.protein.toString(),
                subtitle: '/ ${user.dailyProteinTarget}g',
              ),
              label: 'Protein',
              icon: Icons.bolt,
              caption: protPct >= 1 ? 'Target hit' : '${progress.today.protein - (user.dailyProteinTarget ?? 0)}g to go',
              onTap: () => context.go('/nutrition'),
            ),
            _RingTile(
              value: waterPct,
              color: ForgeColors.of(context).cyan,
              center: _RingCenter(
                value: '${(waterMl / 1000).toStringAsFixed(1)}L',
                subtitle: '/ ${(waterTargetMl / 1000).toStringAsFixed(1)}L',
              ),
              label: 'Hydration',
              icon: Icons.water_drop,
              caption: '${(waterPct * 100).round()}% of goal',
              onTap: () => context.go('/nutrition'),
            ),
            _RingTile(
              value: (progress.summary.totalVolume / 10000).clamp(0.0, 1.0),
              color: ForgeColors.of(context).violet,
              showGlow: false,
              center: _RingCenter(
                value: progress.summary.totalVolume.round().toString(),
                subtitle: 'kg vol · 30d',
              ),
              label: 'Training',
              icon: Icons.fitness_center,
              caption: '${progress.summary.workoutCount} sessions',
              onTap: () => context.go('/progress'),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Macro split + quick actions
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: "Today's Macros",
                      subtitle: 'Carbs · Protein · Fat distribution',
                      action: null,
                    ),
                    Row(
                      children: [
                        Expanded(child: _MacroStat(context, 'Carbs', progress.today.carbs, user.dailyCarbTarget ?? 1, 'g', ForgeColors.of(context).orange, carbPct)),
                        const SizedBox(width: 8),
                        Expanded(child: _MacroStat(context, 'Protein', progress.today.protein, user.dailyProteinTarget ?? 1, 'g', ForgeColors.of(context).primary, protPct)),
                        const SizedBox(width: 8),
                        Expanded(child: _MacroStat(context, 'Fat', progress.today.fat, user.dailyFatTarget ?? 1, 'g', ForgeColors.of(context).magenta, fatPct)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 8,
                        child: Row(
                          children: [
                            _MacroBar((progress.today.carbs * 4 / (progress.today.calories == 0 ? 1 : progress.today.calories)) * 100, ForgeColors.of(context).orange),
                            _MacroBar((progress.today.protein * 4 / (progress.today.calories == 0 ? 1 : progress.today.calories)) * 100, ForgeColors.of(context).primary),
                            _MacroBar((progress.today.fat * 9 / (progress.today.calories == 0 ? 1 : progress.today.calories)) * 100, ForgeColors.of(context).magenta),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Carbs ${(progress.today.carbs * 4).round()} kcal', style: Theme.of(context).textTheme.bodySmall),
                        Text('Protein ${(progress.today.protein * 4).round()} kcal', style: Theme.of(context).textTheme.bodySmall),
                        Text('Fat ${(progress.today.fat * 9).round()} kcal', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: 'Quick Actions', subtitle: null),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1,
                      children: [
                        _QuickAction(Icons.fitness_center, 'Start\nWorkout', ForgeColors.of(context).primary, () => context.go('/workout')),
                        _QuickAction(Icons.restaurant, 'Log Meal', ForgeColors.of(context).orange, () => context.go('/nutrition')),
                        _QuickAction(Icons.auto_awesome, 'Ask\nCoach', ForgeColors.of(context).violet, () => context.go('/coach')),
                        _QuickAction(Icons.camera_alt, 'Physique', ForgeColors.of(context).cyan, () => context.go('/physique')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Coach insight + consistency
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'AI Coach Insight',
                      subtitle: 'Personalized based on your last 30 days',
                      action: TextButton(
                        onPressed: () => context.go('/coach'),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Open', style: TextStyle(color: ForgeColors.of(context).primary, fontSize: 12)),
                            Icon(Icons.arrow_forward, size: 12, color: ForgeColors.of(context).primary),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ForgeColors.of(context).primary.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ForgeColors.of(context).primary.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: ForgeColors.of(context).primary.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.auto_awesome, color: ForgeColors.of(context).primary, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              coachMessage.isNotEmpty ? coachMessage : 'Loading insight…',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.9),
                              ),
                              maxLines: 6,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Consistency',
                      subtitle: 'Last ${progress.consistency.range} days',
                    ),
                    _ConsistencyRow('Workouts', progress.consistency.workoutPct, Icons.fitness_center, ForgeColors.of(context).primary),
                    const SizedBox(height: 12),
                    _ConsistencyRow('Nutrition', progress.consistency.nutritionPct, Icons.restaurant, ForgeColors.of(context).orange),
                    const SizedBox(height: 12),
                    _ConsistencyRow('Hydration', (waterPct * 100).round(), Icons.water_drop, ForgeColors.of(context).cyan),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.emoji_events, size: 16, color: ForgeColors.of(context).primary),
                            const SizedBox(width: 6),
                            Text('Longest', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        Text('${user.longestStreak} days', style: Theme.of(context).textTheme.titleMedium),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Volume sparkline
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Training Volume',
                subtitle: 'Daily volume (kg) over last 30 days',
                action: TextButton(
                  onPressed: () => context.go('/progress'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('All stats', style: TextStyle(color: ForgeColors.of(context).primary, fontSize: 12)),
                      Icon(Icons.arrow_forward, size: 12, color: ForgeColors.of(context).primary),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: progress.workoutVolume.length,
                  itemBuilder: (context, i) {
                    final d = progress.workoutVolume[i];
                    final max = progress.workoutVolume.fold<double>(0, (a, b) => a > b.volume ? a : b.volume);
                    final h = max == 0 ? 0.0 : (d.volume / max) * 100;
                    return Container(
                      width: 8,
                      margin: const EdgeInsets.only(right: 2),
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: h == 0 ? 0.02 : h / 100,
                        child: Container(
                          decoration: BoxDecoration(
                            color: ForgeColors.of(context).primary.withOpacity(0.8),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('30 days ago', style: Theme.of(context).textTheme.bodySmall),
                  Text('Today', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _MacroStat(BuildContext context, String label, int value, int target, String unit, Color color, double pct) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ForgeColors.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              children: [
                TextSpan(text: value.toString()),
                TextSpan(
                  text: '/$target$unit',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          BarProgress(value: pct, color: color, height: 4),
        ],
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final double pct;
  final Color color;
  const _MacroBar(this.pct, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: pct.round().clamp(1, 100),
      child: Container(color: color),
    );
  }
}

class _RingTile extends StatelessWidget {
  final double value;
  final Color? color;
  final bool showGlow;
  final Widget center;
  final String label, caption;
  final IconData icon;
  final VoidCallback? onTap;
  const _RingTile({
    required this.value, this.color, this.showGlow = true,
    required this.center, required this.label, required this.caption,
    required this.icon, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return GlassCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RingProgress(
            value: value,
            size: 132,
            strokeWidth: 11,
            color: color,
            showGlow: showGlow,
            child: center,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color ?? fc.primary),
              const SizedBox(width: 4),
              Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 2),
          Text(caption, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _RingCenter extends StatelessWidget {
  final String value, subtitle;
  const _RingCenter({required this.value, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedCounter(
          value: double.tryParse(value.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(this.icon, this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ForgeColors.of(context).border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsistencyRow extends StatelessWidget {
  final String label;
  final int pct;
  final IconData icon;
  final Color color;
  const _ConsistencyRow(this.label, this.pct, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 6),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            Text('$pct%', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 6),
        BarProgress(value: pct / 100, color: color, height: 6),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: List.filled(5, Container(
        height: 200,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
        ),
      )),
    );
  }
}
