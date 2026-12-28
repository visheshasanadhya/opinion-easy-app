import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/core/admob/ad_widgets.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_search_bar.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/view/home/widgets/category_card_widget.dart';

class CategView extends StatefulWidget {
  const CategView({super.key});

  @override
  State<CategView> createState() => _CategViewState();
}

class _CategViewState extends State<CategView> {
  final CategoryController categoryController =
      Get.isRegistered<CategoryController>()
          ? Get.find<CategoryController>()
          : Get.put(CategoryController());

  final BottomNavController bottomNavController =
      Get.isRegistered<BottomNavController>()
          ? Get.find<BottomNavController>()
          : Get.put(BottomNavController());

  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: CustomAppBar(title: "All Categories"),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Obx(() {
              final isSearching = categoryController.searchQuery.isNotEmpty;
              return Row(
                children: [
                  Expanded(
                    child: AppSearchBar(
                      controller: _searchCtrl,
                      isSearching: isSearching,
                      hintText:
                          "Search topics like Cricket, Politics, Business...",
                      onChanged: (val) =>
                          categoryController.setSearchQuery(val),
                      onClear: () {
                        _searchCtrl.clear();
                        categoryController.clearSearch();
                      },
                    ),
                  ),
                  HS(10),
                  ViewModeToggle(
                    isGridView: bottomNavController.isGridView.value,
                    onSelect: (val) => bottomNavController.toggleViewMode(val),
                  ),
                ],
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (categoryController.isLoading.value &&
                  categoryController.categories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final categories = categoryController.sortedCategories;

              if (categories.isEmpty) {
                return Center(
                  child: Text(
                    "No categories found",
                    style: AppText.bodySm.copyWith(color: AppColor.textGrey),
                  ),
                );
              }

              final bool grid = bottomNavController.isGridView.value;

              return RefreshIndicator(
                onRefresh: () => categoryController.fetchCategories(),
                child: grid
                    ? GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: categories.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 104,
                        ),
                        itemBuilder: (context, index) =>
                            CategoryCardWidget(category: categories[index]),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            CategoryCardWidget(category: categories[index]),
                      ),
              );
            }),
          ),
          const AppBannerAd(),
        ],
      ),
    );
  }
}
