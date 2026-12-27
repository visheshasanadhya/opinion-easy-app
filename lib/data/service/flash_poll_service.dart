import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/core/logger/app_logger.dart';
import 'package:opinion_easy/data/model/flash_poll_model.dart';
import 'package:opinion_easy/data/service/api_client.dart';

class FlashPollService {
  Future<List<FlashPollModel>> fetchFlashPolls() async {
    try {
      final url = Uri.parse(ApiEndpoints.flashPolls);
      final response = await ApiClient.get(url);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded['data'] is List) {
          final List list = decoded['data'];
          return list
              .map((item) =>
                  FlashPollModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }
      return [];
    } catch (e) {
      AppLogger.warning('FlashPollService: Error fetching flash polls: $e');
      return [];
    }
  }
}
