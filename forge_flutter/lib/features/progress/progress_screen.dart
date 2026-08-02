import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/providers/providers.dart';
import '../../shared/widgets/widgets.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int _range = 30;

  @override
  Widget build(BuildContext context) {
    final progressAsync = ref.watch(progressProvider(_range));
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progress', style: Theme.of(context).textTheme.displayMedium),
                  Text('Analytics · trends · plateaus',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ForgeColors.of(context).border),
                ),
                child: Row(
                  children: [
                    ('7D', 7), ('30D', 30), ('90D', 90),
                  ].map((r) {
                    final active = _range == r.$2;
                    return GestureDetector(
                      onTap: () => setState(() => _range = r.$2),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? ForgeColors.of(context).primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(r.$1,
                            style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600,
                              color: active ? Colors.black : ForgeColors.of(context).muted,
                            )),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          progressAsync.when(
            loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
            error: (e, _) => Text('Error: $e'),
            data: (data) => Column(
              children: [
                // Summary tiles
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.4,
                  children: [
                    _SummaryTile('Weight Δ', data.summary.weightChange > 0 ? '+${data.summary.weightChange}' : '${data.summary.weightChange}', 'kg', Icons.scale),
                    _SummaryTile('Avg Cal', data.summary.avgCalories, 'kcal/d', Icons.local_fire_department),
                    _SummaryTile('Avg P', data.summary.avgProtein, 'g/d', Icons.bolt),
                    _SummaryTile('Volume', data.summary.totalVolume, 'kg', Icons.fitness_center),
                  ],
                ),
                const SizedBox(height: 20),

                // Body composition
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: 'Body Composition', subtitle: 'Weight, body fat %, waist over time'),
                      SizedBox(
                        height: 240,
                        child: _BodyCompositionChart(data: data),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Calories + protein
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(title: 'Calories', subtitle: null),
                            SizedBox(
                              height: 180,
                              child: _AreaChart(
                                data: data.dailyNutrition.map((d) => (d.date, d.calories.toDouble())).toList(),
                                color: ForgeColors.of(context).primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(title: 'Protein', subtitle: null),
                            SizedBox(
                              height: 180,
                              child: _AreaChart(
                                data: data.dailyNutrition.map((d) => (d.date, d.protein)).toList(),
                                color: ForgeColors.of(context).orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 1RM progression
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: 'Strength Progression', subtitle: 'Estimated 1RM for top lifts'),
                      SizedBox(
                        height: 260,
                        child: _StrengthChart(data: data),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Volume + Muscle distribution
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(title: 'Volume', subtitle: null),
                            SizedBox(
                              height: 180,
                              child: _VolumeChart(data: data),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(title: 'Muscle Groups', subtitle: null),
                            SizedBox(
                              height: 180,
                              child: _MuscleRadar(data: data),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Plateaus
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: 'Plateau Detection', subtitle: 'Lifts showing <0.5% progression'),
                      if (data.summary.plateaus.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.emoji_events, size: 40, color: ForgeColors.of(context).primary),
                                const SizedBox(height: 8),
                                Text('No plateaus detected', style: Theme.of(context).textTheme.titleMedium),
                                Text('Your lifts are progressing well', style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                        )
                      else
                        ...data.summary.plateaus.map((p) => Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.all(12),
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
                                    Text(p, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.amber[700])),
                                    Text('Consider a deload week or exercise variation',
                                        style: TextStyle(fontSize: 11, color: Colors.amber[700]?.withOpacity(0.8))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final dynamic value;
  final String unit;
  final IconData icon;
  const _SummaryTile(this.label, this.value, this.unit, this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ForgeColors.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: ForgeColors.of(context).primary),
          const SizedBox(height: 6),
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value.toString(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
              const SizedBox(width: 2),
              Text(unit, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _BodyCompositionChart extends StatelessWidget {
  final ProgressData data;
  const _BodyCompositionChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final points = data.weightTrend.where((p) => p.weight != null).toList();
    if (points.isEmpty) return const Center(child: Text('No data'));
    final weights = points.map((p) => p.weight!).toList();
    final minW = weights.reduce((a, b) => a < b ? a : b) - 1;
    final maxW = weights.reduce((a, b) => a > b ? a : b) + 1;

    return LineChart(LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (v) => FlLine(color: fc.border, strokeWidth: 1, dashArray: [3, 3]),
      ),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 24,
          getTitlesWidget: (v, _) => Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              v.toInt() < points.length ? formatShortDate(DateTime.parse(points[v.toInt()].date)) : '',
              style: const TextStyle(fontSize: 9, color: Colors.grey),
            ),
          ),
        )),
        leftTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 32,
          getTitlesWidget: (v, _) => Text(v.toStringAsFixed(0), style: const TextStyle(fontSize: 9, color: Colors.grey)),
        )),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 32,
          getTitlesWidget: (v, _) => Text('${v.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 9, color: Colors.grey)),
        )),
      ),
      borderData: FlBorderData(show: false),
      minY: minW, maxY: maxW,
      lineBarsData: [
        LineChartBarData(
          spots: points.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.weight!)).toList(),
          isCurved: true, curveSmoothness: 0.3,
          color: fc.primary, barWidth: 2.5,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: fc.primary.withOpacity(0.1)),
        ),
      ],
      lineTouchData: const LineTouchData(enabled: true),
    ));
  }
}

