import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddressService {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  static Future<Map<String, dynamic>> fetchAddresses() async {
    final res = await http.get(
      Uri.parse(ApiEndpoints.addresses),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> createAddress(
      Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse(ApiEndpoints.addresses),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateAddress(
      int id, Map<String, dynamic> payload) async {
    final res = await http.put(
      Uri.parse("${ApiEndpoints.addresses}/$id"),
      headers: await _headers(),
      body: jsonEncode(payload),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> setDefaultAddress(int id) async {
    final res = await http.post(
      Uri.parse("${ApiEndpoints.addresses}/$id/default"),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deleteAddress(int id) async {
    final res = await http.delete(
      Uri.parse("${ApiEndpoints.addresses}/$id"),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }
}
