import 'package:drift/drift.dart';

import '../../data/knowledge_bundle.dart';
import '../../engine/knowledge_learner.dart';
import '../../engine/models.dart' as domain;

part 'app_database.g.dart';

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DbEntity')
class KnowledgeEntities extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text().unique()();
  TextColumn get categoryId => text()();
  RealColumn get popularity => real().withDefault(const Constant(1))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  /// Where the entity came from: seed, llm (generated knowledge base) or
  /// learned (taught by a player).
  TextColumn get source => text().withDefault(const Constant('seed'))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (category_id) REFERENCES categories(id)',
  ];
}

@DataClassName('DbProperty')
class KnowledgeProperties extends Table {
  IntColumn get id => integer()();
  TextColumn get key => text().unique()();
  TextColumn get question => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  @override
  Set<Column> get primaryKey => {id};
}

class EntityProperties extends Table {
  IntColumn get entityId => integer()();
  IntColumn get propertyId => integer()();
  RealColumn get probability => real()();
  RealColumn get confidence => real().withDefault(const Constant(1))();

  /// Number of player answers folded into [probability].
  IntColumn get observations => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {entityId, propertyId};
  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (entity_id) REFERENCES knowledge_entities(id)',
    'FOREIGN KEY (property_id) REFERENCES knowledge_properties(id)',
  ];
}

class Games extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get questionCount => integer().withDefault(const Constant(0))();
  TextColumn get status => text()();
  IntColumn get guessedEntityId => integer().nullable()();
  BoolColumn get guessCorrect => boolean().nullable()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (guessed_entity_id) REFERENCES knowledge_entities(id)',
  ];
}

class RecordedAnswers extends Table {
  @override
  String get tableName => 'game_answers';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get gameId => text()();
  IntColumn get propertyId => integer()();
  TextColumn get answer => text()();
  IntColumn get questionNumber => integer()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (game_id) REFERENCES games(id)',
    'FOREIGN KEY (property_id) REFERENCES knowledge_properties(id)',
  ];
}

class UnknownEntities extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text().unique()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get timesEntered => integer().withDefault(const Constant(1))();
}

