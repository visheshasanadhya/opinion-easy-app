import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/controller/theme_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/btn_widget.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());
    final navController = Get.isRegistered<BottomNavController>()
        ? Get.find<BottomNavController>()
        : Get.put(BottomNavController());

    return Drawer(
      backgroundColor: AppColor.scaffold,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Get.back(),
                    borderRadius: BorderRadius.circular(17),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColor.cardAlt,
                        border: Border.all(
                          color: Theme.of(context)
                              .dividerColor
                              .withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: AppColor.textGrey,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // ── Header: Avatar, Name, Phone/Email, Points ──
            Obx(() {
              final user = profileController.profile.value;
              final name =
                  (user?.name ?? '').isNotEmpty ? user!.name! : 'Guest';
              final sub = (user?.email ?? '').isNotEmpty
                  ? user!.email!
                  : (user?.phone ?? 'Welcome to Opinion Easy');
              final points = user?.points ?? 0;

              return Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColor.primary,
                      AppColor.primary.withValues(alpha: 0.78),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: user?.profilePic ?? '',
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          errorWidget: (_, __, ___) => const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppText.body.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sub,
                            style: AppText.captionSm.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.monetization_on_rounded,
                                    color: Colors.amber, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  "$points Pts",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),

            // ── Menu Items ──
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                children: [
                  _drawerItem(
                    icon: Icons.home_rounded,
                    title: "Home",
                    onTap: () {
                      Get.back();
                      navController.changeIndex(0);
                    },
                  ),
                  _drawerItem(
                    icon: Icons.grid_view_rounded,
                    title: "All Categories",
                    onTap: () {
                      Get.back();
                      Get.toNamed('/all-categories');
                    },
                  ),
                  _drawerItem(
                    icon: Icons.card_giftcard_rounded,
                    title: "Rewards",
                    onTap: () {
                      Get.back();
                      navController.changeIndex(1);
                    },
                  ),
                  _drawerItem(
                    icon: Icons.history_rounded,
                    title: "My Activity",
                    onTap: () {
                      Get.back();
                      Get.toNamed('/history');
                    },
                  ),
                  _drawerItem(
                    icon: Icons.person_outline_rounded,
                    title: "My Profile",
                    onTap: () {
                      Get.back();
                      navController.changeIndex(2);
                    },
                  ),
                  Divider(
                    color:
                        Theme.of(context).dividerColor.withValues(alpha: 0.15),
                    height: 20,
                  ),
                  _drawerItem(
                    icon: Icons.support_agent_rounded,
                    title: "Help & Support",
                    onTap: () {
                      Get.back();
                      Get.toNamed('/help');
                    },
                  ),
                  _drawerItem(
                    icon: Icons.info_outline_rounded,
                    title: "About App",
                    onTap: () {
                      Get.back();
                      Get.toNamed('/about-us');
                    },
                  ),
                ],
              ),
            ),

            // ── Footer: Logout Button, Dark Mode Toggle & Version ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(
                children: [
                  PrimaryBtnWidget(
                    name: "Logout",
                    onTap: () {
                      Get.back();
                      _showLogoutDialog(context, profileController);
                    },
                  ),
                  VS(8),
                  Divider(
                    color:
                        Theme.of(context).dividerColor.withValues(alpha: 0.15),
                  ),
                  buildThemeOption(),
                  VS(4),
                  Text(
                    "Opinion Easy",
                    style: AppText.captionSm.copyWith(color: AppColor.textGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildThemeOption() {
    return Obx(() {
      final mode = ThemeController.to.themeMode.value;
      final options = [
        (ThemeMode.light, Icons.light_mode_rounded, "Light"),
        (ThemeMode.dark, Icons.dark_mode_rounded, "Dark"),
        (ThemeMode.system, Icons.brightness_auto_rounded, "Auto"),
      ];

      return Row(
        children: options.map((opt) {
          final isSelected = mode == opt.$1;
          return Expanded(
            child: GestureDetector(
              onTap: () => ThemeController.to.setThemeMode(opt.$1),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColor.primary.withValues(alpha: 0.14)
                      : AppColor.cardAlt,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? AppColor.primary : Colors.transparent,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      opt.$2,
                      size: 16,
                      color: isSelected ? AppColor.primary : AppColor.textGrey,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      opt.$3,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color:
                            isSelected ? AppColor.primary : AppColor.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final itemColor = color ?? AppColor.primary;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icon, color: itemColor, size: 22),
      title: Text(
        title,
        style: AppText.bodySm.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color: AppColor.textGrey,
      ),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(
      BuildContext context, ProfileController profileController) {
    showDialog(
      context: context,
      barrierColor: AppColor.blackOp(0.65),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: AppColor.card,
            borderRadius: BorderRadius.circular(AppDeco.radiusLg),
            border: Border.all(color: AppColor.borderLight),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppDeco.circleBorder,
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColor.red,
                  size: 28,
                ),
              ),
              VS(16),
              Text("Logout?", style: AppText.h1),
              VS(8),
              Text(
                "Are you sure you want to logout from your account?",
                textAlign: TextAlign.center,
                style: AppText.caption,
              ),
              VS(22),
              Row(
                children: [
                  Expanded(
                    child: SecondaryBtnWidget(
                      name: "Cancel",
                      onTap: () => Get.back(),
                      horizontalPadding: 0,
                    ),
                  ),
                  HS(12),
                  Expanded(
                    child: Obx(
                      () => PrimaryBtnWidget(
                        name: profileController.isLoading.value
                            ? "..."
                            : "Logout",
                        onTap: () async => await profileController.logout(),
                        horizontalPadding: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
