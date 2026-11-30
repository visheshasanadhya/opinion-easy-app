import 'package:flutter/material.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/service/streak_config_service.dart';

class StreakBottomSheet extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;
  final bool hasAnsweredToday;

  const StreakBottomSheet({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
    required this.hasAnsweredToday,
  });

  static void show(
    BuildContext context, {
    required int currentStreak,
    required int longestStreak,
    required bool hasAnsweredToday,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StreakBottomSheet(
        currentStreak: currentStreak,
        longestStreak: longestStreak,
        hasAnsweredToday: hasAnsweredToday,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColor.isDark;
    // Use dynamic milestones from admin settings (with fallback)
    final milestones = StreakConfigService.milestones;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF13131A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Drag handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColor.borderLight,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          VS(24),

          // Flame Icon with Glow
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF3366), Color(0xFFFF9900)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF5500).withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
              size: 44,
            ),
          ),
          VS(16),

          Text(
            "$currentStreak Day Streak!",
            style: AppText.h2.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          VS(6),
          Text(
            hasAnsweredToday
                ? "You've protected your streak for today! 🎉"
                : "Answer 1 poll before midnight to keep your flame alive!",
            textAlign: TextAlign.center,
            style: AppText.bodySm.copyWith(
              color: hasAnsweredToday ? AppColor.green : const Color(0xFFFF9900),
              fontWeight: FontWeight.w600,
            ),
          ),
          VS(24),

          // ── Stat Row ──────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColor.cardAlt,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.borderLight),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "$currentStreak",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : AppColor.black,
                        ),
                      ),
                      VS(4),
                      Text("Current Streak", style: AppText.captionSm),
                    ],
                  ),
                ),
              ),
              HS(14),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColor.cardAlt,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColor.borderLight),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "$longestStreak",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : AppColor.black,
                        ),
                      ),
                      VS(4),
                      Text("Best Streak", style: AppText.captionSm),
                    ],
                  ),
                ),
              ),
            ],
          ),
          VS(24),

          // ── Milestone Roadmap (dynamic) ───────────────────────
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Streak Milestones & Bonuses",
              style: AppText.bodyMd.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          VS(12),

          if (milestones.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text("No milestones configured yet.",
                  style: AppText.captionSm),
            )
          else
            ...List.generate(milestones.length, (i) {
              final m = milestones[i];
              final isReached = currentStreak >= m.day;
              final IconData icon = m.day <= 3
                  ? Icons.emoji_events_outlined
                  : m.day <= 10
                      ? Icons.military_tech_outlined
                      : Icons.workspace_premium_outlined;

              return Padding(
                padding: EdgeInsets.only(bottom: i < milestones.length - 1 ? 8 : 0),
                child: _buildMilestone(
                  day: m.day,
                  bonus: m.bonus,
                  isReached: isReached,
                  icon: icon,
                ),
              );
            }),
          VS(20),

          // Got it button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C4DFF),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                "Keep Streaking!",
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestone({
    required int day,
    required int bonus,
    required bool isReached,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isReached
            ? const Color(0xFF10B981).withValues(alpha: 0.1)
            : AppColor.cardAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isReached
              ? const Color(0xFF10B981).withValues(alpha: 0.4)
              : AppColor.borderLight,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isReached ? const Color(0xFF10B981) : AppColor.textGrey,
          ),
          HS(12),
          Text(
            "Day $day Milestone",
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: isReached ? const Color(0xFF10B981) : null,
            ),
          ),
          const Spacer(),
          Text(
            "+$bonus Points",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isReached ? const Color(0xFF10B981) : const Color(0xFF7C4DFF),
            ),
          ),
          HS(6),
          if (isReached)
            const Icon(Icons.check_circle, size: 16, color: Color(0xFF10B981)),
        ],
      ),
    );
  }
}
