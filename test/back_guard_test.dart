// Back-button guard (owner rule, all apps): on home the first press shows a
// clear notice in both languages and stays, the second press within two seconds
// exits, and from another tab the first press returns home. The behaviour lives
// in the shell's PopScope; this test fails the build if any of those pieces is
// removed or weakened.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:spanishforarabic/core/l10n/strings.dart';

void main() {
  test('the shell keeps the double-back rule', () {
    final source = File('lib/app.dart').readAsStringSync();
    expect(source.contains('PopScope('), isTrue,
        reason: 'the shell lost its PopScope');
    expect(source.contains('canPop: false'), isTrue,
        reason: 'canPop must be false so the first press can be caught');
    expect(source.contains('shell.currentIndex != 0'), isTrue,
        reason: 'back from another tab must return home first');
    expect(source.contains('Duration(seconds: 2)'), isTrue,
        reason: 'the second press must be within two seconds');
    expect(source.contains('SystemNavigator.pop()'), isTrue,
        reason: 'the second press must exit the app');
    expect(source.contains("tr('pressBackAgain')"), isTrue,
        reason: 'the first press must show the notice');
  });

  test('the notice exists in Arabic and English', () {
    expect(L10n('ar').t('pressBackAgain'), 'اضغط مرة ثانية للخروج');
    expect(L10n('en').t('pressBackAgain'), 'Press back again to exit');
  });

  test('sub-pages pop instead of exiting', () {
    // Only the shell catches the system back; a pushed page keeps its own
    // navigator pop, which is what makes a sub-page step back normally.
    final source = File('lib/app.dart').readAsStringSync();
    final shellIndex = source.indexOf('class _Shell');
    final popScopeIndex = source.indexOf('PopScope(');
    expect(shellIndex, greaterThan(-1));
    expect(popScopeIndex, greaterThan(shellIndex),
        reason: 'PopScope belongs to the shell, not to the whole router');
  });
}
