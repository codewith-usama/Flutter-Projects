import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';

/// "YOU 3 : 5 AI" with the current streak and the player's rank.
class Scoreboard extends StatelessWidget {
  const Scoreboard({super.key, required this.stats, this.compact = false});

  final GameStatistics stats;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rank = stats.rank;
    final aiLeads = stats.aiWins > stats.playerWins;
    final youLead = stats.playerWins > stats.aiWins;
    return Container(
      padding: EdgeInsets.all(compact ? 16 : 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x1417223B)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1417223B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _Side(
                  label: 'YOU',
                  emoji: rank.emoji,
                  score: stats.playerWins,
                  leading: youLead,
                ),
              ),
              Text(
                ':',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.primary.withValues(alpha: 0.4),
                ),
              ),
              Expanded(
                child: _Side(
                  label: 'AI',
                  emoji: '🤖',
                  score: stats.aiWins,
                  leading: aiLeads,
                ),
              ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(text: '${rank.emoji} ${rank.title}'),
                if (stats.currentStreak >= 2)
                  _Chip(
                    text:
                        '🔥 ${stats.streakHolderIsAi ? 'AI' : 'Your'} '
                        'streak ×${stats.currentStreak}',
                    highlight: !stats.streakHolderIsAi,
                  ),
                if (rank.nextAt != null)
                  _Chip(
                    text:
                        '${rank.nextAt! - stats.playerWins} more '
                        'to level up',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    required this.label,
    required this.emoji,
    required this.score,
    required this.leading,
  });
  final String label;
  final String emoji;
  final int score;
  final bool leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 2),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: score.toDouble()),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => Text(
            value.round().toString(),
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: leading
                  ? theme.colorScheme.primary
                  : theme.colorScheme.primary.withValues(alpha: 0.55),
            ),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, this.highlight = false});
  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: highlight
          ? Theme.of(context).colorScheme.secondary
          : const Color(0x0F17223B),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
    ),
  );
}