/// Small key/value store for app-level metadata.
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    AppMeta,
    Categories,
    KnowledgeEntities,
    KnowledgeProperties,
    EntityProperties,
    Games,
    RecordedAnswers,
    UnknownEntities,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(knowledgeEntities, knowledgeEntities.source);
        await m.addColumn(entityProperties, entityProperties.observations);
        await m.createTable(appMeta);
      }
    },
  );

  /// Learned entities get ids from here up, clear of bundled entity ids.
  static const firstLearnedEntityId = 1000000;
  static const _knowledgeVersionKey = 'knowledge_version';

  /// Seeds an empty database from [bundle], or brings an existing one up to
  /// date when [bundle] is newer than what was installed. Facts learned from
  /// players are never overwritten.
  Future<void> initialize([KnowledgeBundle? bundle]) async {
    final knowledge = bundle ?? KnowledgeBundle.seed();
    final installed =
        await (select(appMeta)
              ..where((table) => table.key.equals(_knowledgeVersionKey)))
            .getSingleOrNull();
    final installedVersion = int.tryParse(installed?.value ?? '') ?? 0;
    final count = await knowledgeEntities.count().getSingle();
    if (count > 0 && installedVersion >= knowledge.version) return;
    await _syncKnowledge(knowledge);
  }

  Future<void> _syncKnowledge(KnowledgeBundle bundle) => transaction(() async {
    final existing = await select(knowledgeEntities).get();
    final idForName = {for (final row in existing) row.normalizedName: row.id};
    final nameForId = {for (final row in existing) row.id: row.normalizedName};
    var nextFreeId =
        existing.fold<int>(0, (max, row) => row.id > max ? row.id : max) + 1;
    final learnedFacts = {
      for (final row in await (select(
        entityProperties,
      )..where((table) => table.observations.isBiggerThanValue(0))).get())
        (row.entityId, row.propertyId),
    };

    // Map bundle ids onto database ids: same name keeps its row (a player may
    // have taught it already); an id taken by a different name moves aside.
    final targetIds = <int, int>{};
    for (final entity in bundle.entities) {
      final normalized = _normalize(entity.name);
      final byName = idForName[normalized];
      final takenBy = nameForId[entity.id];
      final id =
          byName ??
          (takenBy == null || takenBy == normalized ? entity.id : nextFreeId++);
      if (id >= nextFreeId) nextFreeId = id + 1;
      targetIds[entity.id] = id;
      nameForId[id] = normalized;
      idForName[normalized] = id;
    }

    final categoryIds = bundle.entities.map((e) => e.category).toSet();
    await batch((batch) {
      batch.insertAllOnConflictUpdate(categories, [
        for (final id in categoryIds)
          CategoriesCompanion.insert(id: id, name: id),
      ]);
      batch.insertAllOnConflictUpdate(knowledgeProperties, [
        for (final property in bundle.properties)
          KnowledgePropertiesCompanion.insert(
            id: Value(property.id),
            key: property.key,
            question: property.question,
          ),
      ]);
      batch.insertAllOnConflictUpdate(knowledgeEntities, [
        for (final entity in bundle.entities)
          KnowledgeEntitiesCompanion.insert(
            id: Value(targetIds[entity.id]!),
            name: entity.name,
            normalizedName: _normalize(entity.name),
            categoryId: entity.category,
            popularity: Value(entity.popularity),
            source: Value(bundle.sourceOf(entity.id)),
          ),
      ]);
      batch.insertAllOnConflictUpdate(entityProperties, [
        for (final entity in bundle.entities)
          for (final entry in entity.properties.entries)
            if (!learnedFacts.contains((targetIds[entity.id]!, entry.key)))
              EntityPropertiesCompanion.insert(
                entityId: targetIds[entity.id]!,
                propertyId: entry.key,
                probability: entry.value,
                confidence: Value(entity.confidenceFor(entry.key)),
              ),
      ]);
      batch.insertAllOnConflictUpdate(appMeta, [
        AppMetaCompanion.insert(
          key: _knowledgeVersionKey,
          value: '${bundle.version}',
        ),
      ]);
    });
  });

  Future<
    ({
      List<domain.KnowledgeEntity> entities,
      List<domain.KnowledgeProperty> properties,
    })
  >
  loadKnowledge() async {
    final entityRows = await (select(
      knowledgeEntities,
    )..where((table) => table.enabled.equals(true))).get();
    final propertyRows = await (select(
      knowledgeProperties,
    )..where((table) => table.enabled.equals(true))).get();
    final relationshipRows = await select(entityProperties).get();
    final probabilities = <int, Map<int, double>>{};
    final confidences = <int, Map<int, double>>{};
    for (final row in relationshipRows) {
      (probabilities[row.entityId] ??= {})[row.propertyId] = row.probability;
      (confidences[row.entityId] ??= {})[row.propertyId] = row.confidence;
    }
    return (
      entities: entityRows
          .map(
            (row) => domain.KnowledgeEntity(
              id: row.id,
              name: row.name,
              category: row.categoryId,
              popularity: row.popularity,
              properties: probabilities[row.id] ?? const {},
              propertyConfidence: confidences[row.id] ?? const {},
            ),
          )
          .toList(),
      properties: propertyRows
          .map(
            (row) => domain.KnowledgeProperty(
              id: row.id,
              key: row.key,
              question: row.question,
            ),
          )
          .toList(),
    );
  }

  Future<void> createGame(domain.GameSession session) => into(games).insert(
    GamesCompanion.insert(
      id: session.id,
      startedAt: session.startedAt,
      status: domain.GameStatus.inProgress.name,
    ),
  );

  Future<void> saveAnswer({
    required String gameId,
    required int propertyId,
    required domain.GameAnswer answer,
    required int questionNumber,
  }) => into(recordedAnswers).insert(
    RecordedAnswersCompanion.insert(
      gameId: gameId,
      propertyId: propertyId,
      answer: answer.name,
      questionNumber: questionNumber,
      createdAt: DateTime.now(),
    ),
  );

  Future<void> completeGame(domain.GameSession session) =>
      (update(games)..where((table) => table.id.equals(session.id))).write(
        GamesCompanion(
          completedAt: Value(DateTime.now()),
          questionCount: Value(session.turn),
          status: Value(session.status.name),
          guessedEntityId: Value(session.guessedEntityId),
          guessCorrect: Value(session.status == domain.GameStatus.won),
        ),
      );

  Future<void> recordUnknownEntity(String name) async {
    final normalized = _normalize(name);
    final existing =
        await (select(unknownEntities)
              ..where((table) => table.normalizedName.equals(normalized)))
            .getSingleOrNull();
    if (existing == null) {
      await into(unknownEntities).insert(
        UnknownEntitiesCompanion.insert(
          name: name.trim(),
          normalizedName: normalized,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      await (update(
        unknownEntities,
      )..where((table) => table.id.equals(existing.id))).write(
        UnknownEntitiesCompanion(
          timesEntered: Value(existing.timesEntered + 1),
        ),
      );
    }
  }

  Future<GameStatistics> getStatistics() async {
    final rows = await (select(
      games,
    )..orderBy([(table) => OrderingTerm.asc(table.completedAt)])).get();
    final results = [
      for (final game in rows)
        if (game.status == domain.GameStatus.won.name)
          (aiWon: true, questions: game.questionCount)
        else if (game.status == domain.GameStatus.lost.name)
          (aiWon: false, questions: game.questionCount),
    ];
    return GameStatistics.fromResults(results);
  }

  /// Folds a finished game's answers into what we know about [entityId].
  Future<void> learnFromGame({
    required int entityId,
    required Map<int, domain.GameAnswer> answers,
    KnowledgeLearner learner = const KnowledgeLearner(),
  }) => transaction(() async {
    final rows = await (select(
      entityProperties,
    )..where((table) => table.entityId.equals(entityId))).get();
    final existing = {
      for (final row in rows)
        row.propertyId: PropertyFact(
          probability: row.probability,
          confidence: row.confidence,
          observations: row.observations,
        ),
    };
    final updated = learner.learnFromAnswers(existing, answers);
    await batch((batch) {
      batch.insertAllOnConflictUpdate(entityProperties, [
        for (final entry in updated.entries)
          EntityPropertiesCompanion.insert(
            entityId: entityId,
            propertyId: entry.key,
            probability: entry.value.probability,
            confidence: Value(entry.value.confidence),
            observations: Value(entry.value.observations),
          ),
      ]);
    });
  });

  /// Records what the player was thinking of after the engine lost.
  ///
  /// A known name means our facts about it were wrong, so they are corrected
  /// from the game's answers. An unknown name becomes a new entity built from
  /// those answers, so it can be guessed in future games.
  Future<TaughtEntity> teachEntity(
    String name,
    Map<int, domain.GameAnswer> answers,
  ) => transaction(() async {
    final trimmed = name.trim();
    final normalized = _normalize(trimmed);
    final existing =
        await (select(knowledgeEntities)
              ..where((table) => table.normalizedName.equals(normalized)))
            .getSingleOrNull();
    if (existing != null) {
      await learnFromGame(entityId: existing.id, answers: answers);
      return TaughtEntity(id: existing.id, name: existing.name, isNew: false);
    }

    await recordUnknownEntity(trimmed);
    final category = await _categoryFromAnswers(answers);
    final maxId = await (selectOnly(
      knowledgeEntities,
    )..addColumns([knowledgeEntities.id.max()])).getSingle();
    final maxExisting = maxId.read(knowledgeEntities.id.max()) ?? 0;
    final id = maxExisting < firstLearnedEntityId
        ? firstLearnedEntityId
        : maxExisting + 1;
    await into(knowledgeEntities).insert(
      KnowledgeEntitiesCompanion.insert(
        id: Value(id),
        name: trimmed,
        normalizedName: normalized,
        categoryId: category,
        popularity: const Value(0.3),
        source: const Value('learned'),
      ),
    );
    await learnFromGame(entityId: id, answers: answers);
    return TaughtEntity(id: id, name: trimmed, isNew: true);
  });

  /// Picks the category whose own question ("Is it an animal?") the player
  /// answered most positively, falling back to "other".
  Future<String> _categoryFromAnswers(
    Map<int, domain.GameAnswer> answers,
  ) async {
    final categoryIds = (await select(
      categories,
    ).get()).map((row) => row.id).toSet();
    final properties = await select(knowledgeProperties).get();
    String? best;
    var bestRank = 2; // Only yes (0) or probably (1) count.
    for (final property in properties) {
      if (!categoryIds.contains(property.key)) continue;
      final answer = answers[property.id];
      if (answer == null) continue;
      final rank = domain.GameAnswer.values.indexOf(answer);
      if (rank < bestRank) {
        bestRank = rank;
        best = property.key;
      }
    }
    if (best != null) return best;
    await into(categories).insertOnConflictUpdate(
      CategoriesCompanion.insert(id: 'other', name: 'other'),
    );
    return 'other';
  }

  /// Adds model-generated facts about [entityId], filling gaps only: any
  /// fact already known (curated, generated or learned) is left alone.
  Future<void> addGeneratedFacts(
    int entityId,
    Map<int, double> facts, {
    double confidence = 0.6,
  }) => batch((batch) {
    batch.insertAll(entityProperties, [
      for (final entry in facts.entries)
        EntityPropertiesCompanion.insert(
          entityId: entityId,
          propertyId: entry.key,
          probability: entry.value,
          confidence: Value(confidence),
        ),
    ], mode: InsertMode.insertOrIgnore);
  });

  Future<String?> readMeta(String key) async => (await (select(
    appMeta,
  )..where((table) => table.key.equals(key))).getSingleOrNull())?.value;

  Future<void> writeMeta(String key, String value) => into(
    appMeta,
  ).insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));

  Future<List<String>> entityNames() async {
    final rows = await (select(
      knowledgeEntities,
    )..where((table) => table.enabled.equals(true))).get();
    return rows.map((row) => row.name).toList()..sort();
  }

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
}

