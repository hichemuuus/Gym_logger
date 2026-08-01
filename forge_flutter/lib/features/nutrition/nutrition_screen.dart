import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/providers/providers.dart';
import '../../services/ai_service.dart';
import '../../services/storage_service.dart';
import '../../shared/widgets/widgets.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final mealsAsync = ref.watch(mealsProvider(14));
    final storageAsync = ref.watch(storageProvider);

    return userAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (user) => mealsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (meals) {
          final waterMl = storageAsync.maybeWhen(data: (s) => s.todaysWaterMl, orElse: () => 0);
          final waterTarget = user.dailyWaterTargetMl;
          final today = DateTime.now().toIso8601String().substring(0, 10);
          final todayMeals = meals.where((m) => m.consumedAt.toIso8601String().startsWith(today)).toList();
          final totals = todayMeals.fold(
            (calories: 0, protein: 0.0, carbs: 0.0, fat: 0.0, fiber: 0.0),
            (acc, m) => (
              calories: acc.calories + m.totalCalories,
              protein: acc.protein + m.totalProteinG,
              carbs: acc.carbs + m.totalCarbsG,
              fat: acc.fat + m.totalFatG,
              fiber: acc.fiber + m.totalFiberG,
            ),
          );
          return _Nutrition(
            user: user,
            todayMeals: todayMeals,
            recentMeals: meals.where((m) => !m.consumedAt.toIso8601String().startsWith(today)).toList(),
            waterMl: waterMl,
            waterTargetMl: waterTarget,
            totals: totals,
          );
        },
      ),
    );
  }
}

class _Nutrition extends ConsumerWidget {
  final User user;
  final List<Meal> todayMeals, recentMeals;
  final int waterMl, waterTargetMl;
  final ({int calories, double protein, double carbs, double fat, double fiber}) totals;

  const _Nutrition({
    required this.user, required this.todayMeals, required this.recentMeals,
    required this.waterMl, required this.waterTargetMl, required this.totals,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calPct = totals.calories / (user.dailyCalorieTarget ?? 1);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nutrition', style: Theme.of(context).textTheme.displayMedium),
                Text('AI food recognition · macros · hydration',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            FilledButton.icon(
              onPressed: () => _showAddMealSheet(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Log Meal'),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Today's rings
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: [
            _RingTile(
              value: calPct, label: 'Calories', icon: Icons.restaurant,
              center: _RingCenter(totals.calories.toString(), '/ ${user.dailyCalorieTarget}'),
            ),
            _RingTile(
              value: totals.protein / (user.dailyProteinTarget ?? 1),
              color: ForgeColors.of(context).orange, label: 'Protein', icon: Icons.bolt,
              center: _RingCenter(totals.protein.round().toString(), '/ ${user.dailyProteinTarget}g'),
            ),
            _RingTile(
              value: totals.carbs / (user.dailyCarbTarget ?? 1),
              color: ForgeColors.of(context).cyan, label: 'Carbs', icon: Icons.grain,
              center: _RingCenter(totals.carbs.round().toString(), '/ ${user.dailyCarbTarget}g'),
            ),
            _RingTile(
              value: totals.fat / (user.dailyFatTarget ?? 1),
              color: ForgeColors.of(context).magenta, label: 'Fat', icon: Icons.water_drop,
              center: _RingCenter(totals.fat.round().toString(), '/ ${user.dailyFatTarget}g'),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Water tracker
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: 'Hydration', subtitle: 'Tap to log water throughout the day'),
              Row(
                children: [
                  RingProgress(
                    value: waterMl / waterTargetMl, size: 88, strokeWidth: 8,
                    color: ForgeColors.of(context).cyan,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedCounter(
                          value: waterMl / 1000,
                          decimals: 1,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text('/ ${(waterTargetMl / 1000).toStringAsFixed(1)}L',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Consumer(builder: (context, ref, _) {
                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.2,
                        children: [250, 500, 750, 1000].map((ml) {
                          return Consumer(builder: (context, ref, _) {
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  ref.read(storageProvider).maybeWhen(
                                    data: (s) {
                                      s.addWater(ml);
                                      ref.invalidate(storageProvider);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('+$ml ml'),
                                          duration: const Duration(milliseconds: 800),
                                        ),
                                      );
                                    },
                                    orElse: () {},
                                  );
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: ForgeColors.of(context).border),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.water_drop, size: 16, color: ForgeColors.of(context).cyan),
                                      const SizedBox(height: 4),
                                      Text(
                                        ml < 1000 ? '${ml}ml' : '${ml ~/ 1000}L',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          });
                        }).toList(),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Today's meals
        SectionHeader(title: "Today's Meals", subtitle: '${todayMeals.length} meals logged'),
        if (todayMeals.isEmpty)
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(Icons.restaurant, size: 40, color: ForgeColors.of(context).muted.withOpacity(0.5)),
                  const SizedBox(height: 12),
                  Text('No meals logged today', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Take a photo or add manually to track your nutrition',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _showAddMealSheet(context),
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text('Log First Meal'),
                  ),
                ],
              ),
            ),
          )
        else
          ...todayMeals.map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _MealCard(meal: m, onDelete: () async {
              await ref.read(deleteMealProvider(m.id).future);
            }),
          )),
        const SizedBox(height: 16),

        // Recent meals
        SectionHeader(title: 'Recent Meals', subtitle: 'Last 14 days'),
        ...recentMeals.take(15).map((m) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _RecentMealRow(meal: m),
        )),
      ],
    );
  }

