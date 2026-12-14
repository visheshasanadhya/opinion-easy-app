import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/banner_controller.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/controller/flash_poll_controller.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/controller/notification_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/controller/sub_categ_controller.dart';
import 'package:opinion_easy/controller/theme_controller.dart';
import 'package:opinion_easy/core/admob/admob.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/core/utils/widgets/app_search_bar.dart';
import 'package:opinion_easy/core/utils/widgets/app_shimmer.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/banner_model.dart';
import 'package:opinion_easy/data/service/fcm_service.dart';
import 'package:opinion_easy/view/home/widgets/category_card_widget.dart';
import 'package:opinion_easy/view/home/widgets/flash_poll_card_widget.dart';
import 'package:opinion_easy/view/profile/widgets/profile_avatar.dart';
import 'package:opinion_easy/view/profile/widgets/share_and_earn_widget.dart';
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

  final TextEditingController searchController = TextEditingController();
  final RxInt bannerIndex = 0.obs;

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

    try {
      FCMService.initialize();
    } catch (_) {}

    WidgetsBinding.instance.addPostFrameCallback((_) {
      refreshData();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshData() async {
    await Future.wait([
      categoryController.fetchCategories(),
      bannerController.fetchBanners(),
      flashPollController.fetchFlashPolls(),
      profileController.fetchProfile(),
      notificationController.fetchUnreadCount(),
    ]);
  }

  void handleBannerTap(BannerModel banner) {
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
              decoration: BoxDecoration(
                color: AppColor.card,
                border: Border(bottom: BorderSide(color: AppColor.borderFaint)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  buildAvatar(),
                  HS(8),
                  buildGreeting(),
                  HS(6),
                  buildStreakBadge(context),
                  HS(6),
                  buildPointsBadge(),
                  HS(6),
                  buildThemeSwitcher(),
                  HS(6),
                  buildNotificationButton(),
                ],
              ),
            ),
            Expanded(
              child: AppRefresh(
                onRefresh: refreshData,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          buildStreakSaverBanner(),
                          buildBanners(sw),
                          VS(20),
                          Obx(() {
                            final polls =
                                flashPollController.flashPolls.toList();
                            if (polls.isEmpty) return const SizedBox.shrink();
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FlashPollSection(polls: polls),
                                VS(20),
                              ],
                            );
                          }),
                          buildCategories(),
                          VS(16),
                          const ShareAndEarnWidget(),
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

  Widget buildAvatar() => const ProfileAvatar(size: 38);

  Widget buildGreeting() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(() {
            final name = profileController.profile.value?.name;
            return Text(
              name != null && name.isNotEmpty ? 'Hi, $name 👋' : 'Welcome 👋',
              style: AppText.bodySm.copyWith(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          }),
          VS(1),
          Text("Today's topics",
              style: AppText.captionSm.copyWith(fontSize: 11)),
        ],
      ),
    );
  }

  Widget buildStreakBadge(BuildContext context) {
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
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: hasAnsweredToday
                ? AppColor.orange.withValues(alpha: 0.15)
                : AppColor.cardAlt,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasAnsweredToday
                  ? AppColor.orange.withValues(alpha: 0.4)
                  : AppColor.borderLight,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🔥", style: TextStyle(fontSize: 11)),
              const SizedBox(width: 3),
              Text(
                "$streak",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color:
                      hasAnsweredToday ? AppColor.orange : AppColor.textWhite,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget buildPointsBadge() {
    return GestureDetector(
      onTap: () => bottomNavController.changeIndex(1),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: AppColor.cardAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.borderLight),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(AppAsset.coin, height: 16, width: 16),
            HS(4),
            Obx(
              () => Text(
                '${profileController.profile.value?.points ?? 0}',
                style: AppText.captionSm.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColor.textWhite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildThemeSwitcher() {
    return Obx(() {
      final isDark = ThemeController.to.isDark;
      return GestureDetector(
        onTap: () {
          ThemeController.to.setThemeMode(
            isDark ? ThemeMode.light : ThemeMode.dark,
          );
        },
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColor.cardAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColor.borderLight),
          ),
          child: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: isDark ? const Color(0xFFFFB703) : AppColor.primary,
            size: 18,
          ),
        ),
      );
    });
  }

  Widget buildNotificationButton() {
    return Obx(() {
      final unread = notificationController.unreadCount.value;
      return GestureDetector(
        onTap: () => Get.toNamed('/notification'),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColor.cardAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColor.borderLight),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.notifications_none_rounded,
                  color: AppColor.textWhite, size: 19),
              if (unread > 0)
                Positioned(
                  right: 8,
                  top: 8,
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

  Widget buildStreakSaverBanner() {
    return Obx(() {
      final profile = profileController.profile.value;
      if (profile == null) return const SizedBox.shrink();
      final streak = profile.answerStreak ?? 0;
      if (streak <= 0) return const SizedBox.shrink();

      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      if (profile.lastAnswerDate == todayStr) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColor.orange.withValues(alpha: 0.15),
              AppColor.orange.withValues(alpha: 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColor.orange.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Text("⚠️", style: TextStyle(fontSize: 18)),
            HS(12),
            Expanded(
              child: Text(
                "Keep your $streak-day streak alive! Answer today's poll to protect your flame & earn bonus rewards.",
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColor.orange,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget buildBanners(double sw) {
    final double bannerHeight = sw * 0.38;

    return Obx(() {
      if (bannerController.isLoading.value) {
        return AppShimmer.banner(height: bannerHeight);
      }

      if (bannerController.banners.isEmpty) {
        return Container(
          height: bannerHeight,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: AppDeco.card,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.campaign_outlined,
                    color: AppColor.textGrey, size: 36),
                VS(8),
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
          onTap: hasLink ? () => handleBannerTap(banner) : null,
          child: Container(
            height: bannerHeight,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDeco.radiusLg),
              border: Border.all(color: AppColor.borderFaint),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDeco.radiusLg),
              child: CachedNetworkImage(
                imageUrl: banner.image ?? '',
                memCacheWidth: 800,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, __) =>
                    AppShimmer.box(height: bannerHeight, radius: 0),
                errorWidget: (_, __, ___) => Container(
                  color: AppColor.cardAlt,
                  child: Icon(Icons.broken_image_rounded,
                      color: AppColor.textDisabled, size: 36),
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
                onTap: hasLink ? () => handleBannerTap(banner) : null,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppDeco.radiusLg),
                    border: Border.all(color: AppColor.borderFaint),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppDeco.radiusLg),
                    child: CachedNetworkImage(
                      imageUrl: banner.image ?? '',
                      memCacheWidth: 800,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (_, __) =>
                          AppShimmer.box(height: bannerHeight, radius: 0),
                      errorWidget: (_, __, ___) => Container(
                        color: AppColor.cardAlt,
                        child: Icon(Icons.broken_image_rounded,
                            color: AppColor.textDisabled, size: 36),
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
              onPageChanged: (index, _) => bannerIndex.value = index,
            ),
          ),
          VS(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              banners.length,
              (index) => Obx(
                () => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: bannerIndex.value == index ? 22 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: bannerIndex.value == index
                        ? AppColor.primary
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

  Widget buildCategories() {
    return Obx(() {
      if (categoryController.isLoading.value) return AppShimmer.categoryList();

      final totalCount = categoryController.categories.length;
      final categories = categoryController.sortedCategories;
      final isSearching = categoryController.searchQuery.isNotEmpty;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Explore Categories",
                        style: AppText.h3.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "$totalCount active topic channels ready for your opinion",
                        style: AppText.captionSm,
                      ),
                    ],
                  ),
                ),
                if (categoryController.pinnedIds.isNotEmpty) ...[
                  HS(8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColor.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.push_pin_rounded,
                            size: 12, color: AppColor.orange),
                        const SizedBox(width: 4),
                        Text(
                          "${categoryController.pinnedIds.length} Pinned",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColor.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            VS(14),
            Row(
              children: [
                Expanded(
                  child: AppSearchBar(
                    controller: searchController,
                    isSearching: isSearching,
                    hintText:
                        "Search topics like Cricket, Politics, Business, Stocks...",
                    onChanged: (val) => categoryController.setSearchQuery(val),
                    onClear: () {
                      searchController.clear();
                      categoryController.clearSearch();
                    },
                  ),
                ),
                HS(10),
                Obx(
                  () => ViewModeToggle(
                    isGridView: bottomNavController.isGridView.value,
                    onSelect: (val) => bottomNavController.toggleViewMode(val),
                  ),
                ),
              ],
            ),
            VS(16),
            if (categories.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: AppDeco.card,
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 40,
                      color: AppColor.textDisabled,
                    ),
                    VS(12),
                    Text(
                      "No matching categories found",
                      style: AppText.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    VS(6),
                    Text(
                      "Try clearing your search or refreshing the topics list.",
                      style: AppText.captionSm,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              Obx(() {
                final bool grid = bottomNavController.isGridView.value;
                if (grid) {
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 104,
                    ),
                    itemBuilder: (context, index) {
                      return CategoryCardWidget(category: categories[index]);
                    },
                  );
                }

                return Column(
                  children: List.generate(categories.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CategoryCardWidget(category: categories[index]),
                    );
                  }),
                );
              }),
          ],
        ),
      );
    });
  }
}
