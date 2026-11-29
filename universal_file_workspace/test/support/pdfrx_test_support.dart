import 'dart:io';

import 'package:pdfrx/pdfrx.dart';

/// Initializes PDFium in Flutter's test runner without depending on stale
/// `.dart_tool/native_assets.yaml` state.
///
/// Flutter places native assets under `build/native_assets/<platform>` for
/// unit tests. pdfium_dart 0.2.5 still looks for the older Dart-native-assets
/// manifest on desktop, so give it the freshly built library explicitly.
Future<void> initializePdfrxForTests() async {
  if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
    final libraryName = switch (Platform.operatingSystem) {
      'macos' => 'libpdfium.dylib',
      'linux' => 'libpdfium.so',
      'windows' => 'pdfium.dll',
      _ => throw UnsupportedError(
        'Unsupported PDFium test platform: ${Platform.operatingSystem}',
      ),
    };
    final library = File(
      '${Directory.current.path}/build/native_assets/'
      '${Platform.operatingSystem}/$libraryName',
    );
    if (!library.existsSync()) {
      throw StateError(
        'Flutter did not build the PDFium test asset at ${library.path}.',
      );
    }
    Pdfrx.pdfiumModulePath = library.path;
  }

  await pdfrxInitialize(tmpPath: Directory.systemTemp.path);
}