  void _showAddMealSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddMealSheet(),
    );
  }
}

class _RingTile extends StatelessWidget {
  final double value;
  final Color? color;
  final Widget center;
  final String label;
  final IconData icon;
  const _RingTile({required this.value, this.color, required this.center, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return GlassCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RingProgress(value: value, size: 120, strokeWidth: 10, color: color, child: center),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color ?? fc.primary),
              const SizedBox(width: 4),
              Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingCenter extends StatelessWidget {
  final String value, subtitle;
  const _RingCenter(this.value, this.subtitle);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedCounter(
          value: double.tryParse(value.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onDelete;
  const _MealCard({required this.meal, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: fc.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.restaurant, size: 16, color: fc.primary),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(meal.mealType[0].toUpperCase() + meal.mealType.substring(1),
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(formatTime(meal.consumedAt), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 18),
                color: fc.muted,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(meal.name, style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Row(
            children: [
              AnimatedCounter(
                value: meal.totalCalories,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Text('kcal', style: Theme.of(context).textTheme.bodySmall),
              if (meal.source == 'ai') ...[
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: fc.card,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: fc.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 10, color: fc.primary),
                      const SizedBox(width: 2),
                      Text('AI · ${((meal.confidence ?? 0) * 100).round()}%',
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Macro('P', meal.totalProteinG, fc.primary),
              _Macro('C', meal.totalCarbsG, fc.orange),
              _Macro('F', meal.totalFatG, fc.magenta),
            ],
          ),
        ],
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _Macro(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: ForgeColors.of(context).border),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 9, color: ForgeColors.of(context).muted, fontWeight: FontWeight.w600)),
            Text('${value.round()}g',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color,
                    fontFeatures: const [FontFeature.tabularFigures()])),
          ],
        ),
      ),
    );
  }
}

