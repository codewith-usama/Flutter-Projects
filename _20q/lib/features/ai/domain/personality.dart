import 'dart:math' as math;

import 'local_llm.dart';

/// Moments in a game where the host says something.
enum Moment { guessConfident, guessUnsure, won, lost }

/// Short in-character lines from the game host. Uses the on-device model
/// when available and falls back to built-in lines, so it never blocks play.
class Personality {
  Personality({
    this.llm,
    math.Random? random,
    this.timeout = const Duration(seconds: 4),
  }) : _random = random ?? math.Random();

  final LocalLlm? llm;
  final math.Random _random;
  final Duration timeout;

  static const fallback = {
    Moment.guessConfident: [
      "I've got it. I can feel it.",
      'Too easy. Here goes…',
      'My circuits are tingling!',
      "Don't look so surprised.",
    ],
    Moment.guessUnsure: [
      "Hmm, this one's tricky. Let me take a shot…",
      "I'm not sure, but I'll go for it.",
      'Bold guess incoming!',
      'Wish me luck…',
    ],
    Moment.won: [
      'Another one for the machine!',
      'Read you like a book.',
      'Ha! Think of something harder next time.',
      'I never doubted myself. Okay, maybe once.',
    ],
    Moment.lost: [
      'You got me! Teach me so I win next time.',
      "Well played. I'll remember this.",
      "I'm stumped! What was it?",
      'Okay, you win this round.',
    ],
  };

  /// A line for [moment]. [subject] is the guess or answer, when known.
  Future<String> line(Moment moment, {String? subject}) async {
    final model = llm;
    if (model != null) {
      try {
        final reply = await model
            .generate(_prompt(moment, subject))
            .timeout(timeout);
        final cleaned = clean(reply);
        if (cleaned != null) return cleaned;
      } catch (_) {
        // Fall through to a built-in line.
      }
    }
    final lines = fallback[moment]!;
    return lines[_random.nextInt(lines.length)];
  }

  static String _prompt(Moment moment, String? subject) {
    final situation = switch (moment) {
      Moment.guessConfident =>
        'You are confident and about to guess "$subject".',
      Moment.guessUnsure => 'You are unsure but about to guess "$subject".',
      Moment.won => 'You just guessed "$subject" correctly.',
      Moment.lost => 'You failed to guess what the player was thinking of.',
    };
    return 'You are the playful, slightly cocky host of a Twenty Questions '
        'game. $situation Say one short, fun line to the player '
        '(under 15 words). Do not reveal or repeat the guess. '
        'Reply with the line only.';
  }

  /// Keeps the first sentence-like line, without quotes, or null if unusable.
  static String? clean(String reply) {
    final line = reply
        .split('\n')
        .map((l) => l.trim().replaceAll(RegExp(r'^["“*]+|["”*]+$'), ''))
        .firstWhere((l) => l.isNotEmpty, orElse: () => '');
    if (line.isEmpty || line.length > 120) return null;
    return line;
  }
}
