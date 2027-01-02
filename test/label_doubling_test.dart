// Label-doubling guard (adapted from the fleet template): draws every screen in
// both languages, reads the text back off the laid-out frame and fails when a
// label repeats the title under it, when one string repeats its own opening
// across a separator, or when the same count is printed twice on one screen.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:spanishforarabic/core/content/model.dart';
import 'package:spanishforarabic/core/state/app_state.dart';
import 'package:spanishforarabic/core/theme/app_theme.dart';
import 'package:spanishforarabic/features/home/home_page.dart';
import 'package:spanishforarabic/features/learn/section_page.dart';
import 'package:spanishforarabic/features/onboarding/onboarding_page.dart';
import 'package:spanishforarabic/features/practice/practice_page.dart';
import 'package:spanishforarabic/features/review/review_page.dart';
import 'package:spanishforarabic/features/settings/settings_page.dart';
import 'package:spanishforarabic/features/stats/stats_page.dart';

const double kWidth = 390;
const double kHeight = 844;

/// Deliberate repeats, each with the reason it reads correctly. Empty today.
const List<String> kAllowed = <String>[];

String _norm(String s) {
  var t = s.toLowerCase();
  t = t.replaceAll('\u0640', '');
  t = t.replaceAll(RegExp(r'[\u064B-\u0652]'), '');
  t = t
      .replaceAll('\u0623', '\u0627')
      .replaceAll('\u0625', '\u0627')
      .replaceAll('\u0622', '\u0627')
      .replaceAll('\u0649', '\u064A')
      .replaceAll('\u0629', '\u0647');
  t = t.replaceAll(RegExp(r'[^0-9a-z\u0600-\u06FF]+'), ' ');
  return t.trim().replaceAll(RegExp(r'\s+'), ' ');
}

bool _prefixOf(String a, String b) {
  if (a.isEmpty) return false;
  if (a == b) return true;
  if (!b.startsWith(a)) return false;
  return b.length == a.length || b[a.length] == ' ';
}

class _Piece {
  _Piece(this.text, this.rect, this.size);
  final String text;
  final Rect rect;
  final double size;
}

List<_Piece> _visible(WidgetTester tester) {
  final out = <_Piece>[];
  final view = Rect.fromLTWH(0, 0, kWidth, kHeight);
  for (final element in find.byType(Text).evaluate()) {
    final widget = element.widget as Text;
    final data = widget.data ?? widget.textSpan?.toPlainText();
    if (data == null || data.trim().isEmpty) continue;
    final box = element.renderObject;
    if (box is! RenderBox || !box.hasSize || !box.attached) continue;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    if (rect.width <= 0 || rect.height <= 0) continue;
    if (!rect.overlaps(view)) continue;
    out.add(_Piece(data, rect, widget.style?.fontSize ?? 14));
  }
  return out;
}

List<String> _check(List<_Piece> pieces, String screen) {
  final problems = <String>[];
  bool allowed(String rule, String text) =>
      kAllowed.any((a) => a == '$screen|$rule|${_norm(text)}');

  for (final p in pieces) {
    for (final sep in const ['·', '•', '|', '—', '–', ' - ', ':']) {
      final at = p.text.indexOf(sep);
      if (at <= 0) continue;
      final head = _norm(p.text.substring(0, at));
      final tail = _norm(p.text.substring(at + sep.length));
      if (head.isEmpty || head.length > 24 || tail.isEmpty) continue;
      final headWords = head.split(' ');
      final tailWords = tail.split(' ');
      final repeats = _prefixOf(head, tail) ||
          (headWords.length <= 3 && tailWords.first == headWords.first);
      if (repeats && !allowed('R1', p.text)) {
        problems.add(
            'R1 $screen: "${p.text}" repeats its own opening across "$sep"');
      }
      break;
    }
  }

  bool between(_Piece a, _Piece b) => pieces.any((c) =>
      !identical(c, a) &&
      !identical(c, b) &&
      c.rect.top >= a.rect.bottom - 1 &&
      c.rect.bottom <= b.rect.top + 1 &&
      c.rect.left < b.rect.right &&
      c.rect.right > b.rect.left);
  for (final a in pieces) {
    for (final b in pieces) {
      if (identical(a, b)) continue;
      final gap = b.rect.top - a.rect.bottom;
      if (gap < -1 || gap > 48) continue;
      if (a.size >= b.size) continue;
      final overlap =
          (a.rect.right < b.rect.right ? a.rect.right : b.rect.right) -
              (a.rect.left > b.rect.left ? a.rect.left : b.rect.left);
      final narrow =
          a.rect.width < b.rect.width ? a.rect.width : b.rect.width;
      if (overlap < narrow * 0.5) continue;
      final na = _norm(a.text);
      final nb = _norm(b.text);
      if (na.length < 3 || !_prefixOf(na, nb)) continue;
      if (between(a, b)) continue;
      if (allowed('R2', a.text)) continue;
      problems.add('R2 $screen: "${a.text}" sits above "${b.text}"');
    }
  }

  final counts = <String, int>{};
  for (final p in pieces) {
    final n = _norm(p.text);
    if (!RegExp(r'^[0-9]+ [^0-9 ]{2,}$').hasMatch(n)) continue;
    counts[n] = (counts[n] ?? 0) + 1;
  }
  counts.forEach((text, times) {
    if (times == 2 && !allowed('R3', text)) {
      problems.add('R3 $screen: the count "$text" is printed $times times');
    }
  });
  return problems;
}

Future<List<String>> _sweep(WidgetTester tester, String screen) async {
  final problems = <String>[];
  var previous = '';
  for (var step = 0; step < 12; step++) {
    final pieces = _visible(tester);
    problems.addAll(_check(pieces, screen));
    final signature = pieces.map((p) => p.text).join('\u0001');
    if (signature == previous) break;
    previous = signature;
    final scrollable = find.byType(Scrollable).hitTestable();
    if (scrollable.evaluate().isEmpty) break;
    await tester.drag(scrollable.first, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 250));
    while (tester.takeException() != null) {}
  }
  return problems;
}

Widget _host(Widget page, String lang, SharedPreferences prefs) {
  return ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      locale: Locale(lang),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: page,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final lang in const ['ar', 'en']) {
    testWidgets('no label repeats its title ($lang)', (tester) async {
      tester.view.physicalSize = const Size(kWidth, kHeight);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'progress_v1': ''});
      final prefs = await SharedPreferences.getInstance();

      final pages = <String, Widget Function()>{
        'home': () => const HomePage(),
        'review': () => const ReviewPage(),
        'practice': () => const PracticePage(),
        'stats': () => const StatsPage(),
        'settings': () => const SettingsPage(),
        'onboarding': () => const OnboardingPage(),
        'sounds': () => const SectionPage(section: Section.sounds),
        'words': () => const SectionPage(section: Section.words),
        'lessons': () => const SectionPage(section: Section.lessons),
      };

      final problems = <String>[];
      for (final entry in pages.entries) {
        await tester.pumpWidget(_host(entry.value(), lang, prefs));
        await tester.pump(const Duration(milliseconds: 300));
        while (tester.takeException() != null) {}
        try {
          problems.addAll(await _sweep(tester, '$lang ${entry.key}'));
        } catch (e) {
          problems.add('page $lang ${entry.key} could not be walked: $e');
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}
