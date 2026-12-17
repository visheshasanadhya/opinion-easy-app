import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/admob/ad_service.dart';
import 'package:opinion_easy/games/scratch_card/service/scratch_card_service.dart';
import 'package:opinion_easy/games/scratch_card/view/scratch_card_view.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScratchCardController extends GetxController {
  final ScratchCardService _service = ScratchCardService();

  var isLoading = false.obs;
  var isClaiming = false.obs;
  var isEnabled = true.obs;
  var canClaim = false.obs;
  var scratchPoints = 50.obs;
  var dailyLimit = 5.obs;
  var claimsUsedToday = 0.obs;
  var claimsRemaining = 5.obs;

  var isScratched = false.obs;
  var scratchProgress = 0.0.obs;
  var hasClaimedCurrent = false.obs;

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
        scratchPoints.value = data.points;
        dailyLimit.value = data.dailyLimit;
        claimsUsedToday.value = data.claimsUsedToday;
        claimsRemaining.value = data.claimsRemaining;
      }
    } catch (e) {
      debugPrint("Error fetching scratch card status: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void onScratchCardTap() {
    if (isClaiming.value) return;

    if (!isEnabled.value) {
      Get.rawSnackbar(
        messageText: const Text(
          "Scratch & Win is currently paused.",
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
          "Daily Scratch & Win limit reached! Come back tomorrow.",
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

    // Reset card state for a fresh scratch
    isScratched.value = false;
    scratchProgress.value = 0.0;
    hasClaimedCurrent.value = false;

    // Step 1: User must first watch the rewarded ad
    if (Get.isRegistered<AdService>()) {
      AdService.to.showRewardedAd(
        onUserEarnedReward: () {
          // Step 2: Open Scratch & Win page
          Get.to(() => const ScratchCardView());
        },
      );
    } else {
      Get.to(() => const ScratchCardView());
    }
  }

  void onThresholdReached() {
    isScratched.value = true;
  }

  void onProgressUpdate(double progress) {
    scratchProgress.value = progress;
    if (progress >= 50.0 && !isScratched.value) {
      isScratched.value = true;
    }
  }

  Future<void> claimReward() async {
    if (isClaiming.value || hasClaimedCurrent.value) return;

    try {
      isClaiming.value = true;
      final result = await _service.claim();

      if (result.status) {
        hasClaimedCurrent.value = true;
        claimsRemaining.value = result.claimsRemaining;
        claimsUsedToday.value = dailyLimit.value - result.claimsRemaining;
        canClaim.value = result.canClaim;

        // Refresh profile wallet points in real-time
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        }

        // Show congratulations toast or dialog
        Get.dialog(
          Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            backgroundColor: AppColor.card,
            insetPadding: const EdgeInsets.symmetric(horizontal: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF),
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: const Color(0xFF7C3AED), width: 2),
                    ),
                    child: const Icon(Icons.check_circle_rounded,
                        color: Color(0xFF7C3AED), size: 44),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Reward Claimed! 🎉",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColor.textWhite,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "+${result.pointsWon} Points added to your wallet!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColor.textGrey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Get.back(); // close dialog
                        Get.back(); // close ScratchCardView
                      },
                      child: const Text(
                        "Awesome!",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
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
      } else {
        Get.rawSnackbar(
          messageText: Text(
            result.message ?? "Failed to claim reward. Please try again.",
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.redAccent,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.rawSnackbar(
        messageText: const Text(
          "Network error while claiming reward.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.redAccent,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isClaiming.value = false;
    }
  }
}
