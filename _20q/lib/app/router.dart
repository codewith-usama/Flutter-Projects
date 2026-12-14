import 'package:go_router/go_router.dart';

import '../features/ai/presentation/ai_screen.dart';
import '../features/game/presentation/screens/game_screen.dart';
import '../features/home/home_screen.dart';
import '../features/statistics/statistics_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/game', builder: (context, state) => const GameScreen()),
    GoRoute(path: '/ai', builder: (context, state) => const AiScreen()),
    GoRoute(
      path: '/statistics',
      builder: (context, state) => const StatisticsScreen(),
    ),
  ],
);
