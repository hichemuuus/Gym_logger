import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/isar/models.dart';
import '../../features/nutrition/providers/nutrition_providers.dart';
import '../../services/storage_service.dart';
import '../../shared/widgets/widgets.dart';

/// Home dashboard — at-a-glance view of today's nutrition, with shortcuts
/// to water, workout, and the full nutrition module.
///
/// All numbers update live thanks to Riverpod's reactive providers (every
/// mutation bumps the [nutrition_providers._generationProvider] counter,
/// which causes [todayNutritionProvider] / [userProvider] / etc. to refresh).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final todayNutritionAsync = ref.watch(todayNutritionProvider);
    final streakAsync = ref.watch(nutritionStreakProvider);
    final water = ref.watch(waterProvider);
    final waterTarget = ref.watch(storageProvider).maybeWhen(
          data: (s) => s.waterTargetMl,
          orElse: () => ForgeConstants.defaultWaterTargetMl,
        );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text(_greeting()),
            pinned: false,
            floating: true,
            stretch: true,
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: userAsync.when(
              loading: () => const _Skeleton(),
              error: (e, _) =>
                  _ErrorCard(message: 'Could not load profile: $e'),
              data: (user) => todayNutritionAsync.when(
                loading: () => const _Skeleton(),
                error: (e, _) =>
                    _ErrorCard(message: 'Could not load today: $e'),
                data: (summary) => _DashboardBody(
                  user: user,
                  summary: summary,
                  streak:
                      streakAsync.maybeWhen(data: (s) => s, orElse: () => 0),
                  waterMl: water,
                  waterTargetMl: waterTarget,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }
}

class _DashboardBody extends ConsumerWidget {
  final UserModel user;
  final DailyNutritionSummaryModel summary;
  final int streak;
  final int waterMl;
  final int waterTargetMl;

  const _DashboardBody({
    required this.user,
    required this.summary,
    required this.streak,
    required this.waterMl,
    required this.waterTargetMl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    final targetCalories =
        user.dailyCalorieTarget ?? ForgeConstants.defaultCalorieTarget;
    final targetProtein =
        (user.dailyProteinTarget ?? ForgeConstants.defaultProteinTarget)
            .toDouble();
    final remainingCalories = targetCalories - summary.calories;
    final calPct = targetCalories <= 0
        ? 0.0
        : (summary.calories / targetCalories).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero — calories ring + remaining
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                RingProgress(
                  value: calPct,
                  size: 120,
                  strokeWidth: 12,
                  color: fc.primary,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedCounter(
                        value: summary.calories,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text('/ $targetCalories',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Calories today',
                          style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(height: 4),
                      Text(
                        remainingCalories >= 0
                            ? '$remainingCalories kcal left'
                            : '${remainingCalories.abs()} kcal over',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: remainingCalories >= 0
                                      ? fc.primary
                                      : fc.orange,
                                ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _MiniStat(
                            label: 'Streak',
                            value: '${streak}d',
                            color: fc.orange,
                          ),
                          const SizedBox(width: 8),
                          _MiniStat(
                            label: 'Items',
                            value: '${summary.itemCount}',
                            color: fc.cyan,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 240.ms).slideY(begin: 0.05),
          const SizedBox(height: 16),

          // Macros row
          Row(
            children: [
              Expanded(
                child: _MacroChip(
                  label: 'Protein',
                  value: summary.proteinG,
                  target: targetProtein,
                  unit: 'g',
                  color: fc.orange,
                  icon: Icons.bolt_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MacroChip(
                  label: 'Carbs',
                  value: summary.carbsG,
                  target:
                      (user.dailyCarbTarget ?? ForgeConstants.defaultCarbTarget)
                          .toDouble(),
                  unit: 'g',
                  color: fc.cyan,
                  icon: Icons.grain_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MacroChip(
                  label: 'Fat',
                  value: summary.fatG,
                  target:
                      (user.dailyFatTarget ?? ForgeConstants.defaultFatTarget)
                          .toDouble(),
                  unit: 'g',
                  color: fc.magenta,
                  icon: Icons.water_drop_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick actions grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
            children: [
              _QuickActionCard(
                icon: Icons.restaurant_rounded,
                label: 'Nutrition',
                value: '${summary.calories} kcal',
                color: fc.primary,
                onTap: () => context.push('/nutrition'),
              ),
              _QuickActionCard(
                icon: Icons.water_drop_rounded,
                label: 'Water',
                value:
                    '${(waterMl / 1000).toStringAsFixed(1)}L / ${(waterTargetMl / 1000).toStringAsFixed(1)}L',
                color: fc.cyan,
                onTap: () => context.push('/nutrition'),
                onLongPress: () {
                  ref.read(waterProvider.notifier).add(250);
                  _toast(context, '+250 ml');
                },
              ),
              _QuickActionCard(
                icon: Icons.fitness_center_rounded,
                label: 'Workout',
                value: 'Start session',
                color: fc.violet,
                onTap: () => context.push('/workout'),
              ),
              _QuickActionCard(
                icon: Icons.trending_up_rounded,
                label: 'Progress',
                value: 'See stats',
                color: fc.orange,
                onTap: () => context.push('/progress'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Today's date footer
          Center(
            child: Text(
              '${formatShortDate(DateTime.now())} · data stored locally on this device',
              style: Theme.of(context).textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 700),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final double value;
  final double target;
  final String unit;
  final Color color;
  final IconData icon;

  const _MacroChip({
    required this.label,
    required this.value,
    required this.target,
    required this.unit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final pct = target <= 0 ? 0.0 : (value / target).clamp(0.0, 1.0);
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall),
              Icon(icon, size: 14, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 0)}$unit',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          Text(
            '/ ${target.toStringAsFixed(0)}$unit',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          BarProgress(value: pct, color: color, height: 6),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall),
            Text(value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    )),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      onLongPress: onLongPress,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text('Loading…', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GlassCard(
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent),
            const SizedBox(width: 12),
            Expanded(
              child:
                  Text(message, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}
