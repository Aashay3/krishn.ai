import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

/// Service for handling speech-to-text functionality
class SpeechService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;
  String _lastWords = '';
  Function(String)? _onResult;
  Function(bool)? _onListeningStateChanged;

  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;
  String get lastWords => _lastWords;

  /// Initialize the speech recognition
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      _isInitialized = await _speechToText.initialize(
        onStatus: _onStatus,
        onError: _onError,
      );
      return _isInitialized;
    } catch (e) {
      print('Speech initialization error: $e');
      return false;
    }
  }

  /// Start listening for speech
  Future<void> startListening({
    Function(String)? onResult,
    Function(bool)? onListeningStateChanged,
  }) async {
    if (!_isInitialized) {
      final success = await initialize();
      if (!success) return;
    }

    _onResult = onResult;
    _onListeningStateChanged = onListeningStateChanged;
    _lastWords = '';

    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: 'en_US',
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      ),
    );

    _isListening = true;
    _onListeningStateChanged?.call(true);
  }

  /// Stop listening
  Future<void> stopListening() async {
    await _speechToText.stop();
    _isListening = false;
    _onListeningStateChanged?.call(false);
  }

  /// Cancel listening
  Future<void> cancelListening() async {
    await _speechToText.cancel();
    _isListening = false;
    _lastWords = '';
    _onListeningStateChanged?.call(false);
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    _lastWords = result.recognizedWords;
    _onResult?.call(_lastWords);
  }

  void _onStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _isListening = false;
      _onListeningStateChanged?.call(false);
    }
  }

  void _onError(dynamic error) {
    print('Speech error: $error');
    _isListening = false;
    _onListeningStateChanged?.call(false);
  }

  /// Check if speech recognition is available
  bool get isAvailable => _speechToText.isAvailable;

  /// Dispose resources
  void dispose() {
    _speechToText.stop();
  }
}
