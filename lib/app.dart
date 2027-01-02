import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/ads/ad_config.dart';
import 'core/ads/ad_service.dart';
import 'core/ads/banner_ad_bar.dart';
import 'core/billing/billing.dart';
import 'core/content/model.dart';
import 'core/l10n/strings.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_page.dart';
import 'features/learn/section_page.dart';
import 'features/lesson/lesson_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/paywall/paywall_page.dart';
import 'features/practice/practice_page.dart';
import 'features/proof/proof_page.dart';
import 'features/review/review_page.dart';
import 'features/settings/settings_page.dart';
import 'features/stats/stats_page.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    // The proof build opens on the ads-proof screen so the emulator script can
    // tap each format without walking the app first.
    initialLocation: AdConfig.proofMode ? '/proof' : '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomePage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/review', builder: (_, _) => const ReviewPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/practice', builder: (_, _) => const PracticePage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/stats', builder: (_, _) => const StatsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
          ]),
        ],
      ),
      GoRoute(
        path: '/section/:name',
        builder: (_, state) => SectionPage(
          section: Section.values.byName(state.pathParameters['name']!),
        ),
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (_, state) => LessonPage(lessonId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      GoRoute(path: '/proof', builder: (_, _) => const ProofPage()),
      GoRoute(
        path: '/paywall',
        builder: (_, state) => PaywallPage(
          args: state.extra as PaywallArgs? ?? const PaywallArgs(),
        ),
      ),
    ],
  );
});

class SpanishForArabicApp extends ConsumerWidget {
  const SpanishForArabicApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final progress = ref.watch(progressProvider);
    ref.watch(billingProvider);
    final mode = switch (progress.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (ctx) => ctx.tr('appName'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      themeMode: mode,
      locale: Locale(progress.localeCode),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => _AppLifecycle(
        child: _FirstRunGate(child: child!),
      ),
    );
  }
}

/// Shows the app-open ad when the app comes back from the background, and
/// never for a Pro user.
class _AppLifecycle extends ConsumerStatefulWidget {
  const _AppLifecycle({required this.child});
  final Widget child;

  @override
  ConsumerState<_AppLifecycle> createState() => _AppLifecycleState();
}

class _AppLifecycleState extends ConsumerState<_AppLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      AdService.instance.onAppHidden();
    } else if (state == AppLifecycleState.resumed) {
      final pro = ref.read(billingProvider).pro;
      AdService.instance.maybeShowAppOpen(pro);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Sends a first-time visitor through onboarding, then the one paywall the
/// issue asks for, once.
class _FirstRunGate extends ConsumerWidget {
  const _FirstRunGate({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final router = ref.read(routerProvider);
      final path = router.routeInformationProvider.value.uri.path;
      if (!progress.onboarded) {
        if (path != '/onboarding') router.go('/onboarding');
        return;
      }
      if (!progress.firstPaywallShown && path == '/home') {
        ref.read(progressProvider.notifier).markFirstPaywall();
        router.push('/paywall', extra: const PaywallArgs(source: PaywallSource.onboarding));
      }
    });
    return child;
  }
}

class _Shell extends StatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  DateTime? _lastBack;
  StatefulNavigationShell get shell => widget.shell;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (shell.currentIndex != 0) {
          shell.goBranch(0);
          return;
        }
        final now = DateTime.now();
        if (_lastBack != null &&
            now.difference(_lastBack!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
          return;
        }
        _lastBack = now;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            content: Text(context.tr('pressBackAgain')),
          ));
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The banner sits above the bar and disappears when it has no ad.
            const BannerAdBar(),
            NavigationBar(
              height: 60,
              selectedIndex: shell.currentIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.school_outlined),
                  selectedIcon: const Icon(Icons.school),
                  label: context.tr('tabLearn'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.replay_outlined),
                  selectedIcon: const Icon(Icons.replay),
                  label: context.tr('tabReview'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.quiz_outlined),
                  selectedIcon: const Icon(Icons.quiz),
                  label: context.tr('tabPractice'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.insights_outlined),
                  selectedIcon: const Icon(Icons.insights),
                  label: context.tr('tabStats'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: context.tr('tabSettings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
