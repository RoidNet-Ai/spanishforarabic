import 'package:flutter/foundation.dart';

/// AdMob IDs for every format the app uses.
///
/// The committed code carries only Google's public test units. Real unit IDs
/// arrive at build time (`--dart-define=ADMOB_BANNER_ANDROID=...` and so on)
/// and are never invented in code. [proofMode] is true only for the ads-proof
/// build, which must show all five formats on Google's test units.
class AdConfig {
  AdConfig._();

  /// True only in the ads-proof build (profile, ADMOB_PROOF set). A release
  /// build can never take this path, so no shipped app serves a test creative.
  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  /// True in the store-capture build: no ad may appear in a store frame.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  static const String _bannerAndroid =
      String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const String _bannerIos = String.fromEnvironment('ADMOB_BANNER_IOS');
  static const String _interstitialAndroid =
      String.fromEnvironment('ADMOB_INTERSTITIAL_ANDROID');
  static const String _interstitialIos =
      String.fromEnvironment('ADMOB_INTERSTITIAL_IOS');
  static const String _rewardedAndroid =
      String.fromEnvironment('ADMOB_REWARDED_ANDROID');
  static const String _rewardedIos = String.fromEnvironment('ADMOB_REWARDED_IOS');
  static const String _appOpenAndroid =
      String.fromEnvironment('ADMOB_APP_OPEN_ANDROID');
  static const String _appOpenIos = String.fromEnvironment('ADMOB_APP_OPEN_IOS');
  static const String _nativeAndroid =
      String.fromEnvironment('ADMOB_NATIVE_ANDROID');
  static const String _nativeIos = String.fromEnvironment('ADMOB_NATIVE_IOS');

  // Google's public test units. Used only in proof mode.
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitialAndroid =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewardedAndroid =
      'ca-app-pub-3940256099942544/5224354917';
  static const String _testAppOpenAndroid =
      'ca-app-pub-3940256099942544/9257395921';
  static const String _testNativeAndroid =
      'ca-app-pub-3940256099942544/2247696110';

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  /// Set once the consent flow allows ads and the SDK is ready.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static String get bannerUnitId =>
      _pick(_bannerAndroid, _bannerIos, _testBannerAndroid);
  static String get interstitialUnitId =>
      _pick(_interstitialAndroid, _interstitialIos, _testInterstitialAndroid);
  static String get rewardedUnitId =>
      _pick(_rewardedAndroid, _rewardedIos, _testRewardedAndroid);
  static String get appOpenUnitId =>
      _pick(_appOpenAndroid, _appOpenIos, _testAppOpenAndroid);
  static String get nativeUnitId =>
      _pick(_nativeAndroid, _nativeIos, _testNativeAndroid);

  static String _pick(String android, String ios, String test) {
    if (_ios) return ios.isNotEmpty ? ios : (proofMode ? test : '');
    return android.isNotEmpty ? android : (proofMode ? test : '');
  }

  /// A real unit id for this platform is configured, so ads can show.
  static bool get isConfigured => bannerUnitId.isNotEmpty;

  /// Formats this build may show: everything except the banner needs its own
  /// unit, and Pro removes all of them.
  static bool get hasInterstitial => interstitialUnitId.isNotEmpty;
  static bool get hasRewarded => rewardedUnitId.isNotEmpty;
  static bool get hasAppOpen => appOpenUnitId.isNotEmpty;
  static bool get hasNative => nativeUnitId.isNotEmpty;
}
