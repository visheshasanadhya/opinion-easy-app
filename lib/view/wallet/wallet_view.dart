import 'package:opinion_easy/controller/history_controller.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/core/utils/widgets/app_loader.dart';
import 'package:opinion_easy/core/utils/widgets/btn_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/data/model/history_model.dart';
import 'package:opinion_easy/core/admob/ad_widgets.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class WalletView extends StatefulWidget {
  const WalletView({super.key});

  @override
  State<WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<WalletView> {
  final HistoryController historyController =
      Get.isRegistered<HistoryController>()
          ? Get.find<HistoryController>()
          : Get.put(HistoryController());
  final BottomNavController bottomNavController =
      Get.find<BottomNavController>();
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController());

  late final ScrollController _scrollController;
  static const int pointsToRupee = 100;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    await Future.wait([
      historyController.fetchHistory(isRefresh: true),
      profileController.fetchProfile(),
    ]);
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
            _scrollController.position.maxScrollExtent - 100) {
      historyController.loadMore();
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(
        title: "My Wallet",
        showBackButton: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Obx(() {
                final loading = historyController.isLoading.value;
                final noData = historyController.history.isEmpty &&
                    historyController.redeemHistory.isEmpty;

                if (loading && noData) {
                  return const AppLoader();
                }

                return AppRefresh(
                  onRefresh: () async => await _refreshData(),
                  child: noData ? _buildEmptyState() : _buildContent(),
                );
              }),
            ),
            const AppBannerAd(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        _buildWalletCard(),
        VS(16),
        _buildBoostBanner(),
        VS(60),
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: AppDeco.circleBorder,
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: AppColor.textWhite,
                ),
              ),
              VS(16),
              Text("No transactions yet", style: AppText.h3),
              VS(6),
              Text(
                "Start answering polls & earn rewards today!",
                style: AppText.caption,
                textAlign: TextAlign.center,
              ),
              VS(24),
              SizedBox(
                width: 200,
                child: PrimaryBtnWidget(
                  name: "Explore Polls",
                  onTap: () => bottomNavController.changeIndex(0),
                ),
              ),
            ],
          ),
        ),
        VS(40),
      ],
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              children: [
                _buildWalletCard(),
                VS(16),
                _buildBoostBanner(),
              ],
            ),
          ),
        ),
        if (historyController.redeemHistory.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            sliver: SliverToBoxAdapter(
              child: _sectionHeader("Redeem Requests"),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                child: _buildRedeemItem(historyController.redeemHistory[index]),
              ),
              childCount: historyController.redeemHistory.length,
            ),
          ),
        ],
        if (historyController.history.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            sliver: SliverToBoxAdapter(
              child: _sectionHeader("Earning History"),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                child: _buildHistoryItem(historyController.history[index]),
              ),
              childCount: historyController.history.length,
            ),
          ),
        ],
        if (historyController.isMoreLoading.value)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: AppLoader(),
            ),
          ),
        const SliverToBoxAdapter(child: VS(30)),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: AppColor.isDark ? AppColor.white : AppColor.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        HS(10),
        Text(title, style: AppText.h4),
      ],
    );
  }

  // ── Boost Earnings Banner ────────────────────────────────────────────
  Widget _buildBoostBanner() {
    return GestureDetector(
      onTap: () => Get.toNamed('/refer-earn'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColor.orange.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppDeco.radius),
          border: Border.all(color: AppColor.orange.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "BOOST EARNINGS",
                    style: AppText.hint.copyWith(
                      color: AppColor.orange,
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  VS(4),
                  Text(
                    "Refer & Earn 500 Pts per friend",
                    style: AppText.bodyMd.copyWith(color: AppColor.textWhite),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColor.orange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppColor.orange.withValues(alpha: 0.35)),
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                color: AppColor.orange,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Wallet Card ──────────────────────────────────────────────────────
  Widget _buildWalletCard() {
    return Container(
      width: double.infinity,
      decoration: AppDeco.card,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppColor.textGrey,
                    size: 14,
                  ),
                  HS(6),
                  Text(
                    "TOTAL POINTS",
                    style: AppText.hint.copyWith(
                      fontSize: 10,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),
              Text(
                "VALUE (INR)",
                style: AppText.hint.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          VS(12),

          // Points + Value row
          Obx(() {
            final points = profileController.profile.value?.points ?? 0;
            final rupee = (points / pointsToRupee).toStringAsFixed(2);
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                // Points side
                Flexible(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "$points",
                            style: AppText.display.copyWith(fontSize: 32),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                HS(12),
                // INR Value side
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    "₹$rupee",
                    style: AppText.display.copyWith(fontSize: 32),
                  ),
                ),
              ],
            );
          }),

          VS(6),
          Text(
            "* $pointsToRupee Points = ₹1.00  •  Min Withdrawal ₹100",
            style: AppText.captionSm.copyWith(
              color: AppColor.textGrey,
              fontSize: 11,
            ),
          ),

          VS(16),
          // ── Two buttons: Withdraw + Redeem Gifts ──────────────
          Row(
            children: [
              Expanded(
                child: PrimaryBtnWidget(
                  name: "Withdraw",
                  onTap: () => bottomNavController.changeIndex(2),
                  horizontalPadding: 0,
                ),
              ),
              HS(12),
              Expanded(
                child: SecondaryBtnWidget(
                  name: "Redeem Gifts",
                  onTap: () => bottomNavController.changeIndex(2),
                  horizontalPadding: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(HistoryModel history) {
    bool isWin = (history.points ?? 0).toString() != "0";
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

    final String amount = isDismissed
        ? "+${history.attemptPoint}"
        : ((history.points ?? 0) > 0
            ? "+${history.points}"
            : "-${history.attemptPoint}");

    return Container(
      decoration: BoxDecoration(
        color: AppColor.cardAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.borderLight),
      ),
      padding: const EdgeInsets.all(16),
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
                      amount,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: (history.points ?? 0) > 0 || isDismissed
                            ? AppColor.green
                            : AppColor.textWhite,
                      ),
                    ),
                    Text(
                      "pts",
                      style: AppText.captionSm.copyWith(fontSize: 11),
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

  Widget _buildRedeemItem(RedeemModel redeem) {
    final statusColor = _statusColor(redeem.status);
    final rupee = ((redeem.points ?? 0) / pointsToRupee).toStringAsFixed(2);

    return Container(
      decoration: AppDeco.card,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: AppDeco.squareBorder,
            child: Icon(
              Icons.redeem_rounded,
              color: AppColor.textWhite,
              size: 22,
            ),
          ),
          HS(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  redeem.rewardName ?? "Redemption",
                  style: AppText.bodyMd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                VS(4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.cardAlt,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColor.borderLight),
                      ),
                      child: Text(
                        "₹$rupee",
                        style: AppText.micro.copyWith(fontSize: 12),
                      ),
                    ),
                    HS(8),
                    Text("${redeem.points} pts", style: AppText.captionSm),
                    if (redeem.createdAt != null) ...[
                      HS(8),
                      Text(
                        _formatDate(redeem.createdAt),
                        style: AppText.captionSm.copyWith(fontSize: 10),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: statusColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              (redeem.status ?? "PENDING").toUpperCase(),
              style: AppText.micro.copyWith(color: statusColor, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case "approved":
        return AppColor.green;
      case "rejected":
        return AppColor.red;
      default:
        return AppColor.orange;
    }
  }
}
