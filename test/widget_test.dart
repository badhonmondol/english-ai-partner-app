import 'package:english_ai_partner/providers/settings_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:english_ai_partner/app.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows the splash screen on startup',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settingsProvider = SettingsProvider(prefs);
    await settingsProvider.loadSettings();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settingsProvider,
        child: const EnglishPartnerApp(),
      ),
    );
    await tester.pump();

    expect(find.text('English Partner'), findsOneWidget);
    expect(find.text('তোমার ব্যক্তিগত AI শিক্ষক'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
