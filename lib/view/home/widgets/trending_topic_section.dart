import 'package:cached_network_image/cached_network_image.dart';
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: 🔥 Trending Topics   See All → ──
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: Color(0xFFFF6B35), size: 22),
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
                      const Icon(Icons.arrow_forward_rounded,
                          size: 14, color: AppColor.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
          VS(12),

          // ── Featured Trending Card (top item) ──
          _TrendingCard(
            topic: topics.first,
            onTap: () => controller.openTopic(topics.first),
          ),
        ],
      ),
    );
  }
}

class _TrendingCard extends StatelessWidget {
  final TrendingTopicModel topic;
  final VoidCallback onTap;

  const _TrendingCard({required this.topic, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColor.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColor.primary.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 82,
                height: 82,
                color: AppColor.primary.withValues(alpha: 0.14),
                child: topic.bannerImage != null &&
                        topic.bannerImage!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: topic.bannerImage!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.local_fire_department_rounded,
                          color: AppColor.primary,
                          size: 32,
                        ),
                      )
                    : const Icon(
                        Icons.local_fire_department_rounded,
                        color: AppColor.primary,
                        size: 32,
                      ),
              ),
            ),
            HS(12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColor.primary.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'Live',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColor.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  VS(6),
                  Text(
                    topic.question,
                    style: AppText.bodySm.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  VS(8),
                  Row(
                    children: [
                      Icon(Icons.people_outline_rounded,
                          size: 13, color: AppColor.textGrey),
                      const SizedBox(width: 4),
                      Text(
                        '${topic.totalVotes} votes',
                        style: AppText.captionSm.copyWith(fontSize: 11),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColor.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Vote →',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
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
