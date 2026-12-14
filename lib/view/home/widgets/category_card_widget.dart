import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/category_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/categories_model.dart';
import 'package:opinion_easy/view/home/widgets/live_indicator.dart';

class CategoryCardWidget extends StatelessWidget {
  final CategoriesData category;

  const CategoryCardWidget({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final CategoryController categoryController =
        Get.find<CategoryController>();

    final String title = category.name?.trim() ?? 'Unknown';
    final bool hasNew = (category.leftQuestionCount ?? 0) > 0;

    return Obx(() {
      final bool isPinned = categoryController.isPinned(category.id ?? 0);

      return LayoutBuilder(
        builder: (context, constraints) {
          final bool isGrid = constraints.maxWidth < 280;

          return Container(
            decoration: BoxDecoration(
              color: AppColor.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isPinned
                    ? AppColor.orange.withValues(alpha: 0.4)
                    : (AppColor.isDark
                        ? AppColor.borderLight
                        : const Color(0xFFE2E8F0)),
                width: isPinned ? 1.5 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColor.isDark
                      ? Colors.black.withValues(alpha: 0.35)
                      : const Color(0xFF64748B).withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () {
                  categoryController.setCategoryInfo(
                    category.name.toString(),
                    category.id ?? 0,
                  );
                  Get.toNamed('/sub-categ');
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: EdgeInsets.all(isGrid ? 10 : 16),
                  child: isGrid
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color:
                                        AppColor.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColor.primary
                                          .withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: CachedNetworkImage(
                                      imageUrl: category.image ?? '',
                                      memCacheWidth: 100,
                                      memCacheHeight: 100,
                                      fit: BoxFit.contain,
                                      placeholder: (_, __) => const SizedBox(),
                                      errorWidget: (_, __, ___) => Icon(
                                        Icons.category_rounded,
                                        color: AppColor.primary,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                InkWell(
                                  onTap: () => categoryController
                                      .togglePin(category.id ?? 0),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      isPinned
                                          ? Icons.push_pin_rounded
                                          : Icons.push_pin_outlined,
                                      size: 16,
                                      color: isPinned
                                          ? AppColor.orange
                                          : AppColor.textGrey
                                              .withValues(alpha: 0.4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title,
                                    style: AppText.bodySm.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (hasNew) ...[
                                  HS(4),
                                  Transform.scale(
                                    scale: 0.7,
                                    child: const LiveIndicator(),
                                  ),
                                ],
                              ],
                            ),
                            if (category.description != null &&
                                category.description!.isNotEmpty)
                              Text(
                                category.description!,
                                style: AppText.captionSm.copyWith(fontSize: 10),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        )
                      : Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppColor.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color:
                                      AppColor.primary.withValues(alpha: 0.2),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: category.image ?? '',
                                  memCacheWidth: 150,
                                  memCacheHeight: 150,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.contain,
                                  placeholder: (_, __) => const SizedBox(),
                                  errorWidget: (_, __, ___) => Icon(
                                    Icons.category_rounded,
                                    color: AppColor.primary,
                                    size: 26,
                                  ),
                                ),
                              ),
                            ),
                            HS(14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          title,
                                          style: AppText.bodyMd.copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isPinned) ...[
                                        HS(6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColor.orange
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: AppColor.orange
                                                  .withValues(alpha: 0.4),
                                            ),
                                          ),
                                          child: Text(
                                            "PINNED",
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                              color: AppColor.orange,
                                            ),
                                          ),
                                        ),
                                      ],
                                      if (hasNew) ...[
                                        HS(6),
                                        const LiveIndicator(),
                                      ],
                                    ],
                                  ),
                                  if (category.description != null &&
                                      category.description!.isNotEmpty) ...[
                                    VS(4),
                                    Text(
                                      category.description!,
                                      style: AppText.captionSm.copyWith(
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            HS(12),
                            InkWell(
                              onTap: () => categoryController
                                  .togglePin(category.id ?? 0),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  isPinned
                                      ? Icons.push_pin_rounded
                                      : Icons.push_pin_outlined,
                                  size: 18,
                                  color: isPinned
                                      ? AppColor.orange
                                      : AppColor.textGrey
                                          .withValues(alpha: 0.4),
                                ),
                              ),
                            ),
                            HS(8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColor.cardAlt,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColor.borderLight),
                              ),
                              child: Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: AppColor.textGrey,
                                size: 14,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      );
    });
  }
}
