import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/auth_controller.dart';
import 'package:opinion_easy/controller/google_auth_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_text_field.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class RegisterView extends StatelessWidget {
  final AuthController authController = Get.put(AuthController());
  final GoogleAuthController googleAuthController =
      Get.put(GoogleAuthController());

  RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColor.textWhite, size: 18),
          onPressed: () => Get.back(),
        ),
      ),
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
                      VS(10),
                      Center(
                        child: Image.asset(
                          AppAsset.OpinionEasy_logo,
                          height: 80,
                        ),
                      ),
                      VS(12),
                      Text("Create Account", style: AppText.h3),
                      VS(4),
                      Text("Register with your phone & MPIN or Google",
                          style: AppText.caption),
                      VS(28),

                      // Name Field
                      CustomTextField(
                        controller: authController.registerNameController,
                        title: "Full Name",
                        hintText: "Enter your name",
                        prefixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Icon(Icons.person_outline_rounded,
                              color: AppColor.primary, size: 20),
                        ),
                      ),
                      VS(16),

                      // Phone Field
                      CustomTextField(
                        controller: authController.registerPhoneController,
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

                      // MPIN Field
                      CustomTextField(
                        controller: authController.registerMpinController,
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
                      VS(16),

                      // Referral Code Field
                      CustomTextField(
                        controller: authController.registerReferralController,
                        title: "Referral Code (Optional)",
                        hintText: "Enter referral code",
                        prefixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Icon(Icons.card_giftcard_rounded,
                              color: AppColor.primary, size: 20),
                        ),
                      ),
                      VS(24),

                      // Register Button
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: authController.isLoading.value
                                ? null
                                : () => authController.register(),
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
                                    "Register & Get 500 Pts",
                                    style: AppText.bodyMd.copyWith(
                                      color: AppColor.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      VS(16),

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

                      VS(16),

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

                      const Spacer(),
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
