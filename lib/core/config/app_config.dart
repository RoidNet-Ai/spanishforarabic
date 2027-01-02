import '../ads/ad_config.dart';

/// Central app configuration. Every app-wide value flows through here;
/// nothing is hardcoded in widgets (RoidNet standards, section 1).
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.spanishforarabic';
  static const String packageSuffix = 'spanishforarabic';

  /// Store names. Kept short enough to sit on one line at 320 dp in both
  /// languages (proved by test/app_name_wrap_test.dart).
  static const String appNameEn = 'Spanish from Arabic';
  static const String appNameAr = 'الإسبانية من العربية';
  static const String developerName = 'RoidNet';

  static String appName(String localeCode) =>
      localeCode == 'ar' ? appNameAr : appNameEn;

  // Monetization
  static bool get adsEnabled => AdConfig.isConfigured;
  static const bool iapEnabled = true;

  /// Free tier: 35% of every section, never more than 100 items, whatever
  /// the section holds.
  static const double freeShare = 0.35;
  static const int freeCap = 100;

  /// What one rewarded ad unlocks.
  static const int rewardItems = 10;
  static const int rewardLessons = 1;

  // Links (every external link carries UTM tracking).
  static const String website = 'https://roidnet.com/?utm_source=$packageSuffix';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String whatsappNumber = '+963933025098';

  // Standard RoidNet settings/contact config (skills: roidnet-standards).
  static const bool isReligiousApp = false;
  static const String feedbackCollection = 'feedback';
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';

  static String getSupportEmailUrl() {
    final subject = Uri.encodeComponent('$appNameEn support');
    return 'mailto:$supportEmail?subject=$subject';
  }

  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final name = isArabic ? appNameAr : appNameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($name) وأرغب في الاستفسار عن خدمات تطوير التطبيقات المخصصة.'
        : 'Hello, I need help with the ($name) app.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }

  // Daily review
  static const int dailyReviewSize = 12;
}
