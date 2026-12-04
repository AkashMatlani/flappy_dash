import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_bloc/flame_bloc.dart';
import 'package:flappy_dash/bloc/game/game_cubit.dart';
import 'package:flappy_dash/bloc/game/game_state.dart';
import 'package:flappy_dash/component/pipe.dart';
import 'package:flappy_dash/flappy_dash_game.dart';

class Dash extends PositionComponent
    with
        CollisionCallbacks,
        HasGameReference<FlappyDashGame>,
        FlameBlocReader<GameCubit, GameState> {
  Dash()
    : super(
        position: Vector2(0, 0),
        size: Vector2(40, 40),
        anchor: Anchor.center,
        priority: 10,
      );

  late Sprite _dashSprite;
  final Vector2 _gravity = Vector2(0, 1200.0);
  Vector2 _velocity = Vector2(0, 0);
  final Vector2 _jumpForce = Vector2(0, -500);

  // The game camera uses a fixed 600 x 1000 world, centered at (0, 0).
  static const double _halfWorldHeight = 500;

  // Ignore unusually long frame gaps so a startup hitch cannot consume the
  // first jump before the player sees it. Normal 60 FPS updates are unchanged.
  static const double _maxPhysicsDelta = 1 / 30;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _dashSprite = await Sprite.load('dash.png');
    final radius = size.x / 2;
    final center = size / 2;
    add(
      CircleHitbox(
        radius: radius * 0.75,
        position: center * 1.1,
        anchor: Anchor.center,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (bloc.state.currentPlayingState.isNotPlaying) {
      return;
    }
    final physicsDt = dt.clamp(0.0, _maxPhysicsDelta).toDouble();
    _velocity += _gravity * physicsDt;
    position += _velocity * physicsDt;

    final top = position.y - size.y / 2;
    final bottom = position.y + size.y / 2;
    if (bottom > _halfWorldHeight || top < -_halfWorldHeight) {
      bloc.gameOver();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    _dashSprite.render(canvas, size: size);
  }

  void reset() {
    position.setZero();
    _velocity = Vector2.zero();
  }

  void jump() {
    if (bloc.state.currentPlayingState.isNotPlaying) {
      return;
    }
    _velocity = _jumpForce;
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    if (bloc.state.currentPlayingState.isNotPlaying) {
      return;
    }
    if (other is Pipe) {
      bloc.gameOver();
    }
  }
}
