import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../feedback/game_feedback.dart';
import '../game/presentation/providers/game_controller.dart';
import '../game/presentation/widgets/bouncy.dart';
import '../game/presentation/widgets/scoreboard.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(gameControllerProvider);
    final stats = ref.watch(statisticsProvider).value;
    final settings =
        ref.watch(feedbackSettingsProvider).value ?? const FeedbackSettings();
    final settingsController = ref.read(feedbackSettingsProvider.notifier);
    final feedback = ref.read(gameFeedbackProvider);

    void go(String path) {
      feedback(Cue.tap);
      context.go(path);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: settings.sound ? 'Mute sounds' : 'Turn sounds on',
            onPressed: () => settingsController.setSound(!settings.sound),
            icon: Icon(
              settings.sound
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
            ),
          ),
          IconButton(
            tooltip: settings.haptics
                ? 'Turn vibration off'
                : 'Turn vibration on',
            onPressed: () => settingsController.setHaptics(!settings.haptics),
            icon: Icon(
              settings.haptics
                  ? Icons.vibration_rounded
                  : Icons.mobile_off_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  const _Logo(),
                  const SizedBox(height: 20),
                  Text(
                    '20Q',
                    style: Theme.of(
                      context,
                    ).textTheme.displayLarge?.copyWith(fontSize: 72),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Think of something. Keep it secret.\n'
                    'I have twenty turns to read your mind.',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 24),
                  if (stats != null && stats.gamesPlayed > 0) ...[
                    Scoreboard(stats: stats),
                    const SizedBox(height: 24),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: _Pulse(
                      enabled: !ready.isLoading && !ready.hasError,
                      child: Bouncy(
                        child: FilledButton.icon(
                          onPressed: ready.isLoading || ready.hasError
                              ? null
                              : () async {
                                  feedback(Cue.tap);
                                  await ref
                                      .read(gameControllerProvider.notifier)
                                      .startGame();
                                  if (context.mounted) context.go('/game');
                                },
                          icon: ready.isLoading
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.psychology_alt_rounded),
                          label: Text(
                            ready.hasError
                                ? 'INITIALIZATION FAILED'
                                : stats == null || stats.gamesPlayed == 0
                                ? 'START GAME'
                                : 'PLAY',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SecondaryButton(
                          icon: Icons.emoji_events_rounded,
                          label: 'STATS',
                          onPressed: () => go('/statistics'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SecondaryButton(
                          icon: Icons.auto_awesome_rounded,
                          label: 'AI',
                          onPressed: () => go('/ai'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_off_rounded, size: 18),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Private · everything runs on your device',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  if (ready.hasError) ...[
                    const SizedBox(height: 16),
                    Text('${ready.error}', textAlign: TextAlign.center),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.6, end: 1),
    duration: const Duration(milliseconds: 900),
    curve: Curves.elasticOut,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2417223B),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text('?', style: Theme.of(context).textTheme.displayLarge),
    ),
  );
}

/// Breathes gently to draw the eye to the main button.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.child, required this.enabled});
  final Widget child;
  final bool enabled;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_Pulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.enabled && !_controller.isAnimating) {
      // A few breaths, then rest.
      _controller.repeat(reverse: true, count: 6);
    } else if (!widget.enabled) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(
      begin: 1.0,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
    child: widget.child,
  );
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Bouncy(
    child: OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 17),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}
