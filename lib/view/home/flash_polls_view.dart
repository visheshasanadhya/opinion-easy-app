import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/flash_poll_controller.dart';
import 'package:opinion_easy/core/admob/ad_widgets.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class FlashPollsView extends StatefulWidget {
  const FlashPollsView({super.key});

  @override
  State<FlashPollsView> createState() => _FlashPollsViewState();
}

class _FlashPollsViewState extends State<FlashPollsView> {
  final FlashPollController controller = Get.isRegistered<FlashPollController>()
      ? Get.find<FlashPollController>()
      : Get.put(FlashPollController());

  final TextEditingController _searchCtrl = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    if (d == Duration.zero) return "Ended";
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60);
    final secs = d.inSeconds.remainder(60);

    if (hours > 0) {
      return "${hours}h ${mins}m ${secs}s";
    }
    return "${mins}m ${secs}s";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: CustomAppBar(
        title: 'Live & Flash Polls',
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
                  hintText: 'Search flash polls...',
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

          // List of live and flash polls
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.flashPolls.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              final polls = controller.filteredPolls;
              if (polls.isEmpty) {
                return Center(
                  child: Text(
                    'No live & flash polls available',
                    style: AppText.caption,
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.fetchFlashPolls,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: polls.length,
                  separatorBuilder: (_, __) => VS(12),
                  itemBuilder: (context, index) {
                    final poll = polls[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => controller.openPoll(poll),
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
                                color: const Color(0xFFFF3366)
                                    .withValues(alpha: 0.14),
                                child: poll.bannerImage != null &&
                                        poll.bannerImage!.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: poll.bannerImage!,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => const Icon(
                                          Icons.bolt_rounded,
                                          color: Color(0xFFFF3366),
                                          size: 28,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.bolt_rounded,
                                        color: Color(0xFFFF3366),
                                        size: 28,
                                      ),
                              ),
                            ),
                            HS(12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFF3366)
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.bolt_rounded,
                                              size: 11,
                                              color: Color(0xFFFF3366),
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              poll.flashTag,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFFF3366),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      HS(6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF10B981)
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          '+${poll.points} Pts',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF10B981),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  VS(6),
                                  Text(
                                    poll.question,
                                    style: AppText.bodySm
                                        .copyWith(fontWeight: FontWeight.w700),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  VS(6),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.timer_outlined,
                                        size: 12,
                                        color: Color(0xFFFF8800),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _formatDuration(poll.remainingDuration),
                                        style: AppText.captionSm.copyWith(
                                          fontSize: 11,
                                          color: const Color(0xFFFF8800),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (poll.hasAnswered) ...[
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.grey
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            'Answered',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            HS(8),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF3366),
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
