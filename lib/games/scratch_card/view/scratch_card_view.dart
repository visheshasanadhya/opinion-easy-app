import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/core/admob/ad_widgets.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/games/scratch_card/controller/scratch_card_controller.dart';
import 'package:scratcher/scratcher.dart';

class ScratchCardView extends StatefulWidget {
  const ScratchCardView({super.key});

  @override
  State<ScratchCardView> createState() => _ScratchCardViewState();
}

class _ScratchCardViewState extends State<ScratchCardView> {
  final ScratchCardController controller =
      Get.isRegistered<ScratchCardController>()
          ? Get.find<ScratchCardController>()
          : Get.put(ScratchCardController());

  final GlobalKey<ScratcherState> scratchKey = GlobalKey<ScratcherState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(
        title: "Scratch and Win",
        showBackButton: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    // Heading
                    Text(
                      "Try Your Luck",
                      style: AppText.h2.copyWith(
                        color: AppColor.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Scratch the card to reveal your reward!",
                      style: AppText.caption,
                    ),
                    const SizedBox(height: 16),

                    // Claims remaining pill
                    Obx(() => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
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
                              const Icon(Icons.confirmation_number_outlined,
                                  color: AppColor.orange, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                "Remaining Today: ${controller.claimsRemaining.value}/${controller.dailyLimit.value}",
                                style: AppText.labelSm,
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 28),

                    // Scratch Card Container
                    _buildScratchCard(),
                    const SizedBox(height: 24),

                    // Scratch progress or instructions
                    Obx(() {
                      if (!controller.isScratched.value) {
                        return Column(
                          children: [
                            Text(
                              "👆 Scratch with your finger",
                              style: TextStyle(
                                color: AppColor.textGrey,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: 180,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value:
                                      (controller.scratchProgress.value / 100.0)
                                          .clamp(0.0, 1.0),
                                  backgroundColor: AppColor.borderLight,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                          AppColor.primary),
                                  minHeight: 6,
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      return const SizedBox.shrink();
                    }),

                    const SizedBox(height: 20),

                    // Claim Button
                    Obx(() {
                      final canClaim = controller.isScratched.value &&
                          !controller.hasClaimedCurrent.value;

                      return SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                canClaim ? AppColor.primary : AppColor.cardAlt,
                            disabledBackgroundColor: AppColor.cardAlt,
                            foregroundColor: AppColor.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: canClaim
                                    ? AppColor.primary
                                    : AppColor.borderLight,
                              ),
                            ),
                          ),
                          onPressed:
                              canClaim ? () => controller.claimReward() : null,
                          child: controller.isClaiming.value
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColor.white,
                                  ),
                                )
                              : Text(
                                  controller.isScratched.value
                                      ? "Claim ${controller.scratchPoints.value} Points"
                                      : "Scratch to Unlock",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: canClaim
                                        ? AppColor.white
                                        : AppColor.textGrey,
                                  ),
                                ),
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            const AppBannerAd(),
          ],
        ),
      ),
    );
  }

  Widget _buildScratchCard() {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDeco.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColor.primary.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDeco.radiusLg),
        child: Scratcher(
          key: scratchKey,
          brushSize: 36,
          threshold: 50,
          color: AppColor.primary,
          onChange: (value) {
            controller.onProgressUpdate(value);
          },
          onThreshold: () {
            scratchKey.currentState?.reveal();
            controller.onThresholdReached();
          },
          child: _buildPrizeContent(),
        ),
      ),
    );
  }

  Widget _buildPrizeContent() {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColor.gradientPurpleCard,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColor.primary.withValues(alpha: 0.45),
          width: 2.5,
        ),
        borderRadius: BorderRadius.circular(AppDeco.radiusLg),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Badge
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColor.primary.withValues(alpha: 0.16),
              border: Border.all(
                color: AppColor.primary.withValues(alpha: 0.35),
                width: 2,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.stars_rounded,
                color: AppColor.primary,
                size: 44,
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            "CONGRATULATIONS!",
            style: AppText.micro.copyWith(
              fontSize: 12,
              color: AppColor.primary,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),

          Obx(() => Text(
                "+${controller.scratchPoints.value}",
                style: AppText.display.copyWith(fontSize: 40),
              )),
          Text(
            "POINTS WON",
            style: AppText.captionSm.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
