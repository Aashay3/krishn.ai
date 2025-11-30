import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';

/// Service for managing background flute music
/// Plays soothing Krishna flute music continuously in the background
class AudioService {
  AudioPlayer? _player;
  bool _isInitialized = false;
  bool _isFading = false;

  // Royalty-free Krishna flute music URLs from Pixabay (free to use)
  // These are calm, meditative flute tracks perfect for the app
  static const List<String> _fluteTrackUrls = [
    // Peaceful Indian flute meditation music
    'https://cdn.pixabay.com/download/audio/2022/10/25/audio_946ac040a4.mp3',
    // Relaxing flute ambient
    'https://cdn.pixabay.com/download/audio/2023/09/04/audio_4e1086eb56.mp3',
    // Meditation flute
    'https://cdn.pixabay.com/download/audio/2022/05/27/audio_1808fbf07a.mp3',
  ];

  bool get isPlaying => _player?.playing ?? false;
  double get volume => _player?.volume ?? 1.0;
  bool get isFading => _isFading;

  /// Initialize the audio player and session
  Future<void> _initialize() async {
    if (_isInitialized) return;

    try {
      // Configure audio session for background music
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.ambient,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
        androidWillPauseWhenDucked: false,
      ));

      _player = AudioPlayer();

      // Set up looping playlist with flute tracks
      await _player!.setLoopMode(LoopMode.all);
      await _player!.setVolume(0.3); // Start with low volume for ambient feel

      // Create a looping audio source
      final playlist = ConcatenatingAudioSource(
        useLazyPreparation: true,
        shuffleOrder: DefaultShuffleOrder(),
        children: _fluteTrackUrls
            .map((url) => AudioSource.uri(Uri.parse(url)))
            .toList(),
      );

      await _player!.setAudioSource(playlist);
      await _player!.setShuffleModeEnabled(true);

      _isInitialized = true;
    } catch (e) {
      print('AudioService: Failed to initialize - $e');
      _isInitialized = false;
    }
  }

  /// Play background music
  Future<void> play() async {
    await _initialize();
    if (_player != null && !_player!.playing) {
      await _player!.play();
    }
  }

  /// Pause background music
  Future<void> pause() async {
    await _player?.pause();
  }

  /// Stop background music
  Future<void> stop() async {
    await _player?.stop();
  }

  /// Set volume (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    await _player?.setVolume(volume.clamp(0.0, 1.0));
  }

  /// Fade in audio smoothly
  Future<void> fadeIn({Duration duration = const Duration(seconds: 2)}) async {
    if (_isFading) return;
    _isFading = true;

    await _initialize();
    if (_player == null) {
      _isFading = false;
      return;
    }

    await _player!.setVolume(0.0);
    await _player!.play();

    const steps = 20;
    final stepDuration = duration.inMilliseconds ~/ steps;
    const targetVolume = 0.3; // Ambient volume level

    for (int i = 1; i <= steps; i++) {
      if (!_isFading) break;
      await _player!.setVolume((i / steps) * targetVolume);
      await Future.delayed(Duration(milliseconds: stepDuration));
    }

    _isFading = false;
  }

  /// Fade out audio smoothly
  Future<void> fadeOut({Duration duration = const Duration(seconds: 2)}) async {
    if (_isFading || _player == null) return;
    _isFading = true;

    const steps = 20;
    final stepDuration = duration.inMilliseconds ~/ steps;
    final startVolume = _player!.volume;

    for (int i = steps; i >= 0; i--) {
      if (!_isFading) break;
      await _player!.setVolume((i / steps) * startVolume);
      await Future.delayed(Duration(milliseconds: stepDuration));
    }

    await _player!.pause();
    _isFading = false;
  }

  /// Toggle play/pause with fade effect
  Future<void> toggle() async {
    if (_isFading) return;

    if (isPlaying) {
      await fadeOut();
    } else {
      await fadeIn();
    }
  }

  /// Dispose resources
  void dispose() {
    _isFading = false;
    _player?.dispose();
    _player = null;
    _isInitialized = false;
  }
}
