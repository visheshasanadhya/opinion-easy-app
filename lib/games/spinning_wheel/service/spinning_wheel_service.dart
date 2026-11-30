import 'dart:convert';
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/data/service/api_client.dart';
import 'package:opinion_easy/games/spinning_wheel/model/spinning_wheel_model.dart';

class SpinningWheelService {
  Future<SpinWheelModel> fetchWheelData() async {
    final url = Uri.parse(ApiEndpoints.spinWheel);
    final response = await ApiClient.get(url);

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return SpinWheelModel.fromJson(responseData);
    } else {
      throw Exception('Failed to load spin wheel data');
    }
  }

  Future<SpinResultModel> spin() async {
    final url = Uri.parse(ApiEndpoints.spinWheelAction);
    final response = await ApiClient.post(url);

    final responseData = jsonDecode(response.body);
    return SpinResultModel.fromJson(responseData);
  }
}
