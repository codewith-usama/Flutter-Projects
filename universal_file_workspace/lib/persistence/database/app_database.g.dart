// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RecentFileRowsTable extends RecentFileRows
    with TableInfo<$RecentFileRowsTable, RecentFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentFileRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uriMeta = const VerificationMeta('uri');
  @override
  late final GeneratedColumn<String> uri = GeneratedColumn<String>(
    'uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportedMimeTypeMeta = const VerificationMeta(
    'reportedMimeType',
  );
  @override
  late final GeneratedColumn<String> reportedMimeType = GeneratedColumn<String>(
    'reported_mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detectedKindMeta = const VerificationMeta(
    'detectedKind',
  );
  @override
  late final GeneratedColumn<String> detectedKind = GeneratedColumn<String>(
    'detected_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modifiedAtMillisMeta = const VerificationMeta(
    'modifiedAtMillis',
  );
  @override
  late final GeneratedColumn<int> modifiedAtMillis = GeneratedColumn<int>(
    'modified_at_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _persistedReadMeta = const VerificationMeta(
    'persistedRead',
  );
  @override
  late final GeneratedColumn<bool> persistedRead = GeneratedColumn<bool>(
    'persisted_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("persisted_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _persistedWriteMeta = const VerificationMeta(
    'persistedWrite',
  );
  @override
  late final GeneratedColumn<bool> persistedWrite = GeneratedColumn<bool>(
    'persisted_write',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("persisted_write" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceKindMeta = const VerificationMeta(
    'sourceKind',
  );
  @override
  late final GeneratedColumn<String> sourceKind = GeneratedColumn<String>(
    'source_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerLabelMeta = const VerificationMeta(
    'providerLabel',
  );
  @override
  late final GeneratedColumn<String> providerLabel = GeneratedColumn<String>(
    'provider_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessExpiredMeta = const VerificationMeta(
    'accessExpired',
  );
  @override
  late final GeneratedColumn<bool> accessExpired = GeneratedColumn<bool>(
    'access_expired',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("access_expired" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastOpenedMillisMeta = const VerificationMeta(
    'lastOpenedMillis',
  );
  @override
  late final GeneratedColumn<int> lastOpenedMillis = GeneratedColumn<int>(
    'last_opened_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uri,
    displayName,
    reportedMimeType,
    detectedKind,
    sizeBytes,
    modifiedAtMillis,
    persistedRead,
    persistedWrite,
    sourceKind,
    providerLabel,
    accessExpired,
    lastOpenedMillis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_file_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentFileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('uri')) {
      context.handle(
        _uriMeta,
        uri.isAcceptableOrUnknown(data['uri']!, _uriMeta),
      );
    } else if (isInserting) {
      context.missing(_uriMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('reported_mime_type')) {
      context.handle(
        _reportedMimeTypeMeta,
        reportedMimeType.isAcceptableOrUnknown(
          data['reported_mime_type']!,
          _reportedMimeTypeMeta,
        ),
      );
    }
    if (data.containsKey('detected_kind')) {
      context.handle(
        _detectedKindMeta,
        detectedKind.isAcceptableOrUnknown(
          data['detected_kind']!,
          _detectedKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_detectedKindMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('modified_at_millis')) {
      context.handle(
        _modifiedAtMillisMeta,
        modifiedAtMillis.isAcceptableOrUnknown(
          data['modified_at_millis']!,
          _modifiedAtMillisMeta,
        ),
      );
    }
    if (data.containsKey('persisted_read')) {
      context.handle(
        _persistedReadMeta,
        persistedRead.isAcceptableOrUnknown(
          data['persisted_read']!,
          _persistedReadMeta,
        ),
      );
    }
    if (data.containsKey('persisted_write')) {
      context.handle(
        _persistedWriteMeta,
        persistedWrite.isAcceptableOrUnknown(
          data['persisted_write']!,
          _persistedWriteMeta,
        ),
      );
    }
    if (data.containsKey('source_kind')) {
      context.handle(
        _sourceKindMeta,
        sourceKind.isAcceptableOrUnknown(data['source_kind']!, _sourceKindMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKindMeta);
    }
    if (data.containsKey('provider_label')) {
      context.handle(
        _providerLabelMeta,
        providerLabel.isAcceptableOrUnknown(
          data['provider_label']!,
          _providerLabelMeta,
        ),
      );
    }
    if (data.containsKey('access_expired')) {
      context.handle(
        _accessExpiredMeta,
        accessExpired.isAcceptableOrUnknown(
          data['access_expired']!,
          _accessExpiredMeta,
        ),
      );
    }
    if (data.containsKey('last_opened_millis')) {
      context.handle(
        _lastOpenedMillisMeta,
        lastOpenedMillis.isAcceptableOrUnknown(
          data['last_opened_millis']!,
          _lastOpenedMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastOpenedMillisMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecentFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentFileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      uri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uri'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      reportedMimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reported_mime_type'],
      ),
      detectedKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detected_kind'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      modifiedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at_millis'],
      ),
      persistedRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}persisted_read'],
      )!,
      persistedWrite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}persisted_write'],
      )!,
      sourceKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_kind'],
      )!,
      providerLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_label'],
      ),
      accessExpired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}access_expired'],
      )!,
      lastOpenedMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_opened_millis'],
      )!,
    );
  }

  @override
  $RecentFileRowsTable createAlias(String alias) {
    return $RecentFileRowsTable(attachedDatabase, alias);
  }
}

class RecentFileRow extends DataClass implements Insertable<RecentFileRow> {
  final String id;
  final String uri;
  final String displayName;
  final String? reportedMimeType;
  final String detectedKind;
  final int? sizeBytes;
  final int? modifiedAtMillis;
  final bool persistedRead;
  final bool persistedWrite;
  final String sourceKind;
  final String? providerLabel;
  final bool accessExpired;
  final int lastOpenedMillis;
  const RecentFileRow({
    required this.id,
    required this.uri,
    required this.displayName,
    this.reportedMimeType,
    required this.detectedKind,
    this.sizeBytes,
    this.modifiedAtMillis,
    required this.persistedRead,
    required this.persistedWrite,
    required this.sourceKind,
    this.providerLabel,
    required this.accessExpired,
    required this.lastOpenedMillis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['uri'] = Variable<String>(uri);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || reportedMimeType != null) {
      map['reported_mime_type'] = Variable<String>(reportedMimeType);
    }
    map['detected_kind'] = Variable<String>(detectedKind);
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    if (!nullToAbsent || modifiedAtMillis != null) {
      map['modified_at_millis'] = Variable<int>(modifiedAtMillis);
    }
    map['persisted_read'] = Variable<bool>(persistedRead);
    map['persisted_write'] = Variable<bool>(persistedWrite);
    map['source_kind'] = Variable<String>(sourceKind);
    if (!nullToAbsent || providerLabel != null) {
      map['provider_label'] = Variable<String>(providerLabel);
    }
    map['access_expired'] = Variable<bool>(accessExpired);
    map['last_opened_millis'] = Variable<int>(lastOpenedMillis);
    return map;
  }

