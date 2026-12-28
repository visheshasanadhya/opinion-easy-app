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
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(
        title: "Spin and Win",
        showBackButton: true,
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.primary),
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
                Text(
                  "Try Your Luck",
                  style: AppText.h1.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColor.primary,
                  ),
                ),
                const SizedBox(height: 10),

                // ── Subtitle / Spins Counter ────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColor.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColor.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.rotate_right_rounded,
                        color: AppColor.primary,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Spins Left Today: ${controller.spinsRemaining.value} / ${controller.maxDailySpins.value}",
                        style: AppText.labelSm,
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
                      indicatorColor: AppColor.gold,
                      frame: const WheelFrame.classic(
                        rimColor: AppColor.primary,
                        studColor: AppColor.gold,
                        trimColor: AppColor.gold,
                      ),
                      sliceBorderWidth: 2,
                      sliceBorderColor: AppColor.white,
                      highlightWinner: true,
                      highlightColor: AppColor.gold,
                      centerChild: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColor.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColor.blackOp(0.35),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: AppColor.primary,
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
                      child: CircularProgressIndicator(color: AppColor.primary),
                    ),
                  ),

                const SizedBox(height: 44),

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
                      backgroundColor: AppColor.primary,
                      disabledBackgroundColor: AppColor.cardAlt,
                      foregroundColor: AppColor.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: controller.spinsRemaining.value > 0
                              ? AppColor.primary
                              : AppColor.borderLight,
                        ),
                      ),
                    ),
                    child: controller.isSpinning.value
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: AppColor.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            controller.spinsRemaining.value > 0
                                ? "Spin and Win"
                                : "No Spins Left Today",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: controller.spinsRemaining.value > 0
                                  ? AppColor.white
                                  : AppColor.textGrey,
                              letterSpacing: 0.3,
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
