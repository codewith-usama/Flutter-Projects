// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DiagnosticSessionsTable extends DiagnosticSessions
    with TableInfo<$DiagnosticSessionsTable, DiagnosticSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiagnosticSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transportMeta = const VerificationMeta(
    'transport',
  );
  @override
  late final GeneratedColumn<String> transport = GeneratedColumn<String>(
    'transport',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _networkChangedMeta = const VerificationMeta(
    'networkChanged',
  );
  @override
  late final GeneratedColumn<bool> networkChanged = GeneratedColumn<bool>(
    'network_changed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("network_changed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    transport,
    summary,
    networkChanged,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diagnostic_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiagnosticSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('transport')) {
      context.handle(
        _transportMeta,
        transport.isAcceptableOrUnknown(data['transport']!, _transportMeta),
      );
    } else if (isInserting) {
      context.missing(_transportMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('network_changed')) {
      context.handle(
        _networkChangedMeta,
        networkChanged.isAcceptableOrUnknown(
          data['network_changed']!,
          _networkChangedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiagnosticSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiagnosticSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      transport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transport'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      networkChanged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}network_changed'],
      )!,
    );
  }

  @override
  $DiagnosticSessionsTable createAlias(String alias) {
    return $DiagnosticSessionsTable(attachedDatabase, alias);
  }
}

class DiagnosticSession extends DataClass
    implements Insertable<DiagnosticSession> {
  final int id;
  final DateTime startedAt;
  final String transport;
  final String summary;
  final bool networkChanged;
  const DiagnosticSession({
    required this.id,
    required this.startedAt,
    required this.transport,
    required this.summary,
    required this.networkChanged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['transport'] = Variable<String>(transport);
    map['summary'] = Variable<String>(summary);
    map['network_changed'] = Variable<bool>(networkChanged);
    return map;
  }

  DiagnosticSessionsCompanion toCompanion(bool nullToAbsent) {
    return DiagnosticSessionsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      transport: Value(transport),
      summary: Value(summary),
      networkChanged: Value(networkChanged),
    );
  }

  factory DiagnosticSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiagnosticSession(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      transport: serializer.fromJson<String>(json['transport']),
      summary: serializer.fromJson<String>(json['summary']),
      networkChanged: serializer.fromJson<bool>(json['networkChanged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'transport': serializer.toJson<String>(transport),
      'summary': serializer.toJson<String>(summary),
      'networkChanged': serializer.toJson<bool>(networkChanged),
    };
  }

  DiagnosticSession copyWith({
    int? id,
    DateTime? startedAt,
    String? transport,
    String? summary,
    bool? networkChanged,
  }) => DiagnosticSession(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    transport: transport ?? this.transport,
    summary: summary ?? this.summary,
    networkChanged: networkChanged ?? this.networkChanged,
  );
  DiagnosticSession copyWithCompanion(DiagnosticSessionsCompanion data) {
    return DiagnosticSession(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      transport: data.transport.present ? data.transport.value : this.transport,
      summary: data.summary.present ? data.summary.value : this.summary,
      networkChanged: data.networkChanged.present
          ? data.networkChanged.value
          : this.networkChanged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticSession(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('transport: $transport, ')
          ..write('summary: $summary, ')
          ..write('networkChanged: $networkChanged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, startedAt, transport, summary, networkChanged);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiagnosticSession &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.transport == this.transport &&
          other.summary == this.summary &&
          other.networkChanged == this.networkChanged);
}

class DiagnosticSessionsCompanion extends UpdateCompanion<DiagnosticSession> {
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<String> transport;
  final Value<String> summary;
  final Value<bool> networkChanged;
  const DiagnosticSessionsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.transport = const Value.absent(),
    this.summary = const Value.absent(),
    this.networkChanged = const Value.absent(),
  });
  DiagnosticSessionsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startedAt,
    required String transport,
    required String summary,
    this.networkChanged = const Value.absent(),
  }) : startedAt = Value(startedAt),
       transport = Value(transport),
       summary = Value(summary);
  static Insertable<DiagnosticSession> custom({
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<String>? transport,
    Expression<String>? summary,
    Expression<bool>? networkChanged,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (transport != null) 'transport': transport,
      if (summary != null) 'summary': summary,
      if (networkChanged != null) 'network_changed': networkChanged,
    });
  }

  DiagnosticSessionsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? startedAt,
    Value<String>? transport,
    Value<String>? summary,
    Value<bool>? networkChanged,
  }) {
    return DiagnosticSessionsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      transport: transport ?? this.transport,
      summary: summary ?? this.summary,
      networkChanged: networkChanged ?? this.networkChanged,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (transport.present) {
      map['transport'] = Variable<String>(transport.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (networkChanged.present) {
      map['network_changed'] = Variable<bool>(networkChanged.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticSessionsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('transport: $transport, ')
          ..write('summary: $summary, ')
          ..write('networkChanged: $networkChanged')
          ..write(')'))
        .toString();
  }
}

class $DiagnosticChecksTable extends DiagnosticChecks
    with TableInfo<$DiagnosticChecksTable, DiagnosticCheck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiagnosticChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES diagnostic_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latencyMsMeta = const VerificationMeta(
    'latencyMs',
  );
  @override
  late final GeneratedColumn<int> latencyMs = GeneratedColumn<int>(
    'latency_ms',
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
    sessionId,
    type,
    label,
    outcome,
    latencyMs,
    errorCategory,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diagnostic_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiagnosticCheck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('latency_ms')) {
      context.handle(
        _latencyMsMeta,
        latencyMs.isAcceptableOrUnknown(data['latency_ms']!, _latencyMsMeta),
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
  DiagnosticCheck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiagnosticCheck(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      latencyMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}latency_ms'],
      ),
      errorCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_category'],
      ),
    );
  }

  @override
  $DiagnosticChecksTable createAlias(String alias) {
    return $DiagnosticChecksTable(attachedDatabase, alias);
  }
}

