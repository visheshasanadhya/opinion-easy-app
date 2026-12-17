import 'dart:convert';
import 'package:flutter/foundation.dart';

class AppLogger {
  static const bool _enabled = kDebugMode;

  /// Log outgoing API Request
  static void logRequest({
    required String method,
    required Uri url,
    Map<String, String>? headers,
    Object? body,
  }) {
    if (!_enabled) return;

    final StringBuffer buffer = StringBuffer();
    buffer
        .writeln("🚀 ─── API REQUEST ───────────────────────────────────────");
    buffer.writeln("➡️ Method : $method");
    buffer.writeln("➡️ URL    : $url");

    if (headers != null && headers.isNotEmpty) {
      buffer.writeln("➡️ Headers: ${jsonEncode(headers)}");
    }

    if (body != null) {
      buffer.writeln("➡️ Body   : ${_prettyJson(body)}");
    }
    buffer
        .writeln("──────────────────────────────────────────────────────────");

    debugPrint(buffer.toString());
  }

  /// Log incoming API Response
  static void logResponse({
    required String method,
    required Uri url,
    required int statusCode,
    required String body,
    int? durationMs,
  }) {
    if (!_enabled) return;

    final bool isSuccess = statusCode >= 200 && statusCode < 300;
    final String icon = isSuccess ? "✅" : "❌";

    final StringBuffer buffer = StringBuffer();
    buffer.writeln(
        "$icon ─── API RESPONSE [$statusCode] ────────────────────────────────");
    buffer.writeln("⬅️ Method   : $method");
    buffer.writeln("⬅️ URL      : $url");

    if (durationMs != null) {
      buffer.writeln("⏱️ Duration : ${durationMs}ms");
    }

    buffer.writeln("⬅️ Response : ${_prettyJson(body)}");
    buffer
        .writeln("──────────────────────────────────────────────────────────");

    debugPrint(buffer.toString());
  }

  /// Log API Error
  static void logError({
    required String method,
    required Uri url,
    required Object error,
  }) {
    if (!_enabled) return;

    final StringBuffer buffer = StringBuffer();
    buffer
        .writeln("💥 ─── API ERROR ──────────────────────────────────────────");
    buffer.writeln("❌ Method : $method");
    buffer.writeln("❌ URL    : $url");
    buffer.writeln("❌ Error  : $error");
    buffer
        .writeln("──────────────────────────────────────────────────────────");

    debugPrint(buffer.toString());
  }

  static String _prettyJson(Object? input) {
    if (input == null) return "null";
    try {
      if (input is String) {
        final decoded = jsonDecode(input);
        return const JsonEncoder.withIndent('  ').convert(decoded);
      }
      return const JsonEncoder.withIndent('  ').convert(input);
    } catch (_) {
      return input.toString();
    }
  }
}
