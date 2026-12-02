import 'dart:async';
import 'dart:developer' as developer;

import 'package:flappy_dash/widget/audio_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'game_state.dart';

class GameCubit extends Cubit<GameState> {
  GameCubit(this._audioHelper) : super(const GameState());

  final AudioHelper _audioHelper;
  bool _audioAvailable = false;
  Future<void>? _audioInitialization;

  Future<void> initializeAudio() {
    return _audioInitialization ??= _initializeAudio();
  }

  Future<void> _initializeAudio() async {
    try {
      await _audioHelper.initialize();
      _audioAvailable = true;
    } catch (error, stackTrace) {
      _audioAvailable = false;
      _audioInitialization = null;
      developer.log(
        'Game audio is unavailable; it will be retried on the next start',
        name: 'GameCubit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void startPLaying() {
    emit(
      state.copyWith(
        currentPlayingState: PlayingState.playing,
        currentScore: 0,
      ),
    );

    // Start initialization directly from the tap/key interaction. Browsers
    // may suspend Web Audio contexts created before a user gesture.
    unawaited(_startBackgroundAudio());
  }

  Future<void> _startBackgroundAudio() async {
    await initializeAudio();
    if (!_audioAvailable || isClosed || !state.currentPlayingState.isPlaying) {
      return;
    }

    try {
      _audioHelper.playBackgroundAudio();
    } catch (error, stackTrace) {
      developer.log(
        'Could not start background audio',
        name: 'GameCubit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void reset() {
    emit(const GameState());
  }

  void increaseScore() {
    if (_audioAvailable) {
      try {
        _audioHelper.playScoreCollectSound();
      } catch (error, stackTrace) {
        developer.log(
          'Could not play score sound',
          name: 'GameCubit',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    emit(state.copyWith(currentScore: state.currentScore + 1));
  }

  void gameOver() {
    if (!state.currentPlayingState.isPlaying) return;

    if (_audioAvailable) {
      _audioHelper.stopBackgroundAudio();
    }
    emit(state.copyWith(currentPlayingState: PlayingState.gameOver));
  }

  void restartGame() {
    emit(
      state.copyWith(currentPlayingState: PlayingState.idle, currentScore: 0),
    );
  }
}
