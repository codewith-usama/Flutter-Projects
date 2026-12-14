import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game/presentation/providers/game_controller.dart';
import 'sound_player.dart';

/// Game moments that get a sound and a buzz.
enum Cue {
  tap('tap'),
  answer('answer'),
  guess('guess'),
  wrong('wrong'),
  aiWin('ai_win'),
  playerWin('player_win');

  const Cue(this.sound);

  /// File name in assets/sounds/, without the .wav extension.
  final String sound;
}

class FeedbackSettings {
  const FeedbackSettings({this.sound = true, this.haptics = true});
  final bool sound;
  final bool haptics;

  FeedbackSettings copyWith({bool? sound, bool? haptics}) => FeedbackSettings(
    sound: sound ?? this.sound,
    haptics: haptics ?? this.haptics,
  );
}

/// Plays a [Cue] as sound and haptics, honouring the player's settings.
class GameFeedback {
  GameFeedback(this._player, this.settings);

  final SoundPlayer _player;
  final FeedbackSettings settings;

  void call(Cue cue) {
    if (settings.sound) unawaited(_player.play(cue.sound));
    if (settings.haptics) unawaited(_buzz(cue));
  }

  static Future<void> _buzz(Cue cue) async {
    try {
      await _pattern(cue);
    } catch (_) {
      // No vibration motor or platform channel: nothing to do.
    }
  }

  static Future<void> _pattern(Cue cue) async {
    switch (cue) {
      case Cue.tap:
        await HapticFeedback.selectionClick();
      case Cue.answer:
        await HapticFeedback.lightImpact();
      case Cue.guess:
        await HapticFeedback.mediumImpact();
      case Cue.wrong:
        await HapticFeedback.heavyImpact();
        await Future<void>.delayed(const Duration(milliseconds: 220));
        await HapticFeedback.mediumImpact();
      case Cue.aiWin:
        await HapticFeedback.mediumImpact();
        await Future<void>.delayed(const Duration(milliseconds: 130));
        await HapticFeedback.heavyImpact();
      case Cue.playerWin:
        for (var i = 0; i < 3; i++) {
          await HapticFeedback.heavyImpact();
          await Future<void>.delayed(const Duration(milliseconds: 120));
        }
    }
  }
}

/// Plays the sounds. Override with [SilentSoundPlayer] in tests.
final soundPlayerProvider = Provider<SoundPlayer>((ref) {
  final player = AudioplayersSoundPlayer(Cue.values.map((c) => c.sound));
  ref.onDispose(player.dispose);
  return player;
});

final feedbackSettingsProvider =
    AsyncNotifierProvider<FeedbackSettingsController, FeedbackSettings>(
      FeedbackSettingsController.new,
    );

class FeedbackSettingsController extends AsyncNotifier<FeedbackSettings> {
  static const _soundKey = 'sound_enabled';
  static const _hapticsKey = 'haptics_enabled';

  @override
  Future<FeedbackSettings> build() async {
    final database = await ref.watch(databaseReadyProvider.future);
    return FeedbackSettings(
      sound: await database.readMeta(_soundKey) != 'false',
      haptics: await database.readMeta(_hapticsKey) != 'false',
    );
  }

  Future<void> setSound(bool on) =>
      _save(_soundKey, on, (s) => s.copyWith(sound: on));

  Future<void> setHaptics(bool on) =>
      _save(_hapticsKey, on, (s) => s.copyWith(haptics: on));

  Future<void> _save(
    String key,
    bool on,
    FeedbackSettings Function(FeedbackSettings) change,
  ) async {
    state = AsyncData(change(state.value ?? const FeedbackSettings()));
    final database = await ref.read(databaseReadyProvider.future);
    await database.writeMeta(key, '$on');
  }
}

/// The feedback to use right now.
final gameFeedbackProvider = Provider<GameFeedback>(
  (ref) => GameFeedback(
    ref.watch(soundPlayerProvider),
    ref.watch(feedbackSettingsProvider).value ?? const FeedbackSettings(),
  ),
);
