import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/games/spinning_wheel/controller/spinning_wheel_controller.dart';
import 'package:opinion_easy/games/spinning_wheel/model/spinning_wheel_model.dart';
import 'package:spinning_wheel/spinning_wheel.dart';

class SpinningWheelView extends StatefulWidget {
  const SpinningWheelView({super.key});

  @override
  State<SpinningWheelView> createState() => _SpinningWheelViewState();
}

class _SpinningWheelViewState extends State<SpinningWheelView> {
  late final SpinningWheelController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<SpinningWheelController>()
        ? Get.find<SpinningWheelController>()
        : Get.put(SpinningWheelController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchWheelData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = AppColor.isDark ? AppColor.scaffold : const Color(0xFFF5EEFD);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: CustomAppBar(
        title: "Spin and Win",
        showBackButton: true,
        backgroundColor: bgColor,
        bottom: const PreferredSize(
          preferredSize: Size.zero,
          child: SizedBox.shrink(),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF7C4DFF)),
            );
          }

          final wheelSegments = controller.wheelSegments;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),

                // ── Big Header ──────────────────────────────────────
                const Text(
                  "Try Your Luck",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF7C3AED),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),

                // ── Subtitle / Spins Counter ────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.cardAlt,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF7C4DFF).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.rotate_right_rounded,
                        color: Color(0xFF9D6EFF),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Spins Left Today: ${controller.spinsRemaining.value} / ${controller.maxDailySpins.value}",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColor.textWhite,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // ── Spinning Wheel ──────────────────────────────────
                if (wheelSegments.isNotEmpty)
                  SizedBox(
                    width: 310,
                    height: 310,
                    child: SpinnerWheel<SpinSegmentModel>(
                      controller: controller.spinnerController,
                      segments: wheelSegments,
                      spinDuration: const Duration(seconds: 4),
                      indicatorPosition: IndicatorPosition.top,
                      indicatorColor: const Color(0xFFFFD700),
                      frame: WheelFrame.classic(
                        rimColor: const Color(0xFF5B21B6),
                        studColor: const Color(0xFFFFD700),
                        trimColor: const Color(0xFFFFD700),
                      ),
                      sliceBorderWidth: 2,
                      sliceBorderColor: Colors.white,
                      highlightWinner: true,
                      highlightColor: const Color(0xFFFFD700),
                      centerChild: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: Color(0xFF5B21B6),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      labelStyle: const WheelLabelStyle(
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      onComplete: (_, __) {},
                    ),
                  )
                else
                  const SizedBox(
                    height: 310,
                    child: Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF7C4DFF)),
                    ),
                  ),

                const SizedBox(height: 48),

                // ── Spin Button ─────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: controller.isSpinning.value ||
                            controller.spinsRemaining.value <= 0
                        ? null
                        : () => controller.onSpinTap(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                      disabledBackgroundColor:
                          const Color(0xFF7C3AED).withValues(alpha: 0.4),
                      foregroundColor: Colors.white,
                      elevation: 5,
                      shadowColor:
                          const Color(0xFF7C3AED).withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: controller.isSpinning.value
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            controller.spinsRemaining.value > 0
                                ? "Spin and Win"
                                : "No Spins Left Today",
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
