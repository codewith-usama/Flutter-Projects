import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../feedback/game_feedback.dart';
import '../game/presentation/providers/game_controller.dart';
import '../game/presentation/widgets/result_sharing.dart';
import '../game/presentation/widgets/scoreboard.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  final _cardKey = GlobalKey();

  static String shareText(GameStatistics stats) =>
      '🧠 My 20Q record: Me ${stats.playerWins} – AI ${stats.aiWins}\n'
      '${stats.rank.emoji} Rank: ${stats.rank.title}'
      '${stats.bestPlayerStreak >= 2 ? ' · best streak ×${stats.bestPlayerStreak}' : ''}\n'
      'Think you can stump it?';

  @override
  Widget build(BuildContext context) {
    final statistics = ref.watch(statisticsProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Scoreboard'),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            ref.read(gameFeedbackProvider)(Cue.tap);
            context.go('/');
          },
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
            RepaintBoundary(
              key: _cardKey,
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Scoreboard(stats: stats),
              ),
            ),
            const SizedBox(height: 20),
            _RankProgress(stats: stats),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _Stat(
                  emoji: '🎮',
                  label: 'Games played',
                  value: '${stats.gamesPlayed}',
                ),
                _Stat(
                  emoji: '🎯',
                  label: 'AI accuracy',
                  value: stats.gamesPlayed == 0
                      ? '—'
                      : '${(stats.accuracy * 100).round()}%',
                ),
                _Stat(
                  emoji: '⚡',
                  label: 'Fastest mind-read',
                  value: stats.bestGame == 0 ? '—' : '${stats.bestGame} Qs',
                ),
                _Stat(
                  emoji: '❓',
                  label: 'Average questions',
                  value: stats.gamesPlayed == 0
                      ? '—'
                      : stats.averageQuestions.toStringAsFixed(1),
                ),
                _Stat(
                  emoji: '🔥',
                  label: 'Your best streak',
                  value: '${stats.bestPlayerStreak}',
                ),
                _Stat(
                  emoji: '🤖',
                  label: 'AI best streak',
                  value: '${stats.bestAiStreak}',
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (stats.gamesPlayed > 0)
              Builder(
                builder: (buttonContext) => FilledButton.icon(
                  onPressed: () {
                    ref.read(gameFeedbackProvider)(Cue.tap);
                    shareResult(
                      text: shareText(stats),
                      cardKey: _cardKey,
                      origin: shareOrigin(buttonContext),
                    );
                  },
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('SHARE MY RECORD'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RankProgress extends StatelessWidget {
  const _RankProgress({required this.stats});
  final GameStatistics stats;

  @override
  Widget build(BuildContext context) {
    final rank = stats.rank;
    final next = rank.nextAt;
    final progress = next == null
        ? 1.0
        : (stats.playerWins - rank.minWins) / (next - rank.minWins);
    final upcoming = next == null
        ? null
        : PlayerRank.all.firstWhere((r) => r.minWins == next);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x1417223B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${rank.emoji}  ${rank.title}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            upcoming == null
                ? 'Top rank. The AI fears you.'
                : 'Stump the AI ${next! - stats.playerWins} more '
                      'time${next - stats.playerWins == 1 ? '' : 's'} to become '
                      '${upcoming.emoji} ${upcoming.title}',
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: const Color(0x1417223B),
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.emoji, required this.label, required this.value});
  final String emoji;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x1417223B)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
