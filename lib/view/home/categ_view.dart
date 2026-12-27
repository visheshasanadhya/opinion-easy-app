import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';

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

  ({IconData icon, List<Color> colors}) _styleFor(String name, int index) {
    final lower = name.toLowerCase();
    if (lower.contains('pol')) {
      return (
        icon: Icons.account_balance_rounded,
        colors: const [Color(0xFF7C3AED), Color(0xFF5B21B6)],
      );
    }
    if (lower.contains('cric') || lower.contains('sport')) {
      return (
        icon: Icons.sports_cricket_rounded,
        colors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
      );
    }
    if (lower.contains('busi') ||
        lower.contains('stock') ||
        lower.contains('fin')) {
      return (
        icon: Icons.trending_up_rounded,
        colors: const [Color(0xFF10B981), Color(0xFF047857)],
      );
    }
    if (lower.contains('entertain') || lower.contains('mov')) {
      return (
        icon: Icons.movie_creation_rounded,
        colors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
      );
    }
    if (lower.contains('health')) {
      return (
        icon: Icons.monitor_heart_rounded,
        colors: const [Color(0xFFEC4899), Color(0xFFBE185D)],
      );
    }
    if (lower.contains('tech')) {
      return (
        icon: Icons.memory_rounded,
        colors: const [Color(0xFF06B6D4), Color(0xFF0E7490)],
      );
    }
    const palette = [
      [Color(0xFF6366F1), Color(0xFF4338CA)],
      [Color(0xFFEF4444), Color(0xFFB91C1C)],
      [Color(0xFF14B8A6), Color(0xFF0F766E)],
      [Color(0xFFF97316), Color(0xFFC2410C)],
    ];
    return (
      icon: Icons.category_rounded,
      colors: palette[index % palette.length],
    );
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

              final filtered = categoryController.categories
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
                  itemBuilder: (context, index) {
                    final cat = filtered[index];
                    final style = _styleFor(cat.name ?? '', index);
                    final leftCount = cat.leftQuestionCount ?? 0;

                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Get.toNamed(
                        '/sub-categ',
                        arguments: {
                          'categoryId': cat.id,
                          'categoryName': cat.name,
                        },
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColor.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: Theme.of(context)
                                  .dividerColor
                                  .withValues(alpha: 0.2)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: style.colors,
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                style.icon,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat.name ?? '',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if ((cat.description ?? '').isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      cat.description!,
                                      style: AppText.bodySm.copyWith(
                                        color: AppColor.textGrey,
                                        fontSize: 12.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (leftCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: style.colors.first
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  "$leftCount",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: style.colors.first,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: AppColor.textGrey,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
