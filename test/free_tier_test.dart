import 'package:flutter_test/flutter_test.dart';

import 'package:spanishforarabic/core/config/app_config.dart';
import 'package:spanishforarabic/core/content/model.dart';
import 'package:spanishforarabic/core/content/pack.dart';

void main() {
  test('the pack is big enough to be a real course', () {
    expect(EsPack.sounds.length, greaterThanOrEqualTo(20));
    expect(EsPack.wordList.length, greaterThanOrEqualTo(300));
    expect(EsPack.phraseList.length, greaterThanOrEqualTo(90));
    expect(EsPack.dialogs.length, greaterThanOrEqualTo(8));
    expect(EsPack.lessons.length, greaterThanOrEqualTo(10));
    expect(EsPack.quizList.length, greaterThanOrEqualTo(30));
    for (final lesson in EsPack.lessons) {
      expect(lesson.steps.length, greaterThanOrEqualTo(3));
    }
  });

  test('every item has Spanish, Arabic and English text', () {
    for (final w in EsPack.wordList) {
      expect(w.es.trim(), isNotEmpty);
      expect(w.ar.trim(), isNotEmpty);
      expect(w.en.trim(), isNotEmpty);
    }
    for (final p in EsPack.phraseList) {
      expect(p.es.trim(), isNotEmpty);
      expect(p.ar.trim(), isNotEmpty);
    }
    for (final d in EsPack.dialogs) {
      expect(d.lines.length, greaterThanOrEqualTo(4));
      for (final line in d.lines) {
        expect(line.es.trim(), isNotEmpty);
        expect(line.ar.trim(), isNotEmpty);
      }
    }
    for (final q in EsPack.quizList) {
      expect(q.options.length, 4);
      expect(q.answer, inInclusiveRange(0, 3));
      expect(q.whyAr.trim(), isNotEmpty);
    }
  });

  test('no Arabic-Indic digits anywhere in the content', () {
    final all = <String>[
      for (final w in EsPack.wordList) ...['${w.es} ${w.ar} ${w.en}'],
      for (final p in EsPack.phraseList) ...['${p.es} ${p.ar} ${p.en}'],
      for (final l in EsPack.lessons) ...[
        l.summaryAr,
        for (final s in l.steps) ...['${s.bodyAr} ${s.titleAr}'],
      ],
    ].join(' ');
    for (final rune in all.runes) {
      final eastern = (rune >= 0x0660 && rune <= 0x0669) ||
          (rune >= 0x06f0 && rune <= 0x06f9);
      expect(eastern, isFalse, reason: 'Arabic-Indic digit found in content');
    }
  });

  test('free tier is 35% per section with a cap of 100', () {
    for (final section in Section.values) {
      final total = EsPack.total(section);
      final open = EsPack.openFor(section, 0);
      final expectedShare = (total * AppConfig.freeShare).ceil();
      final expected =
          expectedShare > AppConfig.freeCap ? AppConfig.freeCap : expectedShare;
      expect(open, expected, reason: '$section');
      expect(open, lessThanOrEqualTo(total));
      expect(open, lessThanOrEqualTo(AppConfig.freeCap));
    }
    // 304 words: 35% is 107, so the 100 cap is what applies.
    expect(EsPack.openFor(Section.words, 0), 100);
    expect(EsPack.openFor(Section.lessons, 0), 4);
  });

  test('a rewarded ad adds 10 items, or one lesson', () {
    expect(EsPack.openFor(Section.words, 1), 110);
    expect(EsPack.openFor(Section.phrases, 1), EsPack.openFor(Section.phrases, 0) + 10);
    expect(EsPack.openFor(Section.lessons, 1), 5);
    expect(EsPack.openFor(Section.lessons, 99), EsPack.lessons.length);
    expect(EsPack.canReward(Section.words, 0), isTrue);
    expect(EsPack.canReward(Section.words, 99), isFalse);
  });

  test('the language name is short enough to sit on one line', () {
    // 22 characters at the smallest headline size still fits 320 dp.
    expect(AppConfig.appNameAr.length, lessThanOrEqualTo(24));
    expect(AppConfig.appNameEn.length, lessThanOrEqualTo(24));
  });
}
