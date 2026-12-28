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
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(
                Icons.sports_esports_rounded,
                color: Color(0xFFA78BFA),
                size: 22,
              ),
              HS(8),
              Text(
                "Games Zone",
                style: AppText.h3.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                "Play · Win · Earn More",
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
                  title: "LUCKY SPIN",
                  subtitle: "Spin & Win Coins",
                  buttonLabel: "Play Now",
                  gradient: const [Color(0xFF28125C), Color(0xFF170B36)],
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
                  gradient: const [Color(0xFF2B105A), Color(0xFF1A0B3B)],
                  onTap: freeBonusController.onFreeBonusTap,
                ),
              ),
            ],
          ),
          VS(14),

          // Scratch & Win banner
          InkWell(
            onTap: scratchCardController.onScratchCardTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B1A78), Color(0xFF5B21B6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.45),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6D28D9).withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Image.asset(
                    AppAsset.scratchWin,
                    width: 62,
                    height: 62,
                    fit: BoxFit.contain,
                  ),
                  HS(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Scratch & Win",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFFD54F),
                          ),
                        ),
                        VS(4),
                        Text(
                          "Scratch the card and win guaranteed coins!",
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  HS(10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD54F),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      "Scratch Now",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2E1065),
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
  final List<Color> gradient;
  final VoidCallback onTap;

  const _GameCard({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Image.asset(
              image,
              width: 72,
              height: 72,
              fit: BoxFit.contain,
            ),
            VS(10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFFD54F),
                letterSpacing: 0.3,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            VS(2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.72),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            VS(12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6D28D9), Color(0xFF8B5CF6)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    buttonLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.play_arrow_rounded,
                    size: 14,
                    color: Colors.white,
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
