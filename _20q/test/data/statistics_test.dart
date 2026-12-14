import 'package:_20q/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ({bool aiWon, int questions}) ai(int q) => (aiWon: true, questions: q);
  ({bool aiWon, int questions}) you(int q) => (aiWon: false, questions: q);

  test('scores, streaks and fastest win', () {
    final stats = GameStatistics.fromResults([
      ai(12),
      ai(7),
      you(20),
      you(20),
      you(20),
      ai(9),
    ]);
    expect(stats.aiWins, 3);
    expect(stats.playerWins, 3);
    expect(stats.bestGame, 7);
    expect(stats.bestAiStreak, 2);
    expect(stats.bestPlayerStreak, 3);
    expect(stats.currentStreak, 1);
    expect(stats.streakHolderIsAi, isTrue);
    expect(stats.rank.title, 'Puzzle Master');
  });

  test('empty record', () {
    final stats = GameStatistics.fromResults(const []);
    expect(stats.gamesPlayed, 0);
    expect(stats.currentStreak, 0);
    expect(stats.rank.title, 'Open Book');
    expect(stats.rank.nextAt, 1);
  });

  test('ranks climb with wins', () {
    expect(PlayerRank.forWins(0).title, 'Open Book');
    expect(PlayerRank.forWins(2).title, 'Riddler');
    expect(PlayerRank.forWins(10).title, 'Mind Bender');
    expect(PlayerRank.forWins(50).nextAt, isNull);
  });
}
