import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/providers/providers.dart';
import '../../services/auth_service.dart';
import '../../shared/widgets/widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  User? _form;

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);
    return userAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (user) {
        // Initialise local form on first load
        if (_form == null) _form = user;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Settings', style: Theme.of(context).textTheme.displayMedium),
            Text('Profile · preferences · data', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),

            // Profile
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: 'Profile'),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(labelText: 'Display name'),
                          onChanged: (v) => _form = _form!.copyWith(name: v),
                          controller: TextEditingController(text: _form!.name),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(labelText: 'Email'),
                          enabled: false,
                          controller: TextEditingController(text: _form!.email),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(labelText: 'Sex'),
                          value: _form!.sex,
                          items: const [
                            DropdownMenuItem(value: 'male', child: Text('Male')),
                            DropdownMenuItem(value: 'female', child: Text('Female')),
                            DropdownMenuItem(value: 'other', child: Text('Other')),
                          ],
                          onChanged: (v) => setState(() => _form = _form!.copyWith(sex: v ?? 'male')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(labelText: 'Height (cm)'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          controller: TextEditingController(text: _form!.heightCm?.toString() ?? ''),
                          onChanged: (v) => _form = _form!.copyWith(heightCm: double.tryParse(v)),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: 'Goals & Targets'),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(labelText: 'Goal'),
                          value: _form!.goal,
                          items: const [
                            DropdownMenuItem(value: 'lose', child: Text('Lose fat')),
                            DropdownMenuItem(value: 'gain', child: Text('Build muscle')),
                            DropdownMenuItem(value: 'maintain', child: Text('Maintain')),
                            DropdownMenuItem(value: 'recomp', child: Text('Recomp')),
                          ],
                          onChanged: (v) => setState(() => _form = _form!.copyWith(goal: v ?? 'recomp')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(labelText: 'Activity level'),
                          value: _form!.activityLevel,
                          items: const [
                            DropdownMenuItem(value: 'sedentary', child: Text('Sedentary')),
                            DropdownMenuItem(value: 'light', child: Text('Light')),
                            DropdownMenuItem(value: 'moderate', child: Text('Moderate')),
                            DropdownMenuItem(value: 'active', child: Text('Active')),
                            DropdownMenuItem(value: 'very_active', child: Text('Very active')),
                          ],
                          onChanged: (v) => setState(() => _form = _form!.copyWith(activityLevel: v ?? 'moderate')),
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
                      _TargetField('Calories', _form!.dailyCalorieTarget, 'kcal',
                          (v) => _form = _form!.copyWith(dailyCalorieTarget: v), Icons.local_fire_department),
                      _TargetField('Protein', _form!.dailyProteinTarget, 'g',
                          (v) => _form = _form!.copyWith(dailyProteinTarget: v), Icons.bolt),
                      _TargetField('Carbs', _form!.dailyCarbTarget, 'g',
                          (v) => _form = _form!.copyWith(dailyCarbTarget: v), Icons.grain),
                      _TargetField('Fat', _form!.dailyFatTarget, 'g',
                          (v) => _form = _form!.copyWith(dailyFatTarget: v), Icons.water_drop),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _TargetField('Water', _form!.dailyWaterTargetMl, 'ml',
                      (v) => _form = _form!.copyWith(dailyWaterTargetMl: v), Icons.water_drop),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Notifications
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: 'Notifications'),
                  _NotifTile(Icons.fitness_center, 'Workout reminders', 'Daily workout nudge',
                      _form!.notifyWorkout, (v) => setState(() => _form = _form!.copyWith(notifyWorkout: v))),
                  _NotifTile(Icons.auto_awesome, 'Meal reminders', 'Log your meals',
                      _form!.notifyMeal, (v) => setState(() => _form = _form!.copyWith(notifyMeal: v))),
                  _NotifTile(Icons.water_drop, 'Hydration reminders', 'Drink water',
                      _form!.notifyHydration, (v) => setState(() => _form = _form!.copyWith(notifyHydration: v))),
                  _NotifTile(Icons.bedtime, 'Sleep reminders', 'Wind down for bed',
                      _form!.notifySleep, (v) => setState(() => _form = _form!.copyWith(notifySleep: v))),
                  _NotifTile(Icons.healing, 'Recovery reminders', 'Rest day suggestions',
                      _form!.notifyRecovery, (v) => setState(() => _form = _form!.copyWith(notifyRecovery: v))),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Data
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: 'Data Management'),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Export queued'))),
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Export My Data'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Account deletion requires confirmation'))),
                          icon: Icon(Icons.delete_outline, size: 18, color: Theme.of(context).colorScheme.error),
                          label: Text('Delete Account', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Save
            FilledButton.icon(
              onPressed: () async {
                try {
                  await ref.read(updateUserProvider(_form!.toJson()).future);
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
                }
              },
              icon: const Icon(Icons.save, size: 18),
              label: const Text('Save Changes'),
            ),
            const SizedBox(height: 16),

            // Log out
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).logout();
                // The router guard redirects to /login automatically.
              },
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Log out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                side: BorderSide(color: Theme.of(context).colorScheme.error.withOpacity(0.4)),
              ),
            ),
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }
}

class _TargetField extends StatelessWidget {
  final String label;
  final int? value;
  final String unit;
  final ValueChanged<int> onChanged;
  final IconData icon;
  const _TargetField(this.label, this.value, this.unit, this.onChanged, this.icon);

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        prefixIcon: Icon(icon, size: 16),
      ),
      keyboardType: TextInputType.number,
      controller: TextEditingController(text: value?.toString() ?? ''),
      onChanged: (v) => onChanged(int.tryParse(v) ?? 0),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _NotifTile(this.icon, this.title, this.subtitle, this.value, this.onChanged);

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
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: fc.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 16, color: fc.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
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
