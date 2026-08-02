import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/providers/providers.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/layout/app_shell.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key});

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  final _draftSets = <DraftSet>[];
  String _workoutName = '';
  String _split = 'custom';
  DateTime? _startedAt;
  String _tab = 'active';

  static const _splits = [
    ('push', 'Push Day'),
    ('pull', 'Pull Day'),
    ('legs', 'Leg Day'),
    ('upper', 'Upper Body'),
    ('full_body', 'Full Body'),
    ('custom', 'Custom'),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          // Header + tabs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Workout', style: Theme.of(context).textTheme.displayMedium),
                    Text('Track sets, detect PRs, build strength',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                Row(
                  children: [
                    for (final t in ['active', 'history', 'library'])
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: _TabChip(t, _tab == t, () => setState(() => _tab = t)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _tab == 'active'
                ? _ActiveTab(
                    draftSets: _draftSets,
                    workoutName: _workoutName,
                    split: _split,
                    startedAt: _startedAt,
                    onNameChanged: (v) => setState(() => _workoutName = v),
                    onSplitChanged: (v) => setState(() {
                      _split = v;
                      if (_workoutName.isEmpty) {
                        _workoutName = _splits.firstWhere((s) => s.$1 == v).$2;
                      }
                    }),
                    onAddExercise: _showLibrary,
                    onUpdateSet: (idx, patch) => setState(() {
                      _draftSets[idx] = _draftSets[idx].copyWith(patch);
                    }),
                    onRemoveSet: (idx) => setState(() => _draftSets.removeAt(idx)),
                    onAddSet: (exerciseId) => _addSetForExercise(exerciseId),
                    onSave: _saveWorkout,
                  )
                : _tab == 'history'
                    ? const _HistoryTab()
                    : _LibraryTab(onPick: _addExercise),
          ),
        ],
      ),
    );
  }

  void _addExercise(Exercise ex) {
    setState(() {
      _startedAt ??= DateTime.now();
      if (_workoutName.isEmpty) {
        _workoutName = _splits.firstWhere((s) => s.$1 == _split).$2;
      }
      _draftSets.add(DraftSet(
        exerciseId: ex.id,
        exerciseName: ex.name,
        setNumber: _draftSets.where((s) => s.exerciseId == ex.id).length + 1,
        setType: 'working',
        weightKg: ex.stats.lastSets.isNotEmpty ? ex.stats.lastSets.first.weight : 20,
        reps: ex.stats.lastSets.isNotEmpty ? ex.stats.lastSets.first.reps : 8,
        restSec: 120,
        completed: false,
      ));
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${ex.name}'), duration: const Duration(seconds: 1)),
    );
  }

  void _addSetForExercise(String exerciseId) {
    final ex = ref.read(exercisesProvider).maybeWhen(
      data: (list) => list.firstWhere((e) => e.id == exerciseId),
      orElse: () => null,
    );
    if (ex == null) return;
    setState(() {
      final sets = _draftSets.where((s) => s.exerciseId == exerciseId).toList();
      final last = sets.isNotEmpty ? sets.last : null;
      _draftSets.add(DraftSet(
        exerciseId: ex.id,
        exerciseName: ex.name,
        setNumber: sets.length + 1,
        setType: 'working',
        weightKg: last?.weightKg ?? 20,
        reps: last?.reps ?? 8,
        restSec: 120,
        completed: false,
      ));
    });
  }

  void _showLibrary() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _LibrarySheet(),
    );
  }

  Future<void> _saveWorkout() async {
    if (_draftSets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one set first')),
      );
      return;
    }
    final payload = buildSavePayload(_workoutName, _split, _draftSets);
    try {
      final result = await ref.read(saveWorkoutProvider(payload).future);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Workout saved! +${result.xpGain} XP · ${result.newStreak} day streak')),
      );
      setState(() {
        _draftSets.clear();
        _workoutName = '';
        _startedAt = null;
        _tab = 'history';
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    }
  }
}

class _TabChip extends StatelessWidget {
  final String id;
  final bool active;
  final VoidCallback onTap;
  const _TabChip(this.id, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? fc.primary : fc.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: fc.border),
        ),
        child: Text(
          id[0].toUpperCase() + id.substring(1),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: active ? Colors.black : fc.muted,
          ),
        ),
      ),
    );
  }
}

class _ActiveTab extends StatelessWidget {
  final List<DraftSet> draftSets;
  final String workoutName, split;
  final DateTime? startedAt;
  final ValueChanged<String> onNameChanged, onSplitChanged;
  final VoidCallback onAddExercise, onSave;
  final void Function(int idx, Map<String, dynamic> patch) onUpdateSet;
  final void Function(int idx) onRemoveSet;
  final void Function(String exerciseId) onAddSet;

