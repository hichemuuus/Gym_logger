import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/achievements/achievements_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/nutrition/screens/favorites_screen.dart';
import '../features/nutrition/screens/food_editor_screen.dart';
import '../features/nutrition/screens/food_search_screen.dart';
import '../features/nutrition/screens/meal_detail_screen.dart';
import '../features/nutrition/screens/nutrition_home_screen.dart';
import '../features/physique/physique_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/workout/workout_screen.dart';
import '../shared/layout/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (c, s) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/workout',
            builder: (c, s) => const WorkoutScreen(),
          ),
          GoRoute(
            path: '/nutrition',
            builder: (c, s) => const NutritionHomeScreen(),
            routes: [
              GoRoute(
                path: 'meal/:id',
                builder: (c, s) => MealDetailScreen(
                  mealId: int.parse(s.pathParameters['id']!),
                ),
              ),
              GoRoute(
                path: 'meal/:dateIso/:type',
                builder: (c, s) => MealDetailScreen(
                  dateIso: s.pathParameters['dateIso']!,
                  mealTypeKey: s.pathParameters['type']!,
                ),
              ),
              GoRoute(
                path: 'search',
                builder: (c, s) => const FoodSearchScreen(),
              ),
              GoRoute(
                path: 'favorites',
                builder: (c, s) => const FavoritesScreen(),
              ),
              GoRoute(
                path: 'food/new',
                builder: (c, s) => FoodEditorScreen(
                  initialFoodId: s.uri.queryParameters['foodId'] == null
                      ? null
                      : int.tryParse(s.uri.queryParameters['foodId']!),
                  returnMealId: s.uri.queryParameters['mealId'] == null
                      ? null
                      : int.tryParse(s.uri.queryParameters['mealId']!),
                ),
              ),
              GoRoute(
                path: 'food/:id',
                builder: (c, s) => FoodEditorScreen(
                  initialFoodId: int.parse(s.pathParameters['id']!),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/progress',
            builder: (c, s) => const ProgressScreen(),
          ),
          GoRoute(
            path: '/physique',
            builder: (c, s) => const PhysiqueScreen(),
          ),
          GoRoute(
            path: '/achievements',
            builder: (c, s) => const AchievementsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (c, s) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});

/// Routes used by bottom nav + sidebar.
final navItems = <NavItem>[
  const NavItem('dashboard', 'Home', Icons.dashboard_rounded),
  const NavItem('workout', 'Train', Icons.fitness_center_rounded),
  const NavItem('nutrition', 'Food', Icons.restaurant_rounded),
  const NavItem('progress', 'Stats', Icons.trending_up_rounded),
  const NavItem('physique', 'Physique', Icons.camera_alt_rounded),
  const NavItem('achievements', 'Trophy', Icons.emoji_events_rounded),
  const NavItem('settings', 'Settings', Icons.settings_rounded),
];

class NavItem {
  final String path;
  final String label;
  final IconData icon;
  const NavItem(this.path, this.label, this.icon);
}
