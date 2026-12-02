import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flappy_dash/bloc/game/game_cubit.dart';
import 'package:flappy_dash/bloc/game/game_state.dart';
import 'package:flappy_dash/component/dash.dart';
import 'package:flappy_dash/component/flappy_dash_root_component.dart';
import 'package:flappy_dash/component/pipe_pair.dart';
import 'package:flappy_dash/flappy_dash_game.dart';
import 'package:flappy_dash/service_locator.dart';
import 'package:flappy_dash/widget/audio_helper.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_audio_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (useTap, audioFails) in [
    (true, false),
    (false, false),
    (true, true),
  ]) {
    final inputName = useTap ? 'tap' : 'space';
    final audioCondition = audioFails ? ' when audio fails' : '';
    testWidgets(
      '$inputName starts and restarts a fresh game$audioCondition',
      (tester) async {
        final audio = TestAudioHelper(failInitialization: audioFails);
        getIt.registerSingleton<AudioHelper>(audio);
        addTearDown(getIt.reset);
        final cubit = GameCubit(getIt<AudioHelper>());
        final game = FlappyDashGame(cubit);
        addTearDown(cubit.close);
        await tester.pumpWidget(GameWidget(game: game));
        await tester.runAsync(() async {
          await game.toBeLoaded();
          await game.ready();
        });
        await tester.pump();
        game.pauseEngine();
        expect(audio.initializationAttempted, isFalse);

        void input() {
          if (useTap) {
            game.firstChild<MultiTapDispatcher>()!.onTapDown(
              TapDownEvent(
                1,
                game,
                TapDownDetails(globalPosition: const Offset(300, 500)),
              ),
            );
          } else {
            expect(
              game.onKeyEvent(
                const KeyDownEvent(
                  physicalKey: PhysicalKeyboardKey.space,
                  logicalKey: LogicalKeyboardKey.space,
                  timeStamp: Duration.zero,
                ),
                {LogicalKeyboardKey.space},
              ),
              KeyEventResult.handled,
            );
          }
        }

        final root = game.world.children.single.children
            .whereType<FlappyDashRootComponent>()
            .single;
        final dash = root.children.whereType<Dash>().single;
        var pipes = root.children.whereType<PipePair>().toList();
        expect(pipes, hasLength(5));
        expect(pipes.first.position.y, 0);

        input();
        expect(audio.initializationAttempted, isTrue);
        expect(cubit.state.currentPlayingState, PlayingState.playing);
        dash.update(0.1);
        expect(dash.y, lessThan(0));

        for (var restart = 0; restart < 2; restart++) {
          final oldPipes = root.children.whereType<PipePair>().toList();
          dash.position.setValues(100, 200);
          cubit.increaseScore();
          expect(cubit.state.currentScore, 1);
          cubit.gameOver();
          cubit.gameOver(); // A second collision must not emit another end.
          input();
          expect(cubit.state.currentPlayingState, PlayingState.playing);
          expect(cubit.state.currentScore, 0);
          expect(dash.position, Vector2.zero());
          await tester.runAsync(game.ready);
          pipes = root.children.whereType<PipePair>().toList();
          expect(pipes, hasLength(5));
          expect(pipes.any(oldPipes.contains), isFalse);
          expect(pipes.first.x, 350);
          expect(pipes.first.position.y, 0);
          dash.update(0.1);
          expect(dash.x, 0);
          expect(dash.y, closeTo(-15.333333, 0.001));

          // This is the same world-reset path used by the PLAY AGAIN button.
          cubit.gameOver();
          game.prepareRestart();
          expect(cubit.state.currentPlayingState, PlayingState.idle);
          expect(cubit.state.currentScore, 0);
          expect(dash.position, Vector2.zero());
          await tester.runAsync(game.ready);
          pipes = root.children.whereType<PipePair>().toList();
          expect(pipes, hasLength(5));
          expect(pipes.first.x, 350);
          expect(pipes.first.position.y, 0);
          input();
          expect(cubit.state.currentPlayingState, PlayingState.playing);
        }
      },
    );
  }
}
