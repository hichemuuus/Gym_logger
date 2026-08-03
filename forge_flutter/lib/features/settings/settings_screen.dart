import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models/isar/models.dart';
import '../../features/nutrition/providers/nutrition_providers.dart';
import '../../services/storage_service.dart';
import '../../shared/widgets/widgets.dart';

/// Settings page — profile, macro targets, notifications, theme, data export.
///
/// All edits go through the [patchUserActionProvider] which writes to Isar
/// and bumps the generation counter so every screen that depends on
/// [userProvider] refreshes automatically.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  UserModel? _form;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          // Initialise local form on first load OR when the user row changes
          // from underneath us (e.g. after a save).
          _form ??= user;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text('Profile · preferences · data',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 16),

                // Profile
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Profile'),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: _form!.name,
                              decoration: const InputDecoration(
                                  labelText: 'Display name'),
                              onChanged: (v) =>
                                  _form = _form!.copyWith(name: v),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              initialValue: _form!.email,
                              decoration:
                                  const InputDecoration(labelText: 'Email'),
                              enabled: false,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration:
                                  const InputDecoration(labelText: 'Sex'),
                              initialValue: _form!.sex,
                              items: const [
                                DropdownMenuItem(
                                    value: 'male', child: Text('Male')),
                                DropdownMenuItem(
                                    value: 'female', child: Text('Female')),
                                DropdownMenuItem(
                                    value: 'other', child: Text('Other')),
                              ],
                              onChanged: (v) => setState(() =>
                                  _form = _form!.copyWith(sex: v ?? 'male')),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              initialValue: _form!.heightCm?.toString() ?? '',
                              decoration: const InputDecoration(
                                  labelText: 'Height (cm)'),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              onChanged: (v) => _form =
                                  _form!.copyWith(heightCm: double.tryParse(v)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Goals & targets
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Goals & Targets'),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration:
                                  const InputDecoration(labelText: 'Goal'),
                              initialValue: _form!.goal,
                              items: const [
                                DropdownMenuItem(
                                    value: 'lose', child: Text('Lose fat')),
                                DropdownMenuItem(
                                    value: 'gain', child: Text('Build muscle')),
                                DropdownMenuItem(
                                    value: 'maintain', child: Text('Maintain')),
                                DropdownMenuItem(
                                    value: 'recomp', child: Text('Recomp')),
                              ],
                              onChanged: (v) => setState(() =>
                                  _form = _form!.copyWith(goal: v ?? 'recomp')),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              decoration: const InputDecoration(
                                  labelText: 'Activity level'),
                              initialValue: _form!.activityLevel,
                              items: const [
                                DropdownMenuItem(
                                    value: 'sedentary',
                                    child: Text('Sedentary')),
                                DropdownMenuItem(
                                    value: 'light', child: Text('Light')),
                                DropdownMenuItem(
                                    value: 'moderate', child: Text('Moderate')),
                                DropdownMenuItem(
                                    value: 'active', child: Text('Active')),
                                DropdownMenuItem(
                                    value: 'very_active',
                                    child: Text('Very active')),
                              ],
                              onChanged: (v) => setState(() => _form = _form!
                                  .copyWith(activityLevel: v ?? 'moderate')),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 3.5,
                        children: [
                          _TargetField(
                            label: 'Calories',
                            value: _form!.dailyCalorieTarget,
                            unit: 'kcal',
                            icon: Icons.local_fire_department,
                            onChanged: (v) =>
                                _form = _form!.copyWith(dailyCalorieTarget: v),
                          ),
                          _TargetField(
                            label: 'Protein',
                            value: _form!.dailyProteinTarget,
                            unit: 'g',
                            icon: Icons.bolt,
                            onChanged: (v) =>
                                _form = _form!.copyWith(dailyProteinTarget: v),
                          ),
                          _TargetField(
                            label: 'Carbs',
                            value: _form!.dailyCarbTarget,
                            unit: 'g',
                            icon: Icons.grain,
                            onChanged: (v) =>
                                _form = _form!.copyWith(dailyCarbTarget: v),
                          ),
                          _TargetField(
                            label: 'Fat',
                            value: _form!.dailyFatTarget,
                            unit: 'g',
                            icon: Icons.water_drop,
                            onChanged: (v) =>
                                _form = _form!.copyWith(dailyFatTarget: v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _TargetField(
                        label: 'Water',
                        value: _form!.dailyWaterTargetMl,
                        unit: 'ml',
                        icon: Icons.water_drop,
                        onChanged: (v) {
                          _form = _form!.copyWith(dailyWaterTargetMl: v);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Notifications
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Notifications'),
                      _NotifTile(
                        icon: Icons.fitness_center,
                        title: 'Workout reminders',
                        subtitle: 'Daily workout nudge',
                        value: _form!.notifyWorkout,
                        onChanged: (v) {
                          setState(
                              () => _form = _form!.copyWith(notifyWorkout: v));
                        },
                      ),
                      _NotifTile(
                        icon: Icons.restaurant,
                        title: 'Meal reminders',
                        subtitle: 'Log your meals',
                        value: _form!.notifyMeal,
                        onChanged: (v) {
                          setState(
                              () => _form = _form!.copyWith(notifyMeal: v));
                        },
                      ),
                      _NotifTile(
                        icon: Icons.water_drop,
                        title: 'Hydration reminders',
                        subtitle: 'Drink water',
                        value: _form!.notifyHydration,
                        onChanged: (v) {
                          setState(() =>
                              _form = _form!.copyWith(notifyHydration: v));
                        },
                      ),
                      _NotifTile(
                        icon: Icons.bedtime,
                        title: 'Sleep reminders',
                        subtitle: 'Wind down for bed',
                        value: _form!.notifySleep,
                        onChanged: (v) {
                          setState(
                              () => _form = _form!.copyWith(notifySleep: v));
                        },
                      ),
                      _NotifTile(
                        icon: Icons.healing,
                        title: 'Recovery reminders',
                        subtitle: 'Rest day suggestions',
                        value: _form!.notifyRecovery,
                        onChanged: (v) {
                          setState(
                              () => _form = _form!.copyWith(notifyRecovery: v));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Data
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'Data Management'),
                      Text(
                        'All your data is stored locally on this device using '
                        'Isar. There is no cloud sync and no account required.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(
                                      content: Text(
                                          'Export feature is on the roadmap.'))),
                              icon: const Icon(Icons.download, size: 18),
                              label: const Text('Export My Data'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _confirmWipe(context),
                              icon: Icon(Icons.delete_outline,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.error),
                              label: Text('Reset Profile',
                                  style: TextStyle(
                                      color:
                                          Theme.of(context).colorScheme.error)),
                            ),
                          ),
                        ],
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
                      : const Icon(Icons.save, size: 18),
                  label: const Text('Save Changes'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _onSave() async {
    if (_form == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(saveUserActionProvider)(_form!);
      // Also push water target to SharedPreferences so the water tracker uses it.
      final storage = await ref.read(storageProvider.future);
      await storage.setWaterTarget(_form!.dailyWaterTargetMl);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved')),
        );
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

  Future<void> _confirmWipe(BuildContext context) async {
    final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Reset profile?'),
            content: const Text(
              'This restores your profile to default values. '
              'Your meals and foods are NOT affected.',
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
                child: const Text('Reset'),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok) return;
    await ref.read(saveUserActionProvider)(UserModel.defaultProfile());
    setState(() => _form = null);
  }
}

class _TargetField extends StatelessWidget {
  final String label;
  final int? value;
  final String unit;
  final IconData icon;
  final ValueChanged<int> onChanged;

  const _TargetField({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value?.toString() ?? '',
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        prefixIcon: Icon(icon, size: 16),
      ),
      keyboardType: TextInputType.number,
      onChanged: (v) => onChanged(int.tryParse(v) ?? 0),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotifTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fc.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: fc.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 16, color: fc.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          )),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
