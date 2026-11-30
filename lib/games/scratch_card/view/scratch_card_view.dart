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
                        color: const Color(0xFF9D6EFF),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Scratch the card to reveal your reward!",
                      style: AppText.bodySm.copyWith(
                        color: AppColor.textGrey,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Claims remaining pill
                    Obx(() => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColor.cardAlt,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF9D6EFF)
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.confirmation_number_outlined,
                                  color: Color(0xFFFFD700), size: 16),
                              const SizedBox(width: 8),
                              Text(
                                "Remaining Today: ${controller.claimsRemaining.value}/${controller.dailyLimit.value}",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.textWhite,
                                ),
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
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.15),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                          Color(0xFFFFD700)),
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
                            backgroundColor: canClaim
                                ? const Color(0xFF7C3AED)
                                : Colors.white.withValues(alpha: 0.15),
                            foregroundColor: Colors.white,
                            elevation: canClaim ? 4 : 0,
                            shadowColor:
                                const Color(0xFF7C3AED).withValues(alpha: 0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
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
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  controller.isScratched.value
                                      ? "Claim ${controller.scratchPoints.value} Points"
                                      : "Scratch to Unlock",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: canClaim
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.4),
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
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Scratcher(
          key: scratchKey,
          brushSize: 36,
          threshold: 50,
          color: const Color(0xFF4C1D95),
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
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: const Color(0xFFFFD700),
          width: 3,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Golden Coin Badge
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFB300).withValues(alpha: 0.5),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.stars_rounded,
                color: Color(0xFF5B21B6),
                size: 48,
              ),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            "CONGRATULATIONS!",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFFFFD700),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),

          Obx(() => Text(
                "+${controller.scratchPoints.value}",
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              )),
          const Text(
            "POINTS WON",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFFC4B5FD),
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
