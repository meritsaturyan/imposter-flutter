/// Game configuration (category, players count, impostors, timer).
class GameConfig {
  String category;
  int players;
  int impostors;
  int roundMinutes;
  int get roundSeconds => roundMinutes * 60;

  GameConfig({
    this.category = 'Բոլորը',
    this.players = 4,
    this.impostors = 1,
    this.roundMinutes = 2,
  });

  GameConfig copyWith({
    String? category,
    int? players,
    int? impostors,
    int? roundMinutes,
  }) {
    return GameConfig(
      category: category ?? this.category,
      players: players ?? this.players,
      impostors: impostors ?? this.impostors,
      roundMinutes: roundMinutes ?? this.roundMinutes,
    );
  }
}
