import 'package:flappy_dash/widget/audio_helper.dart';

class NoOpAudioHelper extends AudioHelper {
  NoOpAudioHelper({this.failInitialization = false});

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
  void playScoreCollectSound() {
    assert(initializationAttempted && !failInitialization);
  }
}
