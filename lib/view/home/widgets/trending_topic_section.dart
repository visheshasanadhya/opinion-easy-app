import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/trending_topic_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/trending_topic_model.dart';

class TrendingTopicSection extends StatelessWidget {
  final List<TrendingTopicModel> topics;

  const TrendingTopicSection({super.key, required this.topics});

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) return const SizedBox.shrink();
    final controller = Get.find<TrendingTopicController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFFF6B35),
                size: 20,
              ),
              HS(6),
              Text(
                'Trending Topics',
                style: AppText.h3.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Get.toNamed('/trending-topics'),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'See All',
                        style: AppText.bodySm.copyWith(
                          color: AppColor.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: AppColor.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        VS(12),
        SizedBox(
          height: 172,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: topics.length,
            separatorBuilder: (_, __) => HS(14),
            itemBuilder: (context, index) {
              final topic = topics[index];
              return TrendingTopicCard(
                topic: topic,
                onTap: () => controller.openTopic(topic),
              );
            },
          ),
        ),
      ],
    );
  }
}

class TrendingTopicCard extends StatelessWidget {
  final TrendingTopicModel topic;
  final VoidCallback onTap;

  const TrendingTopicCard({
    super.key,
    required this.topic,
    required this.onTap,
  });

  String _formatRemaining() {
    final expiry = topic.expiryDate;
    if (expiry == null) {
      return '${topic.totalVotes} votes';
    }
    final diff = expiry.difference(DateTime.now());
    if (diff.isNegative || diff == Duration.zero) return 'Ended';
    final hours = diff.inHours;
    final mins = diff.inMinutes.remainder(60);
    final secs = diff.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${mins}m ${secs}s';
    }
    return '${mins}m ${secs}s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColor.isDark;
    const accent = Color(0xFFFF6B35);
    final badgeLabel = (topic.categoryName?.isNotEmpty == true)
        ? topic.categoryName!.toUpperCase()
        : 'TRENDING';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 290,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B1824) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accent.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: isDark ? 0.16 : 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // ── Header Tag & Timer / Votes ─────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 12,
                        color: accent,
                      ),
                      HS(4),
                      Text(
                        badgeLabel,
                        style: const TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black45 : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        topic.expiryDate != null
                            ? Icons.timer_outlined
                            : Icons.people_outline_rounded,
                        size: 13,
                        color: AppColor.primary,
                      ),
                      HS(4),
                      Text(
                        _formatRemaining(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColor.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ── Question Title ─────────────────────────────────
            Text(
              topic.question,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            // ── Footer: Reward Points & Action ────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF10B981).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        size: 14,
                        color: Color(0xFF10B981),
                      ),
                      HS(4),
                      Text(
                        '+${topic.points} Pts',
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: topic.hasAnswered
                          ? [Colors.grey.shade600, Colors.grey.shade700]
                          : [accent, AppColor.primary],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Text(
                        topic.hasAnswered ? 'Answered' : 'Vote Now',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!topic.hasAnswered) ...[
                        HS(4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
