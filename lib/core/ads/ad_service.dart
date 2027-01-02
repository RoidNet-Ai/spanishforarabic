import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/app_config.dart';
import 'ad_config.dart';

/// Owns the five ad formats: banner (widget), interstitial at a natural break,
/// app-open when the app returns from the background, native in lists, and
/// rewarded before the free part runs out. Every call fails silent: an ad that
/// cannot load must never block the learner.
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  InterstitialAd? _interstitial;
  AppOpenAd? _appOpen;
  RewardedAd? _rewarded;
  DateTime? _hiddenAt;
  bool _showingFullScreen = false;

  bool _ready = false;
  bool get ready => _ready;

  /// Called after consent and SDK start succeed.
  void markReady() {
    _ready = true;
    _loadInterstitial();
    _loadRewarded();
    _loadAppOpen();
  }

  Future<void> start() async {
    if (!AppConfig.adsEnabled) return;
    final params = ConsentRequestParameters();
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        if (await ConsentInformation.instance.canRequestAds()) {
          await MobileAds.instance.initialize();
          markReady();
        }
      },
      (_) {},
    );
  }

  void _loadInterstitial() {
    if (!AdConfig.hasInterstitial) return;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  void _loadRewarded() {
    if (!AdConfig.hasRewarded) return;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (_) => _rewarded = null,
      ),
    );
  }

  void _loadAppOpen() {
    if (!AdConfig.hasAppOpen) return;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) => _appOpen = ad,
        onAdFailedToLoad: (_) => _appOpen = null,
      ),
    );
  }

  /// Shows an interstitial at a natural break (end of a round, end of a
  /// lesson). Silent when nothing is loaded.
  Future<void> showInterstitial() async {
    final ad = _interstitial;
    if (ad == null || _showingFullScreen) return;
    _interstitial = null;
    _showingFullScreen = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showingFullScreen = false;
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _showingFullScreen = false;
        _loadInterstitial();
      },
    );
    await ad.show();
  }

  /// Shows the app-open ad when the app comes back from the background after a
  /// short pause. The caller passes whether the user is on Pro.
  Future<void> maybeShowAppOpen(bool pro) async {
    if (pro || _showingFullScreen) return;
    final ad = _appOpen;
    if (ad == null) return;
    final hidden = _hiddenAt;
    // In the proof build the button must show the format on demand.
    if (!AdConfig.proofMode) {
      if (hidden == null) return;
      if (DateTime.now().difference(hidden) < const Duration(seconds: 20)) {
        return;
      }
    }
    _appOpen = null;
    _showingFullScreen = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showingFullScreen = false;
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _showingFullScreen = false;
        _loadAppOpen();
      },
    );
    await ad.show();
  }

  void onAppHidden() => _hiddenAt = DateTime.now();

  /// Shows a rewarded ad and returns true only when the reward was earned.
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (ad == null || _showingFullScreen) return false;
    final done = Completer<bool>();
    _rewarded = null;
    _showingFullScreen = true;
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showingFullScreen = false;
        _loadRewarded();
        if (!done.isCompleted) done.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _showingFullScreen = false;
        _loadRewarded();
        if (!done.isCompleted) done.complete(false);
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return done.future;
  }

  /// True when a rewarded ad is ready right now.
  bool get rewardedReady => _rewarded != null;

  /// Called by the proof screen so the ads-proof build can show each format on
  /// demand, in a fixed order, with a button named in English.
  Future<void> loadForProof() async {
    if (!AdConfig.proofMode) return;
    _loadInterstitial();
    _loadRewarded();
    _loadAppOpen();
  }
}
