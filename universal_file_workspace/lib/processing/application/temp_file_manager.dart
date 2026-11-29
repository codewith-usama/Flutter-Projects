import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_failure.dart';
import '../../core/resource_policy/resource_policy.dart';
import '../../file_core/application/output_naming_service.dart';
import 'operation_engine.dart';

final class TempFileManager implements TempLifecycle {
  TempFileManager(
    this._policy, [
    this._naming = const OutputNamingService(),
    this._availableBytes,
  ]);

  final ResourcePolicy _policy;
  final OutputNamingService _naming;
  final Future<int?> Function()? _availableBytes;
  Directory? _root;

  Future<void> ensureCapacity({int estimatedBytes = 0}) async {
    final availableBytes = _availableBytes == null
        ? null
        : await _availableBytes();
    if (availableBytes != null &&
        !_policy.canAllocate(
          freeBytes: availableBytes,
          estimatedBytes: estimatedBytes,
        )) {
      throw const AppFailure(
        FailureCode.insufficientStorage,
        'Not enough free storage is available to complete this operation safely.',
      );
    }
  }

  Future<Directory> get root async {
    final cached = _root;
    if (cached != null) return cached;
    final cache = await getApplicationCacheDirectory();
    final directory = Directory(p.join(cache.path, 'fileworkbench'));
    await directory.create(recursive: true);
    _root = directory;
    return directory;
  }

  Future<void> initialize() async {
    await _cleanupStaleOperations();
    await _cleanupStaleResults();
    await enforceBudget();
  }

  @override
  Future<String> createOperationDirectory(String operationId) async {
    final safeId = _safeSegment(operationId);
    final directory = Directory(
      p.join((await root).path, 'operations', safeId),
    );
    await directory.create(recursive: true);
    return directory.path;
  }

  Future<String> allocateTempPath(
    String operationId,
    String suggestedName,
  ) async {
    await ensureCapacity();
    final directory = await createOperationDirectory(operationId);
    final name = _naming.forOperation(
      suggestedName,
      suffix: 'source',
      extension: _extensionOrBin(suggestedName),
    );
    return _uniquePath(directory, name);
  }

  Future<String> allocateResultPath(
    String operationId,
    String displayName,
  ) async {
    await ensureCapacity();
    final directory = Directory(await createResultDirectory(operationId));
    final safeName = _naming.forOperation(
      displayName,
      suffix: 'result',
      extension: _extensionOrBin(displayName),
    );
    // The caller already supplies a semantic suffix; remove the internal one.
    final normalized = safeName.replaceFirst('_result.', '.');
    return _uniquePath(directory.path, normalized);
  }

  Future<String> createResultDirectory(String operationId) async {
    await ensureCapacity();
    final directory = Directory(
      p.join((await root).path, 'results', _safeSegment(operationId)),
    );
    await directory.create(recursive: true);
    return directory.path;
  }

  @override
  Future<void> cleanupOperation(
    String operationId, {
    Set<String> preserve = const {},
  }) async {
    final operationsRoot = p.join((await root).path, 'operations');
    final directory = Directory(
      p.join(operationsRoot, _safeSegment(operationId)),
    );
    if (!await directory.exists()) return;
    await for (final entity in directory.list(recursive: true)) {
      if (entity is File && !preserve.contains(entity.path)) {
        await entity.delete();
      }
    }
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  Future<void> deleteResult(String path) async {
    final resultsRoot = p.canonicalize(p.join((await root).path, 'results'));
    final canonical = p.canonicalize(path);
    if (!p.isWithin(resultsRoot, canonical)) {
      throw const AppFailure(
        FailureCode.invalidConfiguration,
        'Refusing to delete a file outside managed results.',
      );
    }
    final file = File(canonical);
    if (await file.exists()) await file.delete();
  }

  Future<int> cacheSize() async {
    var total = 0;
    final directory = await root;
    await for (final entity in directory.list(recursive: true)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } on FileSystemException {
          // A concurrently-cleaned cache entry can be ignored.
        }
      }
    }
    return total;
  }

  Future<void> clearAll() async {
    final directory = await root;
    if (await directory.exists()) await directory.delete(recursive: true);
    _root = null;
    await root;
  }

  Future<void> enforceBudget() async {
    if (await cacheSize() <= _policy.maxTempCacheBytes) return;
    final results = Directory(p.join((await root).path, 'results'));
    if (!await results.exists()) return;
    final files = <File>[];
    await for (final entity in results.list(recursive: true)) {
      if (entity is File) {
        files.add(entity);
      }
    }
    files.sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
    for (final file in files) {
      if (await cacheSize() <= _policy.maxTempCacheBytes) break;
      await file.delete();
    }
  }

  Future<void> _cleanupStaleOperations() async {
    final directory = Directory(p.join((await root).path, 'operations'));
    if (!await directory.exists()) return;
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    await for (final entity in directory.list()) {
      if (entity is Directory) {
        final modified = await entity.stat();
        if (modified.modified.isBefore(cutoff)) {
          await entity.delete(recursive: true);
        }
      }
    }
  }

  Future<void> _cleanupStaleResults() async {
    final directory = Directory(p.join((await root).path, 'results'));
    if (!await directory.exists()) return;
    final cutoff = DateTime.now().subtract(_policy.resultCacheRetention);
    await for (final entity in directory.list()) {
      if (entity is Directory) {
        final modified = await entity.stat();
        if (modified.modified.isBefore(cutoff)) {
          await entity.delete(recursive: true);
        }
      }
    }
  }

  String _uniquePath(String directory, String fileName) {
    final stem = p.basenameWithoutExtension(fileName);
    final extension = p.extension(fileName);
    var candidate = p.join(directory, fileName);
    var index = 2;
    while (File(candidate).existsSync()) {
      candidate = p.join(directory, '$stem-$index$extension');
      index++;
    }
    return candidate;
  }

  String _extensionOrBin(String name) {
    final extension = p.extension(name).replaceFirst('.', '').toLowerCase();
    return extension.isEmpty ? 'bin' : extension;
  }

  String _safeSegment(String input) {
    final normalized = input.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    if (normalized.isNotEmpty) {
      return normalized.substring(0, min(64, normalized.length));
    }
    return 'operation';
  }
}
