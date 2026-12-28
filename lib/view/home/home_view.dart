import 'package:cached_network_image/cached_network_image.dart';
import 'package:opinion_easy/view/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:opinion_easy/controller/banner_controller.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/controller/flash_poll_controller.dart';
import 'package:opinion_easy/controller/trending_topic_controller.dart';
import 'package:opinion_easy/view/home/widgets/trending_topic_section.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/controller/notification_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/controller/sub_categ_controller.dart';
import 'package:opinion_easy/controller/theme_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/core/utils/widgets/app_shimmer.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/service/fcm_service.dart';
import 'package:opinion_easy/view/home/widgets/flash_poll_card_widget.dart';
import 'package:opinion_easy/view/profile/widgets/profile_avatar.dart';
import 'package:opinion_easy/view/home/widgets/home_banner_widget.dart';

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
  late final TrendingTopicController trendingTopicController;
  late final ProfileController profileController;
  late final NotificationController notificationController;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    categoryController = Get.put(CategoryController());
    bottomNavController = Get.find<BottomNavController>();
    subCategController = Get.put(SubCategController());
    bannerController = Get.put(BannerController());
    flashPollController = Get.put(FlashPollController());
    trendingTopicController = Get.put(TrendingTopicController());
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
    final prefs = await SharedPreferences.getInstance();
    final isGuest = prefs.getBool('is_guest') ?? false;

    List<Future> futures = [
      categoryController.fetchCategories(),
      bannerController.fetchBanners(),
      flashPollController.fetchFlashPolls(),
      trendingTopicController.fetchTopics(),
    ];

    if (!isGuest) {
      futures.addAll([
        profileController.fetchProfile(),
        notificationController.fetchUnreadCount(),
      ]);
    }

    await Future.wait(futures);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      onDrawerChanged: (isOpen) {
        if (Get.isRegistered<BottomNavController>()) {
          Get.find<BottomNavController>().isDrawerOpen.value = isOpen;
        }
      },
      backgroundColor: AppColor.scaffold,
      appBar: CustomAppBar(
        showBackButton: false,
        leadingWidth: 96,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            buildAvatar(),
          ],
        ),
        titleWidget: buildGreeting(),
        centerTitle: false,
        actions: [
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // buildStreakBadge(context),
                //HS(6),
                buildPointsBadge(),
                HS(6),
                buildThemeSwitcher(),
                HS(6),
                buildNotificationButton(),
                HS(14),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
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
                    const HomeBannerWidget(),
                    VS(20),
                    buildCategories(),
                    VS(20),
                    Obx(() {
                      final topics = trendingTopicController.topics.toList();
                      if (topics.isEmpty) return const SizedBox.shrink();
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TrendingTopicSection(topics: topics),
                          VS(20),
                        ],
                      );
                    }),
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
                    // const ShareAndEarnWidget(),
                    VS(24),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildAvatar() => const ProfileAvatar(size: 38);

  Widget buildGreeting() {
    return Column(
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
        Text("Today's topics", style: AppText.captionSm.copyWith(fontSize: 11)),
      ],
    );
  }

  // Widget buildStreakBadge(BuildContext context) {
  //   return Obx(() {
  //     final profile = profileController.profile.value;
  //     final streak = profile?.answerStreak ?? 0;
  //     final todayStr = DateTime.now().toIso8601String().substring(0, 10);
  //     final hasAnsweredToday = profile?.lastAnswerDate == todayStr;
  //
  //     return GestureDetector(
  //       onTap: () {
  //         StreakBottomSheet.show(
  //           context,
  //           currentStreak: streak,
  //           longestStreak: profile?.longestStreak ?? streak,
  //           hasAnsweredToday: hasAnsweredToday,
  //         );
  //       },
  //       child: Container(
  //         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
  //         decoration: BoxDecoration(
  //           color: hasAnsweredToday
  //               ? AppColor.orange.withValues(alpha: 0.15)
  //               : AppColor.cardAlt,
  //           borderRadius: BorderRadius.circular(16),
  //           border: Border.all(
  //             color: hasAnsweredToday
  //                 ? AppColor.orange.withValues(alpha: 0.4)
  //                 : AppColor.borderLight,
  //           ),
  //         ),
  //         child: Row(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             const Text("🔥", style: TextStyle(fontSize: 11)),
  //             const SizedBox(width: 3),
  //             Text(
  //               "$streak",
  //               style: TextStyle(
  //                 fontSize: 11,
  //                 fontWeight: FontWeight.w800,
  //                 color:
  //                     hasAnsweredToday ? AppColor.orange : AppColor.textWhite,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   });
  // }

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

  Widget buildCategories() {
    return Obx(() {
      if (categoryController.isLoading.value) return AppShimmer.categoryList();

      final totalCount = categoryController.categories.length;
      final categories = categoryController.sortedCategories;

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
                HS(8),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Get.toNamed('/all-categories'),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "See All",
                          style: AppText.bodySm.copyWith(
                            color: AppColor.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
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
            VS(14),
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
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 14,
                  mainAxisExtent: 82,
                ),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return GestureDetector(
                    onTap: () => categoryController.openCategory(
                      category.name.toString(),
                      category.id ?? 0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColor.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColor.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: category.image ?? '',
                              memCacheWidth: 150,
                              memCacheHeight: 150,
                              width: 52,
                              height: 52,
                              fit: BoxFit.contain,
                              placeholder: (_, __) => const SizedBox(),
                              errorWidget: (_, __, ___) => Icon(
                                Icons.category_rounded,
                                color: AppColor.primary,
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          category.name ?? '',
                          style: AppText.captionSm.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      );
    });
  }
}
