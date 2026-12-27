import 'dart:convert';
import 'package:flutter/foundation.dart';

class AppLogger {
  static const bool _enabled = kDebugMode;
  static const int _maxPreviewLength = 400;

  /// Log outgoing API Request (compact, no token leak)
  static void logRequest({
    required String method,
    required Uri url,
    Map<String, String>? headers,
    Object? body,
  }) {
    if (!_enabled) return;

    final path = _shortPath(url);
    final hasBody = body != null && body.toString().isNotEmpty;
    if (hasBody) {
      debugPrint('→ $method $path | body: ${_preview(body)}');
    } else {
      debugPrint('→ $method $path');
    }
  }

  /// Log incoming API Response (compact single summary line + trimmed body)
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

    if (isSuccess) {
      debugPrint('$icon $statusCode $method $path$time | ${_preview(body)}');
    } else {
      debugPrint('$icon $statusCode $method $path$time | $body');
    }
  }

  /// Log API Error
  static void logError({
    required String method,
    required Uri url,
    required Object error,
  }) {
    if (!_enabled) return;
    debugPrint('💥 $method ${_shortPath(url)} → $error');
  }

  /// General info log
  static void info(String tag, String message) {
    if (!_enabled) return;
    debugPrint('ℹ️ [$tag] $message');
  }

  /// General warning log
  static void warn(String tag, String message) {
    if (!_enabled) return;
    debugPrint('⚠️ [$tag] $message');
  }

  static String _shortPath(Uri url) {
    final query = url.hasQuery ? '?${url.query}' : '';
    return '${url.path}$query';
  }

  static String _preview(Object? input) {
    if (input == null) return 'null';
    String text;
    try {
      if (input is String) {
        text = jsonEncode(jsonDecode(input));
      } else {
        text = jsonEncode(input);
      }
    } catch (_) {
      text = input.toString();
    }
    text = text.replaceAll('\n', ' ').trim();
    if (text.length > _maxPreviewLength) {
      return '${text.substring(0, _maxPreviewLength)}… (${text.length} chars)';
    }
    return text;
  }
}