class TaughtEntity {
  const TaughtEntity({
    required this.id,
    required this.name,
    required this.isNew,
  });
  final int id;
  final String name;
  final bool isNew;
}

/// Who won what: the app is "AI", the person playing is "you".
class GameStatistics {
  const GameStatistics({
    required this.gamesPlayed,
    required this.gamesWon,
    required this.gamesLost,
    required this.averageQuestions,
    required this.bestGame,
    this.currentStreak = 0,
    this.streakHolderIsAi = true,
    this.bestAiStreak = 0,
    this.bestPlayerStreak = 0,
  });

  /// Builds statistics from finished games, oldest first.
  factory GameStatistics.fromResults(
    List<({bool aiWon, int questions})> results,
  ) {
    var aiWins = 0;
    var streak = 0;
    var holderIsAi = true;
    var bestAi = 0;
    var bestPlayer = 0;
    var totalQuestions = 0;
    var fastest = 0;
    for (final result in results) {
      totalQuestions += result.questions;
      if (result.aiWon) {
        aiWins++;
        if (fastest == 0 || result.questions < fastest) {
          fastest = result.questions;
        }
      }
      if (streak > 0 && holderIsAi == result.aiWon) {
        streak++;
      } else {
        streak = 1;
        holderIsAi = result.aiWon;
      }
      if (holderIsAi && streak > bestAi) bestAi = streak;
      if (!holderIsAi && streak > bestPlayer) bestPlayer = streak;
    }
    return GameStatistics(
      gamesPlayed: results.length,
      gamesWon: aiWins,
      gamesLost: results.length - aiWins,
      averageQuestions: results.isEmpty ? 0 : totalQuestions / results.length,
      bestGame: fastest,
      currentStreak: streak,
      streakHolderIsAi: holderIsAi,
      bestAiStreak: bestAi,
      bestPlayerStreak: bestPlayer,
    );
  }

