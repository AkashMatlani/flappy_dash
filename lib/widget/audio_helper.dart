import 'package:flutter_soloud/flutter_soloud.dart';

class AudioHelper {
  late SoLoud _soLoud;
  late AudioSource _backgroundSource;
  SoundHandle? _playingBackground;
  late AudioSource _scoreSource;

  Future<void> initialize() async {
    _soLoud = SoLoud.instance;
    if (!_soLoud.isInitialized) {
      await _soLoud.init();
    }

    _backgroundSource = await _soLoud.loadAsset('assets/audio/background.mp3');
    _scoreSource = await _soLoud.loadAsset('assets/audio/score.mp3');
  }

  void playBackgroundAudio() {
    final current = _playingBackground;
    if (current != null && _soLoud.getIsValidVoiceHandle(current)) {
      return;
    }

    final handle = _soLoud.play(_backgroundSource, looping: true);
    _playingBackground = handle;
    _soLoud.setProtectVoice(handle, true);
  }

  void stopBackgroundAudio() {
    final handle = _playingBackground;
    if (handle == null) return;

    const fadeDuration = Duration(milliseconds: 500);
    _soLoud.fadeVolume(handle, 0.0, fadeDuration);
    _soLoud.scheduleStop(handle, fadeDuration);
    _playingBackground = null;
  }

  void playScoreCollectSound() {
    _soLoud.play(_scoreSource);
  }
}
