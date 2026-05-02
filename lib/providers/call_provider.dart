import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../models/settings_model.dart';
import '../services/ai_service.dart';
import '../services/tts_service.dart';
import '../services/stt_service.dart';

enum CallState {
  idle, // Not in call
  connecting, // Starting call
  ready, // Waiting for user's turn
  listening, // User is speaking
  processing, // AI is thinking
  speaking, // AI is speaking
  ended, // Call ended
}

class CallProvider extends ChangeNotifier {
  final AiService _aiService;
  final TtsService _ttsService;
  final SttService _sttService;

  CallState _callState = CallState.idle;
  String _currentTranscript = '';
  String _aiResponse = '';
  double _soundLevel = 0.0;
  Duration _callDuration = Duration.zero;
  List<MessageModel> _callHistory = [];
  SettingsModel _settings = const SettingsModel();
  bool _isProcessingSpeech = false;
  bool _autoContinueListening = true;

  CallProvider(this._aiService, this._ttsService, this._sttService) {
    _setupSttCallbacks();
    _setupTtsCallbacks();
  }

  CallState get callState => _callState;
  String get currentTranscript => _currentTranscript;
  String get aiResponse => _aiResponse;
  double get soundLevel => _soundLevel;
  Duration get callDuration => _callDuration;
  bool get isInCall =>
      _callState != CallState.idle && _callState != CallState.ended;
  bool get isReady => _callState == CallState.ready;
  bool get isListening => _callState == CallState.listening;
  bool get isAiSpeaking => _callState == CallState.speaking;
  bool get isProcessing => _callState == CallState.processing;
  bool get autoContinueListening => _autoContinueListening;

  void _setupSttCallbacks() {
    _sttService.onResult = (words) {
      _currentTranscript = words;
      notifyListeners();
    };

    _sttService.onSoundLevel = (level) {
      _soundLevel = (level + 2) / 12; // Normalize to 0-1
      if (_soundLevel < 0) _soundLevel = 0;
      if (_soundLevel > 1) _soundLevel = 1;
      notifyListeners();
    };

    _sttService.onListenStop = () {
      if (_currentTranscript.isNotEmpty && _callState == CallState.listening) {
        _processUserSpeech();
      } else {
        if (_callState == CallState.listening) {
          _callState = CallState.ready;
          notifyListeners();
        }
      }
    };

    _sttService.onError = (error) {
      if (_callState == CallState.listening) {
        _callState = CallState.ready;
        notifyListeners();
      }
    };
  }

  void _setupTtsCallbacks() {
    _ttsService.onSpeakStart = () {
      _callState = CallState.speaking;
      notifyListeners();
    };

    _ttsService.onSpeakComplete = () {
      if (isInCall) {
        _callState = CallState.ready;
        notifyListeners();
        if (_autoContinueListening) {
          Future.delayed(const Duration(milliseconds: 350), () {
            if (isInCall && _callState == CallState.ready) {
              _startListening();
            }
          });
        }
      }
    };
  }

  Future<void> startCall(SettingsModel settings) async {
    _callState = CallState.connecting;
    _settings = settings;
    _callHistory = [];
    _currentTranscript = '';
    _aiResponse = '';
    _callDuration = Duration.zero;
    _isProcessingSpeech = false;
    _autoContinueListening = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));
    if (!isInCall) return;
    _callState = CallState.ready;
    notifyListeners();

    final greeting =
        'Hi ${settings.displayName}, আমি Maya. আজ English practice শুরু করি? তুমি একটা sentence বলো.';
    _aiResponse = greeting;
    _callHistory.add(MessageModel.assistant(greeting));
    notifyListeners();
    await _ttsService.speak(
      greeting,
      rate: _settings.speechRate,
      pitch: _settings.speechPitch,
    );
  }

  Future<void> _startListening() async {
    if (!isInCall) return;
    if (_callState == CallState.speaking ||
        _callState == CallState.processing) {
      return;
    }

    await _ttsService.stop();

    _callState = CallState.listening;
    _currentTranscript = '';
    _soundLevel = 0;
    notifyListeners();

    await _sttService.startListening(
      locale: 'en-US',
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 5),
    );
  }

  Future<void> _processUserSpeech() async {
    if (_isProcessingSpeech) return;
    _isProcessingSpeech = true;

    if (_currentTranscript.trim().isEmpty) {
      _isProcessingSpeech = false;
      _callState = CallState.ready;
      notifyListeners();
      return;
    }

    _callState = CallState.processing;
    final userSpeech = _currentTranscript.trim();
    _currentTranscript = '';
    notifyListeners();

    // Stop STT completely before TTS starts, so Maya never talks over the mic.
    await _sttService.cancelListening();

    final history = List<MessageModel>.from(_callHistory);

    // Add to history
    _callHistory.add(MessageModel.user(userSpeech));

    try {
      // Get AI response
      final response = await _aiService.generateResponse(
        history: history,
        userMessage: userSpeech,
        settings: _settings,
        isVoiceMode: true,
      );

      _aiResponse = response;
      _callHistory.add(MessageModel.assistant(response));
      notifyListeners();

      // Speak response - TTS callback will resume listening
      await _ttsService.speak(
        response,
        rate: _settings.speechRate,
        pitch: _settings.speechPitch,
      );
    } catch (e) {
      _aiResponse = 'AI model load/generate failed: $e';
      notifyListeners();
      await _ttsService.speak(
        _aiResponse,
        rate: _settings.speechRate,
        pitch: _settings.speechPitch,
      );
    } finally {
      _isProcessingSpeech = false;
    }
  }

  Future<void> startManualListening() async {
    if (!isInCall) return;
    if (_callState != CallState.ready) return;
    _autoContinueListening = true;
    await _ttsService.stop();
    await _startListening();
  }

  Future<void> stopManualListening() async {
    await _sttService.stopListening();
  }

  Future<void> toggleAutoListening() async {
    _autoContinueListening = !_autoContinueListening;
    if (!_autoContinueListening && _callState == CallState.listening) {
      await _sttService.stopListening();
    }
    notifyListeners();
  }

  Future<void> endCall() async {
    if (_callState == CallState.idle) return;
    _callState = CallState.ended;
    _isProcessingSpeech = false;
    await _sttService.cancelListening();
    await _ttsService.stop();
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));
    _callState = CallState.idle;
    notifyListeners();
  }

  void updateCallDuration(Duration duration) {
    _callDuration = duration;
    notifyListeners();
  }

  List<MessageModel> get callHistory => List.unmodifiable(_callHistory);

  @override
  void dispose() {
    _sttService.dispose();
    _ttsService.dispose();
    super.dispose();
  }
}
