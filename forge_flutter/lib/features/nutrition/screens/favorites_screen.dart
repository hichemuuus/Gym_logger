import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../data/models/isar/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/nutrition_providers.dart';

/// Standalone favorites page (reachable from the nutrition home action bar).
///
/// Each row has a one-tap "add to today's appropriate meal" button — the
/// meal type is chosen based on the current time of day, mirroring the
/// FAB on the nutrition home screen.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favAsync = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Favorites'),
      ),
      body: favAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (favs) {
          if (favs.isEmpty) {
            return _EmptyFavorites(
                onBrowse: () => context.push('/nutrition/search'));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: favs.length,
            itemBuilder: (context, i) {
              final fav = favs[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _FavoriteRow(favorite: fav),
              );
            },
          );
        },
      ),
    );
  }
}

class _FavoriteRow extends ConsumerWidget {
  final FavoriteFoodModel favorite;

  const _FavoriteRow({required this.favorite});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: fc.orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.star_rounded, color: fc.orange, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  favorite.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${favorite.serving} · ${favorite.calories.round()} kcal · '
                  'P ${favorite.proteinG.toStringAsFixed(0)} '
                  'C ${favorite.carbsG.toStringAsFixed(0)} '
                  'F ${favorite.fatG.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Add to current meal',
            icon: Icon(Icons.add_circle_rounded, color: fc.primary),
            onPressed: () => _addToday(context, ref),
          ),
          IconButton(
            tooltip: 'Remove favorite',
            icon: Icon(Icons.delete_outline, color: fc.muted),
            onPressed: () async {
              final ok = await _confirmRemove(context);
              if (!ok) return;
              final repo =
                  await ref.read(favoriteFoodRepositoryProvider.future);
              await repo.removeByFoodId(favorite.foodId);
              ref.invalidate(favoritesProvider);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _addToday(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    MealType mealType;
    if (now.hour < 11) {
      mealType = MealType.breakfast;
    } else if (now.hour < 15) {
      mealType = MealType.lunch;
    } else if (now.hour < 18) {
      mealType = MealType.snacks;
    } else {
      mealType = MealType.dinner;
    }
    final dateIso = ref.read(todayDateIsoProvider);
    final input = MealItemInput(
      foodId: favorite.foodId,
      name: favorite.name,
      serving: favorite.serving,
      grams: favorite.servingGrams,
      calories: favorite.calories,
      proteinG: favorite.proteinG,
      carbsG: favorite.carbsG,
      fatG: favorite.fatG,
      notes: favorite.notes,
    );
    await ref.read(addMealItemActionProvider)(
      dateIso: dateIso,
      mealType: mealType,
      input: input,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${favorite.name} added to ${mealType.label}'),
          duration: const Duration(milliseconds: 900),
        ),
      );
    }
  }

  Future<bool> _confirmRemove(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Remove favorite?'),
            content:
                Text('${favorite.name} will be removed from your favorites.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Remove'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _EmptyFavorites extends StatelessWidget {
  final VoidCallback onBrowse;

  const _EmptyFavorites({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star_border_rounded,
              size: 56,
              color: ForgeColors.of(context).muted,
            ),
            const SizedBox(height: 12),
            Text(
              'No favorites yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Tap the star icon on any food to save it here for one-tap logging.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onBrowse,
              icon: const Icon(Icons.search_rounded),
              label: const Text('Browse foods'),
            ),
          ],
        ),
      ),
    );
  }
}
