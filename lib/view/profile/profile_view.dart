import 'package:opinion_easy/controller/google_auth_controller.dart';
import 'package:opinion_easy/controller/theme_controller.dart';
import 'package:opinion_easy/core/admob/ad_widgets.dart';
import 'package:opinion_easy/controller/history_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/btn_widget.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/view/profile/widgets/profile_avatar.dart';
import 'package:opinion_easy/view/profile/widgets/share_and_earn_widget.dart';
import 'package:opinion_easy/view/home/widgets/streak_bottom_sheet.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final ProfileController profileController;
  late final HistoryController historyController;

  @override
  void initState() {
    super.initState();
    profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController(), permanent: true);
    historyController = Get.isRegistered<HistoryController>()
        ? Get.find<HistoryController>()
        : Get.put(HistoryController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    await Future.wait([
      profileController.fetchProfile(),
      historyController.fetchHistory(isRefresh: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: const CustomAppBar(
        title: "Profile",
        showBackButton: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AppRefresh(
                onRefresh: () async => await _refreshData(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                  child: Column(
                    children: [
                      _buildProfileCard(),
                      VS(22),
                      _section("Appearance", [
                        _item(
                          Icons.palette_outlined,
                          "Appearance",
                          () => _showAppearanceSheet(context),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Obx(() => Text(
                                    ThemeController.to.themeModeName,
                                    style: AppText.caption.copyWith(
                                      color: AppColor.textGrey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  )),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 13,
                                color: AppColor.textGrey,
                              ),
                            ],
                          ),
                        ),
                      ]),
                      VS(22),
                      const ShareAndEarnWidget(padding: EdgeInsets.zero),
                      VS(22),
                      _section("Account Settings", [
                        _streakItem(context),
                        Obx(() {
                          final user = profileController.profile.value;
                          final isLinked = user?.googleId != null &&
                              user!.googleId!.isNotEmpty;
                          if (isLinked) {
                            final canUnlink =
                                user.phone != null && user.phone!.isNotEmpty;
                            return _googleLinkedItem(
                              context,
                              user.email ?? 'Google Account Linked',
                              canUnlink,
                            );
                          }
                          return _item(
                            Icons.g_mobiledata_rounded,
                            "Link Google Account",
                            () async {
                              final googleAuth =
                                  Get.put(GoogleAuthController());
                              await googleAuth.linkGoogleAccount();
                              profileController.fetchProfile();
                            },
                          );
                        }),
                        _item(
                          Icons.lock_outline_rounded,
                          "Change MPIN",
                          () => _showChangeMpinDialog(context),
                        ),
                        _item(Icons.history_rounded, "History", () {
                          historyController.fetchHistory();
                          profileController.openRoute('/history');
                        }),
                        _item(
                          Icons.location_on_outlined,
                          "My Addresses",
                          () => profileController.openRoute('/addresses'),
                        ),
                        _item(
                          Icons.account_balance_outlined,
                          "Bank Details",
                          () => profileController.openRoute('/bank'),
                        ),
                      ]),
                      VS(22),
                      _section("Support & Legal", [
                        _item(
                          Icons.info_outline_rounded,
                          "About Us",
                          () => profileController.openRoute('/about-us'),
                        ),
                        _item(
                          Icons.help_outline_rounded,
                          "FAQ",
                          () => profileController.openRoute('/faq-view'),
                        ),
                        _item(
                          Icons.support_agent_rounded,
                          "Help & Support",
                          () => profileController.openRoute('/help'),
                        ),
                        _item(
                          Icons.privacy_tip_outlined,
                          "Privacy Policy",
                          () => profileController.openRoute('/privacy-policy'),
                        ),
                        _item(
                          Icons.description_outlined,
                          "Terms & Conditions",
                          () => profileController
                              .openRoute('/terms-and-conditions'),
                        ),
                      ]),
                      VS(28),
                      // ── Logout button using SecondaryBtnWidget ──────────
                      PrimaryBtnWidget(
                        name: "Logout",
                        onTap: () => _showLogoutDialog(context),
                      ),
                      VS(24),
                    ],
                  ),
                ),
              ),
            ),
            const AppBannerAd(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final isDark = AppColor.isDark;

    return Container(
      decoration: BoxDecoration(
        color: AppColor.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? AppColor.primary.withValues(alpha: 0.28)
              : AppColor.primary.withValues(alpha: 0.14),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.35)
                : AppColor.primary.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (profileController.profile.value != null) {
              profileController
                  .setProfileData(profileController.profile.value!);
            }
            profileController.openRoute('/edit-profile');
          },
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Obx(() {
              final profile = profileController.profile.value;
              final name = (profile?.name ?? '').isNotEmpty
                  ? profile!.name!
                  : "User";
              final email = profile?.email ?? "";
              final phone = profile?.phone ?? "";
              final isVerified = (profile?.googleId ?? '').isNotEmpty;
              final points = profile?.points ?? 0;
              final streak = profile?.answerStreak ?? 0;
              final referrals = profile?.totalReferrals ?? 0;

              return Column(
                children: [
                  Row(
                    children: [
                      // Avatar with gradient ring + verified badge
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [AppColor.primary, Color(0xFFA855F7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: const ProfileAvatar(size: 60),
                          ),
                          if (isVerified)
                            Positioned(
                              right: -1,
                              bottom: -1,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: AppColor.card,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.verified_rounded,
                                  size: 16,
                                  color: Colors.green.shade500,
                                ),
                              ),
                            ),
                        ],
                      ),
                      HS(14),
                      // User Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: AppText.h3.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (email.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                email,
                                style: AppText.captionSm,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            if (phone.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                phone,
                                style: AppText.captionSm.copyWith(
                                  color: AppColor.textGrey,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      HS(8),
                      // Edit Icon Button
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppColor.primary.withValues(
                              alpha: isDark ? 0.18 : 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColor.primary.withValues(alpha: 0.28),
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          size: 16,
                          color: AppColor.primary,
                        ),
                      ),
                    ],
                  ),
                  VS(16),
                  // 3-Column Stats Bar: Points | Streak | Referrals
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 11),
                    decoration: BoxDecoration(
                      color: AppColor.cardAlt,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Theme.of(context)
                            .dividerColor
                            .withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      children: [
                        _profileStat(
                          icon: Icons.monetization_on_rounded,
                          iconColor: Colors.amber,
                          value: "$points",
                          label: "Points",
                        ),
                        _statDivider(),
                        _profileStat(
                          icon: Icons.local_fire_department_rounded,
                          iconColor: const Color(0xFFFF6B35),
                          value: "$streak",
                          label: streak == 1 ? "Day Streak" : "Days Streak",
                        ),
                        _statDivider(),
                        _profileStat(
                          icon: Icons.group_add_rounded,
                          iconColor: const Color(0xFF38BDF8),
                          value: "$referrals",
                          label: referrals == 1 ? "Referral" : "Referrals",
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _profileStat({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColor.textWhite,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: AppColor.textGrey,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      height: 24,
      width: 1,
      color: AppColor.textGrey.withValues(alpha: 0.18),
    );
  }

  Widget _section(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(title, style: AppText.hint),
        ),
        Material(
          color: AppColor.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDeco.radius),
            side: BorderSide(color: AppColor.borderFaint),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: items
                .asMap()
                .entries
                .map(
                  (e) => Column(
                    children: [
                      e.value,
                      if (e.key != items.length - 1)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: AppColor.borderFaint,
                          indent: 54,
                        ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  /// ── Daily Answer Streak item with streak flame & open StreakBottomSheet ──
  Widget _streakItem(BuildContext context) {
    return Obx(() {
      final profile = profileController.profile.value;
      final streak = profile?.answerStreak ?? 0;
      final todayStr = DateTime.now().toIso8601String().substring(0, 10);
      final hasAnsweredToday = profile?.lastAnswerDate == todayStr;

      return ListTile(
        onTap: () {
          StreakBottomSheet.show(
            context,
            currentStreak: streak,
            longestStreak: profile?.longestStreak ?? streak,
            hasAnsweredToday: hasAnsweredToday,
          );
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: hasAnsweredToday
                  ? const Color(0xFFFF5500).withValues(alpha: 0.5)
                  : AppColor.borderLight,
            ),
            color: hasAnsweredToday
                ? const Color(0xFFFF5500).withValues(alpha: 0.12)
                : null,
          ),
          child: Icon(
            Icons.local_fire_department_rounded,
            color:
                hasAnsweredToday ? const Color(0xFFFF5500) : AppColor.textGrey,
            size: 22,
          ),
        ),
        title: Text("Daily Answer Streak", style: AppText.bodyMd),
        subtitle: Text(
          hasAnsweredToday
              ? "Streak active for today! 🔥"
              : "Answer today's poll to keep streak",
          style: AppText.captionSm.copyWith(
            color:
                hasAnsweredToday ? const Color(0xFFFF8800) : AppColor.textGrey,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: hasAnsweredToday
                    ? const Color(0xFFFF5500).withValues(alpha: 0.15)
                    : AppColor.cardAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasAnsweredToday
                      ? const Color(0xFFFF5500).withValues(alpha: 0.5)
                      : AppColor.borderLight,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("🔥", style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 4),
                  Text(
                    "$streak ${streak == 1 ? 'Day' : 'Days'}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: hasAnsweredToday
                          ? const Color(0xFFFF5500)
                          : AppColor.textWhite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: AppColor.textGrey,
            ),
          ],
        ),
      );
    });
  }

  Widget _item(IconData icon, String title, VoidCallback onTap,
      {Widget? trailing}) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColor.borderLight),
        ),
        child: Icon(icon, color: AppColor.textGrey, size: 22),
      ),
      title: Text(title, style: AppText.bodyMd),
      trailing: trailing ??
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 13,
            color: AppColor.textGrey,
          ),
    );
  }

  void _showAppearanceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.card,
      barrierColor: AppColor.blackOp(0.60),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColor.textGrey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Title
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C3AED).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.palette_rounded,
                        color: Color(0xFF7C3AED),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Appearance",
                          style:
                              AppText.h3.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Choose how Opinion Easy looks to you",
                          style: AppText.captionSm,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Theme Options
                _buildThemeOption(
                  context,
                  title: "System Default",
                  subtitle: "Match your device's system appearance",
                  icon: Icons.brightness_auto_rounded,
                  mode: ThemeMode.system,
                ),
                const SizedBox(height: 10),
                _buildThemeOption(
                  context,
                  title: "Light Mode",
                  subtitle: "Clean, bright appearance with high contrast",
                  icon: Icons.light_mode_rounded,
                  mode: ThemeMode.light,
                ),
                const SizedBox(height: 10),
                _buildThemeOption(
                  context,
                  title: "Dark Mode",
                  subtitle: "Sleek, dark appearance easy on your eyes",
                  icon: Icons.dark_mode_rounded,
                  mode: ThemeMode.dark,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode mode,
  }) {
    return Obx(() {
      final isSelected = ThemeController.to.themeMode.value == mode;

      return InkWell(
        onTap: () {
          ThemeController.to.setThemeMode(mode);
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF7C3AED).withValues(alpha: 0.12)
                : AppColor.cardAlt,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isSelected ? const Color(0xFF7C3AED) : AppColor.borderLight,
              width: isSelected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? const Color(0xFF7C3AED) : AppColor.card,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isSelected ? Colors.white : AppColor.textGrey,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.bodyMd.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected
                            ? const Color(0xFF7C3AED)
                            : AppColor.textWhite,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppText.captionSm,
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF7C3AED),
                  size: 22,
                )
              else
                Icon(
                  Icons.radio_button_unchecked_rounded,
                  color: AppColor.textGrey.withValues(alpha: 0.4),
                  size: 20,
                ),
            ],
          ),
        ),
      );
    });
  }

  void _showLogoutDialog(BuildContext context) {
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

  Widget _googleLinkedItem(BuildContext context, String email, bool canUnlink) {
    return InkWell(
      onTap: canUnlink ? () => _showUnlinkGoogleDialog(context) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Icon(Icons.verified_rounded,
                size: 20, color: Colors.green.shade600),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Google Linked",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "Verified",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    email,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColor.textGrey,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (canUnlink)
              Text(
                "Unlink",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade500,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showUnlinkGoogleDialog(BuildContext context) {
    final mpinController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text("Unlink Google Account"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Enter your current MPIN to unlink your Google account.",
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: mpinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: "Current MPIN",
                border: OutlineInputBorder(),
                counterText: "",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final mpin = mpinController.text.trim();
              if (mpin.isEmpty) return;
              Get.back();
              final googleAuth = Get.put(GoogleAuthController());
              final ok = await googleAuth.unlinkGoogleAccount(mpin);
              if (ok) {
                profileController.fetchProfile();
              }
            },
            child: const Text("Unlink", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showChangeMpinDialog(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text("Change MPIN"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtrl,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: "Current MPIN",
                border: OutlineInputBorder(),
                counterText: "",
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newCtrl,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: "New MPIN (4-6 digits)",
                border: OutlineInputBorder(),
                counterText: "",
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: confirmCtrl,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: "Confirm New MPIN",
                border: OutlineInputBorder(),
                counterText: "",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final curr = currentCtrl.text.trim();
              final next = newCtrl.text.trim();
              final conf = confirmCtrl.text.trim();
              if (curr.isEmpty || next.length < 4) {
                Get.snackbar(
                  'Invalid MPIN',
                  'MPIN must be at least 4 digits.',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              if (next != conf) {
                Get.snackbar(
                  'Mismatch',
                  'New MPIN and Confirm MPIN do not match.',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              Get.back();
              final googleAuth = Get.put(GoogleAuthController());
              await googleAuth.changeMpin(curr, next);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}
