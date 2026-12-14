import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/banner_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_shimmer.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';

class HomeBannerWidget extends StatelessWidget {
  const HomeBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final BannerController bannerController = Get.find<BannerController>();
    final double sw = MediaQuery.of(context).size.width;
    final double bannerHeight = sw * 0.38;

    return Obx(() {
      if (bannerController.isLoading.value) {
        return AppShimmer.banner(height: bannerHeight);
      }

      if (bannerController.banners.isEmpty) {
        return Container(
          height: bannerHeight,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: AppDeco.card,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.campaign_outlined,
                    color: AppColor.textGrey, size: 36),
                VS(8),
                Text("Double Points Today!", style: AppText.caption),
              ],
            ),
          ),
        );
      }

      final banners = bannerController.banners;

      if (banners.length == 1) {
        final banner = banners.first;
        final hasLink = banner.link != null &&
            banner.link!.isNotEmpty &&
            banner.link != 'null';
        return GestureDetector(
          onTap:
              hasLink ? () => bannerController.handleBannerTap(banner) : null,
          child: Container(
            height: bannerHeight,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDeco.radiusLg),
              border: Border.all(color: AppColor.borderFaint),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDeco.radiusLg),
              child: CachedNetworkImage(
                imageUrl: banner.image ?? '',
                memCacheWidth: 800,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, __) =>
                    AppShimmer.box(height: bannerHeight, radius: 0),
                errorWidget: (_, __, ___) => Container(
                  color: AppColor.cardAlt,
                  child: Icon(Icons.broken_image_rounded,
                      color: AppColor.textDisabled, size: 36),
                ),
              ),
            ),
          ),
        );
      }

      return Column(
        children: [
          CarouselSlider.builder(
            itemCount: banners.length,
            itemBuilder: (context, index, _) {
              final banner = banners[index];
              final hasLink = banner.link != null &&
                  banner.link!.isNotEmpty &&
                  banner.link != 'null';
              return GestureDetector(
                onTap: hasLink
                    ? () => bannerController.handleBannerTap(banner)
                    : null,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppDeco.radiusLg),
                    border: Border.all(color: AppColor.borderFaint),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppDeco.radiusLg),
                    child: CachedNetworkImage(
                      imageUrl: banner.image ?? '',
                      memCacheWidth: 800,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (_, __) =>
                          AppShimmer.box(height: bannerHeight, radius: 0),
                      errorWidget: (_, __, ___) => Container(
                        color: AppColor.cardAlt,
                        child: Icon(Icons.broken_image_rounded,
                            color: AppColor.textDisabled, size: 36),
                      ),
                    ),
                  ),
                ),
              );
            },
            options: CarouselOptions(
              height: bannerHeight,
              autoPlay: true,
              enlargeCenterPage: true,
              viewportFraction: 0.92,
              autoPlayInterval: const Duration(seconds: 4),
              autoPlayAnimationDuration: const Duration(milliseconds: 700),
              autoPlayCurve: Curves.fastOutSlowIn,
              onPageChanged: (index, _) =>
                  bannerController.bannerIndex.value = index,
            ),
          ),
          VS(12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              banners.length,
              (index) => Obx(
                () => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: bannerController.bannerIndex.value == index ? 22 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: bannerController.bannerIndex.value == index
                        ? AppColor.primary
                        : AppColor.cardLight,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
