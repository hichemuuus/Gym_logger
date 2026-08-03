import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../data/models/isar/models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/nutrition_providers.dart';
import '../widgets/meal_section_card.dart' show NutritionSectionHeader;

/// Food editor — create or edit a [FoodModel].
///
/// Validates that:
///   - name is non-empty,
///   - servingGrams > 0,
///   - macros are >= 0.
///
/// Accepts an optional [initialFoodId] (edit mode) and an optional
/// [returnMealId] — when set, after saving, the editor adds the saved food
/// to that meal and pops back to the meal detail screen.
class FoodEditorScreen extends ConsumerStatefulWidget {
  final int? initialFoodId;
  final int? returnMealId;
  final String? returnDateIso;
  final String? returnMealTypeKey;
  final int? initialMealItemId;

  const FoodEditorScreen({
    super.key,
    this.initialFoodId,
    this.returnMealId,
    this.returnDateIso,
    this.returnMealTypeKey,
    this.initialMealItemId,
  });

  @override
  ConsumerState<FoodEditorScreen> createState() => _FoodEditorScreenState();
}

class _FoodEditorScreenState extends ConsumerState<FoodEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _servingCtrl = TextEditingController();
  final _gramsCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _carbsCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _autoScale = true;
  FoodModel? _editing;
  MealItemModel? _editingMealItem;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final state = GoRouterState.of(context);
    final foodId = widget.initialFoodId ??
        int.tryParse(state.uri.queryParameters['foodId'] ?? '');
    final mealItemId = widget.initialMealItemId ??
        int.tryParse(state.uri.queryParameters['mealItemId'] ?? '');

    if (foodId != null) {
      final repo = await ref.read(foodRepositoryProvider.future);
      final food = await repo.byId(foodId);
      if (food != null) {
        _editing = food;
        _populateFromFood(food);
      }
    } else if (mealItemId != null) {
      // Editing an existing meal item — load it as starting values.
      final isar = await ref.read(isarProvider.future);
      final item = await isar.mealItemModels.get(mealItemId);
      if (item != null) {
        _editingMealItem = item;
        _populateFromMealItem(item);
      }
    } else {
      // New food defaults.
      _gramsCtrl.text = '100';
      _servingCtrl.text = '100g';
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  void _populateFromFood(FoodModel food) {
    _nameCtrl.text = food.name;
    _servingCtrl.text = food.serving;
    _gramsCtrl.text = food.servingGrams.toStringAsFixed(0);
    _caloriesCtrl.text = food.calories.toStringAsFixed(0);
    _proteinCtrl.text = food.proteinG.toStringAsFixed(0);
    _carbsCtrl.text = food.carbsG.toStringAsFixed(0);
    _fatCtrl.text = food.fatG.toStringAsFixed(0);
    _notesCtrl.text = food.notes ?? '';
  }

  void _populateFromMealItem(MealItemModel item) {
    _nameCtrl.text = item.name;
    _servingCtrl.text = item.serving;
    _gramsCtrl.text = item.grams.toStringAsFixed(0);
    _caloriesCtrl.text = item.calories.toStringAsFixed(0);
    _proteinCtrl.text = item.proteinG.toStringAsFixed(0);
    _carbsCtrl.text = item.carbsG.toStringAsFixed(0);
    _fatCtrl.text = item.fatG.toStringAsFixed(0);
    _notesCtrl.text = item.notes ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _servingCtrl.dispose();
    _gramsCtrl.dispose();
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Food')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final isEditingMealItem = _editingMealItem != null;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(isEditingMealItem
            ? 'Edit item'
            : (_editing == null ? 'New food' : 'Edit food')),
        actions: [
          if (_editing != null)
            IconButton(
              tooltip: 'Delete food',
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _onDeleteFood,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Identity
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const NutritionSectionHeader(title: 'Identity'),
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Food name *',
                      hintText: 'e.g. Greek yogurt, plain',
                    ),
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _servingCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Serving description',
                      hintText: 'e.g. 1 cup (150g)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _gramsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Serving grams *',
                      suffixText: 'g',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      final n = double.tryParse(v ?? '');
                      if (n == null || n <= 0) {
                        return 'Enter a number greater than 0';
                      }
                      return null;
                    },
                    onChanged: (_) => _maybeAutoScale(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Macros
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NutritionSectionHeader(
                    title: 'Macros per serving',
                    subtitle: _autoScale
                        ? 'Auto-scaled when grams change'
                        : 'Enter values directly',
                    actionLabel: _autoScale ? 'Auto' : 'Manual',
                    onAction: () => setState(() => _autoScale = !_autoScale),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _MacroField(
                          controller: _caloriesCtrl,
                          label: 'Calories',
                          suffix: 'kcal',
                          color: ForgeColors.of(context).primary,
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            if (n == null || n < 0) return '≥ 0';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MacroField(
                          controller: _proteinCtrl,
                          label: 'Protein',
                          suffix: 'g',
                          color: ForgeColors.of(context).orange,
                          validator: _nonNegative,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _MacroField(
                          controller: _carbsCtrl,
                          label: 'Carbs',
                          suffix: 'g',
                          color: ForgeColors.of(context).cyan,
                          validator: _nonNegative,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MacroField(
                          controller: _fatCtrl,
                          label: 'Fat',
                          suffix: 'g',
                          color: ForgeColors.of(context).magenta,
                          validator: _nonNegative,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Notes
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const NutritionSectionHeader(title: 'Notes'),
                  TextFormField(
                    controller: _notesCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Optional — e.g. brand, preparation, etc.',
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _saving ? null : _onSave,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(isEditingMealItem ? 'Save item' : 'Save food'),
            ),
          ],
        ),
      ),
    );
  }

  String? _nonNegative(String? v) {
    final n = double.tryParse(v ?? '');
    if (n == null || n < 0) return '≥ 0';
    return null;
  }

  /// When auto-scale is on, remember the per-100g macros and re-scale them
  /// whenever the user edits the grams field. We compute the per-100g density
  /// when grams changes from a non-zero value, then apply it on subsequent edits.
  void _maybeAutoScale() {
    if (!_autoScale) return;
    final grams = double.tryParse(_gramsCtrl.text);
    if (grams == null || grams <= 0) return;
    // Simple scaling: keep the per-100g value stable across gram edits.
    // We use the previous grams as the reference. For the first edit (no
    // previous), we treat the current values as per-current-grams and don't
    // scale until grams changes again.
    final prevGrams = _prevGrams;
    if (prevGrams != null && prevGrams > 0 && prevGrams != grams) {
      final scale = grams / prevGrams;
      _caloriesCtrl.text = ((double.tryParse(_caloriesCtrl.text) ?? 0) * scale)
          .toStringAsFixed(0);
      _proteinCtrl.text = ((double.tryParse(_proteinCtrl.text) ?? 0) * scale)
          .toStringAsFixed(0);
      _carbsCtrl.text =
          ((double.tryParse(_carbsCtrl.text) ?? 0) * scale).toStringAsFixed(0);
      _fatCtrl.text =
          ((double.tryParse(_fatCtrl.text) ?? 0) * scale).toStringAsFixed(0);
    }
    _prevGrams = grams;
  }

  double? _prevGrams;

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final name = _nameCtrl.text.trim();
      final serving = _servingCtrl.text.trim().isEmpty
          ? '${_gramsCtrl.text}g'
          : _servingCtrl.text.trim();
      final grams = double.parse(_gramsCtrl.text);
      final calories = double.parse(_caloriesCtrl.text);
      final protein = double.parse(_proteinCtrl.text);
      final carbs = double.parse(_carbsCtrl.text);
      final fat = double.parse(_fatCtrl.text);
      final notes =
          _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim();

      // Capture the router state BEFORE awaiting so we don't use BuildContext
      // across an async gap below.
      final state = GoRouterState.of(context);
      final returnDateIso = widget.returnDateIso ??
          (state.uri.queryParameters['dateIso']?.isNotEmpty == true
              ? state.uri.queryParameters['dateIso']
              : null);
      final returnMealTypeKey = widget.returnMealTypeKey ??
          (state.uri.queryParameters['mealType']?.isNotEmpty == true
              ? state.uri.queryParameters['mealType']
              : null);

      if (_editingMealItem != null) {
        // Editing a meal item — update it in place via the meal repo.
        final input = MealItemInput(
          foodId: _editingMealItem!.foodId,
          name: name,
          serving: serving,
          grams: grams,
          calories: calories,
          proteinG: protein,
          carbsG: carbs,
          fatG: fat,
          notes: notes,
        );
        await ref.read(editMealItemActionProvider)(
            _editingMealItem!.id!, input);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item updated')),
          );
          context.pop();
        }
        return;
      }

      // Otherwise create / update the FoodModel.
      FoodModel food = _editing ??
          FoodModel.create(
            name: name,
            serving: serving,
            servingGrams: grams,
            calories: calories,
            proteinG: protein,
            carbsG: carbs,
            fatG: fat,
            notes: notes,
          );
      if (_editing != null) {
        food.name = name;
        food.serving = serving;
        food.servingGrams = grams;
        food.calories = calories;
        food.proteinG = protein;
        food.carbsG = carbs;
        food.fatG = fat;
        food.notes = notes;
      }
      food = await ref.read(saveFoodActionProvider)(food);

      // If we were opened from a meal context, also add to that meal.
      // (returnDateIso / returnMealTypeKey were captured before the await above.)
      if (returnDateIso != null && returnMealTypeKey != null) {
        await ref.read(addMealItemActionProvider)(
          dateIso: returnDateIso,
          mealType: MealType.fromKey(returnMealTypeKey),
          input: MealItemInput.fromFood(food),
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Food saved')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _onDeleteFood() async {
    final id = _editing?.id;
    if (id == null) return;
    final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete food?'),
            content: Text(
                '${_editing!.name} will be removed from your food database. '
                'Past meal entries that reference it are not affected.'),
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
    await ref.read(deleteFoodActionProvider)(id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Food deleted')),
      );
      context.pop();
    }
  }
}

class _MacroField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String suffix;
  final Color color;
  final String? Function(String?)? validator;

  const _MacroField({
    required this.controller,
    required this.label,
    required this.suffix,
    required this.color,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        prefixIcon: Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(top: 14, bottom: 14, left: 8, right: 8),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 16, minHeight: 16),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: validator,
    );
  }
}
