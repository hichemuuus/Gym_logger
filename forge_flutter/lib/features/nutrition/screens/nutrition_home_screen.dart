import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/isar/models.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/nutrition_providers.dart';
import '../widgets/macro_ring_card.dart';
import '../widgets/meal_section_card.dart';

/// Top-level nutrition screen — the home of the Nutrition module.
///
/// Shows today's macro progress rings, remaining calories, the four meal
/// cards (Breakfast, Lunch, Dinner, Snacks), and a FAB to add a food to
/// the next meal slot.
class NutritionHomeScreen extends ConsumerWidget {
  const NutritionHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final todayMealsAsync = ref.watch(todayMealsProvider);
    final todayNutritionAsync = ref.watch(todayNutritionProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Nutrition'),
            pinned: false,
            floating: true,
            stretch: true,
            actions: [
              IconButton(
                tooltip: 'Favorites',
                icon: const Icon(Icons.star_outline_rounded),
                onPressed: () => context.push('/nutrition/favorites'),
              ),
              IconButton(
                tooltip: 'Food database',
                icon: const Icon(Icons.search_rounded),
                onPressed: () => context.push('/nutrition/search'),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: userAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) =>
                  _ErrorCard(message: 'Could not load profile: $e'),
              data: (user) => todayNutritionAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) =>
                    _ErrorCard(message: 'Could not load today: $e'),
                data: (summary) => _TodayOverview(
                  user: user,
                  summary: summary,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: NutritionSectionHeader(
                title: "Today's meals",
                subtitle:
                    '${formatShortDate(DateTime.now())} · tap a meal to log',
                actionLabel: 'Search',
                onAction: () => context.push('/nutrition/search'),
              ),
            ),
          ),
          todayMealsAsync.when(
            loading: () => const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: _ErrorCard(message: 'Could not load meals: $e'),
            ),
            data: (meals) => SliverList.builder(
              itemCount: meals.length,
              itemBuilder: (context, i) => Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: MealSectionCard(
                  mealWithItems: meals[i],
                  dateIso: ref.watch(todayDateIsoProvider),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Add to the next slot: pick the first meal type with no items,
          // falling back to the current "meal of day" based on time.
          final now = DateTime.now();
          MealType nextSlot;
          if (now.hour < 11) {
            nextSlot = MealType.breakfast;
          } else if (now.hour < 15) {
            nextSlot = MealType.lunch;
          } else if (now.hour < 18) {
            nextSlot = MealType.snacks;
          } else {
            nextSlot = MealType.dinner;
          }
          final dateIso = ref.read(todayDateIsoProvider);
          context.push('/nutrition/meal/$dateIso/${nextSlot.key}');
        },
        icon: const Icon(Icons.add),
        label: const Text('Log food'),
      ),
    );
  }
}

class _TodayOverview extends ConsumerWidget {
  final UserModel user;
  final DailyNutritionSummaryModel summary;

  const _TodayOverview({required this.user, required this.summary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    final targetCalories =
        user.dailyCalorieTarget ?? ForgeConstants.defaultCalorieTarget;
    final targetProtein =
        (user.dailyProteinTarget ?? ForgeConstants.defaultProteinTarget)
            .toDouble();
    final targetCarbs =
        (user.dailyCarbTarget ?? ForgeConstants.defaultCarbTarget).toDouble();
    final targetFat =
        (user.dailyFatTarget ?? ForgeConstants.defaultFatTarget).toDouble();
    final remainingCalories = targetCalories - summary.calories;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Calories hero card
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                RingProgress(
                  value: targetCalories <= 0
                      ? 0
                      : (summary.calories / targetCalories).clamp(0.0, 1.0),
                  size: 110,
                  strokeWidth: 10,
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
                      Text('Calories',
                          style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(height: 4),
                      Text(
                        remainingCalories >= 0
                            ? '$remainingCalories kcal left'
                            : '${remainingCalories.abs()} kcal over',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: remainingCalories >= 0
                                      ? fc.primary
                                      : fc.orange,
                                ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _MicroStat(
                              label: 'Items',
                              value: '${summary.itemCount}',
                              color: fc.cyan,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MicroStat(
                              label: 'Meals',
                              value: '${summary.mealCount}/4',
                              color: fc.violet,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Macro rings grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85,
            children: [
              MacroRingCard(
                label: 'Protein',
                icon: Icons.bolt_rounded,
                value: summary.proteinG,
                target: targetProtein,
                unit: 'g',
                color: fc.orange,
              ),
              MacroRingCard(
                label: 'Carbs',
                icon: Icons.grain_rounded,
                value: summary.carbsG,
                target: targetCarbs,
                unit: 'g',
                color: fc.cyan,
              ),
              MacroRingCard(
                label: 'Fat',
                icon: Icons.water_drop_rounded,
                value: summary.fatG,
                target: targetFat,
                unit: 'g',
                color: fc.magenta,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MicroStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MicroStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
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
