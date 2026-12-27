import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:opinion_easy/core/logger/app_logger.dart';

class AuthService {
  Future<Map<String, dynamic>> register(
    Map<String, dynamic> requestData,
  ) async {
    final url = Uri.parse(ApiEndpoints.signUp);
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    AppLogger.logRequest(
      method: 'POST',
      url: url,
      apiName: 'Register API',
      headers: headers,
      body: requestData,
    );

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(requestData),
    );
    AppLogger.logResponse(
      method: 'POST',
      url: url,
      apiName: 'Register API',
      statusCode: response.statusCode,
      body: response.body,
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> requestData) async {
    final url = Uri.parse(ApiEndpoints.login);
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    AppLogger.logRequest(
      method: 'POST',
      url: url,
      apiName: 'Login API',
      headers: headers,
      body: requestData,
    );

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(requestData),
    );
    AppLogger.logResponse(
      method: 'POST',
      url: url,
      apiName: 'Login API',
      statusCode: response.statusCode,
      body: response.body,
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> fotgotMpin(
    Map<String, dynamic> requestData,
  ) async {
    final url = Uri.parse(ApiEndpoints.forgotMPIN);
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    AppLogger.logRequest(
      method: 'POST',
      url: url,
      apiName: 'Forgot MPIN API',
      headers: headers,
      body: requestData,
    );

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(requestData),
    );
    AppLogger.logResponse(
      method: 'POST',
      url: url,
      apiName: 'Forgot MPIN API',
      statusCode: response.statusCode,
      body: response.body,
    );
    return jsonDecode(response.body);
  }
}
