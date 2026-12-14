import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_connection.dart';
import '../../../../data/knowledge_bundle.dart';
import '../../../../engine/models.dart';
import '../../../../engine/twenty_q_engine.dart';
import '../../../ai/domain/entity_profiler.dart';
import '../../../ai/domain/local_llm.dart';
import '../../../ai/domain/personality.dart';
import '../../../ai/presentation/ai_providers.dart';
import '../../../feedback/game_feedback.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(openDatabaseConnection());
  ref.onDispose(database.close);
  return database;
});

const knowledgeAsset = 'assets/knowledge/knowledge.json';

/// The knowledge base shipped with the app, or the curated seed if the
/// generated asset is missing or unreadable.
final knowledgeBundleProvider = FutureProvider<KnowledgeBundle>((ref) async {
  try {
    final text = await rootBundle.loadString(knowledgeAsset);
    return KnowledgeBundle.fromJson(jsonDecode(text) as Map<String, dynamic>);
  } catch (_) {
    return KnowledgeBundle.seed();
  }
});

/// Completes once the database holds the current knowledge base.
final databaseReadyProvider = FutureProvider<AppDatabase>((ref) async {
  final database = ref.watch(databaseProvider);
  await database.initialize(await ref.watch(knowledgeBundleProvider.future));
  return database;
});

final statisticsProvider = FutureProvider<GameStatistics>((ref) async {
  final database = await ref.watch(databaseReadyProvider.future);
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
    this.taughtEntity,
    this.followUps = const [],
    this.knownNames = const [],
    this.hostLine,
    this.learningMore = false,
  });

  final GameAction? action;
  final GameSession? session;
  final double entropy;
  final bool unknownEntitySaved;

  /// What the player taught after a loss, once saved.
  final TaughtEntity? taughtEntity;

  /// Questions still to ask about [taughtEntity] to set it apart from the
  /// things the engine confused it with.
  final List<KnowledgeProperty> followUps;

  /// Every entity the engine knows, for answer suggestions after a loss.
  final List<String> knownNames;

  /// What the host says about the current action, once it has decided.
  final String? hostLine;

  /// The on-device model is filling in facts about a taught entity.
  final bool learningMore;

  GameViewState copyWith({String? hostLine, bool? learningMore}) =>
      GameViewState(
        action: action,
        session: session,
        entropy: entropy,
        unknownEntitySaved: unknownEntitySaved,
        taughtEntity: taughtEntity,
        followUps: followUps,
        knownNames: knownNames,
        hostLine: hostLine ?? this.hostLine,
        learningMore: learningMore ?? this.learningMore,
      );
}

class GameController extends AsyncNotifier<GameViewState> {
  late final AppDatabase _database;
  late TwentyQEngine _engine;
  List<String> _knownNames = const [];
  bool _knowledgeChanged = false;

  @override
  Future<GameViewState> build() async {
    _database = await ref.watch(databaseReadyProvider.future);
    await _loadKnowledge();
    return const GameViewState();
  }

  Future<void> _loadKnowledge() async {
    final knowledge = await _database.loadKnowledge();
    _engine = TwentyQEngine(
      entities: knowledge.entities,
      properties: knowledge.properties,
    );
    _knownNames = knowledge.entities.map((entity) => entity.name).toList()
      ..sort();
    _knowledgeChanged = false;
  }

  Future<void> startGame() async {
    // Pick up anything learned in the previous game.
    if (_knowledgeChanged) await _loadKnowledge();
    final action = _engine.startGame();
    await _database.createGame(_engine.session);
    _show(action);
  }

  Future<void> answer(GameAnswer answer) async {
    final action = state.value?.action;
    if (action is! AskQuestion) return;
    ref.read(gameFeedbackProvider)(Cue.answer);
    await _database.saveAnswer(
      gameId: _engine.session.id,
      propertyId: action.property.id,
      answer: answer,
      questionNumber: action.turn,
    );
    final next = _engine.submitAnswer(action.property.id, answer);
    if (next is GameLost) {
      await _database.completeGame(_engine.session);
      ref.invalidate(statisticsProvider);
    }
    _show(next);
  }

