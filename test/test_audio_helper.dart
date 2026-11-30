import 'package:flappy_dash/widget/audio_helper.dart';

/// No-op audio implementation for widget tests, where the native audio
/// engine is unavailable.
class TestAudioHelper extends AudioHelper {
  @override
  Future<void> initialize() async {}

  @override
  void playBackgroundAudio() {}

  @override
  void stopBackgroundAudio() {}

  @override
  void playScoreCollectSound() {}
}
