import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/chat_session_model.dart';
import '../models/message_model.dart';
import '../models/settings_model.dart';
import '../services/ai_service.dart';
import '../services/tts_service.dart';

enum ChatState { idle, thinking, error }

class ChatProvider extends ChangeNotifier {
  static const String _sessionsKey = 'chatSessions';
  static const String _activeSessionKey = 'activeChatSessionId';

  final AiService _aiService;
  final TtsService _ttsService;
  final SharedPreferences _prefs;

  List<ChatSessionModel> _sessions = [];
  String? _activeSessionId;
  ChatState _state = ChatState.idle;
  bool _isTtsSpeaking = false;
  final String _typingText = '';

  ChatProvider(this._aiService, this._ttsService, this._prefs) {
    _loadSessions();
    _ttsService.onSpeakStart = () {
      _isTtsSpeaking = true;
      notifyListeners();
    };
    _ttsService.onSpeakComplete = () {
      _isTtsSpeaking = false;
      notifyListeners();
    };
  }

  List<ChatSessionModel> get sessions => List.unmodifiable(_sessions);
  ChatSessionModel? get activeSession => _activeSession;
  String? get activeSessionId => _activeSessionId;
  List<MessageModel> get messages =>
      List.unmodifiable(_activeSession?.messages ?? const []);
  ChatState get state => _state;
  bool get isThinking => _state == ChatState.thinking;
  bool get isTtsSpeaking => _isTtsSpeaking;
  String get typingText => _typingText;

  ChatSessionModel? get _activeSession {
    if (_activeSessionId == null) return null;
    for (final session in _sessions) {
      if (session.id == _activeSessionId) return session;
    }
    return null;
  }

  void _loadSessions() {
    final raw = _prefs.getString(_sessionsKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _sessions = decoded
              .whereType<Map>()
              .map((session) => ChatSessionModel.fromMap(
                    Map<String, dynamic>.from(session),
                  ))
              .toList();
        }
      } catch (_) {
        _sessions = [];
      }
    }

    _sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    if (_sessions.isEmpty) {
      _sessions = [ChatSessionModel.create()];
    }

    final savedActiveId = _prefs.getString(_activeSessionKey);
    _activeSessionId = _sessions.any((s) => s.id == savedActiveId)
        ? savedActiveId
        : _sessions.first.id;
    _persistSessions();
  }

  Future<void> _persistSessions() async {
    await _prefs.setString(
      _sessionsKey,
      jsonEncode(_sessions.map((session) => session.toMap()).toList()),
    );
    final activeId = _activeSessionId;
    if (activeId != null) {
      await _prefs.setString(_activeSessionKey, activeId);
    }
  }

  Future<void> createNewChat() async {
    final session = ChatSessionModel.create();
    _sessions.insert(0, session);
    _activeSessionId = session.id;
    _state = ChatState.idle;
    await _persistSessions();
    notifyListeners();
  }

  Future<void> selectChat(String sessionId) async {
    if (_activeSessionId == sessionId) return;
    if (!_sessions.any((session) => session.id == sessionId)) return;
    await _ttsService.stop();
    _activeSessionId = sessionId;
    _state = ChatState.idle;
    await _persistSessions();
    notifyListeners();
  }

  Future<void> deleteChat(String sessionId) async {
    if (_sessions.length == 1) {
      await clearMessages();
      return;
    }

    _sessions.removeWhere((session) => session.id == sessionId);
    if (_activeSessionId == sessionId) {
      _activeSessionId = _sessions.first.id;
    }
    await _persistSessions();
    notifyListeners();
  }

  Future<void> sendMessage(String text, SettingsModel settings) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (_state == ChatState.thinking) return;

    await _ttsService.stop();
    _ensureActiveSession();

    final history = messages
        .where((m) =>
            m.role == MessageRole.user ||
            (m.role == MessageRole.assistant && m.type != MessageType.error))
        .toList();

    final userMsg = MessageModel.user(trimmed);
    _updateActiveSession((session) {
      final updatedMessages = [...session.messages, userMsg];
      return session.copyWith(
        title: session.messages.isEmpty
            ? _titleFromMessage(trimmed)
            : session.title,
        messages: updatedMessages,
        updatedAt: DateTime.now(),
      );
    });

    _state = ChatState.thinking;
    notifyListeners();
    await _persistSessions();

    try {
      final response = await _aiService.generateResponse(
        history: history,
        userMessage: trimmed,
        settings: settings,
        isVoiceMode: false,
      );

      final assistantMsg = MessageModel.assistant(response);
      _updateActiveSession((session) {
        return session.copyWith(
          messages: [...session.messages, assistantMsg],
          updatedAt: DateTime.now(),
        );
      });
      _state = ChatState.idle;
      notifyListeners();
      await _persistSessions();
    } catch (e) {
      _updateActiveSession((session) {
        return session.copyWith(
          messages: [
            ...session.messages,
            MessageModel.error('AI model load/generate failed: $e'),
          ],
          updatedAt: DateTime.now(),
        );
      });
      _state = ChatState.error;
      notifyListeners();
      await _persistSessions();
    }
  }

  Future<void> stopSpeaking() async {
    await _ttsService.stop();
  }

  Future<void> clearMessages() async {
    _ensureActiveSession();
    _updateActiveSession((session) {
      return session.copyWith(
        title: 'New Chat',
        messages: [],
        updatedAt: DateTime.now(),
      );
    });
    _state = ChatState.idle;
    await _persistSessions();
    notifyListeners();
  }

  void _ensureActiveSession() {
    if (_activeSession != null) return;
    final session = ChatSessionModel.create();
    _sessions.insert(0, session);
    _activeSessionId = session.id;
  }

  void _updateActiveSession(
    ChatSessionModel Function(ChatSessionModel session) update,
  ) {
    final activeId = _activeSessionId;
    if (activeId == null) return;

    final index = _sessions.indexWhere((session) => session.id == activeId);
    if (index == -1) return;

    final updated = update(_sessions[index]);
    _sessions[index] = updated;
    _sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  String _titleFromMessage(String text) {
    final title = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (title.length <= 34) return title;
    return '${title.substring(0, 34)}...';
  }

  @override
  void dispose() {
    _ttsService.stop();
    super.dispose();
  }
}
