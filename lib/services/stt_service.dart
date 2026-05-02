import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

enum SttState { idle, listening, processing, error }

class SttService {
  final SpeechToText _stt = SpeechToText();
  SttState _state = SttState.idle;
  bool _isInitialized = false;
  bool _didNotifyListenStop = false;

  SttState get state => _state;
  bool get isListening => _state == SttState.listening;
  bool get isAvailable => _isInitialized;

  String _lastWords = '';
  String get lastWords => _lastWords;

  Function(String)? onResult;
  Function(double)? onSoundLevel;
  Function()? onListenStop;
  Function(String)? onError;

  Future<bool> init() async {
    if (_isInitialized) return true;

    _isInitialized = await _stt.initialize(
      onError: (error) {
        _state = SttState.error;
        onError?.call(error.errorMsg);
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (_state == SttState.listening) {
            _state = SttState.idle;
            _notifyListenStop();
          }
        }
      },
      debugLogging: false,
    );

    return _isInitialized;
  }

  Future<void> startListening({
    String locale = 'en-US',
    Duration? listenFor,
    Duration? pauseFor,
  }) async {
    if (!_isInitialized) {
      await init();
    }
    if (!_isInitialized) return;
    if (_stt.isListening) return;

    _lastWords = '';
    _state = SttState.listening;
    _didNotifyListenStop = false;

    await _stt.listen(
      onResult: (SpeechRecognitionResult result) {
        _lastWords = result.recognizedWords;
        onResult?.call(_lastWords);
      },
      listenFor: listenFor ?? const Duration(seconds: 60),
      pauseFor: pauseFor ?? const Duration(seconds: 5),
      localeId: locale,
      // ignore: deprecated_member_use
      cancelOnError: false,
      // ignore: deprecated_member_use
      partialResults: true,
      onSoundLevelChange: (double level) {
        onSoundLevel?.call(level);
      },
    );
  }

  Future<void> stopListening() async {
    if (!_stt.isListening) return;
    await _stt.stop();
    _state = SttState.idle;
    _notifyListenStop();
  }

  Future<void> cancelListening() async {
    await _stt.cancel();
    _state = SttState.idle;
    _lastWords = '';
    _didNotifyListenStop = true;
  }

  void _notifyListenStop() {
    if (_didNotifyListenStop) return;
    _didNotifyListenStop = true;
    onListenStop?.call();
  }

  Future<List<LocaleName>> getLocales() async {
    if (!_isInitialized) return [];
    return await _stt.locales();
  }

  void dispose() {
    _stt.cancel();
  }
}
