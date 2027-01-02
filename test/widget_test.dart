import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spanishforarabic/app.dart';
import 'package:spanishforarabic/core/l10n/strings.dart';
import 'package:spanishforarabic/core/state/app_state.dart';

Future<void> _pump(WidgetTester tester, Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const SpanishForArabicApp(),
  ));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('an Arabic choice opens onboarding in Arabic', (tester) async {
    await _pump(tester, {'progress_v1': '{"locale":"ar"}'});
    expect(find.text(L10n('ar').t('onboard1Title')), findsOneWidget);
  });

  testWidgets('a first launch follows the phone language', (tester) async {
    // The test platform reports English, so the first screen is English.
    await _pump(tester, {'progress_v1': ''});
    expect(find.text(L10n('en').t('onboard1Title')), findsOneWidget);
  });
}
