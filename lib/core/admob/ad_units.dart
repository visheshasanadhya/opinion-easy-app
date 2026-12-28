class AdUnits {
  // Set this to 'production', 'testing', or 'no_ads' to switch all ad IDs instantly

  static const String adMode =
      'production'; // Options: 'production', 'testing', 'no_ads'
  // static const String adMode = 'testing'; // Options: 'production', 'testing', 'no_ads'
  // static const String adMode ='no_ads'; // Options: 'production', 'testing', 'no_ads'

  static bool get isProduction => adMode.toLowerCase() == 'production';
  static bool get isNoAds => adMode.toLowerCase() == 'no_ads';

  // ──────────────────────────────────────────
  // PRODUCTION AD IDs
  // ──────────────────────────────────────────
  static const String prodBanner = 'ca-app-pub-4233661296062677/1739662771';
  static const String prodInterstitial =
      'ca-app-pub-4233661296062677/1240794310';
  static const String prodRewardedInterstitial =
      'ca-app-pub-4233661296062677/4871937628';
  static const String prodRewarded = 'ca-app-pub-4233661296062677/3758312292';
  static const String prodNativeAdvanced =
      'ca-app-pub-4233661296062677/6377570925';
  static const String prodAppOpen = 'ca-app-pub-4233661296062677/7721608038';

  // ──────────────────────────────────────────
  // TESTING AD IDs
  // ──────────────────────────────────────────
  static const String testBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const String testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String testRewardedInterstitial =
      'ca-app-pub-3940256099942544/5354046379';
  static const String testRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const String testNativeAdvanced =
      'ca-app-pub-3940256099942544/2247696110';
  static const String testAppOpen = 'ca-app-pub-3940256099942544/9257390321';

  // ──────────────────────────────────────────
  // AD GETTERS
  // ──────────────────────────────────────────
  static String get banner => isProduction ? prodBanner : testBanner;

  static String get interstitial =>
      isProduction ? prodInterstitial : testInterstitial;

  static String get rewardedInterstitial =>
      isProduction ? prodRewardedInterstitial : testRewardedInterstitial;

  static String get rewarded => isProduction ? prodRewarded : testRewarded;

  static String get nativeAdvanced =>
      isProduction ? prodNativeAdvanced : testNativeAdvanced;

  static String get appOpen => isProduction ? prodAppOpen : testAppOpen;
}
