import 'package:cached_network_image/cached_network_image.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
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

                    // ── Top Ad Banner (Screenshot 1) ─────────────
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: AppBannerAd(),
                      ),
                    ),

                    // ── Unlock 1100 PT Rewards Card (Screenshot 1) ──
                    const SliverToBoxAdapter(
                      child: _UnlockQuizRewardCard(),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 18),
                    ),

                    // ── Games Section (Lucky Spin & Free Bonus) ───
                    SliverToBoxAdapter(
                      child: _buildGamesSection(),
                    ),

                    // ── Middle Ad Banner (Screenshot 1) ──────────
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: AppBannerAd(),
                      ),
                    ),

                    // ── Daily Reward (7-day streak) ──────────────
                    const SliverToBoxAdapter(
                      child: DailyRewardWidget(),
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
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _MiniSpinWheelArtwork(size: 78),
                        SizedBox(height: 12),
                        Text(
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
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _GoldMoneyBagArtwork(size: 78),
                        SizedBox(height: 12),
                        Text(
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

// ════════════════════════════════════════════════════════════
//  Unlock 1100 PT Quiz Milestone Card (Screenshot 1)
// ════════════════════════════════════════════════════════════
class _UnlockQuizRewardCard extends StatelessWidget {
  const _UnlockQuizRewardCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColor.isDark
              ? AppColor.borderLight
              : const Color(0xFFE9D5FF),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.isDark
                ? Colors.black.withValues(alpha: 0.35)
                : const Color(0xFF7C3AED).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Unlock 1100 PT Rewards",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColor.textWhite,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Play 10 Quiz, Earn 1100 PT in your Wallet",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColor.textGrey,
            ),
          ),
          const SizedBox(height: 18),

          // ── 10 Step Progress Track (Screenshot 1) ──
          _buildMilestoneTrack(),

          const SizedBox(height: 18),

          // ── Play Now Button ──
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                if (Get.isRegistered<BottomNavController>()) {
                  Get.find<BottomNavController>().selectedIndex.value = 0;
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                elevation: 4,
                shadowColor: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text(
                "Play Now",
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
    );
  }

  Widget _buildMilestoneTrack() {
    // Milestone gift at step 4
    const currentStep = 4;
    const totalSteps = 10;

    return Column(
      children: [
        // Dots row with connecting line and gift box at step 4
        Stack(
          alignment: Alignment.center,
          children: [
            // Background track line
            Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE9D5FF),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Filled track up to step 4
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (currentStep - 1) / (totalSteps - 1),
              child: Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Dots and gift node
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(totalSteps, (index) {
                final stepNum = index + 1;
                final isPassed = stepNum <= currentStep;
                final isGiftNode = stepNum == 4;

                if (isGiftNode) {
                  return Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF7C3AED).withValues(alpha: 0.45),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.card_giftcard_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  );
                }

                return Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isPassed
                        ? const Color(0xFF7C3AED)
                        : const Color(0xFFC4B5FD),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Step numbers row: 01 02 03 04 05 06 07 08 09 10
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(totalSteps, (index) {
            final stepNum = index + 1;
            final isCurrent = stepNum == currentStep;
            final label = stepNum < 10 ? "0$stepNum" : "$stepNum";

            return SizedBox(
              width: 22,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                  color:
                      isCurrent ? const Color(0xFF7C3AED) : AppColor.textGrey,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════
//  Mini Spinning Wheel Artwork (Screenshot 1)
// ════════════════════════════════════════════════════════════
class _MiniSpinWheelArtwork extends StatelessWidget {
  final double size;
  const _MiniSpinWheelArtwork({this.size = 76});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MiniWheelPainter(),
      ),
    );
  }
}

class _MiniWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer rim shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center, radius - 1, shadowPaint);

    // Outer gold rim
    final rimPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFFFDF00),
          Color(0xFFD4AF37),
          Color(0xFFFFF8DC),
          Color(0xFFB8860B),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 1, rimPaint);

    // Inner purple rim
    final innerRimPaint = Paint()
      ..color = const Color(0xFF5B21B6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 4, innerRimPaint);

    // Slices
    final sliceRadius = radius - 7;
    const sliceCount = 8;
    const sliceAngle = 2 * 3.141592653589793 / sliceCount;

    final sliceColors = [
      const Color(0xFFE11D48), // rose
      Colors.white,
      const Color(0xFF7C3AED), // purple
      Colors.white,
      const Color(0xFF2563EB), // blue
      Colors.white,
      const Color(0xFF6366F1), // indigo
      Colors.white,
    ];

    for (int i = 0; i < sliceCount; i++) {
      final startAngle = i * sliceAngle - 3.141592653589793 / 2;
      final paint = Paint()
        ..color = sliceColors[i]
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: sliceRadius),
        startAngle,
        sliceAngle,
        true,
        paint,
      );

      // slice border
      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: sliceRadius),
        startAngle,
        sliceAngle,
        true,
        borderPaint,
      );
    }

    // Center hub - white circle
    final hubWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.22, hubWhite);

    // Center hub - purple inner dot
    final hubPurple = Paint()
      ..color = const Color(0xFF5B21B6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.12, hubPurple);

    // Golden indicator at top pointing down
    final pointerPath = Path();
    final tip = Offset(center.dx, center.dy - sliceRadius + 3);
    pointerPath.moveTo(tip.dx, tip.dy);
    pointerPath.lineTo(tip.dx - 5, tip.dy - 8);
    pointerPath.lineTo(tip.dx + 5, tip.dy - 8);
    pointerPath.close();

    final pointerPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
      ).createShader(Rect.fromLTWH(tip.dx - 5, tip.dy - 8, 10, 8))
      ..style = PaintingStyle.fill;
    canvas.drawPath(pointerPath, pointerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ════════════════════════════════════════════════════════════
//  3D Gold Money Bag Artwork (Screenshot 1)
// ════════════════════════════════════════════════════════════
class _GoldMoneyBagArtwork extends StatelessWidget {
  final double size;
  const _GoldMoneyBagArtwork({this.size = 76});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MoneyBagPainter(),
      ),
    );
  }
}

