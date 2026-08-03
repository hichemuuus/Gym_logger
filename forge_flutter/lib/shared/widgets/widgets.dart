import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Glassmorphic card with optional blur backdrop.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final bool strong;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? customColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 24,
    this.strong = false,
    this.onTap,
    this.onLongPress,
    this.customColor,
  });

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: customColor ?? fc.card,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: fc.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  const SectionHeader(
      {super.key, required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Animated SVG ring with spring-eased stroke-dashoffset.
class RingProgress extends StatefulWidget {
  final double value; // 0..1
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final bool showGlow;
  final Widget? child;

  const RingProgress({
    super.key,
    required this.value,
    this.size = 120,
    this.strokeWidth = 10,
    this.color,
    this.trackColor,
    this.showGlow = true,
    this.child,
  });

  @override
  State<RingProgress> createState() => _RingProgressState();
}

class _RingProgressState extends State<RingProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant RingProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _ctrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final color = widget.color ?? fc.primary;
    final clamped = widget.value.clamp(0.0, 1.0);
    final radius = (widget.size - widget.strokeWidth) / 2;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -math.pi / 2,
            child: AnimatedBuilder(
              animation: _anim,
              builder: (context, _) {
                return CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _RingPainter(
                    progress: clamped * _anim.value,
                    color: color,
                    trackColor: widget.trackColor ?? fc.border,
                    strokeWidth: widget.strokeWidth,
                    radius: radius,
                    glow: widget.showGlow,
                  ),
                );
              },
            ),
          ),
          if (widget.child != null) Center(child: widget.child),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;
  final double radius;
  final bool glow;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
    required this.radius,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    // Progress
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    if (glow) {
      paint.maskFilter = const MaskFilter.blur(BlurStyle.inner, 0);
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      progress * 2 * math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}

/// Linear bar progress.
class BarProgress extends StatelessWidget {
  final double value; // 0..1
  final Color? color;
  final double height;
  const BarProgress(
      {super.key, required this.value, this.color, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: fc.border),
            FractionallySizedBox(
              widthFactor: clamped,
              child: Container(
                decoration: BoxDecoration(
                  color: color ?? fc.primary,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated number counter using TweenAnimationBuilder.
class AnimatedCounter extends StatelessWidget {
  final num value;
  final int decimals;
  final String? prefix;
  final String? suffix;
  final TextStyle? style;
  final String Function(num)? formatter;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.decimals = 0,
    this.prefix,
    this.suffix,
    this.style,
    this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<num>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        final n = num.parse(v.toStringAsFixed(decimals));
        final text =
            formatter != null ? formatter!(n) : n.toStringAsFixed(decimals);
        return Text('$prefix$text$suffix', style: style);
      },
    );
  }
}

/// Small chip showing a label + value + optional icon.
class StatChip extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final IconData? icon;
  const StatChip(
      {super.key,
      required this.label,
      required this.value,
      this.unit,
      this.icon});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              if (icon != null) Icon(icon, size: 14, color: fc.primary),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(unit!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Format a time as "5:30 PM".
/// Date formatting helpers live in `core/utils/date_utils.dart`.
String formatTime(DateTime d) {
  final h = d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour);
  final ampm = d.hour >= 12 ? 'PM' : 'AM';
  return '$h:${d.minute.toString().padLeft(2, '0')} $ampm';
}
