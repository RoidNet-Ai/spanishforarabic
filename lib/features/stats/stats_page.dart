import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/content/pack.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final l = L10n(progress.localeCode);
    final theme = Theme.of(context);
    final due = progress.dueKeys(dayNumber(DateTime.now())).length;

    final tiles = [
      ('statSeen', '${progress.seen} / ${EsPack.wordList.length}', Icons.menu_book_outlined),
      ('statDue', '$due', Icons.replay),
      ('statMastered', '${progress.mastered}', Icons.workspace_premium_outlined),
      ('statDays', '${progress.daysStudied}', Icons.calendar_month_outlined),
      ('statLessons', '${progress.lessonsRead.length} / ${EsPack.lessonList.length}', Icons.school_outlined),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.t('statsTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final t in tiles)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Icon(t.$3, color: theme.colorScheme.primary),
                  title: Text(l.t(t.$1),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: Text(t.$2,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.t('statReset')),
                  content: Text(l.t('statResetAsk')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l.t('notNow')),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(l.t('statReset')),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                await ref.read(progressProvider.notifier).reset();
              }
            },
            icon: const Icon(Icons.delete_outline),
            label: Text(l.t('statReset')),
          ),
        ],
      ),
    );
  }
}