class _MoneyBagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Coins at the base (left and right stacks)
    final coinPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFEA79), Color(0xFFFFB300), Color(0xFFD97706)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final coinBorder = Paint()
      ..color = const Color(0xFFB45309)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    void drawCoin(double cx, double cy, double rx, double ry) {
      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: rx * 2,
        height: ry * 2,
      );
      canvas.drawOval(rect, coinPaint);
      canvas.drawOval(rect, coinBorder);
    }

    // Bottom left coin stack
    drawCoin(w * 0.22, h * 0.88, 11, 4.5);
    drawCoin(w * 0.20, h * 0.82, 11, 4.5);
    drawCoin(w * 0.18, h * 0.76, 11, 4.5);

    // Bottom right coin stack
    drawCoin(w * 0.78, h * 0.88, 11, 4.5);
    drawCoin(w * 0.80, h * 0.82, 11, 4.5);
    drawCoin(w * 0.75, h * 0.76, 11, 4.5);

    // Forefront center coins
    drawCoin(w * 0.38, h * 0.92, 12, 5);
    drawCoin(w * 0.62, h * 0.92, 12, 5);

    // Money Bag Body (pouch)
    final bagPath = Path();
    final neckLeft = Offset(w * 0.40, h * 0.36);
    final neckRight = Offset(w * 0.60, h * 0.36);

    bagPath.moveTo(neckLeft.dx, neckLeft.dy);
    bagPath.cubicTo(
      w * 0.16,
      h * 0.48,
      w * 0.18,
      h * 0.84,
      w * 0.50,
      h * 0.86,
    );
    bagPath.cubicTo(
      w * 0.82,
      h * 0.84,
      w * 0.84,
      h * 0.48,
      neckRight.dx,
      neckRight.dy,
    );
    bagPath.close();

    final bagGradient = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.15, -0.1),
        radius: 0.75,
        colors: [
          Color(0xFFFFF176),
          Color(0xFFFFB300),
          Color(0xFFF57C00),
          Color(0xFFB45309),
        ],
      ).createShader(Rect.fromLTWH(w * 0.15, h * 0.30, w * 0.70, h * 0.60));

    canvas.drawPath(bagPath, bagGradient);

    // Bag ruffled top (above neck)
    final rufflePath = Path();
    rufflePath.moveTo(neckLeft.dx, neckLeft.dy);
    rufflePath.cubicTo(
      w * 0.34,
      h * 0.20,
      w * 0.42,
      h * 0.14,
      w * 0.50,
      h * 0.18,
    );
    rufflePath.cubicTo(
      w * 0.58,
      h * 0.14,
      w * 0.66,
      h * 0.20,
      neckRight.dx,
      neckRight.dy,
    );
    rufflePath.close();

    final rufflePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFCA28), Color(0xFFF57F17)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(w * 0.34, h * 0.14, w * 0.32, h * 0.24));
    canvas.drawPath(rufflePath, rufflePaint);

    // Neck tie string
    final tiePaint = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(neckLeft.dx - 2, neckLeft.dy),
      Offset(neckRight.dx + 2, neckRight.dy),
      tiePaint,
    );

    // Currency '$' symbol on the bag
    const textStyle = TextStyle(
      color: Color(0xFF78350F),
      fontSize: 22,
      fontWeight: FontWeight.w900,
    );
    final textSpan = const TextSpan(text: '\$', style: textStyle);
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((w - textPainter.width) / 2, h * 0.48),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