  const _ActiveTab({
    required this.draftSets, required this.workoutName, required this.split,
    required this.startedAt,
    required this.onNameChanged, required this.onSplitChanged,
    required this.onAddExercise, required this.onUpdateSet, required this.onRemoveSet,
    required this.onAddSet, required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final totalVolume = draftSets.fold<double>(0, (s, x) => s + x.weightKg * x.reps);
    // Group by exercise
    final grouped = <String, List<int>>{};
    for (var i = 0; i < draftSets.length; i++) {
      grouped.putIfAbsent(draftSets[i].exerciseId, () => []).add(i);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Workout meta
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('WORKOUT NAME', style: Theme.of(context).textTheme.labelSmall),
                        TextField(
                          controller: TextEditingController(text: workoutName),
                          onChanged: onNameChanged,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (startedAt != null) _DurationClock(startedAt: startedAt!),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('VOLUME', style: Theme.of(context).textTheme.labelSmall),
                      AnimatedCounter(
                        value: totalVolume.round(),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        suffix: ' kg',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _WorkoutScreenState._splits.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final s = _WorkoutScreenState._splits[i];
                    final active = split == s.$1;
                    return GestureDetector(
                      onTap: () => onSplitChanged(s.$1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? ForgeColors.of(context).primary : Theme.of(context).colorScheme.secondary,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          s.$2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.black : ForgeColors.of(context).muted,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (draftSets.isEmpty)
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.fitness_center, size: 48, color: ForgeColors.of(context).muted.withOpacity(0.5)),
                  const SizedBox(height: 12),
                  Text('No exercises added yet', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Pick from the exercise library to start logging sets',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onAddExercise,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Exercise'),
                  ),
                ],
              ),
            ),
          )
        else
          ...grouped.entries.map((entry) {
            final exerciseId = entry.key;
            final indices = entry.value;
            return Consumer(builder: (context, ref, _) {
              final exercises = ref.watch(exercisesProvider);
              return exercises.maybeWhen(
                data: (list) {
                  final ex = list.firstWhere((e) => e.id == exerciseId);
                  return _ExerciseSetCard(
                    exercise: ex,
                    indices: indices,
                    draftSets: draftSets,
                    onUpdate: onUpdateSet,
                    onRemove: onRemoveSet,
                    onAddSet: () => onAddSet(exerciseId),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              );
            });
          }),

        if (draftSets.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onAddExercise,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Exercise'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.check),
                  label: const Text('Finish'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DurationClock extends StatefulWidget {
  final DateTime startedAt;
  const _DurationClock({required this.startedAt});

  @override
  State<_DurationClock> createState() => _DurationClockState();
}

class _DurationClockState extends State<_DurationClock> {
  late int _seconds;
  @override
  void initState() {
    super.initState();
    _seconds = DateTime.now().difference(widget.startedAt).inSeconds;
    Stream.periodic(const Duration(seconds: 1)).listen((_) {
      if (mounted) {
        setState(() {
          _seconds = DateTime.now().difference(widget.startedAt).inSeconds;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mm = _seconds ~/ 60;
    final ss = _seconds % 60;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('DURATION', style: Theme.of(context).textTheme.labelSmall),
        Text(
          '$mm:${ss.toString().padLeft(2, '0')}',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ExerciseSetCard extends StatelessWidget {
  final Exercise exercise;
  final List<int> indices;
  final List<DraftSet> draftSets;
  final void Function(int idx, Map<String, dynamic> patch) onUpdate;
  final void Function(int idx) onRemove;
  final VoidCallback onAddSet;

  const _ExerciseSetCard({
    required this.exercise, required this.indices, required this.draftSets,
    required this.onUpdate, required this.onRemove, required this.onAddSet,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(exercise.name, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 8,
                        children: [
                          Text(exercise.primaryMuscles.join(', '),
                              style: Theme.of(context).textTheme.bodySmall),
                          Text('·', style: Theme.of(context).textTheme.bodySmall),
                          Text(exercise.equipment,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                textBaseline: TextBaseline.alphabetic,
                              )),
                        ],
                      ),
                    ],
                  ),
                ),
                if (exercise.stats.best1RM > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: fc.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: fc.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.emoji_events, size: 12, color: fc.primary),
                        const SizedBox(width: 4),
                        Text('PR: ${exercise.stats.best1RM.toStringAsFixed(1)}kg',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fc.primary)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Header row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(flex: 1, child: Text('#', style: Theme.of(context).textTheme.labelSmall)),
                  Expanded(flex: 3, child: Text('WEIGHT (KG)', style: Theme.of(context).textTheme.labelSmall)),
                  Expanded(flex: 2, child: Text('REPS', style: Theme.of(context).textTheme.labelSmall)),
                  Expanded(flex: 2, child: Text('RPE', style: Theme.of(context).textTheme.labelSmall)),
                  Expanded(flex: 3, child: Text('VOLUME', style: Theme.of(context).textTheme.labelSmall)),
                  const SizedBox(width: 28),
                ],
              ),
            ),
            const SizedBox(height: 6),

            // Set rows
            ...List.generate(indices.length, (i) {
              final idx = indices[i];
              final s = draftSets[idx];
              final vol = s.weightKg * s.reps;
              final e1rm = estimate1RM(s.weightKg, s.reps);
              final isPR = exercise.stats.best1RM > 0 && e1rm > exercise.stats.best1RM;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _SetRow(
                  setNumber: i + 1,
                  weight: s.weightKg,
                  reps: s.reps,
                  rpe: s.rpe,
                  volume: vol,
                  isPR: isPR && s.completed,
                  completed: s.completed,
                  onWeightChanged: (v) => onUpdate(idx, {'weightKg': v}),
                  onRepsChanged: (v) => onUpdate(idx, {'reps': v}),
                  onRpeChanged: (v) => onUpdate(idx, {'rpe': v}),
                  onCheck: () {
                    onUpdate(idx, {'completed': !s.completed});
                    if (!s.completed) {
                      restTimerController.start(s.restSec ?? 120);
                    }
                  },
                  onRemove: () => onRemove(idx),
                ),
              );
            }),

            // Add set button
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: onAddSet,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Set'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
                side: BorderSide(color: fc.border, style: BorderStyle.solid),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  final int setNumber;
  final double weight;
  final int reps;
  final double? rpe;
  final double volume;
  final bool isPR, completed;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<int> onRepsChanged;
  final ValueChanged<double?> onRpeChanged;
  final VoidCallback onCheck, onRemove;

  const _SetRow({
    required this.setNumber, required this.weight, required this.reps,
    required this.rpe, required this.volume, required this.isPR, required this.completed,
    required this.onWeightChanged, required this.onRepsChanged, required this.onRpeChanged,
    required this.onCheck, required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: completed ? fc.primary.withOpacity(0.05) : fc.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text('$setNumber', style: const TextStyle(fontWeight: FontWeight.w700))),
          Expanded(
            flex: 3,
            child: _NumField(
              value: weight, decimals: 1, step: 2.5, onChanged: onWeightChanged,
            ),
          ),
          Expanded(flex: 2, child: _NumField(value: reps.toDouble(), onChanged: (v) => onRepsChanged(v.toInt()))),
          Expanded(
            flex: 2,
            child: _NumField(
              value: rpe, decimals: 1, step: 0.5, max: 10, allowEmpty: true,
              onChanged: (v) => onRpeChanged(v),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Text('${volume.round()}kg',
                    style: const TextStyle(fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()])),
                if (isPR) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: fc.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.emoji_events, size: 8, color: Colors.black),
                        const SizedBox(width: 2),
                        Text('PR', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onCheck,
            icon: Icon(completed ? Icons.check_circle : Icons.circle_outlined),
            color: completed ? fc.primary : fc.muted,
            iconSize: 20,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close),
            iconSize: 16,
            color: fc.muted,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 24, minHeight: 28),
          ),
        ],
      ),
    );
  }
}

class _NumField extends StatelessWidget {
  final double? value;
  final double step;
  final int decimals;
  final double? max;
  final bool allowEmpty;
  final ValueChanged<double> onChanged;

  const _NumField({
    required this.value, this.step = 1, this.decimals = 0, this.max,
    this.allowEmpty = false, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: TextFormField(
        initialValue: value?.toStringAsFixed(decimals) ?? '',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).scaffoldBackgroundColor,
          isDense: true,
        ),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        onChanged: (s) {
          final v = double.tryParse(s);
          if (v == null) {
            if (allowEmpty) onChanged(0);
            return;
          }
          if (max != null && v > max!) return;
          onChanged(v);
        },
      ),
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutsAsync = ref.watch(workoutsProvider(30));
    return workoutsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (sessions) {
        if (sessions.isEmpty) {
          return Center(child: Text('No workouts yet', style: Theme.of(context).textTheme.bodyMedium));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sessions.length,
          itemBuilder: (context, i) => _WorkoutHistoryCard(workout: sessions[i]),
        );
      },
    );
  }
}

class _WorkoutHistoryCard extends StatefulWidget {
  final WorkoutSession workout;
  const _WorkoutHistoryCard({required this.workout});

