import 'dart:async';

import 'package:_20q/features/ai/domain/local_llm.dart';

/// A [LocalLlm] that answers from a function and records its prompts.
class FakeLlm implements LocalLlm {
  FakeLlm(this.reply, {this.installed = true});

  /// Not installed and never asked anything.
  FakeLlm.absent() : reply = _unused, installed = false;

  final FutureOr<String> Function(String prompt) reply;
  bool installed;
  final prompts = <String>[];

  static String _unused(String _) => throw StateError('not installed');

  @override
  Future<String> generate(String prompt) async {
    prompts.add(prompt);
    return reply(prompt);
  }

  @override
  Future<bool> isInstalled() async => installed;

  @override
  Stream<double> install() async* {
    yield 0.5;
    installed = true;
    yield 1;
  }

  @override
  Future<void> uninstall() async => installed = false;
}
