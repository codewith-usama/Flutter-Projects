import 'bayesian_updater.dart';
import 'candidate_ranker.dart';
import 'engine_config.dart';
import 'entropy_calculator.dart';
import 'guess_strategy.dart';
import 'models.dart';
import 'question_selector.dart';

class TwentyQEngine {
  TwentyQEngine({
    required List<KnowledgeEntity> entities,
    required List<KnowledgeProperty> properties,
    this.config = const EngineConfig(),
  }) : _entities = List.unmodifiable(entities),
       _properties = List.unmodifiable(properties),
       _ranker = const CandidateRanker(),
       _entropy = const EntropyCalculator() {
    _updater = BayesianUpdater(config, _ranker);
    _selector = QuestionSelector(_entropy, _ranker);
    _guessStrategy = GuessStrategy(config);
  }

  final List<KnowledgeEntity> _entities;
  final List<KnowledgeProperty> _properties;
  final EngineConfig config;
  final CandidateRanker _ranker;
  final EntropyCalculator _entropy;
  late final BayesianUpdater _updater;
  late final QuestionSelector _selector;
  late final GuessStrategy _guessStrategy;

  GameSession? _session;
  GameSession get session => _session!;
  double get currentEntropy => _entropy.calculateEntropy(
    session.candidates.map((candidate) => candidate.probability),
  );

  GameAction startGame({String? id, DateTime? now}) {
    final priors = _ranker.normalizeAndRank(
      _entities.map(
        (entity) => Candidate(
          entity: entity,
          probability: entity.popularity.clamp(0.05, 1),
        ),
      ),
    );
    _session = GameSession(
      id: id ?? '${(now ?? DateTime.now()).microsecondsSinceEpoch}',
      startedAt: now ?? DateTime.now(),
      turn: 1,
      candidates: priors,
      askedPropertyIds: const {},
      answers: const {},
      rejectedEntityIds: const {},
      status: GameStatus.inProgress,
    );
    return nextAction();
  }

  GameAction nextAction() {
    final current = session;
    if (current.status == GameStatus.won) {
      return GameWon(turn: current.turn, candidate: current.candidates.first);
    }
    if (current.status != GameStatus.inProgress || current.candidates.isEmpty) {
      return GameLost(turn: current.turn);
    }
    final eligible = current.candidates
        .where(
          (candidate) =>
              !current.rejectedEntityIds.contains(candidate.entity.id),
        )
        .toList();
    if (eligible.isEmpty) return _lose();

    if (_guessStrategy.shouldGuess(eligible) ||
        current.turn >= config.maxTurns) {
      final guess = eligible.first;
      _session = current.copyWith(guessedEntityId: guess.entity.id);
      return MakeGuess(turn: current.turn, candidate: guess);
    }

    final active = current.candidates
        .take(config.activeCandidateLimit)
        .toList(growable: false);
    final questions = _selector.rankQuestions(
      candidates: active,
      properties: _properties,
      askedPropertyIds: current.askedPropertyIds,
    );
    if (questions.isEmpty ||
        questions.first.informationGain < config.minimumInformationGain) {
      final guess = eligible.first;
      _session = current.copyWith(guessedEntityId: guess.entity.id);
      return MakeGuess(turn: current.turn, candidate: guess);
    }
    final selected = questions.first;
    return AskQuestion(
      turn: current.turn,
      property: selected.property,
      informationGain: selected.informationGain,
      alternatives: questions.take(5).toList(growable: false),
    );
  }

  GameAction submitAnswer(int propertyId, GameAnswer answer) {
    final current = session;
    if (current.status != GameStatus.inProgress) return nextAction();
    final asked = {...current.askedPropertyIds, propertyId};
    final answers = {...current.answers, propertyId: answer};
    final candidates = _updater.update(current.candidates, propertyId, answer);
    _session = current.copyWith(
      turn: current.turn + 1,
      candidates: candidates,
      askedPropertyIds: asked,
      answers: answers,
      clearGuess: true,
    );
    return nextAction();
  }

  GameAction submitGuessResult(int entityId, bool correct) {
    final current = session;
    final candidate = current.candidates.firstWhere(
      (item) => item.entity.id == entityId,
      orElse: () => current.candidates.first,
    );
    if (correct) {
      _session = current.copyWith(
        status: GameStatus.won,
        guessedEntityId: candidate.entity.id,
      );
      return GameWon(turn: current.turn, candidate: candidate);
    }
    if (current.turn >= config.maxTurns) return _lose();

    final reduced = current.candidates.map(
      (item) => item.entity.id == entityId
          ? item.copyWith(
              probability: item.probability * config.probabilityFloor,
            )
          : item,
    );
    _session = current.copyWith(
      turn: current.turn + 1,
      candidates: _ranker.normalizeAndRank(reduced),
      rejectedEntityIds: {...current.rejectedEntityIds, entityId},
      clearGuess: true,
    );
    return nextAction();
  }

  GameAction abandon() {
    _session = session.copyWith(status: GameStatus.abandoned);
    return GameLost(turn: session.turn);
  }

  GameLost _lose() {
    _session = session.copyWith(status: GameStatus.lost);
    return GameLost(turn: session.turn);
  }
}
