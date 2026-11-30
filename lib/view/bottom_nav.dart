import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/banner_controller.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/controller/daily_reward_controller.dart';
import 'package:opinion_easy/controller/history_controller.dart';
import 'package:opinion_easy/controller/leaderboard_controller.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/controller/notification_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/controller/reward_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/games/free_bonus/controller/free_bonus_controller.dart';
import 'package:opinion_easy/games/scratch_card/controller/scratch_card_controller.dart';
import 'package:opinion_easy/view/home/home_view.dart';
import 'package:opinion_easy/view/home/widgets/back_press_exit_handler.dart';
import 'package:opinion_easy/view/leaderboard/leaderboard_view.dart';
import 'package:opinion_easy/view/profile/profile_view.dart';
import 'package:opinion_easy/view/reward/reward_view.dart';
import 'package:opinion_easy/view/wallet/wallet_view.dart';

class BottomNav extends StatefulWidget {
  final int selectedIndex;
  const BottomNav({super.key, this.selectedIndex = 0});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  late final BottomNavController bottomNavController;
  late final List<Widget> pages;
  Worker? _tabWorker;

  final List<_NavItem> _navItems = const [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: "Home",
    ),
    _NavItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
      label: "Wallet",
    ),
    _NavItem(
      icon: Icons.card_giftcard_outlined,
      activeIcon: Icons.card_giftcard_rounded,
      label: "Reward",
    ),
    _NavItem(
      icon: Icons.leaderboard_outlined,
      activeIcon: Icons.leaderboard_rounded,
      label: "Board",
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: "Profile",
    ),
  ];

  @override
  void initState() {
    super.initState();

    bottomNavController = Get.isRegistered<BottomNavController>()
        ? Get.find<BottomNavController>()
        : Get.put(BottomNavController());

    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController(), permanent: true);
    }

    if (widget.selectedIndex != 0) {
      bottomNavController.changeIndex(widget.selectedIndex);
    }

    pages = [
      const HomeView(),
      const WalletView(),
      const RewardView(),
      const LeaderboardView(),
      const ProfileView(),
    ];

    // Trigger API calls whenever the active bottom navigation tab changes
    _tabWorker = ever(bottomNavController.selectedIndex, (index) {
      _refreshTabApis(index);
    });

    // Hit APIs for the initial tab on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshTabApis(bottomNavController.selectedIndex.value);
    });
  }

  @override
  void dispose() {
    _tabWorker?.dispose();
    super.dispose();
  }

  /// Hits all APIs and refreshes data for the given tab index
  void _refreshTabApis(int index) {
    switch (index) {
      case 0:
        // Home tab
        if (Get.isRegistered<CategoryController>()) {
          Get.find<CategoryController>().fetchCategories();
        } else {
          Get.put(CategoryController());
        }
        if (Get.isRegistered<BannerController>()) {
          Get.find<BannerController>().fetchBanners();
        } else {
          Get.put(BannerController());
        }
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        if (Get.isRegistered<NotificationController>()) {
          Get.find<NotificationController>().fetchUnreadCount();
        } else {
          Get.put(NotificationController());
        }
        break;

      case 1:
        // Wallet tab
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        if (Get.isRegistered<HistoryController>()) {
          Get.find<HistoryController>().fetchHistory(isRefresh: true);
        } else {
          Get.put(HistoryController());
        }
        break;

      case 2:
        // Reward tab
        if (Get.isRegistered<RewardController>()) {
          Get.find<RewardController>().fetchRewards();
        } else {
          Get.put(RewardController());
        }
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        if (Get.isRegistered<DailyRewardController>()) {
          Get.find<DailyRewardController>().fetchStatus();
        } else {
          Get.put(DailyRewardController());
        }
        if (Get.isRegistered<FreeBonusController>()) {
          Get.find<FreeBonusController>().fetchStatus();
        } else {
          Get.put(FreeBonusController());
        }
        if (Get.isRegistered<ScratchCardController>()) {
          Get.find<ScratchCardController>().fetchStatus();
        } else {
          Get.put(ScratchCardController());
        }
        break;

      case 3:
        // Leaderboard tab
        if (Get.isRegistered<LeaderboardController>()) {
          Get.find<LeaderboardController>().fetchTodayList();
        } else {
          Get.put(LeaderboardController());
        }
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        break;

      case 4:
        // Profile tab
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        if (Get.isRegistered<HistoryController>()) {
          Get.find<HistoryController>().fetchHistory(isRefresh: true);
        } else {
          Get.put(HistoryController());
        }
        break;
    }
  }

  void _onTap(int index) {
    HapticFeedback.lightImpact();
    if (bottomNavController.selectedIndex.value == index) {
      // Re-tapping the active tab also triggers a data refresh
      _refreshTabApis(index);
      return;
    }
    bottomNavController.changeIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentIndex = bottomNavController.selectedIndex.value;

      return BackPressExitHandler(
        isHomeTab: currentIndex == 0,
        onGoHome: () => bottomNavController.changeIndex(0),
        child: Scaffold(
          backgroundColor: AppColor.scaffold,
          body: IndexedStack(
            index: currentIndex,
            children: pages,
          ),
          bottomNavigationBar: _buildNavBar(),
        ),
      );
    });
  }

  Widget _buildNavBar() {
    return Obx(() {
      final selected = bottomNavController.selectedIndex.value;
      final isDark = AppColor.isDark;

      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131318) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(
            top: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : const Color(0xFFEDE9FE),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.35)
                  : const Color(0xFF6F63FF).withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (i) {
                final isSelected = selected == i;
                final item = _navItems[i];

                return InkWell(
                  onTap: () => _onTap(i),
                  borderRadius: BorderRadius.circular(22),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeInOutCubic,
                    padding: EdgeInsets.symmetric(
                      horizontal: isSelected ? 14 : 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (isDark
                              ? const Color(0xFF6F63FF).withValues(alpha: 0.18)
                              : const Color(0xFFEDE9FE))
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                      border: isSelected
                          ? Border.all(
                              color: isDark
                                  ? const Color(0xFF6F63FF)
                                      .withValues(alpha: 0.35)
                                  : const Color(0xFFDDD6FE),
                              width: 1.0,
                            )
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.icon,
                          size: 24,
                          color: isSelected
                              ? const Color(0xFF6F63FF)
                              : AppColor.textGrey,
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeInOutCubic,
                          child: isSelected
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(width: 7),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF6F63FF),
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      );
    });
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