  Future<void> confirmGuess(bool correct) async {
    final action = state.value?.action;
    if (action is! MakeGuess) return;
    final next = _engine.submitGuessResult(action.candidate.entity.id, correct);
    if (!correct && next is! GameLost) {
      ref.read(gameFeedbackProvider)(Cue.wrong);
    }
    if (next is GameWon) {
      await _database.learnFromGame(
        entityId: action.candidate.entity.id,
        answers: _engine.session.answers,
      );
      _knowledgeChanged = true;
    }
    if (next is GameWon || next is GameLost) {
      await _database.completeGame(_engine.session);
      ref.invalidate(statisticsProvider);
    }
    _show(next);
  }

  Future<void> submitUnknown(String name) async {
    if (name.trim().isEmpty) return;
    final answers = _engine.session.answers;
    final taught = await _database.teachEntity(name, answers);
    _knowledgeChanged = true;
    _showTaught(taught, _engine.followUpQuestions(excludeEntityId: taught.id));
    final llm = ref.read(activeLlmProvider);
    if (llm != null && taught.isNew) unawaited(_profile(llm, taught, answers));
  }

  /// Asks the on-device model about a newly taught entity in the background
  /// and stores its answers where the player's answers left gaps.
  Future<void> _profile(
    LocalLlm llm,
    TaughtEntity taught,
    Map<int, GameAnswer> answers,
  ) async {
    _setLearningMore(true);
    try {
      final knowledge = await _database.loadKnowledge();
      final entity = knowledge.entities.firstWhere((e) => e.id == taught.id);
      final facts = await EntityProfiler(llm).profile(
        name: taught.name,
        category: entity.category,
        entities: knowledge.entities,
        properties: knowledge.properties,
        known: {...answers.keys, ...entity.properties.keys},
      );
      await _database.addGeneratedFacts(taught.id, facts);
      _knowledgeChanged = true;
    } catch (_) {
      // The player's own answers are already saved; profiling is a bonus.
    } finally {
      _setLearningMore(false);
    }
  }

  void _setLearningMore(bool value) {
    final current = state.value;
    if (current?.taughtEntity != null) {
      state = AsyncData(current!.copyWith(learningMore: value));
    }
  }

  /// Records the player's answer to a follow-up question about the entity
  /// they just taught, then moves to the next one.
  Future<void> answerFollowUp(GameAnswer answer) async {
    final current = state.value;
    final taught = current?.taughtEntity;
    if (current == null || taught == null || current.followUps.isEmpty) {
      return;
    }
    await _database.learnFromGame(
      entityId: taught.id,
      answers: {current.followUps.first.id: answer},
    );
    _showTaught(taught, current.followUps.skip(1).toList());
  }

  void skipFollowUps() {
    final taught = state.value?.taughtEntity;
    if (taught != null) _showTaught(taught, const []);
  }

  void _showTaught(TaughtEntity taught, List<KnowledgeProperty> followUps) {
    state = AsyncData(
      GameViewState(
        hostLine: state.value?.hostLine,
        learningMore: state.value?.learningMore ?? false,
        action: state.value?.action,
        session: _engine.session,
        entropy: _engine.currentEntropy,
        unknownEntitySaved: true,
        taughtEntity: taught,
        followUps: followUps,
        knownNames: _knownNames,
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

  /// Shows [action] and, for guesses and game ends, lets the host comment.
  void _show(GameAction action) {
    state = AsyncData(_view(action));
    final cue = switch (action) {
      MakeGuess() => Cue.guess,
      GameWon() => Cue.aiWin,
      GameLost() => Cue.playerWin,
      AskQuestion() => null,
    };
    if (cue != null) ref.read(gameFeedbackProvider)(cue);
    final moment = switch (action) {
      MakeGuess(:final candidate) =>
        candidate.probability >= 0.85
            ? Moment.guessConfident
            : Moment.guessUnsure,
      GameWon() => Moment.won,
      GameLost() => Moment.lost,
      AskQuestion() => null,
    };
    if (moment == null) return;
    final subject = switch (action) {
      MakeGuess(:final candidate) => candidate.entity.name,
      GameWon(:final candidate) => candidate.entity.name,
      _ => null,
    };
    unawaited(
      Personality(
        llm: ref.read(activeLlmProvider),
      ).line(moment, subject: subject).then((line) {
        final current = state.value;
        if (current != null && identical(current.action, action)) {
          state = AsyncData(current.copyWith(hostLine: line));
        }
      }),
    );
  }

  GameViewState _view(GameAction action) => GameViewState(
    action: action,
    session: _engine.session,
    entropy: _engine.currentEntropy,
    knownNames: _knownNames,
  );
}
