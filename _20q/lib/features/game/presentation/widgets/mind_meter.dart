import 'package:flutter/material.dart';

/// Questions left as pips, plus how sure the AI is right now.
class MindMeter extends StatelessWidget {
  const MindMeter({
    super.key,
    required this.turn,
    required this.confidence,
    this.maxTurns = 20,
  });

  final int turn;

  /// Probability of the AI's current favourite, 0-1.
  final double confidence;
  final int maxTurns;

  static (String, Color) describe(double confidence) => switch (confidence) {
    < 0.2 => ('Scanning your mind…', const Color(0xFF8A93A6)),
    < 0.5 => ('Getting warmer', const Color(0xFFFFC857)),
    < 0.85 => ('Almost there!', const Color(0xFFE9724C)),
    _ => ('Got it!', const Color(0xFF3BB273)),
  };

  @override
  Widget build(BuildContext context) {
    final (label, color) = describe(confidence);
    final left = (maxTurns - turn + 1).clamp(0, maxTurns);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'Q$turn',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const Spacer(),
            Text(
              '$left question${left == 1 ? '' : 's'} left',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 1; i <= maxTurns; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  height: i == turn ? 10 : 7,
                  decoration: BoxDecoration(
                    color: i < turn
                        ? Theme.of(context).colorScheme.primary
                        : i == turn
                        ? Theme.of(context).colorScheme.secondary
                        : Colors.white,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Text('🧠', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: confidence.clamp(0.02, 1.0)),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    backgroundColor: Colors.white,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 132,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  label,
                  key: ValueKey(label),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
