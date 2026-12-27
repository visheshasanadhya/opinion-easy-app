import 'package:get/get.dart';
import 'package:opinion_easy/data/model/referral_model.dart';
import 'package:opinion_easy/data/service/referral_service.dart';

class ReferralController extends GetxController {
  final isLoading = false.obs;
  final referral = Rxn<ReferralModel>();

  @override
  void onInit() {
    super.onInit();
    fetchReferrals();
  }

  Future<void> fetchReferrals() async {
    try {
      isLoading.value = true;
      final res = await ReferralService.fetchReferrals();
      if (res['status'] == true && res['data'] is Map<String, dynamic>) {
        referral.value =
            ReferralModel.fromJson(res['data'] as Map<String, dynamic>);
      }
    } catch (_) {
      // Keep previous cached state on error
    } finally {
      isLoading.value = false;
    }
  }
}
