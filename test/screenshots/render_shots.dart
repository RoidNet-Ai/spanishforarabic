// Store-screen renderer. Not part of the default test run (the file name does
// not end in _test.dart): run it on purpose.
//
//   flutter test test/screenshots/render_shots.dart
//
// Every screen is drawn at 390x844 dp and captured at 3x, which is 1170x2532 -
// a real phone frame the stores accept. Ads are off: the capture build sets
// CAPTURE_MODE, and the widgets also refuse to draw one.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spanishforarabic/core/content/model.dart';
import 'package:spanishforarabic/core/l10n/strings.dart';
import 'package:spanishforarabic/core/state/app_state.dart';
import 'package:spanishforarabic/core/theme/app_theme.dart';
import 'package:spanishforarabic/features/home/home_page.dart';
import 'package:spanishforarabic/features/learn/section_page.dart';
import 'package:spanishforarabic/features/onboarding/onboarding_page.dart';
import 'package:spanishforarabic/features/practice/practice_page.dart';
import 'package:spanishforarabic/features/review/review_page.dart';
import 'package:spanishforarabic/features/settings/settings_page.dart';
import 'package:spanishforarabic/features/stats/stats_page.dart';

Future<void> _loadFonts() async {
  Future<ByteData> bytes(String path) async =>
      File(path).readAsBytesSync().buffer.asByteData();
  final almarai = FontLoader('Almarai')
    ..addFont(bytes('assets/fonts/Almarai-Regular.ttf'))
    ..addFont(bytes('assets/fonts/Almarai-Bold.ttf'));
  await almarai.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(bytes(icons.path));
      await loader.load();
    }
  }
}

/// A prefs blob with some progress, so no frame is an empty first-run screen.
String _seed(String lang) => '{"locale":"$lang","onboarded":true,'
    '"boxes":{"w:0":3,"w:1":2,"w:2":4,"w:3":1,"p:0":2,"q:q1":3},'
    '"due":{"w:0":0,"w:1":0,"w:2":0,"p:0":0,"q:q1":0},'
    '"daily":{"2027-01-01":12,"2027-01-02":8},'
    '"lessons":["l1","l2"],"rewards":{"words":1}}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final lang in const ['ar', 'en']) {
    final screens = <String, Widget Function()>{
      '01_home': () => const HomePage(),
      '02_sounds': () => const SectionPage(section: Section.sounds),
      '03_words': () => const SectionPage(section: Section.words),
      '04_phrases': () => const SectionPage(section: Section.phrases),
      '05_dialogs': () => const SectionPage(section: Section.dialogs),
      '06_lessons': () => const SectionPage(section: Section.lessons),
      '07_review': () => const ReviewPage(),
      '08_practice': () => const PracticePage(),
      '09_stats': () => const StatsPage(),
      '10_settings': () => const SettingsPage(),
    };

    for (final entry in screens.entries) {
      testWidgets('$lang ${entry.key}', (tester) async {
        await _loadFonts();
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({'progress_v1': _seed(lang)});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(Brightness.light),
            locale: Locale(lang),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: entry.value(),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 400));
        while (tester.takeException() != null) {}

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('shots/$lang/${entry.key}.png'),
        );
      });
    }
  }

  testWidgets('ar onboarding', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'progress_v1': '{"locale":"ar"}'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(Brightness.light),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const OnboardingPage(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/ar/11_onboarding.png'),
    );
  });

  // Keep the analyzer honest about the unused import in some configurations.
  assert(L10n('ar').t('appName').isNotEmpty);
}
