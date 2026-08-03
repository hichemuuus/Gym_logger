import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../core/utils/macro_utils.dart';
import '../../../data/models/isar/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../services/meal_photo_service.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/nutrition_providers.dart';
import '../widgets/meal_section_card.dart';

/// Meal detail page — list the items in a meal, edit / delete / duplicate
/// each item, attach a photo, and see live macro totals.
///
/// Can be opened either with an existing [mealId] or with a
/// [dateIso] + [mealTypeKey] pair when the meal row doesn't exist yet
/// (the meal row is created on first item add by [MealRepository.addItem]).
class MealDetailScreen extends ConsumerStatefulWidget {
  final int? mealId;
  final String? dateIso;
  final String? mealTypeKey;

  const MealDetailScreen({
    super.key,
    this.mealId,
    this.dateIso,
    this.mealTypeKey,
  }) : assert(mealId != null || (dateIso != null && mealTypeKey != null),
            'Either mealId or (dateIso + mealTypeKey) must be provided');

  @override
  ConsumerState<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends ConsumerState<MealDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final mealAsync = widget.mealId != null
        ? ref.watch(mealWithItemsProvider(widget.mealId!))
        : ref.watch(mealByDateAndTypeProvider(
            (
              dateIso: widget.dateIso!,
              mealType: MealType.fromKey(widget.mealTypeKey!)
            ),
          ));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/nutrition'),
        ),
        title: Text(_resolveTitle(mealAsync)),
        actions: [
          if (widget.mealId != null)
            PopupMenuButton<String>(
              onSelected: (v) => _onMenuAction(v, mealAsync),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'photo',
                  child: ListTile(
                    leading: Icon(Icons.photo_camera_outlined),
                    title: Text('Change photo'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
                const PopupMenuItem(
                  value: 'clear_photo',
                  child: ListTile(
                    leading: Icon(Icons.image_not_supported_outlined),
                    title: Text('Remove photo'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading:
                        Icon(Icons.delete_outline, color: Colors.redAccent),
                    title: Text('Delete meal',
                        style: TextStyle(color: Colors.redAccent)),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
            ),
        ],
      ),
      body: mealAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load meal: $e',
                style: Theme.of(context).textTheme.bodyMedium),
          ),
        ),
        data: (mealWithItems) {
          if (mealWithItems == null) {
            return const Center(child: Text('Meal not found.'));
          }
          return _MealBody(mealWithItems: mealWithItems);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final mealWithItems = mealAsync.maybeWhen(
            data: (m) => m,
            orElse: () => null,
          );
          final dateIso = mealWithItems?.meal.dateIso ?? widget.dateIso!;
          final mealTypeKey =
              mealWithItems?.meal.mealTypeKey ?? widget.mealTypeKey!;
          // Pass meal id (if any) + meal context so the search screen can
          // pre-fill the add target.
          await context.push(
              '/nutrition/search?mealId=${widget.mealId ?? ''}&dateIso=$dateIso&mealType=$mealTypeKey');
        },
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
      ),
    );
  }

  String _resolveTitle(AsyncValue<MealWithItems?> mealAsync) {
    final meal = mealAsync.maybeWhen(
      data: (m) => m?.meal,
      orElse: () => null,
    );
    if (meal != null) {
      return MealType.fromKey(meal.mealTypeKey).label;
    }
    if (widget.mealTypeKey != null) {
      return MealType.fromKey(widget.mealTypeKey!).label;
    }
    return 'Meal';
  }

  Future<void> _onMenuAction(
    String action,
    AsyncValue<MealWithItems?> mealAsync,
  ) async {
    final mealId = widget.mealId;
    if (mealId == null) return;
    final meal = mealAsync.maybeWhen(
      data: (m) => m?.meal,
      orElse: () => null,
    );
    if (meal == null) return;

    switch (action) {
      case 'photo':
        final picker = ref.read(mealPhotoServiceProvider);
        final path = await _showPhotoSourceSheet();
        if (path == null) return;
        final saved = await picker.pickAndSave(fromCamera: path == 'camera');
        if (saved == null) return;
        await ref.read(setMealPhotoActionProvider)(
            mealId: mealId, photoPath: saved);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Photo attached'),
                duration: Duration(milliseconds: 800)),
          );
        }
        break;
      case 'clear_photo':
        if (meal.photoPath != null) {
          await ref.read(mealPhotoServiceProvider).delete(meal.photoPath);
        }
        await ref.read(setMealPhotoActionProvider)(
            mealId: mealId, photoPath: null);
        break;
      case 'delete':
        final ok = await _confirmDelete();
        if (!ok) return;
        if (meal.photoPath != null) {
          await ref.read(mealPhotoServiceProvider).delete(meal.photoPath);
        }
        await ref.read(deleteMealActionProvider)(mealId);
        if (mounted) context.go('/nutrition');
        break;
    }
  }

  Future<String?> _showPhotoSourceSheet() {
    return showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.of(context).pop('camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.of(context).pop('gallery'),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDelete() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete meal?'),
            content: const Text(
              'This will remove the meal and all its items. '
              'This cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _MealBody extends ConsumerWidget {
  final MealWithItems mealWithItems;

  const _MealBody({required this.mealWithItems});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    final meal = mealWithItems.meal;
    final items = mealWithItems.items;
    final mealType = MealType.fromKey(meal.mealTypeKey);

    final totals = MacroTotals(
      calories: mealWithItems.totalCalories,
      proteinG: mealWithItems.totalProteinG,
      carbsG: mealWithItems.totalCarbsG,
      fatG: mealWithItems.totalFatG,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        // Optional photo
        if (meal.photoPath != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.file(
              File(meal.photoPath!),
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Container(
                height: 200,
                color: fc.card,
                child: Center(
                  child: Icon(Icons.broken_image_outlined, color: fc.muted),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Macro totals bar
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${mealType.label} totals',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(
                    '${totals.calories} kcal',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: fc.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _MacroPill(
                      label: 'Protein',
                      value: totals.proteinG,
                      unit: 'g',
                      color: fc.orange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MacroPill(
                      label: 'Carbs',
                      value: totals.carbsG,
                      unit: 'g',
                      color: fc.cyan,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MacroPill(
                      label: 'Fat',
                      value: totals.fatG,
                      unit: 'g',
                      color: fc.magenta,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Items header
        if (items.isEmpty)
          EmptyMealState(mealType: mealType)
        else ...[
          NutritionSectionHeader(
            title: 'Items',
            subtitle: '${items.length} logged',
          ),
          ...items.map((item) => _MealItemTile(item: item)),
        ],
      ],
    );
  }
}

class _MacroPill extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final Color color;

  const _MacroPill({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(label.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)}$unit',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _MealItemTile extends ConsumerWidget {
  final MealItemModel item;

  const _MealItemTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.serving} · ${item.grams.toStringAsFixed(0)}g',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${item.calories.round()} kcal',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fc.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _MiniMacro('P', item.proteinG, fc.orange),
                const SizedBox(width: 6),
                _MiniMacro('C', item.carbsG, fc.cyan),
                const SizedBox(width: 6),
                _MiniMacro('F', item.fatG, fc.magenta),
                const Spacer(),
                PopupMenuButton<String>(
                  tooltip: 'Item actions',
                  icon: Icon(Icons.more_horiz, color: fc.muted, size: 20),
                  onSelected: (v) => _onItemAction(context, ref, v),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'duplicate',
                      child: ListTile(
                        leading: Icon(Icons.copy_outlined),
                        title: Text('Duplicate'),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'favorite',
                      child: ListTile(
                        leading: Icon(Icons.star_outline),
                        title: Text('Save as favorite'),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'database',
                      child: ListTile(
                        leading: Icon(Icons.bookmark_add_outlined),
                        title: Text('Save to food database'),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading:
                            Icon(Icons.delete_outline, color: Colors.redAccent),
                        title: Text('Delete',
                            style: TextStyle(color: Colors.redAccent)),
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (item.notes != null && item.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                item.notes!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: fc.muted,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _onItemAction(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) async {
    switch (action) {
      case 'edit':
        await context.push(
          '/nutrition/food/new?foodId=${item.foodId ?? ''}&mealItemId=${item.id}',
        );
        break;
      case 'duplicate':
        await ref.read(duplicateMealItemActionProvider)(item.id!);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item duplicated'),
              duration: Duration(milliseconds: 800),
            ),
          );
        }
        break;
      case 'favorite':
      case 'database':
        final foodRepo = await ref.read(foodRepositoryProvider.future);
        final food = await foodRepo.promoteFromMealItem(item);
        if (action == 'favorite') {
          final favRepo = await ref.read(favoriteFoodRepositoryProvider.future);
          await favRepo.add(food);
          ref.invalidate(favoritesProvider);
        }
        ref.invalidate(foodsProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(action == 'favorite'
                  ? 'Added to favorites'
                  : 'Saved to food database'),
              duration: const Duration(milliseconds: 800),
            ),
          );
        }
        break;
      case 'delete':
        final ok = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete item?'),
                content: Text('${item.name} will be removed from this meal.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ) ??
            false;
        if (!ok) return;
        await ref.read(deleteMealItemActionProvider)(item.id!);
        break;
    }
  }
}

class _MiniMacro extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _MiniMacro(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  )),
          const SizedBox(width: 4),
          Text(
            value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
