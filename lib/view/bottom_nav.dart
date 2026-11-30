import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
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

class _BottomNavState extends State<BottomNav> with WidgetsBindingObserver {
  late final BottomNavController bottomNavController;
  late final List<Widget> pages;

  final RxBool _isBlurred = false.obs;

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
    WidgetsBinding.instance.addObserver(this);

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
      ProfileView(),
    ];
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _isBlurred.value = true;
        break;
      case AppLifecycleState.resumed:
        _isBlurred.value = false;
        break;
      default:
        break;
    }
  }

  void _onTap(int index) {
    if (bottomNavController.selectedIndex.value == index) return;
    HapticFeedback.lightImpact();
    bottomNavController.changeIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentIndex = bottomNavController.selectedIndex.value;

      return BackPressExitHandler(
        isHomeTab: currentIndex == 0,
        onGoHome: () => bottomNavController.changeIndex(0),
        child: Stack(
          children: [
            Scaffold(
              backgroundColor: AppColor.scaffold,
              body: IndexedStack(
                index: currentIndex,
                children: pages,
              ),
              bottomNavigationBar: _buildModernNavBar(),
            ),
            Obx(
              () => AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _isBlurred.value
                    ? const _BlurOverlay(key: ValueKey('blur'))
                    : const SizedBox.shrink(key: ValueKey('none')),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildModernNavBar() {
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

class _BlurOverlay extends StatelessWidget {
  const _BlurOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          color: AppColor.blackOp(0.60),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.whiteOp(0.06),
                    border: Border.all(
                      color: AppColor.whiteOp(0.14),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColor.white,
                    size: 30,
                  ),
                ),
                const VS(16),
                Text(
                  "Opinion Easy",
                  style: AppText.h2.copyWith(letterSpacing: 0.4),
                ),
                const VS(6),
                Text(
                  "Resume to continue",
                  style: AppText.caption.copyWith(
                    color: AppColor.whiteOp(0.45),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
