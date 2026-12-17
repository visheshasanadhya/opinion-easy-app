import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/auth_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class RegisterView extends StatelessWidget {
  final AuthController authController = Get.put(AuthController());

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
                      Text("Register with your phone & MPIN",
                          style: AppText.caption),
                      VS(32),

                      // Name Field
                      TextField(
                        controller: authController.registerNameController,
                        style: AppText.body,
                        decoration: InputDecoration(
                          labelText: "Full Name",
                          hintText: "Enter your name",
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      VS(16),

                      // Phone Field
                      TextField(
                        controller: authController.registerPhoneController,
                        keyboardType: TextInputType.phone,
                        style: AppText.body,
                        decoration: InputDecoration(
                          labelText: "Phone Number",
                          hintText: "Enter phone number",
                          prefixIcon: const Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      VS(16),

                      // MPIN Field
                      TextField(
                        controller: authController.registerMpinController,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        maxLength: 4,
                        style: AppText.body,
                        decoration: InputDecoration(
                          labelText: "4-Digit MPIN (Password)",
                          hintText: "Enter 4-digit MPIN",
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      VS(16),

                      // Referral Code Field
                      TextField(
                        controller: authController.registerReferralController,
                        style: AppText.body,
                        decoration: InputDecoration(
                          labelText: "Referral Code (Optional)",
                          hintText: "Enter referral code",
                          prefixIcon: const Icon(Icons.card_giftcard_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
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
