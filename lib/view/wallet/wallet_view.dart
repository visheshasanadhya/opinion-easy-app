import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/games/daily_reward/controller/daily_reward_controller.dart';
import 'package:opinion_easy/games/daily_reward/view/daily_reward_widget.dart';
import 'package:opinion_easy/games/free_bonus/controller/free_bonus_controller.dart';
import 'package:opinion_easy/games/scratch_card/controller/scratch_card_controller.dart';
import 'package:opinion_easy/games/spinning_wheel/view/spinning_wheel_view.dart';

class WalletView extends StatefulWidget {
  const WalletView({super.key});

  @override
  State<WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<WalletView> {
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshData());
  }

  Future<void> _refreshData() async {
    await Future.wait([
      dailyRewardController.fetchStatus(),
      freeBonusController.fetchStatus(),
      scratchCardController.fetchStatus(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(
        title: "My Wallet",
        showBackButton: false,
      ),
      body: SafeArea(
        child: AppRefresh(
          onRefresh: _refreshData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: VS(16)),

              // ── Daily Reward ─────────────────────────────
              const SliverToBoxAdapter(child: DailyRewardWidget()),

              // ── Games Zone ───────────────────────────────
              SliverToBoxAdapter(child: _buildGamesSection()),

              const SliverToBoxAdapter(child: VS(30)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGamesSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(
                Icons.sports_esports_rounded,
                color: AppColor.primary,
                size: 21,
              ),
              HS(8),
              Text(
                "Games Zone",
                style: AppText.h3.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                "Play · Win · Earn",
                style: AppText.captionSm.copyWith(fontSize: 11),
              ),
            ],
          ),
          VS(14),

          // Lucky Spin & Free Bonus row
          Row(
            children: [
              Expanded(
                child: _GameCard(
                  image: AppAsset.spinningWheel,
                  title: "Lucky Spin",
                  subtitle: "Spin & Win Coins",
                  buttonLabel: "Play Now",
                  onTap: () => Get.to(() => const SpinningWheelView()),
                ),
              ),
              HS(12),
              Expanded(
                child: _GameCard(
                  image: AppAsset.freeBonus,
                  title: "Free Bonus",
                  subtitle: "Get Free Coins",
                  buttonLabel: "Claim Now",
                  onTap: freeBonusController.onFreeBonusTap,
                ),
              ),
            ],
          ),
          VS(14),

          // Scratch & Win banner
          InkWell(
            onTap: scratchCardController.onScratchCardTap,
            borderRadius: BorderRadius.circular(AppDeco.radiusLg),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: AppColor.gradientPurpleCard,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppDeco.radiusLg),
                border: Border.all(
                  color: AppColor.primary.withValues(alpha: 0.35),
                ),
                boxShadow: AppColor.isDark
                    ? null
                    : [
                        BoxShadow(
                          color: AppColor.primary.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  Image.asset(
                    AppAsset.scratchWin,
                    width: 58,
                    height: 58,
                    fit: BoxFit.contain,
                  ),
                  HS(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Scratch & Win",
                          style: AppText.h4.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        VS(4),
                        Text(
                          "Scratch the card and win guaranteed coins!",
                          style: AppText.captionSm.copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  HS(10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Text(
                      "Scratch",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColor.white,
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
}

class _GameCard extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onTap;

  const _GameCard({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDeco.radiusLg),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
        decoration: BoxDecoration(
          color: AppColor.card,
          borderRadius: BorderRadius.circular(AppDeco.radiusLg),
          border: Border.all(color: AppColor.borderLight),
          boxShadow: AppColor.isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColor.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                image,
                width: 60,
                height: 60,
                fit: BoxFit.contain,
              ),
            ),
            VS(10),
            Text(
              title,
              style: AppText.body.copyWith(fontWeight: FontWeight.w800),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            VS(2),
            Text(
              subtitle,
              style: AppText.captionSm.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            VS(12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AppColor.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    buttonLabel,
                    style: const TextStyle(
                      color: AppColor.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.play_arrow_rounded,
                    size: 14,
                    color: AppColor.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
