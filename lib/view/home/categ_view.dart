import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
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

  final TextEditingController _searchCtrl = TextEditingController();
  bool _showSearch = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: CustomAppBar(
        title: "All Categories",
        actions: [
          IconButton(
            icon: Icon(
              _showSearch ? Icons.close_rounded : Icons.search_rounded,
              color: isDark ? Colors.white : Colors.black87,
            ),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchCtrl.clear();
                  _query = '';
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showSearch)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: "Search categories...",
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  fillColor: AppColor.card,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                        color: Theme.of(context)
                            .dividerColor
                            .withValues(alpha: 0.2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                        color: Theme.of(context)
                            .dividerColor
                            .withValues(alpha: 0.2)),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Obx(() {
              if (categoryController.isLoading.value &&
                  categoryController.categories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final filtered = categoryController.sortedCategories
                  .where((c) =>
                      _query.isEmpty ||
                      (c.name ?? '').toLowerCase().contains(_query) ||
                      (c.description ?? '').toLowerCase().contains(_query))
                  .toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    "No categories found",
                    style: AppText.bodySm.copyWith(color: AppColor.textGrey),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => categoryController.fetchCategories(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      CategoryCardWidget(category: filtered[index]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
