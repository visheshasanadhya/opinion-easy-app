import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/games/daily_reward/controller/daily_reward_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/games/daily_reward/model/daily_reward_model.dart';

class DailyRewardWidget extends StatelessWidget {
  const DailyRewardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DailyRewardController());

    return Obx(() {
      final days = controller.days;
      final isClaiming = controller.isClaiming.value;

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
        decoration: BoxDecoration(
          color: AppColor.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.25),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColor.isDark
                  ? Colors.black.withValues(alpha: 0.4)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Section Title ─────────────────────────────────
            const Text(
              "DAILY REWARD",
              style: TextStyle(
                color: Color(0xFF9D6EFF),
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 14),

            // ── 7-Day Row ─────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    child: _buildDayItem(dayData),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),

            // ── Claim Button ──────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: isClaiming ? null : () => controller.onClaimTap(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C4DFF),
                  disabledBackgroundColor:
                      const Color(0xFF7C4DFF).withValues(alpha: 0.6),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: const Color(0xFF7C4DFF).withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: isClaiming
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        "Claim",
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
    });
  }

  Widget _buildDayItem(DailyRewardDay day) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Day Label
        Text(
          "Day ${day.day}",
          style: TextStyle(
            color: day.isToday
                ? const Color(0xFF9D6EFF)
                : AppColor.textGrey,
            fontSize: 10,
            fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),

        // White card containing icon and points badge
        Container(
          decoration: BoxDecoration(
            color: AppColor.cardAlt,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: day.isToday
                  ? const Color(0xFF7C3AED)
                  : AppColor.borderLight,
              width: day.isToday ? 1.5 : 1.0,
            ),
            boxShadow: [
              if (day.isToday)
                BoxShadow(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.35),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon container
              Container(
                height: 34,
                alignment: Alignment.center,
                child: day.isClaimed
                    ? Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                      )
                    : Image.asset(
                        AppAsset.coin,
                        width: 22,
                        height: 22,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.monetization_on_rounded,
                          color: Color(0xFFFFC107),
                          size: 22,
                        ),
                      ),
              ),

              // Points bottom banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 2.5),
                decoration: BoxDecoration(
                  gradient: day.isClaimed
                      ? const LinearGradient(
                          colors: [Color(0xFF8B5CF6), Color(0xFFA855F7)],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFFE5A93C), Color(0xFFF3C68F)],
                        ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(6),
                  ),
                ),
                child: Text(
                  "${day.points}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
