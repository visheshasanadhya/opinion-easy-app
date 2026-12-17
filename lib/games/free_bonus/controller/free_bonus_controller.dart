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
        backgroundColor: Colors.redAccent,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (claimsRemaining.value <= 0) {
      Get.rawSnackbar(
        messageText: const Text(
          "Daily Free Bonus limit reached! Come back tomorrow.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF7C4DFF),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppColor.card,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title: Congratulations!
              Text(
                "Congratulations!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColor.textWhite,
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle: You Get:
              Text(
                "You Get:",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textGrey,
                ),
              ),
              const SizedBox(height: 18),

              // Light purple square box with points
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Obx(
                    () => Text(
                      "${bonusPoints.value}",
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF7C4DFF),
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
                      backgroundColor: const Color(0xFF7C4DFF),
                      disabledBackgroundColor:
                          const Color(0xFF7C4DFF).withValues(alpha: 0.6),
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor:
                          const Color(0xFF7C4DFF).withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: isClaiming.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            "Claim Reward",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
          backgroundColor: const Color(0xFF7C4DFF),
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
                color: Colors.white, fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.redAccent,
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
