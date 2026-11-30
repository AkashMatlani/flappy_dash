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
    final handle = _soLoud.play(_backgroundSource);
    _playingBackground = handle;
    _soLoud.setProtectVoice(handle, true);
  }

  void stopBackgroundAudio() {
    if (_playingBackground == null) {
      return;
    }
    _soLoud.fadeVolume(
      _playingBackground!,
      0.0,
      const Duration(microseconds: 500),
    );
  }

  void playScoreCollectSound() {
    _soLoud.play(_scoreSource);
  }
}
