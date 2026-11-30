import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:opinion_easy/controller/banner_controller.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/controller/flash_poll_controller.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/controller/notification_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/controller/sub_categ_controller.dart';
import 'package:opinion_easy/core/admob/admob.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/banner_model.dart';
import 'package:opinion_easy/data/service/fcm_service.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_shimmer.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/view/home/widgets/flash_poll_card_widget.dart';
import 'package:opinion_easy/view/home/widgets/live_indicator.dart';
import 'package:opinion_easy/view/home/widgets/streak_bottom_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final CategoryController categoryController;
  late final BottomNavController bottomNavController;
  late final SubCategController subCategController;
  late final BannerController bannerController;
  late final FlashPollController flashPollController;
  late final ProfileController profileController;
  late final NotificationController notificationController;

  final RxInt _currentBanner = 0.obs;

  @override
  void initState() {
    super.initState();
    categoryController = Get.put(CategoryController());
    bottomNavController = Get.find<BottomNavController>();
    subCategController = Get.put(SubCategController());
    bannerController = Get.put(BannerController());
    flashPollController = Get.put(FlashPollController());
    profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController(), permanent: true);
    notificationController = Get.put(NotificationController());
    _initializeFCM();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    await Future.wait([
      categoryController.fetchCategories(),
      bannerController.fetchBanners(),
      flashPollController.fetchFlashPolls(),
      profileController.fetchProfile(),
      notificationController.fetchUnreadCount(),
    ]);
  }

  void _initializeFCM() async {
    try {
      await FCMService.initialize();
    } catch (e) {
      debugPrint('$e');
    }
  }

  void _handleBannerTap(BannerModel banner) {
    final link = banner.link;
    if (link == null || link.isEmpty || link == 'null') return;
    if (link.startsWith('/')) {
      Get.toNamed(link);
    } else {
      launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColor.card,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: _buildHeader(),
            ),
            Expanded(
              child: AppRefresh(
                onRefresh: () async => await _refreshData(),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _buildStreakSaverBanner(),
                          _buildBanners(sw),
                          VS(20),
                          Obx(() {
                            final polls = flashPollController.flashPolls.toList();
                            if (polls.isEmpty) return const SizedBox.shrink();
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FlashPollSection(polls: polls),
                                VS(20),
                              ],
                            );
                          }),
                          _buildCategories(),
                          VS(24),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const AppBannerAd(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Obx(() {
          final profile = profileController.profile.value;
          final hasImage =
              profile?.profilePic != null && profile!.profilePic!.isNotEmpty;
          return Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColor.borderLight, width: 1.5),
            ),
            child: ClipOval(
              child: hasImage
                  ? CachedNetworkImage(
                      imageUrl: profile.profilePic!,
                      memCacheWidth: 150,
                      memCacheHeight: 150,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: AppColor.cardAlt),
                      errorWidget: (_, __, ___) =>
                          Icon(Icons.person, color: AppColor.textGrey),
                    )
                  : Container(
                      color: AppColor.cardAlt,
                      child: Icon(Icons.person, color: AppColor.textGrey),
                    ),
            ),
          );
        }),
        HS(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                final name = profileController.profile.value?.name;
                return Text(
                  name != null && name.isNotEmpty
                      ? 'Hi, $name 👋'
                      : 'Welcome back 👋',
                  style: AppText.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );
              }),
              VS(2),
              Text("Today's topics", style: AppText.captionSm),
            ],
          ),
        ),
        HS(8),
        _buildStreakBadge(),
        HS(8),
        _buildPointsBadge(),
        HS(8),
        _buildNotificationButton(),
      ],
    );
  }

  Widget _buildStreakBadge() {
    return Obx(() {
      final profile = profileController.profile.value;
      final streak = profile?.answerStreak ?? 0;
      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      final hasAnsweredToday = profile?.lastAnswerDate == todayStr;

      return GestureDetector(
        onTap: () {
          StreakBottomSheet.show(
            context,
            currentStreak: streak,
            longestStreak: profile?.longestStreak ?? streak,
            hasAnsweredToday: hasAnsweredToday,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: hasAnsweredToday
                ? const Color(0xFFFF5500).withValues(alpha: 0.15)
                : AppColor.cardAlt,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasAnsweredToday
                  ? const Color(0xFFFF5500).withValues(alpha: 0.5)
                  : AppColor.borderLight,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🔥", style: TextStyle(fontSize: 13)),
              const SizedBox(width: 3),
              Text(
                "$streak",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: hasAnsweredToday
                      ? const Color(0xFFFF5500)
                      : AppColor.textGrey,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildStreakSaverBanner() {
    return Obx(() {
      final profile = profileController.profile.value;
      if (profile == null) return const SizedBox.shrink();
      final streak = profile.answerStreak ?? 0;
      if (streak <= 0) return const SizedBox.shrink();

      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      if (profile.lastAnswerDate == todayStr) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFF5500).withValues(alpha: 0.15),
              const Color(0xFFFF9900).withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFF5500).withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            const Text("⚠️", style: TextStyle(fontSize: 16)),
            HS(10),
            Expanded(
              child: Text(
                "Keep your $streak-day streak alive! Answer today's poll to protect your flame & earn bonus rewards.",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFF5500),
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPointsBadge() {
    return GestureDetector(
      onTap: () => bottomNavController.changeIndex(1),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColor.cardAlt,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColor.borderLight),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(AppAsset.coin, height: 20, width: 20),
            HS(6),
            Obx(
              () => Text(
                '${profileController.profile.value?.points ?? 0}',
                style: AppText.labelSm,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationButton() {
    return Obx(() {
      final unread = notificationController.unreadCount.value;
      return GestureDetector(
        onTap: () => Get.toNamed('/notification'),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColor.cardAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColor.borderLight),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                color: AppColor.textWhite,
                size: 22,
              ),
              if (unread > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    height: 8,
                    width: 8,
                    decoration: BoxDecoration(
                      color: AppColor.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColor.cardAlt, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildBanners(double sw) {
    final double bannerHeight = sw * 0.36;

    return Obx(() {
      if (bannerController.isLoading.value) {
        return AppShimmer.banner(height: bannerHeight);
      }

      if (bannerController.banners.isEmpty) {
        return Container(
          height: bannerHeight,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: AppColor.cardAlt,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColor.borderFaint),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.campaign_outlined,
                  color: AppColor.textGrey,
                  size: 40,
                ),
                VS(10),
                Text("Double Points Today!", style: AppText.caption),
              ],
            ),
          ),
        );
      }

      final banners = bannerController.banners;

      if (banners.length == 1) {
        final banner = banners.first;
        final hasLink = banner.link != null &&
            banner.link!.isNotEmpty &&
            banner.link != 'null';
        return GestureDetector(
          onTap: hasLink ? () => _handleBannerTap(banner) : null,
          child: Container(
            height: bannerHeight,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColor.borderFaint),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: banner.image ?? '',
                memCacheWidth: 800,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, __) =>
                    AppShimmer.box(height: bannerHeight, radius: 0),
                errorWidget: (_, __, ___) => Container(
                  color: AppColor.cardAlt,
                  child: Icon(
                    Icons.broken_image_rounded,
                    color: AppColor.textDisabled,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
        );
      }

      return Column(
        children: [
          CarouselSlider.builder(
            itemCount: banners.length,
            itemBuilder: (context, index, _) {
              final banner = banners[index];
              final hasLink = banner.link != null &&
                  banner.link!.isNotEmpty &&
                  banner.link != 'null';
              return GestureDetector(
                onTap: hasLink ? () => _handleBannerTap(banner) : null,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColor.borderFaint),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CachedNetworkImage(
                      imageUrl: banner.image ?? '',
                      memCacheWidth: 800,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (_, __) =>
                          AppShimmer.box(height: bannerHeight, radius: 0),
                      errorWidget: (_, __, ___) => Container(
                        color: AppColor.cardAlt,
                        child: Icon(
                          Icons.broken_image_rounded,
                          color: AppColor.textDisabled,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            options: CarouselOptions(
              height: bannerHeight,
              autoPlay: true,
              enlargeCenterPage: true,
              viewportFraction: 0.92,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 700),
              autoPlayCurve: Curves.fastOutSlowIn,
              onPageChanged: (index, _) => _currentBanner.value = index,
            ),
          ),
          VS(14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              banners.length,
              (index) => Obx(
                () => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentBanner.value == index ? 24 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _currentBanner.value == index
                        ? (AppColor.isDark ? AppColor.white : AppColor.primary)
                        : AppColor.cardLight,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildCategories() {
    return Obx(() {
      if (categoryController.isLoading.value) return AppShimmer.categoryList();
      final categories = categoryController.sortedCategories;
      if (categories.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 48,
                  color: AppColor.textDisabled,
                ),
                VS(14),
                Text('No categories available', style: AppText.caption),
              ],
            ),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Explore Categories",
                  style: AppText.h3.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                if (categoryController.pinnedIds.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.push_pin_rounded,
                            size: 11, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 3),
                        Text(
                          "${categoryController.pinnedIds.length} Pinned",
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            VS(12),
            ...List.generate(categories.length, (index) {
              final category = categories[index];
              final String title = category.name?.trim() ?? 'Unknown';
              final bool hasNew = (category.leftQuestionCount ?? 0) > 0;
              final bool isPinned =
                  categoryController.isPinned(category.id ?? 0);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: AppDeco.card,
                child: InkWell(
                  onTap: () {
                    categoryController.setCategoryInfo(
                      category.name.toString(),
                      category.id ?? 0,
                    );
                    Get.toNamed('/sub-categ');
                  },
                  borderRadius: BorderRadius.circular(AppDeco.radius),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColor.cardAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColor.borderLight),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: category.image ?? '',
                              memCacheWidth: 150,
                              memCacheHeight: 150,
                              width: 48,
                              height: 48,
                              fit: BoxFit.contain,
                              placeholder: (_, __) => const SizedBox(),
                              errorWidget: (_, __, ___) => Icon(
                                Icons.category,
                                color: AppColor.textGrey,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                        HS(14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      title,
                                      style: AppText.bodyMd,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isPinned) ...[
                                    HS(6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF59E0B)
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: const Color(0xFFF59E0B)
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Text(
                                        "PINNED",
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFFF59E0B),
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (hasNew) ...[
                                    HS(8),
                                    const LiveIndicator(),
                                  ],
                                ],
                              ),
                              if (category.description != null &&
                                  category.description!.isNotEmpty) ...[
                                VS(3),
                                Text(
                                  category.description!,
                                  style: AppText.captionSm,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        HS(10),
                        // Pin button
                        InkWell(
                          onTap: () =>
                              categoryController.togglePin(category.id ?? 0),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              isPinned
                                  ? Icons.push_pin_rounded
                                  : Icons.push_pin_outlined,
                              size: 18,
                              color: isPinned
                                  ? const Color(0xFFF59E0B)
                                  : AppColor.textGrey.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                        HS(4),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: AppColor.textGrey,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      );
    });
  }
}
