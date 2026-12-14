import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:share_plus/share_plus.dart';

const String shareSubject = "Join Opinion Easy — Use My Referral Code";

const String shareMessageTemplate = "🎉 Join Opinion Easy and earn points!\n\n"
    "Use my referral code: {CODE}\n\n"
    "Sign up now and we both earn 100 points when you make your first participation!";

class ShareAndEarnWidget extends StatelessWidget {
  final EdgeInsetsGeometry? padding;

  const ShareAndEarnWidget({super.key, this.padding});

  ProfileController get profileController =>
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);

  void _copyCode(String code) {
    HapticFeedback.lightImpact();
    Clipboard.setData(ClipboardData(text: code));
    Get.snackbar(
      "Copied! 🎉",
      "Referral code copied to clipboard",
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  void _shareCode(String code) {
    HapticFeedback.lightImpact();
    final shareText = shareMessageTemplate.replaceAll("{CODE}", code);
    SharePlus.instance.share(
      ShareParams(text: shareText, subject: shareSubject),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColor.isDark;

    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: AppColor.gradientPurpleCard,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? AppColor.primary.withValues(alpha: 0.3)
                : const Color(0xFFDDD6FE),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? AppColor.black.withValues(alpha: 0.3)
                  : AppColor.primary.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: AppColor.transparent,
          child: InkWell(
            onTap: () => Get.toNamed('/refer-earn'),
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColor.primary.withValues(alpha: 0.2)
                              : AppColor.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text("🎁", style: TextStyle(fontSize: 22)),
                        ),
                      ),
                      HS(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Share & Earn",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColor.white
                                    : const Color(0xFF2E1C53),
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Invite friends & earn bonus rewards!",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: isDark
                                    ? AppColor.white.withValues(alpha: 0.75)
                                    : AppColor.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      HS(8),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColor.primary.withValues(alpha: 0.25)
                              : AppColor.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColor.primary,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                  Obx(() {
                    final code = profileController.profile.value?.refferalCode;
                    if (code == null || code.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        VS(14),
                        Row(
                          children: [
                            // Referral code pill container
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColor.black.withValues(alpha: 0.4)
                                    : AppColor.white.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isDark
                                      ? AppColor.white.withValues(alpha: 0.15)
                                      : const Color(0xFFE9D5FF),
                                ),
                              ),
                              child: Text(
                                code,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColor.white
                                      : const Color(0xFF2E1C53),
                                  letterSpacing: 2.5,
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Copy button
                            GestureDetector(
                              onTap: () => _copyCode(code),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColor.primary.withValues(alpha: 0.25)
                                      : AppColor.primary
                                          .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color:
                                        AppColor.primary.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.copy_rounded,
                                      size: 14,
                                      color: AppColor.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "Copy",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            HS(8),
                            // Share button
                            GestureDetector(
                              onTap: () => _shareCode(code),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.share_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      "Share",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
