import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/history_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_loader.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  final HistoryController historyController =
      Get.isRegistered<HistoryController>()
          ? Get.find<HistoryController>()
          : Get.put(HistoryController());

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      historyController.fetchHistory(isRefresh: true);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 50) {
      historyController.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(title: "Activity History"),
      body: SafeArea(
        child: Obx(() {
          if (historyController.isLoading.value &&
              historyController.history.isEmpty &&
              historyController.redeemHistory.isEmpty) {
            return const AppLoader();
          }

          if (historyController.history.isEmpty &&
              historyController.redeemHistory.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_edu_rounded,
                    size: 64,
                    color: AppColor.textDisabled,
                  ),
                  VS(16),
                  Text(
                    "No transaction history",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColor.textMuted,
                    ),
                  ),
                ],
              ),
            );
          }

          return AppRefresh(
            onRefresh: () async {
              await historyController.fetchHistory(isRefresh: true);
            },
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // 🟢 Section 1: Answers History
                if (historyController.history.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        "Answers History",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColor.textWhite,
                        ),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final history = historyController.history[index];
                      return _buildAnswerHistoryCard(history);
                    }, childCount: historyController.history.length),
                  ),
                ],

                // 🟣 Section 2: Redeem History
                if (historyController.redeemHistory.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        "Redeem History",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColor.textWhite,
                        ),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final redeem = historyController.redeemHistory[index];
                      return _buildRedeemHistoryCard(redeem);
                    }, childCount: historyController.redeemHistory.length),
                  ),
                ],

                // Loader
                if (historyController.isMoreLoading.value)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: AppLoader(),
                    ),
                  ),

                const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
              ],
            ),
          );
        }),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.trim().isEmpty) return '';
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return dateStr;
    final local = dt.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day} ${months[local.month - 1]} ${local.year}, $hour12:$minute $period';
  }

  Widget _buildAnswerHistoryCard(dynamic history) {
    bool isWin = history.points.toString() != "0";
    bool isDismissed = history.status == "Dismissed";
    bool isPending = history.isPending ?? false;

    // Determine status color and text
    Color statusColor;
    String statusText;

    if (isPending) {
      statusColor = AppColor.textGrey;
      statusText = "PENDING";
    } else if (isDismissed) {
      statusColor = AppColor.orange;
      statusText = "REFUNDED";
    } else if (isWin) {
      statusColor = AppColor.green;
      statusText = "WON";
    } else {
      statusColor = AppColor.red;
      statusText = "LOST";
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.cardAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Category Badge & Date
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.purple.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      history.category ?? "General",
                      style: const TextStyle(
                        color: AppColor.purple,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (history.createdAt != null) ...[
                    HS(8),
                    Text(
                      _formatDate(history.createdAt),
                      style: AppText.captionSm.copyWith(fontSize: 11),
                    ),
                  ],
                ],
              ),

              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            history.question ?? "No question",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColor.textWhite,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColor.cardLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColor.borderFaint),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Your Answer",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColor.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      history.answer ?? "N/A",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColor.textWhite,
                      ),
                    ),
                  ],
                ),
                // Points
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      (history.points ?? 0) > 0
                          ? "+${history.points}"
                          : isDismissed
                              ? "+${history.attemptPoint}" // Refund
                              : "-${history.attemptPoint}", // Cost
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: (history.points ?? 0) > 0 || isDismissed
                            ? AppColor.green
                            : AppColor.red,
                      ),
                    ),
                    Text(
                      "Pts",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColor.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRedeemHistoryCard(dynamic redeem) {
    // Status color logic
    Color statusColor;
    switch (redeem.status?.toLowerCase()) {
      case 'approved':
        statusColor = AppColor.green;
        break;
      case 'rejected':
        statusColor = AppColor.red;
        break;
      default:
        statusColor = AppColor.orange;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.cardAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColor.orange.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.card_giftcard, color: AppColor.orange),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  redeem.rewardName ?? "Reward Redemption",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColor.textWhite,
                  ),
                ),
                if (redeem.createdAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(redeem.createdAt),
                    style: AppText.captionSm.copyWith(fontSize: 11),
                  ),
                ],
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    (redeem.status ?? "Pending").toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (redeem.remarks != null && redeem.remarks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      redeem.remarks,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColor.textGrey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${redeem.points}",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColor.textWhite,
                ),
              ),
              Text(
                "Pts",
                style: TextStyle(
                  fontSize: 11,
                  color: AppColor.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
