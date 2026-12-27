import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:opinion_easy/core/api_contstant/api_constant.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleAuthService {
  static final GoogleSignIn googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId:
        '425686908732-88sqdi67oeea9pgi41evpmm8k298fp6g.apps.googleusercontent.com',
  );

  /// Step 1: Flutter triggers Google Sign-In popup → gets account
  static Future<Map<String, String>?> getGoogleTokens() async {
    try {
      debugPrint("🚀 [GoogleAuthService] Initiating Google Sign-In...");
      await googleSignIn.signOut(); // Always show account picker
      final account = await googleSignIn.signIn();
      if (account == null) {
        debugPrint(
            "⚠️ [GoogleAuthService] User cancelled Google account picker");
        return null;
      }

      debugPrint("✅ [GoogleAuthService] Account picked: ${account.email}");
      final auth = await account.authentication;
      final idToken = auth.idToken;
      final accessToken = auth.accessToken;

      debugPrint(
          "🔑 [GoogleAuthService] idToken received: ${idToken != null ? 'YES (${idToken.substring(0, 15)}...)' : 'NULL'}");
      debugPrint(
          "🔑 [GoogleAuthService] accessToken received: ${accessToken != null ? 'YES' : 'NULL'}");

      if (idToken == null) {
        throw Exception(
            "Google did not return an idToken. Please ensure the Web Client ID is configured correctly.");
      }

      return {
        'id_token': idToken,
        'access_token': accessToken ?? '',
        'email': account.email,
        'name': account.displayName ?? '',
        'photo': account.photoUrl ?? '',
      };
    } catch (e, stack) {
      debugPrint("❌ [GoogleAuthService] getGoogleTokens exception: $e");
      debugPrint("❌ [GoogleAuthService] StackTrace: $stack");
      rethrow;
    }
  }

  /// Step 2: Flutter → Laravel: Send idToken to backend
  static Future<Map<String, dynamic>> sendTokenToBackend(
    String idToken,
    String accessToken, {
    String? referralCode,
  }) async {
    final url = Uri.parse(ApiEndpoints.googleLogin);
    debugPrint("🌐 [GoogleAuthService] Sending token to backend: $url");

    final Map<String, dynamic> body = {
      'id_token': idToken,
      'access_token': accessToken,
    };
    if (referralCode != null && referralCode.isNotEmpty) {
      body['referral_code'] = referralCode;
    }

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    );
    debugPrint(
        "🌐 [GoogleAuthService] Response status: ${response.statusCode}");
    debugPrint("🌐 [GoogleAuthService] Response body: ${response.body}");
    return jsonDecode(response.body);
  }

  /// Link Google account to an existing authenticated user
  static Future<Map<String, dynamic>> linkGoogleToBackend(
      String idToken) async {
    final url = Uri.parse("${ApiEndpoints.baseUrl}/google-link");
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    debugPrint(
        "🌐 [GoogleAuthService] Linking Google account to backend: $url");
    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
      body: jsonEncode({'id_token': idToken}),
    );
    debugPrint(
        "🌐 [GoogleAuthService] Link response status: ${response.statusCode}");
    debugPrint("🌐 [GoogleAuthService] Link response body: ${response.body}");
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> unlinkGoogleFromBackend(
      String mpin) async {
    final url = Uri.parse("${ApiEndpoints.baseUrl}/google-unlink");
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
      body: jsonEncode({'mpin': mpin}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> changeMpin(
      String currentMpin, String newMpin) async {
    final url = Uri.parse("${ApiEndpoints.baseUrl}/change-mpin");
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        'current_mpin': currentMpin,
        'new_mpin': newMpin,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<void> signOut() async {
    await googleSignIn.signOut();
  }
}
