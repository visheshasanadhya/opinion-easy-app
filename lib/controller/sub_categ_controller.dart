import 'dart:async';
import 'package:opinion_easy/data/model/sub_categ_model.dart';
import 'package:opinion_easy/data/service/sub_categ_service.dart';
import 'package:opinion_easy/data/service/internet_monitor.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/view/home/questions_view.dart';

class SubCategController extends GetxController {
  var isLoading = false.obs;
  var subCategList = <SubCategModel>[].obs;
  var searchQuery = ''.obs;

  Timer? _debounceTimer;

  void setSearchQuery(String query) {
    searchQuery.value = query;
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      fetchSubCateg(categId, null, false, query);
    });
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    searchQuery.value = '';
    fetchSubCateg(categId, null, false, '');
  }

  int categId = 0;

  void openSubCategory(String name, int id) {
    Get.to(() => QuestionView(subCategName: name, categInt: id));
  }

  List<SubCategModel> get sortedSubCategList {
    return subCategList;
  }

  final SubCategService subCategService = SubCategService();

  Future<void> fetchSubCateg(int id,
      [String? categName, bool navigate = false, String? searchQuery]) async {
    categId = id;
    try {
      isLoading.value = true;

      var response = await subCategService.fetchSubCateg(categId, searchQuery);
      subCategList.assignAll(response);

      if (navigate && Get.currentRoute != '/sub-categ') {
        Get.toNamed('/sub-categ');
      }
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return;
      if (e.toString().contains("AUTHENTICATION_REQUIRED") ||
          e.toString().contains("Authentication is required")) {
        return;
      }
      Get.snackbar("Oops", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    super.onClose();
  }
}
