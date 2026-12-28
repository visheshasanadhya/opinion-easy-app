import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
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
          gradient: const LinearGradient(
            colors: [Color(0xFF1F1147), Color(0xFF160B35)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFF8B5CF6).withValues(alpha: 0.45),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7C3AED).withValues(alpha: 0.22),
              blurRadius: 18,
              offset: const Offset(0, 6),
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
                    color: const Color(0xFFFFC107).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: Color(0xFFFFD54F),
                    size: 24,
                  ),
                ),
                HS(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Daily Reward",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      VS(2),
                      Text(
                        "Come back daily and claim your coins!",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Streak: $streak ${streak == 1 ? 'Day' : 'Days'}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      HS(4),
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 14,
                        color: Color(0xFFFF8A3D),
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
            SizedBox(
              width: double.infinity,
              height: 48,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: claimedToday
                        ? [const Color(0xFF4C1D95), const Color(0xFF5B21B6)]
                        : [const Color(0xFF6D28D9), const Color(0xFF8B5CF6)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: isClaiming ? null : controller.onClaimTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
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
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              claimedToday
                                  ? Icons.check_circle_rounded
                                  : Icons.card_giftcard_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                            HS(8),
                            Text(
                              claimedToday ? "Claimed Today" : "Claim Reward",
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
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
            ? const Color(0xFF3B1B8C).withValues(alpha: 0.65)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted
              ? const Color(0xFFA855F7)
              : Colors.white.withValues(alpha: 0.12),
          width: highlighted ? 1.5 : 1,
        ),
        boxShadow: [
          if (highlighted)
            BoxShadow(
              color: const Color(0xFF9333EA).withValues(alpha: 0.45),
              blurRadius: 10,
              spreadRadius: 0.5,
            ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "Day ${day.day}",
            style: TextStyle(
              color: highlighted ? Colors.white : Colors.white70,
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
                      color: Color(0xFF7C3AED),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  )
                : Image.asset(
                    AppAsset.coin,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFFFC107),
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
                color: Color(0xFFFFD54F),
                size: 11,
              ),
              const SizedBox(width: 2),
              Text(
                "${day.points}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