class DiagnosticCheck extends DataClass implements Insertable<DiagnosticCheck> {
  final int id;
  final int sessionId;
  final String type;
  final String label;
  final String outcome;
  final int? latencyMs;
  final String? errorCategory;
  const DiagnosticCheck({
    required this.id,
    required this.sessionId,
    required this.type,
    required this.label,
    required this.outcome,
    this.latencyMs,
    this.errorCategory,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['type'] = Variable<String>(type);
    map['label'] = Variable<String>(label);
    map['outcome'] = Variable<String>(outcome);
    if (!nullToAbsent || latencyMs != null) {
      map['latency_ms'] = Variable<int>(latencyMs);
    }
    if (!nullToAbsent || errorCategory != null) {
      map['error_category'] = Variable<String>(errorCategory);
    }
    return map;
  }

  DiagnosticChecksCompanion toCompanion(bool nullToAbsent) {
    return DiagnosticChecksCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      type: Value(type),
      label: Value(label),
      outcome: Value(outcome),
      latencyMs: latencyMs == null && nullToAbsent
          ? const Value.absent()
          : Value(latencyMs),
      errorCategory: errorCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCategory),
    );
  }

  factory DiagnosticCheck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiagnosticCheck(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      type: serializer.fromJson<String>(json['type']),
      label: serializer.fromJson<String>(json['label']),
      outcome: serializer.fromJson<String>(json['outcome']),
      latencyMs: serializer.fromJson<int?>(json['latencyMs']),
      errorCategory: serializer.fromJson<String?>(json['errorCategory']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'type': serializer.toJson<String>(type),
      'label': serializer.toJson<String>(label),
      'outcome': serializer.toJson<String>(outcome),
      'latencyMs': serializer.toJson<int?>(latencyMs),
      'errorCategory': serializer.toJson<String?>(errorCategory),
    };
  }

  DiagnosticCheck copyWith({
    int? id,
    int? sessionId,
    String? type,
    String? label,
    String? outcome,
    Value<int?> latencyMs = const Value.absent(),
    Value<String?> errorCategory = const Value.absent(),
  }) => DiagnosticCheck(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    type: type ?? this.type,
    label: label ?? this.label,
    outcome: outcome ?? this.outcome,
    latencyMs: latencyMs.present ? latencyMs.value : this.latencyMs,
    errorCategory: errorCategory.present
        ? errorCategory.value
        : this.errorCategory,
  );
  DiagnosticCheck copyWithCompanion(DiagnosticChecksCompanion data) {
    return DiagnosticCheck(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      type: data.type.present ? data.type.value : this.type,
      label: data.label.present ? data.label.value : this.label,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      latencyMs: data.latencyMs.present ? data.latencyMs.value : this.latencyMs,
      errorCategory: data.errorCategory.present
          ? data.errorCategory.value
          : this.errorCategory,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticCheck(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('type: $type, ')
          ..write('label: $label, ')
          ..write('outcome: $outcome, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('errorCategory: $errorCategory')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    type,
    label,
    outcome,
    latencyMs,
    errorCategory,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiagnosticCheck &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.type == this.type &&
          other.label == this.label &&
          other.outcome == this.outcome &&
          other.latencyMs == this.latencyMs &&
          other.errorCategory == this.errorCategory);
}

class DiagnosticChecksCompanion extends UpdateCompanion<DiagnosticCheck> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<String> type;
  final Value<String> label;
  final Value<String> outcome;
  final Value<int?> latencyMs;
  final Value<String?> errorCategory;
  const DiagnosticChecksCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.type = const Value.absent(),
    this.label = const Value.absent(),
    this.outcome = const Value.absent(),
    this.latencyMs = const Value.absent(),
    this.errorCategory = const Value.absent(),
  });
  DiagnosticChecksCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required String type,
    required String label,
    required String outcome,
    this.latencyMs = const Value.absent(),
    this.errorCategory = const Value.absent(),
  }) : sessionId = Value(sessionId),
       type = Value(type),
       label = Value(label),
       outcome = Value(outcome);
  static Insertable<DiagnosticCheck> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<String>? type,
    Expression<String>? label,
    Expression<String>? outcome,
    Expression<int>? latencyMs,
    Expression<String>? errorCategory,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (type != null) 'type': type,
      if (label != null) 'label': label,
      if (outcome != null) 'outcome': outcome,
      if (latencyMs != null) 'latency_ms': latencyMs,
      if (errorCategory != null) 'error_category': errorCategory,
    });
  }

  DiagnosticChecksCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<String>? type,
    Value<String>? label,
    Value<String>? outcome,
    Value<int?>? latencyMs,
    Value<String?>? errorCategory,
  }) {
    return DiagnosticChecksCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      type: type ?? this.type,
      label: label ?? this.label,
      outcome: outcome ?? this.outcome,
      latencyMs: latencyMs ?? this.latencyMs,
      errorCategory: errorCategory ?? this.errorCategory,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (latencyMs.present) {
      map['latency_ms'] = Variable<int>(latencyMs.value);
    }
    if (errorCategory.present) {
      map['error_category'] = Variable<String>(errorCategory.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticChecksCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('type: $type, ')
          ..write('label: $label, ')
          ..write('outcome: $outcome, ')
          ..write('latencyMs: $latencyMs, ')
          ..write('errorCategory: $errorCategory')
          ..write(')'))
        .toString();
  }
}

