import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/data/service/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController with WidgetsBindingObserver {
  static const String _prefKey = 'app_theme_mode';

  static ThemeController get to => Get.find<ThemeController>();

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    initTheme();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    if (themeMode.value == ThemeMode.system) {
      _applySystemOverlay(isDark);
      update();
      Get.forceAppUpdate();
    }
  }

  /// Whether current theme resolves to dark (either by user setting or system)
  bool get isDark {
    if (themeMode.value == ThemeMode.dark) return true;
    if (themeMode.value == ThemeMode.light) return false;
    final platformBrightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    return platformBrightness == Brightness.dark;
  }

  String get themeModeName {
    switch (themeMode.value) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  String get themeCode {
    switch (themeMode.value) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> initTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_prefKey) ?? 'system';

      ThemeMode mode;
      switch (savedCode) {
        case 'light':
          mode = ThemeMode.light;
          break;
        case 'dark':
          mode = ThemeMode.dark;
          break;
        case 'system':
        default:
          mode = ThemeMode.system;
          break;
      }

      themeMode.value = mode;
      Get.changeThemeMode(mode);
      _applySystemOverlay(isDark);
    } catch (e) {
      debugPrint("ThemeController init error: $e");
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    _applySystemOverlay(isDark);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, themeCode);
    } catch (e) {
      debugPrint("Failed to save theme mode: $e");
    }

    // Sync preference to remote database
    _saveThemeToDb(themeCode);

    update();
    Get.forceAppUpdate();
  }

  /// Synchronize preference loaded from user profile in database
  Future<void> syncThemeFromDb(String dbThemeCode) async {
    ThemeMode mode;
    switch (dbThemeCode.toLowerCase().trim()) {
      case 'light':
        mode = ThemeMode.light;
        break;
      case 'dark':
        mode = ThemeMode.dark;
        break;
      case 'system':
      default:
        mode = ThemeMode.system;
        break;
    }

    if (themeMode.value != mode) {
      themeMode.value = mode;
      Get.changeThemeMode(mode);
      _applySystemOverlay(isDark);

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefKey, themeCode);
      } catch (_) {}

      update();
      Get.forceAppUpdate();
    }
  }

  Future<void> _saveThemeToDb(String code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token != null && token.isNotEmpty) {
        final service = ProfileService();
        await service.updateThemePreference(code);
      }
    } catch (e) {
      debugPrint("Theme DB sync error: $e");
    }
  }

  void _applySystemOverlay(bool dark) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor:
            dark ? const Color(0xFF000000) : const Color(0xFFF8F9FA),
        systemNavigationBarIconBrightness:
            dark ? Brightness.light : Brightness.dark,
      ),
    );
  }
}
