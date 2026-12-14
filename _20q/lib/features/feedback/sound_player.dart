import 'package:audioplayers/audioplayers.dart';

/// Plays short sound effects by name.
abstract interface class SoundPlayer {
  Future<void> play(String name);
  Future<void> dispose();
}

/// Plays nothing: for tests and when audio is unavailable.
class SilentSoundPlayer implements SoundPlayer {
  const SilentSoundPlayer();
  @override
  Future<void> play(String name) async {}
  @override
  Future<void> dispose() async {}
}

/// Plays `assets/sounds/<name>.wav` with one low-latency player per sound, so
/// effects can overlap. Respects the phone's silent switch.
class AudioplayersSoundPlayer implements SoundPlayer {
  AudioplayersSoundPlayer(Iterable<String> names) {
    for (final name in names) {
      _players[name] = AudioPlayer(playerId: 'sfx_$name');
    }
  }

  final _players = <String, AudioPlayer>{};
  Future<void>? _setup;

  Future<void> _prepare() => _setup ??= () async {
    await AudioPlayer.global.setAudioContext(
      AudioContextConfig(
        respectSilence: true,
        focus: AudioContextConfigFocus.mixWithOthers,
      ).build(),
    );
    for (final entry in _players.entries) {
      await entry.value.setPlayerMode(PlayerMode.lowLatency);
      await entry.value.setReleaseMode(ReleaseMode.stop);
      await entry.value.setSource(AssetSource('sounds/${entry.key}.wav'));
    }
  }();

  @override
  Future<void> play(String name) async {
    try {
      await _prepare();
      final player = _players[name];
      if (player == null) return;
      await player.stop();
      await player.resume();
    } catch (_) {
      // Sound is a nicety; never let it break the game.
    }
  }

  @override
  Future<void> dispose() async {
    for (final player in _players.values) {
      await player.dispose();
    }
  }
}