class $DnsLookupsTable extends DnsLookups
    with TableInfo<$DnsLookupsTable, DnsLookup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DnsLookupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _hostnameMeta = const VerificationMeta(
    'hostname',
  );
  @override
  late final GeneratedColumn<String> hostname = GeneratedColumn<String>(
    'hostname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    hostname,
    createdAt,
    durationMs,
    outcome,
    errorCategory,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dns_lookups';
  @override
  VerificationContext validateIntegrity(
    Insertable<DnsLookup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('hostname')) {
      context.handle(
        _hostnameMeta,
        hostname.isAcceptableOrUnknown(data['hostname']!, _hostnameMeta),
      );
    } else if (isInserting) {
      context.missing(_hostnameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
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
  DnsLookup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DnsLookup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      hostname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hostname'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      errorCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_category'],
      ),
    );
  }

  @override
  $DnsLookupsTable createAlias(String alias) {
    return $DnsLookupsTable(attachedDatabase, alias);
  }
}

class DnsLookup extends DataClass implements Insertable<DnsLookup> {
  final int id;
  final String hostname;
  final DateTime createdAt;
  final int durationMs;
  final String outcome;
  final String? errorCategory;
  const DnsLookup({
    required this.id,
    required this.hostname,
    required this.createdAt,
    required this.durationMs,
    required this.outcome,
    this.errorCategory,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['hostname'] = Variable<String>(hostname);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['duration_ms'] = Variable<int>(durationMs);
    map['outcome'] = Variable<String>(outcome);
    if (!nullToAbsent || errorCategory != null) {
      map['error_category'] = Variable<String>(errorCategory);
    }
    return map;
  }

  DnsLookupsCompanion toCompanion(bool nullToAbsent) {
    return DnsLookupsCompanion(
      id: Value(id),
      hostname: Value(hostname),
      createdAt: Value(createdAt),
      durationMs: Value(durationMs),
      outcome: Value(outcome),
      errorCategory: errorCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCategory),
    );
  }

