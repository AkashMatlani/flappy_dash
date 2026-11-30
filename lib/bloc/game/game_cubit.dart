import 'dart:developer' as developer;

import 'package:flappy_dash/widget/audio_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'game_state.dart';

class GameCubit extends Cubit<GameState> {
  GameCubit(this._audioHelper) : super(GameState());

  final AudioHelper _audioHelper;
  bool _audioAvailable = false;

  Future<void> initializeAudio() async {
    try {
      await _audioHelper.initialize();
      _audioAvailable = true;
    } catch (error, stackTrace) {
      _audioAvailable = false;
      developer.log(
        'Game audio is unavailable',
        name: 'GameCubit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void startPLaying() {
    if (_audioAvailable) {
      _audioHelper.playBackgroundAudio();
    }
    emit(
      state.copyWith(
        currentPlayingState: PlayingState.playing,
        currentScore: 0,
      ),
    );
  }

  void reset() {
    emit(const GameState());
  }

  void increaseScore() {
    if (_audioAvailable) {
      _audioHelper.playScoreCollectSound();
    }
    emit(state.copyWith(currentScore: state.currentScore + 1));
  }

  void gameOver() {
    emit(state.copyWith(currentPlayingState: PlayingState.gameOver));
  }

  void restartGame() {
    emit(
      state.copyWith(currentPlayingState: PlayingState.idle, currentScore: 0),
    );
  }
}
