import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:opinion_easy/data/service/auth_service.dart';

class AuthController extends GetxController {
  final AuthService authService = AuthService();

  var isLoading = false.obs;

  // Login controllers
  final TextEditingController loginPhoneController = TextEditingController();
  final TextEditingController loginMpinController = TextEditingController();

  // Register controllers
  final TextEditingController registerNameController = TextEditingController();
  final TextEditingController registerPhoneController = TextEditingController();
  final TextEditingController registerMpinController = TextEditingController();
  final TextEditingController registerReferralController =
      TextEditingController();

  @override
  void onClose() {
    loginPhoneController.dispose();
    loginMpinController.dispose();
    registerNameController.dispose();
    registerPhoneController.dispose();
    registerMpinController.dispose();
    registerReferralController.dispose();
    super.onClose();
  }

  Future<void> login() async {
    final phone = loginPhoneController.text.trim();
    final mpin = loginMpinController.text.trim();

    if (phone.isEmpty || mpin.isEmpty) {
      Get.snackbar('Error', 'Please enter phone number and 4-digit MPIN');
      return;
    }

    try {
      isLoading.value = true;
      final response = await authService.login({
        'phone': phone,
        'mpin': mpin,
      });

      if (response['status'] == true) {
        final prefs = await SharedPreferences.getInstance();
        if (response['data'] != null && response['data']['token'] != null) {
          await prefs.setString('token', response['data']['token']);
        }
        if (response['data'] != null && response['data']['customer'] != null) {
          final customer = response['data']['customer'];
          await prefs.setString('user_name', customer['name'] ?? '');
          await prefs.setString('user_email', customer['email'] ?? '');
          await prefs.setString('user_phone', customer['phone'] ?? '');
        }
        final bool profileComplete =
            response['data']?['is_profile_complete'] ?? true;
        await prefs.setBool('is_guest', false);
        await prefs.setBool('is_google_user', false);
        await prefs.setBool('is_new_user', false);
        await prefs.setBool('is_profile_complete', profileComplete);

        if (!profileComplete) {
          Get.offAllNamed('/complete-profile');
        } else {
          Get.offAllNamed('/bottom-nav');
        }
      } else {
        Get.snackbar(
            'Login Failed', response['message'] ?? 'Invalid credentials');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    final name = registerNameController.text.trim();
    final phone = registerPhoneController.text.trim();
    final mpin = registerMpinController.text.trim();
    final referralCode = registerReferralController.text.trim();

    if (name.isEmpty || phone.isEmpty || mpin.isEmpty) {
      Get.snackbar('Error', 'Please fill in all required fields');
      return;
    }

    if (mpin.length < 4) {
      Get.snackbar('Error', 'MPIN must be at least 4 digits');
      return;
    }

    try {
      isLoading.value = true;
      final body = <String, dynamic>{
        'name': name,
        'phone': phone,
        'mpin': mpin,
      };
      if (referralCode.isNotEmpty) {
        body['referral_code'] = referralCode;
      }

      final response = await authService.register(body);

      if (response['status'] == true) {
        final prefs = await SharedPreferences.getInstance();
        if (response['data'] != null && response['data']['token'] != null) {
          await prefs.setString('token', response['data']['token']);
        }
        if (response['data'] != null && response['data']['customer'] != null) {
          final customer = response['data']['customer'];
          await prefs.setString('user_name', customer['name'] ?? '');
          await prefs.setString('user_email', customer['email'] ?? '');
          await prefs.setString('user_phone', customer['phone'] ?? '');
        }
        final bool profileComplete =
            response['data']?['is_profile_complete'] ?? true;
        await prefs.setBool('is_guest', false);
        await prefs.setBool('is_google_user', false);
        await prefs.setBool('is_new_user', false);
        await prefs.setBool('is_profile_complete', profileComplete);

        if (!profileComplete) {
          Get.offAllNamed('/complete-profile');
        } else {
          Get.offAllNamed('/bottom-nav');
        }
      } else {
        Get.snackbar(
            'Registration Failed', response['message'] ?? 'Could not register');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', true);
    await prefs.remove('token');
    await prefs.setString('user_name', 'Guest User');
    Get.offAllNamed('/bottom-nav');
  }
}
