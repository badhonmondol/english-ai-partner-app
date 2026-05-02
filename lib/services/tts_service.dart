import 'package:flutter_tts/flutter_tts.dart';

enum TtsState { playing, stopped, paused, continued }

class TtsService {
  final FlutterTts _tts = FlutterTts();
  TtsState _ttsState = TtsState.stopped;
  bool _isInitialized = false;

  TtsState get state => _ttsState;
  bool get isSpeaking => _ttsState == TtsState.playing;

  Function()? onSpeakComplete;
  Function()? onSpeakStart;

  Future<void> init() async {
    if (_isInitialized) return;

    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.15); // Slightly higher pitch for female voice

    // Try to set female voice
    final voices = await _tts.getVoices;
    if (voices != null) {
      final voiceList = List<Map>.from(voices);

      // Look for female English voices
      Map? femaleVoice;
      for (var voice in voiceList) {
        final name = (voice['name'] ?? '').toString().toLowerCase();
        final locale = (voice['locale'] ?? '').toString().toLowerCase();
        if (locale.contains('en') &&
            (name.contains('female') ||
                name.contains('zira') ||
                name.contains('hazel') ||
                name.contains('samantha') ||
                name.contains('karen') ||
                name.contains('victoria'))) {
          femaleVoice = voice;
          break;
        }
      }

      if (femaleVoice != null) {
        await _tts.setVoice({
          'name': femaleVoice['name'],
          'locale': femaleVoice['locale'],
        });
      }
    }

    _tts.setStartHandler(() {
      _ttsState = TtsState.playing;
      onSpeakStart?.call();
    });

    _tts.setCompletionHandler(() {
      _ttsState = TtsState.stopped;
      onSpeakComplete?.call();
    });

    _tts.setCancelHandler(() {
      _ttsState = TtsState.stopped;
    });

    _tts.setErrorHandler((msg) {
      _ttsState = TtsState.stopped;
    });

    _isInitialized = true;
  }

  Future<void> speak(String text, {double? rate, double? pitch}) async {
    if (text.isEmpty) return;

    // Stop any current speech
    await stop();

    // Clean text for TTS (remove emojis for cleaner speech)
    final cleanText = _cleanTextForTts(text);

    if (rate != null) await _tts.setSpeechRate(rate);
    if (pitch != null) await _tts.setPitch(pitch);

    await _tts.speak(cleanText);
  }

  Future<void> stop() async {
    await _tts.stop();
    _ttsState = TtsState.stopped;
  }

  Future<void> pause() async {
    await _tts.pause();
    _ttsState = TtsState.paused;
  }

  String _cleanTextForTts(String text) {
    // Remove emojis and special characters that TTS doesn't handle well
    return text
        .replaceAll(RegExp(r'[^\x00-\x7F\u0980-\u09FF\s]'),
            '') // Keep ASCII, Bengali, spaces
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> updateSettings({double? rate, double? pitch}) async {
    if (rate != null) await _tts.setSpeechRate(rate);
    if (pitch != null) await _tts.setPitch(pitch);
  }

  void dispose() {
    _tts.stop();
  }
}
