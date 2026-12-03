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
        // Audio must not initialize while the page is loading. It should
        // initialize only in response to the player's first interaction.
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
        final firstPipe = root.children.whereType<PipePair>().first;
        final readyDashPosition = dash.position.clone();
        final readyPipeX = firstPipe.x;
        dash.update(0.1);
        firstPipe.update(0.1);
        expect(cubit.state.currentPlayingState, PlayingState.idle);
        expect(dash.position, readyDashPosition);
        expect(firstPipe.x, readyPipeX);
        input();
        expect(audio.initializationAttempted, isTrue);
        expect(cubit.state.currentPlayingState, PlayingState.playing);
        dash.update(0.1);
        expect(dash.y, lessThan(0));

        // Passing a pipe awards exactly one point, without relying on an
        // invisible coin collision or awarding points on every update.
        firstPipe.position.x = -42;
        firstPipe.update(0);
        expect(cubit.state.currentScore, 1);
        firstPipe.update(0);
        expect(cubit.state.currentScore, 1);

        // Reset before the repeated restart checks below.
        cubit.gameOver();
        input();
        expect(cubit.state.currentScore, 0);

        for (var restart = 0; restart < 2; restart++) {
          dash.position.setValues(100, 200);
          cubit.increaseScore();
          expect(cubit.state.currentScore, 1);
          cubit.gameOver();
          input();
          expect(cubit.state.currentPlayingState, PlayingState.playing);
          expect(cubit.state.currentScore, 0);
          expect(dash.position, Vector2.zero());
          // Flame queues component removals until the next root update.
          // Flush that lifecycle before asserting the replacement set.
          game.update(0);
          await tester.runAsync(game.ready);
          final pipes = root.children.whereType<PipePair>().toList();
          expect(pipes, hasLength(5));
          expect(pipes.first.x, 350);
          expect(pipes.first.position.y, 0);
          dash.update(0.1);
          expect(dash.x, 0);
          expect(dash.y, closeTo(-61.0, 0.001));
          // The first pipe reaches Dash's collision lane after about 1.45s.
          // Dash must still be inside the first centred gap at that moment.
          for (var frame = 0; frame < 81; frame++) {
            dash.update(1 / 60);
          }
          expect(dash.y.abs(), lessThan(80));
        }

        // The overlay's PLAY AGAIN action resets the Flame world before
        // the next tap starts a fresh round.
        dash.position.setValues(80, 160);
        cubit.gameOver();
        game.update(0);
        cubit.restartGame();
        game.update(0);
        await tester.runAsync(game.ready);
        expect(cubit.state.currentPlayingState, PlayingState.idle);
        expect(dash.position, Vector2.zero());
        final restartedPipes = root.children.whereType<PipePair>().toList();
        expect(restartedPipes, hasLength(5));

        // A missed pipe must still end the round when Dash leaves the view.
        input();
        dash.reset();
        dash.position.y = 490;
        dash.update(0.1);
        expect(cubit.state.currentPlayingState, PlayingState.gameOver);
      },
    );
  }
}
