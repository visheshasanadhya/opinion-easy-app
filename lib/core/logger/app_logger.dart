import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

enum LogType { info, success, warning, error }

class AppLogger {
  AppLogger._();

  static const bool _enabled = kDebugMode;

  static void showLog(String text) => log(text);

  static void log(
    String message, {
    LogType type = LogType.info,
    String name = 'AppLogger',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;

    final String prefix = switch (type) {
      LogType.success => '✅ SUCCESS',
      LogType.warning => '⚠️ WARNING',
      LogType.error => '❌ ERROR',
      LogType.info => 'ℹ️ INFO',
    };

    dev.log(
      '$prefix => $message',
      name: name,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void info(String message) => log(message, type: LogType.info);

  static void success(String message) => log(message, type: LogType.success);

  static void warning(String message) => log(message, type: LogType.warning);

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      type: LogType.error,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log outgoing API Request cleanly via dart:developer (no I/flutter prefix)
  static void logRequest({
    required String method,
    required Uri url,
    Map<String, String>? headers,
    Object? body,
  }) {
    if (!_enabled) return;

    final path = _shortPath(url);
    final payload = body != null ? ' | Body: ${_compactJson(body)}' : '';
    dev.log('→ $method $path$payload', name: 'API');
  }

  /// Log incoming API Response cleanly via dart:developer
  static void logResponse({
    required String method,
    required Uri url,
    required int statusCode,
    required String body,
    int? durationMs,
  }) {
    if (!_enabled) return;

    final isSuccess = statusCode >= 200 && statusCode < 300;
    final icon = isSuccess ? '✅' : '❌';
    final path = _shortPath(url);
    final time = durationMs != null ? ' (${durationMs}ms)' : '';

    dev.log(
      '$icon $statusCode $method $path$time => ${_compactJson(body)}',
      name: 'API',
    );
  }

  /// Log API Error cleanly via dart:developer
  static void logError({
    required String method,
    required Uri url,
    required Object error,
  }) {
    if (!_enabled) return;
    dev.log(
      '💥 $method ${_shortPath(url)} => $error',
      name: 'API',
      error: error,
    );
  }

  static String _shortPath(Uri url) {
    final query = url.hasQuery ? '?${url.query}' : '';
    return '${url.path}$query';
  }

  static String _compactJson(Object? input) {
    if (input == null) return 'null';
    try {
      if (input is String) {
        return jsonEncode(jsonDecode(input));
      }
      return jsonEncode(input);
    } catch (_) {
      return input.toString();
    }
  }
}
