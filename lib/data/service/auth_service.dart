import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/core/logger/app_logger.dart';

class AuthService {
  Future<Map<String, dynamic>> register(
    Map<String, dynamic> requestData,
  ) async {
    final url = Uri.parse(ApiEndpoints.signUp);
    final sw = Stopwatch()..start();
    AppLogger.logRequest(method: 'POST', url: url, body: requestData);

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(requestData),
    );
    sw.stop();
    AppLogger.logResponse(
      method: 'POST',
      url: url,
      statusCode: response.statusCode,
      body: response.body,
      durationMs: sw.elapsedMilliseconds,
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> requestData) async {
    final url = Uri.parse(ApiEndpoints.login);
    final sw = Stopwatch()..start();
    AppLogger.logRequest(method: 'POST', url: url);

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(requestData),
    );
    sw.stop();
    AppLogger.logResponse(
      method: 'POST',
      url: url,
      statusCode: response.statusCode,
      body: response.body,
      durationMs: sw.elapsedMilliseconds,
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> fotgotMpin(
    Map<String, dynamic> requestData,
  ) async {
    final url = Uri.parse(ApiEndpoints.forgotMPIN);
    final sw = Stopwatch()..start();
    AppLogger.logRequest(method: 'POST', url: url);

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(requestData),
    );
    sw.stop();
    AppLogger.logResponse(
      method: 'POST',
      url: url,
      statusCode: response.statusCode,
      body: response.body,
      durationMs: sw.elapsedMilliseconds,
    );
    return jsonDecode(response.body);
  }
}
