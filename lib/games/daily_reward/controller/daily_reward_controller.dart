import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/admob/ad_service.dart';
import 'package:opinion_easy/games/daily_reward/model/daily_reward_model.dart';
import 'package:opinion_easy/games/daily_reward/service/daily_reward_service.dart';
import 'package:opinion_easy/data/service/internet_monitor.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailyRewardController extends GetxController {
  final DailyRewardService _service = DailyRewardService();

  var isLoading = false.obs;
  var isClaiming = false.obs;
  var dailyReward = Rxn<DailyRewardData>();

  var canClaim = false.obs;
  var todayClaimed = false.obs;
  var currentStreak = 0.obs;
  var todayDay = 1.obs;
  var todayPoints = 10.obs;
  var days = <DailyRewardDay>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchStatus();
  }

  void _updateData(DailyRewardData data) {
    dailyReward.value = data;
    canClaim.value = data.canClaim;
    todayClaimed.value = data.todayClaimed;
    currentStreak.value = data.currentStreak;
    todayDay.value = data.todayDay;
    todayPoints.value = data.todayPoints;
    days.assignAll(data.days);
  }

  Future<void> fetchStatus() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('is_guest') == true) {
      isLoading.value = false;
      return;
    }
    if (InternetMonitor.isOffline) {
      isLoading.value = false;
      return;
    }
    try {
      isLoading.value = true;
      final result = await _service.getStatus();
      if (result.status && result.data != null) {
        _updateData(result.data!);
      }
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return;
      debugPrint("Error fetching daily reward status: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void showAlreadyCollectedToast() {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    Get.rawSnackbar(
      messageText: const Text(
        "Already collected today!",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      backgroundColor: const Color(0xFF7C4DFF),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      borderRadius: 10,
      duration: const Duration(seconds: 2),
      animationDuration: const Duration(milliseconds: 250),
    );
  }

  void onClaimTap() {
    if (todayClaimed.value || !canClaim.value) {
      showAlreadyCollectedToast();
      return;
    }

    if (isClaiming.value) return;

    try {
      if (Get.isRegistered<AdService>()) {
        AdService.to.showInterstitial(
          onComplete: () {
            _executeClaim();
          },
        );
      } else {
        _executeClaim();
      }
    } catch (e) {
      debugPrint("AdService showInterstitial error: $e");
      _executeClaim();
    }
  }

  Future<void> _executeClaim() async {
    if (InternetMonitor.isOffline) return;
    try {
      isClaiming.value = true;
      final result = await _service.claim();

      if (result.status && result.data != null) {
        _updateData(result.data!);

        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        }

        showAlreadyCollectedToast();
      } else {
        if (result.message != null &&
            result.message!.toLowerCase().contains("already")) {
          showAlreadyCollectedToast();
        } else {
          Get.rawSnackbar(
            messageText: Text(
              result.message ?? "Failed to claim reward",
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            backgroundColor: Colors.redAccent,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            borderRadius: 10,
            duration: const Duration(seconds: 2),
          );
        }

        if (result.data != null) {
          _updateData(result.data!);
        }
      }
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return;
      debugPrint("Daily reward claim error: $e");
      showAlreadyCollectedToast();
    } finally {
      isClaiming.value = false;
    }
  }
}
