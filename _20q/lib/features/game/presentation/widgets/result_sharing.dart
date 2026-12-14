import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/database/app_database.dart';

/// What a finished game says when shared.
class GameResult {
  const GameResult({required this.aiWon, required this.questions, this.answer});

  final bool aiWon;
  final int questions;

  /// What the player was thinking of, when known.
  final String? answer;

  String shareText(GameStatistics? stats) {
    final buffer = StringBuffer();
    if (aiWon) {
      buffer.write(
        '🤖 20Q read my mind in $questions question'
        '${questions == 1 ? '' : 's'}!',
      );
      if (answer != null) buffer.write(' I was thinking of $answer.');
    } else {
      buffer.write('🏆 I stumped 20Q!');
      buffer.write(
        answer != null
            ? ' It couldn\'t guess $answer.'
            : ' It couldn\'t read my mind.',
      );
    }
    if (stats != null) {
      buffer.write(
        '\nScore: Me ${stats.playerWins} – AI ${stats.aiWins}'
        ' · ${stats.rank.emoji} ${stats.rank.title}',
      );
    }
    buffer.write('\nCan you beat it?');
    return buffer.toString();
  }
}

/// Shares [text] plus a picture of the widget under [cardKey], if it can be
/// captured. [origin] anchors the share sheet on iPad.
Future<void> shareResult({
  required String text,
  GlobalKey? cardKey,
  Rect? origin,
}) async {
  final files = <XFile>[];
  final boundary =
      cardKey?.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary != null) {
    try {
      final image = await boundary.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      if (png != null) {
        files.add(
          XFile.fromData(
            png.buffer.asUint8List(),
            mimeType: 'image/png',
            name: '20q-result.png',
          ),
        );
      }
    } catch (_) {
      // Fall back to sharing text only.
    }
  }
  await SharePlus.instance.share(
    ShareParams(
      text: text,
      files: files.isEmpty ? null : files,
      sharePositionOrigin: origin,
    ),
  );
}

/// The share sheet anchor for the widget that owns [context].
Rect? shareOrigin(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
}