  factory DnsLookup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DnsLookup(
      id: serializer.fromJson<int>(json['id']),
      hostname: serializer.fromJson<String>(json['hostname']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      outcome: serializer.fromJson<String>(json['outcome']),
      errorCategory: serializer.fromJson<String?>(json['errorCategory']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'hostname': serializer.toJson<String>(hostname),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'durationMs': serializer.toJson<int>(durationMs),
      'outcome': serializer.toJson<String>(outcome),
      'errorCategory': serializer.toJson<String?>(errorCategory),
    };
  }

  DnsLookup copyWith({
    int? id,
    String? hostname,
    DateTime? createdAt,
    int? durationMs,
    String? outcome,
    Value<String?> errorCategory = const Value.absent(),
  }) => DnsLookup(
    id: id ?? this.id,
    hostname: hostname ?? this.hostname,
    createdAt: createdAt ?? this.createdAt,
    durationMs: durationMs ?? this.durationMs,
    outcome: outcome ?? this.outcome,
    errorCategory: errorCategory.present
        ? errorCategory.value
        : this.errorCategory,
  );
  DnsLookup copyWithCompanion(DnsLookupsCompanion data) {
    return DnsLookup(
      id: data.id.present ? data.id.value : this.id,
      hostname: data.hostname.present ? data.hostname.value : this.hostname,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      errorCategory: data.errorCategory.present
          ? data.errorCategory.value
          : this.errorCategory,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DnsLookup(')
          ..write('id: $id, ')
          ..write('hostname: $hostname, ')
          ..write('createdAt: $createdAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('outcome: $outcome, ')
          ..write('errorCategory: $errorCategory')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, hostname, createdAt, durationMs, outcome, errorCategory);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DnsLookup &&
          other.id == this.id &&
          other.hostname == this.hostname &&
          other.createdAt == this.createdAt &&
          other.durationMs == this.durationMs &&
          other.outcome == this.outcome &&
          other.errorCategory == this.errorCategory);
}

class DnsLookupsCompanion extends UpdateCompanion<DnsLookup> {
  final Value<int> id;
  final Value<String> hostname;
  final Value<DateTime> createdAt;
  final Value<int> durationMs;
  final Value<String> outcome;
  final Value<String?> errorCategory;
  const DnsLookupsCompanion({
    this.id = const Value.absent(),
    this.hostname = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.outcome = const Value.absent(),
    this.errorCategory = const Value.absent(),
  });
  DnsLookupsCompanion.insert({
    this.id = const Value.absent(),
    required String hostname,
    required DateTime createdAt,
    required int durationMs,
    required String outcome,
    this.errorCategory = const Value.absent(),
  }) : hostname = Value(hostname),
       createdAt = Value(createdAt),
       durationMs = Value(durationMs),
       outcome = Value(outcome);
  static Insertable<DnsLookup> custom({
    Expression<int>? id,
    Expression<String>? hostname,
    Expression<DateTime>? createdAt,
    Expression<int>? durationMs,
    Expression<String>? outcome,
    Expression<String>? errorCategory,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (hostname != null) 'hostname': hostname,
      if (createdAt != null) 'created_at': createdAt,
      if (durationMs != null) 'duration_ms': durationMs,
      if (outcome != null) 'outcome': outcome,
      if (errorCategory != null) 'error_category': errorCategory,
    });
  }

  DnsLookupsCompanion copyWith({
    Value<int>? id,
    Value<String>? hostname,
    Value<DateTime>? createdAt,
    Value<int>? durationMs,
    Value<String>? outcome,
    Value<String?>? errorCategory,
  }) {
    return DnsLookupsCompanion(
      id: id ?? this.id,
      hostname: hostname ?? this.hostname,
      createdAt: createdAt ?? this.createdAt,
      durationMs: durationMs ?? this.durationMs,
      outcome: outcome ?? this.outcome,
      errorCategory: errorCategory ?? this.errorCategory,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (hostname.present) {
      map['hostname'] = Variable<String>(hostname.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (errorCategory.present) {
      map['error_category'] = Variable<String>(errorCategory.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DnsLookupsCompanion(')
          ..write('id: $id, ')
          ..write('hostname: $hostname, ')
          ..write('createdAt: $createdAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('outcome: $outcome, ')
          ..write('errorCategory: $errorCategory')
          ..write(')'))
        .toString();
  }
}

class $DnsAnswersTable extends DnsAnswers
    with TableInfo<$DnsAnswersTable, DnsAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DnsAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lookupIdMeta = const VerificationMeta(
    'lookupId',
  );
  @override
  late final GeneratedColumn<int> lookupId = GeneratedColumn<int>(
    'lookup_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dns_lookups (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  @override
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, lookupId, address, family];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dns_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<DnsAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lookup_id')) {
      context.handle(
        _lookupIdMeta,
        lookupId.isAcceptableOrUnknown(data['lookup_id']!, _lookupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lookupIdMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    } else if (isInserting) {
      context.missing(_familyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DnsAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DnsAnswer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lookupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lookup_id'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      )!,
    );
  }

  @override
  $DnsAnswersTable createAlias(String alias) {
    return $DnsAnswersTable(attachedDatabase, alias);
  }
}

class DnsAnswer extends DataClass implements Insertable<DnsAnswer> {
  final int id;
  final int lookupId;
  final String address;
  final String family;
  const DnsAnswer({
    required this.id,
    required this.lookupId,
    required this.address,
    required this.family,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lookup_id'] = Variable<int>(lookupId);
    map['address'] = Variable<String>(address);
    map['family'] = Variable<String>(family);
    return map;
  }

  DnsAnswersCompanion toCompanion(bool nullToAbsent) {
    return DnsAnswersCompanion(
      id: Value(id),
      lookupId: Value(lookupId),
      address: Value(address),
      family: Value(family),
    );
  }

  factory DnsAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DnsAnswer(
      id: serializer.fromJson<int>(json['id']),
      lookupId: serializer.fromJson<int>(json['lookupId']),
      address: serializer.fromJson<String>(json['address']),
      family: serializer.fromJson<String>(json['family']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lookupId': serializer.toJson<int>(lookupId),
      'address': serializer.toJson<String>(address),
      'family': serializer.toJson<String>(family),
    };
  }

  DnsAnswer copyWith({
    int? id,
    int? lookupId,
    String? address,
    String? family,
  }) => DnsAnswer(
    id: id ?? this.id,
    lookupId: lookupId ?? this.lookupId,
    address: address ?? this.address,
    family: family ?? this.family,
  );
  DnsAnswer copyWithCompanion(DnsAnswersCompanion data) {
    return DnsAnswer(
      id: data.id.present ? data.id.value : this.id,
      lookupId: data.lookupId.present ? data.lookupId.value : this.lookupId,
      address: data.address.present ? data.address.value : this.address,
      family: data.family.present ? data.family.value : this.family,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DnsAnswer(')
          ..write('id: $id, ')
          ..write('lookupId: $lookupId, ')
          ..write('address: $address, ')
          ..write('family: $family')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lookupId, address, family);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DnsAnswer &&
          other.id == this.id &&
          other.lookupId == this.lookupId &&
          other.address == this.address &&
          other.family == this.family);
}

class DnsAnswersCompanion extends UpdateCompanion<DnsAnswer> {
  final Value<int> id;
  final Value<int> lookupId;
  final Value<String> address;
  final Value<String> family;
  const DnsAnswersCompanion({
    this.id = const Value.absent(),
    this.lookupId = const Value.absent(),
    this.address = const Value.absent(),
    this.family = const Value.absent(),
  });
  DnsAnswersCompanion.insert({
    this.id = const Value.absent(),
    required int lookupId,
    required String address,
    required String family,
  }) : lookupId = Value(lookupId),
       address = Value(address),
       family = Value(family);
  static Insertable<DnsAnswer> custom({
    Expression<int>? id,
    Expression<int>? lookupId,
    Expression<String>? address,
    Expression<String>? family,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lookupId != null) 'lookup_id': lookupId,
      if (address != null) 'address': address,
      if (family != null) 'family': family,
    });
  }

  DnsAnswersCompanion copyWith({
    Value<int>? id,
    Value<int>? lookupId,
    Value<String>? address,
    Value<String>? family,
  }) {
    return DnsAnswersCompanion(
      id: id ?? this.id,
      lookupId: lookupId ?? this.lookupId,
      address: address ?? this.address,
      family: family ?? this.family,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lookupId.present) {
      map['lookup_id'] = Variable<int>(lookupId.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DnsAnswersCompanion(')
          ..write('id: $id, ')
          ..write('lookupId: $lookupId, ')
          ..write('address: $address, ')
          ..write('family: $family')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DiagnosticSessionsTable diagnosticSessions =
      $DiagnosticSessionsTable(this);
  late final $DiagnosticChecksTable diagnosticChecks = $DiagnosticChecksTable(
    this,
  );
  late final $DnsLookupsTable dnsLookups = $DnsLookupsTable(this);
  late final $DnsAnswersTable dnsAnswers = $DnsAnswersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    diagnosticSessions,
    diagnosticChecks,
    dnsLookups,
    dnsAnswers,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'diagnostic_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('diagnostic_checks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dns_lookups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dns_answers', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DiagnosticSessionsTableCreateCompanionBuilder =
    DiagnosticSessionsCompanion Function({
      Value<int> id,
      required DateTime startedAt,
      required String transport,
      required String summary,
      Value<bool> networkChanged,
    });
typedef $$DiagnosticSessionsTableUpdateCompanionBuilder =
    DiagnosticSessionsCompanion Function({
      Value<int> id,
      Value<DateTime> startedAt,
      Value<String> transport,
      Value<String> summary,
      Value<bool> networkChanged,
    });

final class $$DiagnosticSessionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DiagnosticSessionsTable,
          DiagnosticSession
        > {
  $$DiagnosticSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$DiagnosticChecksTable, List<DiagnosticCheck>>
  _diagnosticChecksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.diagnosticChecks,
    aliasName: 'diagnostic_sessions__id__diagnostic_checks__session_id',
  );

  $$DiagnosticChecksTableProcessedTableManager get diagnosticChecksRefs {
    final manager = $$DiagnosticChecksTableTableManager(
      $_db,
      $_db.diagnosticChecks,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _diagnosticChecksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DiagnosticSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $DiagnosticSessionsTable> {
  $$DiagnosticSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get networkChanged => $composableBuilder(
    column: $table.networkChanged,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> diagnosticChecksRefs(
    Expression<bool> Function($$DiagnosticChecksTableFilterComposer f) f,
  ) {
    final $$DiagnosticChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.diagnosticChecks,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiagnosticChecksTableFilterComposer(
            $db: $db,
            $table: $db.diagnosticChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DiagnosticSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DiagnosticSessionsTable> {
  $$DiagnosticSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get networkChanged => $composableBuilder(
    column: $table.networkChanged,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiagnosticSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiagnosticSessionsTable> {
  $$DiagnosticSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get transport =>
      $composableBuilder(column: $table.transport, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<bool> get networkChanged => $composableBuilder(
    column: $table.networkChanged,
    builder: (column) => column,
  );

  Expression<T> diagnosticChecksRefs<T extends Object>(
    Expression<T> Function($$DiagnosticChecksTableAnnotationComposer a) f,
  ) {
    final $$DiagnosticChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.diagnosticChecks,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiagnosticChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.diagnosticChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DiagnosticSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiagnosticSessionsTable,
          DiagnosticSession,
          $$DiagnosticSessionsTableFilterComposer,
          $$DiagnosticSessionsTableOrderingComposer,
          $$DiagnosticSessionsTableAnnotationComposer,
          $$DiagnosticSessionsTableCreateCompanionBuilder,
          $$DiagnosticSessionsTableUpdateCompanionBuilder,
          (DiagnosticSession, $$DiagnosticSessionsTableReferences),
          DiagnosticSession,
          PrefetchHooks Function({bool diagnosticChecksRefs})
        > {
  $$DiagnosticSessionsTableTableManager(
    _$AppDatabase db,
    $DiagnosticSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiagnosticSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiagnosticSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiagnosticSessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<String> transport = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<bool> networkChanged = const Value.absent(),
              }) => DiagnosticSessionsCompanion(
                id: id,
                startedAt: startedAt,
                transport: transport,
                summary: summary,
                networkChanged: networkChanged,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime startedAt,
                required String transport,
                required String summary,
                Value<bool> networkChanged = const Value.absent(),
              }) => DiagnosticSessionsCompanion.insert(
                id: id,
                startedAt: startedAt,
                transport: transport,
                summary: summary,
                networkChanged: networkChanged,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DiagnosticSessionsTable, DiagnosticSession>(
                    table,
                  ),
                  $$DiagnosticSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({diagnosticChecksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (diagnosticChecksRefs) db.diagnosticChecks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (diagnosticChecksRefs)
                    await $_getPrefetchedData<
                      DiagnosticSession,
                      $DiagnosticSessionsTable,
                      DiagnosticCheck
                    >(
                      currentTable: table,
                      referencedTable: $$DiagnosticSessionsTableReferences
                          ._diagnosticChecksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DiagnosticSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).diagnosticChecksRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.sessionId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DiagnosticSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiagnosticSessionsTable,
      DiagnosticSession,
      $$DiagnosticSessionsTableFilterComposer,
      $$DiagnosticSessionsTableOrderingComposer,
      $$DiagnosticSessionsTableAnnotationComposer,
      $$DiagnosticSessionsTableCreateCompanionBuilder,
      $$DiagnosticSessionsTableUpdateCompanionBuilder,
      (DiagnosticSession, $$DiagnosticSessionsTableReferences),
      DiagnosticSession,
      PrefetchHooks Function({bool diagnosticChecksRefs})
    >;
typedef $$DiagnosticChecksTableCreateCompanionBuilder =
    DiagnosticChecksCompanion Function({
      Value<int> id,
      required int sessionId,
      required String type,
      required String label,
      required String outcome,
      Value<int?> latencyMs,
      Value<String?> errorCategory,
    });
typedef $$DiagnosticChecksTableUpdateCompanionBuilder =
    DiagnosticChecksCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<String> type,
      Value<String> label,
      Value<String> outcome,
      Value<int?> latencyMs,
      Value<String?> errorCategory,
    });

final class $$DiagnosticChecksTableReferences
    extends
        BaseReferences<_$AppDatabase, $DiagnosticChecksTable, DiagnosticCheck> {
  $$DiagnosticChecksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DiagnosticSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .diagnosticSessions
      .createAlias('diagnostic_checks__session_id__diagnostic_sessions__id');

  $$DiagnosticSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$DiagnosticSessionsTableTableManager(
      $_db,
      $_db.diagnosticSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DiagnosticChecksTableFilterComposer
    extends Composer<_$AppDatabase, $DiagnosticChecksTable> {
  $$DiagnosticChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => ColumnFilters(column),
  );

  $$DiagnosticSessionsTableFilterComposer get sessionId {
    final $$DiagnosticSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.diagnosticSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiagnosticSessionsTableFilterComposer(
            $db: $db,
            $table: $db.diagnosticSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiagnosticChecksTableOrderingComposer
    extends Composer<_$AppDatabase, $DiagnosticChecksTable> {
  $$DiagnosticChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get latencyMs => $composableBuilder(
    column: $table.latencyMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => ColumnOrderings(column),
  );

  $$DiagnosticSessionsTableOrderingComposer get sessionId {
    final $$DiagnosticSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.diagnosticSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiagnosticSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.diagnosticSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiagnosticChecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiagnosticChecksTable> {
  $$DiagnosticChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get latencyMs =>
      $composableBuilder(column: $table.latencyMs, builder: (column) => column);

  GeneratedColumn<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => column,
  );

  $$DiagnosticSessionsTableAnnotationComposer get sessionId {
    final $$DiagnosticSessionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.diagnosticSessions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DiagnosticSessionsTableAnnotationComposer(
                $db: $db,
                $table: $db.diagnosticSessions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DiagnosticChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiagnosticChecksTable,
          DiagnosticCheck,
          $$DiagnosticChecksTableFilterComposer,
          $$DiagnosticChecksTableOrderingComposer,
          $$DiagnosticChecksTableAnnotationComposer,
          $$DiagnosticChecksTableCreateCompanionBuilder,
          $$DiagnosticChecksTableUpdateCompanionBuilder,
          (DiagnosticCheck, $$DiagnosticChecksTableReferences),
          DiagnosticCheck,
          PrefetchHooks Function({bool sessionId})
        > {
  $$DiagnosticChecksTableTableManager(
    _$AppDatabase db,
    $DiagnosticChecksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiagnosticChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiagnosticChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiagnosticChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int?> latencyMs = const Value.absent(),
                Value<String?> errorCategory = const Value.absent(),
              }) => DiagnosticChecksCompanion(
                id: id,
                sessionId: sessionId,
                type: type,
                label: label,
                outcome: outcome,
                latencyMs: latencyMs,
                errorCategory: errorCategory,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required String type,
                required String label,
                required String outcome,
                Value<int?> latencyMs = const Value.absent(),
                Value<String?> errorCategory = const Value.absent(),
              }) => DiagnosticChecksCompanion.insert(
                id: id,
                sessionId: sessionId,
                type: type,
                label: label,
                outcome: outcome,
                latencyMs: latencyMs,
                errorCategory: errorCategory,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DiagnosticChecksTable, DiagnosticCheck>(table),
                  $$DiagnosticChecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$DiagnosticChecksTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$DiagnosticChecksTableReferences
                                        ._sessionIdTable(db)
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

typedef $$DiagnosticChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiagnosticChecksTable,
      DiagnosticCheck,
      $$DiagnosticChecksTableFilterComposer,
      $$DiagnosticChecksTableOrderingComposer,
      $$DiagnosticChecksTableAnnotationComposer,
      $$DiagnosticChecksTableCreateCompanionBuilder,
      $$DiagnosticChecksTableUpdateCompanionBuilder,
      (DiagnosticCheck, $$DiagnosticChecksTableReferences),
      DiagnosticCheck,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$DnsLookupsTableCreateCompanionBuilder =
    DnsLookupsCompanion Function({
      Value<int> id,
      required String hostname,
      required DateTime createdAt,
      required int durationMs,
      required String outcome,
      Value<String?> errorCategory,
    });
typedef $$DnsLookupsTableUpdateCompanionBuilder =
    DnsLookupsCompanion Function({
      Value<int> id,
      Value<String> hostname,
      Value<DateTime> createdAt,
      Value<int> durationMs,
      Value<String> outcome,
      Value<String?> errorCategory,
    });

final class $$DnsLookupsTableReferences
    extends BaseReferences<_$AppDatabase, $DnsLookupsTable, DnsLookup> {
  $$DnsLookupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DnsAnswersTable, List<DnsAnswer>>
  _dnsAnswersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dnsAnswers,
    aliasName: 'dns_lookups__id__dns_answers__lookup_id',
  );

  $$DnsAnswersTableProcessedTableManager get dnsAnswersRefs {
    final manager = $$DnsAnswersTableTableManager(
      $_db,
      $_db.dnsAnswers,
    ).filter((f) => f.lookupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dnsAnswersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DnsLookupsTableFilterComposer
    extends Composer<_$AppDatabase, $DnsLookupsTable> {
  $$DnsLookupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hostname => $composableBuilder(
    column: $table.hostname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> dnsAnswersRefs(
    Expression<bool> Function($$DnsAnswersTableFilterComposer f) f,
  ) {
    final $$DnsAnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dnsAnswers,
      getReferencedColumn: (t) => t.lookupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DnsAnswersTableFilterComposer(
            $db: $db,
            $table: $db.dnsAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DnsLookupsTableOrderingComposer
    extends Composer<_$AppDatabase, $DnsLookupsTable> {
  $$DnsLookupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hostname => $composableBuilder(
    column: $table.hostname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DnsLookupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DnsLookupsTable> {
  $$DnsLookupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get hostname =>
      $composableBuilder(column: $table.hostname, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get errorCategory => $composableBuilder(
    column: $table.errorCategory,
    builder: (column) => column,
  );

  Expression<T> dnsAnswersRefs<T extends Object>(
    Expression<T> Function($$DnsAnswersTableAnnotationComposer a) f,
  ) {
    final $$DnsAnswersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dnsAnswers,
      getReferencedColumn: (t) => t.lookupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DnsAnswersTableAnnotationComposer(
            $db: $db,
            $table: $db.dnsAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DnsLookupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DnsLookupsTable,
          DnsLookup,
          $$DnsLookupsTableFilterComposer,
          $$DnsLookupsTableOrderingComposer,
          $$DnsLookupsTableAnnotationComposer,
          $$DnsLookupsTableCreateCompanionBuilder,
          $$DnsLookupsTableUpdateCompanionBuilder,
          (DnsLookup, $$DnsLookupsTableReferences),
          DnsLookup,
          PrefetchHooks Function({bool dnsAnswersRefs})
        > {
  $$DnsLookupsTableTableManager(_$AppDatabase db, $DnsLookupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DnsLookupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DnsLookupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DnsLookupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> hostname = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<String?> errorCategory = const Value.absent(),
              }) => DnsLookupsCompanion(
                id: id,
                hostname: hostname,
                createdAt: createdAt,
                durationMs: durationMs,
                outcome: outcome,
                errorCategory: errorCategory,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String hostname,
                required DateTime createdAt,
                required int durationMs,
                required String outcome,
                Value<String?> errorCategory = const Value.absent(),
              }) => DnsLookupsCompanion.insert(
                id: id,
                hostname: hostname,
                createdAt: createdAt,
                durationMs: durationMs,
                outcome: outcome,
                errorCategory: errorCategory,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DnsLookupsTable, DnsLookup>(table),
                  $$DnsLookupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dnsAnswersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (dnsAnswersRefs) db.dnsAnswers],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (dnsAnswersRefs)
                    await $_getPrefetchedData<
                      DnsLookup,
                      $DnsLookupsTable,
                      DnsAnswer
                    >(
                      currentTable: table,
                      referencedTable: $$DnsLookupsTableReferences
                          ._dnsAnswersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DnsLookupsTableReferences(
                            db,
                            table,
                            p0,
                          ).dnsAnswersRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.lookupId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DnsLookupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DnsLookupsTable,
      DnsLookup,
      $$DnsLookupsTableFilterComposer,
      $$DnsLookupsTableOrderingComposer,
      $$DnsLookupsTableAnnotationComposer,
      $$DnsLookupsTableCreateCompanionBuilder,
      $$DnsLookupsTableUpdateCompanionBuilder,
      (DnsLookup, $$DnsLookupsTableReferences),
      DnsLookup,
      PrefetchHooks Function({bool dnsAnswersRefs})
    >;
typedef $$DnsAnswersTableCreateCompanionBuilder =
    DnsAnswersCompanion Function({
      Value<int> id,
      required int lookupId,
      required String address,
      required String family,
    });
typedef $$DnsAnswersTableUpdateCompanionBuilder =
    DnsAnswersCompanion Function({
      Value<int> id,
      Value<int> lookupId,
      Value<String> address,
      Value<String> family,
    });

final class $$DnsAnswersTableReferences
    extends BaseReferences<_$AppDatabase, $DnsAnswersTable, DnsAnswer> {
  $$DnsAnswersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DnsLookupsTable _lookupIdTable(_$AppDatabase db) =>
      db.dnsLookups.createAlias('dns_answers__lookup_id__dns_lookups__id');

  $$DnsLookupsTableProcessedTableManager get lookupId {
    final $_column = $_itemColumn<int>('lookup_id')!;

    final manager = $$DnsLookupsTableTableManager(
      $_db,
      $_db.dnsLookups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lookupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DnsAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $DnsAnswersTable> {
  $$DnsAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );

  $$DnsLookupsTableFilterComposer get lookupId {
    final $$DnsLookupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lookupId,
      referencedTable: $db.dnsLookups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DnsLookupsTableFilterComposer(
            $db: $db,
            $table: $db.dnsLookups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DnsAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $DnsAnswersTable> {
  $$DnsAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );

  $$DnsLookupsTableOrderingComposer get lookupId {
    final $$DnsLookupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lookupId,
      referencedTable: $db.dnsLookups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DnsLookupsTableOrderingComposer(
            $db: $db,
            $table: $db.dnsLookups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DnsAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $DnsAnswersTable> {
  $$DnsAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);

  $$DnsLookupsTableAnnotationComposer get lookupId {
    final $$DnsLookupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lookupId,
      referencedTable: $db.dnsLookups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DnsLookupsTableAnnotationComposer(
            $db: $db,
            $table: $db.dnsLookups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DnsAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DnsAnswersTable,
          DnsAnswer,
          $$DnsAnswersTableFilterComposer,
          $$DnsAnswersTableOrderingComposer,
          $$DnsAnswersTableAnnotationComposer,
          $$DnsAnswersTableCreateCompanionBuilder,
          $$DnsAnswersTableUpdateCompanionBuilder,
          (DnsAnswer, $$DnsAnswersTableReferences),
          DnsAnswer,
          PrefetchHooks Function({bool lookupId})
        > {
  $$DnsAnswersTableTableManager(_$AppDatabase db, $DnsAnswersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DnsAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DnsAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DnsAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lookupId = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<String> family = const Value.absent(),
              }) => DnsAnswersCompanion(
                id: id,
                lookupId: lookupId,
                address: address,
                family: family,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int lookupId,
                required String address,
                required String family,
              }) => DnsAnswersCompanion.insert(
                id: id,
                lookupId: lookupId,
                address: address,
                family: family,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DnsAnswersTable, DnsAnswer>(table),
                  $$DnsAnswersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lookupId = false}) {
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
                    if (lookupId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.lookupId,
                                referencedTable: $$DnsAnswersTableReferences
                                    ._lookupIdTable(db),
                                referencedColumn: $$DnsAnswersTableReferences
                                    ._lookupIdTable(db)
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

typedef $$DnsAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DnsAnswersTable,
      DnsAnswer,
      $$DnsAnswersTableFilterComposer,
      $$DnsAnswersTableOrderingComposer,
      $$DnsAnswersTableAnnotationComposer,
      $$DnsAnswersTableCreateCompanionBuilder,
      $$DnsAnswersTableUpdateCompanionBuilder,
      (DnsAnswer, $$DnsAnswersTableReferences),
      DnsAnswer,
      PrefetchHooks Function({bool lookupId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DiagnosticSessionsTableTableManager get diagnosticSessions =>
      $$DiagnosticSessionsTableTableManager(_db, _db.diagnosticSessions);
  $$DiagnosticChecksTableTableManager get diagnosticChecks =>
      $$DiagnosticChecksTableTableManager(_db, _db.diagnosticChecks);
  $$DnsLookupsTableTableManager get dnsLookups =>
      $$DnsLookupsTableTableManager(_db, _db.dnsLookups);
  $$DnsAnswersTableTableManager get dnsAnswers =>
      $$DnsAnswersTableTableManager(_db, _db.dnsAnswers);
}
