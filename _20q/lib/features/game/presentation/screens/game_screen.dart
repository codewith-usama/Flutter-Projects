import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../engine/models.dart';
import '../providers/game_controller.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGame = ref.watch(gameControllerProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Quit game',
          onPressed: () async {
            await ref.read(gameControllerProvider.notifier).abandon();
            if (context.mounted) context.go('/');
          },
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text('20Q'),
        centerTitle: true,
      ),
      body: asyncGame.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Something went wrong: $error')),
        data: (game) {
          final action = game.action;
          if (action == null) {
            return Center(
              child: FilledButton(
                onPressed: () =>
                    ref.read(gameControllerProvider.notifier).startGame(),
                child: const Text('START GAME'),
              ),
            );
          }
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    children: [
                      _Progress(turn: action.turn),
                      const SizedBox(height: 28),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: switch (action) {
                          AskQuestion question => _QuestionView(
                            key: ValueKey('q${question.property.id}'),
                            question: question,
                          ),
                          MakeGuess guess => _GuessView(
                            key: ValueKey('g${guess.candidate.entity.id}'),
                            guess: guess,
                          ),
                          GameWon won => _WinView(won: won),
                          GameLost() => _LossView(
                            saved: game.unknownEntitySaved,
                          ),
                        },
                      ),
                      if (kDebugMode &&
                          game.session != null &&
                          action is! GameWon &&
                          action is! GameLost) ...[
                        const SizedBox(height: 28),
                        _DebugPanel(game: game),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.turn});
  final int turn;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'TURN $turn',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          Text('$turn / 20'),
        ],
      ),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: turn / 20,
        minHeight: 8,
        borderRadius: BorderRadius.circular(99),
        backgroundColor: Colors.white,
      ),
    ],
  );
}

class _QuestionView extends ConsumerWidget {
  const _QuestionView({super.key, required this.question});
  final AskQuestion question;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      _Card(
        child: Column(
          children: [
            const Icon(Icons.help_outline_rounded, size: 42),
            const SizedBox(height: 20),
            Text(
              question.property.question,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      for (final entry in const [
        (GameAnswer.yes, 'YES', Icons.thumb_up_alt_rounded),
        (GameAnswer.probably, 'PROBABLY', Icons.trending_up_rounded),
        (GameAnswer.unknown, "DON'T KNOW", Icons.remove_rounded),
        (GameAnswer.probablyNot, 'PROBABLY NOT', Icons.trending_down_rounded),
        (GameAnswer.no, 'NO', Icons.thumb_down_alt_rounded),
      ]) ...[
        SizedBox(
          width: double.infinity,
          child: entry.$1 == GameAnswer.yes
              ? FilledButton.icon(
                  onPressed: () => ref
                      .read(gameControllerProvider.notifier)
                      .answer(entry.$1),
                  icon: Icon(entry.$3),
                  label: Text(entry.$2),
                )
              : OutlinedButton.icon(
                  onPressed: () => ref
                      .read(gameControllerProvider.notifier)
                      .answer(entry.$1),
                  icon: Icon(entry.$3),
                  label: Text(entry.$2),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 10),
      ],
    ],
  );
}

class _GuessView extends ConsumerWidget {
  const _GuessView({super.key, required this.guess});
  final MakeGuess guess;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      _Card(
        color: Theme.of(context).colorScheme.secondary,
        child: Column(
          children: [
            const Text(
              'I THINK I’VE GOT IT',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
            ),
            const SizedBox(height: 22),
            const Icon(Icons.lightbulb_rounded, size: 58),
            const SizedBox(height: 18),
            const Text('Are you thinking of a'),
            const SizedBox(height: 8),
            Text(
              guess.candidate.entity.name.toUpperCase(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: FilledButton(
              onPressed: () =>
                  ref.read(gameControllerProvider.notifier).confirmGuess(true),
              child: const Text('YES!'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: () =>
                  ref.read(gameControllerProvider.notifier).confirmGuess(false),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 17),
              ),
              child: const Text('NO'),
            ),
          ),
        ],
      ),
    ],
  );
}

class _WinView extends ConsumerWidget {
  const _WinView({required this.won});
  final GameWon won;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _EndView(
    icon: Icons.celebration_rounded,
    title: 'I got it!',
    subtitle: '${won.candidate.entity.name}\nQuestions used: ${won.turn}',
  );
}

class _LossView extends ConsumerStatefulWidget {
  const _LossView({required this.saved});
  final bool saved;

  @override
  ConsumerState<_LossView> createState() => _LossViewState();
}

class _LossViewState extends ConsumerState<_LossView> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.saved) {
      return const _EndView(
        icon: Icons.handshake_rounded,
        title: 'Thanks — you got me.',
        subtitle:
            'Your answer was saved locally for future knowledge improvements.',
      );
    }
    return _Card(
      child: Column(
        children: [
          const Icon(Icons.sentiment_satisfied_alt_rounded, size: 52),
          const SizedBox(height: 16),
          Text(
            'You got me.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text('What were you thinking of?'),
          const SizedBox(height: 20),
          TextField(
            controller: controller,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Your answer',
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => ref
                  .read(gameControllerProvider.notifier)
                  .submitUnknown(controller.text),
              child: const Text('SUBMIT'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EndView extends ConsumerWidget {
  const _EndView({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      _Card(
        child: Column(
          children: [
            Icon(icon, size: 58),
            const SizedBox(height: 18),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
      const SizedBox(height: 20),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () =>
              ref.read(gameControllerProvider.notifier).startGame(),
          child: const Text('PLAY AGAIN'),
        ),
      ),
      TextButton(
        onPressed: () => context.go('/'),
        child: const Text('BACK HOME'),
      ),
    ],
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.color});
  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: color ?? Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: const Color(0x1417223B)),
    ),
    child: child,
  );
}

class _DebugPanel extends StatelessWidget {
  const _DebugPanel({required this.game});
  final GameViewState game;

  @override
  Widget build(BuildContext context) {
    final candidates = game.session!.candidates.take(5);
    final action = game.action;
    return ExpansionTile(
      title: const Text('Developer diagnostics'),
      subtitle: Text('Entropy ${game.entropy.toStringAsFixed(3)} bits'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        for (final candidate in candidates)
          Row(
            children: [
              Expanded(child: Text(candidate.entity.name)),
              Text('${(candidate.probability * 100).toStringAsFixed(1)}%'),
            ],
          ),
        if (action is AskQuestion) ...[
          const Divider(),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Selected IG: ${action.informationGain.toStringAsFixed(4)}',
            ),
          ),
          for (final item in action.alternatives)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${item.property.key}: ${item.informationGain.toStringAsFixed(4)}',
              ),
            ),
        ],
      ],
    );
  }
}
