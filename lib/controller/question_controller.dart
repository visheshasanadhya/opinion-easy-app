import 'package:opinion_easy/controller/profile_controller.dart';
import 'package:opinion_easy/data/model/question_model.dart';
import 'package:opinion_easy/data/service/comment_service.dart';
import 'package:opinion_easy/data/service/ques_ans_service.dart';
import 'package:opinion_easy/data/service/internet_monitor.dart';
import 'package:opinion_easy/view/home/widgets/confirm_answer_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:opinion_easy/core/admob/admob.dart';

class QuestionController extends GetxController {
  final QuestionService questionService = QuestionService();
  final CommentService commentService = CommentService();
  final PageController pageController = PageController();
  final Set<int> _viewedQuestionIds = {};

  var isLoading = true.obs;
  var questions = <Question>[].obs;
  var currentIndex = 0.obs;
  var isSubmitting = false.obs;
  var answeredQuestionsCount = 0.obs;

  @override
  void onClose() {
    currentIndex.value = 0;
    answeredQuestionsCount.value = 0;
    questions.clear();

    if (pageController.hasClients) pageController.jumpToPage(0);
    pageController.dispose();
    super.onClose();
  }

  // ── Data ───────────────────────────────────────────────────

  Future<void> fetchQuestions(
    String subCategName,
    String subCategId, {
    int? initialQuestionId,
  }) async {
    if (InternetMonitor.isOffline) {
      isLoading(false);
      return;
    }
    try {
      isLoading(true);

      // Reset before loading new set
      currentIndex.value = 0;
      answeredQuestionsCount.value = 0;
      questions.clear();
      if (pageController.hasClients) pageController.jumpToPage(0);

      final data = await questionService.fetchQuestion(subCategId);
      questions.assignAll(data);

      // Jump to the requested question (e.g. from Trending Topics),
      // otherwise jump to the first unanswered question.
      final targetIndex = initialQuestionId != null
          ? questions.indexWhere((q) => q.id == initialQuestionId)
          : questions.indexWhere((q) => !q.isAnswered);
      if (targetIndex > 0) {
        currentIndex.value = targetIndex;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (pageController.hasClients) {
            pageController.jumpToPage(targetIndex);
          }
        });
      }

      if (questions.isNotEmpty) {
        trackQuestionView(questions[currentIndex.value].id);
      }
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return;
      if (e.toString().contains("AUTHENTICATION_REQUIRED") ||
          e.toString().contains("Authentication is required")) {
        return;
      }
      Get.snackbar("Error", "Failed to load questions");
    } finally {
      isLoading(false);
    }
  }

  // ── Confirm dialog ─────────────────────────────────────────

  /// Opens [ConfirmAnswerDialog]. All ad logic lives inside that widget.
  void confirmSubmission(String answer) {
    if (isSubmitting.value) return;

    final question = questions[currentIndex.value];

    ConfirmAnswerDialog.show(
      answer: answer,
      question: question,
      onConfirm: (ans) => submitAnswer(ans),
      onCancel: () {}, // dialog already closed itself
    );
  }

  // ── Navigation ─────────────────────────────────────────────

  bool _shouldShowInterstitial() =>
      answeredQuestionsCount.value % 2 == 0 && answeredQuestionsCount.value > 0;

  void _moveToNextQuestion() {
    if (currentIndex.value < questions.length - 1) {
      currentIndex.value++;
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      trackQuestionView(questions[currentIndex.value].id);
    } else {
      Get.offNamed('/thank-you');
    }
  }

  void nextQuestion({bool isSkipped = false}) {
    // Close dialog if still open (e.g. called via skip)
    if (Get.isDialogOpen ?? false) Get.back();

    if (_shouldShowInterstitial() && !isSkipped) {
      AdService.to.showInterstitial(
        onComplete: _moveToNextQuestion,
      );
    } else {
      _moveToNextQuestion();
    }
  }

  void previousQuestion() {
    if (Get.isDialogOpen ?? false) Get.back();
    if (currentIndex.value > 0) {
      currentIndex.value--;
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // ── Submit ─────────────────────────────────────────────────

  Future<void> trackQuestionView(int questionId) async {
    if (_viewedQuestionIds.contains(questionId) || InternetMonitor.isOffline) {
      return;
    }
    _viewedQuestionIds.add(questionId);
    try {
      final updatedCount = await commentService.incrementView(questionId);
      if (updatedCount != null) {
        final idx = questions.indexWhere((q) => q.id == questionId);
        if (idx != -1) {
          questions[idx] = questions[idx].copyWith(viewsCount: updatedCount);
        }
      }
    } catch (_) {
      // Non-fatal: view tracking must never block question UX
    }
  }

  Future<void> submitAnswer(String answer) async {
    if (isSubmitting.value) return;
    if (InternetMonitor.isOffline) return;

    final currentQuestion = questions[currentIndex.value];
    isSubmitting.value = true;

    try {
      final response = await questionService.submitAnswer(
        currentQuestion.id,
        answer,
      );

      if (response["status"] == "success") {
        answeredQuestionsCount.value++;

        // Extract poll result & user answer from response data
        final pollJson = response['data']?['poll_result'];
        final updatedPoll = pollJson != null && pollJson is Map<String, dynamic>
            ? PollResult.fromJson(pollJson)
            : null;
        final updatedUserAns =
            response['data']?['user_answer']?.toString() ?? answer;

        // Instantly update current question in reactive list so poll_result_widget & user choice render immediately
        questions[currentIndex.value] = currentQuestion.copyWith(
          userAnswer: updatedUserAns,
          pollResult: updatedPoll,
        );

        // Refresh profile to update points and streak
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().fetchProfile();
        }

        final data = response['data'];
        final streakBonus = data?['streak_bonus'] ?? 0;
        final streakCount = data?['answer_streak'] ?? 0;

        if (streakBonus is int && streakBonus > 0) {
          Get.snackbar(
            "🔥 Streak Bonus!",
            "You earned +$streakBonus bonus points for reaching a $streakCount-day streak!",
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFFFF5500),
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        } else {
          Get.snackbar(
            "Success",
            response["message"] ?? "Answer submitted!",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.withValues(alpha: 0.8),
            colorText: Colors.white,
            duration: const Duration(milliseconds: 1500),
          );
        }

        // Allow user 1.8 seconds to see their choice & updated poll results before auto-advancing
        await Future.delayed(const Duration(milliseconds: 1800));
        nextQuestion();
      } else {
        Get.snackbar("Oops", response['message'] ?? "Failed to submit answer");
      }
    } catch (e) {
      if (InternetMonitor.isNetworkError(e)) return;
      if (e.toString().contains("AUTHENTICATION_REQUIRED") ||
          e.toString().contains("Authentication is required")) {
        return;
      }
      Get.snackbar("Error", e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }
}
