import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/banner_controller.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/controller/daily_reward_controller.dart';
import 'package:opinion_easy/controller/history_controller.dart';
import 'package:opinion_easy/controller/leaderboard_controller.dart';
import 'package:opinion_easy/controller/notification_controller.dart';
import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/controller/reward_controller.dart';
import 'package:opinion_easy/games/free_bonus/controller/free_bonus_controller.dart';
import 'package:opinion_easy/games/scratch_card/controller/scratch_card_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BottomNavController extends GetxController {
  static BottomNavController get to => Get.find<BottomNavController>();

  var selectedIndex = 0.obs;
  var isDrawerOpen = false.obs;
  var isGridView = false.obs;
  static const String _isGridViewKey = 'global_user_is_grid_view';

  Worker? _tabWorker;

  @override
  void onInit() {
    super.onInit();
    _loadViewMode();

    if (!Get.isRegistered<ProfileController>()) {
      Get.put(ProfileController(), permanent: true);
    }

    _tabWorker = ever(selectedIndex, (index) {
      refreshTabApis(index);
    });

    refreshTabApis(selectedIndex.value);
  }

  Future<void> _loadViewMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      isGridView.value = prefs.getBool(_isGridViewKey) ?? false;
    } catch (_) {}
  }

  Future<void> toggleViewMode(bool val) async {
    isGridView.value = val;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isGridViewKey, val);
    } catch (_) {}
  }

  @override
  void onClose() {
    _tabWorker?.dispose();
    super.onClose();
  }

  void changeIndex(int index) {
    if (selectedIndex.value == index) {
      refreshTabApis(index);
      return;
    }
    selectedIndex.value = index;
  }

  void onTap(int index) {
    HapticFeedback.lightImpact();
    changeIndex(index);
  }

  void refreshTabApis(int index) {
    switch (index) {
      case 0:
        // Home tab
        if (Get.isRegistered<CategoryController>()) {
          Get.find<CategoryController>().fetchCategories();
        } else {
          Get.put(CategoryController());
        }
        if (Get.isRegistered<BannerController>()) {
          Get.find<BannerController>().fetchBanners();
        } else {
          Get.put(BannerController());
        }
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        if (Get.isRegistered<NotificationController>()) {
          Get.find<NotificationController>().fetchUnreadCount();
        } else {
          Get.put(NotificationController());
        }
        break;

      case 1:
        // Wallet tab
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        if (Get.isRegistered<HistoryController>()) {
          Get.find<HistoryController>().fetchHistory(isRefresh: true);
        } else {
          Get.put(HistoryController());
        }
        break;

      case 2:
        // Reward tab
        if (Get.isRegistered<RewardController>()) {
          Get.find<RewardController>().fetchRewards();
        } else {
          Get.put(RewardController());
        }
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        if (Get.isRegistered<DailyRewardController>()) {
          Get.find<DailyRewardController>().fetchStatus();
        } else {
          Get.put(DailyRewardController());
        }
        if (Get.isRegistered<FreeBonusController>()) {
          Get.find<FreeBonusController>().fetchStatus();
        } else {
          Get.put(FreeBonusController());
        }
        if (Get.isRegistered<ScratchCardController>()) {
          Get.find<ScratchCardController>().fetchStatus();
        } else {
          Get.put(ScratchCardController());
        }
        break;

      case 3:
        // Leaderboard tab
        if (Get.isRegistered<LeaderboardController>()) {
          Get.find<LeaderboardController>().fetchTodayList();
        } else {
          Get.put(LeaderboardController());
        }
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        break;

      case 4:
        // Profile tab
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        } else {
          Get.put(ProfileController(), permanent: true);
        }
        if (Get.isRegistered<HistoryController>()) {
          Get.find<HistoryController>().fetchHistory(isRefresh: true);
        } else {
          Get.put(HistoryController());
        }
        break;
    }
  }
}
