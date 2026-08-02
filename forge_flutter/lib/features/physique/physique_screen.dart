import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/providers/providers.dart';
import '../../services/ai_service.dart';
import '../../shared/widgets/widgets.dart';

class PhysiqueScreen extends ConsumerWidget {
  const PhysiqueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(physiqueProvider);
    return dataAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (data) {
        // Group photos by date
        final grouped = <String, List<PhysiquePhoto>>{};
        for (final p in data.photos) {
          final d = p.takenAt.toIso8601String().substring(0, 10);
          grouped.putIfAbsent(d, () => []).add(p);
        }
        final dates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
        final latest = data.measurements.isNotEmpty ? data.measurements.first : null;
        final first = data.measurements.isNotEmpty ? data.measurements.last : null;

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
                    Text('Physique', style: Theme.of(context).textTheme.displayMedium),
                    Text('Mirror photos · AI body analysis · measurements',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                FilledButton.icon(
                  onPressed: () => _showAddSheet(context),
                  icon: const Icon(Icons.camera_alt, size: 18),
                  label: const Text('New Photo'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (latest != null) ...[
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Latest Body Stats',
                      subtitle: formatShortDate(latest.measuredAt),
                    ),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.4,
                      children: [
                        _StatBox('Weight', latest.weightKg, first?.weightKg, 'kg'),
                        _StatBox('Body Fat', latest.bodyFatPct, first?.bodyFatPct, '%'),
                        _StatBox('Muscle', latest.muscleMassKg, first?.muscleMassKg, 'kg'),
                        _StatBox('Waist', latest.waistCm, first?.waistCm, 'cm'),
                        _StatBox('Chest', latest.chestCm, first?.chestCm, 'cm'),
                        _StatBox('Arm', latest.armCm, first?.armCm, 'cm'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            SectionHeader(
              title: 'Photo Timeline',
              subtitle: '${data.photos.length} photos across ${dates.length} sessions',
            ),
            if (data.photos.isEmpty)
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.camera_alt, size: 40, color: ForgeColors.of(context).muted.withOpacity(0.5)),
                      const SizedBox(height: 12),
                      Text('No physique photos yet', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('Take your first photo to start tracking visual progress',
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => _showAddSheet(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add First Photo'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...dates.map((date) {
                final photos = grouped[date]!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 6),
                      child: Text(
                        DateTime.parse(date).toIso8601String().substring(0, 10) == DateTime.now().toIso8601String().substring(0, 10)
                            ? 'Today'
                            : '${const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][DateTime.parse(date).weekday - 1]}, ${formatShortDate(DateTime.parse(date))}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    Row(
                      children: ['front', 'side', 'back'].map((pose) {
                        final photo = photos.firstWhere(
                          (p) => p.pose == pose,
                          orElse: () => photos.first,
                        );
                        final has = photos.any((p) => p.pose == pose);
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: _PhotoTile(photo: photo, hasPhoto: has, pose: pose),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              }),
          ],
        );
      },
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddPhysiqueSheet(),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final double? value;
  final double? prev;
  final String unit;
  const _StatBox(this.label, this.value, this.prev, this.unit);

  @override
  Widget build(BuildContext context) {
    final diff = (value != null && prev != null) ? value! - prev! : null;
    final positive = diff != null ? diff < 0 : false;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ForgeColors.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              children: [
                TextSpan(text: value?.toStringAsFixed(1) ?? '—'),
                if (value != null) TextSpan(text: unit, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (diff != null && diff.abs() > 0.01)
            Text(
              '${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)}$unit',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                  color: positive ? ForgeColors.of(context).primary : Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final PhysiquePhoto photo;
  final bool hasPhoto;
  final String pose;
  const _PhotoTile({required this.photo, required this.hasPhoto, required this.pose});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(8),
      onTap: hasPhoto ? () => _showDetail(context) : null,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ForgeColors.of(context).border),
              ),
              child: hasPhoto
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: photo.imageUrl.startsWith('data:')
                          ? Image.memory(base64Decode(photo.imageUrl.split(',')[1]), fit: BoxFit.cover)
                          : Image.network(photo.imageUrl, fit: BoxFit.cover),
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(pose.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
                          const Text('—', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(pose[0].toUpperCase() + pose.substring(1), style: Theme.of(context).textTheme.labelSmall),
              if (photo.aiConfidence != null)
                Text('${(photo.aiConfidence! * 100).round()}%', style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${photo.pose[0].toUpperCase()}${photo.pose.substring(1)} View',
                        style: Theme.of(context).textTheme.titleLarge),
                    Text(formatShortDate(photo.takenAt), style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: photo.imageUrl.startsWith('data:')
                    ? Image.memory(base64Decode(photo.imageUrl.split(',')[1]), fit: BoxFit.contain)
                    : Image.network(photo.imageUrl, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 12),
            if (photo.aiAnalysis != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: ForgeColors.of(context).primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ForgeColors.of(context).primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 14, color: ForgeColors.of(context).primary),
                        const SizedBox(width: 6),
                        Text('AI Analysis', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        if (photo.aiConfidence != null)
                          Text('${(photo.aiConfidence! * 100).round()}%',
                              style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(photo.aiAnalysis!, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (photo.estimatedBodyFatPct != null || photo.estimatedWaistCm != null || photo.symmetryScore != null)
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 2.2,
                children: [
                  if (photo.estimatedBodyFatPct != null)
                    _StatBox('Body Fat', photo.estimatedBodyFatPct, null, '%'),
                  if (photo.estimatedWaistCm != null)
                    _StatBox('Waist', photo.estimatedWaistCm, null, 'cm'),
                  if (photo.shoulderToWaistRatio != null)
                    _StatBox('S:W', photo.shoulderToWaistRatio, null, ''),
                  if (photo.symmetryScore != null)
                    _StatBox('Symmetry', photo.symmetryScore, null, '/100'),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _AddPhysiqueSheet extends ConsumerStatefulWidget {
  const _AddPhysiqueSheet();

  @override
  ConsumerState<_AddPhysiqueSheet> createState() => _AddPhysiqueSheetState();
}

class _AddPhysiqueSheetState extends ConsumerState<_AddPhysiqueSheet> {
  String _pose = 'front';
  String? _imageBase64;
  bool _analyzing = false;
  PhysiqueAnalysis? _result;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (xfile == null) return;
    final bytes = await xfile.readAsBytes();
    final base64Str = base64Encode(bytes);
    setState(() {
      _imageBase64 = 'data:image/jpeg;base64,$base64Str';
      _analyzing = true;
    });
    try {
      final ai = ref.read(aiServiceProvider);
      final result = await ai.analyzePhysique(imageBase64: _imageBase64, pose: _pose);
      setState(() {
        _result = result;
        _analyzing = false;
      });
    } catch (e) {
      setState(() => _analyzing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: $e')),
        );
      }
    }
  }

  Future<void> _save() async {
    if (_result == null) return;
    try {
      await ref.read(savePhysiqueProvider(SavePhysiquePayload(
        pose: _pose,
        imageUrl: _imageBase64!,
        estimatedBodyFatPct: _result!.estimatedBodyFatPct,
        estimatedWaistCm: _result!.estimatedWaistCm,
        shoulderToWaistRatio: _result!.shoulderToWaistRatio,
        muscleFullnessScore: _result!.muscleFullnessScore,
        fatDistributionScore: _result!.fatDistributionScore,
        symmetryScore: _result!.symmetryScore,
        aiConfidence: _result!.aiConfidence,
        aiAnalysis: _result!.analysis,
      )).future);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Physique photo saved! +50 XP')),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('New Physique Photo', style: Theme.of(context).textTheme.titleLarge),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: ['front', 'side', 'back'].map((p) {
                final active = _pose == p;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => _pose = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? ForgeColors.of(context).primary : Theme.of(context).colorScheme.secondary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(p[0].toUpperCase() + p.substring(1),
                              style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600,
                                color: active ? Colors.black : ForgeColors.of(context).muted,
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
              child: _imageBase64 == null
                  ? Center(
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(48),
                          decoration: BoxDecoration(
                            border: Border.all(color: ForgeColors.of(context).border, width: 2),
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
                              Text('Take or upload photo', style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text('AI will estimate body fat, waist, symmetry',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                    )
                  : ListView(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(base64Decode(_imageBase64!.split(',')[1]),
                              height: 280, fit: BoxFit.contain),
                        ),
                        const SizedBox(height: 12),
                        if (_analyzing)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (_result != null) ...[
                          Row(
                            children: [
                              Icon(Icons.auto_awesome, size: 16, color: ForgeColors.of(context).primary),
                              const SizedBox(width: 8),
                              const Text('AI Analysis'),
                              const Spacer(),
                              Text('${(_result!.aiConfidence * 100).round()}% confidence',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: ForgeColors.of(context).border),
                            ),
                            child: Text(_result!.analysis, style: Theme.of(context).textTheme.bodyMedium),
                          ),
                          const SizedBox(height: 8),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                            childAspectRatio: 2.2,
                            children: [
                              _ScoreBox('Body Fat', _result!.estimatedBodyFatPct, '%'),
                              _ScoreBox('Waist', _result!.estimatedWaistCm, 'cm'),
                              _ScoreBox('S:W Ratio', _result!.shoulderToWaistRatio, ''),
                              _ScoreBox('Symmetry', _result!.symmetryScore, '/100'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _ScoreBar('Muscle Fullness', _result!.muscleFullnessScore, ForgeColors.of(context).primary),
                          _ScoreBar('Fat Distribution', _result!.fatDistributionScore, ForgeColors.of(context).orange),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Limitations',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.amber[700])),
                                ..._result!.limitations.map((l) =>
                                    Text('• $l', style: TextStyle(fontSize: 11, color: Colors.amber[700]))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(onPressed: _save, child: const Text('Save Photo')),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  const _ScoreBox(this.label, this.value, this.unit);

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fc.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: fc.primary)),
              Text(unit, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _ScoreBar(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text('${value.round()}/100', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 4),
          BarProgress(value: value / 100, color: color, height: 6),
        ],
      ),
    );
  }
}
