import 'package:flutter/services.dart';
import 'package:opinion_easy/data/model/categories_model.dart';
import 'package:opinion_easy/data/service/categories_service.dart';
import 'package:opinion_easy/data/service/internet_monitor.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CategoryController extends GetxController {
  var isLoading = false.obs;
  var categories = <CategoriesData>[].obs;
  final RxSet<int> pinnedIds = <int>{}.obs;
  var searchQuery = ''.obs;

  static const String _pinnedKey = 'user_pinned_categories';

  var categName = "Select one by one".obs;
  int categId = 0;

  void setCategoryInfo(String name, int id) {
    categName.value = name;
    categId = id;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  void clearSearch() {
    searchQuery.value = '';
  }

  final CategoriesService categoriesService = CategoriesService();

  @override
  void onInit() {
    super.onInit();
    _loadPinnedIds();
    fetchCategories();
  }

  Future<void> _loadPinnedIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_pinnedKey) ?? [];
      pinnedIds.assignAll(
          list.map((e) => int.tryParse(e) ?? 0).where((id) => id > 0));
    } catch (_) {}
  }

  bool isPinned(int id) => pinnedIds.contains(id);

  Future<void> togglePin(int id) async {
    HapticFeedback.mediumImpact();
    if (pinnedIds.contains(id)) {
      pinnedIds.remove(id);
    } else {
      pinnedIds.add(id);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
          _pinnedKey, pinnedIds.map((e) => e.toString()).toList());
    } catch (_) {}
  }

  List<CategoriesData> get sortedCategories {
    List<CategoriesData> list = categories;
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.value.toLowerCase().trim();
      list = list.where((c) {
        final name = (c.name ?? '').toLowerCase();
        final desc = (c.description ?? '').toLowerCase();
        return name.contains(q) || desc.contains(q);
      }).toList();
    }

    if (pinnedIds.isEmpty) return list;

    final pinned = <CategoriesData>[];
    final unpinned = <CategoriesData>[];

    for (final c in list) {
      if (pinnedIds.contains(c.id ?? 0)) {
        pinned.add(c);
      } else {
        unpinned.add(c);
      }
    }

    return [...pinned, ...unpinned];
  }

  Future<void> fetchCategories() async {
    if (InternetMonitor.isOffline) {
      isLoading.value = false;
      return;
    }
    try {
      isLoading.value = true;
      var response = await categoriesService.fetchCategories();
      if (response.success == true) {
        categories.value = response.data ?? [];
      }
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return;
      if (e.toString().contains("AUTHENTICATION_REQUIRED") ||
          e.toString().contains("Authentication is required")) {
        return;
      }
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
