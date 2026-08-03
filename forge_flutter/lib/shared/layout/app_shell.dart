import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../features/nutrition/providers/nutrition_providers.dart';
import '../widgets/widgets.dart';

/// Main app scaffold with sidebar (tablet+) or bottom nav (phone).
class AppShell extends ConsumerWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // ≥ 1100px: sidebar layout
            if (constraints.maxWidth >= 1100) {
              return Row(
                children: [
                  const _Sidebar(),
                  Expanded(child: _MainContent(child: child)),
                ],
              );
            }
            // < 1100px: top bar + bottom nav
            return Column(
              children: [
                const _TopBar(),
                Expanded(child: _MainContent(child: child)),
                const _BottomNav(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  final Widget child;
  const _MainContent({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.8, -0.8),
          radius: 1.5,
          colors: [
            ForgeColors.of(context).primary.withValues(alpha: 0.08),
            Theme.of(context).scaffoldBackgroundColor,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: child,
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final navItem = navItems.firstWhere(
      (n) => location.startsWith('/${n.path}'),
      orElse: () => navItems.first,
    );
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color:
              Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.85),
          border: Border(
            bottom: BorderSide(color: ForgeColors.of(context).border),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _Logo(compact: true),
            Text(navItem.label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: 32),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    return Container(
      width: 230,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: ForgeColors.of(context).border),
        ),
      ),
      child: Column(
        children: [
          const _Logo(),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: navItems.length,
              itemBuilder: (context, i) {
                final item = navItems[i];
                final active = location.startsWith('/${item.path}');
                return _NavTile(item: item, active: active);
              },
            ),
          ),
          const _UserBadge(),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final NavItem item;
  final bool active;
  const _NavTile({required this.item, required this.active});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/${item.path}'),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: active ? fc.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: active ? Colors.black : fc.muted,
                ),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.black : fc.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final fc = ForgeColors.of(context);
    // Show only 5 main tabs on mobile (coach removed — app is offline-first).
    final items = navItems
        .where((n) => [
              'dashboard',
              'workout',
              'nutrition',
              'progress',
              'settings'
            ].contains(n.path))
        .toList();

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color:
              Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.95),
          border: Border(top: BorderSide(color: fc.border)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: items.map((item) {
            final active = location.startsWith('/${item.path}');
            return _BottomNavTile(item: item, active: active);
          }).toList(),
        ),
      ),
    );
  }
}

class _BottomNavTile extends StatelessWidget {
  final NavItem item;
  final bool active;
  const _BottomNavTile({required this.item, required this.active});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return InkWell(
      onTap: () => context.go('/${item.path}'),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 22,
              color: active ? fc.primary : fc.muted,
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: active ? fc.primary : fc.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final bool compact;
  const _Logo({this.compact = false});

  @override
  Widget build(BuildContext context) {
    final fc = ForgeColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: fc.primary,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: fc.primary.withValues(alpha: 0.4),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Icon(Icons.local_fire_department,
              color: Colors.black, size: 20),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                  children: [
                    const TextSpan(text: 'FORGE'),
                    TextSpan(text: '.', style: TextStyle(color: fc.primary)),
                  ],
                ),
              ),
              Text(
                'AI FITNESS',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _UserBadge extends ConsumerWidget {
  const _UserBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fc = ForgeColors.of(context);
    final userAsync = ref.watch(userProvider);
    final user = userAsync.maybeWhen(
      data: (u) => u,
      orElse: () => null,
    );
    final name = user?.name?.trim() ?? 'Athlete';
    final initials = name.isEmpty
        ? 'A'
        : name
            .split(RegExp(r'\s+'))
            .take(2)
            .map((w) => w[0].toUpperCase())
            .join();
    final level = user?.level ?? 1;
    final xp = user?.xp ?? 0;
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [fc.primary, fc.cyan]),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Level $level · $xp XP',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Rest timer overlay — shown when restEndsAt is set via RestTimerController
// ─────────────────────────────────────────────────────────────────────────────

class RestTimerController extends ChangeNotifier {
  DateTime? _endsAt;
  DateTime? get endsAt => _endsAt;
  bool get isActive => _endsAt != null && _endsAt!.isAfter(DateTime.now());

  void start(int seconds) {
    _endsAt = DateTime.now().add(Duration(seconds: seconds));
    notifyListeners();
  }

  void cancel() {
    _endsAt = null;
    notifyListeners();
  }
}

final restTimerController = RestTimerController();

class RestTimerOverlay extends StatefulWidget {
  const RestTimerOverlay({super.key});

  @override
  State<RestTimerOverlay> createState() => _RestTimerOverlayState();
}

class _RestTimerOverlayState extends State<RestTimerOverlay> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    restTimerController.addListener(_tick);
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (mounted) setState(() {});
      if (!restTimerController.isActive) {
        restTimerController.cancel();
      }
    });
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    restTimerController.removeListener(_tick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!restTimerController.isActive) return const SizedBox.shrink();
    final remaining = restTimerController.endsAt!.difference(DateTime.now());
    final secs = remaining.inSeconds.clamp(0, 9999);
    return Positioned(
      bottom: 96,
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: ForgeColors.of(context).border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RingProgress(
                        value: 1 - (secs / 180),
                        size: 56,
                        strokeWidth: 4,
                      ),
                      Icon(Icons.timer,
                          color: ForgeColors.of(context).primary, size: 22),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('REST', style: Theme.of(context).textTheme.labelSmall),
                    Text(
                      '${(secs ~/ 60)}:${(secs % 60).toString().padLeft(2, '0')}',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: restTimerController.cancel,
                  icon: const Icon(Icons.close),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
