import 'package:drift/drift.dart';

import '../../data/seed_knowledge.dart';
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

@DriftDatabase(
  tables: [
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
  int get schemaVersion => 1;

  Future<void> initialize() async {
    final count = await knowledgeEntities.count().getSingle();
    if (count == 0) await _seed();
  }

  Future<void> _seed() => transaction(() async {
    final categoryIds =
        SeedKnowledge.entities.map((entity) => entity.category).toSet().toList()
          ..sort();
    await batch((batch) {
      batch.insertAll(
        categories,
        categoryIds
            .map((id) => CategoriesCompanion.insert(id: id, name: id))
            .toList(),
      );
      batch.insertAll(
        knowledgeProperties,
        SeedKnowledge.properties
            .map(
              (property) => KnowledgePropertiesCompanion.insert(
                id: Value(property.id),
                key: property.key,
                question: property.question,
              ),
            )
            .toList(),
      );
      batch.insertAll(
        knowledgeEntities,
        SeedKnowledge.entities
            .map(
              (entity) => KnowledgeEntitiesCompanion.insert(
                id: Value(entity.id),
                name: entity.name,
                normalizedName: _normalize(entity.name),
                categoryId: entity.category,
                popularity: Value(entity.popularity),
              ),
            )
            .toList(),
      );
      batch.insertAll(entityProperties, [
        for (final entity in SeedKnowledge.entities)
          for (final entry in entity.properties.entries)
            EntityPropertiesCompanion.insert(
              entityId: entity.id,
              propertyId: entry.key,
              probability: entry.value,
              confidence: Value(entity.propertyConfidence[entry.key] ?? 1),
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
    final rows = await select(games).get();
    final completed = rows
        .where(
          (game) =>
              game.status == domain.GameStatus.won.name ||
              game.status == domain.GameStatus.lost.name,
        )
        .toList();
    final won = completed
        .where((game) => game.status == domain.GameStatus.won.name)
        .length;
    final totalQuestions = completed.fold<int>(
      0,
      (sum, game) => sum + game.questionCount,
    );
    final best = completed.isEmpty
        ? 0
        : completed
              .map((game) => game.questionCount)
              .reduce((a, b) => a < b ? a : b);
    return GameStatistics(
      gamesPlayed: completed.length,
      gamesWon: won,
      gamesLost: completed.length - won,
      averageQuestions: completed.isEmpty
          ? 0
          : totalQuestions / completed.length,
      bestGame: best,
    );
  }

  static String _normalize(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
}

class GameStatistics {
  const GameStatistics({
    required this.gamesPlayed,
    required this.gamesWon,
    required this.gamesLost,
    required this.averageQuestions,
    required this.bestGame,
  });

  final int gamesPlayed;
  final int gamesWon;
  final int gamesLost;
  final double averageQuestions;
  final int bestGame;
  double get accuracy => gamesPlayed == 0 ? 0 : gamesWon / gamesPlayed;
}
