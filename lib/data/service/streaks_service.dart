import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/model/streaks_model.dart';
import 'api_client.dart';

class StreaksService {
  Future<StreaksModel?> fetchStreaks() async {
    final url = Uri.parse(ApiEndpoints.streaks);
    final response = await ApiClient.get(url, apiName: 'Fetch Streaks API');
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic> && decoded['status'] == true) {
      return StreaksModel.fromJson(decoded);
    }
    return null;
  }
}
