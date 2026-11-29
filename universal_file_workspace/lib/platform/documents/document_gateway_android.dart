import 'dart:async';

import 'package:flutter/services.dart';

import '../../core/errors/app_failure.dart';
import 'document_gateway.dart';

final class AndroidDocumentGateway implements DocumentGateway {
  AndroidDocumentGateway({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_channelName) {
    _channel.setMethodCallHandler(_handlePlatformCall);
  }

  static const _channelName = 'dev.fileworkbench.local/documents';
  final MethodChannel _channel;
  final StreamController<CopyProgress> _progress =
      StreamController<CopyProgress>.broadcast();

  @override
  Stream<CopyProgress> get copyProgress => _progress.stream;

  @override
  Future<int?> availableCacheBytes() async =>
      (await _invoke<num>('availableCacheBytes'))?.toInt();

  Future<void> _handlePlatformCall(MethodCall call) async {
    if (call.method != 'copyProgress') return;
    final arguments = call.arguments;
    if (arguments is! Map<Object?, Object?>) return;
    final operationId = arguments['operationId'];
    final bytesCopied = arguments['bytesCopied'];
    if (operationId is String && operationId.isNotEmpty && bytesCopied is num) {
      _progress.add(
        CopyProgress(
          operationId: operationId,
          bytesCopied: bytesCopied.toInt(),
        ),
      );
    }
  }

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_progress.close());
  }

  @override
  Future<List<DocumentMetadata>> pickDocuments({
    required bool allowMultiple,
    List<String> mimeTypes = const ['*/*'],
  }) async {
    final result = await _invoke<List<Object?>>('pickDocuments', {
      'allowMultiple': allowMultiple,
      'mimeTypes': mimeTypes,
    });
    if (result == null) return [];
    return result
        .whereType<Map<Object?, Object?>>()
        .map(_metadataFromMap)
        .toList(growable: false);
  }

  @override
  Future<DocumentMetadata?> createDocument({
    required String suggestedName,
    required String mimeType,
  }) async {
    final result = await _invoke<Map<Object?, Object?>>('createDocument', {
      'suggestedName': suggestedName,
      'mimeType': mimeType,
    });
    return result == null ? null : _metadataFromMap(result);
  }

  @override
  Future<DocumentMetadata> queryMetadata(String uri) async {
    final result = await _invoke<Map<Object?, Object?>>('queryMetadata', {
      'uri': uri,
    });
    if (result == null) {
      throw const AppFailure(
        FailureCode.fileNotFound,
        'The selected file is no longer available.',
      );
    }
    return _metadataFromMap(result);
  }

  @override
  Future<Uint8List> readHeader(String uri, {int maxBytes = 65536}) async {
    final result = await _invoke<Uint8List>('readHeader', {
      'uri': uri,
      'maxBytes': maxBytes.clamp(1, 65536),
    });
    return result ?? Uint8List(0);
  }

  @override
  Future<bool> persistPermission(String uri, {bool write = false}) async =>
      await _invoke<bool>('persistPermission', {'uri': uri, 'write': write}) ??
      false;

  @override
  Future<bool> verifyAccess(String uri, {bool write = false}) async =>
      await _invoke<bool>('verifyAccess', {'uri': uri, 'write': write}) ??
      false;

  @override
  Future<void> releasePermission(String uri) =>
      _invoke<void>('releasePermission', {'uri': uri});

  @override
  Future<void> copyUriToTemp({
    required String uri,
    required String targetPath,
    required String operationId,
  }) => _invoke<void>('copyUriToTemp', {
    'uri': uri,
    'targetPath': targetPath,
    'operationId': operationId,
  });

  @override
  Future<void> copyTempToUri({
    required String sourcePath,
    required String destinationUri,
    required String operationId,
  }) => _invoke<void>('copyTempToUri', {
    'sourcePath': sourcePath,
    'destinationUri': destinationUri,
    'operationId': operationId,
  });

  @override
  Future<void> cancelCopy(String operationId) =>
      _invoke<void>('cancelCopy', {'operationId': operationId});

  Future<T?> _invoke<T>(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw AppFailure(
        _failureCode(error.code),
        error.message ?? 'Android could not complete the file request.',
        cause: error,
      );
    }
  }

  FailureCode _failureCode(String code) => switch (code) {
    'permission_revoked' => FailureCode.permissionRevoked,
    'file_not_found' => FailureCode.fileNotFound,
    'cancelled' => FailureCode.operationCancelled,
    'invalid_argument' => FailureCode.invalidConfiguration,
    'destination_write' => FailureCode.destinationWriteFailure,
    _ => FailureCode.platformFailure,
  };

  DocumentMetadata _metadataFromMap(Map<Object?, Object?> map) {
    final uri = map['uri'];
    final name = map['displayName'];
    if (uri is! String || uri.isEmpty || name is! String || name.isEmpty) {
      throw const AppFailure(
        FailureCode.platformFailure,
        'Android returned invalid document metadata.',
      );
    }
    final modifiedMillis = map['modifiedAtMillis'];
    return DocumentMetadata(
      uri: uri,
      displayName: name,
      mimeType: map['mimeType'] as String?,
      sizeBytes: (map['sizeBytes'] as num?)?.toInt(),
      modifiedAt: modifiedMillis is num
          ? DateTime.fromMillisecondsSinceEpoch(modifiedMillis.toInt())
          : null,
      persistedRead: map['persistedRead'] == true,
      persistedWrite: map['persistedWrite'] == true,
      canRead: map['canRead'] != false,
      canWrite: map['canWrite'] == true,
      providerLabel: map['providerLabel'] as String?,
    );
  }
}
