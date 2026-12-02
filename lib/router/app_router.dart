import 'package:flutter/widgets.dart';

import 'package:go_router/go_router.dart';

import 'package:treasure_hunters/screens/screens.dart';

export 'iris_transition.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String game = '/game';

  static String gameForLevel(String levelId) => '$game?level=$levelId';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.home,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          NoTransitionPage<void>(key: state.pageKey, child: const HomeScreen()),
    ),
    GoRoute(
      path: AppRoutes.game,
      pageBuilder: (BuildContext context, GoRouterState state) => NoTransitionPage<void>(
        key: state.pageKey,
        child: GameScreen(levelId: state.uri.queryParameters['level']),
      ),
    ),
  ],
);
