import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/service/api_client.dart';
import 'package:opinion_easy/games/scratch_card/model/scratch_card_model.dart';

class ScratchCardService {
  Future<ScratchCardModel> getStatus() async {
    final url = Uri.parse(ApiEndpoints.scratchCard);
    final response = await ApiClient.get(url);

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return ScratchCardModel.fromJson(responseData);
    } else {
      throw Exception('Failed to load Scratch Card status');
    }
  }

  Future<ScratchCardClaimResult> claim() async {
    final url = Uri.parse(ApiEndpoints.scratchCardClaim);
    final response = await ApiClient.post(url);

    final responseData = jsonDecode(response.body);
    return ScratchCardClaimResult.fromJson(responseData);
  }
}
