import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReferralService {
  static Future<Map<String, dynamic>> fetchReferrals() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final res = await http.get(
      Uri.parse(ApiEndpoints.referrals),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
    );
    return jsonDecode(res.body);
  }
}
