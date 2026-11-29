import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_connection.dart';
import '../../../../engine/models.dart';
import '../../../../engine/twenty_q_engine.dart';
import '../../data/drift_knowledge_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(openDatabaseConnection());
  ref.onDispose(database.close);
  return database;
});

final statisticsProvider = FutureProvider<GameStatistics>((ref) async {
  final database = ref.watch(databaseProvider);
  await database.initialize();
  return database.getStatistics();
});

final gameControllerProvider =
    AsyncNotifierProvider<GameController, GameViewState>(GameController.new);

class GameViewState {
  const GameViewState({
    this.action,
    this.session,
    this.entropy = 0,
    this.unknownEntitySaved = false,
  });

  final GameAction? action;
  final GameSession? session;
  final double entropy;
  final bool unknownEntitySaved;
}

class GameController extends AsyncNotifier<GameViewState> {
  late final AppDatabase _database;
  late final TwentyQEngine _engine;

  @override
  Future<GameViewState> build() async {
    _database = ref.watch(databaseProvider);
    await _database.initialize();
    final repository = DriftKnowledgeRepository(_database);
    final entities = await repository.getInitialCandidates();
    final properties = await repository.getAvailableProperties();
    _engine = TwentyQEngine(entities: entities, properties: properties);
    return const GameViewState();
  }

  Future<void> startGame() async {
    final action = _engine.startGame();
    await _database.createGame(_engine.session);
    state = AsyncData(_view(action));
  }

  Future<void> answer(GameAnswer answer) async {
    final action = state.value?.action;
    if (action is! AskQuestion) return;
    await _database.saveAnswer(
      gameId: _engine.session.id,
      propertyId: action.property.id,
      answer: answer,
      questionNumber: action.turn,
    );
    final next = _engine.submitAnswer(action.property.id, answer);
    if (next is GameLost) await _database.completeGame(_engine.session);
    state = AsyncData(_view(next));
  }

  Future<void> confirmGuess(bool correct) async {
    final action = state.value?.action;
    if (action is! MakeGuess) return;
    final next = _engine.submitGuessResult(action.candidate.entity.id, correct);
    if (next is GameWon || next is GameLost) {
      await _database.completeGame(_engine.session);
      ref.invalidate(statisticsProvider);
    }
    state = AsyncData(_view(next));
  }

  Future<void> submitUnknown(String name) async {
    if (name.trim().isEmpty) return;
    await _database.recordUnknownEntity(name);
    state = AsyncData(
      GameViewState(
        action: state.value?.action,
        session: _engine.session,
        entropy: _engine.currentEntropy,
        unknownEntitySaved: true,
      ),
    );
  }

  Future<void> abandon() async {
    if (_engine.session.status != GameStatus.inProgress) return;
    _engine.abandon();
    await _database.completeGame(_engine.session);
    ref.invalidate(statisticsProvider);
    state = const AsyncData(GameViewState());
  }

  GameViewState _view(GameAction action) => GameViewState(
    action: action,
    session: _engine.session,
    entropy: _engine.currentEntropy,
  );
}
