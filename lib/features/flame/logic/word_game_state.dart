part of 'word_game_cubit.dart';

class WordGameState {
  final List<String> discoveredWords;
  final String currentDraft;
  final List<String> targetWords; // e.g., ['CAT', 'ACT']
  final WordStatus status;
  final String lastSubmittedWord;

  WordGameState({
    required this.discoveredWords,
    this.currentDraft = '',
    required this.targetWords,
    required this.status,
    required this.lastSubmittedWord,
  });
}
