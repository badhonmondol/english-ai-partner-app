import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/chat_provider.dart';
import 'providers/call_provider.dart';
import 'providers/settings_provider.dart';
import 'services/ai_service.dart';
import 'services/tts_service.dart';
import 'services/stt_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Make status bar transparent
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0D0D2B),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final prefs = await SharedPreferences.getInstance();
  final settingsProvider = SettingsProvider(prefs);
  await settingsProvider.loadSettings();

  final aiService = AiService();
  final ttsService = TtsService();
  final sttService = SttService();

  await ttsService.init();
  await sttService.init();
  unawaited(aiService.ensureModelLoaded());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => settingsProvider),
        ChangeNotifierProvider(
          create: (_) => ChatProvider(aiService, ttsService, prefs),
        ),
        ChangeNotifierProvider(
            create: (_) => CallProvider(aiService, ttsService, sttService)),
        Provider<AiService>.value(value: aiService),
        Provider<TtsService>.value(value: ttsService),
        Provider<SttService>.value(value: sttService),
      ],
      child: const EnglishPartnerApp(),
    ),
  );
}
