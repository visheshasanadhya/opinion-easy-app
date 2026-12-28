import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/games/daily_reward/model/daily_reward_model.dart';
import 'package:opinion_easy/data/service/api_client.dart';

class DailyRewardService {
  Future<DailyRewardModel> getStatus() async {
    final url = Uri.parse(ApiEndpoints.dailyReward);
    final response = await ApiClient.get(url);

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return DailyRewardModel.fromJson(responseData);
    } else {
      throw Exception('Failed to fetch daily reward status');
    }
  }

  Future<DailyRewardModel> claim() async {
    final url = Uri.parse(ApiEndpoints.dailyRewardClaim);
    final response = await ApiClient.post(url);

    final responseData = jsonDecode(response.body);
    return DailyRewardModel.fromJson(responseData);
  }
}
