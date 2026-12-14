import 'package:_20q/core/database/app_database.dart';
import 'package:_20q/data/knowledge_bundle.dart';
import 'package:_20q/engine/models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('seeds knowledge and persists results and unknown entities', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.initialize();
    final knowledge = await database.loadKnowledge();
    expect(knowledge.entities.length, 100);
    expect(knowledge.properties.length, 106);

    final session = GameSession(
      id: 'database-test',
      startedAt: DateTime(2026),
      turn: 3,
      candidates: const [],
      askedPropertyIds: const {1},
      answers: const {1: GameAnswer.yes},
      rejectedEntityIds: const {},
      status: GameStatus.won,
      guessedEntityId: 1,
    );
    await database.createGame(session.copyWith(status: GameStatus.inProgress));
    await database.saveAnswer(
      gameId: session.id,
      propertyId: 1,
      answer: GameAnswer.yes,
      questionNumber: 1,
    );
    await database.completeGame(session);
    await database.recordUnknownEntity('New Thing');
    await database.recordUnknownEntity('new thing');

    final statistics = await database.getStatistics();
    expect(statistics.gamesPlayed, 1);
    expect(statistics.gamesWon, 1);
    final unknown = await database.select(database.unknownEntities).getSingle();
    expect(unknown.timesEntered, 2);
  });

  test('learns from wins and is taught new entities', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.initialize();
    final knowledge = await database.loadKnowledge();
    final ids = {for (final p in knowledge.properties) p.key: p.id};

    // Teaching a known name corrects that entity rather than duplicating it.
    final lion = await database.teachEntity('  lion ', {
      ids['nocturnal']!: GameAnswer.yes,
    });
    expect(lion.isNew, isFalse);
    expect(lion.name, 'Lion');

    // A new name becomes an entity in the category the player confirmed.
    final hedgehog = await database.teachEntity('Hedgehog', {
      ids['animal']!: GameAnswer.yes,
      ids['nocturnal']!: GameAnswer.yes,
      ids['can_fly']!: GameAnswer.no,
      ids['living']!: GameAnswer.unknown,
    });
    expect(hedgehog.isNew, isTrue);

    final reloaded = await database.loadKnowledge();
    expect(reloaded.entities.length, knowledge.entities.length + 1);
    final learned = reloaded.entities.firstWhere((e) => e.id == hedgehog.id);
    expect(learned.category, 'animal');
    expect(learned.probabilityFor(ids['nocturnal']!), greaterThan(0.5));
    expect(learned.probabilityFor(ids['can_fly']!), lessThan(0.5));
    expect(learned.properties.containsKey(ids['living']), isFalse);
    final updatedLion = reloaded.entities.firstWhere((e) => e.id == lion.id);
    expect(updatedLion.probabilityFor(ids['nocturnal']!), greaterThan(0.5));
  });

  test('newer knowledge bundle syncs without losing learned facts', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.initialize();
    final seed = KnowledgeBundle.seed();
    final ids = {for (final p in seed.properties) p.key: p.id};

    final lion = seed.entities.firstWhere((e) => e.name == 'Lion');
    await database.learnFromGame(
      entityId: lion.id,
      answers: {ids['nocturnal']!: GameAnswer.yes},
    );
    final taught = await database.teachEntity('Hedgehog', {
      ids['animal']!: GameAnswer.yes,
    });
    expect(taught.id, AppDatabase.firstLearnedEntityId);

    // Version 2 adds Hedgehog and Otter and claims lions are not nocturnal.
    KnowledgeEntity animal(int id, String name, Map<int, double> facts) =>
        KnowledgeEntity(
          id: id,
          name: name,
          category: 'animal',
          popularity: 0.5,
          properties: facts,
        );
    final update = KnowledgeBundle(
      version: 2,
      properties: seed.properties,
      entities: [
        for (final e in seed.entities)
          e.name == 'Lion'
              ? animal(e.id, 'Lion', {...e.properties, ids['nocturnal']!: 0})
              : e,
        animal(101, 'Hedgehog', {ids['has_thorns'] ?? 1: 1}),
        animal(102, 'Otter', {ids['aquatic']!: 1}),
      ],
      sources: const {101: 'llm', 102: 'llm'},
    );
    await database.initialize(update);
    await database.initialize(update); // Same version again is a no-op.

    final knowledge = await database.loadKnowledge();
    expect(knowledge.entities.length, 102);
    final names = knowledge.entities.map((e) => e.name).toList();
    expect(names.where((n) => n == 'Hedgehog'), hasLength(1));
    expect(names, contains('Otter'));
    // The bundle's Hedgehog merged into the one the player taught.
    final hedgehog = knowledge.entities.firstWhere((e) => e.name == 'Hedgehog');
    expect(hedgehog.id, taught.id);
    // The player's answer about lions survived the bundle's opposite claim.
    final syncedLion = knowledge.entities.firstWhere((e) => e.id == lion.id);
    expect(syncedLion.probabilityFor(ids['nocturnal']!), greaterThan(0.5));
  });
}
