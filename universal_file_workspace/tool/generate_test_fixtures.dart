import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/widgets.dart' as pw;

Future<void> main() async {
  final output = Directory('test/fixtures')..createSync(recursive: true);

  Future<void> writePdf(String name, int pages, String label) async {
    final document = pw.Document();
    for (var page = 1; page <= pages; page++) {
      document.addPage(
        pw.Page(build: (_) => pw.Center(child: pw.Text('$label page $page'))),
      );
    }
    await File('${output.path}/$name').writeAsBytes(await document.save());
  }

  await writePdf('tiny.pdf', 1, 'Tiny');
  await writePdf('multipage.pdf', 3, 'Multipage');
  File(
    '${output.path}/corrupt.pdf',
  ).writeAsBytesSync(ascii.encode('%PDF-broken'));

  final photo = img.Image(width: 24, height: 16);
  for (var y = 0; y < photo.height; y++) {
    for (var x = 0; x < photo.width; x++) {
      photo.setPixelRgba(x, y, x * 10, y * 14, 140, 255);
    }
  }
  File('${output.path}/photo.jpg').writeAsBytesSync(img.encodeJpg(photo));
  File('${output.path}/photo.webp').writeAsBytesSync(img.encodeWebP(photo));

  final alpha = img.Image(width: 16, height: 16, numChannels: 4);
  for (var y = 0; y < alpha.height; y++) {
    for (var x = 0; x < alpha.width; x++) {
      alpha.setPixelRgba(x, y, 30, 110, 220, (x + y) * 8);
    }
  }
  File('${output.path}/alpha.png').writeAsBytesSync(img.encodePng(alpha));
  File(
    '${output.path}/malformed.png',
  ).writeAsBytesSync([0x89, 0x50, 0x4e, 0x47]);

  File('${output.path}/utf8.txt').writeAsStringSync('one two\nthree café\n');
  File(
    '${output.path}/utf8_bom.txt',
  ).writeAsBytesSync([0xef, 0xbb, 0xbf, ...utf8.encode('BOM text')]);
  File(
    '${output.path}/utf16le.txt',
  ).writeAsBytesSync(Uint8List.fromList([0xff, 0xfe, 0x41, 0x00, 0xa9, 0x03]));
  File(
    '${output.path}/unsupported_encoding.bin',
  ).writeAsBytesSync([0x81, 0x8d, 0x90, 0x9d]);
}
