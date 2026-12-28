import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/btn_widget.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/games/daily_reward/controller/daily_reward_controller.dart';
import 'package:opinion_easy/games/daily_reward/model/daily_reward_model.dart';

class DailyRewardWidget extends StatelessWidget {
  const DailyRewardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<DailyRewardController>()
        ? Get.find<DailyRewardController>()
        : Get.put(DailyRewardController());

    return Obx(() {
      final days = controller.days;
      final isClaiming = controller.isClaiming.value;
      final streak = controller.currentStreak.value;
      final claimedToday = controller.todayClaimed.value;

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppColor.gradientPurpleCard,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppDeco.radiusLg),
          border: Border.all(
            color: AppColor.primary.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: AppColor.isDark
              ? null
              : [
                  BoxShadow(
                    color: AppColor.primary.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header: Icon | Title + Subtitle | Streak Pill ──
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColor.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColor.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: AppColor.primary,
                    size: 22,
                  ),
                ),
                HS(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Daily Reward",
                        style: AppText.h4.copyWith(fontWeight: FontWeight.w800),
                      ),
                      VS(2),
                      Text(
                        "Come back daily and claim your coins!",
                        style: AppText.captionSm.copyWith(fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColor.card.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColor.borderLight),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "$streak ${streak == 1 ? 'Day' : 'Days'}",
                        style: AppText.labelSm.copyWith(fontSize: 11),
                      ),
                      HS(4),
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 14,
                        color: AppColor.orange,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            VS(16),

            // ── 7-Day Row ─────────────────────────────────────
            Row(
              children: List.generate(7, (index) {
                final dayNum = index + 1;
                final dayData = days.firstWhere(
                  (d) => d.day == dayNum,
                  orElse: () => DailyRewardDay(
                    day: dayNum,
                    points: dayNum * 10,
                    isClaimed: false,
                    isToday: dayNum == 1,
                  ),
                );
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.5),
                    child: _DayTile(day: dayData),
                  ),
                );
              }),
            ),
            VS(16),

            // ── Claim Button ──────────────────────────────────
            if (isClaiming)
              Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColor.primary.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: AppColor.white,
                      strokeWidth: 2.5,
                    ),
                  ),
                ),
              )
            else
              PrimaryBtnWidget(
                name: claimedToday ? "Claimed Today" : "Claim Reward",
                icon: claimedToday
                    ? Icons.check_circle_rounded
                    : Icons.card_giftcard_rounded,
                onTap: controller.onClaimTap,
              ),
          ],
        ),
      );
    });
  }
}

class _DayTile extends StatelessWidget {
  final DailyRewardDay day;

  const _DayTile({required this.day});

  @override
  Widget build(BuildContext context) {
    final highlighted = day.isToday;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColor.primary.withValues(alpha: AppColor.isDark ? 0.25 : 0.14)
            : AppColor.card.withValues(alpha: AppColor.isDark ? 0.55 : 0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted ? AppColor.primary : AppColor.borderLight,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Day ${day.day}",
            style: TextStyle(
              color: highlighted ? AppColor.textWhite : AppColor.textGrey,
              fontSize: 9.5,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
            ),
            maxLines: 1,
          ),
          VS(7),
          SizedBox(
            height: 24,
            width: 24,
            child: day.isClaimed
                ? Container(
                    decoration: const BoxDecoration(
                      color: AppColor.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColor.white,
                      size: 15,
                    ),
                  )
                : Image.asset(
                    AppAsset.coin,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.monetization_on_rounded,
                      color: AppColor.gold,
                      size: 22,
                    ),
                  ),
          ),
          VS(7),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: AppColor.orange,
                size: 11,
              ),
              const SizedBox(width: 2),
              Text(
                "${day.points}",
                style: AppText.micro.copyWith(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
