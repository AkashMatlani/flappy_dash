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
      // Keep the first obstacle aligned with the player's spawn position.
      // Later gaps vary, but stay within a range the player can reach.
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

  void _removeLastPipes() {
    final pipes = children.whereType<PipePair>();
    final shouldBeRemoved = max(pipes.length - 10, 0);
    pipes.take(shouldBeRemoved).forEach((pipe) {
      pipe.removeFromParent();
    });
  }

  void _resetRound() {
    _dash.reset();
    removeAll(children.whereType<PipePair>().toList());
    _generatePipes(fromX: 350, centerFirstPipe: true);
  }

  /// Resets the world when the player presses the game-over overlay button.
  /// The next tap/Space press starts the new round.
  void prepareRestart() {
    _resetRound();
    bloc.restartGame();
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
      bloc.reset();
    }
    if (bloc.state.currentPlayingState.isIdle) {
      bloc.startPLaying();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (bloc.state.currentPlayingState.isPlaying &&
        _dash.x >= _lastPipe.x) {
      _generatePipes(fromX: _pipeDistance);
      _removeLastPipes();
    }
    game.camera.viewfinder.zoom = 1.0;
  }
}
