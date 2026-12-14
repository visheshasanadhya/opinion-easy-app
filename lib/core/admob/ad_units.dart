import 'package:flutter/foundation.dart';

class AdUnits {
  AdUnits._();

  static String resolve(String prodId, String testId) {
    return kDebugMode ? testId : prodId;
  }

  // ── Banner Ad ────────────────────────────────────────────────
  static const String prodBanner = 'ca-app-pub-4233661296062677/1739662771';
  static const String testBanner = 'ca-app-pub-3940256099942544/9214589741';
  static String get banner => resolve(prodBanner, testBanner);

  // ── Interstitial Ad ─────────────────────────────────────────
  static const String prodInterstitial =
      'ca-app-pub-4233661296062677/1240794310';
  static const String testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static String get interstitial => resolve(prodInterstitial, testInterstitial);

  // ── Rewarded Interstitial Ad ────────────────────────────────
  static const String prodRewardedInterstitial =
      'ca-app-pub-4233661296062677/4871937628';
  static const String testRewardedInterstitial =
      'ca-app-pub-3940256099942544/5354046379';
  static String get rewardedInterstitial =>
      resolve(prodRewardedInterstitial, testRewardedInterstitial);

  // ── Rewarded Ad ──────────────────────────────────────────────
  static const String prodRewarded = 'ca-app-pub-4233661296062677/3758312292';
  static const String testRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static String get rewarded => resolve(prodRewarded, testRewarded);

  // ── Native Advanced Ad ───────────────────────────────────────
  static const String prodNativeAdvanced =
      'ca-app-pub-4233661296062677/6377570925';
  static const String testNativeAdvanced =
      'ca-app-pub-3940256099942544/2247696110';
  static String get nativeAdvanced =>
      resolve(prodNativeAdvanced, testNativeAdvanced);

  // ── App Open Ad ──────────────────────────────────────────────
  static const String prodAppOpen = 'ca-app-pub-4233661296062677/7721608038';
  static const String testAppOpen = 'ca-app-pub-3940256099942544/9257390321';
  static String get appOpen => resolve(prodAppOpen, testAppOpen);
}
