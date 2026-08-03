import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../data/models/isar/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/nutrition_providers.dart';

/// Food search / picker page.
///
/// Used by the meal detail screen to add an item to a meal. Lets the user:
///   - search the local food database,
///   - browse favorites,
///   - tap a food to add it to the current meal (one tap),
///   - long-press to edit the food,
///   - or create a brand new custom food via the FAB.
class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read the optional meal context from query params so we know where to
    // deposit the chosen food.
    final state = GoRouterState.of(context);
    final mealId = int.tryParse(state.uri.queryParameters['mealId'] ?? '');
    final dateIso = state.uri.queryParameters['dateIso'];
    final mealTypeKey = state.uri.queryParameters['mealType'];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search foods…',
            border: InputBorder.none,
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'All foods'),
            Tab(text: 'Favorites'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _AllFoodsTab(
            query: _query,
            mealId: mealId,
            dateIso: dateIso,
            mealTypeKey: mealTypeKey,
          ),
          _FavoritesTab(
            query: _query,
            mealId: mealId,
            dateIso: dateIso,
            mealTypeKey: mealTypeKey,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          '/nutrition/food/new'
          '?mealId=${mealId ?? ''}'
          '&dateIso=${dateIso ?? ''}'
          '&mealType=${mealTypeKey ?? ''}',
        ),
        icon: const Icon(Icons.add),
        label: const Text('New food'),
      ),
    );
  }
}

class _AllFoodsTab extends ConsumerWidget {
  final String query;
  final int? mealId;
  final String? dateIso;
  final String? mealTypeKey;

  const _AllFoodsTab({
    required this.query,
    required this.mealId,
    required this.dateIso,
    required this.mealTypeKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foodsAsync = ref.watch(foodSearchProvider(query));
    return foodsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (foods) {
        if (foods.isEmpty) {
          return _EmptyState(
            query: query,
            onCreate: () => context.push(
              '/nutrition/food/new'
              '?mealId=${mealId ?? ''}'
              '&dateIso=${dateIso ?? ''}'
              '&mealType=${mealTypeKey ?? ''}',
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: foods.length,
          itemBuilder: (context, i) {
            final food = foods[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _FoodTile(
                food: food,
                onTap: () => _addFoodToMeal(context, ref, food),
                onLongPress: () => context.push('/nutrition/food/${food.id}'),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _addFoodToMeal(
    BuildContext context,
    WidgetRef ref,
    FoodModel food,
  ) async {
    if (dateIso == null || mealTypeKey == null) {
      // No meal context — just navigate to the food editor.
      context.push('/nutrition/food/${food.id}');
      return;
    }
    final mealType = MealType.fromKey(mealTypeKey!);
    final input = MealItemInput.fromFood(food);
    await ref.read(addMealItemActionProvider)(
      dateIso: dateIso!,
      mealType: mealType,
      input: input,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food.name} added to ${mealType.label}'),
          duration: const Duration(milliseconds: 900),
        ),
      );
      context.pop();
    }
  }
}

class _FavoritesTab extends ConsumerWidget {
  final String query;
  final int? mealId;
  final String? dateIso;
  final String? mealTypeKey;

  const _FavoritesTab({
    required this.query,
    required this.mealId,
    required this.dateIso,
    required this.mealTypeKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favAsync = ref.watch(favoritesProvider);
    return favAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (favs) {
        final filtered = query.isEmpty
            ? favs
            : favs
                .where(
                    (f) => f.name.toLowerCase().contains(query.toLowerCase()))
                .toList();
        if (filtered.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_border_rounded,
                      size: 48, color: ForgeColors.of(context).muted),
                  const SizedBox(height: 8),
                  Text(
                    query.isEmpty
                        ? 'No favorites yet'
                        : 'No favorites match "$query"',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    query.isEmpty
                        ? 'Tap the star icon on a food to save it here.'
                        : 'Try a different search.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: filtered.length,
          itemBuilder: (context, i) {
            final fav = filtered[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _FavoriteTile(
                favorite: fav,
                onTap: () => _addFavoriteToMeal(context, ref, fav),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _addFavoriteToMeal(
    BuildContext context,
    WidgetRef ref,
    FavoriteFoodModel fav,
  ) async {
    if (dateIso == null || mealTypeKey == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Open this from a meal to add the food.')),
      );
      return;
    }
    final mealType = MealType.fromKey(mealTypeKey!);
    final input = MealItemInput(
      foodId: fav.foodId,
      name: fav.name,
      serving: fav.serving,
      grams: fav.servingGrams,
      calories: fav.calories,
      proteinG: fav.proteinG,
      carbsG: fav.carbsG,
      fatG: fav.fatG,
      notes: fav.notes,
    );
    await ref.read(addMealItemActionProvider)(
      dateIso: dateIso!,
      mealType: mealType,
      input: input,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${fav.name} added to ${mealType.label}'),
          duration: const Duration(milliseconds: 900),
        ),
      );
      context.pop();
    }
  }
}

class _FoodTile extends ConsumerWidget {
  final FoodModel food;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _FoodTile({
    required this.food,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    final isFavAsync = ref.watch(isFavoriteProvider(food.id!));
    final isFav = isFavAsync.maybeWhen(data: (v) => v, orElse: () => false);
    return GlassCard(
      onTap: onTap,
      onLongPress: onLongPress,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${food.serving} · ${food.calories.round()} kcal · '
                  'P ${food.proteinG.toStringAsFixed(0)} '
                  'C ${food.carbsG.toStringAsFixed(0)} '
                  'F ${food.fatG.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isFav ? 'Remove favorite' : 'Save favorite',
            icon: Icon(
              isFav ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isFav ? fc.orange : fc.muted,
            ),
            onPressed: () async {
              await ref.read(toggleFavoriteActionProvider)(food);
            },
          ),
        ],
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final FavoriteFoodModel favorite;
  final VoidCallback onTap;

  const _FavoriteTile({required this.favorite, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: fc.orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.star_rounded, color: fc.orange, size: 18),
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
          const Icon(Icons.add_circle_rounded),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String query;
  final VoidCallback onCreate;

  const _EmptyState({required this.query, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              query.isEmpty ? Icons.restaurant_menu : Icons.search_off_rounded,
              size: 48,
              color: ForgeColors.of(context).muted,
            ),
            const SizedBox(height: 8),
            Text(
              query.isEmpty ? 'No foods yet' : 'No foods match "$query"',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              query.isEmpty
                  ? 'Create your first food to start logging.'
                  : 'Try a different search, or create a new food.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Create food'),
            ),
          ],
        ),
      ),
    );
  }
}
