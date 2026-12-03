import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_bloc/flame_bloc.dart';
import 'package:flappy_dash/component/pipe_pair.dart';

import '../bloc/game/game_cubit.dart';
import '../bloc/game/game_state.dart';
import '../flappy_dash_game.dart';
import 'dash.dart';
import 'dash_parallax_background.dart';

class FlappyDashRootComponent extends Component
    with
        HasGameReference<FlappyDashGame>,
        FlameBlocReader<GameCubit, GameState> {
  late Dash _dash;
  late PipePair _lastPipe;
  static const _pipeDistance = 400.0;
  bool _sawGameOver = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(DashParallaxBackground());
    add(_dash = Dash());
    _generatePipes(fromX: 350, centerFirstPipe: true);
  }

  void _generatePipes({
    int count = 5,
    double fromX = 0.0,
    bool centerFirstPipe = false,
  }) {
    for (var i = 0; i < count; i++) {
      // Keep the first gap reachable from the spawn point. Later gaps vary
      // within a smaller range so they remain playable.
      final y = centerFirstPipe && i == 0
          ? 0.0
          : (Random().nextDouble() * 300) - 150;
      add(
        _lastPipe = PipePair(
          position: Vector2(fromX + (i * _pipeDistance), y),
        ),
      );
    }
  }

  void _resetRound() {
    _dash.reset();
    final pipes = children.whereType<PipePair>().toList();
    for (var i = 0; i < pipes.length; i++) {
      if (i < 5) {
        pipes[i].resetForRound(
          position: Vector2(350 + (i * _pipeDistance), i == 0
              ? 0.0
              : (Random().nextDouble() * 300) - 150),
        );
      } else {
        pipes[i].removeFromParent();
      }
    }
    if (pipes.length < 5) {
      _generatePipes(fromX: 350 + (pipes.length * _pipeDistance), count: 5 - pipes.length);
    }
    _lastPipe = children.whereType<PipePair>().last;
  }

  void _removeLastPipes() {
    final pipes = children.whereType<PipePair>();
    final shouldBeRemoved = max(pipes.length - 10, 0);
    pipes.take(shouldBeRemoved).forEach((pipe) {
      pipe.removeFromParent();
    });
  }

  void onSpaceDown() {
    _checkToStart();
    _dash.jump();
  }

  void onTapDown(TapDownEvent event) {
    _checkToStart();
    _dash.jump();
  }

  void _checkToStart() {
    if (bloc.state.currentPlayingState == PlayingState.gameOver) {
      _resetRound();
      _sawGameOver = false;
      bloc.reset();
    }
    if (bloc.state.currentPlayingState.isIdle) {
      bloc.startPLaying();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // The Flutter PLAY AGAIN button changes gameOver -> idle in the cubit.
    // Observe that transition here so the Flame world is reset as well,
    // without coupling the overlay widget to game-world internals.
    if (bloc.state.currentPlayingState == PlayingState.gameOver) {
      _sawGameOver = true;
    } else if (bloc.state.currentPlayingState.isIdle && _sawGameOver) {
      _resetRound();
      _sawGameOver = false;
    }

    // Keep a continuous stream of pipes ahead of the player. Waiting
    // until the last (farthest) pipe reaches Dash leaves a long empty stretch
    // after the first set has already passed.
    if (bloc.state.currentPlayingState.isPlaying && _lastPipe.x <= 600) {
      _generatePipes(fromX: _lastPipe.x + _pipeDistance);
      _removeLastPipes();
    }
    game.camera.viewfinder.zoom = 1.0;
  }
}
