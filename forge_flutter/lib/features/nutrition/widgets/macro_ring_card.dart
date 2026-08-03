import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../shared/widgets/widgets.dart';

/// A circular ring showing macro progress with the current value and target
/// rendered in the center.
class MacroRingCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final double value;
  final double target;
  final String unit;
  final Color? color;

  const MacroRingCard({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.target,
    required this.unit,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final ringColor = color ?? fc.primary;
    final pct = target <= 0 ? 0.0 : (value / target).clamp(0.0, 1.0);

    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall),
              Icon(icon, size: 16, color: ringColor),
            ],
          ),
          const Spacer(),
          Center(
            child: RingProgress(
              value: pct,
              size: 84,
              strokeWidth: 8,
              color: ringColor,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedCounter(
                    value: value is int ? value : value,
                    decimals: value is int
                        ? 0
                        : (value == value.roundToDouble() ? 0 : 1),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Text(
                    '/ ${target is int || target == target.roundToDouble() ? target.round() : target.toStringAsFixed(0)}$unit',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Center(
            child: Text(
              '${(pct * 100).round()}%',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: ringColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small horizontal macro chip showing label + value + target + progress.
class MacroBarTile extends StatelessWidget {
  final String label;
  final double value;
  final double target;
  final String unit;
  final Color? color;

  const MacroBarTile({
    super.key,
    required this.label,
    required this.value,
    required this.target,
    required this.unit,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final barColor = color ?? fc.primary;
    final pct = target <= 0 ? 0.0 : (value / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            Text(
              '${value is int || value == value.roundToDouble() ? value.round() : value.toStringAsFixed(0)}'
              ' / ${target is int || target == target.roundToDouble() ? target.round() : target.toStringAsFixed(0)}$unit',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        BarProgress(value: pct, color: barColor, height: 6),
      ],
    );
  }
}
