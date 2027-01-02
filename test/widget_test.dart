import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spanishforarabic/app.dart';
import 'package:spanishforarabic/core/l10n/strings.dart';
import 'package:spanishforarabic/core/state/app_state.dart';

void main() {
  testWidgets('a first launch opens onboarding in Arabic', (tester) async {
    SharedPreferences.setMockInitialValues({'progress_v1': ''});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const SpanishForArabicApp(),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(L10n('ar').t('onboard1Title')), findsOneWidget);
  });
}
