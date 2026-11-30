import 'package:flappy_dash/widget/audio_helper.dart';

/// No-op audio implementation for widget tests, where the native audio
/// engine is unavailable.
class TestAudioHelper extends AudioHelper {
  TestAudioHelper({this.failInitialization = false});

  final bool failInitialization;
  bool initializationAttempted = false;

  @override
  Future<void> initialize() async {
    initializationAttempted = true;
    if (failInitialization) {
      throw StateError('Audio unavailable in test');
    }
  }

  @override
  void playBackgroundAudio() {
    assert(initializationAttempted && !failInitialization);
  }

  @override
  void stopBackgroundAudio() {}

  @override
  void playScoreCollectSound() {
    assert(initializationAttempted && !failInitialization);
  }
}
