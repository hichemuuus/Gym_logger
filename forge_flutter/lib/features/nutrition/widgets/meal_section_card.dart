import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/widgets.dart';

/// One meal slot card on the nutrition home page. Shows the meal's items
/// (or an empty state) and navigates to the meal detail on tap.
class MealSectionCard extends StatelessWidget {
  final MealWithItems mealWithItems;
  final String dateIso;

  const MealSectionCard({
    super.key,
    required this.mealWithItems,
    required this.dateIso,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final meal = mealWithItems.meal;
    final items = mealWithItems.items;
    final mealType = MealType.fromKey(meal.mealTypeKey);
    final totalCalories = mealWithItems.totalCalories;

    void openDetail() {
      if (meal.id != null) {
        context.go('/nutrition/meal/${meal.id}');
      } else {
        // Meal row not persisted yet — open by (date, type).
        context.go('/nutrition/meal/$dateIso/${mealType.key}');
      }
    }

    return GlassCard(
      onTap: openDetail,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: fc.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(mealType.icon, color: fc.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mealType.label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      items.isEmpty
                          ? 'Tap to add food'
                          : '${items.length} item${items.length == 1 ? '' : 's'} · $totalCalories kcal',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (meal.photoPath != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(Icons.photo_camera_outlined,
                      size: 16, color: fc.muted),
                ),
              Icon(Icons.chevron_right, color: fc.muted, size: 20),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...items.take(3).map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: Theme.of(context).textTheme.bodyMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${item.calories.round()} kcal',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                )),
            if (items.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+ ${items.length - 3} more',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: fc.muted,
                        fontStyle: FontStyle.italic,
                      ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// A small chip used on the meal detail screen to show a per-item action.
class MealItemActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const MealItemActionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color ?? fc.muted),
              const SizedBox(width: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color ?? fc.muted,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty state shown when a meal has no items yet.
class EmptyMealState extends StatelessWidget {
  final MealType mealType;
  final VoidCallback? onAdd;

  const EmptyMealState({
    super.key,
    required this.mealType,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Icon(mealType.icon, size: 36, color: fc.muted),
            const SizedBox(height: 8),
            Text('Nothing logged for ${mealType.label.toLowerCase()} yet',
                style: Theme.of(context).textTheme.bodySmall),
            if (onAdd != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add food'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A small "remaining" badge that turns red when over budget.
class RemainingBadge extends StatelessWidget {
  final int remaining;
  final String unit;

  const RemainingBadge({
    super.key,
    required this.remaining,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final over = remaining < 0;
    final color = over ? fc.orange : fc.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(over ? Icons.warning_amber_rounded : Icons.check_circle_outline,
              size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            over ? '${remaining.abs()} $unit over' : '$remaining $unit left',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

/// A section header with an optional "see all" action.
class NutritionSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const NutritionSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
