import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/app_database.dart';
import '../../../../engine/models.dart';
import '../../../feedback/game_feedback.dart';
import '../providers/game_controller.dart';
import '../widgets/bouncy.dart';
import '../widgets/confetti.dart';
import '../widgets/mind_meter.dart';
import '../widgets/result_sharing.dart';
import '../widgets/scoreboard.dart';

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
            ref.read(gameFeedbackProvider)(Cue.tap);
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
          final finished = action is GameWon || action is GameLost;
          final confidence = game.session?.candidates.firstOrNull?.probability;
          return Stack(
            children: [
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Column(
                        children: [
                          if (!finished) ...[
                            MindMeter(
                              turn: action.turn,
                              confidence: confidence ?? 0,
                            ),
                            const SizedBox(height: 24),
                          ],
                          if (game.hostLine != null &&
                              action is! AskQuestion) ...[
                            _HostLine(text: game.hostLine!),
                            const SizedBox(height: 16),
                          ],
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween(
                                      begin: const Offset(0.08, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: switch (action) {
                              AskQuestion question => _QuestionView(
                                key: ValueKey('q${question.property.id}'),
                                question: question,
                              ),
                              MakeGuess guess => _GuessView(
                                key: ValueKey(
                                  'g${guess.turn}-${guess.candidate.entity.id}',
                                ),
                                guess: guess,
                              ),
                              GameWon won => _AiWinView(won: won),
                              GameLost lost => _PlayerWinView(
                                lost: lost,
                                learningMore: game.learningMore,
                                taught: game.taughtEntity,
                                followUps: game.followUps,
                                knownNames: game.knownNames,
                              ),
                            },
                          ),
                          if (kDebugMode &&
                              game.session != null &&
                              !finished) ...[
                            const SizedBox(height: 28),
                            _DebugPanel(game: game),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (action is GameLost)
                Positioned.fill(
                  child: Confetti(
                    key: ValueKey(game.session?.id),
                    seed: game.session?.id.hashCode ?? 0,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'QUESTION ${question.turn}',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  fontSize: 12,
                ),
              ),
            ),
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
      _AnswerButtons(
        onAnswer: ref.read(gameControllerProvider.notifier).answer,
      ),
    ],
  );
}

class _AnswerButtons extends StatelessWidget {
  const _AnswerButtons({required this.onAnswer});
  final void Function(GameAnswer answer) onAnswer;

  static const _answers = [
    (GameAnswer.yes, 'YES', Icons.thumb_up_alt_rounded, Color(0xFF3BB273)),
    (
      GameAnswer.probably,
      'PROBABLY',
      Icons.trending_up_rounded,
      Color(0xFF8CC63F),
    ),
    (
      GameAnswer.unknown,
      "DON'T KNOW",
      Icons.help_center_rounded,
      Color(0xFF8A93A6),
    ),
    (
      GameAnswer.probablyNot,
      'PROBABLY NOT',
      Icons.trending_down_rounded,
      Color(0xFFE9724C),
    ),
    (GameAnswer.no, 'NO', Icons.thumb_down_alt_rounded, Color(0xFFE15554)),
  ];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (answer, label, icon, color) in _answers) ...[
        Bouncy(
          child: SizedBox(
            width: double.infinity,
            child: answer == GameAnswer.yes
                ? FilledButton.icon(
                    onPressed: () => onAnswer(answer),
                    icon: Icon(icon),
                    label: Text(label),
                  )
                : OutlinedButton.icon(
                    onPressed: () => onAnswer(answer),
                    icon: Icon(icon, color: color),
                    label: Text(label),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: BorderSide(color: color.withValues(alpha: 0.5)),
                      backgroundColor: color.withValues(alpha: 0.06),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    ],
  );
}

/// The guess, revealed after a short drumroll.
class _GuessView extends ConsumerStatefulWidget {
  const _GuessView({super.key, required this.guess});
  final MakeGuess guess;

  @override
  ConsumerState<_GuessView> createState() => _GuessViewState();
}

class _GuessViewState extends ConsumerState<_GuessView> {
  bool _revealed = false;
  late final Timer _drumroll;

  @override
  void initState() {
    super.initState();
    _drumroll = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _revealed = true);
    });
  }

  @override
  void dispose() {
    _drumroll.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(gameControllerProvider.notifier);
    final name = widget.guess.candidate.entity.name;
    return Column(
      children: [
        _Card(
          color: Theme.of(context).colorScheme.secondary,
          child: Column(
            children: [
              const Text(
                'I THINK I’VE GOT IT',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              AnimatedRotation(
                turns: _revealed ? 0 : -0.05,
                duration: const Duration(milliseconds: 400),
                curve: Curves.elasticOut,
                child: const Icon(Icons.lightbulb_rounded, size: 58),
              ),
              const SizedBox(height: 18),
              const Text('Are you thinking of…'),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: CurvedAnimation(
                    parent: animation,
                    curve: Curves.elasticOut,
                  ),
                  child: child,
                ),
                child: Text(
                  _revealed ? name.toUpperCase() : '• • •',
                  key: ValueKey(_revealed),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        AnimatedOpacity(
          opacity: _revealed ? 1 : 0.4,
          duration: const Duration(milliseconds: 250),
          child: Row(
            children: [
              Expanded(
                child: Bouncy(
                  child: FilledButton(
                    onPressed: _revealed
                        ? () => controller.confirmGuess(true)
                        : null,
                    child: const Text('YES!'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Bouncy(
                  child: OutlinedButton(
                    onPressed: _revealed
                        ? () => controller.confirmGuess(false)
                        : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 17),
                    ),
                    child: const Text('NO'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The AI guessed right.
class _AiWinView extends ConsumerStatefulWidget {
  const _AiWinView({required this.won});
  final GameWon won;

  @override
  ConsumerState<_AiWinView> createState() => _AiWinViewState();
}

class _AiWinViewState extends ConsumerState<_AiWinView> {
  final _cardKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statisticsProvider).value;
    final result = GameResult(
      aiWon: true,
      questions: widget.won.turn,
      answer: widget.won.candidate.entity.name,
    );
    return _ResultLayout(
      cardKey: _cardKey,
      result: result,
      stats: stats,
      card: _ResultCard(
        emoji: '🤖',
        headline: 'I READ YOUR MIND!',
        detail: widget.won.candidate.entity.name,
        caption:
            'in ${widget.won.turn} question${widget.won.turn == 1 ? '' : 's'}',
        stats: stats,
      ),
    );
  }
}

/// The player stumped the AI: celebrate, then let them teach it.
class _PlayerWinView extends ConsumerStatefulWidget {
  const _PlayerWinView({
    required this.lost,
    required this.learningMore,
    required this.taught,
    required this.followUps,
    required this.knownNames,
  });
  final GameLost lost;
  final bool learningMore;
  final TaughtEntity? taught;
  final List<KnowledgeProperty> followUps;
  final List<String> knownNames;

  @override
  ConsumerState<_PlayerWinView> createState() => _PlayerWinViewState();
}

class _PlayerWinViewState extends ConsumerState<_PlayerWinView> {
  final _cardKey = GlobalKey();
  String _answer = '';

  void _submit() =>
      ref.read(gameControllerProvider.notifier).submitUnknown(_answer);

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statisticsProvider).value;
    final taught = widget.taught;
    final result = GameResult(
      aiWon: false,
      questions: widget.lost.turn,
      answer: taught?.name,
    );
    final card = _ResultCard(
      emoji: '🏆',
      headline: 'YOU WIN!',
      detail: taught?.name ?? 'You stumped me.',
      caption: taught == null ? 'I give up!' : 'stumped the AI',
      stats: stats,
    );

    if (taught != null && widget.followUps.isNotEmpty) {
      final controller = ref.read(gameControllerProvider.notifier);
      return Column(
        key: ValueKey('follow-up-${widget.followUps.length}'),
        children: [
          _Card(
            child: Column(
              children: [
                Text(
                  'HELP ME REMEMBER ${taught.name.toUpperCase()}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.followUps.first.question,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _AnswerButtons(onAnswer: controller.answerFollowUp),
          TextButton(
            onPressed: controller.skipFollowUps,
            child: const Text('SKIP'),
          ),
        ],
      );
    }

    if (taught != null) {
      return _ResultLayout(
        cardKey: _cardKey,
        result: result,
        stats: stats,
        card: card,
        message: taught.isNew
            ? "Thanks — you got me. I've learned about ${taught.name}. "
                  'Try me with it again!'
            : 'Thanks — you got me. I knew ${taught.name}, but I had some '
                  "facts wrong. I've corrected them from your answers.",
        footer: widget.learningMore
            ? const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 10),
                  Text('Thinking about it some more…'),
                ],
              )
            : null,
      );
    }

    return Column(
      children: [
        RepaintBoundary(key: _cardKey, child: card),
        const SizedBox(height: 20),
        _Card(
          child: Column(
            children: [
              Text(
                'You got me.',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text('What were you thinking of? Teach me!'),
              const SizedBox(height: 20),
              Autocomplete<String>(
                optionsBuilder: (value) {
                  final query = value.text.trim().toLowerCase();
                  if (query.isEmpty) return const [];
                  return widget.knownNames
                      .where((name) => name.toLowerCase().contains(query))
                      .take(6);
                },
                onSelected: (value) => _answer = value,
                fieldViewBuilder: (context, controller, focusNode, onSubmit) =>
                    TextField(
                      controller: controller,
                      focusNode: focusNode,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (value) => _answer = value,
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Your answer',
                      ),
                    ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: Bouncy(
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('TEACH ME'),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _EndButtons(result: result, stats: stats, cardKey: _cardKey),
      ],
    );
  }
}

/// A shareable result card above share / play again / home buttons.
class _ResultLayout extends StatelessWidget {
  const _ResultLayout({
    required this.cardKey,
    required this.card,
    required this.result,
    required this.stats,
    this.message,
    this.footer,
  });

  final GlobalKey cardKey;
  final Widget card;
  final GameResult result;
  final GameStatistics? stats;
  final String? message;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      RepaintBoundary(key: cardKey, child: card),
      if (message != null) ...[
        const SizedBox(height: 16),
        Text(message!, textAlign: TextAlign.center),
      ],
      if (footer != null) ...[const SizedBox(height: 12), footer!],
      const SizedBox(height: 20),
      _EndButtons(result: result, stats: stats, cardKey: cardKey),
    ],
  );
}

class _EndButtons extends ConsumerWidget {
  const _EndButtons({
    required this.result,
    required this.stats,
    required this.cardKey,
  });
  final GameResult result;
  final GameStatistics? stats;
  final GlobalKey cardKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedback = ref.read(gameFeedbackProvider);
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Bouncy(
            child: FilledButton.icon(
              onPressed: () {
                feedback(Cue.tap);
                ref.read(gameControllerProvider.notifier).startGame();
              },
              icon: const Icon(Icons.replay_rounded),
              label: const Text('PLAY AGAIN'),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: Builder(
            builder: (buttonContext) => OutlinedButton.icon(
              onPressed: () {
                feedback(Cue.tap);
                shareResult(
                  text: result.shareText(stats),
                  cardKey: cardKey,
                  origin: shareOrigin(buttonContext),
                );
              },
              icon: const Icon(Icons.ios_share_rounded),
              label: const Text('SHARE RESULT'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            feedback(Cue.tap);
            context.go('/');
          },
          child: const Text('BACK HOME'),
        ),
      ],
    );
  }
}

/// The winner card: also the image that gets shared.
class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.emoji,
    required this.headline,
    required this.detail,
    required this.caption,
    required this.stats,
  });

  final String emoji;
  final String headline;
  final String detail;
  final String caption;
  final GameStatistics? stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.3, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Text(emoji, style: const TextStyle(fontSize: 64)),
          ),
          const SizedBox(height: 8),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          Text(caption, textAlign: TextAlign.center),
          if (stats != null) ...[
            const SizedBox(height: 20),
            Scoreboard(stats: stats!, compact: true),
          ],
          const SizedBox(height: 12),
          const Text(
            '20Q · think of anything',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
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
      boxShadow: const [
        BoxShadow(
          color: Color(0x1017223B),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: child,
  );
}

class _HostLine extends StatelessWidget {
  const _HostLine({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.smart_toy_rounded, size: 26),
      const SizedBox(width: 10),
      Flexible(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(18),
            ),
            border: Border.all(color: const Color(0x1417223B)),
          ),
          child: Text(
            text,
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      ),
    ],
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
