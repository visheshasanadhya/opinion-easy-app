import 'package:opinion_easy/controller/sub_categ_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:opinion_easy/data/model/sub_categ_model.dart';
import 'package:opinion_easy/view/home/questions_view.dart';
import 'package:opinion_easy/view/home/widgets/live_indicator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubCategoryCard extends StatelessWidget {
  final SubCategModel subCategory;
  final int index;

  final SubCategController subCategController = Get.find<SubCategController>();

  SubCategoryCard({
    super.key,
    required this.subCategory,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final title = (subCategory.name?.trim().isNotEmpty ?? false)
        ? subCategory.name!
        : "Unknown Subcategory";
    final subTitle = (subCategory.description?.trim().isNotEmpty ?? false)
        ? subCategory.description!
        : "No description available.";
    final bool hasNew = (subCategory.leftQuestionCount ?? 0) > 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isGrid = constraints.maxWidth < 280;

        return GestureDetector(
          onTap: () {
            Get.to(
              () => QuestionView(
                subCategName: subCategory.name.toString(),
                categInt: subCategory.id ?? 0,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.all(isGrid ? 10 : 16),
            decoration: BoxDecoration(
              color: AppColor.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColor.isDark
                    ? AppColor.borderLight
                    : const Color(0xFFE2E8F0),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColor.isDark
                      ? Colors.black.withValues(alpha: 0.3)
                      : const Color(0xFF64748B).withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: isGrid
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColor.cardAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColor.borderLight),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "${index + 1}",
                              style: TextStyle(
                                color: AppColor.textWhite,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColor.cardAlt,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColor.borderLight),
                            ),
                            child: Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppColor.textGrey,
                              size: 11,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColor.textWhite,
                                letterSpacing: -0.2,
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
                      Text(
                        subTitle,
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.3,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textGrey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ── Index badge ────────────────────────────
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColor.cardAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColor.borderLight),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "${index + 1}",
                          style: TextStyle(
                            color: AppColor.textWhite,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // ── Text ───────────────────────────────────
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.textWhite,
                                      letterSpacing: -0.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (hasNew) ...[
                                  HS(8),
                                  const LiveIndicator(),
                                ],
                              ],
                            ),
                            VS(4),
                            Text(
                              subTitle,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                fontWeight: FontWeight.w400,
                                color: AppColor.textGrey,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // ── Arrow ──────────────────────────────────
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
        );
      },
    );
  }
}
