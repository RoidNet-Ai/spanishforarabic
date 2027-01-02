import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

enum PaywallSource { onboarding, limit, settings }

class PaywallArgs {
  const PaywallArgs({this.source = PaywallSource.settings, this.welcome = false});
  final PaywallSource source;
  final bool welcome;
}

/// The one paywall after onboarding. Every price comes from the store; nothing
/// is written by hand. Closing the first paywall shows the welcome offer once,
/// and closing that goes home.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, required this.args});
  final PaywallArgs args;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  String? _selected;

  static const _order = [
    BillingConfig.weekly,
    BillingConfig.monthly,
    BillingConfig.yearly,
    BillingConfig.lifetime,
  ];

  String? _kind(Package p) {
    final id = p.storeProduct.identifier;
    for (final k in _order) {
      if (id.contains(k)) return k;
    }
    return null;
  }

  Map<String, Package> _packages(Offering? o) {
    final out = <String, Package>{};
    if (o == null) return out;
    for (final p in o.availablePackages) {
      final k = _kind(p);
      if (k != null) out[k] = p;
    }
    return out;
  }

  String _unit(L10n l, String kind) => switch (kind) {
    BillingConfig.weekly => l.t('perWeek'),
    BillingConfig.monthly => l.t('perMonth'),
    BillingConfig.yearly => l.t('perYear'),
    _ => l.t('once'),
  };

  Future<void> _close() async {
    final progress = ref.read(progressProvider);
    final billing = ref.read(billingProvider);
    if (!widget.args.welcome &&
        !progress.welcomeShown &&
        billing.welcome != null &&
        billing.welcome!.availablePackages.isNotEmpty) {
      await ref.read(progressProvider.notifier).markWelcome();
      if (!mounted) return;
      context.pushReplacement('/paywall',
          extra: PaywallArgs(source: widget.args.source, welcome: true));
      return;
    }
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final billing = ref.watch(billingProvider);
    final l = L10n(progress.localeCode);
    final theme = Theme.of(context);
    final offering = widget.args.welcome ? billing.welcome : billing.current;
    final packages = _packages(offering);
    final order = widget.args.welcome
        ? [BillingConfig.yearly, BillingConfig.lifetime]
        : _order;
    final available = [for (final k in order) if (packages.containsKey(k)) k];
    final selected = _selected != null && available.contains(_selected)
        ? _selected!
        : (available.contains(BillingConfig.yearly)
            ? BillingConfig.yearly
            : (available.isEmpty ? null : available.first));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.t('close'),
          icon: const Icon(Icons.close),
          onPressed: _close,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              widget.args.welcome ? l.t('welcomeTitle') : l.t('paywallTitle'),
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              widget.args.welcome ? l.t('welcomeSub') : l.t('paywallSub'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (final key in ['benefitAll', 'benefitReview', 'benefitAds', 'benefitOffline'])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.check_circle,
                        size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.t(key))),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            if (billing.loading && available.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (available.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(l.t('plansUnavailable')),
              )
            else
              for (final kind in available)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PlanTile(
                    l: l,
                    kind: kind,
                    unit: _unit(l, kind),
                    product: packages[kind]!.storeProduct,
                    selected: selected == kind,
                    recommended: kind == BillingConfig.yearly,
                    onTap: () => setState(() => _selected = kind),
                  ),
                ),
            const SizedBox(height: 8),
            if (selected != null)
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: billing.loading
                    ? null
                    : () async {
                        final ok = await ref
                            .read(billingProvider.notifier)
                            .buy(packages[selected]!);
                        if (!context.mounted) return;
                        if (ok) {
                          context.go('/home');
                        } else if (ref.read(billingProvider).error != null) {
                          ScaffoldMessenger.of(context)
                            ..clearSnackBars()
                            ..showSnackBar(SnackBar(
                                content: Text(l.t('purchaseFailed'))));
                        }
                      },
                child: Text(
                  packages[selected]!.storeProduct.introductoryPrice != null
                      ? l.t('continue')
                      : l.t('continue'),
                ),
              ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () async {
                final ok = await ref.read(billingProvider.notifier).restore();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(SnackBar(
                      content: Text(
                          l.t(ok ? 'restored' : 'nothingToRestore'))));
              },
              child: Text(l.t('restore')),
            ),
            const SizedBox(height: 4),
            Text(
              l.t('termsNote'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.l,
    required this.kind,
    required this.unit,
    required this.product,
    required this.selected,
    required this.recommended,
    required this.onTap,
  });

  final L10n l;
  final String kind;
  final String unit;
  final StoreProduct product;
  final bool selected;
  final bool recommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final intro = product.introductoryPrice;
    final price = product.priceString;
    final note = switch (kind) {
      BillingConfig.lifetime => l.t('lifetimeNote'),
      _ => intro != null
          // Trial wording only when the store product really carries a trial.
          ? l.f('trialNote', {
              'n': _trialDays(intro.periodNumberOfUnits, intro.periodUnit.name),
              'p': price,
              'u': unit,
            })
          : l.f('renewNote', {'p': price, 'u': unit}),
    };
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            width: selected ? 2 : 1,
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
          color: selected ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4) : null,
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(_label(l, kind),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      if (recommended) ...[
                        const SizedBox(width: 8),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(l.t('bestValue'),
                              style: const TextStyle(fontSize: 11)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('$price / $unit',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(note, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _label(L10n l, String kind) => switch (kind) {
    BillingConfig.weekly => l.t('perWeek'),
    BillingConfig.monthly => l.t('perMonth'),
    BillingConfig.yearly => l.t('perYear'),
    _ => l.t('once'),
  };

  static String _trialDays(int units, String unit) {
    final u = unit.toLowerCase();
    if (u.contains('day')) return '$units';
    if (u.contains('week')) return '${units * 7}';
    if (u.contains('month')) return '${units * 30}';
    if (u.contains('year')) return '${units * 365}';
    return '$units';
  }
}