  @override
  State<_WorkoutHistoryCard> createState() => _WorkoutHistoryCardState();
}

class _WorkoutHistoryCardState extends State<_WorkoutHistoryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final w = widget.workout;
    final hasPR = w.sets.any((s) => s.isPR);
    final durationMin = w.durationSec != null ? (w.durationSec! ~/ 60) : 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.name, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(formatShortDate(w.startedAt), style: Theme.of(context).textTheme.bodySmall),
                          Text('·', style: Theme.of(context).textTheme.bodySmall),
                          Text(formatTime(w.startedAt), style: Theme.of(context).textTheme.bodySmall),
                          if (durationMin > 0) ...[
                            Text('·', style: Theme.of(context).textTheme.bodySmall),
                            Text('${durationMin}m', style: Theme.of(context).textTheme.bodySmall),
                          ],
                          if (hasPR) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: ForgeColors.of(context).primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.emoji_events, size: 10, color: Colors.black),
                                  const SizedBox(width: 2),
                                  Text('PR', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black)),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AnimatedCounter(
                      value: w.totalVolumeKg.round(),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text('kg vol', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(width: 4),
                Icon(_expanded ? Icons.expand_less : Icons.chevron_right, color: ForgeColors.of(context).muted),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              // Group by exercise
              ..._groupByExercise(w.sets).entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ForgeColors.of(context).border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(entry.key, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text('${entry.value.length} sets', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: entry.value.map((s) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: ForgeColors.of(context).border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${s.weightKg}×${s.reps}',
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                                        fontFeatures: [FontFeature.tabularFigures()])),
                                if (s.isPR) ...[
                                  const SizedBox(width: 4),
                                  Icon(Icons.emoji_events, size: 10, color: ForgeColors.of(context).primary),
                                ],
                                if (s.rpe != null) ...[
                                  const SizedBox(width: 4),
                                  Text('@${s.rpe}', style: TextStyle(fontSize: 9, color: ForgeColors.of(context).muted)),
                                ],
                              ],
                            ),
                          )).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Map<String, List<WorkoutSet>> _groupByExercise(List<WorkoutSet> sets) {
    final m = <String, List<WorkoutSet>>{};
    for (final s in sets) {
      m.putIfAbsent(s.exerciseName, () => []).add(s);
    }
    return m;
  }
}

