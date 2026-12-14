import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/presentation/providers/game_controller.dart';
import '../data/gemma_local_llm.dart';
import '../domain/local_llm.dart';

/// The on-device model. Override in tests with a fake.
final localLlmProvider = Provider<LocalLlm>((ref) => GemmaLocalLlm());

class AiState {
  const AiState({
    this.enabled = false,
    this.installed = false,
    this.progress,
    this.error,
  });

  /// The player turned AI features on.
  final bool enabled;

  /// The model file is on the device.
  final bool installed;

  /// Download progress 0-1 while downloading, otherwise null.
  final double? progress;
  final String? error;

  bool get active => enabled && installed;
  bool get downloading => progress != null;

  AiState copyWith({
    bool? enabled,
    bool? installed,
    double? progress,
    bool clearProgress = false,
    String? error,
  }) => AiState(
    enabled: enabled ?? this.enabled,
    installed: installed ?? this.installed,
    progress: clearProgress ? null : (progress ?? this.progress),
    error: error,
  );
}

final aiControllerProvider = AsyncNotifierProvider<AiController, AiState>(
  AiController.new,
);

/// The model to use right now, or null when AI is off or not installed.
final activeLlmProvider = Provider<LocalLlm?>((ref) {
  final ai = ref.watch(aiControllerProvider).value;
  return ai != null && ai.active ? ref.watch(localLlmProvider) : null;
});

class AiController extends AsyncNotifier<AiState> {
  static const _enabledKey = 'ai_enabled';

  @override
  Future<AiState> build() async {
    final database = await ref.watch(databaseReadyProvider.future);
    final llm = ref.watch(localLlmProvider);
    final installed = await llm.isInstalled();
    final enabled = await database.readMeta(_enabledKey) == 'true';
    return AiState(enabled: enabled && installed, installed: installed);
  }

  Future<void> download() async {
    final current = await future;
    if (current.downloading) return;
    state = AsyncData(current.copyWith(progress: 0));
    try {
      await for (final progress in ref.read(localLlmProvider).install()) {
        state = AsyncData(state.value!.copyWith(progress: progress));
      }
      state = AsyncData(
        state.value!.copyWith(installed: true, clearProgress: true),
      );
      await setEnabled(true);
    } catch (error) {
      state = AsyncData(
        state.value!.copyWith(
          clearProgress: true,
          error: 'Download failed: $error',
        ),
      );
    }
  }

  Future<void> setEnabled(bool enabled) async {
    final current = await future;
    final database = await ref.read(databaseReadyProvider.future);
    await database.writeMeta(_enabledKey, '$enabled');
    state = AsyncData(current.copyWith(enabled: enabled));
  }

  Future<void> remove() async {
    await future;
    await ref.read(localLlmProvider).uninstall();
    await setEnabled(false);
    state = AsyncData(state.value!.copyWith(installed: false));
  }
}
