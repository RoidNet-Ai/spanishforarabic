// The app name must sit on one line at every width the issue cares about,
// in both languages. This draws the real home header at a narrow 320 dp phone
// and measures the laid-out name, so a longer name or a bigger style fails the
// build instead of shipping a two-line title.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spanishforarabic/core/l10n/strings.dart';
import 'package:spanishforarabic/core/state/app_state.dart';
import 'package:spanishforarabic/core/theme/app_theme.dart';
import 'package:spanishforarabic/features/home/home_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final lang in const ['ar', 'en']) {
    for (final width in const [320.0, 360.0, 390.0]) {
      testWidgets('the name is one line at $width dp ($lang)', (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({
          'progress_v1': '{"locale":"$lang"}',
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.build(Brightness.light),
            locale: Locale(lang),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const HomePage(),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 200));

        final name = L10n(lang).t('appName');
        final finder = find.text(name);
        expect(finder, findsOneWidget, reason: 'the name is not on the home screen');

        final box = tester.renderObject<RenderBox>(finder);
        final style = tester.widget<Text>(finder).style!;
        final painter = TextPainter(
          text: TextSpan(text: name, style: style),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout();
        // One line: the laid-out height matches a single line of that style.
        expect(box.size.height, lessThanOrEqualTo(painter.height + 1.5),
            reason: 'the name wrapped at $width dp in $lang');
        // The header scales the name down rather than wrapping it, so the
        // drawn box is never taller than one line, and the text really is on
        // one line (a wrap would double the height).
        expect(painter.computeLineMetrics().length, 1,
            reason: 'the name needs more than one line at its own size');
      });
    }
  }
}
