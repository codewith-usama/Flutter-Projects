import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart';

import '../../core/errors/app_failure.dart';
import '../../processing/application/cancellation.dart';
import '../../processing/domain/operation_models.dart';

enum TextEncodingKind { utf8, utf8Bom, utf16LittleEndian, utf16BigEndian }

enum TextPageSize { a4, letter }

enum TextPageOrientation { portrait, landscape }

final class DecodedText {
  const DecodedText({required this.text, required this.encoding});

  final String text;
  final TextEncodingKind encoding;
}

final class TextCounts {
  const TextCounts({
    required this.lines,
    required this.words,
    required this.characters,
  });

  final int lines;
  final int words;
  final int characters;
}

final class TextToPdfConfig {
  const TextToPdfConfig({
    this.pageSize = TextPageSize.a4,
    this.orientation = TextPageOrientation.portrait,
    this.fontSize = 11,
    this.margin = 36,
    this.title,
  });

  final TextPageSize pageSize;
  final TextPageOrientation orientation;
  final double fontSize;
  final double margin;
  final String? title;

  void validate() {
    if (fontSize < 8 || fontSize > 28 || margin < 0 || margin > 144) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Text PDF settings are outside the supported range.',
      );
    }
  }
}

final class TextCodecService {
  const TextCodecService();

  DecodedText decode(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xef &&
        bytes[1] == 0xbb &&
        bytes[2] == 0xbf) {
      return DecodedText(
        text: _utf8(bytes.sublist(3)),
        encoding: TextEncodingKind.utf8Bom,
      );
    }
    if (bytes.length >= 2 && bytes[0] == 0xff && bytes[1] == 0xfe) {
      return DecodedText(
        text: _utf16(bytes.sublist(2), littleEndian: true),
        encoding: TextEncodingKind.utf16LittleEndian,
      );
    }
    if (bytes.length >= 2 && bytes[0] == 0xfe && bytes[1] == 0xff) {
      return DecodedText(
        text: _utf16(bytes.sublist(2), littleEndian: false),
        encoding: TextEncodingKind.utf16BigEndian,
      );
    }
    return DecodedText(text: _utf8(bytes), encoding: TextEncodingKind.utf8);
  }

  Uint8List encode(String text, TextEncodingKind encoding) {
    switch (encoding) {
      case TextEncodingKind.utf8:
        return Uint8List.fromList(utf8.encode(text));
      case TextEncodingKind.utf8Bom:
        return Uint8List.fromList([0xef, 0xbb, 0xbf, ...utf8.encode(text)]);
      case TextEncodingKind.utf16LittleEndian:
        return _encodeUtf16(text, littleEndian: true, bom: [0xff, 0xfe]);
      case TextEncodingKind.utf16BigEndian:
        return _encodeUtf16(text, littleEndian: false, bom: [0xfe, 0xff]);
    }
  }

  String _utf8(List<int> bytes) {
    try {
      return utf8.decode(bytes, allowMalformed: false);
    } on FormatException catch (error) {
      throw AppFailure(
        FailureCode.unsupportedFormat,
        'This text encoding is not supported. The original bytes were not changed.',
        cause: error,
      );
    }
  }

  String _utf16(Uint8List bytes, {required bool littleEndian}) {
    if (bytes.length.isOdd) {
      throw const AppFailure(
        FailureCode.unsupportedFormat,
        'The UTF-16 file has an incomplete code unit.',
      );
    }
    final units = <int>[];
    for (var index = 0; index < bytes.length; index += 2) {
      units.add(
        littleEndian
            ? bytes[index] | (bytes[index + 1] << 8)
            : (bytes[index] << 8) | bytes[index + 1],
      );
    }
    try {
      return String.fromCharCodes(units);
    } on ArgumentError catch (error) {
      throw AppFailure(
        FailureCode.unsupportedFormat,
        'The UTF-16 file contains invalid text.',
        cause: error,
      );
    }
  }

  Uint8List _encodeUtf16(
    String text, {
    required bool littleEndian,
    required List<int> bom,
  }) {
    final output = BytesBuilder()..add(bom);
    for (final unit in text.codeUnits) {
      output.add(
        littleEndian
            ? [unit & 0xff, (unit >> 8) & 0xff]
            : [(unit >> 8) & 0xff, unit & 0xff],
      );
    }
    return output.takeBytes();
  }
}

final class TextAnalysis {
  const TextAnalysis();

  TextCounts count(String text) => TextCounts(
    lines: text.isEmpty ? 0 : '\n'.allMatches(text).length + 1,
    words: RegExp(r'\S+').allMatches(text).length,
    characters: text.runes.length,
  );

  List<int> find(String text, String query, {bool caseSensitive = false}) {
    if (query.isEmpty) return const [];
    final haystack = caseSensitive ? text : text.toLowerCase();
    final needle = caseSensitive ? query : query.toLowerCase();
    final results = <int>[];
    var offset = 0;
    while (true) {
      final match = haystack.indexOf(needle, offset);
      if (match < 0) return results;
      results.add(match);
      offset = match + max(1, needle.length);
    }
  }
}