  RecentFileRowsCompanion toCompanion(bool nullToAbsent) {
    return RecentFileRowsCompanion(
      id: Value(id),
      uri: Value(uri),
      displayName: Value(displayName),
      reportedMimeType: reportedMimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedMimeType),
      detectedKind: Value(detectedKind),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      modifiedAtMillis: modifiedAtMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedAtMillis),
      persistedRead: Value(persistedRead),
      persistedWrite: Value(persistedWrite),
      sourceKind: Value(sourceKind),
      providerLabel: providerLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(providerLabel),
      accessExpired: Value(accessExpired),
      lastOpenedMillis: Value(lastOpenedMillis),
    );
  }

  factory RecentFileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentFileRow(
      id: serializer.fromJson<String>(json['id']),
      uri: serializer.fromJson<String>(json['uri']),
      displayName: serializer.fromJson<String>(json['displayName']),
      reportedMimeType: serializer.fromJson<String?>(json['reportedMimeType']),
      detectedKind: serializer.fromJson<String>(json['detectedKind']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      modifiedAtMillis: serializer.fromJson<int?>(json['modifiedAtMillis']),
      persistedRead: serializer.fromJson<bool>(json['persistedRead']),
      persistedWrite: serializer.fromJson<bool>(json['persistedWrite']),
      sourceKind: serializer.fromJson<String>(json['sourceKind']),
      providerLabel: serializer.fromJson<String?>(json['providerLabel']),
      accessExpired: serializer.fromJson<bool>(json['accessExpired']),
      lastOpenedMillis: serializer.fromJson<int>(json['lastOpenedMillis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'uri': serializer.toJson<String>(uri),
      'displayName': serializer.toJson<String>(displayName),
      'reportedMimeType': serializer.toJson<String?>(reportedMimeType),
      'detectedKind': serializer.toJson<String>(detectedKind),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'modifiedAtMillis': serializer.toJson<int?>(modifiedAtMillis),
      'persistedRead': serializer.toJson<bool>(persistedRead),
      'persistedWrite': serializer.toJson<bool>(persistedWrite),
      'sourceKind': serializer.toJson<String>(sourceKind),
      'providerLabel': serializer.toJson<String?>(providerLabel),
      'accessExpired': serializer.toJson<bool>(accessExpired),
      'lastOpenedMillis': serializer.toJson<int>(lastOpenedMillis),
    };
  }

  RecentFileRow copyWith({
    String? id,
    String? uri,
    String? displayName,
    Value<String?> reportedMimeType = const Value.absent(),
    String? detectedKind,
    Value<int?> sizeBytes = const Value.absent(),
    Value<int?> modifiedAtMillis = const Value.absent(),
    bool? persistedRead,
    bool? persistedWrite,
    String? sourceKind,
    Value<String?> providerLabel = const Value.absent(),
    bool? accessExpired,
    int? lastOpenedMillis,
  }) => RecentFileRow(
    id: id ?? this.id,
    uri: uri ?? this.uri,
    displayName: displayName ?? this.displayName,
    reportedMimeType: reportedMimeType.present
        ? reportedMimeType.value
        : this.reportedMimeType,
    detectedKind: detectedKind ?? this.detectedKind,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    modifiedAtMillis: modifiedAtMillis.present
        ? modifiedAtMillis.value
        : this.modifiedAtMillis,
    persistedRead: persistedRead ?? this.persistedRead,
    persistedWrite: persistedWrite ?? this.persistedWrite,
    sourceKind: sourceKind ?? this.sourceKind,
    providerLabel: providerLabel.present
        ? providerLabel.value
        : this.providerLabel,
    accessExpired: accessExpired ?? this.accessExpired,
    lastOpenedMillis: lastOpenedMillis ?? this.lastOpenedMillis,
  );
  RecentFileRow copyWithCompanion(RecentFileRowsCompanion data) {
    return RecentFileRow(
      id: data.id.present ? data.id.value : this.id,
      uri: data.uri.present ? data.uri.value : this.uri,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      reportedMimeType: data.reportedMimeType.present
          ? data.reportedMimeType.value
          : this.reportedMimeType,
      detectedKind: data.detectedKind.present
          ? data.detectedKind.value
          : this.detectedKind,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      modifiedAtMillis: data.modifiedAtMillis.present
          ? data.modifiedAtMillis.value
          : this.modifiedAtMillis,
      persistedRead: data.persistedRead.present
          ? data.persistedRead.value
          : this.persistedRead,
      persistedWrite: data.persistedWrite.present
          ? data.persistedWrite.value
          : this.persistedWrite,
      sourceKind: data.sourceKind.present
          ? data.sourceKind.value
          : this.sourceKind,
      providerLabel: data.providerLabel.present
          ? data.providerLabel.value
          : this.providerLabel,
      accessExpired: data.accessExpired.present
          ? data.accessExpired.value
          : this.accessExpired,
      lastOpenedMillis: data.lastOpenedMillis.present
          ? data.lastOpenedMillis.value
          : this.lastOpenedMillis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentFileRow(')
          ..write('id: $id, ')
          ..write('uri: $uri, ')
          ..write('displayName: $displayName, ')
          ..write('reportedMimeType: $reportedMimeType, ')
          ..write('detectedKind: $detectedKind, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('modifiedAtMillis: $modifiedAtMillis, ')
          ..write('persistedRead: $persistedRead, ')
          ..write('persistedWrite: $persistedWrite, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('providerLabel: $providerLabel, ')
          ..write('accessExpired: $accessExpired, ')
          ..write('lastOpenedMillis: $lastOpenedMillis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uri,
    displayName,
    reportedMimeType,
    detectedKind,
    sizeBytes,
    modifiedAtMillis,
    persistedRead,
    persistedWrite,
    sourceKind,
    providerLabel,
    accessExpired,
    lastOpenedMillis,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentFileRow &&
          other.id == this.id &&
          other.uri == this.uri &&
          other.displayName == this.displayName &&
          other.reportedMimeType == this.reportedMimeType &&
          other.detectedKind == this.detectedKind &&
          other.sizeBytes == this.sizeBytes &&
          other.modifiedAtMillis == this.modifiedAtMillis &&
          other.persistedRead == this.persistedRead &&
          other.persistedWrite == this.persistedWrite &&
          other.sourceKind == this.sourceKind &&
          other.providerLabel == this.providerLabel &&
          other.accessExpired == this.accessExpired &&
          other.lastOpenedMillis == this.lastOpenedMillis);
}

class RecentFileRowsCompanion extends UpdateCompanion<RecentFileRow> {
  final Value<String> id;
  final Value<String> uri;
  final Value<String> displayName;
  final Value<String?> reportedMimeType;
  final Value<String> detectedKind;
  final Value<int?> sizeBytes;
  final Value<int?> modifiedAtMillis;
  final Value<bool> persistedRead;
  final Value<bool> persistedWrite;
  final Value<String> sourceKind;
  final Value<String?> providerLabel;
  final Value<bool> accessExpired;
  final Value<int> lastOpenedMillis;
  final Value<int> rowid;
  const RecentFileRowsCompanion({
    this.id = const Value.absent(),
    this.uri = const Value.absent(),
    this.displayName = const Value.absent(),
    this.reportedMimeType = const Value.absent(),
    this.detectedKind = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.modifiedAtMillis = const Value.absent(),
    this.persistedRead = const Value.absent(),
    this.persistedWrite = const Value.absent(),
    this.sourceKind = const Value.absent(),
    this.providerLabel = const Value.absent(),
    this.accessExpired = const Value.absent(),
    this.lastOpenedMillis = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentFileRowsCompanion.insert({
    required String id,
    required String uri,
    required String displayName,
    this.reportedMimeType = const Value.absent(),
    required String detectedKind,
    this.sizeBytes = const Value.absent(),
    this.modifiedAtMillis = const Value.absent(),
    this.persistedRead = const Value.absent(),
    this.persistedWrite = const Value.absent(),
    required String sourceKind,
    this.providerLabel = const Value.absent(),
    this.accessExpired = const Value.absent(),
    required int lastOpenedMillis,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       uri = Value(uri),
       displayName = Value(displayName),
       detectedKind = Value(detectedKind),
       sourceKind = Value(sourceKind),
       lastOpenedMillis = Value(lastOpenedMillis);
  static Insertable<RecentFileRow> custom({
    Expression<String>? id,
    Expression<String>? uri,
    Expression<String>? displayName,
    Expression<String>? reportedMimeType,
    Expression<String>? detectedKind,
    Expression<int>? sizeBytes,
    Expression<int>? modifiedAtMillis,
    Expression<bool>? persistedRead,
    Expression<bool>? persistedWrite,
    Expression<String>? sourceKind,
    Expression<String>? providerLabel,
    Expression<bool>? accessExpired,
    Expression<int>? lastOpenedMillis,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uri != null) 'uri': uri,
      if (displayName != null) 'display_name': displayName,
      if (reportedMimeType != null) 'reported_mime_type': reportedMimeType,
      if (detectedKind != null) 'detected_kind': detectedKind,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (modifiedAtMillis != null) 'modified_at_millis': modifiedAtMillis,
      if (persistedRead != null) 'persisted_read': persistedRead,
      if (persistedWrite != null) 'persisted_write': persistedWrite,
      if (sourceKind != null) 'source_kind': sourceKind,
      if (providerLabel != null) 'provider_label': providerLabel,
      if (accessExpired != null) 'access_expired': accessExpired,
      if (lastOpenedMillis != null) 'last_opened_millis': lastOpenedMillis,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentFileRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? uri,
    Value<String>? displayName,
    Value<String?>? reportedMimeType,
    Value<String>? detectedKind,
    Value<int?>? sizeBytes,
    Value<int?>? modifiedAtMillis,
    Value<bool>? persistedRead,
    Value<bool>? persistedWrite,
    Value<String>? sourceKind,
    Value<String?>? providerLabel,
    Value<bool>? accessExpired,
    Value<int>? lastOpenedMillis,
    Value<int>? rowid,
  }) {
    return RecentFileRowsCompanion(
      id: id ?? this.id,
      uri: uri ?? this.uri,
      displayName: displayName ?? this.displayName,
      reportedMimeType: reportedMimeType ?? this.reportedMimeType,
      detectedKind: detectedKind ?? this.detectedKind,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      modifiedAtMillis: modifiedAtMillis ?? this.modifiedAtMillis,
      persistedRead: persistedRead ?? this.persistedRead,
      persistedWrite: persistedWrite ?? this.persistedWrite,
      sourceKind: sourceKind ?? this.sourceKind,
      providerLabel: providerLabel ?? this.providerLabel,
      accessExpired: accessExpired ?? this.accessExpired,
      lastOpenedMillis: lastOpenedMillis ?? this.lastOpenedMillis,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (uri.present) {
      map['uri'] = Variable<String>(uri.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (reportedMimeType.present) {
      map['reported_mime_type'] = Variable<String>(reportedMimeType.value);
    }
    if (detectedKind.present) {
      map['detected_kind'] = Variable<String>(detectedKind.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (modifiedAtMillis.present) {
      map['modified_at_millis'] = Variable<int>(modifiedAtMillis.value);
    }
    if (persistedRead.present) {
      map['persisted_read'] = Variable<bool>(persistedRead.value);
    }
    if (persistedWrite.present) {
      map['persisted_write'] = Variable<bool>(persistedWrite.value);
    }
    if (sourceKind.present) {
      map['source_kind'] = Variable<String>(sourceKind.value);
    }
    if (providerLabel.present) {
      map['provider_label'] = Variable<String>(providerLabel.value);
    }
    if (accessExpired.present) {
      map['access_expired'] = Variable<bool>(accessExpired.value);
    }
    if (lastOpenedMillis.present) {
      map['last_opened_millis'] = Variable<int>(lastOpenedMillis.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentFileRowsCompanion(')
          ..write('id: $id, ')
          ..write('uri: $uri, ')
          ..write('displayName: $displayName, ')
          ..write('reportedMimeType: $reportedMimeType, ')
          ..write('detectedKind: $detectedKind, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('modifiedAtMillis: $modifiedAtMillis, ')
          ..write('persistedRead: $persistedRead, ')
          ..write('persistedWrite: $persistedWrite, ')
          ..write('sourceKind: $sourceKind, ')
          ..write('providerLabel: $providerLabel, ')
          ..write('accessExpired: $accessExpired, ')
          ..write('lastOpenedMillis: $lastOpenedMillis, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OperationRecordRowsTable extends OperationRecordRows
    with TableInfo<$OperationRecordRowsTable, OperationRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OperationRecordRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMillisMeta = const VerificationMeta(
    'startedAtMillis',
  );
  @override
  late final GeneratedColumn<int> startedAtMillis = GeneratedColumn<int>(
    'started_at_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMillisMeta = const VerificationMeta(
    'completedAtMillis',
  );
  @override
  late final GeneratedColumn<int> completedAtMillis = GeneratedColumn<int>(
    'completed_at_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputCountMeta = const VerificationMeta(
    'inputCount',
  );
  @override
  late final GeneratedColumn<int> inputCount = GeneratedColumn<int>(
    'input_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outputCountMeta = const VerificationMeta(
    'outputCount',
  );
  @override
  late final GeneratedColumn<int> outputCount = GeneratedColumn<int>(
    'output_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _formatSummaryMeta = const VerificationMeta(
    'formatSummary',
  );
  @override
  late final GeneratedColumn<String> formatSummary = GeneratedColumn<String>(
    'format_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMillisMeta = const VerificationMeta(
    'durationMillis',
  );
  @override
  late final GeneratedColumn<int> durationMillis = GeneratedColumn<int>(
    'duration_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorCategoryMeta = const VerificationMeta(
    'errorCategory',
  );
  @override
  late final GeneratedColumn<String> errorCategory = GeneratedColumn<String>(
    'error_category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    startedAtMillis,
    completedAtMillis,
    status,
    inputCount,
    outputCount,
    formatSummary,
    durationMillis,
    errorCategory,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operation_record_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<OperationRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('started_at_millis')) {
      context.handle(
        _startedAtMillisMeta,
        startedAtMillis.isAcceptableOrUnknown(
          data['started_at_millis']!,
          _startedAtMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtMillisMeta);
    }
    if (data.containsKey('completed_at_millis')) {
      context.handle(
        _completedAtMillisMeta,
        completedAtMillis.isAcceptableOrUnknown(
          data['completed_at_millis']!,
          _completedAtMillisMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('input_count')) {
      context.handle(
        _inputCountMeta,
        inputCount.isAcceptableOrUnknown(data['input_count']!, _inputCountMeta),
      );
    } else if (isInserting) {
      context.missing(_inputCountMeta);
    }
    if (data.containsKey('output_count')) {
      context.handle(
        _outputCountMeta,
        outputCount.isAcceptableOrUnknown(
          data['output_count']!,
          _outputCountMeta,
        ),
      );
    }
    if (data.containsKey('format_summary')) {
      context.handle(
        _formatSummaryMeta,
        formatSummary.isAcceptableOrUnknown(
          data['format_summary']!,
          _formatSummaryMeta,
        ),
      );
    }
    if (data.containsKey('duration_millis')) {
      context.handle(
        _durationMillisMeta,
        durationMillis.isAcceptableOrUnknown(
          data['duration_millis']!,
          _durationMillisMeta,
        ),
      );
    }
    if (data.containsKey('error_category')) {
      context.handle(
        _errorCategoryMeta,
        errorCategory.isAcceptableOrUnknown(
          data['error_category']!,
          _errorCategoryMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OperationRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OperationRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      startedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_millis'],
      )!,
      completedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_millis'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      inputCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}input_count'],
      )!,
      outputCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}output_count'],
      )!,
      formatSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format_summary'],
      ),
      durationMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_millis'],
      ),
      errorCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_category'],
      ),
    );
  }

  @override
  $OperationRecordRowsTable createAlias(String alias) {
    return $OperationRecordRowsTable(attachedDatabase, alias);
  }
}

class OperationRecordRow extends DataClass
    implements Insertable<OperationRecordRow> {
  final String id;
  final String kind;
  final int startedAtMillis;
  final int? completedAtMillis;
  final String status;
  final int inputCount;
  final int outputCount;
  final String? formatSummary;
  final int? durationMillis;
  final String? errorCategory;
  const OperationRecordRow({
    required this.id,
    required this.kind,
    required this.startedAtMillis,
    this.completedAtMillis,
    required this.status,
    required this.inputCount,
    required this.outputCount,
    this.formatSummary,
    this.durationMillis,
    this.errorCategory,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['started_at_millis'] = Variable<int>(startedAtMillis);
    if (!nullToAbsent || completedAtMillis != null) {
      map['completed_at_millis'] = Variable<int>(completedAtMillis);
    }
    map['status'] = Variable<String>(status);
    map['input_count'] = Variable<int>(inputCount);
    map['output_count'] = Variable<int>(outputCount);
    if (!nullToAbsent || formatSummary != null) {
      map['format_summary'] = Variable<String>(formatSummary);
    }
    if (!nullToAbsent || durationMillis != null) {
      map['duration_millis'] = Variable<int>(durationMillis);
    }
    if (!nullToAbsent || errorCategory != null) {
      map['error_category'] = Variable<String>(errorCategory);
    }
    return map;
  }

  OperationRecordRowsCompanion toCompanion(bool nullToAbsent) {
    return OperationRecordRowsCompanion(
      id: Value(id),
      kind: Value(kind),
      startedAtMillis: Value(startedAtMillis),
      completedAtMillis: completedAtMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtMillis),
      status: Value(status),
      inputCount: Value(inputCount),
      outputCount: Value(outputCount),
      formatSummary: formatSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(formatSummary),
      durationMillis: durationMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMillis),
      errorCategory: errorCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCategory),
    );
  }

  factory OperationRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OperationRecordRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      startedAtMillis: serializer.fromJson<int>(json['startedAtMillis']),
      completedAtMillis: serializer.fromJson<int?>(json['completedAtMillis']),
      status: serializer.fromJson<String>(json['status']),
      inputCount: serializer.fromJson<int>(json['inputCount']),
      outputCount: serializer.fromJson<int>(json['outputCount']),
      formatSummary: serializer.fromJson<String?>(json['formatSummary']),
      durationMillis: serializer.fromJson<int?>(json['durationMillis']),
      errorCategory: serializer.fromJson<String?>(json['errorCategory']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'startedAtMillis': serializer.toJson<int>(startedAtMillis),
      'completedAtMillis': serializer.toJson<int?>(completedAtMillis),
      'status': serializer.toJson<String>(status),
      'inputCount': serializer.toJson<int>(inputCount),
      'outputCount': serializer.toJson<int>(outputCount),
      'formatSummary': serializer.toJson<String?>(formatSummary),
      'durationMillis': serializer.toJson<int?>(durationMillis),
      'errorCategory': serializer.toJson<String?>(errorCategory),
    };
  }

  OperationRecordRow copyWith({
    String? id,
    String? kind,
    int? startedAtMillis,
    Value<int?> completedAtMillis = const Value.absent(),
    String? status,
    int? inputCount,
    int? outputCount,
    Value<String?> formatSummary = const Value.absent(),
    Value<int?> durationMillis = const Value.absent(),
    Value<String?> errorCategory = const Value.absent(),
  }) => OperationRecordRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    startedAtMillis: startedAtMillis ?? this.startedAtMillis,
    completedAtMillis: completedAtMillis.present
        ? completedAtMillis.value
        : this.completedAtMillis,
    status: status ?? this.status,
    inputCount: inputCount ?? this.inputCount,
    outputCount: outputCount ?? this.outputCount,
    formatSummary: formatSummary.present
        ? formatSummary.value
        : this.formatSummary,
    durationMillis: durationMillis.present
        ? durationMillis.value
        : this.durationMillis,
    errorCategory: errorCategory.present
        ? errorCategory.value
        : this.errorCategory,
  );
  OperationRecordRow copyWithCompanion(OperationRecordRowsCompanion data) {
    return OperationRecordRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      startedAtMillis: data.startedAtMillis.present
          ? data.startedAtMillis.value
          : this.startedAtMillis,
      completedAtMillis: data.completedAtMillis.present
          ? data.completedAtMillis.value
          : this.completedAtMillis,
      status: data.status.present ? data.status.value : this.status,
      inputCount: data.inputCount.present
          ? data.inputCount.value
          : this.inputCount,
      outputCount: data.outputCount.present
          ? data.outputCount.value
          : this.outputCount,
      formatSummary: data.formatSummary.present
          ? data.formatSummary.value
          : this.formatSummary,
      durationMillis: data.durationMillis.present
          ? data.durationMillis.value
          : this.durationMillis,
      errorCategory: data.errorCategory.present
          ? data.errorCategory.value
          : this.errorCategory,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OperationRecordRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('startedAtMillis: $startedAtMillis, ')
          ..write('completedAtMillis: $completedAtMillis, ')
          ..write('status: $status, ')
          ..write('inputCount: $inputCount, ')
          ..write('outputCount: $outputCount, ')
          ..write('formatSummary: $formatSummary, ')
          ..write('durationMillis: $durationMillis, ')
          ..write('errorCategory: $errorCategory')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    startedAtMillis,
    completedAtMillis,
    status,
    inputCount,
    outputCount,
    formatSummary,
    durationMillis,
    errorCategory,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OperationRecordRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.startedAtMillis == this.startedAtMillis &&
          other.completedAtMillis == this.completedAtMillis &&
          other.status == this.status &&
          other.inputCount == this.inputCount &&
          other.outputCount == this.outputCount &&
          other.formatSummary == this.formatSummary &&
          other.durationMillis == this.durationMillis &&
          other.errorCategory == this.errorCategory);
}

class OperationRecordRowsCompanion extends UpdateCompanion<OperationRecordRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<int> startedAtMillis;
  final Value<int?> completedAtMillis;
  final Value<String> status;
  final Value<int> inputCount;
  final Value<int> outputCount;
  final Value<String?> formatSummary;
  final Value<int?> durationMillis;
  final Value<String?> errorCategory;
  final Value<int> rowid;
  const OperationRecordRowsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.startedAtMillis = const Value.absent(),
    this.completedAtMillis = const Value.absent(),
    this.status = const Value.absent(),
    this.inputCount = const Value.absent(),
    this.outputCount = const Value.absent(),
    this.formatSummary = const Value.absent(),
    this.durationMillis = const Value.absent(),
    this.errorCategory = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OperationRecordRowsCompanion.insert({
    required String id,
    required String kind,
    required int startedAtMillis,
    this.completedAtMillis = const Value.absent(),
    required String status,
    required int inputCount,
    this.outputCount = const Value.absent(),
    this.formatSummary = const Value.absent(),
    this.durationMillis = const Value.absent(),
    this.errorCategory = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       startedAtMillis = Value(startedAtMillis),
       status = Value(status),
       inputCount = Value(inputCount);
  static Insertable<OperationRecordRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<int>? startedAtMillis,
    Expression<int>? completedAtMillis,
    Expression<String>? status,
    Expression<int>? inputCount,
    Expression<int>? outputCount,
    Expression<String>? formatSummary,
    Expression<int>? durationMillis,
    Expression<String>? errorCategory,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (startedAtMillis != null) 'started_at_millis': startedAtMillis,
      if (completedAtMillis != null) 'completed_at_millis': completedAtMillis,
      if (status != null) 'status': status,
      if (inputCount != null) 'input_count': inputCount,
      if (outputCount != null) 'output_count': outputCount,
      if (formatSummary != null) 'format_summary': formatSummary,
      if (durationMillis != null) 'duration_millis': durationMillis,
      if (errorCategory != null) 'error_category': errorCategory,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OperationRecordRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<int>? startedAtMillis,
    Value<int?>? completedAtMillis,
    Value<String>? status,
    Value<int>? inputCount,
    Value<int>? outputCount,
    Value<String?>? formatSummary,
    Value<int?>? durationMillis,
    Value<String?>? errorCategory,
    Value<int>? rowid,
  }) {
    return OperationRecordRowsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      startedAtMillis: startedAtMillis ?? this.startedAtMillis,
      completedAtMillis: completedAtMillis ?? this.completedAtMillis,
      status: status ?? this.status,
      inputCount: inputCount ?? this.inputCount,
      outputCount: outputCount ?? this.outputCount,
      formatSummary: formatSummary ?? this.formatSummary,
      durationMillis: durationMillis ?? this.durationMillis,
      errorCategory: errorCategory ?? this.errorCategory,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (startedAtMillis.present) {
      map['started_at_millis'] = Variable<int>(startedAtMillis.value);
    }
    if (completedAtMillis.present) {
      map['completed_at_millis'] = Variable<int>(completedAtMillis.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (inputCount.present) {
      map['input_count'] = Variable<int>(inputCount.value);
    }
    if (outputCount.present) {
      map['output_count'] = Variable<int>(outputCount.value);
    }
    if (formatSummary.present) {
      map['format_summary'] = Variable<String>(formatSummary.value);
    }
    if (durationMillis.present) {
      map['duration_millis'] = Variable<int>(durationMillis.value);
    }
    if (errorCategory.present) {
      map['error_category'] = Variable<String>(errorCategory.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationRecordRowsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('startedAtMillis: $startedAtMillis, ')
          ..write('completedAtMillis: $completedAtMillis, ')
          ..write('status: $status, ')
          ..write('inputCount: $inputCount, ')
          ..write('outputCount: $outputCount, ')
          ..write('formatSummary: $formatSummary, ')
          ..write('durationMillis: $durationMillis, ')
          ..write('errorCategory: $errorCategory, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OperationOutputRowsTable extends OperationOutputRows
    with TableInfo<$OperationOutputRowsTable, OperationOutputRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OperationOutputRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES operation_record_rows (id)',
    ),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _managedPathMeta = const VerificationMeta(
    'managedPath',
  );
  @override
  late final GeneratedColumn<String> managedPath = GeneratedColumn<String>(
    'managed_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _destinationUriMeta = const VerificationMeta(
    'destinationUri',
  );
  @override
  late final GeneratedColumn<String> destinationUri = GeneratedColumn<String>(
    'destination_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMillisMeta = const VerificationMeta(
    'createdAtMillis',
  );
  @override
  late final GeneratedColumn<int> createdAtMillis = GeneratedColumn<int>(
    'created_at_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operationId,
    displayName,
    mimeType,
    managedPath,
    destinationUri,
    createdAtMillis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'operation_output_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<OperationOutputRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('managed_path')) {
      context.handle(
        _managedPathMeta,
        managedPath.isAcceptableOrUnknown(
          data['managed_path']!,
          _managedPathMeta,
        ),
      );
    }
    if (data.containsKey('destination_uri')) {
      context.handle(
        _destinationUriMeta,
        destinationUri.isAcceptableOrUnknown(
          data['destination_uri']!,
          _destinationUriMeta,
        ),
      );
    }
    if (data.containsKey('created_at_millis')) {
      context.handle(
        _createdAtMillisMeta,
        createdAtMillis.isAcceptableOrUnknown(
          data['created_at_millis']!,
          _createdAtMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMillisMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OperationOutputRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OperationOutputRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      managedPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}managed_path'],
      ),
      destinationUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_uri'],
      ),
      createdAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_millis'],
      )!,
    );
  }

  @override
  $OperationOutputRowsTable createAlias(String alias) {
    return $OperationOutputRowsTable(attachedDatabase, alias);
  }
}

class OperationOutputRow extends DataClass
    implements Insertable<OperationOutputRow> {
  final String id;
  final String operationId;
  final String displayName;
  final String mimeType;
  final String? managedPath;
  final String? destinationUri;
  final int createdAtMillis;
  const OperationOutputRow({
    required this.id,
    required this.operationId,
    required this.displayName,
    required this.mimeType,
    this.managedPath,
    this.destinationUri,
    required this.createdAtMillis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['display_name'] = Variable<String>(displayName);
    map['mime_type'] = Variable<String>(mimeType);
    if (!nullToAbsent || managedPath != null) {
      map['managed_path'] = Variable<String>(managedPath);
    }
    if (!nullToAbsent || destinationUri != null) {
      map['destination_uri'] = Variable<String>(destinationUri);
    }
    map['created_at_millis'] = Variable<int>(createdAtMillis);
    return map;
  }

  OperationOutputRowsCompanion toCompanion(bool nullToAbsent) {
    return OperationOutputRowsCompanion(
      id: Value(id),
      operationId: Value(operationId),
      displayName: Value(displayName),
      mimeType: Value(mimeType),
      managedPath: managedPath == null && nullToAbsent
          ? const Value.absent()
          : Value(managedPath),
      destinationUri: destinationUri == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationUri),
      createdAtMillis: Value(createdAtMillis),
    );
  }

  factory OperationOutputRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OperationOutputRow(
      id: serializer.fromJson<String>(json['id']),
      operationId: serializer.fromJson<String>(json['operationId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      managedPath: serializer.fromJson<String?>(json['managedPath']),
      destinationUri: serializer.fromJson<String?>(json['destinationUri']),
      createdAtMillis: serializer.fromJson<int>(json['createdAtMillis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'operationId': serializer.toJson<String>(operationId),
      'displayName': serializer.toJson<String>(displayName),
      'mimeType': serializer.toJson<String>(mimeType),
      'managedPath': serializer.toJson<String?>(managedPath),
      'destinationUri': serializer.toJson<String?>(destinationUri),
      'createdAtMillis': serializer.toJson<int>(createdAtMillis),
    };
  }

  OperationOutputRow copyWith({
    String? id,
    String? operationId,
    String? displayName,
    String? mimeType,
    Value<String?> managedPath = const Value.absent(),
    Value<String?> destinationUri = const Value.absent(),
    int? createdAtMillis,
  }) => OperationOutputRow(
    id: id ?? this.id,
    operationId: operationId ?? this.operationId,
    displayName: displayName ?? this.displayName,
    mimeType: mimeType ?? this.mimeType,
    managedPath: managedPath.present ? managedPath.value : this.managedPath,
    destinationUri: destinationUri.present
        ? destinationUri.value
        : this.destinationUri,
    createdAtMillis: createdAtMillis ?? this.createdAtMillis,
  );
  OperationOutputRow copyWithCompanion(OperationOutputRowsCompanion data) {
    return OperationOutputRow(
      id: data.id.present ? data.id.value : this.id,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      managedPath: data.managedPath.present
          ? data.managedPath.value
          : this.managedPath,
      destinationUri: data.destinationUri.present
          ? data.destinationUri.value
          : this.destinationUri,
      createdAtMillis: data.createdAtMillis.present
          ? data.createdAtMillis.value
          : this.createdAtMillis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OperationOutputRow(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('displayName: $displayName, ')
          ..write('mimeType: $mimeType, ')
          ..write('managedPath: $managedPath, ')
          ..write('destinationUri: $destinationUri, ')
          ..write('createdAtMillis: $createdAtMillis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    operationId,
    displayName,
    mimeType,
    managedPath,
    destinationUri,
    createdAtMillis,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OperationOutputRow &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.displayName == this.displayName &&
          other.mimeType == this.mimeType &&
          other.managedPath == this.managedPath &&
          other.destinationUri == this.destinationUri &&
          other.createdAtMillis == this.createdAtMillis);
}

class OperationOutputRowsCompanion extends UpdateCompanion<OperationOutputRow> {
  final Value<String> id;
  final Value<String> operationId;
  final Value<String> displayName;
  final Value<String> mimeType;
  final Value<String?> managedPath;
  final Value<String?> destinationUri;
  final Value<int> createdAtMillis;
  final Value<int> rowid;
  const OperationOutputRowsCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.managedPath = const Value.absent(),
    this.destinationUri = const Value.absent(),
    this.createdAtMillis = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OperationOutputRowsCompanion.insert({
    required String id,
    required String operationId,
    required String displayName,
    required String mimeType,
    this.managedPath = const Value.absent(),
    this.destinationUri = const Value.absent(),
    required int createdAtMillis,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       operationId = Value(operationId),
       displayName = Value(displayName),
       mimeType = Value(mimeType),
       createdAtMillis = Value(createdAtMillis);
  static Insertable<OperationOutputRow> custom({
    Expression<String>? id,
    Expression<String>? operationId,
    Expression<String>? displayName,
    Expression<String>? mimeType,
    Expression<String>? managedPath,
    Expression<String>? destinationUri,
    Expression<int>? createdAtMillis,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (displayName != null) 'display_name': displayName,
      if (mimeType != null) 'mime_type': mimeType,
      if (managedPath != null) 'managed_path': managedPath,
      if (destinationUri != null) 'destination_uri': destinationUri,
      if (createdAtMillis != null) 'created_at_millis': createdAtMillis,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OperationOutputRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? operationId,
    Value<String>? displayName,
    Value<String>? mimeType,
    Value<String?>? managedPath,
    Value<String?>? destinationUri,
    Value<int>? createdAtMillis,
    Value<int>? rowid,
  }) {
    return OperationOutputRowsCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      displayName: displayName ?? this.displayName,
      mimeType: mimeType ?? this.mimeType,
      managedPath: managedPath ?? this.managedPath,
      destinationUri: destinationUri ?? this.destinationUri,
      createdAtMillis: createdAtMillis ?? this.createdAtMillis,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (managedPath.present) {
      map['managed_path'] = Variable<String>(managedPath.value);
    }
    if (destinationUri.present) {
      map['destination_uri'] = Variable<String>(destinationUri.value);
    }
    if (createdAtMillis.present) {
      map['created_at_millis'] = Variable<int>(createdAtMillis.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OperationOutputRowsCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('displayName: $displayName, ')
          ..write('mimeType: $mimeType, ')
          ..write('managedPath: $managedPath, ')
          ..write('destinationUri: $destinationUri, ')
          ..write('createdAtMillis: $createdAtMillis, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RecentFileRowsTable recentFileRows = $RecentFileRowsTable(this);
  late final $OperationRecordRowsTable operationRecordRows =
      $OperationRecordRowsTable(this);
  late final $OperationOutputRowsTable operationOutputRows =
      $OperationOutputRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    recentFileRows,
    operationRecordRows,
    operationOutputRows,
  ];
}

typedef $$RecentFileRowsTableCreateCompanionBuilder =
    RecentFileRowsCompanion Function({
      required String id,
      required String uri,
      required String displayName,
      Value<String?> reportedMimeType,
      required String detectedKind,
      Value<int?> sizeBytes,
      Value<int?> modifiedAtMillis,
      Value<bool> persistedRead,
      Value<bool> persistedWrite,
      required String sourceKind,
      Value<String?> providerLabel,
      Value<bool> accessExpired,
      required int lastOpenedMillis,
      Value<int> rowid,
    });
typedef $$RecentFileRowsTableUpdateCompanionBuilder =
    RecentFileRowsCompanion Function({
      Value<String> id,
      Value<String> uri,
      Value<String> displayName,
      Value<String?> reportedMimeType,
      Value<String> detectedKind,
      Value<int?> sizeBytes,
      Value<int?> modifiedAtMillis,
      Value<bool> persistedRead,
      Value<bool> persistedWrite,
      Value<String> sourceKind,
      Value<String?> providerLabel,
      Value<bool> accessExpired,
      Value<int> lastOpenedMillis,
      Value<int> rowid,
    });

class $$RecentFileRowsTableFilterComposer
    extends Composer<_$AppDatabase, $RecentFileRowsTable> {
  $$RecentFileRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportedMimeType => $composableBuilder(
    column: $table.reportedMimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detectedKind => $composableBuilder(
    column: $table.detectedKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAtMillis => $composableBuilder(
    column: $table.modifiedAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get persistedRead => $composableBuilder(
    column: $table.persistedRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get persistedWrite => $composableBuilder(
    column: $table.persistedWrite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerLabel => $composableBuilder(
    column: $table.providerLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get accessExpired => $composableBuilder(
    column: $table.accessExpired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastOpenedMillis => $composableBuilder(
    column: $table.lastOpenedMillis,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentFileRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecentFileRowsTable> {
  $$RecentFileRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportedMimeType => $composableBuilder(
    column: $table.reportedMimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectedKind => $composableBuilder(
    column: $table.detectedKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAtMillis => $composableBuilder(
    column: $table.modifiedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get persistedRead => $composableBuilder(
    column: $table.persistedRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get persistedWrite => $composableBuilder(
    column: $table.persistedWrite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerLabel => $composableBuilder(
    column: $table.providerLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get accessExpired => $composableBuilder(
    column: $table.accessExpired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastOpenedMillis => $composableBuilder(
    column: $table.lastOpenedMillis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentFileRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecentFileRowsTable> {
  $$RecentFileRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uri =>
      $composableBuilder(column: $table.uri, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reportedMimeType => $composableBuilder(
    column: $table.reportedMimeType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detectedKind => $composableBuilder(
    column: $table.detectedKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get modifiedAtMillis => $composableBuilder(
    column: $table.modifiedAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get persistedRead => $composableBuilder(
    column: $table.persistedRead,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get persistedWrite => $composableBuilder(
    column: $table.persistedWrite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceKind => $composableBuilder(
    column: $table.sourceKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerLabel => $composableBuilder(
    column: $table.providerLabel,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get accessExpired => $composableBuilder(
    column: $table.accessExpired,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastOpenedMillis => $composableBuilder(
    column: $table.lastOpenedMillis,
    builder: (column) => column,
  );
}

class $$RecentFileRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecentFileRowsTable,
          RecentFileRow,
          $$RecentFileRowsTableFilterComposer,
          $$RecentFileRowsTableOrderingComposer,
          $$RecentFileRowsTableAnnotationComposer,
          $$RecentFileRowsTableCreateCompanionBuilder,
          $$RecentFileRowsTableUpdateCompanionBuilder,
          (
            RecentFileRow,
            BaseReferences<_$AppDatabase, $RecentFileRowsTable, RecentFileRow>,
          ),
          RecentFileRow,
          PrefetchHooks Function()
        > {
  $$RecentFileRowsTableTableManager(
    _$AppDatabase db,
    $RecentFileRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentFileRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentFileRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentFileRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> uri = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> reportedMimeType = const Value.absent(),
                Value<String> detectedKind = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<int?> modifiedAtMillis = const Value.absent(),
                Value<bool> persistedRead = const Value.absent(),
                Value<bool> persistedWrite = const Value.absent(),
                Value<String> sourceKind = const Value.absent(),
                Value<String?> providerLabel = const Value.absent(),
                Value<bool> accessExpired = const Value.absent(),
                Value<int> lastOpenedMillis = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentFileRowsCompanion(
                id: id,
                uri: uri,
                displayName: displayName,
                reportedMimeType: reportedMimeType,
                detectedKind: detectedKind,
                sizeBytes: sizeBytes,
                modifiedAtMillis: modifiedAtMillis,
                persistedRead: persistedRead,
                persistedWrite: persistedWrite,
                sourceKind: sourceKind,
                providerLabel: providerLabel,
                accessExpired: accessExpired,
                lastOpenedMillis: lastOpenedMillis,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String uri,
                required String displayName,
                Value<String?> reportedMimeType = const Value.absent(),
                required String detectedKind,
                Value<int?> sizeBytes = const Value.absent(),
                Value<int?> modifiedAtMillis = const Value.absent(),
                Value<bool> persistedRead = const Value.absent(),
                Value<bool> persistedWrite = const Value.absent(),
                required String sourceKind,
                Value<String?> providerLabel = const Value.absent(),
                Value<bool> accessExpired = const Value.absent(),
                required int lastOpenedMillis,
                Value<int> rowid = const Value.absent(),
              }) => RecentFileRowsCompanion.insert(
                id: id,
                uri: uri,
                displayName: displayName,
                reportedMimeType: reportedMimeType,
                detectedKind: detectedKind,
                sizeBytes: sizeBytes,
                modifiedAtMillis: modifiedAtMillis,
                persistedRead: persistedRead,
                persistedWrite: persistedWrite,
                sourceKind: sourceKind,
                providerLabel: providerLabel,
                accessExpired: accessExpired,
                lastOpenedMillis: lastOpenedMillis,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentFileRowsTable, RecentFileRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RecentFileRowsTable,
                    RecentFileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentFileRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecentFileRowsTable,
      RecentFileRow,
      $$RecentFileRowsTableFilterComposer,
      $$RecentFileRowsTableOrderingComposer,
      $$RecentFileRowsTableAnnotationComposer,
      $$RecentFileRowsTableCreateCompanionBuilder,
      $$RecentFileRowsTableUpdateCompanionBuilder,
      (
        RecentFileRow,
        BaseReferences<_$AppDatabase, $RecentFileRowsTable, RecentFileRow>,
      ),
      RecentFileRow,
      PrefetchHooks Function()
    >;
typedef $$OperationRecordRowsTableCreateCompanionBuilder =
    OperationRecordRowsCompanion Function({
      required String id,
      required String kind,
      required int startedAtMillis,
      Value<int?> completedAtMillis,
      required String status,
      required int inputCount,
      Value<int> outputCount,
      Value<String?> formatSummary,
      Value<int?> durationMillis,
      Value<String?> errorCategory,
      Value<int> rowid,
    });
typedef $$OperationRecordRowsTableUpdateCompanionBuilder =
    OperationRecordRowsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<int> startedAtMillis,
      Value<int?> completedAtMillis,
      Value<String> status,
      Value<int> inputCount,
      Value<int> outputCount,
      Value<String?> formatSummary,
      Value<int?> durationMillis,
      Value<String?> errorCategory,
      Value<int> rowid,
    });

final class $$OperationRecordRowsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $OperationRecordRowsTable,
          OperationRecordRow
        > {
  $$OperationRecordRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $OperationOutputRowsTable,
    List<OperationOutputRow>
  >
  _operationOutputRowsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.operationOutputRows,
        aliasName:
            'operation_record_rows__id__operation_output_rows__operation_id',
      );

  $$OperationOutputRowsTableProcessedTableManager get operationOutputRowsRefs {
    final manager = $$OperationOutputRowsTableTableManager(
      $_db,
      $_db.operationOutputRows,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _operationOutputRowsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OperationRecordRowsTableFilterComposer
    extends Composer<_$AppDatabase, $OperationRecordRowsTable> {
  $$OperationRecordRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtMillis => $composableBuilder(
    column: $table.startedAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMillis => $composableBuilder(
    column: $table.completedAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inputCount => $composableBuilder(
    column: $table.inputCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outputCount => $composableBuilder(
    column: $table.outputCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formatSummary => $composableBuilder(
    column: $table.formatSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMillis => $composableBuilder(
    column: $table.durationMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> operationOutputRowsRefs(
    Expression<bool> Function($$OperationOutputRowsTableFilterComposer f) f,
  ) {
    final $$OperationOutputRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.operationOutputRows,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OperationOutputRowsTableFilterComposer(
            $db: $db,
            $table: $db.operationOutputRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OperationRecordRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $OperationRecordRowsTable> {
  $$OperationRecordRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtMillis => $composableBuilder(
    column: $table.startedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMillis => $composableBuilder(
    column: $table.completedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inputCount => $composableBuilder(
    column: $table.inputCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outputCount => $composableBuilder(
    column: $table.outputCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formatSummary => $composableBuilder(
    column: $table.formatSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMillis => $composableBuilder(
    column: $table.durationMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OperationRecordRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OperationRecordRowsTable> {
  $$OperationRecordRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get startedAtMillis => $composableBuilder(
    column: $table.startedAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtMillis => $composableBuilder(
    column: $table.completedAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get inputCount => $composableBuilder(
    column: $table.inputCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outputCount => $composableBuilder(
    column: $table.outputCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formatSummary => $composableBuilder(
    column: $table.formatSummary,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMillis => $composableBuilder(
    column: $table.durationMillis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => column,
  );

  Expression<T> operationOutputRowsRefs<T extends Object>(
    Expression<T> Function($$OperationOutputRowsTableAnnotationComposer a) f,
  ) {
    final $$OperationOutputRowsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.operationOutputRows,
          getReferencedColumn: (t) => t.operationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OperationOutputRowsTableAnnotationComposer(
                $db: $db,
                $table: $db.operationOutputRows,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$OperationRecordRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OperationRecordRowsTable,
          OperationRecordRow,
          $$OperationRecordRowsTableFilterComposer,
          $$OperationRecordRowsTableOrderingComposer,
          $$OperationRecordRowsTableAnnotationComposer,
          $$OperationRecordRowsTableCreateCompanionBuilder,
          $$OperationRecordRowsTableUpdateCompanionBuilder,
          (OperationRecordRow, $$OperationRecordRowsTableReferences),
          OperationRecordRow,
          PrefetchHooks Function({bool operationOutputRowsRefs})
        > {
  $$OperationRecordRowsTableTableManager(
    _$AppDatabase db,
    $OperationRecordRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OperationRecordRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OperationRecordRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OperationRecordRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> startedAtMillis = const Value.absent(),
                Value<int?> completedAtMillis = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> inputCount = const Value.absent(),
                Value<int> outputCount = const Value.absent(),
                Value<String?> formatSummary = const Value.absent(),
                Value<int?> durationMillis = const Value.absent(),
                Value<String?> errorCategory = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationRecordRowsCompanion(
                id: id,
                kind: kind,
                startedAtMillis: startedAtMillis,
                completedAtMillis: completedAtMillis,
                status: status,
                inputCount: inputCount,
                outputCount: outputCount,
                formatSummary: formatSummary,
                durationMillis: durationMillis,
                errorCategory: errorCategory,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required int startedAtMillis,
                Value<int?> completedAtMillis = const Value.absent(),
                required String status,
                required int inputCount,
                Value<int> outputCount = const Value.absent(),
                Value<String?> formatSummary = const Value.absent(),
                Value<int?> durationMillis = const Value.absent(),
                Value<String?> errorCategory = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationRecordRowsCompanion.insert(
                id: id,
                kind: kind,
                startedAtMillis: startedAtMillis,
                completedAtMillis: completedAtMillis,
                status: status,
                inputCount: inputCount,
                outputCount: outputCount,
                formatSummary: formatSummary,
                durationMillis: durationMillis,
                errorCategory: errorCategory,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OperationRecordRowsTable, OperationRecordRow>(
                    table,
                  ),
                  $$OperationRecordRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationOutputRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (operationOutputRowsRefs) db.operationOutputRows,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (operationOutputRowsRefs)
                    await $_getPrefetchedData<
                      OperationRecordRow,
                      $OperationRecordRowsTable,
                      OperationOutputRow
                    >(
                      currentTable: table,
                      referencedTable: $$OperationRecordRowsTableReferences
                          ._operationOutputRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$OperationRecordRowsTableReferences(
                            db,
                            table,
                            p0,
                          ).operationOutputRowsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.operationId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OperationRecordRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OperationRecordRowsTable,
      OperationRecordRow,
      $$OperationRecordRowsTableFilterComposer,
      $$OperationRecordRowsTableOrderingComposer,
      $$OperationRecordRowsTableAnnotationComposer,
      $$OperationRecordRowsTableCreateCompanionBuilder,
      $$OperationRecordRowsTableUpdateCompanionBuilder,
      (OperationRecordRow, $$OperationRecordRowsTableReferences),
      OperationRecordRow,
      PrefetchHooks Function({bool operationOutputRowsRefs})
    >;
typedef $$OperationOutputRowsTableCreateCompanionBuilder =
    OperationOutputRowsCompanion Function({
      required String id,
      required String operationId,
      required String displayName,
      required String mimeType,
      Value<String?> managedPath,
      Value<String?> destinationUri,
      required int createdAtMillis,
      Value<int> rowid,
    });
typedef $$OperationOutputRowsTableUpdateCompanionBuilder =
    OperationOutputRowsCompanion Function({
      Value<String> id,
      Value<String> operationId,
      Value<String> displayName,
      Value<String> mimeType,
      Value<String?> managedPath,
      Value<String?> destinationUri,
      Value<int> createdAtMillis,
      Value<int> rowid,
    });

final class $$OperationOutputRowsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $OperationOutputRowsTable,
          OperationOutputRow
        > {
  $$OperationOutputRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OperationRecordRowsTable _operationIdTable(_$AppDatabase db) =>
      db.operationRecordRows.createAlias(
        'operation_output_rows__operation_id__operation_record_rows__id',
      );

  $$OperationRecordRowsTableProcessedTableManager get operationId {
    final $_column = $_itemColumn<String>('operation_id')!;

    final manager = $$OperationRecordRowsTableTableManager(
      $_db,
      $_db.operationRecordRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_operationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OperationOutputRowsTableFilterComposer
    extends Composer<_$AppDatabase, $OperationOutputRowsTable> {
  $$OperationOutputRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get managedPath => $composableBuilder(
    column: $table.managedPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationUri => $composableBuilder(
    column: $table.destinationUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMillis => $composableBuilder(
    column: $table.createdAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  $$OperationRecordRowsTableFilterComposer get operationId {
    final $$OperationRecordRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.operationRecordRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OperationRecordRowsTableFilterComposer(
            $db: $db,
            $table: $db.operationRecordRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OperationOutputRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $OperationOutputRowsTable> {
  $$OperationOutputRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get managedPath => $composableBuilder(
    column: $table.managedPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationUri => $composableBuilder(
    column: $table.destinationUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMillis => $composableBuilder(
    column: $table.createdAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  $$OperationRecordRowsTableOrderingComposer get operationId {
    final $$OperationRecordRowsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.operationId,
          referencedTable: $db.operationRecordRows,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OperationRecordRowsTableOrderingComposer(
                $db: $db,
                $table: $db.operationRecordRows,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$OperationOutputRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OperationOutputRowsTable> {
  $$OperationOutputRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get managedPath => $composableBuilder(
    column: $table.managedPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get destinationUri => $composableBuilder(
    column: $table.destinationUri,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMillis => $composableBuilder(
    column: $table.createdAtMillis,
    builder: (column) => column,
  );

  $$OperationRecordRowsTableAnnotationComposer get operationId {
    final $$OperationRecordRowsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.operationId,
          referencedTable: $db.operationRecordRows,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OperationRecordRowsTableAnnotationComposer(
                $db: $db,
                $table: $db.operationRecordRows,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$OperationOutputRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OperationOutputRowsTable,
          OperationOutputRow,
          $$OperationOutputRowsTableFilterComposer,
          $$OperationOutputRowsTableOrderingComposer,
          $$OperationOutputRowsTableAnnotationComposer,
          $$OperationOutputRowsTableCreateCompanionBuilder,
          $$OperationOutputRowsTableUpdateCompanionBuilder,
          (OperationOutputRow, $$OperationOutputRowsTableReferences),
          OperationOutputRow,
          PrefetchHooks Function({bool operationId})
        > {
  $$OperationOutputRowsTableTableManager(
    _$AppDatabase db,
    $OperationOutputRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OperationOutputRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OperationOutputRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OperationOutputRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String?> managedPath = const Value.absent(),
                Value<String?> destinationUri = const Value.absent(),
                Value<int> createdAtMillis = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OperationOutputRowsCompanion(
                id: id,
                operationId: operationId,
                displayName: displayName,
                mimeType: mimeType,
                managedPath: managedPath,
                destinationUri: destinationUri,
                createdAtMillis: createdAtMillis,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String operationId,
                required String displayName,
                required String mimeType,
                Value<String?> managedPath = const Value.absent(),
                Value<String?> destinationUri = const Value.absent(),
                required int createdAtMillis,
                Value<int> rowid = const Value.absent(),
              }) => OperationOutputRowsCompanion.insert(
                id: id,
                operationId: operationId,
                displayName: displayName,
                mimeType: mimeType,
                managedPath: managedPath,
                destinationUri: destinationUri,
                createdAtMillis: createdAtMillis,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OperationOutputRowsTable, OperationOutputRow>(
                    table,
                  ),
                  $$OperationOutputRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (operationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.operationId,
                                referencedTable:
                                    $$OperationOutputRowsTableReferences
                                        ._operationIdTable(db),
                                referencedColumn:
                                    $$OperationOutputRowsTableReferences
                                        ._operationIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OperationOutputRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OperationOutputRowsTable,
      OperationOutputRow,
      $$OperationOutputRowsTableFilterComposer,
      $$OperationOutputRowsTableOrderingComposer,
      $$OperationOutputRowsTableAnnotationComposer,
      $$OperationOutputRowsTableCreateCompanionBuilder,
      $$OperationOutputRowsTableUpdateCompanionBuilder,
      (OperationOutputRow, $$OperationOutputRowsTableReferences),
      OperationOutputRow,
      PrefetchHooks Function({bool operationId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RecentFileRowsTableTableManager get recentFileRows =>
      $$RecentFileRowsTableTableManager(_db, _db.recentFileRows);
  $$OperationRecordRowsTableTableManager get operationRecordRows =>
      $$OperationRecordRowsTableTableManager(_db, _db.operationRecordRows);
  $$OperationOutputRowsTableTableManager get operationOutputRows =>
      $$OperationOutputRowsTableTableManager(_db, _db.operationOutputRows);
}
