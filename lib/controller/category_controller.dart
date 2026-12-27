import 'dart:async';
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

  Timer? _debounceTimer;

  void setCategoryInfo(String name, int id) {
    categName.value = name;
    categId = id;
  }

  void openCategory(String name, int id) {
    setCategoryInfo(name, id);
    Get.toNamed('/sub-categ');
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      fetchCategories(query);
    });
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    searchQuery.value = '';
    fetchCategories('');
  }

  final CategoriesService categoriesService = CategoriesService();

  @override
  void onInit() {
    super.onInit();
    _loadPinnedIds();
    fetchCategories();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    super.onClose();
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

  Future<void> fetchCategories([String? query]) async {
    if (InternetMonitor.isOffline) {
      isLoading.value = false;
      return;
    }
    try {
      isLoading.value = true;
      var response = await categoriesService.fetchCategories(query);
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
