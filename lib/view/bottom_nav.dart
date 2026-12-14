import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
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

    if (widget.selectedIndex != 0) {
      bottomNavController.changeIndex(widget.selectedIndex);
    }

    pages = const [
      HomeView(),
      WalletView(),
      RewardView(),
      LeaderboardView(),
      ProfileView(),
    ];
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
          extendBody: true,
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
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? AppColor.black.withValues(alpha: 0.5)
                  : AppColor.primary.withValues(alpha: 0.12),
              blurRadius: 24,
              spreadRadius: -2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? AppColor.black.withValues(alpha: 0.75)
                    : AppColor.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDark
                      ? AppColor.white.withValues(alpha: 0.14)
                      : AppColor.white.withValues(alpha: 0.8),
                  width: 1.0,
                ),
              ),
              child: SafeArea(
                top: false,
                child: Container(
                  height: 68,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(_navItems.length, (i) {
                      final isSelected = selected == i;
                      final item = _navItems[i];

                      return Expanded(
                        child: InkWell(
                          onTap: () => bottomNavController.onTap(i),
                          borderRadius: BorderRadius.circular(24),
                          splashColor: AppColor.transparent,
                          highlightColor: AppColor.transparent,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeInOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (isDark
                                      ? AppColor.primary.withValues(alpha: 0.25)
                                      : AppColor.primary
                                          .withValues(alpha: 0.12))
                                  : AppColor.transparent,
                              borderRadius: BorderRadius.circular(24),
                              border: isSelected
                                  ? Border.all(
                                      color: isDark
                                          ? AppColor.primary
                                              .withValues(alpha: 0.45)
                                          : AppColor.primary
                                              .withValues(alpha: 0.25),
                                      width: 1.0,
                                    )
                                  : null,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isSelected ? item.activeIcon : item.icon,
                                    size: 20,
                                    color: isSelected
                                        ? AppColor.primary
                                        : AppColor.textGrey,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      height: 1.1,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColor.primary
                                          : AppColor.textGrey,
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    height: 3,
                                    width: isSelected ? 12 : 0,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColor.primary
                                          : AppColor.transparent,
                                      borderRadius: BorderRadius.circular(1.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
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
