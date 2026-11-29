enum GameAnswer { yes, probably, unknown, probablyNot, no }

enum GameStatus { inProgress, won, lost, abandoned }

class KnowledgeProperty {
  const KnowledgeProperty({
    required this.id,
    required this.key,
    required this.question,
  });

  final int id;
  final String key;
  final String question;
}

class KnowledgeEntity {
  const KnowledgeEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.popularity,
    required this.properties,
    this.propertyConfidence = const {},
  });

  final int id;
  final String name;
  final String category;
  final double popularity;
  final Map<int, double> properties;
  final Map<int, double> propertyConfidence;

  /// Missing knowledge is neutral, never false.
  double probabilityFor(int propertyId) => properties[propertyId] ?? 0.5;

  double confidenceFor(int propertyId) =>
      propertyConfidence[propertyId] ??
      (properties.containsKey(propertyId) ? 1 : 0);
}

class Candidate {
  const Candidate({required this.entity, required this.probability});

  final KnowledgeEntity entity;
  final double probability;

  Candidate copyWith({double? probability}) =>
      Candidate(entity: entity, probability: probability ?? this.probability);
}

class GameSession {
  const GameSession({
    required this.id,
    required this.startedAt,
    required this.turn,
    required this.candidates,
    required this.askedPropertyIds,
    required this.answers,
    required this.rejectedEntityIds,
    required this.status,
    this.guessedEntityId,
  });

  final String id;
  final DateTime startedAt;
  final int turn;
  final List<Candidate> candidates;
  final Set<int> askedPropertyIds;
  final Map<int, GameAnswer> answers;
  final Set<int> rejectedEntityIds;
  final GameStatus status;
  final int? guessedEntityId;

  GameSession copyWith({
    int? turn,
    List<Candidate>? candidates,
    Set<int>? askedPropertyIds,
    Map<int, GameAnswer>? answers,
    Set<int>? rejectedEntityIds,
    GameStatus? status,
    int? guessedEntityId,
    bool clearGuess = false,
  }) => GameSession(
    id: id,
    startedAt: startedAt,
    turn: turn ?? this.turn,
    candidates: candidates ?? this.candidates,
    askedPropertyIds: askedPropertyIds ?? this.askedPropertyIds,
    answers: answers ?? this.answers,
    rejectedEntityIds: rejectedEntityIds ?? this.rejectedEntityIds,
    status: status ?? this.status,
    guessedEntityId: clearGuess
        ? null
        : (guessedEntityId ?? this.guessedEntityId),
  );
}

sealed class GameAction {
  const GameAction({required this.turn});
  final int turn;
}

class AskQuestion extends GameAction {
  const AskQuestion({
    required super.turn,
    required this.property,
    required this.informationGain,
    required this.alternatives,
  });

  final KnowledgeProperty property;
  final double informationGain;
  final List<QuestionScore> alternatives;
}

class MakeGuess extends GameAction {
  const MakeGuess({required super.turn, required this.candidate});
  final Candidate candidate;
}

class GameWon extends GameAction {
  const GameWon({required super.turn, required this.candidate});
  final Candidate candidate;
}

class GameLost extends GameAction {
  const GameLost({required super.turn});
}

class QuestionScore {
  const QuestionScore({required this.property, required this.informationGain});
  final KnowledgeProperty property;
  final double informationGain;
}
