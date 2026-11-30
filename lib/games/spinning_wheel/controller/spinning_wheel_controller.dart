import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/admob/ad_service.dart';
import 'package:opinion_easy/games/spinning_wheel/model/spinning_wheel_model.dart';
import 'package:opinion_easy/games/spinning_wheel/service/spinning_wheel_service.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:spinning_wheel/spinning_wheel.dart';

class SpinningWheelController extends GetxController {
  final SpinningWheelService _service = SpinningWheelService();
  final SpinnerController spinnerController = SpinnerController();

  var isLoading = false.obs;
  var isSpinning = false.obs;
  var isEnabled = true.obs;
  var canSpin = false.obs;
  var maxDailySpins = 3.obs;
  var spinsUsedToday = 0.obs;
  var spinsRemaining = 0.obs;

  var segments = <SpinSegmentModel>[].obs;
  var wheelSegments = <WheelSegment<SpinSegmentModel>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchWheelData();
  }

  @override
  void onClose() {
    spinnerController.dispose();
    super.onClose();
  }

  Future<void> fetchWheelData() async {
    try {
      isLoading.value = true;
      final result = await _service.fetchWheelData();
      if (result.status && result.data != null) {
        final data = result.data!;
        isEnabled.value = data.isEnabled;
        canSpin.value = data.canSpin;
        maxDailySpins.value = data.maxDailySpins;
        spinsUsedToday.value = data.spinsUsedToday;
        spinsRemaining.value = data.spinsRemaining;
        segments.assignAll(data.segments);

        _buildWheelSegments();
      }
    } catch (e) {
      debugPrint("Error fetching spin wheel: $e");
      _buildFallbackSegments();
    } finally {
      isLoading.value = false;
    }
  }

  void _buildWheelSegments() {
    wheelSegments.value = segments.map((s) {
      return WheelSegment<SpinSegmentModel>(
        s.label,
        s,
        color: s.color,
        textStyle: TextStyle(
          color: s.textColor,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      );
    }).toList();
  }

  void _buildFallbackSegments() {
    final defaultData = [
      SpinSegmentModel(
          id: 1,
          segmentIndex: 0,
          label: '10',
          points: 10,
          color: const Color(0xFFE11D48),
          textColor: Colors.white,
          isActive: true),
      SpinSegmentModel(
          id: 2,
          segmentIndex: 1,
          label: '20',
          points: 20,
          color: Colors.white,
          textColor: const Color(0xFF7C3AED),
          isActive: true),
      SpinSegmentModel(
          id: 3,
          segmentIndex: 2,
          label: '30',
          points: 30,
          color: const Color(0xFF7C3AED),
          textColor: Colors.white,
          isActive: true),
      SpinSegmentModel(
          id: 4,
          segmentIndex: 3,
          label: '40',
          points: 40,
          color: Colors.white,
          textColor: const Color(0xFF7C3AED),
          isActive: true),
      SpinSegmentModel(
          id: 5,
          segmentIndex: 4,
          label: '50',
          points: 50,
          color: const Color(0xFF2563EB),
          textColor: Colors.white,
          isActive: true),
      SpinSegmentModel(
          id: 6,
          segmentIndex: 5,
          label: '60',
          points: 60,
          color: Colors.white,
          textColor: const Color(0xFF7C3AED),
          isActive: true),
      SpinSegmentModel(
          id: 7,
          segmentIndex: 6,
          label: '70',
          points: 70,
          color: const Color(0xFF6366F1),
          textColor: Colors.white,
          isActive: true),
      SpinSegmentModel(
          id: 8,
          segmentIndex: 7,
          label: '80',
          points: 80,
          color: Colors.white,
          textColor: const Color(0xFF7C3AED),
          isActive: true),
    ];
    segments.assignAll(defaultData);
    _buildWheelSegments();
  }

  void onSpinTap() {
    if (isSpinning.value) return;

    if (!isEnabled.value) {
      Get.rawSnackbar(
        messageText: const Text(
          "Lucky Spin is currently paused.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.redAccent,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (spinsRemaining.value <= 0) {
      Get.rawSnackbar(
        messageText: const Text(
          "Daily spin limit reached! Come back tomorrow.",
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

    // Show Interstitial ad if available, then execute spin
    try {
      if (Get.isRegistered<AdService>()) {
        AdService.to.showInterstitial(
          onComplete: () {
            _executeSpin();
          },
        );
      } else {
        _executeSpin();
      }
    } catch (e) {
      debugPrint("AdService error: $e");
      _executeSpin();
    }
  }

  Future<void> _executeSpin() async {
    isSpinning.value = true;
    try {
      final result = await _service.spin();

      if (result.status && result.data != null) {
        final data = result.data!;
        final wonIndex = data.wonIndex;

        // Spin the wheel to the exact slice returned by the server
        await spinnerController.spinTo(wonIndex);

        // Update counts
        spinsRemaining.value = data.spinsRemaining;
        canSpin.value = data.canSpin;

        // Refresh profile points
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        }

        // Show win celebration dialog
        _showWinDialog(data);
      } else {
        Get.rawSnackbar(
          messageText: Text(
            result.message ?? "Spin failed. Please try again.",
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.redAccent,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("Spin error: $e");
      Get.rawSnackbar(
        messageText: const Text(
          "Something went wrong. Please check your connection.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.redAccent,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSpinning.value = false;
    }
  }

  void _showWinDialog(SpinResultData data) {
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

              // Light purple square box with points (Screenshot 4)
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    "${data.pointsWon}",
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF7C4DFF),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Text(
                "Spins remaining today: ${data.spinsRemaining}",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textGrey,
                ),
              ),
              const SizedBox(height: 20),

              // Claim Reward Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C4DFF),
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: const Color(0xFF7C4DFF).withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text(
                    "Claim Reward",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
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
}
