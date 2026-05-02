import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';
import 'screens/splash_screen.dart';

class EnglishPartnerApp extends StatelessWidget {
  const EnglishPartnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return MaterialApp(
          title: 'English AI Partner',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme(settings.accentColor),
          home: const SplashScreen(),
        );
      },
    );
  }
}
