import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_service.dart';
import '../../core/content/model.dart';
import '../../core/content/pack.dart';
import '../../core/l10n/strings.dart';
import '../../core/practice.dart';
import '../../core/state/app_state.dart';

enum PracticeMode { wordToAr, arToWord, typeWord, grammar }

class PracticePage extends ConsumerStatefulWidget {
  const PracticePage({super.key});

  @override
  ConsumerState<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends ConsumerState<PracticePage> {
  PracticeMode? _mode;
  final _random = Random();
  final _controller = TextEditingController();
  List<CardItem> _items = const [];
  int _index = 0;
  int _right = 0;
  String? _picked;
  bool _checked = false;
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start(PracticeMode mode) {
    final progress = ref.read(progressProvider);
    final l = L10n(progress.localeCode);
    final open = EsPack.openFor(Section.words, progress.rewardsFor('words'));
    final openQuiz = EsPack.openFor(Section.lessons, progress.rewardsFor('lessons'));
    final items = <CardItem>[];

    if (mode == PracticeMode.grammar) {
      final pool = EsPack.quizList.take(openQuiz).toList()..shuffle(_random);
      for (final q in pool.take(10)) {
        items.add(CardItem(
          key: 'q:${q.id}',
          prompt: l.rtl ? q.stemAr : q.stemEn,
          answer: q.options[q.answer],
          options: q.options,
          why: l.rtl ? q.whyAr : q.whyEn,
        ));
      }
    } else {
      final pool = <int>[
        for (var i = 0; i < open && i < EsPack.wordList.length; i++) i,
      ]..shuffle(_random);
      for (final i in pool.take(10)) {
        final w = EsPack.wordList[i];
        if (mode == PracticeMode.wordToAr) {
          final opts = optionsFor(
                  i, [for (final x in EsPack.wordList) x.ar], _random)
              .map((j) => EsPack.wordList[j].ar)
              .toList();
          items.add(CardItem(key: 'w:$i', prompt: w.es, answer: w.ar, options: opts));
        } else {
          final opts = optionsFor(
                  i, [for (final x in EsPack.wordList) x.es], _random)
              .map((j) => EsPack.wordList[j].es)
              .toList();
          items.add(CardItem(key: 'w:$i', prompt: w.ar, answer: w.es, options: opts));
        }
      }
    }

    setState(() {
      _mode = mode;
      _items = items;
      _index = 0;
      _right = 0;
      _picked = null;
      _checked = false;
      _done = false;
    });
  }

  Future<void> _record(bool ok) async {
    final item = _items[_index];
    setState(() => _checked = true);
    await ref.read(progressProvider.notifier).recordAnswer(item.key, ok);
  }

  Future<void> _next() async {
    if (_index + 1 >= _items.length) {
      setState(() => _done = true);
      await AdService.instance.showInterstitial();
      return;
    }
    setState(() {
      _index++;
      _picked = null;
      _checked = false;
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final l = L10n(progress.localeCode);
    final theme = Theme.of(context);

    if (_mode == null) {
      final modes = [
        (PracticeMode.wordToAr, Icons.translate, 'modeWordToAr'),
        (PracticeMode.arToWord, Icons.abc, 'modeArToWord'),
        (PracticeMode.typeWord, Icons.keyboard, 'modeType'),
        (PracticeMode.grammar, Icons.rule, 'modeQuiz'),
      ];
      return Scaffold(
        appBar: AppBar(title: Text(l.t('practiceTitle'))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final m in modes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: Icon(m.$2),
                    title: Text(l.t(m.$3),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _start(m.$1),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    if (_done) {
      return Scaffold(
        appBar: AppBar(title: Text(l.t('practiceTitle'))),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l.f('score', {'r': _right, 'n': _items.length}),
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => setState(() => _mode = null),
                child: Text(l.t('again')),
              ),
            ],
          ),
        ),
      );
    }

    final item = _items[_index];
    final typed = _mode == PracticeMode.typeWord;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.t('practiceTitle')),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Text(l.f('progress', {'i': _index + 1, 'n': _items.length})),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.prompt,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              if (typed)
                TextField(
                  controller: _controller,
                  enabled: !_checked,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _checkTyped(item),
                  decoration: InputDecoration(
                    hintText: l.t('typeHint'),
                    border: const OutlineInputBorder(),
                  ),
                )
              else
                for (final option in item.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        alignment: AlignmentDirectional.centerStart,
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: !_checked
                            ? null
                            : (norm(option) == norm(item.answer)
                                ? theme.colorScheme.primaryContainer
                                : (option == _picked
                                    ? theme.colorScheme.errorContainer
                                    : null)),
                      ),
                      onPressed: _checked ? null : () => _choose(option, item),
                      child: Text(option, style: const TextStyle(fontSize: 16)),
                    ),
                  ),
              if (_checked) ...[
                const SizedBox(height: 6),
                Text(
                  norm(_picked ?? _controller.text) == norm(item.answer)
                      ? l.t('correct')
                      : l.f('wrongAnswer', {'a': item.answer}),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: norm(_picked ?? _controller.text) == norm(item.answer)
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                ),
                if (item.why.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(item.why, style: theme.textTheme.bodySmall),
                ],
              ],
              const Spacer(),
              Row(
                children: [
                  const Spacer(),
                  if (typed && !_checked)
                    FilledButton(
                      onPressed: () => _checkTyped(item),
                      child: Text(l.t('check')),
                    )
                  else
                    FilledButton(
                      onPressed: _checked ? _next : null,
                      child: Text(l.t('next')),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _choose(String option, CardItem item) {
    setState(() => _picked = option);
    _record(norm(option) == norm(item.answer));
  }

  void _checkTyped(CardItem item) {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _picked = _controller.text);
    _record(norm(_controller.text) == norm(item.answer));
  }
}
