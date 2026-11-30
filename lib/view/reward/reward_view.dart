import 'package:cached_network_image/cached_network_image.dart';
import 'package:opinion_easy/core/admob/ad_widgets.dart';
import 'package:opinion_easy/controller/daily_reward_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/controller/reward_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/games/free_bonus/controller/free_bonus_controller.dart';
import 'package:opinion_easy/games/scratch_card/controller/scratch_card_controller.dart';
import 'package:opinion_easy/games/spinning_wheel/view/spinning_wheel_view.dart';
import 'package:opinion_easy/view/reward/widgets/daily_reward_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class RewardView extends StatefulWidget {
  const RewardView({super.key});

  @override
  State<RewardView> createState() => _RewardViewState();
}

class _RewardViewState extends State<RewardView> {
  final RewardController rewardController = Get.isRegistered<RewardController>()
      ? Get.find<RewardController>()
      : Get.put(RewardController());
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController());
  final DailyRewardController dailyRewardController =
      Get.isRegistered<DailyRewardController>()
          ? Get.find<DailyRewardController>()
          : Get.put(DailyRewardController());
  final FreeBonusController freeBonusController =
      Get.isRegistered<FreeBonusController>()
          ? Get.find<FreeBonusController>()
          : Get.put(FreeBonusController());
  final ScratchCardController scratchCardController =
      Get.isRegistered<ScratchCardController>()
          ? Get.find<ScratchCardController>()
          : Get.put(ScratchCardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(
        title: "Rewards Store",
        showBackButton: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AppRefresh(
                onRefresh: () async {
                  await Future.wait([
                    rewardController.fetchRewards(),
                    profileController.fetchProfile(),
                    dailyRewardController.fetchStatus(),
                    freeBonusController.fetchStatus(),
                    scratchCardController.fetchStatus(),
                  ]);
                },
                child: CustomScrollView(
                  slivers: [
                    // ── Balance card ─────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        child: _buildBalanceCard(),
                      ),
                    ),

                    // ── Daily Reward ─────────────────────────────
                    const SliverToBoxAdapter(
                      child: DailyRewardWidget(),
                    ),

                    // ── Games Section (Lucky Spin & Free Bonus) ───
                    SliverToBoxAdapter(
                      child: _buildGamesSection(),
                    ),

                    // ── Section heading ──────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
                        child: Row(
                          children: [
                            Icon(
                              Icons.stars_rounded,
                              color: AppColor.textWhite,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text("Available Rewards", style: AppText.h4),
                          ],
                        ),
                      ),
                    ),

                    // ── Grid ────────────────────────────────────
                    Obx(() {
                      if (rewardController.isLoading.value) {
                        return _shimmerGrid();
                      }
                      final rewards =
                          rewardController.rewards.value?.data ?? [];
                      if (rewards.isEmpty) {
                        return _emptyState();
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.72,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) =>
                                _buildRewardCard(context, rewards[index]),
                            childCount: rewards.length,
                          ),
                        ),
                      );
                    }),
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

  // ── Games Section (Lucky Spin) ──────────────────────────

  Widget _buildGamesSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.sports_esports_rounded,
                color: Color(0xFF9D6EFF),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                "Games Zone",
                style: AppText.h4,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Lucky Spin Card
              Expanded(
                child: InkWell(
                  onTap: () {
                    Get.to(() => const SpinningWheelView());
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: 175,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6B21A8), Color(0xFF7E22CE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF7E22CE).withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AppAsset.spinningWheel,
                          width: 80,
                          height: 80,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Lucky Spin",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFD700),
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black45,
                                offset: Offset(0, 1.5),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Free Bonus Card
              Expanded(
                child: InkWell(
                  onTap: () {
                    freeBonusController.onFreeBonusTap();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    height: 175,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF581C87), Color(0xFF6B21A8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF6B21A8).withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AppAsset.freeBonus,
                          width: 80,
                          height: 80,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Free Bonus",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFD700),
                            letterSpacing: 0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black45,
                                offset: Offset(0, 1.5),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Scratch & Win Card
          InkWell(
            onTap: () {
              scratchCardController.onScratchCardTap();
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4C1D95), Color(0xFF6D28D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6D28D9).withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.15),
                      border: Border.all(
                        color: const Color(0xFFFFD700),
                        width: 2.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.style_rounded,
                      color: Color(0xFFFFD700),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Scratch & Win",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFFD700),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Watch ad & scratch to win guaranteed points!",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Scratch",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4C1D95),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Balance card ────────────────────────────────────────────

  Widget _buildBalanceCard() {
    return Container(
      decoration: AppDeco.card,
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      color: AppColor.textGrey,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "YOUR BALANCE",
                      style: AppText.hint.copyWith(
                        fontSize: 11,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          "${profileController.profile.value?.points ?? 0}",
                          style: AppText.display,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "pts",
                        style: AppText.body.copyWith(color: AppColor.textGrey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text("available to redeem", style: AppText.captionSm),
              ],
            ),
          ),
          Container(width: 1, height: 60, color: AppColor.borderFaint),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Monthly\nLimit", style: AppText.captionSm),
              const SizedBox(height: 8),
              Obx(
                () => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColor.borderLight),
                  ),
                  child: Text(
                    "${rewardController.remainingRedemption.value}",
                    style: AppText.h3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Reward card ─────────────────────────────────────────────

  Widget _buildRewardCard(BuildContext context, dynamic reward) {
    final userPts = profileController.profile.value?.points ?? 0;
    final canAfford = userPts >= (reward.points ?? 0);

    return Container(
      decoration: AppDeco.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Expanded(
            flex: 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppDeco.radius - 1),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: reward.imageUrl,
                    memCacheWidth: 400,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppColor.cardAlt),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColor.cardAlt,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColor.textGrey,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                // Points badge
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.cardAlt,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColor.borderLight),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.stars_rounded,
                          color: AppColor.gold,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          "${reward.points}",
                          style: AppText.micro.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Info
          Expanded(
            flex: 9,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    reward.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelSm,
                  ),
                  Obx(() {
                    final isRedeeming =
                        rewardController.isRedeeming.value == reward.id;
                    return SizedBox(
                      width: double.infinity,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: (isRedeeming || !canAfford)
                            ? null
                            : () => _handleRedeem(context, reward),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canAfford
                              ? (AppColor.isDark
                                  ? AppColor.white
                                  : AppColor.primary)
                              : Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: canAfford
                                  ? (AppColor.isDark
                                      ? AppColor.white
                                      : AppColor.primary)
                                  : AppColor.borderLight,
                            ),
                          ),
                        ),
                        child: isRedeeming
                            ? SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColor.isDark
                                      ? AppColor.black
                                      : Colors.white,
                                ),
                              )
                            : Text(
                                canAfford ? "Redeem" : "Need more pts",
                                style: AppText.micro.copyWith(
                                  color: canAfford
                                      ? (AppColor.isDark
                                          ? AppColor.black
                                          : Colors.white)
                                      : AppColor.textGrey,
                                  fontSize: 11,
                                ),
                              ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Redeem dialog ───────────────────────────────────────────

  void _handleRedeem(BuildContext context, dynamic reward) {
    showDialog(
      context: context,
      barrierColor: AppColor.blackOp(0.7),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: AppColor.card,
            borderRadius: BorderRadius.circular(AppDeco.radiusLg),
            border: Border.all(color: AppColor.borderLight),
          ),
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: AppDeco.circleBorder,
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  size: 32,
                  color: AppColor.white,
                ),
              ),
              const SizedBox(height: 18),
              Text("Redeem Reward", style: AppText.h2),
              const SizedBox(height: 10),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: AppText.caption,
                  children: [
                    const TextSpan(text: "Redeeming "),
                    TextSpan(
                      text: reward.name,
                      style: AppText.caption.copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const TextSpan(text: " for "),
                    TextSpan(
                      text: "${reward.points} pts",
                      style: AppText.caption.copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColor.borderFaint),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColor.textGrey,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Amount will reach your bank within 7 working days",
                        style: AppText.captionSm,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: BorderSide(color: AppColor.borderLight),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDeco.radius),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: AppText.bodyMd.copyWith(
                          color: AppColor.textGrey,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        final ok = await rewardController.redeem(reward.id);
                        if (ok && context.mounted) {
                          Get.snackbar(
                            "Success!",
                            "Redemption request submitted",
                            backgroundColor: AppColor.card,
                            colorText: AppColor.white,
                            margin: const EdgeInsets.all(16),
                            borderRadius: 14,
                            snackPosition: SnackPosition.TOP,
                          );
                          profileController.fetchProfile();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDeco.radius),
                        ),
                      ),
                      child: Text(
                        "Confirm",
                        style: AppText.bodyMd.copyWith(color: AppColor.black),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Shimmer grid ────────────────────────────────────────────

  Widget _shimmerGrid() {
    return SliverPadding(
      padding: const EdgeInsets.all(20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, __) => Shimmer.fromColors(
            baseColor: AppColor.shimmerBase,
            highlightColor: AppColor.shimmerHighlight,
            child: Container(decoration: AppDeco.card),
          ),
          childCount: 6,
        ),
      ),
    );
  }

  // ── Empty state ─────────────────────────────────────────────

  Widget _emptyState() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppDeco.circleBorder,
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: AppColor.white,
              ),
            ),
            const SizedBox(height: 20),
            Text("No rewards available yet", style: AppText.h4),
            const SizedBox(height: 6),
            Text("Check back later!", style: AppText.caption),
          ],
        ),
      ),
    );
  }
}
