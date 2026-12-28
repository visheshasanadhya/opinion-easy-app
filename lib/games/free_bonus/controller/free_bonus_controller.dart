import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/admob/ad_service.dart';
import 'package:opinion_easy/games/free_bonus/service/free_bonus_service.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FreeBonusController extends GetxController {
  final FreeBonusService _service = FreeBonusService();

  var isLoading = false.obs;
  var isClaiming = false.obs;
  var isEnabled = true.obs;
  var canClaim = false.obs;
  var bonusPoints = 25.obs;
  var dailyLimit = 5.obs;
  var claimsUsedToday = 0.obs;
  var claimsRemaining = 5.obs;

  @override
  void onInit() {
    super.onInit();
    fetchStatus();
  }

  Future<void> fetchStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('is_guest') == true) {
        isLoading.value = false;
        return;
      }
      isLoading.value = true;
      final result = await _service.getStatus();
      if (result.status && result.data != null) {
        final data = result.data!;
        isEnabled.value = data.isEnabled;
        canClaim.value = data.canClaim;
        bonusPoints.value = data.points;
        dailyLimit.value = data.dailyLimit;
        claimsUsedToday.value = data.claimsUsedToday;
        claimsRemaining.value = data.claimsRemaining;
      }
    } catch (e) {
      debugPrint("Error fetching free bonus status: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void onFreeBonusTap() {
    if (isClaiming.value) return;

    if (!isEnabled.value) {
      Get.rawSnackbar(
        messageText: const Text(
          "Free Bonus is currently paused.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColor.red,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (claimsRemaining.value <= 0) {
      Get.rawSnackbar(
        messageText: const Text(
          "Daily Free Bonus limit reached! Come back tomorrow.",
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColor.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColor.primary,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        borderRadius: 8,
      );
      return;
    }

    // Step 1: Open full page rewarded ad
    if (Get.isRegistered<AdService>()) {
      AdService.to.showRewardedAd(
        onUserEarnedReward: () {
          // Step 2: User viewed full ad -> open congratulations dialog
          _showCongratulationsDialog();
        },
      );
    } else {
      _showCongratulationsDialog();
    }
  }

  void _showCongratulationsDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDeco.radiusLg)),
        backgroundColor: AppColor.card,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: Container(
          decoration: BoxDecoration(
            color: AppColor.card,
            borderRadius: BorderRadius.circular(AppDeco.radiusLg),
            border: Border.all(color: AppColor.borderLight),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title: Congratulations!
              Text(
                "Congratulations!",
                textAlign: TextAlign.center,
                style: AppText.h2.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),

              // Subtitle: You Get:
              Text(
                "You Get:",
                style: AppText.caption,
              ),
              const SizedBox(height: 18),

              // Adaptive purple square box with points
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: AppColor.gradientPurpleCard,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColor.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Center(
                  child: Obx(
                    () => Text(
                      "${bonusPoints.value}",
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Claim Reward Button
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isClaiming.value ? null : () => _executeClaim(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      disabledBackgroundColor:
                          AppColor.primary.withValues(alpha: 0.55),
                      foregroundColor: AppColor.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isClaiming.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: AppColor.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            "Claim Reward",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColor.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _executeClaim() async {
    isClaiming.value = true;
    try {
      final result = await _service.claim();
      if (result.status) {
        claimsRemaining.value = result.claimsRemaining;
        canClaim.value = result.canClaim;

        // Step 3: Increase balance points in wallet / profile
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        }

        // Close dialog
        Get.back();

        // Confirmation toast
        Get.rawSnackbar(
          messageText: Text(
            "+${result.pointsClaimed} Points Added to Wallet! 🎉",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          backgroundColor: AppColor.primary,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          borderRadius: 10,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.back();
        Get.rawSnackbar(
          messageText: Text(
            result.message ?? "Could not claim bonus",
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: AppColor.white, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColor.red,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.back();
      debugPrint("Claim bonus error: $e");
    } finally {
      isClaiming.value = false;
    }
  }
}
