import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_service.dart';
import '../../core/content/model.dart';
import '../../core/content/pack.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// One lesson, one step per screen, then a single check question taken from the
/// practice bank so the lesson ends with a value moment.
class LessonPage extends ConsumerStatefulWidget {
  const LessonPage({super.key, required this.lessonId});
  final String lessonId;

  @override
  ConsumerState<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends ConsumerState<LessonPage> {
  int _step = 0;
  int? _chosen;
  bool _checked = false;
  bool _finished = false;

  Lesson get lesson => EsPack.lessons.firstWhere((l) => l.id == widget.lessonId);

  QuizItem get checkItem {
    final index = EsPack.lessons.indexWhere((l) => l.id == widget.lessonId);
    return EsPack.quizList[index % EsPack.quizList.length];
  }

  Future<void> _finish() async {
    final l = L10n(ref.read(progressProvider).localeCode);
    await ref.read(progressProvider.notifier).markLessonRead(widget.lessonId);
    await AdService.instance.showInterstitial();
    if (!mounted) return;
    setState(() => _finished = true);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.t('correct'))));
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final l = L10n(progress.localeCode);
    final theme = Theme.of(context);
    final steps = lesson.steps;

    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: Text(l.t('lessonTitle'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 64, color: theme.colorScheme.primary),
                const SizedBox(height: 12),
                Text(l.rtl ? lesson.titleAr : lesson.titleEn,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(l.t('statLessons')),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.t('finish')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final showCheck = _step == steps.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.rtl ? lesson.titleAr : lesson.titleEn),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (_step + (showCheck ? 1 : 0)) / (steps.length + 1),
            minHeight: 6,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: showCheck
              ? _checkView(l)
              : _stepView(l, steps[_step]),
        ),
      ),
    );
  }

  Widget _stepView(L10n l, LessonStep step) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.f('stepOf', {'i': _step + 1, 'n': lesson.steps.length + 1}),
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 8),
        Text(l.rtl ? step.titleAr : step.titleEn,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Text(step.bodyAr, style: theme.textTheme.bodyLarge?.copyWith(height: 1.6)),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            children: [
              for (final e in step.examples)
                Card(
                  child: ListTile(
                    title: Text(e.es,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    subtitle: Text('${e.ar} · ${e.en}'),
                  ),
                ),
            ],
          ),
        ),
        Row(
          children: [
            if (_step > 0)
              TextButton(
                onPressed: () => setState(() => _step--),
                child: Text(l.t('back')),
              ),
            const Spacer(),
            FilledButton(
              onPressed: () => setState(() => _step++),
              child: Text(_step == lesson.steps.length - 1
                  ? l.t('checkTitle')
                  : l.t('next')),
            ),
          ],
        ),
      ],
    );
  }

  Widget _checkView(L10n l) {
    final theme = Theme.of(context);
    final item = checkItem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.t('checkTitle'),
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Text(l.rtl ? item.stemAr : item.stemEn,
            style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        for (var i = 0; i < item.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                minimumSize: const Size.fromHeight(52),
                backgroundColor: _checked
                    ? (i == item.answer
                        ? theme.colorScheme.primaryContainer
                        : (i == _chosen ? theme.colorScheme.errorContainer : null))
                    : null,
              ),
              onPressed: _checked ? null : () => setState(() => _chosen = i),
              child: Text(item.options[i], style: const TextStyle(fontSize: 16)),
            ),
          ),
        if (_checked) ...[
          const SizedBox(height: 4),
          Text(
            _chosen == item.answer
                ? l.t('correct')
                : l.f('wrongAnswer', {'a': item.options[item.answer]}),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: _chosen == item.answer
                  ? theme.colorScheme.primary
                  : theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 6),
          Text(l.rtl ? item.whyAr : item.whyEn),
        ],
        const Spacer(),
        Row(
          children: [
            const Spacer(),
            FilledButton(
              onPressed: _chosen == null
                  ? null
                  : (_checked ? _finish : _doCheck),
              child: Text(_checked ? l.t('finish') : l.t('check')),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _doCheck() async {
    setState(() => _checked = true);
    final ok = _chosen == checkItem.answer;
    await ref
        .read(progressProvider.notifier)
        .recordAnswer('q:${checkItem.id}', ok);
  }
}
