import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/service/api_client.dart';
import 'package:opinion_easy/games/free_bonus/model/free_bonus_model.dart';

class FreeBonusService {
  Future<FreeBonusModel> getStatus() async {
    final url = Uri.parse(ApiEndpoints.freeBonus);
    final response = await ApiClient.get(url);

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return FreeBonusModel.fromJson(responseData);
    } else {
      throw Exception('Failed to load free bonus status');
    }
  }

  Future<FreeBonusClaimResult> claim() async {
    final url = Uri.parse(ApiEndpoints.freeBonusClaim);
    final response = await ApiClient.post(url);

    final responseData = jsonDecode(response.body);
    return FreeBonusClaimResult.fromJson(responseData);
  }
}
