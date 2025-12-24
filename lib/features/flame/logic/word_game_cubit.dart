import 'package:bloc/bloc.dart';

part 'word_game_state.dart';

enum WordStatus { idle, success, wrong }

class WordGameCubit extends Cubit<WordGameState> {
  WordGameCubit(List<String> targets)
    : super(
        WordGameState(
          discoveredWords: [],
          targetWords: targets,
          status: WordStatus.idle,
          lastSubmittedWord: '',
        ),
      );

  void updateDraft(String letter) {
    emit(
      WordGameState(
        discoveredWords: state.discoveredWords,
        targetWords: state.targetWords,
        currentDraft: state.currentDraft + letter, status: WordStatus.idle, lastSubmittedWord: '',
      ),
    );
  }

  void submitWord() {
    if (state.targetWords.contains(state.currentDraft) &&
        !state.discoveredWords.contains(state.currentDraft)) {
      // Logic for correct word
      final newList = List<String>.from(state.discoveredWords)
        ..add(state.currentDraft);
      emit(
        WordGameState(
          discoveredWords: newList,
          targetWords: state.targetWords,
          currentDraft: state.currentDraft, status: WordStatus.success, lastSubmittedWord: state.currentDraft,
        ),
      );
    } else {
      // Logic for wrong word
      emit(
        WordGameState(
          discoveredWords: state.discoveredWords,
          targetWords: state.targetWords,
          currentDraft: state.currentDraft, status: WordStatus.wrong, lastSubmittedWord: state.currentDraft,
        ),
      );
    }
  }
}
