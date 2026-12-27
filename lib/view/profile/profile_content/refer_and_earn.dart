import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/controller/referral_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/btn_widget.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:share_plus/share_plus.dart';

const String shareSubject = "Join Opinion Easy — Use My Referral Code";

class ReferAndEarnView extends StatelessWidget {
  final ProfileController profileController = Get.find<ProfileController>();
  final ReferralController referralController =
      Get.isRegistered<ReferralController>()
          ? Get.find<ReferralController>()
          : Get.put(ReferralController());

  ReferAndEarnView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(title: "Refer & Earn", showBackButton: true),
      body: RefreshIndicator(
        onRefresh: referralController.fetchReferrals,
        child: Obx(() {
          final data = referralController.referral.value;
          final code = data?.referralCode ??
              profileController.profile.value?.refferalCode ??
              "NA";
          final rewardPts = data?.rewardPerReferral ?? 500;
          final totalCount = data?.referralCount ??
              profileController.profile.value?.totalReferrals ??
              0;
          final totalEarned = data?.totalRewardsEarned ?? 0;
          final rules = data?.rules ??
              [
                "Share your unique referral code with friends.",
                "When a friend signs up using your code, they become your referral.",
                "You earn $rewardPts points for every valid referral.",
              ];
          final list = data?.referralList ?? [];

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero Card ──────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: AppDeco.card,
                  child: Column(
                    children: [
                      Image.asset(
                        AppAsset.referEarn,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                      VS(16),
                      Text(
                        "Invite Friends & Earn\n$rewardPts Points Each",
                        textAlign: TextAlign.center,
                        style: AppText.h2.copyWith(height: 1.3),
                      ),
                      VS(8),
                      Text(
                        "Share your unique code and earn $rewardPts points for every friend who joins Opinion Easy.",
                        textAlign: TextAlign.center,
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                VS(14),

                // ── Stats Row: Referrals & Total Earned ───
                Row(
                  children: [
                    _statTile(
                      icon: Icons.group_add_rounded,
                      color: const Color(0xFF38BDF8),
                      value: "$totalCount",
                      label: "Total Referrals",
                    ),
                    HS(12),
                    _statTile(
                      icon: Icons.monetization_on_rounded,
                      color: Colors.amber,
                      value: "$totalEarned",
                      label: "Points Earned",
                    ),
                  ],
                ),
                VS(14),

                // ── Referral Code Box ──────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: AppDeco.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Your Referral Code", style: AppText.hint),
                      VS(10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.cardAlt,
                          borderRadius: BorderRadius.circular(AppDeco.radius),
                          border: Border.all(color: AppColor.borderLight),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              code,
                              style: AppText.h1.copyWith(letterSpacing: 4),
                            ),
                            GestureDetector(
                              onTap: () => _copyCode(code),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColor.cardLight,
                                  borderRadius: BorderRadius.circular(10),
                                  border:
                                      Border.all(color: AppColor.borderLight),
                                ),
                                child: Icon(
                                  Icons.copy_rounded,
                                  color: AppColor.textWhite,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      VS(14),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryBtnWidget(
                              name: "Share Code",
                              onTap: () => _shareCode(code, rewardPts, context),
                              horizontalPadding: 0,
                            ),
                          ),
                          HS(12),
                          Expanded(
                            child: SecondaryBtnWidget(
                              name: "Copy Code",
                              onTap: () => _copyCode(code),
                              horizontalPadding: 0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                VS(16),

                // ── Rules ──────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: AppDeco.card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("How It Works",
                          style:
                              AppText.body.copyWith(fontWeight: FontWeight.w800)),
                      VS(10),
                      ...rules.map((rule) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    size: 16, color: AppColor.green),
                                HS(8),
                                Expanded(
                                  child: Text(rule, style: AppText.captionSm),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
                VS(16),

                // ── Referral List ──────────────────────────
                Text(
                  "Your Referrals ($totalCount)",
                  style: AppText.body.copyWith(fontWeight: FontWeight.w800),
                ),
                VS(10),
                if (referralController.isLoading.value && list.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (list.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: AppDeco.card,
                    child: Center(
                      child: Text(
                        "No referrals yet. Share your code to start earning!",
                        style: AppText.captionSm,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...list.map((u) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: AppDeco.card,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor:
                                  AppColor.primary.withValues(alpha: 0.15),
                              child: ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: u.profilePic ?? '',
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Text(
                                    u.name.isNotEmpty
                                        ? u.name[0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      color: AppColor.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            HS(12),
                            Expanded(
                              child: Text(
                                u.name,
                                style: AppText.body
                                    .copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColor.green.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "+${u.pointsEarned} Pts",
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColor.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                VS(30),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _statTile({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppDeco.card,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            HS(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: AppText.h3.copyWith(fontWeight: FontWeight.w800)),
                  Text(label,
                      style: AppText.captionSm,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareCode(String code, int rewardPts, BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    final shareText = "🎉 Join Opinion Easy and earn points!\n\n"
        "Use my referral code: $code\n\n"
        "Sign up now and help us earn $rewardPts bonus points!";
    final shareResult = await SharePlus.instance.share(
      ShareParams(
        text: shareText,
        subject: shareSubject,
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
    if (shareResult.status == ShareResultStatus.success) {
      Get.snackbar(
        "Shared! 🚀",
        "Referral code shared successfully",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    Get.snackbar(
      "Copied! 🎉",
      "Referral code copied to clipboard",
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
