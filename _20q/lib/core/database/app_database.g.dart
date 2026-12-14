// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final String key;
  final String value;
  const AppMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaData copyWith({String? key, String? value}) =>
      AppMetaData(key: key ?? this.key, value: value ?? this.value);
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;
  const Category({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(id: Value(id), name: Value(name));
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  Category copyWith({String? id, String? name}) =>
      Category(id: id ?? this.id, name: name ?? this.name);
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category && other.id == this.id && other.name == this.name);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KnowledgeEntitiesTable extends KnowledgeEntities
    with TableInfo<$KnowledgeEntitiesTable, DbEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnowledgeEntitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _popularityMeta = const VerificationMeta(
    'popularity',
  );
  @override
  late final GeneratedColumn<double> popularity = GeneratedColumn<double>(
    'popularity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('seed'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    normalizedName,
    categoryId,
    popularity,
    enabled,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'knowledge_entities';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('popularity')) {
      context.handle(
        _popularityMeta,
        popularity.isAcceptableOrUnknown(data['popularity']!, _popularityMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      popularity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}popularity'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $KnowledgeEntitiesTable createAlias(String alias) {
    return $KnowledgeEntitiesTable(attachedDatabase, alias);
  }
}

class DbEntity extends DataClass implements Insertable<DbEntity> {
  final int id;
  final String name;
  final String normalizedName;
  final String categoryId;
  final double popularity;
  final bool enabled;

  /// Where the entity came from: seed, llm (generated knowledge base) or
  /// learned (taught by a player).
  final String source;
  const DbEntity({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.categoryId,
    required this.popularity,
    required this.enabled,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['category_id'] = Variable<String>(categoryId);
    map['popularity'] = Variable<double>(popularity);
    map['enabled'] = Variable<bool>(enabled);
    map['source'] = Variable<String>(source);
    return map;
  }

  KnowledgeEntitiesCompanion toCompanion(bool nullToAbsent) {
    return KnowledgeEntitiesCompanion(
      id: Value(id),
      name: Value(name),
      normalizedName: Value(normalizedName),
      categoryId: Value(categoryId),
      popularity: Value(popularity),
      enabled: Value(enabled),
      source: Value(source),
    );
  }

  factory DbEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbEntity(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      popularity: serializer.fromJson<double>(json['popularity']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'categoryId': serializer.toJson<String>(categoryId),
      'popularity': serializer.toJson<double>(popularity),
      'enabled': serializer.toJson<bool>(enabled),
      'source': serializer.toJson<String>(source),
    };
  }

  DbEntity copyWith({
    int? id,
    String? name,
    String? normalizedName,
    String? categoryId,
    double? popularity,
    bool? enabled,
    String? source,
  }) => DbEntity(
    id: id ?? this.id,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    categoryId: categoryId ?? this.categoryId,
    popularity: popularity ?? this.popularity,
    enabled: enabled ?? this.enabled,
    source: source ?? this.source,
  );
  DbEntity copyWithCompanion(KnowledgeEntitiesCompanion data) {
    return DbEntity(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      popularity: data.popularity.present
          ? data.popularity.value
          : this.popularity,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbEntity(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('categoryId: $categoryId, ')
          ..write('popularity: $popularity, ')
          ..write('enabled: $enabled, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    normalizedName,
    categoryId,
    popularity,
    enabled,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbEntity &&
          other.id == this.id &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.categoryId == this.categoryId &&
          other.popularity == this.popularity &&
          other.enabled == this.enabled &&
          other.source == this.source);
}

class KnowledgeEntitiesCompanion extends UpdateCompanion<DbEntity> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String> categoryId;
  final Value<double> popularity;
  final Value<bool> enabled;
  final Value<String> source;
  const KnowledgeEntitiesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.popularity = const Value.absent(),
    this.enabled = const Value.absent(),
    this.source = const Value.absent(),
  });
  KnowledgeEntitiesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String normalizedName,
    required String categoryId,
    this.popularity = const Value.absent(),
    this.enabled = const Value.absent(),
    this.source = const Value.absent(),
  }) : name = Value(name),
       normalizedName = Value(normalizedName),
       categoryId = Value(categoryId);
  static Insertable<DbEntity> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? categoryId,
    Expression<double>? popularity,
    Expression<bool>? enabled,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (categoryId != null) 'category_id': categoryId,
      if (popularity != null) 'popularity': popularity,
      if (enabled != null) 'enabled': enabled,
      if (source != null) 'source': source,
    });
  }

  KnowledgeEntitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String>? categoryId,
    Value<double>? popularity,
    Value<bool>? enabled,
    Value<String>? source,
  }) {
    return KnowledgeEntitiesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      categoryId: categoryId ?? this.categoryId,
      popularity: popularity ?? this.popularity,
      enabled: enabled ?? this.enabled,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (popularity.present) {
      map['popularity'] = Variable<double>(popularity.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnowledgeEntitiesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('categoryId: $categoryId, ')
          ..write('popularity: $popularity, ')
          ..write('enabled: $enabled, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $KnowledgePropertiesTable extends KnowledgeProperties
    with TableInfo<$KnowledgePropertiesTable, DbProperty> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnowledgePropertiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, key, question, enabled];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'knowledge_properties';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbProperty> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbProperty map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbProperty(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $KnowledgePropertiesTable createAlias(String alias) {
    return $KnowledgePropertiesTable(attachedDatabase, alias);
  }
}

class DbProperty extends DataClass implements Insertable<DbProperty> {
  final int id;
  final String key;
  final String question;
  final bool enabled;
  const DbProperty({
    required this.id,
    required this.key,
    required this.question,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['key'] = Variable<String>(key);
    map['question'] = Variable<String>(question);
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  KnowledgePropertiesCompanion toCompanion(bool nullToAbsent) {
    return KnowledgePropertiesCompanion(
      id: Value(id),
      key: Value(key),
      question: Value(question),
      enabled: Value(enabled),
    );
  }

  factory DbProperty.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbProperty(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      question: serializer.fromJson<String>(json['question']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String>(key),
      'question': serializer.toJson<String>(question),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  DbProperty copyWith({
    int? id,
    String? key,
    String? question,
    bool? enabled,
  }) => DbProperty(
    id: id ?? this.id,
    key: key ?? this.key,
    question: question ?? this.question,
    enabled: enabled ?? this.enabled,
  );
  DbProperty copyWithCompanion(KnowledgePropertiesCompanion data) {
    return DbProperty(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      question: data.question.present ? data.question.value : this.question,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbProperty(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('question: $question, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, key, question, enabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbProperty &&
          other.id == this.id &&
          other.key == this.key &&
          other.question == this.question &&
          other.enabled == this.enabled);
}

class KnowledgePropertiesCompanion extends UpdateCompanion<DbProperty> {
  final Value<int> id;
  final Value<String> key;
  final Value<String> question;
  final Value<bool> enabled;
  const KnowledgePropertiesCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.question = const Value.absent(),
    this.enabled = const Value.absent(),
  });
  KnowledgePropertiesCompanion.insert({
    this.id = const Value.absent(),
    required String key,
    required String question,
    this.enabled = const Value.absent(),
  }) : key = Value(key),
       question = Value(question);
  static Insertable<DbProperty> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? question,
    Expression<bool>? enabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (question != null) 'question': question,
      if (enabled != null) 'enabled': enabled,
    });
  }

  KnowledgePropertiesCompanion copyWith({
    Value<int>? id,
    Value<String>? key,
    Value<String>? question,
    Value<bool>? enabled,
  }) {
    return KnowledgePropertiesCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      question: question ?? this.question,
      enabled: enabled ?? this.enabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnowledgePropertiesCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('question: $question, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }
}

class $EntityPropertiesTable extends EntityProperties
    with TableInfo<$EntityPropertiesTable, EntityProperty> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntityPropertiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _propertyIdMeta = const VerificationMeta(
    'propertyId',
  );
  @override
  late final GeneratedColumn<int> propertyId = GeneratedColumn<int>(
    'property_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _probabilityMeta = const VerificationMeta(
    'probability',
  );
  @override
  late final GeneratedColumn<double> probability = GeneratedColumn<double>(
    'probability',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _observationsMeta = const VerificationMeta(
    'observations',
  );
  @override
  late final GeneratedColumn<int> observations = GeneratedColumn<int>(
    'observations',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    entityId,
    propertyId,
    probability,
    confidence,
    observations,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entity_properties';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntityProperty> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('property_id')) {
      context.handle(
        _propertyIdMeta,
        propertyId.isAcceptableOrUnknown(data['property_id']!, _propertyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_propertyIdMeta);
    }
    if (data.containsKey('probability')) {
      context.handle(
        _probabilityMeta,
        probability.isAcceptableOrUnknown(
          data['probability']!,
          _probabilityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_probabilityMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('observations')) {
      context.handle(
        _observationsMeta,
        observations.isAcceptableOrUnknown(
          data['observations']!,
          _observationsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityId, propertyId};
  @override
  EntityProperty map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntityProperty(
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entity_id'],
      )!,
      propertyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}property_id'],
      )!,
      probability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}probability'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      observations: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}observations'],
      )!,
    );
  }

  @override
  $EntityPropertiesTable createAlias(String alias) {
    return $EntityPropertiesTable(attachedDatabase, alias);
  }
}

class EntityProperty extends DataClass implements Insertable<EntityProperty> {
  final int entityId;
  final int propertyId;
  final double probability;
  final double confidence;

  /// Number of player answers folded into [probability].
  final int observations;
  const EntityProperty({
    required this.entityId,
    required this.propertyId,
    required this.probability,
    required this.confidence,
    required this.observations,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_id'] = Variable<int>(entityId);
    map['property_id'] = Variable<int>(propertyId);
    map['probability'] = Variable<double>(probability);
    map['confidence'] = Variable<double>(confidence);
    map['observations'] = Variable<int>(observations);
    return map;
  }

  EntityPropertiesCompanion toCompanion(bool nullToAbsent) {
    return EntityPropertiesCompanion(
      entityId: Value(entityId),
      propertyId: Value(propertyId),
      probability: Value(probability),
      confidence: Value(confidence),
      observations: Value(observations),
    );
  }

  factory EntityProperty.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntityProperty(
      entityId: serializer.fromJson<int>(json['entityId']),
      propertyId: serializer.fromJson<int>(json['propertyId']),
      probability: serializer.fromJson<double>(json['probability']),
      confidence: serializer.fromJson<double>(json['confidence']),
      observations: serializer.fromJson<int>(json['observations']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityId': serializer.toJson<int>(entityId),
      'propertyId': serializer.toJson<int>(propertyId),
      'probability': serializer.toJson<double>(probability),
      'confidence': serializer.toJson<double>(confidence),
      'observations': serializer.toJson<int>(observations),
    };
  }

  EntityProperty copyWith({
    int? entityId,
    int? propertyId,
    double? probability,
    double? confidence,
    int? observations,
  }) => EntityProperty(
    entityId: entityId ?? this.entityId,
    propertyId: propertyId ?? this.propertyId,
    probability: probability ?? this.probability,
    confidence: confidence ?? this.confidence,
    observations: observations ?? this.observations,
  );
  EntityProperty copyWithCompanion(EntityPropertiesCompanion data) {
    return EntityProperty(
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      propertyId: data.propertyId.present
          ? data.propertyId.value
          : this.propertyId,
      probability: data.probability.present
          ? data.probability.value
          : this.probability,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      observations: data.observations.present
          ? data.observations.value
          : this.observations,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntityProperty(')
          ..write('entityId: $entityId, ')
          ..write('propertyId: $propertyId, ')
          ..write('probability: $probability, ')
          ..write('confidence: $confidence, ')
          ..write('observations: $observations')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(entityId, propertyId, probability, confidence, observations);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntityProperty &&
          other.entityId == this.entityId &&
          other.propertyId == this.propertyId &&
          other.probability == this.probability &&
          other.confidence == this.confidence &&
          other.observations == this.observations);
}

class EntityPropertiesCompanion extends UpdateCompanion<EntityProperty> {
  final Value<int> entityId;
  final Value<int> propertyId;
  final Value<double> probability;
  final Value<double> confidence;
  final Value<int> observations;
  final Value<int> rowid;
  const EntityPropertiesCompanion({
    this.entityId = const Value.absent(),
    this.propertyId = const Value.absent(),
    this.probability = const Value.absent(),
    this.confidence = const Value.absent(),
    this.observations = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntityPropertiesCompanion.insert({
    required int entityId,
    required int propertyId,
    required double probability,
    this.confidence = const Value.absent(),
    this.observations = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entityId = Value(entityId),
       propertyId = Value(propertyId),
       probability = Value(probability);
  static Insertable<EntityProperty> custom({
    Expression<int>? entityId,
    Expression<int>? propertyId,
    Expression<double>? probability,
    Expression<double>? confidence,
    Expression<int>? observations,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityId != null) 'entity_id': entityId,
      if (propertyId != null) 'property_id': propertyId,
      if (probability != null) 'probability': probability,
      if (confidence != null) 'confidence': confidence,
      if (observations != null) 'observations': observations,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntityPropertiesCompanion copyWith({
    Value<int>? entityId,
    Value<int>? propertyId,
    Value<double>? probability,
    Value<double>? confidence,
    Value<int>? observations,
    Value<int>? rowid,
  }) {
    return EntityPropertiesCompanion(
      entityId: entityId ?? this.entityId,
      propertyId: propertyId ?? this.propertyId,
      probability: probability ?? this.probability,
      confidence: confidence ?? this.confidence,
      observations: observations ?? this.observations,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityId.present) {
      map['entity_id'] = Variable<int>(entityId.value);
    }
    if (propertyId.present) {
      map['property_id'] = Variable<int>(propertyId.value);
    }
    if (probability.present) {
      map['probability'] = Variable<double>(probability.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (observations.present) {
      map['observations'] = Variable<int>(observations.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntityPropertiesCompanion(')
          ..write('entityId: $entityId, ')
          ..write('propertyId: $propertyId, ')
          ..write('probability: $probability, ')
          ..write('confidence: $confidence, ')
          ..write('observations: $observations, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GamesTable extends Games with TableInfo<$GamesTable, Game> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _guessedEntityIdMeta = const VerificationMeta(
    'guessedEntityId',
  );
  @override
  late final GeneratedColumn<int> guessedEntityId = GeneratedColumn<int>(
    'guessed_entity_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _guessCorrectMeta = const VerificationMeta(
    'guessCorrect',
  );
  @override
  late final GeneratedColumn<bool> guessCorrect = GeneratedColumn<bool>(
    'guess_correct',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("guess_correct" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    completedAt,
    questionCount,
    status,
    guessedEntityId,
    guessCorrect,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'games';
  @override
  VerificationContext validateIntegrity(
    Insertable<Game> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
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
    if (data.containsKey('guessed_entity_id')) {
      context.handle(
        _guessedEntityIdMeta,
        guessedEntityId.isAcceptableOrUnknown(
          data['guessed_entity_id']!,
          _guessedEntityIdMeta,
        ),
      );
    }
    if (data.containsKey('guess_correct')) {
      context.handle(
        _guessCorrectMeta,
        guessCorrect.isAcceptableOrUnknown(
          data['guess_correct']!,
          _guessCorrectMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Game map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Game(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      guessedEntityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}guessed_entity_id'],
      ),
      guessCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}guess_correct'],
      ),
    );
  }

  @override
  $GamesTable createAlias(String alias) {
    return $GamesTable(attachedDatabase, alias);
  }
}

class Game extends DataClass implements Insertable<Game> {
  final String id;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int questionCount;
  final String status;
  final int? guessedEntityId;
  final bool? guessCorrect;
  const Game({
    required this.id,
    required this.startedAt,
    this.completedAt,
    required this.questionCount,
    required this.status,
    this.guessedEntityId,
    this.guessCorrect,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['question_count'] = Variable<int>(questionCount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || guessedEntityId != null) {
      map['guessed_entity_id'] = Variable<int>(guessedEntityId);
    }
    if (!nullToAbsent || guessCorrect != null) {
      map['guess_correct'] = Variable<bool>(guessCorrect);
    }
    return map;
  }

  GamesCompanion toCompanion(bool nullToAbsent) {
    return GamesCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      questionCount: Value(questionCount),
      status: Value(status),
      guessedEntityId: guessedEntityId == null && nullToAbsent
          ? const Value.absent()
          : Value(guessedEntityId),
      guessCorrect: guessCorrect == null && nullToAbsent
          ? const Value.absent()
          : Value(guessCorrect),
    );
  }

  factory Game.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Game(
      id: serializer.fromJson<String>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      status: serializer.fromJson<String>(json['status']),
      guessedEntityId: serializer.fromJson<int?>(json['guessedEntityId']),
      guessCorrect: serializer.fromJson<bool?>(json['guessCorrect']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'questionCount': serializer.toJson<int>(questionCount),
      'status': serializer.toJson<String>(status),
      'guessedEntityId': serializer.toJson<int?>(guessedEntityId),
      'guessCorrect': serializer.toJson<bool?>(guessCorrect),
    };
  }

  Game copyWith({
    String? id,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    int? questionCount,
    String? status,
    Value<int?> guessedEntityId = const Value.absent(),
    Value<bool?> guessCorrect = const Value.absent(),
  }) => Game(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    questionCount: questionCount ?? this.questionCount,
    status: status ?? this.status,
    guessedEntityId: guessedEntityId.present
        ? guessedEntityId.value
        : this.guessedEntityId,
    guessCorrect: guessCorrect.present ? guessCorrect.value : this.guessCorrect,
  );
  Game copyWithCompanion(GamesCompanion data) {
    return Game(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      status: data.status.present ? data.status.value : this.status,
      guessedEntityId: data.guessedEntityId.present
          ? data.guessedEntityId.value
          : this.guessedEntityId,
      guessCorrect: data.guessCorrect.present
          ? data.guessCorrect.value
          : this.guessCorrect,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Game(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('questionCount: $questionCount, ')
          ..write('status: $status, ')
          ..write('guessedEntityId: $guessedEntityId, ')
          ..write('guessCorrect: $guessCorrect')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    completedAt,
    questionCount,
    status,
    guessedEntityId,
    guessCorrect,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Game &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.questionCount == this.questionCount &&
          other.status == this.status &&
          other.guessedEntityId == this.guessedEntityId &&
          other.guessCorrect == this.guessCorrect);
}

class GamesCompanion extends UpdateCompanion<Game> {
  final Value<String> id;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<int> questionCount;
  final Value<String> status;
  final Value<int?> guessedEntityId;
  final Value<bool?> guessCorrect;
  final Value<int> rowid;
  const GamesCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.status = const Value.absent(),
    this.guessedEntityId = const Value.absent(),
    this.guessCorrect = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GamesCompanion.insert({
    required String id,
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.questionCount = const Value.absent(),
    required String status,
    this.guessedEntityId = const Value.absent(),
    this.guessCorrect = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt),
       status = Value(status);
  static Insertable<Game> custom({
    Expression<String>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? questionCount,
    Expression<String>? status,
    Expression<int>? guessedEntityId,
    Expression<bool>? guessCorrect,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (questionCount != null) 'question_count': questionCount,
      if (status != null) 'status': status,
      if (guessedEntityId != null) 'guessed_entity_id': guessedEntityId,
      if (guessCorrect != null) 'guess_correct': guessCorrect,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GamesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<int>? questionCount,
    Value<String>? status,
    Value<int?>? guessedEntityId,
    Value<bool?>? guessCorrect,
    Value<int>? rowid,
  }) {
    return GamesCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      questionCount: questionCount ?? this.questionCount,
      status: status ?? this.status,
      guessedEntityId: guessedEntityId ?? this.guessedEntityId,
      guessCorrect: guessCorrect ?? this.guessCorrect,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (guessedEntityId.present) {
      map['guessed_entity_id'] = Variable<int>(guessedEntityId.value);
    }
    if (guessCorrect.present) {
      map['guess_correct'] = Variable<bool>(guessCorrect.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GamesCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('questionCount: $questionCount, ')
          ..write('status: $status, ')
          ..write('guessedEntityId: $guessedEntityId, ')
          ..write('guessCorrect: $guessCorrect, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecordedAnswersTable extends RecordedAnswers
    with TableInfo<$RecordedAnswersTable, RecordedAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordedAnswersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _propertyIdMeta = const VerificationMeta(
    'propertyId',
  );
  @override
  late final GeneratedColumn<int> propertyId = GeneratedColumn<int>(
    'property_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionNumberMeta = const VerificationMeta(
    'questionNumber',
  );
  @override
  late final GeneratedColumn<int> questionNumber = GeneratedColumn<int>(
    'question_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameId,
    propertyId,
    answer,
    questionNumber,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordedAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('property_id')) {
      context.handle(
        _propertyIdMeta,
        propertyId.isAcceptableOrUnknown(data['property_id']!, _propertyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_propertyIdMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('question_number')) {
      context.handle(
        _questionNumberMeta,
        questionNumber.isAcceptableOrUnknown(
          data['question_number']!,
          _questionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionNumberMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordedAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordedAnswer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      propertyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}property_id'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      questionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_number'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RecordedAnswersTable createAlias(String alias) {
    return $RecordedAnswersTable(attachedDatabase, alias);
  }
}

class RecordedAnswer extends DataClass implements Insertable<RecordedAnswer> {
  final int id;
  final String gameId;
  final int propertyId;
  final String answer;
  final int questionNumber;
  final DateTime createdAt;
  const RecordedAnswer({
    required this.id,
    required this.gameId,
    required this.propertyId,
    required this.answer,
    required this.questionNumber,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['game_id'] = Variable<String>(gameId);
    map['property_id'] = Variable<int>(propertyId);
    map['answer'] = Variable<String>(answer);
    map['question_number'] = Variable<int>(questionNumber);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecordedAnswersCompanion toCompanion(bool nullToAbsent) {
    return RecordedAnswersCompanion(
      id: Value(id),
      gameId: Value(gameId),
      propertyId: Value(propertyId),
      answer: Value(answer),
      questionNumber: Value(questionNumber),
      createdAt: Value(createdAt),
    );
  }

  factory RecordedAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordedAnswer(
      id: serializer.fromJson<int>(json['id']),
      gameId: serializer.fromJson<String>(json['gameId']),
      propertyId: serializer.fromJson<int>(json['propertyId']),
      answer: serializer.fromJson<String>(json['answer']),
      questionNumber: serializer.fromJson<int>(json['questionNumber']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gameId': serializer.toJson<String>(gameId),
      'propertyId': serializer.toJson<int>(propertyId),
      'answer': serializer.toJson<String>(answer),
      'questionNumber': serializer.toJson<int>(questionNumber),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RecordedAnswer copyWith({
    int? id,
    String? gameId,
    int? propertyId,
    String? answer,
    int? questionNumber,
    DateTime? createdAt,
  }) => RecordedAnswer(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    propertyId: propertyId ?? this.propertyId,
    answer: answer ?? this.answer,
    questionNumber: questionNumber ?? this.questionNumber,
    createdAt: createdAt ?? this.createdAt,
  );
  RecordedAnswer copyWithCompanion(RecordedAnswersCompanion data) {
    return RecordedAnswer(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      propertyId: data.propertyId.present
          ? data.propertyId.value
          : this.propertyId,
      answer: data.answer.present ? data.answer.value : this.answer,
      questionNumber: data.questionNumber.present
          ? data.questionNumber.value
          : this.questionNumber,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordedAnswer(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('propertyId: $propertyId, ')
          ..write('answer: $answer, ')
          ..write('questionNumber: $questionNumber, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, gameId, propertyId, answer, questionNumber, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordedAnswer &&
          other.id == this.id &&
          other.gameId == this.gameId &&
          other.propertyId == this.propertyId &&
          other.answer == this.answer &&
          other.questionNumber == this.questionNumber &&
          other.createdAt == this.createdAt);
}

class RecordedAnswersCompanion extends UpdateCompanion<RecordedAnswer> {
  final Value<int> id;
  final Value<String> gameId;
  final Value<int> propertyId;
  final Value<String> answer;
  final Value<int> questionNumber;
  final Value<DateTime> createdAt;
  const RecordedAnswersCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
    this.propertyId = const Value.absent(),
    this.answer = const Value.absent(),
    this.questionNumber = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RecordedAnswersCompanion.insert({
    this.id = const Value.absent(),
    required String gameId,
    required int propertyId,
    required String answer,
    required int questionNumber,
    required DateTime createdAt,
  }) : gameId = Value(gameId),
       propertyId = Value(propertyId),
       answer = Value(answer),
       questionNumber = Value(questionNumber),
       createdAt = Value(createdAt);
  static Insertable<RecordedAnswer> custom({
    Expression<int>? id,
    Expression<String>? gameId,
    Expression<int>? propertyId,
    Expression<String>? answer,
    Expression<int>? questionNumber,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
      if (propertyId != null) 'property_id': propertyId,
      if (answer != null) 'answer': answer,
      if (questionNumber != null) 'question_number': questionNumber,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RecordedAnswersCompanion copyWith({
    Value<int>? id,
    Value<String>? gameId,
    Value<int>? propertyId,
    Value<String>? answer,
    Value<int>? questionNumber,
    Value<DateTime>? createdAt,
  }) {
    return RecordedAnswersCompanion(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      propertyId: propertyId ?? this.propertyId,
      answer: answer ?? this.answer,
      questionNumber: questionNumber ?? this.questionNumber,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (propertyId.present) {
      map['property_id'] = Variable<int>(propertyId.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (questionNumber.present) {
      map['question_number'] = Variable<int>(questionNumber.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordedAnswersCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('propertyId: $propertyId, ')
          ..write('answer: $answer, ')
          ..write('questionNumber: $questionNumber, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $UnknownEntitiesTable extends UnknownEntities
    with TableInfo<$UnknownEntitiesTable, UnknownEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnknownEntitiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _timesEnteredMeta = const VerificationMeta(
    'timesEntered',
  );
  @override
  late final GeneratedColumn<int> timesEntered = GeneratedColumn<int>(
    'times_entered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    normalizedName,
    createdAt,
    timesEntered,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unknown_entities';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnknownEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('times_entered')) {
      context.handle(
        _timesEnteredMeta,
        timesEntered.isAcceptableOrUnknown(
          data['times_entered']!,
          _timesEnteredMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UnknownEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnknownEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      timesEntered: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}times_entered'],
      )!,
    );
  }

  @override
  $UnknownEntitiesTable createAlias(String alias) {
    return $UnknownEntitiesTable(attachedDatabase, alias);
  }
}

class UnknownEntity extends DataClass implements Insertable<UnknownEntity> {
  final int id;
  final String name;
  final String normalizedName;
  final DateTime createdAt;
  final int timesEntered;
  const UnknownEntity({
    required this.id,
    required this.name,
    required this.normalizedName,
    required this.createdAt,
    required this.timesEntered,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['times_entered'] = Variable<int>(timesEntered);
    return map;
  }

  UnknownEntitiesCompanion toCompanion(bool nullToAbsent) {
    return UnknownEntitiesCompanion(
      id: Value(id),
      name: Value(name),
      normalizedName: Value(normalizedName),
      createdAt: Value(createdAt),
      timesEntered: Value(timesEntered),
    );
  }

  factory UnknownEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnknownEntity(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      timesEntered: serializer.fromJson<int>(json['timesEntered']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'timesEntered': serializer.toJson<int>(timesEntered),
    };
  }

  UnknownEntity copyWith({
    int? id,
    String? name,
    String? normalizedName,
    DateTime? createdAt,
    int? timesEntered,
  }) => UnknownEntity(
    id: id ?? this.id,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    createdAt: createdAt ?? this.createdAt,
    timesEntered: timesEntered ?? this.timesEntered,
  );
  UnknownEntity copyWithCompanion(UnknownEntitiesCompanion data) {
    return UnknownEntity(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      timesEntered: data.timesEntered.present
          ? data.timesEntered.value
          : this.timesEntered,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnknownEntity(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('createdAt: $createdAt, ')
          ..write('timesEntered: $timesEntered')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, normalizedName, createdAt, timesEntered);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnknownEntity &&
          other.id == this.id &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.createdAt == this.createdAt &&
          other.timesEntered == this.timesEntered);
}

class UnknownEntitiesCompanion extends UpdateCompanion<UnknownEntity> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<DateTime> createdAt;
  final Value<int> timesEntered;
  const UnknownEntitiesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.timesEntered = const Value.absent(),
  });
  UnknownEntitiesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String normalizedName,
    required DateTime createdAt,
    this.timesEntered = const Value.absent(),
  }) : name = Value(name),
       normalizedName = Value(normalizedName),
       createdAt = Value(createdAt);
  static Insertable<UnknownEntity> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<DateTime>? createdAt,
    Expression<int>? timesEntered,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (createdAt != null) 'created_at': createdAt,
      if (timesEntered != null) 'times_entered': timesEntered,
    });
  }

  UnknownEntitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<DateTime>? createdAt,
    Value<int>? timesEntered,
  }) {
    return UnknownEntitiesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      createdAt: createdAt ?? this.createdAt,
      timesEntered: timesEntered ?? this.timesEntered,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (timesEntered.present) {
      map['times_entered'] = Variable<int>(timesEntered.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnknownEntitiesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('createdAt: $createdAt, ')
          ..write('timesEntered: $timesEntered')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $KnowledgeEntitiesTable knowledgeEntities =
      $KnowledgeEntitiesTable(this);
  late final $KnowledgePropertiesTable knowledgeProperties =
      $KnowledgePropertiesTable(this);
  late final $EntityPropertiesTable entityProperties = $EntityPropertiesTable(
    this,
  );
  late final $GamesTable games = $GamesTable(this);
  late final $RecordedAnswersTable recordedAnswers = $RecordedAnswersTable(
    this,
  );
  late final $UnknownEntitiesTable unknownEntities = $UnknownEntitiesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appMeta,
    categories,
    knowledgeEntities,
    knowledgeProperties,
    entityProperties,
    games,
    recordedAnswers,
    unknownEntities,
  ];
}

typedef $$AppMetaTableCreateCompanionBuilder =
    AppMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppMetaTableUpdateCompanionBuilder =
    AppMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) =>
                  AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String name,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> rowid,
    });

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(id: id, name: name, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) =>
                  CategoriesCompanion.insert(id: id, name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$KnowledgeEntitiesTableCreateCompanionBuilder =
    KnowledgeEntitiesCompanion Function({
      Value<int> id,
      required String name,
      required String normalizedName,
      required String categoryId,
      Value<double> popularity,
      Value<bool> enabled,
      Value<String> source,
    });
typedef $$KnowledgeEntitiesTableUpdateCompanionBuilder =
    KnowledgeEntitiesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> normalizedName,
      Value<String> categoryId,
      Value<double> popularity,
      Value<bool> enabled,
      Value<String> source,
    });

class $$KnowledgeEntitiesTableFilterComposer
    extends Composer<_$AppDatabase, $KnowledgeEntitiesTable> {
  $$KnowledgeEntitiesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get popularity => $composableBuilder(
    column: $table.popularity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KnowledgeEntitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $KnowledgeEntitiesTable> {
  $$KnowledgeEntitiesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get popularity => $composableBuilder(
    column: $table.popularity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KnowledgeEntitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $KnowledgeEntitiesTable> {
  $$KnowledgeEntitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get popularity => $composableBuilder(
    column: $table.popularity,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$KnowledgeEntitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KnowledgeEntitiesTable,
          DbEntity,
          $$KnowledgeEntitiesTableFilterComposer,
          $$KnowledgeEntitiesTableOrderingComposer,
          $$KnowledgeEntitiesTableAnnotationComposer,
          $$KnowledgeEntitiesTableCreateCompanionBuilder,
          $$KnowledgeEntitiesTableUpdateCompanionBuilder,
          (
            DbEntity,
            BaseReferences<_$AppDatabase, $KnowledgeEntitiesTable, DbEntity>,
          ),
          DbEntity,
          PrefetchHooks Function()
        > {
  $$KnowledgeEntitiesTableTableManager(
    _$AppDatabase db,
    $KnowledgeEntitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnowledgeEntitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnowledgeEntitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnowledgeEntitiesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<double> popularity = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => KnowledgeEntitiesCompanion(
                id: id,
                name: name,
                normalizedName: normalizedName,
                categoryId: categoryId,
                popularity: popularity,
                enabled: enabled,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String normalizedName,
                required String categoryId,
                Value<double> popularity = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => KnowledgeEntitiesCompanion.insert(
                id: id,
                name: name,
                normalizedName: normalizedName,
                categoryId: categoryId,
                popularity: popularity,
                enabled: enabled,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KnowledgeEntitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KnowledgeEntitiesTable,
      DbEntity,
      $$KnowledgeEntitiesTableFilterComposer,
      $$KnowledgeEntitiesTableOrderingComposer,
      $$KnowledgeEntitiesTableAnnotationComposer,
      $$KnowledgeEntitiesTableCreateCompanionBuilder,
      $$KnowledgeEntitiesTableUpdateCompanionBuilder,
      (
        DbEntity,
        BaseReferences<_$AppDatabase, $KnowledgeEntitiesTable, DbEntity>,
      ),
      DbEntity,
      PrefetchHooks Function()
    >;
typedef $$KnowledgePropertiesTableCreateCompanionBuilder =
    KnowledgePropertiesCompanion Function({
      Value<int> id,
      required String key,
      required String question,
      Value<bool> enabled,
    });
typedef $$KnowledgePropertiesTableUpdateCompanionBuilder =
    KnowledgePropertiesCompanion Function({
      Value<int> id,
      Value<String> key,
      Value<String> question,
      Value<bool> enabled,
    });

class $$KnowledgePropertiesTableFilterComposer
    extends Composer<_$AppDatabase, $KnowledgePropertiesTable> {
  $$KnowledgePropertiesTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KnowledgePropertiesTableOrderingComposer
    extends Composer<_$AppDatabase, $KnowledgePropertiesTable> {
  $$KnowledgePropertiesTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KnowledgePropertiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $KnowledgePropertiesTable> {
  $$KnowledgePropertiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);
}

class $$KnowledgePropertiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KnowledgePropertiesTable,
          DbProperty,
          $$KnowledgePropertiesTableFilterComposer,
          $$KnowledgePropertiesTableOrderingComposer,
          $$KnowledgePropertiesTableAnnotationComposer,
          $$KnowledgePropertiesTableCreateCompanionBuilder,
          $$KnowledgePropertiesTableUpdateCompanionBuilder,
          (
            DbProperty,
            BaseReferences<
              _$AppDatabase,
              $KnowledgePropertiesTable,
              DbProperty
            >,
          ),
          DbProperty,
          PrefetchHooks Function()
        > {
  $$KnowledgePropertiesTableTableManager(
    _$AppDatabase db,
    $KnowledgePropertiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnowledgePropertiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnowledgePropertiesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$KnowledgePropertiesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
              }) => KnowledgePropertiesCompanion(
                id: id,
                key: key,
                question: question,
                enabled: enabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String key,
                required String question,
                Value<bool> enabled = const Value.absent(),
              }) => KnowledgePropertiesCompanion.insert(
                id: id,
                key: key,
                question: question,
                enabled: enabled,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KnowledgePropertiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KnowledgePropertiesTable,
      DbProperty,
      $$KnowledgePropertiesTableFilterComposer,
      $$KnowledgePropertiesTableOrderingComposer,
      $$KnowledgePropertiesTableAnnotationComposer,
      $$KnowledgePropertiesTableCreateCompanionBuilder,
      $$KnowledgePropertiesTableUpdateCompanionBuilder,
      (
        DbProperty,
        BaseReferences<_$AppDatabase, $KnowledgePropertiesTable, DbProperty>,
      ),
      DbProperty,
      PrefetchHooks Function()
    >;
typedef $$EntityPropertiesTableCreateCompanionBuilder =
    EntityPropertiesCompanion Function({
      required int entityId,
      required int propertyId,
      required double probability,
      Value<double> confidence,
      Value<int> observations,
      Value<int> rowid,
    });
typedef $$EntityPropertiesTableUpdateCompanionBuilder =
    EntityPropertiesCompanion Function({
      Value<int> entityId,
      Value<int> propertyId,
      Value<double> probability,
      Value<double> confidence,
      Value<int> observations,
      Value<int> rowid,
    });

class $$EntityPropertiesTableFilterComposer
    extends Composer<_$AppDatabase, $EntityPropertiesTable> {
  $$EntityPropertiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get propertyId => $composableBuilder(
    column: $table.propertyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get probability => $composableBuilder(
    column: $table.probability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get observations => $composableBuilder(
    column: $table.observations,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntityPropertiesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntityPropertiesTable> {
  $$EntityPropertiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get propertyId => $composableBuilder(
    column: $table.propertyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get probability => $composableBuilder(
    column: $table.probability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get observations => $composableBuilder(
    column: $table.observations,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntityPropertiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntityPropertiesTable> {
  $$EntityPropertiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get propertyId => $composableBuilder(
    column: $table.propertyId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get probability => $composableBuilder(
    column: $table.probability,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get observations => $composableBuilder(
    column: $table.observations,
    builder: (column) => column,
  );
}

class $$EntityPropertiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntityPropertiesTable,
          EntityProperty,
          $$EntityPropertiesTableFilterComposer,
          $$EntityPropertiesTableOrderingComposer,
          $$EntityPropertiesTableAnnotationComposer,
          $$EntityPropertiesTableCreateCompanionBuilder,
          $$EntityPropertiesTableUpdateCompanionBuilder,
          (
            EntityProperty,
            BaseReferences<
              _$AppDatabase,
              $EntityPropertiesTable,
              EntityProperty
            >,
          ),
          EntityProperty,
          PrefetchHooks Function()
        > {
  $$EntityPropertiesTableTableManager(
    _$AppDatabase db,
    $EntityPropertiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntityPropertiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntityPropertiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntityPropertiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> entityId = const Value.absent(),
                Value<int> propertyId = const Value.absent(),
                Value<double> probability = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<int> observations = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityPropertiesCompanion(
                entityId: entityId,
                propertyId: propertyId,
                probability: probability,
                confidence: confidence,
                observations: observations,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int entityId,
                required int propertyId,
                required double probability,
                Value<double> confidence = const Value.absent(),
                Value<int> observations = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityPropertiesCompanion.insert(
                entityId: entityId,
                propertyId: propertyId,
                probability: probability,
                confidence: confidence,
                observations: observations,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntityPropertiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntityPropertiesTable,
      EntityProperty,
      $$EntityPropertiesTableFilterComposer,
      $$EntityPropertiesTableOrderingComposer,
      $$EntityPropertiesTableAnnotationComposer,
      $$EntityPropertiesTableCreateCompanionBuilder,
      $$EntityPropertiesTableUpdateCompanionBuilder,
      (
        EntityProperty,
        BaseReferences<_$AppDatabase, $EntityPropertiesTable, EntityProperty>,
      ),
      EntityProperty,
      PrefetchHooks Function()
    >;
typedef $$GamesTableCreateCompanionBuilder =
    GamesCompanion Function({
      required String id,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      Value<int> questionCount,
      required String status,
      Value<int?> guessedEntityId,
      Value<bool?> guessCorrect,
      Value<int> rowid,
    });
typedef $$GamesTableUpdateCompanionBuilder =
    GamesCompanion Function({
      Value<String> id,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<int> questionCount,
      Value<String> status,
      Value<int?> guessedEntityId,
      Value<bool?> guessCorrect,
      Value<int> rowid,
    });

class $$GamesTableFilterComposer extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get guessedEntityId => $composableBuilder(
    column: $table.guessedEntityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get guessCorrect => $composableBuilder(
    column: $table.guessCorrect,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GamesTableOrderingComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get guessedEntityId => $composableBuilder(
    column: $table.guessedEntityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get guessCorrect => $composableBuilder(
    column: $table.guessCorrect,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get guessedEntityId => $composableBuilder(
    column: $table.guessedEntityId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get guessCorrect => $composableBuilder(
    column: $table.guessCorrect,
    builder: (column) => column,
  );
}

class $$GamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GamesTable,
          Game,
          $$GamesTableFilterComposer,
          $$GamesTableOrderingComposer,
          $$GamesTableAnnotationComposer,
          $$GamesTableCreateCompanionBuilder,
          $$GamesTableUpdateCompanionBuilder,
          (Game, BaseReferences<_$AppDatabase, $GamesTable, Game>),
          Game,
          PrefetchHooks Function()
        > {
  $$GamesTableTableManager(_$AppDatabase db, $GamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> guessedEntityId = const Value.absent(),
                Value<bool?> guessCorrect = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion(
                id: id,
                startedAt: startedAt,
                completedAt: completedAt,
                questionCount: questionCount,
                status: status,
                guessedEntityId: guessedEntityId,
                guessCorrect: guessCorrect,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                required String status,
                Value<int?> guessedEntityId = const Value.absent(),
                Value<bool?> guessCorrect = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion.insert(
                id: id,
                startedAt: startedAt,
                completedAt: completedAt,
                questionCount: questionCount,
                status: status,
                guessedEntityId: guessedEntityId,
                guessCorrect: guessCorrect,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GamesTable,
      Game,
      $$GamesTableFilterComposer,
      $$GamesTableOrderingComposer,
      $$GamesTableAnnotationComposer,
      $$GamesTableCreateCompanionBuilder,
      $$GamesTableUpdateCompanionBuilder,
      (Game, BaseReferences<_$AppDatabase, $GamesTable, Game>),
      Game,
      PrefetchHooks Function()
    >;
typedef $$RecordedAnswersTableCreateCompanionBuilder =
    RecordedAnswersCompanion Function({
      Value<int> id,
      required String gameId,
      required int propertyId,
      required String answer,
      required int questionNumber,
      required DateTime createdAt,
    });
typedef $$RecordedAnswersTableUpdateCompanionBuilder =
    RecordedAnswersCompanion Function({
      Value<int> id,
      Value<String> gameId,
      Value<int> propertyId,
      Value<String> answer,
      Value<int> questionNumber,
      Value<DateTime> createdAt,
    });

class $$RecordedAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $RecordedAnswersTable> {
  $$RecordedAnswersTableFilterComposer({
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

  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get propertyId => $composableBuilder(
    column: $table.propertyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionNumber => $composableBuilder(
    column: $table.questionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecordedAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordedAnswersTable> {
  $$RecordedAnswersTableOrderingComposer({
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

  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get propertyId => $composableBuilder(
    column: $table.propertyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionNumber => $composableBuilder(
    column: $table.questionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordedAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordedAnswersTable> {
  $$RecordedAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<int> get propertyId => $composableBuilder(
    column: $table.propertyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<int> get questionNumber => $composableBuilder(
    column: $table.questionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RecordedAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordedAnswersTable,
          RecordedAnswer,
          $$RecordedAnswersTableFilterComposer,
          $$RecordedAnswersTableOrderingComposer,
          $$RecordedAnswersTableAnnotationComposer,
          $$RecordedAnswersTableCreateCompanionBuilder,
          $$RecordedAnswersTableUpdateCompanionBuilder,
          (
            RecordedAnswer,
            BaseReferences<
              _$AppDatabase,
              $RecordedAnswersTable,
              RecordedAnswer
            >,
          ),
          RecordedAnswer,
          PrefetchHooks Function()
        > {
  $$RecordedAnswersTableTableManager(
    _$AppDatabase db,
    $RecordedAnswersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordedAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordedAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordedAnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> gameId = const Value.absent(),
                Value<int> propertyId = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<int> questionNumber = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecordedAnswersCompanion(
                id: id,
                gameId: gameId,
                propertyId: propertyId,
                answer: answer,
                questionNumber: questionNumber,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String gameId,
                required int propertyId,
                required String answer,
                required int questionNumber,
                required DateTime createdAt,
              }) => RecordedAnswersCompanion.insert(
                id: id,
                gameId: gameId,
                propertyId: propertyId,
                answer: answer,
                questionNumber: questionNumber,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecordedAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordedAnswersTable,
      RecordedAnswer,
      $$RecordedAnswersTableFilterComposer,
      $$RecordedAnswersTableOrderingComposer,
      $$RecordedAnswersTableAnnotationComposer,
      $$RecordedAnswersTableCreateCompanionBuilder,
      $$RecordedAnswersTableUpdateCompanionBuilder,
      (
        RecordedAnswer,
        BaseReferences<_$AppDatabase, $RecordedAnswersTable, RecordedAnswer>,
      ),
      RecordedAnswer,
      PrefetchHooks Function()
    >;
typedef $$UnknownEntitiesTableCreateCompanionBuilder =
    UnknownEntitiesCompanion Function({
      Value<int> id,
      required String name,
      required String normalizedName,
      required DateTime createdAt,
      Value<int> timesEntered,
    });
typedef $$UnknownEntitiesTableUpdateCompanionBuilder =
    UnknownEntitiesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> normalizedName,
      Value<DateTime> createdAt,
      Value<int> timesEntered,
    });

class $$UnknownEntitiesTableFilterComposer
    extends Composer<_$AppDatabase, $UnknownEntitiesTable> {
  $$UnknownEntitiesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timesEntered => $composableBuilder(
    column: $table.timesEntered,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnknownEntitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $UnknownEntitiesTable> {
  $$UnknownEntitiesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timesEntered => $composableBuilder(
    column: $table.timesEntered,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnknownEntitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnknownEntitiesTable> {
  $$UnknownEntitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get timesEntered => $composableBuilder(
    column: $table.timesEntered,
    builder: (column) => column,
  );
}

class $$UnknownEntitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnknownEntitiesTable,
          UnknownEntity,
          $$UnknownEntitiesTableFilterComposer,
          $$UnknownEntitiesTableOrderingComposer,
          $$UnknownEntitiesTableAnnotationComposer,
          $$UnknownEntitiesTableCreateCompanionBuilder,
          $$UnknownEntitiesTableUpdateCompanionBuilder,
          (
            UnknownEntity,
            BaseReferences<_$AppDatabase, $UnknownEntitiesTable, UnknownEntity>,
          ),
          UnknownEntity,
          PrefetchHooks Function()
        > {
  $$UnknownEntitiesTableTableManager(
    _$AppDatabase db,
    $UnknownEntitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnknownEntitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnknownEntitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnknownEntitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> timesEntered = const Value.absent(),
              }) => UnknownEntitiesCompanion(
                id: id,
                name: name,
                normalizedName: normalizedName,
                createdAt: createdAt,
                timesEntered: timesEntered,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String normalizedName,
                required DateTime createdAt,
                Value<int> timesEntered = const Value.absent(),
              }) => UnknownEntitiesCompanion.insert(
                id: id,
                name: name,
                normalizedName: normalizedName,
                createdAt: createdAt,
                timesEntered: timesEntered,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnknownEntitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnknownEntitiesTable,
      UnknownEntity,
      $$UnknownEntitiesTableFilterComposer,
      $$UnknownEntitiesTableOrderingComposer,
      $$UnknownEntitiesTableAnnotationComposer,
      $$UnknownEntitiesTableCreateCompanionBuilder,
      $$UnknownEntitiesTableUpdateCompanionBuilder,
      (
        UnknownEntity,
        BaseReferences<_$AppDatabase, $UnknownEntitiesTable, UnknownEntity>,
      ),
      UnknownEntity,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$KnowledgeEntitiesTableTableManager get knowledgeEntities =>
      $$KnowledgeEntitiesTableTableManager(_db, _db.knowledgeEntities);
  $$KnowledgePropertiesTableTableManager get knowledgeProperties =>
      $$KnowledgePropertiesTableTableManager(_db, _db.knowledgeProperties);
  $$EntityPropertiesTableTableManager get entityProperties =>
      $$EntityPropertiesTableTableManager(_db, _db.entityProperties);
  $$GamesTableTableManager get games =>
      $$GamesTableTableManager(_db, _db.games);
  $$RecordedAnswersTableTableManager get recordedAnswers =>
      $$RecordedAnswersTableTableManager(_db, _db.recordedAnswers);
  $$UnknownEntitiesTableTableManager get unknownEntities =>
      $$UnknownEntitiesTableTableManager(_db, _db.unknownEntities);
}
