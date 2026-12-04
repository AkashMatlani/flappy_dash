import 'dart:async';

import 'package:flappy_dash/bloc/game/game_cubit.dart';
import 'package:flappy_dash/widget/audio_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _DeferredAudioHelper audio;
  late GameCubit cubit;

  setUp(() {
    audio = _DeferredAudioHelper();
    cubit = GameCubit(audio);
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  Future<void> finishInitialization() async {
    audio.initialized.complete();
    await cubit.initializeAudio();
  }

  test(
    'starts background audio when initialization finishes in play',
    () async {
      cubit.startPLaying();
      await finishInitialization();
      expect(audio.backgroundStarts, 1);
    },
  );

  test('does not start background audio after the round ends', () async {
    cubit.startPLaying();
    cubit.gameOver();
    await finishInitialization();
    expect(audio.backgroundStarts, 0);
  });

  test('does not start background audio after the cubit closes', () async {
    cubit.startPLaying();
    await cubit.close();
    await finishInitialization();
    expect(audio.backgroundStarts, 0);
  });
}

class _DeferredAudioHelper extends AudioHelper {
  final initialized = Completer<void>();
  int backgroundStarts = 0;

  @override
  Future<void> initialize() => initialized.future;

  @override
  void playBackgroundAudio() => backgroundStarts++;
}
