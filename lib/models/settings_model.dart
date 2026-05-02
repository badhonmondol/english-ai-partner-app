import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

enum AiPersonality { friend, girlfriend, teacher }

enum ScoldingLevel { low, medium, high }

enum ThemeColor { violet, blue, pink }

class SettingsModel {
  final AiPersonality personality;
  final ScoldingLevel scoldingLevel;
  final ThemeColor themeColor;
  final double speechRate;
  final double speechPitch;
  final bool soundEffects;
  final bool showCorrections;
  final String userName;

  const SettingsModel({
    this.personality = AiPersonality.girlfriend,
    this.scoldingLevel = ScoldingLevel.medium,
    this.themeColor = ThemeColor.violet,
    this.speechRate = 0.5,
    this.speechPitch = 1.1,
    this.soundEffects = true,
    this.showCorrections = true,
    this.userName = 'তুমি',
  });

  Color get accentColor {
    switch (themeColor) {
      case ThemeColor.violet:
        return AppColors.violetPrimary;
      case ThemeColor.blue:
        return AppColors.bluePrimary;
      case ThemeColor.pink:
        return AppColors.pinkPrimary;
    }
  }

  String get personalityLabel {
    switch (personality) {
      case AiPersonality.friend:
        return 'বন্ধু';
      case AiPersonality.girlfriend:
        return 'গার্লফ্রেন্ড';
      case AiPersonality.teacher:
        return 'স্যার/ম্যাডাম';
    }
  }

  String get scoldingLabel {
    switch (scoldingLevel) {
      case ScoldingLevel.low:
        return 'কম';
      case ScoldingLevel.medium:
        return 'মাঝারি';
      case ScoldingLevel.high:
        return 'বেশি';
    }
  }

  String get displayName {
    final trimmed = userName.trim();
    return trimmed.isEmpty ? 'তুমি' : trimmed;
  }

  SettingsModel copyWith({
    AiPersonality? personality,
    ScoldingLevel? scoldingLevel,
    ThemeColor? themeColor,
    double? speechRate,
    double? speechPitch,
    bool? soundEffects,
    bool? showCorrections,
    String? userName,
  }) {
    return SettingsModel(
      personality: personality ?? this.personality,
      scoldingLevel: scoldingLevel ?? this.scoldingLevel,
      themeColor: themeColor ?? this.themeColor,
      speechRate: speechRate ?? this.speechRate,
      speechPitch: speechPitch ?? this.speechPitch,
      soundEffects: soundEffects ?? this.soundEffects,
      showCorrections: showCorrections ?? this.showCorrections,
      userName: userName ?? this.userName,
    );
  }

  Map<String, dynamic> toMap() => {
        'personality': personality.index,
        'scoldingLevel': scoldingLevel.index,
        'themeColor': themeColor.index,
        'speechRate': speechRate,
        'speechPitch': speechPitch,
        'soundEffects': soundEffects,
        'showCorrections': showCorrections,
        'userName': userName,
      };

  factory SettingsModel.fromMap(Map<String, dynamic> map) {
    return SettingsModel(
      personality: AiPersonality.values[map['personality'] ?? 1],
      scoldingLevel: ScoldingLevel.values[map['scoldingLevel'] ?? 1],
      themeColor: ThemeColor.values[map['themeColor'] ?? 0],
      speechRate: map['speechRate'] ?? 0.5,
      speechPitch: map['speechPitch'] ?? 1.1,
      soundEffects: map['soundEffects'] ?? true,
      showCorrections: map['showCorrections'] ?? true,
      userName: map['userName'] ?? 'তুমি',
    );
  }
}
