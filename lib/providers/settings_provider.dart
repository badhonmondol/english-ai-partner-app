import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/settings_model.dart';

class SettingsProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  SettingsModel _settings = const SettingsModel();
  bool _hasSeenOnboarding = false;
  bool _hasPermissions = false;

  SettingsProvider(this._prefs);

  SettingsModel get settings => _settings;
  Color get accentColor => _settings.accentColor;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get hasPermissions => _hasPermissions;
  AiPersonality get personality => _settings.personality;
  ScoldingLevel get scoldingLevel => _settings.scoldingLevel;
  ThemeColor get themeColor => _settings.themeColor;
  double get speechRate => _settings.speechRate;
  double get speechPitch => _settings.speechPitch;
  bool get soundEffects => _settings.soundEffects;
  bool get showCorrections => _settings.showCorrections;
  String get userName => _settings.userName;

  Future<void> loadSettings() async {
    _hasSeenOnboarding = _prefs.getBool('hasSeenOnboarding') ?? false;
    _hasPermissions = _prefs.getBool('hasPermissions') ?? false;

    final settingsJson = _prefs.getString('settings');
    if (settingsJson != null) {
      try {
        final map = jsonDecode(settingsJson) as Map<String, dynamic>;
        _settings = SettingsModel.fromMap(map);
      } catch (e) {
        _settings = const SettingsModel();
      }
    }
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    await _prefs.setString('settings', jsonEncode(_settings.toMap()));
  }

  Future<void> setOnboardingComplete() async {
    _hasSeenOnboarding = true;
    await _prefs.setBool('hasSeenOnboarding', true);
    notifyListeners();
  }

  Future<void> setPermissionsGranted() async {
    _hasPermissions = true;
    await _prefs.setBool('hasPermissions', true);
    notifyListeners();
  }

  Future<void> updatePersonality(AiPersonality personality) async {
    _settings = _settings.copyWith(personality: personality);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> updateScoldingLevel(ScoldingLevel level) async {
    _settings = _settings.copyWith(scoldingLevel: level);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> updateThemeColor(ThemeColor color) async {
    _settings = _settings.copyWith(themeColor: color);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> updateSpeechRate(double rate) async {
    _settings = _settings.copyWith(speechRate: rate);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> updateSpeechPitch(double pitch) async {
    _settings = _settings.copyWith(speechPitch: pitch);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> toggleSoundEffects(bool value) async {
    _settings = _settings.copyWith(soundEffects: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> toggleShowCorrections(bool value) async {
    _settings = _settings.copyWith(showCorrections: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    final trimmed = name.trim();
    _settings =
        _settings.copyWith(userName: trimmed.isEmpty ? 'তুমি' : trimmed);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> resetSettings() async {
    _settings = const SettingsModel();
    await _saveSettings();
    notifyListeners();
  }
}
