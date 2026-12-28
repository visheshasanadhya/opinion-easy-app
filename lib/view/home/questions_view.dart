import 'package:opinion_easy/core/utils/widgets/custom_app_bar.dart';
import 'package:opinion_easy/core/utils/widgets/spacing_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/controller/question_controller.dart';
import 'package:opinion_easy/core/utils/app_constants.dart';
import 'package:opinion_easy/core/utils/widgets/app_shimmer.dart';
import 'package:opinion_easy/core/admob/admob.dart';
import 'package:opinion_easy/view/home/widgets/poll_result_widget.dart';
import 'package:opinion_easy/view/home/widgets/question_comments_section.dart';
import 'package:url_launcher/url_launcher.dart';

class QuestionView extends StatefulWidget {
  final String subCategName;
  final int categInt;
  final int? initialQuestionId;

  const QuestionView({
    super.key,
    required this.subCategName,
    required this.categInt,
    this.initialQuestionId,
  });

  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> {
  final QuestionController controller = Get.put(QuestionController());

  @override
  void initState() {
    super.initState();
    controller.fetchQuestions(
      widget.subCategName,
      widget.categInt.toString(),
      initialQuestionId: widget.initialQuestionId,
    );
  }

  @override
  void dispose() {
    Get.delete<QuestionController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.scaffold,

      // ── Native ad pinned at the very bottom ───────────────────────────────
      bottomNavigationBar: const SafeArea(
        top: false,
        child: AppNativeAd(height: 300),
      ),

      appBar: CustomAppBar(
        centerTitle: false,
        showBackButton: true,
        titleWidget: Obx(() {
          if (controller.questions.isEmpty) {
            return Text('Questions', style: AppText.h3);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.subCategName, style: AppText.bodyMd),
              VS(2),
              Obx(
                () => Text(
                  'Question ${controller.currentIndex.value + 1} of ${controller.questions.length}',
                  style: AppText.captionSm,
                ),
              ),
            ],
          );
        }),
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return SingleChildScrollView(child: AppShimmer.questionCard());
        }
        if (controller.questions.isEmpty) {
          return Center(
            child: Text(
              'Next Opinion questions coming soon!',
              style: AppText.caption,
            ),
          );
        }
        return PageView.builder(
          controller: controller.pageController,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.questions.length,
          itemBuilder: (context, index) {
            final question = controller.questions[index];
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    // ── Question card ──────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 20,
                      ),
                      decoration: AppDeco.card,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // ── Trending & Flash Badges ───────────────────
                          if (question.isTrending || question.isFlash) ...[
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                if (question.isTrending)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF6B35)
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: const Color(0xFFFF6B35)
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.local_fire_department_rounded,
                                          size: 14,
                                          color: Color(0xFFFF6B35),
                                        ),
                                        HS(5),
                                        Text(
                                          'Trending Now',
                                          style: AppText.labelSm.copyWith(
                                            color: const Color(0xFFFF6B35),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (question.isFlash)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          AppColor.red.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColor.red
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.bolt,
                                            size: 14, color: AppColor.red),
                                        HS(4),
                                        Text(
                                          question.flashTag ?? 'Flash Poll',
                                          style: AppText.labelSm.copyWith(
                                            color: AppColor.red,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            VS(12),
                          ],

                          // ── Spend / Earn / Total Votes Row ────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Spend', style: AppText.captionSm),
                                    HS(6),
                                    _coinTag(
                                      points: question.attempPoint,
                                      color: AppColor.red,
                                      icon: AppAsset.coin,
                                    ),
                                  ],
                                ),
                              ),
                              if (question.totalVotes > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColor.cardAlt.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColor.borderFaint,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.how_to_vote_outlined,
                                        size: 12,
                                        color: AppColor.textGrey,
                                      ),
                                      HS(4),
                                      Text(
                                        '${question.totalVotes} ${question.totalVotes == 1 ? "vote" : "votes"}',
                                        style: AppText.captionSm.copyWith(
                                          fontSize: 11,
                                          color: AppColor.textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Earn', style: AppText.captionSm),
                                    HS(6),
                                    _coinTag(
                                      points: question.points,
                                      color: AppColor.green,
                                      icon: AppAsset.coin,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // ── Banner Image (if available) ───────────────
                          if (question.hasBannerImage) ...[
                            VS(14),
                            GestureDetector(
                              onTap: question.hasBannerLink
                                  ? () => _openLink(question.bannerLink!)
                                  : null,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    Image.network(
                                      question.bannerImage!,
                                      width: double.infinity,
                                      height: 160,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, progress) {
                                        if (progress == null) return child;
                                        return Container(
                                          height: 160,
                                          width: double.infinity,
                                          color: AppColor.cardAlt,
                                          child: const Center(
                                            child: SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (_, __, ___) =>
                                          const SizedBox.shrink(),
                                    ),
                                    if (question.hasBannerLink)
                                      Container(
                                        margin: const EdgeInsets.all(10),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black
                                              .withValues(alpha: 0.72),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.18),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.public,
                                              size: 11,
                                              color: Colors.white70,
                                            ),
                                            HS(5),
                                            Text(
                                              _cleanDomain(
                                                  question.bannerLink!),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            HS(4),
                                            const Icon(
                                              Icons.arrow_outward_rounded,
                                              size: 10,
                                              color: Colors.white70,
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          VS(14),

                          // ── Question Stats: Views | Votes | Comments ──
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _miniStat(
                                Icons.visibility_outlined,
                                '${_formatCount(question.viewsCount)} views',
                              ),
                              HS(14),
                              _miniStat(
                                Icons.people_outline_rounded,
                                '${_formatCount(question.totalVotes)} votes',
                              ),
                              HS(14),
                              _miniStat(
                                Icons.chat_bubble_outline_rounded,
                                '${_formatCount(question.commentsCount)} comments',
                              ),
                            ],
                          ),

                          VS(14),

                          // ── Question Text & Source Link ─────────────
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 22,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.cardAlt,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColor.borderFaint),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  question.question,
                                  textAlign: TextAlign.center,
                                  style: AppText.h4.copyWith(height: 1.45),
                                ),
                                if (question.hasBannerLink) ...[
                                  VS(12),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () =>
                                        _openLink(question.bannerLink!),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.primary
                                            .withValues(alpha: 0.08),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.public,
                                            size: 13,
                                            color: AppColor.primary,
                                          ),
                                          HS(5),
                                          Text(
                                            _cleanDomain(question.bannerLink!),
                                            style: AppText.captionSm.copyWith(
                                              color: AppColor.primary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          HS(4),
                                          Icon(
                                            Icons.arrow_outward_rounded,
                                            size: 11,
                                            color: AppColor.primary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          if (question.expiryDate != null)
                            _buildExpiryTime(question.expiryDate!),
                        ],
                      ),
                    ),
                    VS(18),

                    // ── Choice / Action Section ────────────────────────────
                    Obx(() {
                      final currentQ = controller.questions[index];
                      final bool hasAnswered = currentQ.isAnswered;
                      final String? chosenAnswer = currentQ.userAnswer;
                      final bool isYes = chosenAnswer?.toLowerCase() == 'yes';
                      final isDisabled = controller.isSubmitting.value;

                      if (hasAnswered) {
                        // ── User already answered: Show locked choice card & Poll results ─
                        return Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.cardAlt,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isYes
                                      ? AppColor.green.withValues(alpha: 0.35)
                                      : AppColor.red.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: (isYes
                                              ? AppColor.green
                                              : AppColor.red)
                                          .withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      isYes
                                          ? Icons.check_circle_rounded
                                          : Icons.cancel_rounded,
                                      color:
                                          isYes ? AppColor.green : AppColor.red,
                                      size: 20,
                                    ),
                                  ),
                                  HS(12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'YOUR OPINION',
                                        style: AppText.micro.copyWith(
                                          color: AppColor.textGrey,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      VS(2),
                                      Text(
                                        isYes ? 'YES' : 'NO',
                                        style: AppText.body.copyWith(
                                          color: isYes
                                              ? AppColor.green
                                              : AppColor.red,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColor.cardLight,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColor.borderFaint,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.lock_outline_rounded,
                                          size: 12,
                                          color: AppColor.textMuted,
                                        ),
                                        HS(4),
                                        Text(
                                          'Submitted',
                                          style: AppText.captionSm.copyWith(
                                            fontSize: 11,
                                            color: AppColor.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            VS(16),

                            // ── Poll Result Widget (VISIBLE because answered) ─────
                            PollResultWidget(
                              yesCount: currentQ.pollResult?.yesCount ??
                                  currentQ.yesCount,
                              noCount: currentQ.pollResult?.noCount ??
                                  currentQ.noCount,
                              yesPercentage: currentQ.pollResult?.yesPercentage,
                              noPercentage: currentQ.pollResult?.noPercentage,
                              winChoice: currentQ.pollResult?.winChoice,
                            ),
                            VS(16),

                            // ── Navigation Buttons (Back / Next / Finish) ───────
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (controller.currentIndex.value > 0)
                                  TextButton.icon(
                                    onPressed: () =>
                                        controller.previousQuestion(),
                                    icon: Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      size: 16,
                                      color: AppColor.textWhite,
                                    ),
                                    label: Text(
                                      'Back',
                                      style: AppText.captionSm.copyWith(
                                        color: AppColor.textWhite,
                                      ),
                                    ),
                                  )
                                else
                                  const Spacer(),
                                if (controller.currentIndex.value <
                                    controller.questions.length - 1)
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColor.isDark
                                          ? AppColor.white
                                          : AppColor.primary,
                                      foregroundColor: AppColor.isDark
                                          ? AppColor.black
                                          : Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: () => controller.nextQuestion(
                                      isSkipped: true,
                                    ),
                                    icon: Text(
                                      'Next Question',
                                      style: AppText.bodySm.copyWith(
                                        color: AppColor.isDark
                                            ? AppColor.black
                                            : Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    label: Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 14,
                                      color: AppColor.isDark
                                          ? AppColor.black
                                          : Colors.white,
                                    ),
                                  )
                                else
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColor.isDark
                                          ? AppColor.white
                                          : AppColor.primary,
                                      foregroundColor: AppColor.isDark
                                          ? AppColor.black
                                          : Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: () => Get.offNamed('/thank-you'),
                                    child: Text(
                                      'Finish',
                                      style: AppText.bodySm.copyWith(
                                        color: AppColor.isDark
                                            ? AppColor.black
                                            : Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        );
                      }

                      // ── User has NOT answered yet: Show Yes / No buttons & Back / Skip ──
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    minimumSize:
                                        const Size(double.infinity, 52),
                                    backgroundColor: isDisabled
                                        ? AppColor.green.withValues(alpha: 0.4)
                                        : AppColor.green,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: isDisabled
                                      ? null
                                      : () =>
                                          controller.confirmSubmission('Yes'),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline_rounded,
                                        color: AppColor.white.withValues(
                                          alpha: isDisabled ? 0.6 : 1,
                                        ),
                                        size: 22,
                                      ),
                                      HS(6),
                                      Text(
                                        'Yes',
                                        style: AppText.body.copyWith(
                                          color: AppColor.white.withValues(
                                            alpha: isDisabled ? 0.6 : 1,
                                          ),
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              HS(14),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    minimumSize:
                                        const Size(double.infinity, 52),
                                    backgroundColor: isDisabled
                                        ? AppColor.red.withValues(alpha: 0.4)
                                        : AppColor.red,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: isDisabled
                                      ? null
                                      : () =>
                                          controller.confirmSubmission('No'),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.cancel_outlined,
                                        color: AppColor.white.withValues(
                                          alpha: isDisabled ? 0.6 : 1,
                                        ),
                                        size: 22,
                                      ),
                                      HS(6),
                                      Text(
                                        'No',
                                        style: AppText.body.copyWith(
                                          color: AppColor.white.withValues(
                                            alpha: isDisabled ? 0.6 : 1,
                                          ),
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          VS(8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (controller.currentIndex.value > 0)
                                TextButton.icon(
                                  onPressed: controller.isSubmitting.value
                                      ? null
                                      : () => controller.previousQuestion(),
                                  icon: Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 16,
                                    color: AppColor.textWhite,
                                  ),
                                  label: Text(
                                    'Back',
                                    style: AppText.captionSm.copyWith(
                                      color: AppColor.textWhite,
                                    ),
                                  ),
                                )
                              else
                                const Spacer(),
                              if (controller.currentIndex.value <
                                  controller.questions.length - 1)
                                TextButton.icon(
                                  onPressed: controller.isSubmitting.value
                                      ? null
                                      : () => controller.nextQuestion(
                                            isSkipped: true,
                                          ),
                                  icon: Text(
                                    'Skip',
                                    style: AppText.captionSm.copyWith(
                                      color: AppColor.textWhite,
                                    ),
                                  ),
                                  label: Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 16,
                                    color: AppColor.textWhite,
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    alignment: Alignment.centerRight,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    }),
                    VS(20),
                    QuestionCommentsSection(
                      questionId: question.id,
                      questionText: question.question,
                    ),
                    VS(40),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _coinTag({
    required int points,
    required Color color,
    required String icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 18,
            width: 18,
            child: Image.asset(icon, fit: BoxFit.contain),
          ),
          HS(4),
          Text('$points', style: AppText.labelSm.copyWith(color: color)),
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColor.textGrey),
        HS(4),
        Text(
          label,
          style: AppText.captionSm.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }

  Widget _buildExpiryTime(DateTime expiryDate) {
    final diff = expiryDate.toLocal().difference(DateTime.now());
    final String text;
    if (diff.isNegative) {
      text = 'Expired';
    } else if (diff.inDays > 0) {
      text = 'Ends in ${diff.inDays}d ${diff.inHours % 24}h';
    } else if (diff.inHours > 0) {
      text = 'Ends in ${diff.inHours}h ${diff.inMinutes % 60}m';
    } else {
      text = 'Ends in ${diff.inMinutes}m ${diff.inSeconds % 60}s';
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.access_time_rounded, size: 13, color: AppColor.red),
          HS(5),
          Text(
            text,
            style: AppText.captionSm.copyWith(
              color: AppColor.red.withValues(alpha: 0.85),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _openLink(String link) async {
    try {
      final clean = link.trim();
      if (clean.isEmpty) return;
      final uri = Uri.parse(
        clean.startsWith('http://') || clean.startsWith('https://')
            ? clean
            : 'https://$clean',
      );
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error launching url: $e');
    }
  }

  String _cleanDomain(String link) {
    try {
      final clean = link.trim();
      final uri = Uri.parse(
        clean.startsWith('http://') || clean.startsWith('https://')
            ? clean
            : 'https://$clean',
      );
      String host = uri.host;
      if (host.startsWith('www.')) host = host.substring(4);
      return host.isNotEmpty ? host : 'Source Article';
    } catch (_) {
      return 'Source Article';
    }
  }
}
