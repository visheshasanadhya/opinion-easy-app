import 'dart:io';
import 'package:get/get.dart';
import 'package:opinion_easy/data/model/comment_model.dart';
import 'package:opinion_easy/data/service/comment_service.dart';

class CommentController extends GetxController {
  final CommentService _service = CommentService();

  final isLoading = false.obs;
  final isPosting = false.obs;
  final sortBy = 'top'.obs; // top | newest | oldest | most_liked
  final totalComments = 0.obs;
  final comments = <QuestionComment>[].obs;
  final expandedCommentIds = <int>{}.obs;

  int? _activeQuestionId;
  int? get activeQuestionId => _activeQuestionId;

  Future<void> loadComments(int questionId, {String? sort}) async {
    _activeQuestionId = questionId;
    if (sort != null) sortBy.value = sort;
    try {
      isLoading.value = true;
      final res =
          await _service.fetchComments(questionId, sort: sortBy.value);
      if (res['status'] == true) {
        totalComments.value = (res['total_comments'] as num?)?.toInt() ?? 0;
        final list = (res['comments'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(QuestionComment.fromJson)
            .toList();
        comments.assignAll(list);
      }
    } catch (_) {
      // keep previous list on transient failure
    } finally {
      isLoading.value = false;
    }
  }

  void changeSort(String sort) {
    if (_activeQuestionId == null || sortBy.value == sort) return;
    loadComments(_activeQuestionId!, sort: sort);
  }

  void toggleReplies(int commentId) {
    if (expandedCommentIds.contains(commentId)) {
      expandedCommentIds.remove(commentId);
    } else {
      expandedCommentIds.add(commentId);
    }
  }

  Future<bool> postComment({
    required int questionId,
    required String body,
    int? parentId,
    File? imageFile,
  }) async {
    final text = body.trim();
    if (text.isEmpty) return false;
    try {
      isPosting.value = true;
      final res = await _service.postComment(
        questionId: questionId,
        body: text,
        parentId: parentId,
        imageFile: imageFile,
      );
      if (res['status'] == true) {
        if (parentId != null) expandedCommentIds.add(parentId);
        await loadComments(questionId);
        return true;
      }
      Get.snackbar('Failed', res['message']?.toString() ?? 'Could not post',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Please login to comment',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isPosting.value = false;
    }
  }

  Future<bool> editComment(int commentId, String newBody) async {
    final text = newBody.trim();
    if (text.isEmpty) return false;
    try {
      final res = await _service.editComment(commentId, text);
      if (res['status'] == true) {
        if (_activeQuestionId != null) await loadComments(_activeQuestionId!);
        Get.snackbar('Updated', 'Comment updated',
            snackPosition: SnackPosition.BOTTOM);
        return true;
      }
      Get.snackbar('Failed', res['message']?.toString() ?? 'Could not update',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Could not update comment',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  Future<void> deleteComment(int commentId) async {
    try {
      final res = await _service.deleteComment(commentId);
      if (res['status'] == true) {
        if (_activeQuestionId != null) await loadComments(_activeQuestionId!);
        Get.snackbar('Deleted', 'Comment deleted',
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('Failed', res['message']?.toString() ?? 'Could not delete',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not delete comment',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> voteComment(int commentId, int vote) async {
    try {
      final res = await _service.voteComment(commentId, vote);
      if (res['status'] == true) {
        final newVote = (res['user_vote'] as num?)?.toInt() ?? 0;
        final up = (res['upvotes_count'] as num?)?.toInt() ?? 0;
        final down = (res['downvotes_count'] as num?)?.toInt() ?? 0;
        final score = (res['score'] as num?)?.toInt() ?? (up - down);
        comments.assignAll(
          _updateCommentTree(comments, commentId, (c) {
            return c.copyWith(
              userVote: newVote,
              upvotesCount: up,
              downvotesCount: down,
              score: score,
            );
          }),
        );
      }
    } catch (_) {
      Get.snackbar('Login Required', 'Please login to vote on comments',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> reportComment(int commentId, String reason) async {
    try {
      final res = await _service.reportComment(commentId, reason: reason);
      Get.snackbar(
        res['status'] == true ? 'Reported' : 'Failed',
        res['message']?.toString() ?? 'Done',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar('Error', 'Could not report comment',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  List<QuestionComment> _updateCommentTree(
    List<QuestionComment> list,
    int targetId,
    QuestionComment Function(QuestionComment) updater,
  ) {
    return list.map((c) {
      if (c.id == targetId) return updater(c);
      if (c.replies.isNotEmpty) {
        return c.copyWith(
          replies: _updateCommentTree(c.replies, targetId, updater),
        );
      }
      return c;
    }).toList();
  }
}
