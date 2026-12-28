import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/model/trending_topic_model.dart';
import 'package:opinion_easy/data/service/api_client.dart';

class TrendingTopicService {
  Future<List<TrendingTopicModel>> fetchTrendingTopics({
    int? categoryId,
    String? search,
  }) async {
    try {
      final params = <String, String>{};
      if (categoryId != null) params['category_id'] = categoryId.toString();
      if (search != null && search.trim().isNotEmpty) {
        params['search'] = search.trim();
      }
      final uri = Uri.parse(ApiEndpoints.trendingTopics).replace(
        queryParameters: params.isEmpty ? null : params,
      );

      final res = await ApiClient.get(uri, apiName: 'Fetch Trending Topics API');
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map && decoded['data'] is List) {
          return (decoded['data'] as List)
              .whereType<Map<String, dynamic>>()
              .map(TrendingTopicModel.fromJson)
              .toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
