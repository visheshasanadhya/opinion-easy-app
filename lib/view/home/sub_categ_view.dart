import 'package:opinion_easy/controller/nav_controller.dart';
import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
import 'package:opinion_easy/core/utils/widgets/app_search_bar.dart';
import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/view/home/widgets/sub_category_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/core/admob/admob.dart';
import 'package:opinion_easy/controller/sub_categ_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_shimmer.dart';

class SubCategView extends StatefulWidget {
  const SubCategView({super.key});

  @override
  State<SubCategView> createState() => _SubCategViewState();
}

class _SubCategViewState extends State<SubCategView> {
  final CategoryController categoryController = Get.find<CategoryController>();
  final SubCategController subCategController = Get.find<SubCategController>();
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshData();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await subCategController.fetchSubCateg(
      categoryController.categId,
      categoryController.categName.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,
      appBar: CustomAppBar(
        titleWidget: Obx(
          () => Text(
            categoryController.categName.value,
            style: TextStyle(
              fontSize: 18,
              color: AppColor.textWhite,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ),
        showBackButton: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            children: [
              Obx(() {
                final isSearching = subCategController.searchQuery.isNotEmpty;
                return Row(
                  children: [
                    Expanded(
                      child: AppSearchBar(
                        controller: searchController,
                        isSearching: isSearching,
                        hintText: "Search subcategories...",
                        onChanged: (val) =>
                            subCategController.setSearchQuery(val),
                        onClear: () {
                          searchController.clear();
                          subCategController.clearSearch();
                        },
                      ),
                    ),
                    HS(10),
                    ViewModeToggle(
                      isGridView: BottomNavController.to.isGridView.value,
                      onSelect: (val) =>
                          BottomNavController.to.toggleViewMode(val),
                    ),
                  ],
                );
              }),
              VS(16),
              Expanded(
                child: Obx(() {
                  final subCateg = subCategController.sortedSubCategList;

                  if (subCategController.isLoading.value &&
                      subCategController.subCategList.isEmpty) {
                    return AppShimmer.subCategoryList();
                  }

                  if (subCateg.isEmpty) {
                    return AppRefresh(
                      onRefresh: () async => await _refreshData(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                              height: MediaQuery.of(context).size.height * 0.2),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: AppDeco.circleBorder,
                                  child: Icon(
                                    Icons.search_off_rounded,
                                    size: 40,
                                    color: AppColor.textGrey,
                                  ),
                                ),
                                VS(16),
                                Text('No subcategories found',
                                    style: AppText.caption),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return AppRefresh(
                    onRefresh: () async => await _refreshData(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        Obx(() {
                          final bool isGrid =
                              BottomNavController.to.isGridView.value;
                          if (isGrid) {
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: subCateg.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 104,
                              ),
                              itemBuilder: (context, index) {
                                return SubCategoryCard(
                                  subCategory: subCateg[index],
                                  index: subCategController.subCategList
                                      .indexOf(subCateg[index]),
                                );
                              },
                            );
                          }

                          return Column(
                            children: List.generate(subCateg.length, (index) {
                              final originalIndex = subCategController
                                  .subCategList
                                  .indexOf(subCateg[index]);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: SubCategoryCard(
                                  subCategory: subCateg[index],
                                  index: originalIndex,
                                ),
                              );
                            }),
                          );
                        }),
                        VS(16),
                        const AppBannerAd(),
                        VS(16),
                        const AppNativeAd(),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
