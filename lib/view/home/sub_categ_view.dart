import 'package:opinion_easy/core/utils/widgets/app_refresh.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshData();
    });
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
          child: Obx(() {
            final subCateg = subCategController.subCategList;

            if (subCategController.isLoading.value && subCateg.isEmpty) {
              return AppShimmer.subCategoryList();
            }

            if (subCateg.isEmpty) {
              return AppRefresh(
                onRefresh: () async => await _refreshData(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: AppDeco.circleBorder,
                            child: Icon(
                              Icons.category_outlined,
                              size: 40,
                              color: AppColor.textWhite,
                            ),
                          ),
                          VS(16),
                          Text('No subcategories available',
                              style: AppText.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            final List<Widget> children = [];

            for (int i = 0; i < subCateg.length; i++) {
              children.add(
                SubCategoryCard(
                  subCategory: subCateg[i],
                  index: i,
                ),
              );

              if (i == 1) {
                children.add(VS(16));
                children.add(const AppBannerAd());
                if (i < subCateg.length - 1) children.add(VS(16));
              } else if (i < subCateg.length - 1) {
                children.add(VS(16));
              }
            }

            if (subCateg.isNotEmpty) {
              children.add(VS(16));
              children.add(const AppNativeAd());
            }

            return AppRefresh(
              onRefresh: () async => await _refreshData(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: children,
              ),
            );
          }),
        ),
      ),
    );
  }
}
