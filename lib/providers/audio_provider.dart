import 'package:flutter/foundation.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';

/// Provider for managing background audio/music
class AudioProvider with ChangeNotifier {
  final AudioService _audioService = AudioService();
  final StorageService _storageService = StorageService();

  bool _isEnabled = true;

  bool get isEnabled => _isEnabled;
  bool get isPlaying => _audioService.isPlaying;
  bool get isFading => _audioService.isFading;
  double get volume => _audioService.volume;

  /// Initialize audio provider and load saved preference
  Future<void> init() async {
    await _storageService.init();
    _isEnabled = await _storageService.loadVolumeEnabled();

    if (_isEnabled) {
      // Auto-play on init if enabled
      await _audioService.fadeIn();
    }

    notifyListeners();
  }

  /// Toggle audio on/off
  Future<void> toggle() async {
    if (_audioService.isFading) {
      return; // Don't toggle while fading
    }

    _isEnabled = !_isEnabled;
    notifyListeners();

    await _storageService.saveVolumeEnabled(_isEnabled);

    if (_isEnabled) {
      await _audioService.fadeIn();
    } else {
      await _audioService.fadeOut();
    }

    notifyListeners();
  }

  /// Enable audio
  Future<void> enable() async {
    if (!_isEnabled) {
      await toggle();
    }
  }

  /// Disable audio
  Future<void> disable() async {
    if (_isEnabled) {
      await toggle();
    }
  }

  /// Set volume (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    await _audioService.setVolume(volume);
    notifyListeners();
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}