final class TextEngine {
  const TextEngine([this._codec = const TextCodecService()]);

  final TextCodecService _codec;

  Future<DecodedText> read(String path) async {
    try {
      return _codec.decode(await File(path).readAsBytes());
    } on FileSystemException catch (error) {
      throw AppFailure(
        FailureCode.fileNotFound,
        'The text file could not be read.',
        cause: error,
      );
    }
  }

  Future<int> save({
    required String path,
    required String text,
    TextEncodingKind encoding = TextEncodingKind.utf8,
  }) async {
    final bytes = _codec.encode(text, encoding);
    final file = File(path)..createSync(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
    return file.length();
  }

  Future<int> merge({
    required List<String> inputPaths,
    required String outputPath,
    required String separator,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) async {
    if (inputPaths.length < 2 || separator.length > 100) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Select at least two files and a short separator.',
      );
    }
    final parts = <String>[];
    for (var index = 0; index < inputPaths.length; index++) {
      cancellationToken.throwIfCancelled();
      parts.add((await read(inputPaths[index])).text);
      onProgress(
        OperationProgress(
          stage: 'readText',
          message: 'Reading text files…',
          completedUnits: index + 1,
          totalUnits: inputPaths.length,
        ),
      );
    }
    cancellationToken.throwIfCancelled();
    return save(path: outputPath, text: parts.join(separator));
  }

  Future<int> toPdf({
    required String text,
    required String outputPath,
    required TextToPdfConfig config,
    required CancellationToken cancellationToken,
    required void Function(OperationProgress progress) onProgress,
  }) async {
    config.validate();
    if (text.runes.any((rune) => !_isSupportedPdfRune(rune))) {
      throw const AppFailure(
        FailureCode.unsupportedFormat,
        'Text-to-PDF supports Latin, Greek, and Cyrillic scripts in Phase 1. Save the text instead to preserve other scripts.',
      );
    }
    cancellationToken.throwIfCancelled();
    onProgress(
      const OperationProgress(stage: 'layout', message: 'Laying out pages…'),
    );
    try {
      final regularData = await rootBundle.load(
        'assets/fonts/NotoSans-Regular.ttf',
      );
      final boldData = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
      final regularBytes = Uint8List.sublistView(regularData);
      final boldBytes = Uint8List.sublistView(boldData);
      final size = await Isolate.run(
        () =>
            _textToPdfWorker(text, outputPath, config, regularBytes, boldBytes),
      );
      if (cancellationToken.isCancelled) {
        final output = File(outputPath);
        if (await output.exists()) await output.delete();
        cancellationToken.throwIfCancelled();
      }
      onProgress(
        const OperationProgress(stage: 'complete', message: 'PDF ready'),
      );
      return size;
    } catch (error) {
      if (error is AppFailure) rethrow;
      throw AppFailure(
        FailureCode.encodeFailure,
        'The text PDF could not be created.',
        cause: error,
      );
    }
  }
}

Future<int> _textToPdfWorker(
  String text,
  String outputPath,
  TextToPdfConfig config,
  Uint8List regularBytes,
  Uint8List boldBytes,
) async {
  var format = switch (config.pageSize) {
    TextPageSize.a4 => PdfPageFormat.a4,
    TextPageSize.letter => PdfPageFormat.letter,
  };
  if (config.orientation == TextPageOrientation.landscape) {
    format = format.landscape;
  }
  final regularFont = pw.Font.ttf(ByteData.sublistView(regularBytes));
  final boldFont = pw.Font.ttf(ByteData.sublistView(boldBytes));
  final document = pw.Document();
  document.addPage(
    pw.MultiPage(
      pageFormat: format,
      margin: pw.EdgeInsets.all(config.margin),
      maxPages: 500,
      theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
      build: (_) => [
        if (config.title?.trim().isNotEmpty == true) ...[
          pw.Text(
            config.title!.trim(),
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: config.fontSize + 4,
            ),
          ),
          pw.SizedBox(height: 12),
        ],
        pw.Text(
          text,
          style: pw.TextStyle(fontSize: config.fontSize, lineSpacing: 2),
        ),
      ],
    ),
  );
  final output = File(outputPath)..createSync(recursive: true);
  await output.writeAsBytes(await document.save(), flush: true);
  return output.lengthSync();
}

bool _isSupportedPdfRune(int rune) =>
    rune == 0x09 ||
    rune == 0x0a ||
    rune == 0x0d ||
    rune >= 0x20 && rune <= 0x052f ||
    rune >= 0x1e00 && rune <= 0x1eff ||
    rune >= 0x2000 && rune <= 0x206f ||
    rune >= 0x20a0 && rune <= 0x20cf;
