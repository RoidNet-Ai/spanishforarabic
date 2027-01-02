import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_service.dart';
import '../../core/content/pack.dart';
import '../../core/l10n/strings.dart';
import '../../core/practice.dart';
import '../../core/state/app_state.dart';

/// Builds the daily review queue from the words, phrases and checks that are
/// due today.
List<CardItem> buildReview(ProgressData progress, L10n l, Random random) {
  final due = progress.dueKeys(dayNumber(DateTime.now()))..shuffle(random);
  final items = <CardItem>[];
  for (final key in due.take(20)) {
    final parts = key.split(':');
    if (parts.length != 2) continue;
    final kind = parts[0];
    if (kind == 'w') {
      final index = int.tryParse(parts[1]);
      if (index == null || index >= EsPack.wordList.length) continue;
      final w = EsPack.wordList[index];
      final texts = [for (final x in EsPack.wordList) x.ar];
      final opts = optionsFor(index, texts, random).map((i) => EsPack.wordList[i].ar).toList();
      items.add(CardItem(
        key: key,
        prompt: w.es,
        answer: w.ar,
        options: opts,
      ));
    } else if (kind == 'p') {
      final index = int.tryParse(parts[1]);
      if (index == null || index >= EsPack.phraseList.length) continue;
      final p = EsPack.phraseList[index];
      final texts = [for (final x in EsPack.phraseList) x.ar];
      final opts = optionsFor(index, texts, random).map((i) => EsPack.phraseList[i].ar).toList();
      items.add(CardItem(key: key, prompt: p.es, answer: p.ar, options: opts));
    } else if (kind == 'q') {
      final id = parts[1];
      final q = EsPack.quizList.where((x) => x.id == id).firstOrNull;
      if (q == null) continue;
      items.add(CardItem(
        key: key,
        prompt: l.rtl ? q.stemAr : q.stemEn,
        answer: q.options[q.answer],
        options: q.options,
        why: l.rtl ? q.whyAr : q.whyEn,
      ));
    }
  }
  return items;
}

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key});

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  final _random = Random();
  List<CardItem>? _items;
  int _index = 0;
  int _right = 0;
  String? _picked;
  bool _done = false;

  void _start() {
    final progress = ref.read(progressProvider);
    final l = L10n(progress.localeCode);
    setState(() {
      _items = buildReview(progress, l, _random);
      _index = 0;
      _right = 0;
      _picked = null;
      _done = false;
    });
  }

  Future<void> _answer(String option) async {
    final item = _items![_index];
    final ok = norm(option) == norm(item.answer);
    setState(() {
      _picked = option;
      if (ok) _right++;
    });
    await ref.read(progressProvider.notifier).recordAnswer(item.key, ok);
  }

  Future<void> _next() async {
    final items = _items!;
    if (_index + 1 >= items.length) {
      setState(() => _done = true);
      await AdService.instance.showInterstitial();
      return;
    }
    setState(() {
      _index++;
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final l = L10n(progress.localeCode);
    final theme = Theme.of(context);
    final items = _items;

    if (items == null) {
      final due = progress.dueKeys(dayNumber(DateTime.now())).length;
      return Scaffold(
        appBar: AppBar(title: Text(l.t('reviewTitle'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.replay_circle_filled,
                    size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 12),
                Text(
                  due == 0 ? l.t('reviewEmpty') : l.f('reviewDue', {'n': due}),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                if (due > 0)
                  FilledButton(
                    onPressed: _start,
                    child: Text(l.t('reviewStart')),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    if (_done) {
      return Scaffold(
        appBar: AppBar(title: Text(l.t('reviewTitle'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l.f('score', {'r': _right, 'n': items.length}),
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => setState(() => _items = null),
                  child: Text(l.t('finish')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final item = items[_index];
    final answered = _picked != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.t('reviewTitle')),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Text(l.f('progress', {'i': _index + 1, 'n': items.length})),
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
              for (final option in item.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      alignment: AlignmentDirectional.centerStart,
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: !answered
                          ? null
                          : (norm(option) == norm(item.answer)
                              ? theme.colorScheme.primaryContainer
                              : (option == _picked
                                  ? theme.colorScheme.errorContainer
                                  : null)),
                    ),
                    onPressed: answered ? null : () => _answer(option),
                    child: Text(option, style: const TextStyle(fontSize: 16)),
                  ),
                ),
              if (answered && item.why.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(item.why, style: theme.textTheme.bodySmall),
              ],
              const Spacer(),
              Row(
                children: [
                  const Spacer(),
                  FilledButton(
                    onPressed: answered ? _next : null,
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
}
