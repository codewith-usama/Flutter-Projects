import 'package:flutter/services.dart';

abstract interface class ShareService {
  Future<void> shareText({required String title, required String text});
}

final class PlatformShareService implements ShareService {
  const PlatformShareService();

  static const _channel = MethodChannel('dev.splitmate/share');

  @override
  Future<void> shareText({required String title, required String text}) {
    return _channel.invokeMethod<void>('shareText', {
      'title': title,
      'text': text,
    });
  }
}
