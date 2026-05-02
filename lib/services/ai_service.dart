import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/app_strings.dart';
import '../models/message_model.dart';
import '../models/settings_model.dart';

class AiServiceException implements Exception {
  final String message;

  const AiServiceException(this.message);

  @override
  String toString() => message;
}

class AiService {
  static const MethodChannel _channel =
      MethodChannel('com.englishpartner.app/llm');
  static const List<_BundledModel> _bundledModelCandidates = [
    _BundledModel(
      assetPath: 'assets/models/Llama-4-Maverick-3B.gguf',
      fileName: 'Llama-4-Maverick-3B.gguf',
      displayName: 'Llama-4-Maverick GGUF Q4_K_M',
    ),
    _BundledModel(
      assetPath: 'assets/models/Llama-4-Maverick-3B-Instruct-v1.0-Q4_K_M.gguf',
      fileName: 'Llama-4-Maverick-3B-Instruct-v1.0-Q4_K_M.gguf',
      displayName: 'Llama-4-Maverick-3B-Instruct-v1.0 Q4_K_M',
    ),
    _BundledModel(
      assetPath: 'assets/models/Lalmaverica-4-Mkstnructv-13B-I0-Q4_K_M.gguf',
      fileName: 'Lalmaverica-4-Mkstnructv-13B-I0-Q4_K_M.gguf',
      displayName: 'Lalmaverica-4-Mkstnructv-13B-I0 Q4_K_M',
    ),
  ];

  bool _isModelLoaded = false;
  bool _isInitializing = false;
  Future<bool>? _loadFuture;
  String? _lastError;
  String _loadedModelName = 'Not loaded';

  bool get isModelLoaded => _isModelLoaded;
  bool get isInitializing => _isInitializing;
  String? get lastError => _lastError;
  String get loadedModelName => _loadedModelName;

  Future<bool> ensureModelLoaded() {
    if (_isModelLoaded) return Future.value(true);
    return _loadFuture ??= _loadBundledModel();
  }

  Future<bool> _loadBundledModel() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      _lastError = 'Local GGUF model is only wired for Android right now.';
      return false;
    }

    if (_isModelLoaded) return true;
    if (_isInitializing) return false;

    _isInitializing = true;
    _lastError = null;

    try {
      final model = await _selectBundledModel();
      final result = await _channel.invokeMethod<bool>('loadBundledModel', {
        'assetPath': 'flutter_assets/${model.assetPath}',
        'fileName': model.fileName,
      });
      _isModelLoaded = result ?? false;
      if (!_isModelLoaded) {
        _lastError = 'AI model could not be loaded.';
      } else {
        _loadedModelName = model.displayName;
      }
      return _isModelLoaded;
    } on PlatformException catch (e) {
      _lastError = e.message ?? e.code;
      return false;
    } catch (e) {
      _lastError = e.toString();
      return false;
    } finally {
      _isInitializing = false;
      _loadFuture = null;
    }
  }

  Future<_BundledModel> _selectBundledModel() async {
    try {
      final rawManifest = await rootBundle.loadString('AssetManifest.json');
      final manifest = jsonDecode(rawManifest) as Map<String, dynamic>;
      for (final model in _bundledModelCandidates) {
        if (manifest.containsKey(model.assetPath)) {
          return model;
        }
      }
    } catch (_) {
      return _bundledModelCandidates.first;
    }

    throw const AiServiceException(
      'No bundled Llama GGUF model found in assets/models.',
    );
  }

  /// Load the GGUF model via native channel
  Future<bool> loadModel(String modelPath) async {
    if (_isModelLoaded) return true;
    if (_isInitializing) return false;

    _isInitializing = true;
    try {
      final result = await _channel.invokeMethod<bool>('loadModel', {
        'modelPath': modelPath,
      });
      _isModelLoaded = result ?? false;
      if (_isModelLoaded) {
        _loadedModelName = modelPath.split(RegExp(r'[\\/]')).last;
      }
      _isInitializing = false;
      return _isModelLoaded;
    } on PlatformException catch (e) {
      _lastError = e.message ?? e.code;
      _isInitializing = false;
      return false;
    }
  }

  /// Generate AI response from the GGUF model
  Future<String> generateResponse({
    required List<MessageModel> history,
    required String userMessage,
    required SettingsModel settings,
    bool isVoiceMode = false,
  }) async {
    final loaded = await ensureModelLoaded();
    if (!loaded) {
      throw AiServiceException(
        _lastError ?? 'AI model is not loaded yet. Please try again.',
      );
    }

    // Build system prompt based on settings
    final systemPrompt = _buildSystemPrompt(settings, isVoiceMode);

    // Build conversation history for context
    final List<Map<String, dynamic>> messages = [
      {'role': 'system', 'content': systemPrompt},
      ...history.takeLast(isVoiceMode ? 4 : 8).map((m) => m.toApiFormat()),
      {'role': 'user', 'content': userMessage},
    ];

    try {
      final result = await _channel.invokeMethod<String>('generate', {
        'messages': messages,
        'maxTokens': isVoiceMode ? 80 : 180,
        'temperature': 0.65,
        'topP': 0.86,
      });
      final response = result?.trim() ?? '';
      if (response.isEmpty) {
        throw const AiServiceException('AI model returned an empty response.');
      }
      return response;
    } on PlatformException catch (e) {
      throw AiServiceException(e.message ?? e.code);
    }
  }

  String _buildSystemPrompt(SettingsModel settings, bool isVoiceMode) {
    String basePrompt = AppStrings.aiSystemPrompt;
    final learnerName = settings.displayName;

    basePrompt +=
        '\nLearner profile: The learner name is "$learnerName". Address the learner by this name naturally, but not in every sentence.';
    basePrompt +=
        '\nCorrection format: If the learner makes an English mistake, start with "Correct answer:" followed by the corrected English, then "বাংলা ব্যাখ্যা:" with a short Bangla explanation, then ask one short practice question.';

    // Personality adjustment
    switch (settings.personality) {
      case AiPersonality.friend:
        basePrompt += '\nBe like a best friend - casual, fun, supportive.';
        break;
      case AiPersonality.girlfriend:
        basePrompt +=
            '\nBe like a caring girlfriend - sweet, teasing, motivating.';
        break;
      case AiPersonality.teacher:
        basePrompt +=
            '\nBe like a strict teacher - firm but encouraging, educational focus.';
        break;
    }

    // Scolding level
    switch (settings.scoldingLevel) {
      case ScoldingLevel.low:
        basePrompt += '\nKeep teasing/scolding minimal. Be very gentle.';
        break;
      case ScoldingLevel.medium:
        basePrompt += '\nUse moderate teasing when mistakes happen.';
        break;
      case ScoldingLevel.high:
        basePrompt += '\nBe very expressive and funny when scolding mistakes!';
        break;
    }

    if (isVoiceMode) {
      basePrompt +=
          '\nVOICE MODE: Keep responses to 1-2 short sentences. Use simple spoken Bangla and English. Always end with one short question when it fits.';
    }

    return basePrompt;
  }

  Future<void> unloadModel() async {
    if (!_isModelLoaded) return;
    try {
      await _channel.invokeMethod('unloadModel');
      _isModelLoaded = false;
      // ignore: empty_catches
    } catch (e) {}
  }
}

class _BundledModel {
  final String assetPath;
  final String fileName;
  final String displayName;

  const _BundledModel({
    required this.assetPath,
    required this.fileName,
    required this.displayName,
  });
}

extension IterableExtension<T> on List<T> {
  List<T> takeLast(int n) {
    if (length <= n) return this;
    return sublist(length - n);
  }
}
