import 'dart:async';

import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_gemma_litertlm/flutter_gemma_litertlm.dart';

import '../domain/local_llm.dart';

/// [LocalLlm] backed by flutter_gemma's LiteRT-LM engine.
///
/// The model is downloaded once on request (no Hugging Face token needed)
/// and then runs fully offline. Calls are serialised because the engine has
/// a single session slot.
class GemmaLocalLlm implements LocalLlm {
  static const modelName = 'LFM2.5 1.2B Instruct';
  static const approximateSize = '740 MB';
  static const fileName = 'LFM2.5-1.2B-Instruct_int4.litertlm';
  static const url =
      'https://huggingface.co/litert-community/LFM2.5-1.2B-Instruct/'
      'resolve/main/$fileName';

  Future<void>? _initialized;
  InferenceModel? _model;
  Future<void> _queue = Future.value();

  Future<void> _init() => _initialized ??= FlutterGemma.initialize(
    inferenceEngines: [LiteRtLmEngine()],
  );

  InferenceInstallationBuilder _builder() => FlutterGemma.installModel(
    modelType: ModelType.general,
    fileType: ModelFileType.litertlm,
  ).fromNetwork(url, foreground: true);

  @override
  Future<bool> isInstalled() async {
    try {
      await _init();
      return await FlutterGemma.isModelInstalled(fileName);
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<double> install() {
    final progress = StreamController<double>();
    () async {
      try {
        await _init();
        await _builder()
            .withProgress((percent) => progress.add(percent / 100))
            .install();
      } catch (error, stack) {
        progress.addError(error, stack);
      } finally {
        await progress.close();
      }
    }();
    return progress.stream;
  }

  @override
  Future<void> uninstall() => _serial(() async {
    await _model?.close();
    _model = null;
    await _init();
    if (await FlutterGemma.isModelInstalled(fileName)) {
      await FlutterGemma.uninstallModel(fileName);
    }
  });

  @override
  Future<String> generate(String prompt) => _serial(() async {
    final model = _model ??= await _load();
    final session = await model.createSession(
      temperature: 0.6,
      topK: 20,
      maxOutputTokens: 256,
    );
    try {
      await session.addQueryChunk(Message(text: prompt, isUser: true));
      return await session.getResponse();
    } finally {
      await session.close();
    }
  });

  Future<InferenceModel> _load() async {
    await _init();
    // Already on disk, so this only marks it as the active model.
    await _builder().install();
    return FlutterGemma.getActiveModel(maxTokens: 1024);
  }

  /// Runs [task] after every earlier call has finished.
  Future<T> _serial<T>(Future<T> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }
}
