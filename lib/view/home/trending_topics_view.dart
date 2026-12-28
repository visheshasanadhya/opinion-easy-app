import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/trending_topic_controller.dart';
import 'package:opinion_easy/core/admob/ad_widgets.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class TrendingTopicsView extends StatefulWidget {
  const TrendingTopicsView({super.key});

  @override
  State<TrendingTopicsView> createState() => _TrendingTopicsViewState();
}

class _TrendingTopicsViewState extends State<TrendingTopicsView> {
  final TrendingTopicController controller =
      Get.isRegistered<TrendingTopicController>()
          ? Get.find<TrendingTopicController>()
          : Get.put(TrendingTopicController());

  final TextEditingController _searchCtrl = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: CustomAppBar(
        title: 'Trending Topics',
        showBackButton: true,
        actions: [
          IconButton(
            icon: Icon(
              _showSearch ? Icons.close_rounded : Icons.search_rounded,
              color: AppColor.textWhite,
            ),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchCtrl.clear();
                  controller.setSearch('');
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: controller.setSearch,
                decoration: InputDecoration(
                  hintText: 'Search trending topics...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: AppColor.card,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColor.borderFaint),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: AppColor.borderFaint),
                  ),
                ),
              ),
            ),

          // List of trending topics
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.topics.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.topics.isEmpty) {
                return Center(
                  child: Text(
                    'No trending topics yet',
                    style: AppText.caption,
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.fetchTopics,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: controller.topics.length,
                  separatorBuilder: (_, __) => VS(12),
                  itemBuilder: (context, index) {
                    final topic = controller.topics[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => controller.openTopic(topic),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: AppDeco.card,
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 68,
                                height: 68,
                                color: AppColor.primary.withValues(alpha: 0.14),
                                child: topic.bannerImage != null &&
                                        topic.bannerImage!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: topic.bannerImage!,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => const Icon(
                                          Icons.local_fire_department_rounded,
                                          color: AppColor.primary,
                                          size: 28,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.local_fire_department_rounded,
                                        color: AppColor.primary,
                                        size: 28,
                                      ),
                              ),
                            ),
                            HS(12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF6B35)
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.local_fire_department_rounded,
                                          size: 11,
                                          color: Color(0xFFFF6B35),
                                        ),
                                        SizedBox(width: 3),
                                        Text(
                                          'Trending',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFFF6B35),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  VS(6),
                                  Text(
                                    topic.question,
                                    style: AppText.bodySm
                                        .copyWith(fontWeight: FontWeight.w700),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  VS(6),
                                  Text(
                                    '${topic.totalVotes} votes · ${topic.timeAgo}',
                                    style: AppText.captionSm
                                        .copyWith(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            HS(8),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: AppColor.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
          const AppBannerAd(),
        ],
      ),
    );
  }
}