class _AreaChart extends StatelessWidget {
  final List<(String, double)> data;
  final Color color;
  const _AreaChart({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final maxV = data.map((d) => d.$2).reduce((a, b) => a > b ? a : b);
    return LineChart(LineChartData(
      gridData: FlGridData(
        show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (v) => FlLine(color: ForgeColors.of(context).border, strokeWidth: 1, dashArray: [3, 3]),
      ),
      titlesData: const FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      minY: 0, maxY: maxV * 1.1,
      lineBarsData: [
        LineChartBarData(
          spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.$2)).toList(),
          isCurved: true, curveSmoothness: 0.3,
          color: color, barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: color.withOpacity(0.2)),
        ),
      ],
    ));
  }
}

class _StrengthChart extends StatelessWidget {
  final ProgressData data;
  const _StrengthChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final colors = [fc.primary, fc.cyan, fc.orange, fc.magenta, fc.violet, fc.muted];
    final series = data.oneRMProgress.entries.toList();
    if (series.isEmpty) return const Center(child: Text('No strength data yet'));

    // Merge by date
    final dates = <String>{};
    for (final s in series) {
      for (final p in s.value) dates.add(p.date);
    }
    final sortedDates = dates.toList()..sort();

    return LineChart(LineChartData(
      gridData: FlGridData(
        show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (v) => FlLine(color: fc.border, strokeWidth: 1, dashArray: [3, 3]),
      ),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 24,
          getTitlesWidget: (v, _) {
            final i = v.toInt();
            if (i < 0 || i >= sortedDates.length) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(formatShortDate(DateTime.parse(sortedDates[i])),
                  style: const TextStyle(fontSize: 9, color: Colors.grey)),
            );
          },
        )),
        leftTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 36,
          getTitlesWidget: (v, _) => Text('${v.toStringAsFixed(0)}kg', style: const TextStyle(fontSize: 9, color: Colors.grey)),
        )),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: series.asMap().entries.map((e) {
        final color = colors[e.key % colors.length];
        final spots = <FlSpot>[];
        for (var i = 0; i < sortedDates.length; i++) {
          final pt = e.value.value.where((p) => p.date == sortedDates[i]);
          if (pt.isNotEmpty) {
            spots.add(FlSpot(i.toDouble(), pt.first.e1rm));
          }
        }
        return LineChartBarData(
          spots: spots, isCurved: true, curveSmoothness: 0.3,
          color: color, barWidth: 2,
          dotData: const FlDotData(show: true),
        );
      }).toList(),
    ));
  }
}

class _VolumeChart extends StatelessWidget {
  final ProgressData data;
  const _VolumeChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    if (data.workoutVolume.isEmpty) return const SizedBox.shrink();
    return BarChart(BarChartData(
      gridData: FlGridData(
        show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (v) => FlLine(color: fc.border, strokeWidth: 1, dashArray: [3, 3]),
      ),
      titlesData: const FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      barGroups: data.workoutVolume.asMap().entries.map((e) {
        return BarChartGroupData(
          x: e.key,
          barRods: [BarChartRodData(
            toY: e.value.volume,
            color: fc.primary,
            width: 4,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          )],
        );
      }).toList(),
    ));
  }
}

class _MuscleRadar extends StatelessWidget {
  final ProgressData data;
  const _MuscleRadar({required this.data});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    if (data.muscleDistribution.isEmpty) return const SizedBox.shrink();
    final maxV = data.muscleDistribution.map((m) => m.volume).reduce((a, b) => a > b ? a : b);
    return RadarChart(RadarChartData(
      radarBackgroundColor: fc.border.withOpacity(0.3),
      radarBorderData: BorderSide(color: fc.border),
      tickCount: 4,
      ticksTextStyle: const TextStyle(fontSize: 8, color: Colors.grey),
      tickBorderData: BorderSide(color: fc.border, width: 1),
      gridBorderData: BorderSide(color: fc.border, width: 1),
      titlePositionPercentageOffset: 0.2,
      getTitle: (idx, angle) {
        if (idx >= data.muscleDistribution.length) return const RadarChartTitle(text: '');
        return RadarChartTitle(
          text: data.muscleDistribution[idx].muscle[0].toUpperCase() + data.muscleDistribution[idx].muscle.substring(1),
        );
      },
      titleTextStyle: const TextStyle(fontSize: 9, color: Colors.grey),
      dataSets: [
        RadarDataSet(
          dataEntries: data.muscleDistribution.map((m) => RadarEntry(value: m.volume / maxV)).toList(),
          fillColor: fc.primary.withOpacity(0.3),
          borderColor: fc.primary,
          borderWidth: 2,
        ),
      ],
    ));
  }
}