class _RecentMealRow extends StatelessWidget {
  final Meal meal;
  const _RecentMealRow({required this.meal});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.restaurant, size: 16, color: ForgeColors.of(context).muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.name, style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${formatShortDate(meal.consumedAt)} · ${formatTime(meal.consumedAt)}',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(meal.totalCalories.toString(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
              Text('${meal.totalProteinG.round()}g P', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add meal sheet — AI camera or manual
// ─────────────────────────────────────────────────────────────────────────────

class _AddMealSheet extends ConsumerStatefulWidget {
  const _AddMealSheet();

  @override
  ConsumerState<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends ConsumerState<_AddMealSheet> {
  String _mode = 'camera';
  String _mealType = 'snack';
  String? _imageBase64;
  bool _analyzing = false;
  FoodRecognitionResult? _result;
  String _manualName = '';
  final _manualItems = <Map<String, TextEditingController>>[
    {'name': TextEditingController(), 'cal': TextEditingController(text: '0'),
     'p': TextEditingController(text: '0'), 'c': TextEditingController(text: '0'),
     'f': TextEditingController(text: '0')},
  ];

  static const _mealTypes = [
    ('breakfast', 'Breakfast'), ('lunch', 'Lunch'),
    ('dinner', 'Dinner'), ('snack', 'Snack'),
  ];

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (xfile == null) return;
    final bytes = await xfile.readAsBytes();
    final base64 = base64Encode(bytes);
    setState(() {
      _imageBase64 = 'data:image/jpeg;base64,$base64';
      _analyzing = true;
    });
    try {
      final ai = ref.read(aiServiceProvider);
      final result = await ai.recognizeFood(imageBase64: _imageBase64);
      setState(() {
        _result = result;
        _analyzing = false;
      });
    } catch (e) {
      setState(() => _analyzing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Recognition failed: $e')),
        );
      }
    }
  }

  Future<void> _saveAI() async {
    if (_result == null) return;
    try {
      await ref.read(saveMealProvider(SaveMealPayload(
        mealType: _mealType,
        name: _result!.summary.isNotEmpty
            ? _result!.summary
            : _result!.items.map((i) => i.name).join(', '),
        imageUrl: _imageBase64,
        source: 'ai',
        confidence: _result!.overallConfidence,
        items: _result!.items.map((i) => MealItemInput(
          name: i.name, quantityG: i.portionGrams,
          calories: i.calories, proteinG: i.proteinG, carbsG: i.carbsG, fatG: i.fatG,
          fiberG: i.fiberG, sodiumMg: i.sodiumMg,
        )).toList(),
      )).future);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meal logged!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    }
  }

  Future<void> _saveManual() async {
    final validItems = _manualItems.where((m) {
      final name = m['name']!.text.trim();
      final cal = int.tryParse(m['cal']!.text) ?? 0;
      return name.isNotEmpty && cal > 0;
    }).toList();
    if (validItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one food item')),
      );
      return;
    }
    try {
      await ref.read(saveMealProvider(SaveMealPayload(
        mealType: _mealType,
        name: _manualName.isNotEmpty
            ? _manualName
            : validItems.map((m) => m['name']!.text).join(', '),
        items: validItems.map((m) => MealItemInput(
          name: m['name']!.text,
          quantityG: 100,
          calories: int.parse(m['cal']!.text).toDouble(),
          proteinG: double.parse(m['p']!.text),
          carbsG: double.parse(m['c']!.text),
          fatG: double.parse(m['f']!.text),
        )).toList(),
      )).future);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meal logged!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.98,
      expand: false,
      builder: (context, _) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Log Meal', style: Theme.of(context).textTheme.titleLarge),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            // Mode toggle
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ModeBtn('AI Camera', Icons.camera_alt, _mode == 'camera',
                      () => setState(() => _mode = 'camera')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ModeBtn('Manual', Icons.edit, _mode == 'manual',
                      () => setState(() => _mode = 'manual')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Meal type
            Row(
              children: _mealTypes.map((m) {
                final active = _mealType == m.$1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => _mealType = m.$1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: active ? ForgeColors.of(context).primary.withOpacity(0.15) : Theme.of(context).colorScheme.secondary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(m.$2,
                              style: TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w600,
                                color: active ? ForgeColors.of(context).primary : ForgeColors.of(context).muted,
                              )),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _mode == 'camera'
                  ? _buildCameraFlow()
                  : _buildManualFlow(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraFlow() {
    if (_imageBase64 == null) {
      return Center(
        child: GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(48),
            decoration: BoxDecoration(
              border: Border.all(color: ForgeColors.of(context).border, style: BorderStyle.solid, width: 2),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: ForgeColors.of(context).primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.camera_alt, size: 28, color: ForgeColors.of(context).primary),
                ),
                const SizedBox(height: 16),
                Text('Take or upload a photo', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('AI will identify foods, portions & macros',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      );
    }
    return ListView(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.memory(base64Decode(_imageBase64!.split(',')[1]), height: 200, fit: BoxFit.cover),
        ),
        const SizedBox(height: 12),
        if (_analyzing)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_result != null) ...[
          if (_result!.needsClarification)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber, size: 16, color: Colors.amber[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Needs clarification',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.amber[700])),
                        ..._result!.clarificationQuestions.map((q) =>
                          Text('• $q', style: TextStyle(fontSize: 11, color: Colors.amber[700]))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 16, color: ForgeColors.of(context).primary),
              const SizedBox(width: 8),
              Expanded(child: Text(_result!.summary, style: Theme.of(context).textTheme.bodyMedium)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: ForgeColors.of(context).border),
                ),
                child: Text('${(_result!.overallConfidence * 100).round()}%',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._result!.items.map((item) => _FoodItemCard(item: item)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saveAI,
            child: const Text('Save Meal'),
          ),
        ],
      ],
    );
  }

  Widget _buildManualFlow() {
    return ListView(
      children: [
        TextField(
          decoration: const InputDecoration(labelText: 'Meal Name'),
          onChanged: (v) => _manualName = v,
        ),
        const SizedBox(height: 12),
        ..._manualItems.asMap().entries.map((entry) {
          final i = entry.key;
          final m = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ForgeColors.of(context).border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: m['name'],
                        decoration: const InputDecoration(labelText: 'Food name', isDense: true),
                      ),
                    ),
                    if (_manualItems.length > 1)
                      IconButton(
                        onPressed: () => setState(() => _manualItems.removeAt(i)),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _NumField('kcal', m['cal']!)),
                    const SizedBox(width: 6),
                    Expanded(child: _NumField('P (g)', m['p']!)),
                    const SizedBox(width: 6),
                    Expanded(child: _NumField('C (g)', m['c']!)),
                    const SizedBox(width: 6),
                    Expanded(child: _NumField('F (g)', m['f']!)),
                  ],
                ),
              ],
            ),
          );
        }),
        OutlinedButton.icon(
          onPressed: () => setState(() {
            _manualItems.add({
              'name': TextEditingController(), 'cal': TextEditingController(text: '0'),
              'p': TextEditingController(text: '0'), 'c': TextEditingController(text: '0'),
              'f': TextEditingController(text: '0'),
            });
          }),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Add Item'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _saveManual,
          child: const Text('Save Meal'),
        ),
      ],
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _ModeBtn(this.label, this.icon, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? fc.primary : fc.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fc.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: active ? Colors.black : fc.muted),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: active ? Colors.black : fc.muted,
                )),
          ],
        ),
      ),
    );
  }
}

class _FoodItemCard extends StatelessWidget {
  final FoodItem item;
  const _FoodItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(item.portion, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              Text(item.calories.toStringAsFixed(0),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Macro('P', item.proteinG, fc.primary),
              _Macro('C', item.carbsG, fc.orange),
              _Macro('F', item.fatG, fc.magenta),
              _Macro('Fib', item.fiberG, fc.cyan),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  const _NumField(this.label, this.controller);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label, isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        style: const TextStyle(fontSize: 12, fontFeatures: [FontFeature.tabularFigures()]),
      ),
    );
  }
}
