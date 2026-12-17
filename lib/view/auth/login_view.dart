import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/auth_controller.dart';
import 'package:opinion_easy/controller/google_auth_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_text_field.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class LoginView extends StatelessWidget {
  final GoogleAuthController googleAuthController =
      Get.put(GoogleAuthController());
  final AuthController authController = Get.put(AuthController());

  LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Spacer(flex: 1),

                      // ── App Logo & Header ───────────────────
                      Center(
                        child: Image.asset(
                          AppAsset.OpinionEasy_logo,
                          height: 90,
                        ),
                      ),
                      VS(12),
                      Text("Welcome to Opinion Easy", style: AppText.h3),
                      VS(4),
                      Text("Sign in with Phone & MPIN or Google",
                          style: AppText.caption),
                      VS(30),

                      // ── Phone Number Field ──────────────────
                      CustomTextField(
                        controller: authController.loginPhoneController,
                        title: "Phone Number",
                        hintText: "Enter 10-digit mobile number",
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(10),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 14, right: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.phone_outlined,
                                  color: AppColor.primary, size: 20),
                              const SizedBox(width: 6),
                              Text("+91 ",
                                  style: AppText.body
                                      .copyWith(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                      VS(16),

                      // ── MPIN Field ──────────────────────────
                      CustomTextField(
                        controller: authController.loginMpinController,
                        title: "4-Digit MPIN (Password)",
                        hintText: "Enter 4-digit MPIN",
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        maxLength: 4,
                        prefixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Icon(Icons.lock_outline_rounded,
                              color: AppColor.primary, size: 20),
                        ),
                      ),
                      VS(20),

                      // Sign In Button
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: authController.isLoading.value
                                ? null
                                : () => authController.login(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.primary,
                              foregroundColor: AppColor.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppDeco.radiusSm),
                              ),
                            ),
                            child: authController.isLoading.value
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: AppColor.white,
                                    ),
                                  )
                                : Text(
                                    "Sign In",
                                    style: AppText.bodyMd.copyWith(
                                      color: AppColor.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      VS(20),

                      // ── OR Divider ──────────────────────────
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text("OR",
                                style: AppText.captionSm
                                    .copyWith(fontWeight: FontWeight.w700)),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),

                      VS(20),

                      // ── Continue with Google Button ──────────
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: googleAuthController.isLoading.value
                                ? null
                                : () => googleAuthController.loginWithGoogle(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.white,
                              foregroundColor: AppColor.black,
                              elevation: 0,
                              side: BorderSide(color: AppColor.borderLight),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppDeco.radiusSm),
                              ),
                            ),
                            child: googleAuthController.isLoading.value
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: AppColor.black,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        AppAsset.googleLogo,
                                        height: 22,
                                        width: 22,
                                      ),
                                      HS(12),
                                      Text(
                                        "Continue with Google",
                                        style: AppText.bodyMd.copyWith(
                                          color: AppColor.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),

                      VS(16),

                      // ── Continue as Guest Button (Skip) ─────
                      OutlinedButton(
                        onPressed: () => authController.loginAsGuest(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColor.textWhite,
                          side: BorderSide(color: AppColor.borderLight),
                          minimumSize: const Size(double.infinity, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppDeco.radiusSm),
                          ),
                        ),
                        child: Text(
                          "Continue as Guest (Skip)",
                          style: AppText.bodyMd.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      VS(24),

                      // ── Register Link ───────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Don't have an account? ",
                              style: AppText.captionSm),
                          GestureDetector(
                            onTap: () => Get.toNamed('/register'),
                            child: Text(
                              "Register",
                              style: AppText.captionSm.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColor.isDark
                                    ? AppColor.white
                                    : AppColor.primary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Spacer(flex: 1),

                      // ── Terms and Conditions ────────────────
                      Text(
                        "By proceeding, I confirm that I agree to the",
                        style: AppText.captionSm,
                      ),
                      VS(2),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed('/terms-and-conditions');
                        },
                        child: Text(
                          "Terms and Conditions.",
                          style: AppText.captionSm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColor.isDark
                                ? AppColor.white
                                : AppColor.primary,
                          ),
                        ),
                      ),
                      VS(24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
