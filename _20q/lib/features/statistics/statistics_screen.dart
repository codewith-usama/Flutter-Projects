import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../game/presentation/providers/game_controller.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statistics = ref.watch(statisticsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        leading: IconButton(
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: statistics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Could not load statistics: $error')),
        data: (stats) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _Stat(label: 'Games played', value: '${stats.gamesPlayed}'),
            _Stat(label: 'Games won by app', value: '${stats.gamesWon}'),
            _Stat(label: 'Games lost by app', value: '${stats.gamesLost}'),
            _Stat(
              label: 'Guess accuracy',
              value: '${(stats.accuracy * 100).toStringAsFixed(1)}%',
            ),
            _Stat(
              label: 'Average questions',
              value: stats.averageQuestions.toStringAsFixed(1),
            ),
            _Stat(
              label: 'Best game',
              value: stats.bestGame == 0 ? '—' : '${stats.bestGame}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    ),
  );
}
