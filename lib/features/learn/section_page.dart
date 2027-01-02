import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_service.dart';
import '../../core/ads/native_ad_card.dart';
import '../../core/config/app_config.dart';
import '../../core/content/model.dart';
import '../../core/content/pack.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../paywall/paywall_page.dart';

class SectionPage extends ConsumerWidget {
  const SectionPage({super.key, required this.section});
  final Section section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final l = L10n(progress.localeCode);
    final rewards = progress.rewardsFor(section.name);
    final open = EsPack.openFor(section, rewards);
    final total = EsPack.total(section);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.t(section.name)),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Text(
                '$open / $total',
                // A count is read left to right even in an Arabic screen.
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            l.t('${section.name}Sub'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ...switch (section) {
            Section.sounds => _sounds(context, l, open),
            Section.words => _words(context, l, open),
            Section.phrases => _phrases(context, l, open),
            Section.dialogs => _dialogs(context, l, open),
            Section.lessons => _lessons(context, l, open),
          },
          if (open < total) ...[
            const SizedBox(height: 8),
            _UnlockBar(section: section, l: l),
          ],
        ],
      ),
    );
  }

  // ---- Sounds -------------------------------------------------------------
  List<Widget> _sounds(BuildContext context, L10n l, int open) {
    final out = <Widget>[];
    for (var i = 0; i < EsPack.sounds.length; i++) {
      final s = EsPack.sounds[i];
      if (i == 5) out.add(const Padding(padding: EdgeInsets.only(bottom: 12), child: NativeAdCard()));
      final locked = i >= open;
      out.add(Card(
        child: ExpansionTile(
          shape: const Border(),
          leading: CircleAvatar(
            radius: 18,
            child: Text(s.id.toUpperCase(),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          title: Text(l.rtl ? s.titleAr : s.titleEn,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: locked
              ? Text(l.t('lockedBadge'))
              : Text(l.rtl ? s.tipAr : s.tipEn,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
          children: locked
              ? [_lockedBody(context, l)]
              : [
                  for (final e in s.examples)
                    ListTile(
                      dense: true,
                      title: Text(e.es,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l.rtl ? '${e.ar} · ${e.en}' : '${e.en} · ${e.ar}'),
                    ),
                  const SizedBox(height: 6),
                ],
        ),
      ));
      out.add(const SizedBox(height: 10));
    }
    return out;
  }

  // ---- Words --------------------------------------------------------------
  List<Widget> _words(BuildContext context, L10n l, int open) {
    final out = <Widget>[];
    var index = 0;
    for (final topic in EsPack.wordTopicOrder) {
      final list = EsPack.wordsOf(topic);
      final label = wordTopicLabels[topic]?[l.code] ?? topic;
      out.add(Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 6),
        child: Text(label,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
      ));
      for (final w in list) {
        final locked = index >= open;
        out.add(Card(
          child: ListTile(
            title: Text(w.es,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(l.rtl ? w.ar : '${w.en} · ${w.ar}'),
            trailing: locked
                ? const Icon(Icons.lock_outline, size: 18)
                : null,
          ),
        ));
        out.add(const SizedBox(height: 6));
        index++;
      }
    }
    return out;
  }

  // ---- Phrases ------------------------------------------------------------
  List<Widget> _phrases(BuildContext context, L10n l, int open) {
    final out = <Widget>[];
    var index = 0;
    for (final topic in EsPack.phraseTopicOrder) {
      final list = EsPack.phrasesOf(topic);
      final label = phraseTopicLabels[topic]?[l.code] ?? topic;
      out.add(Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 6),
        child: Text(label,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
      ));
      for (final p in list) {
        final locked = index >= open;
        out.add(Card(
          child: ListTile(
            title: Text(p.es,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(l.rtl ? p.ar : '${p.en} · ${p.ar}'),
            trailing:
                locked ? const Icon(Icons.lock_outline, size: 18) : null,
          ),
        ));
        out.add(const SizedBox(height: 6));
        index++;
      }
    }
    return out;
  }

  // ---- Dialogues ----------------------------------------------------------
  List<Widget> _dialogs(BuildContext context, L10n l, int open) {
    final out = <Widget>[];
    for (var i = 0; i < EsPack.dialogs.length; i++) {
      final d = EsPack.dialogs[i];
      final locked = i >= open;
      out.add(Card(
        child: ListTile(
          leading: const Icon(Icons.forum_outlined),
          title: Text(l.rtl ? d.titleAr : d.titleEn,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(l.f('totalCount', {'n': d.lines.length})),
          trailing: locked ? const Icon(Icons.lock_outline, size: 18) : const Icon(Icons.chevron_right),
          onTap: locked
              ? () => _askUnlock(context, l)
              : () => _openDialog(context, l, d),
        ),
      ));
      out.add(const SizedBox(height: 8));
    }
    return out;
  }

  void _openDialog(BuildContext context, L10n l, Conversation d) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (ctx, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(l.rtl ? d.titleAr : d.titleEn,
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (final line in d.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.es,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(l.rtl ? line.ar : '${line.en} · ${line.ar}',
                        style: Theme.of(ctx).textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---- Lessons ------------------------------------------------------------
  List<Widget> _lessons(BuildContext context, L10n l, int open) {
    final out = <Widget>[];
    for (var i = 0; i < EsPack.lessons.length; i++) {
      final lesson = EsPack.lessons[i];
      final locked = i >= open;
      out.add(Card(
        child: ListTile(
          leading: CircleAvatar(radius: 16, child: Text('${i + 1}')),
          title: Text(l.rtl ? lesson.titleAr : lesson.titleEn,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(lesson.summaryAr,
              maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: locked ? const Icon(Icons.lock_outline, size: 18) : const Icon(Icons.chevron_right),
          onTap: locked
              ? () => _askUnlock(context, l)
              : () => context.push('/lesson/${lesson.id}'),
        ),
      ));
      out.add(const SizedBox(height: 8));
    }
    return out;
  }

  Widget _lockedBody(BuildContext context, L10n l) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    child: Row(
      children: [
        const Icon(Icons.lock_outline, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(l.t('lockedBadge'))),
      ],
    ),
  );

  void _askUnlock(BuildContext context, L10n l) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.t('limitTitle'))));
  }
}

/// The two ways past the free part: a rewarded ad, or Pro.
class _UnlockBar extends ConsumerStatefulWidget {
  const _UnlockBar({required this.section, required this.l});
  final Section section;
  final L10n l;

  @override
  ConsumerState<_UnlockBar> createState() => _UnlockBarState();
}

class _UnlockBarState extends ConsumerState<_UnlockBar> {
  bool _busy = false;

  Future<void> _reward() async {
    setState(() => _busy = true);
    final earned = await AdService.instance.showRewarded();
    if (!mounted) return;
    setState(() => _busy = false);
    if (earned) {
      await ref.read(progressProvider.notifier).addReward(widget.section.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final theme = Theme.of(context);
    final isLesson = widget.section == Section.lessons;
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.t('limitTitle'),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(l.f('limitBody', {
              'p': (AppConfig.freeShare * 100).round(),
              'c': AppConfig.freeCap,
              'n': isLesson ? AppConfig.rewardLessons : AppConfig.rewardItems,
            })),
            const SizedBox(height: 12),
            if (AppConfig.adsEnabled)
              FilledButton.icon(
                onPressed: _busy ? null : _reward,
                icon: const Icon(Icons.play_circle_outline),
                label: Text(l.t(isLesson ? 'unlockLesson' : 'unlockTen')),
              ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => context.push('/paywall',
                  extra: const PaywallArgs(source: PaywallSource.limit)),
              child: Text(l.t('limitPro')),
            ),
          ],
        ),
      ),
    );
  }
}
