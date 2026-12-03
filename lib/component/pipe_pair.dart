import 'package:flame/components.dart';
import 'package:flame_bloc/flame_bloc.dart';
import 'package:flappy_dash/bloc/game/game_cubit.dart';
import 'package:flappy_dash/bloc/game/game_state.dart';
import 'package:flappy_dash/component/pipe.dart';

class PipePair extends PositionComponent
    with FlameBlocReader<GameCubit, GameState> {
  PipePair({required super.position, this.gap = 200.0, this.speed = 200});

  final double gap;
  final double speed;

  // Pipes are 82 px wide and centered on the pair's x coordinate.
  // Award the point only after the trailing edge clears Dash at x = 0.
  static const double _halfPipeWidth = 41.0;
  bool _hasScored = false;

  void resetForRound({required Vector2 position}) {
    this.position.setFrom(position);
    _hasScored = false;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    addAll([
      Pipe(isFlipped: false, position: Vector2(0, gap / 2)),
      Pipe(isFlipped: true, position: Vector2(0, -(gap / 2))),
    ]);
  }

  @override
  void update(double dt) {
    if (bloc.state.currentPlayingState == PlayingState.playing) {
      position.x -= speed * dt;
      if (!_hasScored && position.x + _halfPipeWidth < 0) {
        _hasScored = true;
        bloc.increaseScore();
      }
    }
    super.update(dt);
  }
}
