import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_config.dart';
import '../../core/ads/ad_service.dart';
import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/native_ad_card.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// Only reachable in the ads-proof build (`--dart-define=ADMOB_PROOF=true`).
/// It puts all five formats in one place, each behind a button the proof script
/// can find by name, so the screenshots show the real thing.
class ProofPage extends ConsumerWidget {
  const ProofPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final l = L10n(progress.localeCode);
    return Scaffold(
      appBar: AppBar(title: const Text('Ads proof')),
      bottomNavigationBar: const BannerAdBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Test units: ${AdConfig.proofMode}',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => AdService.instance.showInterstitial(),
            child: const Text('Interstitial'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => AdService.instance.maybeShowAppOpen(false),
            child: const Text('App open'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () async {
              final earned = await AdService.instance.showRewarded();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(earned ? l.t('rewardDone') : l.t('errorGeneric'))),
              );
            },
            child: const Text('Rewarded'),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < 4; i++) ...[
            const NativeAdCard(),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