  final int gamesPlayed;

  /// Games the AI won by guessing right.
  final int gamesWon;

  /// Games the player won by stumping the AI.
  final int gamesLost;
  final double averageQuestions;

  /// Fewest questions the AI needed to win, or 0 if it never won.
  final int bestGame;

  /// Consecutive wins by whoever won the latest game.
  final int currentStreak;
  final bool streakHolderIsAi;
  final int bestAiStreak;
  final int bestPlayerStreak;

  int get aiWins => gamesWon;
  int get playerWins => gamesLost;
  double get accuracy => gamesPlayed == 0 ? 0 : gamesWon / gamesPlayed;

  /// The player's title, earned by stumping the AI.
  PlayerRank get rank => PlayerRank.forWins(playerWins);
}

class PlayerRank {
  const PlayerRank(this.title, this.emoji, this.minWins, this.nextAt);

  static const all = [
    PlayerRank('Open Book', '📖', 0, 1),
    PlayerRank('Riddler', '🧩', 1, 3),
    PlayerRank('Puzzle Master', '🎩', 3, 6),
    PlayerRank('Mind Bender', '🌀', 6, 11),
    PlayerRank('Unreadable', '🥷', 11, null),
  ];

  static PlayerRank forWins(int wins) =>
      all.lastWhere((rank) => wins >= rank.minWins);

  final String title;
  final String emoji;
  final int minWins;

  /// Wins needed for the next rank, or null at the top.
  final int? nextAt;
}
