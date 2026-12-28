import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/model/points_model.dart';
import 'api_client.dart';

class PointsService {
  Future<PointsModel?> fetchPoints() async {
    final url = Uri.parse(ApiEndpoints.points);
    final response = await ApiClient.get(url, apiName: 'Fetch Points API');
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic> && decoded['status'] == true) {
      return PointsModel.fromJson(decoded);
    }
    return null;
  }
}
