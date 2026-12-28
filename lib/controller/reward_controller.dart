import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/data/model/reward_model.dart';
import 'package:opinion_easy/data/service/points_service.dart';
import 'package:opinion_easy/data/service/reward_service.dart';
import 'package:opinion_easy/data/service/internet_monitor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

class RewardController extends GetxController {
  var isLoading = false.obs;
  var isRedeeming = (-1).obs;
  var rewards = Rxn<RewardModel>();
  var remainingRedemption = 0.obs;
  var userPoints = 0.obs;

  final RewardService rewardService = RewardService();
  final PointsService pointsService = PointsService();

  @override
  onInit() {
    super.onInit();
    fetchRewards();
    fetchPoints();
  }

  Future<void> fetchPoints() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('is_guest') == true) return;
    if (InternetMonitor.isOffline) return;
    try {
      final result = await pointsService.fetchPoints();
      if (result != null) {
        userPoints.value = result.points;
      }
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return;
    }
  }

  Future<void> fetchRewards() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('is_guest') == true) {
      isLoading.value = false;
      return;
    }
    if (InternetMonitor.isOffline) {
      isLoading.value = false;
      return;
    }
    try {
      isLoading.value = true;

      RewardModel result = await rewardService.fetchRewards();
      rewards.value = result;
      remainingRedemption.value = result.remainingRedemptions;
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return;
      isLoading.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> redeem(int rewardId) async {
    if (InternetMonitor.isOffline) return false;
    try {
      isRedeeming.value = rewardId;
      var result = await rewardService.redeem(rewardId);
      if (result['success'] == true) {
        Get.snackbar('Success', result['message']);
        return true;
      } else {
        Get.snackbar(
          'Oops',
          result['message'],
          backgroundColor: AppColor.red.withValues(alpha: 0.5),
          colorText: AppColor.white,
        );
        return false;
      }
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return false;
      isRedeeming.value = (-1);
      return false;
    } finally {
      isRedeeming.value = (-1);
    }
  }
}
