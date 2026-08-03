import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';
import '../shared/layout/app_shell.dart';
import '../features/auth/login_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/workout/workout_screen.dart';
import '../features/nutrition/nutrition_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/physique/physique_screen.dart';
import '../features/coach/coach_screen.dart';
import '../features/achievements/achievements_screen.dart';
import '../features/settings/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: authToken,
    redirect: (context, state) {
      final loggedIn = authToken.value != null;
      final onLogin = state.matchedLocation == '/login';
      if (!loggedIn && !onLogin) return '/login';
      if (loggedIn && onLogin) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (c, s) => const DashboardScreen()),
          GoRoute(path: '/workout', builder: (c, s) => const WorkoutScreen()),
          GoRoute(path: '/nutrition', builder: (c, s) => const NutritionScreen()),
          GoRoute(path: '/progress', builder: (c, s) => const ProgressScreen()),
          GoRoute(path: '/physique', builder: (c, s) => const PhysiqueScreen()),
          GoRoute(path: '/coach', builder: (c, s) => const CoachScreen()),
          GoRoute(path: '/achievements', builder: (c, s) => const AchievementsScreen()),
          GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
        ],
      ),
    ],
  );
});

/// Routes used by bottom nav + sidebar.
final navItems = <NavItem>[
  NavItem('dashboard', 'Home', Icons.dashboard_rounded),
  NavItem('workout', 'Train', Icons.fitness_center_rounded),
  NavItem('nutrition', 'Food', Icons.restaurant_rounded),
  NavItem('progress', 'Stats', Icons.trending_up_rounded),
  NavItem('coach', 'Coach', Icons.auto_awesome_rounded),
  NavItem('physique', 'Physique', Icons.camera_alt_rounded),
  NavItem('achievements', 'Trophy', Icons.emoji_events_rounded),
  NavItem('settings', 'Settings', Icons.settings_rounded),
];

class NavItem {
  final String path;
  final String label;
  final IconData icon;
  const NavItem(this.path, this.label, this.icon);
}
