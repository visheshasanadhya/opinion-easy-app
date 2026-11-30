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

class _BottomNavState extends State<BottomNav>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final BottomNavController bottomNavController;
  late final List<Widget> pages;
  late final List<AnimationController> _animControllers;
  late final List<Animation<double>> _bounceAnims;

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

    // Smooth bounce micro-interaction on tab switch
    _animControllers = List.generate(
      _navItems.length,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 280),
      ),
    );

    _bounceAnims = _animControllers.map((c) {
      return TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.88), weight: 35),
        TweenSequenceItem(tween: Tween(begin: 0.88, end: 1.08), weight: 35),
        TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 30),
      ]).animate(CurvedAnimation(parent: c, curve: Curves.easeInOut));
    }).toList();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final c in _animControllers) {
      c.dispose();
    }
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
    _animControllers[index].forward(from: 0.0);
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

      return ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xEB111116)
                  : Colors.white.withValues(alpha: 0.94),
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.45)
                      : const Color(0xFF6F63FF).withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 66,
                child: Row(
                  children: List.generate(_navItems.length, (i) {
                    final isSelected = selected == i;
                    final item = _navItems[i];

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _onTap(i),
                        behavior: HitTestBehavior.opaque,
                        child: ScaleTransition(
                          scale: _bounceAnims[i],
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Active capsule pill around icon
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                width: isSelected ? 52 : 44,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (isDark
                                          ? const Color(0xFF6F63FF)
                                              .withValues(alpha: 0.22)
                                          : const Color(0xFF6F63FF)
                                              .withValues(alpha: 0.12))
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16),
                                  border: isSelected
                                      ? Border.all(
                                          color: isDark
                                              ? const Color(0xFF6F63FF)
                                                  .withValues(alpha: 0.35)
                                              : const Color(0xFF6F63FF)
                                                  .withValues(alpha: 0.20),
                                          width: 1,
                                        )
                                      : null,
                                ),
                                child: Center(
                                  child: Icon(
                                    isSelected ? item.activeIcon : item.icon,
                                    size: isSelected ? 23 : 22,
                                    color: isSelected
                                        ? const Color(0xFF6F63FF)
                                        : AppColor.textGrey,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),

                              // Animated Label
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 220),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? const Color(0xFF6F63FF)
                                      : AppColor.textGrey,
                                  letterSpacing: 0.15,
                                ),
                                child: Text(item.label),
                              ),

                              // Micro indicator dot/pill below label
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                height: 2.5,
                                width: isSelected ? 14 : 0,
                                margin: const EdgeInsets.only(top: 2.5),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF6F63FF)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(2),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF6F63FF)
                                                .withValues(alpha: 0.6),
                                            blurRadius: 4,
                                            offset: const Offset(0, 1),
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                            ],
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
