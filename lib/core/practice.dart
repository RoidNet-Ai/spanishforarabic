import 'dart:math';

/// One item of a review or practice round.
class CardItem {
  const CardItem({
    required this.key,
    required this.prompt,
    required this.answer,
    required this.options,
    this.why = '',
  });

  final String key;
  final String prompt;
  final String answer;
  final List<String> options;
  final String why;
}

/// Lenient matching for typed Spanish answers: ignores case, spaces, accents
/// and punctuation, so "cafe" is accepted for "café" and "manana" for "mañana".
String norm(String s) {
  final buffer = StringBuffer();
  for (final rune in s.toLowerCase().runes) {
    var c = String.fromCharCode(rune);
    c = _fold[c] ?? c;
    final u = c.codeUnitAt(0);
    final keep = (u >= 0x30 && u <= 0x39) ||
        (u >= 0x61 && u <= 0x7a) ||
        (u >= 0x0600 && u <= 0x06ff);
    if (keep) buffer.write(c);
  }
  return buffer.toString();
}

const Map<String, String> _fold = {
  'á': 'a',
  'à': 'a',
  'é': 'e',
  'è': 'e',
  'í': 'i',
  'ì': 'i',
  'ó': 'o',
  'ò': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'ñ': 'n',
  'ç': 'c',
};

bool typedOk(String input, String answer) =>
    norm(input).isNotEmpty && norm(input) == norm(answer);

/// Four answer options around [answer], distinct by their shown text.
List<int> optionsFor(int answer, List<String> texts, Random random) {
  final chosen = <int>[answer];
  final seen = {norm(texts[answer])};
  final pool = <int>[
    for (var i = 0; i < texts.length; i++)
      if (i != answer) i,
  ]..shuffle(random);
  for (final i in pool) {
    if (chosen.length == 4) break;
    if (seen.add(norm(texts[i]))) chosen.add(i);
  }
  chosen.shuffle(random);
  return chosen;
}
