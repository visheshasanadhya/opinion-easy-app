import 'package:get/get.dart';
import 'package:opinion_easy/data/model/profile_model.dart';
import 'package:opinion_easy/data/service/address_service.dart';

class AddressController extends GetxController {
  final isLoading = false.obs;
  final isSaving = false.obs;
  final addresses = <Address>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchAddresses();
  }

  Future<void> fetchAddresses() async {
    try {
      isLoading.value = true;
      final res = await AddressService.fetchAddresses();
      if (res['status'] == true && res['data'] is List) {
        addresses.value = (res['data'] as List)
            .map((e) => Address.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load addresses',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveAddress({
    int? id,
    required String address,
    required String city,
    String? district,
    required String state,
    required String pincode,
    bool isDefault = false,
  }) async {
    try {
      isSaving.value = true;
      final payload = {
        'address': address,
        'city': city,
        'district': district,
        'state': state,
        'pincode': pincode,
        'is_default': isDefault,
      };
      final res = id == null
          ? await AddressService.createAddress(payload)
          : await AddressService.updateAddress(id, payload);

      if (res['status'] == true) {
        await fetchAddresses();
        Get.snackbar(
          'Success',
          res['message'] ?? (id == null ? 'Address added' : 'Address updated'),
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      Get.snackbar('Failed', res['message'] ?? 'Could not save address',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> setDefault(int id) async {
    try {
      final res = await AddressService.setDefaultAddress(id);
      if (res['status'] == true) {
        await fetchAddresses();
        Get.snackbar('Success', 'Default address updated',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('Failed', res['message'] ?? 'Could not update default',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> deleteAddress(int id) async {
    try {
      final res = await AddressService.deleteAddress(id);
      if (res['status'] == true) {
        await fetchAddresses();
        Get.snackbar('Deleted', 'Address removed',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('Failed', res['message'] ?? 'Could not delete address',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }
}
