import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/model/flash_poll_model.dart';
import 'package:opinion_easy/data/service/api_client.dart';

class FlashPollService {
  Future<List<FlashPollModel>> fetchFlashPolls() async {
    try {
      final url = Uri.parse(ApiEndpoints.flashPolls);
      debugPrint("🌐 [FlashPollService] GET: $url");
      final response = await ApiClient.get(url);

      debugPrint("📥 [FlashPollService] StatusCode: ${response.statusCode}");
      dev.log(response.body, name: 'FlashPollService.response');
      debugPrint("📥 [FlashPollService] Response: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded['data'] is List) {
          final List list = decoded['data'];
          return list.map((item) => FlashPollModel.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching flash polls: $e");
      return [];
    }
  }
}