class _LibraryTab extends ConsumerWidget {
  final ValueChanged<Exercise> onPick;
  const _LibraryTab({required this.onPick});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ExerciseLibrary(onPick: onPick);
  }
}

class _LibrarySheet extends ConsumerWidget {
  const _LibrarySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => _ExerciseLibrary(
        scrollController: scrollController,
        onPick: (ex) {
          Navigator.pop(context, ex);
        },
      ),
    );
  }
}

class _ExerciseLibrary extends ConsumerStatefulWidget {
  final ValueChanged<Exercise> onPick;
  final ScrollController? scrollController;
  const _ExerciseLibrary({required this.onPick, this.scrollController});

  @override
  ConsumerState<_ExerciseLibrary> createState() => _ExerciseLibraryState();
}

class _ExerciseLibraryState extends ConsumerState<_ExerciseLibrary> {
  String _query = '';
  String _muscleFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(exercisesProvider);
    return exercisesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (exercises) {
        final muscles = ['all', ...{for (final e in exercises) ...e.primaryMuscles}].toList()..sort();
        final filtered = exercises.where((e) {
          if (_muscleFilter != 'all' && !e.primaryMuscles.contains(_muscleFilter)) return false;
          if (_query.isNotEmpty && !e.name.toLowerCase().contains(_query.toLowerCase())) return false;
          return true;
        }).toList();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, size: 18),
                  hintText: 'Search exercises…',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: muscles.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final m = muscles[i];
                    final active = _muscleFilter == m;
                    return GestureDetector(
                      onTap: () => setState(() => _muscleFilter = m),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? ForgeColors.of(context).primary : Theme.of(context).colorScheme.secondary,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            m[0].toUpperCase() + m.substring(1),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: active ? Colors.black : ForgeColors.of(context).muted,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  controller: widget.scrollController,
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final ex = filtered[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => widget.onPick(ex),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: ForgeColors.of(context).border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(ex.name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${ex.primaryMuscles.join(', ')} · ${ex.equipment} · ${ex.difficulty}',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                if (ex.stats.best1RM > 0)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text('${ex.stats.best1RM.toStringAsFixed(1)}kg',
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700,
                                              fontFeatures: const [FontFeature.tabularFigures()])),
                                      Text('best e1RM', style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                const SizedBox(width: 8),
                                Icon(Icons.add, color: ForgeColors.of(context).primary, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
