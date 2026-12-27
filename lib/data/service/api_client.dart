import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:opinion_easy/core/logger/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_error_handler.dart';
import 'internet_monitor.dart';

class ApiClient {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> getHeaders({
    Map<String, String>? extraHeaders,
  }) async {
    final token = await getToken();
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
      if (extraHeaders != null) ...extraHeaders,
    };
  }

  static final Map<String, Future<http.Response>> _inFlightGets = {};

  static Future<http.Response> get(
    Uri url, {
    String? apiName,
    Map<String, String>? headers,
    bool checkAuth = true,
  }) {
    if (InternetMonitor.isOffline) {
      AppLogger.warning('Suppressed GET $url (offline)');
      return Future.error(const SocketException("Network is unreachable"));
    }

    final key = url.toString();
    final existing = _inFlightGets[key];
    if (existing != null) return existing;

    final future = _executeGet(url, apiName: apiName, headers: headers, checkAuth: checkAuth);
    _inFlightGets[key] = future;
    return future.whenComplete(() => _inFlightGets.remove(key));
  }

  static Future<http.Response> _executeGet(
    Uri url, {
    String? apiName,
    Map<String, String>? headers,
    bool checkAuth = true,
  }) async {
    try {
      final finalHeaders = await getHeaders(extraHeaders: headers);
      AppLogger.logRequest(method: "GET", url: url, apiName: apiName, headers: finalHeaders);

      final response = await http.get(url, headers: finalHeaders);

      AppLogger.logResponse(
        method: "GET",
        url: url,
        apiName: apiName,
        statusCode: response.statusCode,
        body: response.body,
      );

      if (checkAuth && AuthErrorHandler.checkAuthError(response)) {
        throw AuthException(response.body);
      }
      return response;
    } catch (e) {
      if (e is! AuthException) {
        AppLogger.logError(method: "GET", url: url, apiName: apiName, error: e);
      }
      if (InternetMonitor.isNetworkError(e)) {
        InternetMonitor.showOfflineDialog();
      }
      rethrow;
    }
  }

  static Future<http.Response> getPublic(
    Uri url, {
    String? apiName,
    Map<String, String>? headers,
  }) async {
    if (InternetMonitor.isOffline) {
      AppLogger.warning('Suppressed GET $url (offline)');
      throw const SocketException("Network is unreachable");
    }
    try {
      final publicHeaders = {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (headers != null) ...headers,
      };
      AppLogger.logRequest(method: "GET", url: url, apiName: apiName, headers: publicHeaders);

      final response = await http.get(url, headers: publicHeaders);

      AppLogger.logResponse(
        method: "GET",
        url: url,
        apiName: apiName,
        statusCode: response.statusCode,
        body: response.body,
      );

      return response;
    } catch (e) {
      AppLogger.logError(method: "GET", url: url, apiName: apiName, error: e);
      if (InternetMonitor.isNetworkError(e)) {
        InternetMonitor.showOfflineDialog();
      }
      rethrow;
    }
  }

  static Future<http.Response> post(
    Uri url, {
    String? apiName,
    Map<String, String>? headers,
    Object? body,
  }) async {
    if (InternetMonitor.isOffline) {
      AppLogger.warning('Suppressed POST $url (offline)');
      throw const SocketException("Network is unreachable");
    }
    try {
      final finalHeaders = await getHeaders(extraHeaders: headers);
      AppLogger.logRequest(method: "POST", url: url, apiName: apiName, headers: finalHeaders, body: body);

      final response = await http.post(url, headers: finalHeaders, body: body);

      AppLogger.logResponse(
        method: "POST",
        url: url,
        apiName: apiName,
        statusCode: response.statusCode,
        body: response.body,
      );

      if (AuthErrorHandler.checkAuthError(response)) {
        throw AuthException(response.body);
      }
      return response;
    } catch (e) {
      if (e is! AuthException) {
        AppLogger.logError(method: "POST", url: url, apiName: apiName, error: e);
      }
      if (InternetMonitor.isNetworkError(e)) {
        InternetMonitor.showOfflineDialog();
      }
      rethrow;
    }
  }

  static Future<http.Response> put(
    Uri url, {
    String? apiName,
    Map<String, String>? headers,
    Object? body,
  }) async {
    if (InternetMonitor.isOffline) {
      AppLogger.warning('Suppressed PUT $url (offline)');
      throw const SocketException("Network is unreachable");
    }
    try {
      final finalHeaders = await getHeaders(extraHeaders: headers);
      AppLogger.logRequest(method: "PUT", url: url, apiName: apiName, headers: finalHeaders, body: body);

      final response = await http.put(url, headers: finalHeaders, body: body);

      AppLogger.logResponse(
        method: "PUT",
        url: url,
        apiName: apiName,
        statusCode: response.statusCode,
        body: response.body,
      );

      if (AuthErrorHandler.checkAuthError(response)) {
        throw AuthException(response.body);
      }
      return response;
    } catch (e) {
      if (e is! AuthException) {
        AppLogger.logError(method: "PUT", url: url, apiName: apiName, error: e);
      }
      if (InternetMonitor.isNetworkError(e)) {
        InternetMonitor.showOfflineDialog();
      }
      rethrow;
    }
  }

  static Future<http.Response> patch(
    Uri url, {
    String? apiName,
    Map<String, String>? headers,
    Object? body,
  }) async {
    if (InternetMonitor.isOffline) {
      AppLogger.warning('Suppressed PATCH $url (offline)');
      throw const SocketException("Network is unreachable");
    }
    try {
      final finalHeaders = await getHeaders(extraHeaders: headers);
      AppLogger.logRequest(method: "PATCH", url: url, apiName: apiName, headers: finalHeaders, body: body);

      final response = await http.patch(url, headers: finalHeaders, body: body);

      AppLogger.logResponse(
        method: "PATCH",
        url: url,
        apiName: apiName,
        statusCode: response.statusCode,
        body: response.body,
      );

      if (AuthErrorHandler.checkAuthError(response)) {
        throw AuthException(response.body);
      }
      return response;
    } catch (e) {
      if (e is! AuthException) {
        AppLogger.logError(method: "PATCH", url: url, apiName: apiName, error: e);
      }
      if (InternetMonitor.isNetworkError(e)) {
        InternetMonitor.showOfflineDialog();
      }
      rethrow;
    }
  }

  static Future<http.Response> delete(
    Uri url, {
    String? apiName,
    Map<String, String>? headers,
    Object? body,
  }) async {
    if (InternetMonitor.isOffline) {
      AppLogger.warning('Suppressed DELETE $url (offline)');
      throw const SocketException("Network is unreachable");
    }
    try {
      final finalHeaders = await getHeaders(extraHeaders: headers);
      AppLogger.logRequest(method: "DELETE", url: url, apiName: apiName, headers: finalHeaders, body: body);

      final response = await http.delete(url, headers: finalHeaders, body: body);

      AppLogger.logResponse(
        method: "DELETE",
        url: url,
        apiName: apiName,
        statusCode: response.statusCode,
        body: response.body,
      );

      if (AuthErrorHandler.checkAuthError(response)) {
        throw AuthException(response.body);
      }
      return response;
    } catch (e) {
      if (e is! AuthException) {
        AppLogger.logError(method: "DELETE", url: url, apiName: apiName, error: e);
      }
      if (InternetMonitor.isNetworkError(e)) {
        InternetMonitor.showOfflineDialog();
      }
      rethrow;
    }
  }

  static Future<http.Response> sendMultipart(
    http.MultipartRequest request, {
    String? apiName,
    bool checkAuth = true,
  }) async {
    if (InternetMonitor.isOffline) {
      AppLogger.warning('Suppressed ${request.method} ${request.url} (offline)');
      throw const SocketException("Network is unreachable");
    }
    try {
      AppLogger.logMultipartRequest(
        method: request.method,
        url: request.url,
        apiName: apiName,
        headers: request.headers,
        fields: request.fields,
        files: request.files,
      );

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      AppLogger.logResponse(
        method: request.method,
        url: request.url,
        apiName: apiName,
        statusCode: response.statusCode,
        body: response.body,
      );

      if (checkAuth && AuthErrorHandler.checkAuthError(response)) {
        throw AuthException(response.body);
      }
      return response;
    } catch (e) {
      if (e is! AuthException) {
        AppLogger.logError(
          method: request.method,
          url: request.url,
          apiName: apiName,
          error: e,
        );
      }
      if (InternetMonitor.isNetworkError(e)) {
        InternetMonitor.showOfflineDialog();
      }
      rethrow;
    }
  }
}
