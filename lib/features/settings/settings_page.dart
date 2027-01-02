import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ads/ad_config.dart';
import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/review_prompt.dart';
import '../../core/state/app_state.dart';
import '../paywall/paywall_page.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final billing = ref.watch(billingProvider);
    final l = L10n(progress.localeCode);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.t('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _SectionTitle(l.t('language')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'ar', label: Text('العربية')),
                        ButtonSegment(value: 'en', label: Text('English')),
                      ],
                      selected: {progress.localeCode},
                      onSelectionChanged: (v) =>
                          ref.read(progressProvider.notifier).setLocale(v.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(l.t('appearance')),
          Card(
            child: Column(
              children: [
                for (final entry in [
                  ('system', l.t('themeSystem')),
                  ('light', l.t('themeLight')),
                  ('dark', l.t('themeDark')),
                ])
                  ListTile(
                    title: Text(entry.$2),
                    trailing: Icon(
                      progress.themeCode == entry.$1
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: theme.colorScheme.primary,
                    ),
                    onTap: () => ref
                        .read(progressProvider.notifier)
                        .setTheme(entry.$1),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (billing.pro)
            Card(
              child: ListTile(
                leading: Icon(Icons.verified, color: theme.colorScheme.primary),
                title: Text(l.t('proOn'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            )
          else
            Card(
              child: ListTile(
                leading: Icon(Icons.workspace_premium,
                    color: theme.colorScheme.primary),
                title: Text(l.t('proUnlocks'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/paywall',
                    extra: const PaywallArgs(source: PaywallSource.settings)),
              ),
            ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: Text(l.t('rateApp')),
                  onTap: ReviewPrompt.openFromSettings,
                ),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: Text(l.t('shareApp')),
                  onTap: () => _share(context, l),
                ),
                ListTile(
                  leading: Icon(
                      progress.localeCode == 'ar'
                          ? Icons.chat_outlined
                          : Icons.mail_outline),
                  title: Text(l.t('contact')),
                  onTap: () => _contact(progress.localeCode),
                ),
                ListTile(
                  leading: const Icon(Icons.restore),
                  title: Text(l.t('restore')),
                  onTap: () async {
                    final ok = await ref.read(billingProvider.notifier).restore();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(SnackBar(
                          content: Text(
                              l.t(ok ? 'restored' : 'nothingToRestore'))));
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l.t('privacy')),
                  onTap: () => _open(AppConfig.privacyPolicyUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(l.t('terms')),
                  onTap: () => _open(AppConfig.termsOfUseUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.apps),
                  title: Text(l.t('moreApps')),
                  onTap: () => _open(AppConfig.ourAppsUrl),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l.t('about')),
              subtitle: Text(l.t('aboutBody')),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 8),
          FutureBuilder<PackageInfo?>(
            future: _packageInfo(),
            builder: (context, snap) {
              final info = snap.data;
              if (info == null) return const SizedBox.shrink();
              return Text(
                '${l.t('version')} ${info.version} (${info.buildNumber})',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              );
            },
          ),
          if (AdConfig.proofMode) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.push('/proof'),
              child: const Text('Ads proof'),
            ),
          ],
        ],
      ),
    );
  }

  /// Package info is missing in widget tests and on a platform without the
  /// plugin; the version line simply does not draw then.
  static Future<PackageInfo?> _packageInfo() async {
    try {
      return await PackageInfo.fromPlatform();
    } catch (_) {
      return null;
    }
  }

  Future<void> _share(BuildContext context, L10n l) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
      text: '${l.t('shareText')} ${AppConfig.playStoreUrl}',
      subject: l.t('appName'),
      sharePositionOrigin:
          box != null ? box.localToGlobal(Offset.zero) & box.size : null,
    ));
  }

  Future<void> _contact(String code) async {
    final url = code == 'ar'
        ? AppConfig.getWhatsappUrl(code)
        : AppConfig.getSupportEmailUrl();
    await _open(url);
  }

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 4),
    child: Text(text,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(fontWeight: FontWeight.w800)),
  );
}
