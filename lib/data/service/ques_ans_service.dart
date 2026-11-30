import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/model/question_model.dart';
import 'api_client.dart';

class QuestionService {
  Future<List<Question>> fetchQuestion(
    String subCategId, {
    int start = ApiEndpoints.startPagination,
    int limit = ApiEndpoints.limitPagination,
  }) async {
    final url = Uri.parse(
      "${ApiEndpoints.questions}/$subCategId?start=$start&limit=$limit",
    );
    debugPrint("🌐 [QuestionService] GET: $url (subCategId: $subCategId)");
    var response = await ApiClient.get(url);

    debugPrint("📥 [QuestionService] StatusCode: ${response.statusCode}");
    dev.log(response.body, name: 'QuestionService.fetchQuestion.response');
    debugPrint("📥 [QuestionService] Response: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final questionResponse = QuestionModel.fromJson(data);
      return questionResponse.questions;
    } else {
      throw Exception("Failed to load questions");
    }
  }

  Future<Map<String, dynamic>> submitAnswer(
    int questionId,
    String answerStatus,
  ) async {
    final url = Uri.parse(ApiEndpoints.answer);
    final payload = {"question_id": questionId, "answer": answerStatus};
    debugPrint("🌐 [QuestionService] POST: $url Payload: $payload");
    var response = await ApiClient.post(
      url,
      body: jsonEncode(payload),
    );

    debugPrint("📥 [QuestionService] POST StatusCode: ${response.statusCode}");
    dev.log(response.body, name: 'QuestionService.submitAnswer.response');
    debugPrint("📥 [QuestionService] POST Response: ${response.body}");

    return jsonDecode(response.body);
  }
}
