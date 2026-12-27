import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:opinion_easy/data/service/google_auth_service.dart';

class GoogleAuthController extends GetxController {
  var isLoading = false.obs;
  final TextEditingController referralController = TextEditingController();
  final isNewUser = false.obs;
  final isProfileComplete = false.obs;

  @override
  void onClose() {
    referralController.dispose();
    super.onClose();
  }

  /// Full Google login flow: Step 1 → 2 → 5 → 6
  Future<bool> loginWithGoogle() async {
    try {
      isLoading.value = true;

      // Step 1: Get Google tokens from device
      final tokens = await GoogleAuthService.getGoogleTokens();
      if (tokens == null) {
        // User cancelled — no snackbar needed
        debugPrint("ℹ️ [GoogleAuth] Sign-in cancelled by user");
        return false;
      }

      final idToken = tokens['id_token']!;
      final accessToken = tokens['access_token']!;

      // Step 2: Send idToken + optional referralCode to Laravel backend
      final response = await GoogleAuthService.sendTokenToBackend(
        idToken,
        accessToken,
        referralCode: referralController.text.trim(),
      );

      // Step 5 & 6: Laravel returns user info + API token → save it
      if (response['status'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_guest', false);

        // Save API token for future authenticated calls
        if (response['data'] != null && response['data']['token'] != null) {
          await prefs.setString('token', response['data']['token']);
        }

        final newUser = response['data']?['is_new_user'] == true;
        final profileComplete =
            response['data']?['is_profile_complete'] == true;
        isNewUser.value = newUser;
        isProfileComplete.value = profileComplete;

        await prefs.setBool('is_new_user', newUser);
        await prefs.setBool('is_profile_complete', profileComplete);

        // Save user info locally
        if (response['data']?['user'] != null) {
          final user = response['data']['user'];
          await prefs.setString('user_name', user['name'] ?? '');
          await prefs.setString('user_email', user['email'] ?? '');
          await prefs.setString('user_photo', user['photo'] ?? '');
          if (user['phone'] != null) {
            await prefs.setString('user_phone', user['phone'] ?? '');
          }
          if (user['referral_code'] != null) {
            await prefs.setString(
                'user_referral_code', user['referral_code'] ?? '');
          }
        }
        await prefs.setBool('is_google_user', true);

        // Route: if new user or profile incomplete, open registration/profile completion
        if (newUser || !profileComplete) {
          Get.offAllNamed('/complete-profile');
        } else {
          Get.offAllNamed('/bottom-nav');
        }

        return true;
      } else {
        final msg = response['message'] ?? 'Google sign-in failed';
        debugPrint("⚠️ [GoogleAuth] Backend rejected: $msg");
        Get.snackbar(
          'Oops',
          msg,
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e, stack) {
      debugPrint("🔴 [GoogleAuth] Error: $e");
      debugPrint("🔴 [GoogleAuth] Stack: $stack");
      Get.snackbar(
        'Google Sign-In Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Link Google account to an existing phone/MPIN user profile from Profile page
  Future<bool> linkGoogleAccount() async {
    try {
      isLoading.value = true;
      final tokens = await GoogleAuthService.getGoogleTokens();
      if (tokens == null) {
        debugPrint("ℹ️ [GoogleAuth] Google link cancelled by user");
        return false;
      }

      final response =
          await GoogleAuthService.linkGoogleToBackend(tokens['id_token']!);
      if (response['status'] == true) {
        Get.snackbar(
          'Success',
          response['message'] ?? 'Google account successfully linked!',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        final msg = response['message'] ?? 'Could not link Google account';
        Get.snackbar(
          'Linking Failed',
          msg,
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> unlinkGoogleAccount(String mpin) async {
    try {
      isLoading.value = true;
      final response = await GoogleAuthService.unlinkGoogleFromBackend(mpin);
      if (response['status'] == true) {
        Get.snackbar(
          'Success',
          response['message'] ?? 'Google account unlinked successfully.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        Get.snackbar(
          'Unlink Failed',
          response['message'] ?? 'Could not unlink Google account',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> changeMpin(String currentMpin, String newMpin) async {
    try {
      isLoading.value = true;
      final response = await GoogleAuthService.changeMpin(currentMpin, newMpin);
      if (response['status'] == true) {
        Get.snackbar(
          'Success',
          response['message'] ?? 'MPIN updated successfully.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      } else {
        Get.snackbar(
          'Failed',
          response['message'] ?? 'Could not update MPIN',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
