/// Current round state: word, impostor indices (1-based), reveal index.
class GameState {
  String word;
  List<int> impostorIds; // 1-based player indices
  int revealIndex; // current player to reveal (1-based)

  GameState({
    this.word = '',
    List<int>? impostorIds,
    this.revealIndex = 1,
  }) : impostorIds = impostorIds ?? [];

  GameState copyWith({
    String? word,
    List<int>? impostorIds,
    int? revealIndex,
  }) {
    return GameState(
      word: word ?? this.word,
      impostorIds: impostorIds ?? List.from(this.impostorIds),
      revealIndex: revealIndex ?? this.revealIndex,
    );
  }

  /// Reset for new game (same structure, empty).
  static GameState empty() => GameState(
        word: '',
        impostorIds: [],
        revealIndex: 1,
      );
}
