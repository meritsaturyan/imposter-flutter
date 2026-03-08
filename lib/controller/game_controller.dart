import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/game_config.dart';
import '../models/game_state.dart';
import '../services/words_service.dart';

/// Armenian numerals 1–15 for display.
const String _armNums = 'ԱԲԳԴԵԶԷԸԹԺԻԼԽԾԿ';

String _toArm(int n) {
  if (n >= 1 && n <= 15) return _armNums[n - 1];
  return n.toString();
}

int _fromArm(String s) {
  if (s.length == 1 && _armNums.contains(s)) return _armNums.indexOf(s) + 1;
  return int.tryParse(s) ?? 1;
}

class GameController extends ChangeNotifier {
  final WordsService wordsService;

  GameController({required this.wordsService});

  GameConfig config = GameConfig();
  GameState state = GameState.empty();
  List<String> playerNames = [];
  String startPlayerName = '';
  String timerDisplay = '00:00';

  bool _secretVisible = false;
  int _remainingSeconds = 0;
  Timer? _timerSubscription;

  bool get secretVisible => _secretVisible;

  void setCategory(String category) {
    config = config.copyWith(category: category);
    notifyListeners();
  }

  void setPlayers(int n) {
    final p = n.clamp(3, 15);
    final imp = config.impostors.clamp(1, p ~/ 2);
    config = config.copyWith(players: p, impostors: imp);
    notifyListeners();
  }

  void setImpostors(int n) {
    final maxImp = config.players ~/ 2;
    config = config.copyWith(impostors: n.clamp(1, maxImp > 0 ? maxImp : 1));
    notifyListeners();
  }

  void setTimerMinutes(int minutes) {
    final allowed = [1, 2, 3, 4, 5, 7, 10];
    final m = allowed.contains(minutes) ? minutes : 2;
    config = config.copyWith(roundMinutes: m);
    notifyListeners();
  }

  String playerDisplayName(int index) {
    if (index >= 1 && index <= playerNames.length) {
      return '${playerNames[index - 1]} (Խաղացող ${_toArm(index)})';
    }
    return 'Խաղացող ${_toArm(index)}';
  }

  void startGameAfterNames() {
    final category = config.category.isEmpty ? 'Բոլորը' : config.category;
    config = config.copyWith(category: category);

    final pool = wordsService.getWordsForCategory(category);
    if (pool.isEmpty) return;

    final rawWord = pool[(DateTime.now().millisecondsSinceEpoch % pool.length)];
    state = state.copyWith(
      word: WordsService.wordWithoutAdjective(rawWord),
      impostorIds: _pickImpostorIds(),
      revealIndex: 1,
    );
    _secretVisible = false;
    notifyListeners();
  }

  List<int> _pickImpostorIds() {
    final ids = List.generate(config.players, (i) => i + 1)..shuffle();
    return ids.take(config.impostors).toList()..sort();
  }

  void toggleSecret() {
    final wasVisible = _secretVisible;
    _secretVisible = !_secretVisible;
    notifyListeners();
    if (wasVisible && !_secretVisible) _nextReveal();
  }

  void _nextReveal() {
    if (state.revealIndex < config.players) {
      state = state.copyWith(revealIndex: state.revealIndex + 1);
      _secretVisible = false;
      notifyListeners();
    } else {
      startRound();
    }
  }

  /// Called when reveal is done and round starts (navigate to RoundPage).
  VoidCallback? onRevealComplete;

  void startRound() {
    _stopTimer();
    _remainingSeconds = config.roundSeconds;
    _updateTimerDisplay();
    onRevealComplete?.call();
    _timerSubscription = Timer.periodic(const Duration(seconds: 1), (_) {
      _remainingSeconds--;
      if (_remainingSeconds <= 0) {
        _remainingSeconds = 0;
        _updateTimerDisplay();
        _stopTimer();
        onRoundTimeRanOut?.call();
        return;
      }
      _updateTimerDisplay();
    });
    notifyListeners();
  }

  void _updateTimerDisplay() {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    timerDisplay = '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    notifyListeners();
  }

  void _stopTimer() {
    _timerSubscription?.cancel();
    _timerSubscription = null;
  }

  /// Call when navigating to VotePage so the round timer pauses.
  void stopRoundTimer() => _stopTimer();

  /// Called when round timer hits 0 (navigate to result / finish round).
  VoidCallback? onRoundTimeRanOut;

  void addPenaltyAndResumeRound() {
    _remainingSeconds += 60;
    _updateTimerDisplay();
    _stopTimer();
    _timerSubscription = Timer.periodic(const Duration(seconds: 1), (_) {
      _remainingSeconds--;
      if (_remainingSeconds <= 0) {
        _remainingSeconds = 0;
        _updateTimerDisplay();
        _stopTimer();
        onRoundTimeRanOut?.call();
        return;
      }
      _updateTimerDisplay();
    });
    notifyListeners();
  }

  /// Parse selected vote string to 1-based player index.
  int parsePlayerIndexFromVote(String selection) {
    if (selection.isEmpty) return -1;
    for (int i = 1; i <= config.players; i++) {
      if (selection == playerDisplayName(i)) return i;
    }
    final part = selection.split(' ').last.replaceAll(RegExp(r'[()]'), '');
    return _fromArm(part);
  }

  bool checkVote(int votedPlayerIndex) {
    return state.impostorIds.contains(votedPlayerIndex);
  }

  void newGame() {
    _stopTimer();
    state = GameState.empty();
    notifyListeners();
  }

  void resetToSetup() {
    _stopTimer();
    notifyListeners();
  }
}
