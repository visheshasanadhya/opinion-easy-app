import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

enum LogType { info, success, warning, error }

class AppLogger {
  AppLogger._();

  static const bool _enabled = kDebugMode;
  static const int _maxSummaryChars = 96;
  static const String _apiPrefix = '/api/customer';

  static void showLog(String text) => log(text);

  static void info(String message, {String tag = 'INFO'}) =>
      log(message, type: LogType.info, name: tag);

  static void success(String message, {String tag = 'OK'}) =>
      log(message, type: LogType.success, name: tag);

  static void warning(String message, {String tag = 'WARN'}) =>
      log(message, type: LogType.warning, name: tag);

  static void error(
    String message, {
    String tag = 'ERR',
    Object? error,
    StackTrace? stackTrace,
  }) =>
      log(
        message,
        type: LogType.error,
        name: tag,
        error: error,
        stackTrace: stackTrace,
      );

  static void log(
    String message, {
    LogType type = LogType.info,
    String name = 'APP',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;

    final icon = switch (type) {
      LogType.success => '✅',
      LogType.warning => '⚠️',
      LogType.error => '❌',
      LogType.info => 'ℹ️',
    };

    dev.log(
      '${_time()}  $icon  $message',
      name: name,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Outgoing HTTP request — single clean line
  static void logRequest({
    required String method,
    required Uri url,
    Map<String, String>? headers,
    Object? body,
  }) {
    if (!_enabled) return;

    final m = method.padRight(6);
    final path = _shortPath(url);
    final payload = body != null && body.toString().isNotEmpty
        ? '  ${_summary(body)}'
        : '';

    dev.log('${_time()}  → $m $path$payload', name: 'API');
  }

  /// Incoming HTTP response — 1 clean line for 2xx, full pretty block for errors
  static void logResponse({
    required String method,
    required Uri url,
    required int statusCode,
    required String body,
    int? durationMs,
  }) {
    if (!_enabled) return;

    final isOk = statusCode >= 200 && statusCode < 300;
    final m = method.padRight(6);
    final path = _shortPath(url).padRight(28);
    final ms = durationMs != null ? '${durationMs}ms'.padLeft(5) : '    -';

    if (isOk) {
      dev.log(
        '${_time()}  ✅ $statusCode  $m $path  $ms  ${_summary(body)}',
        name: 'API',
      );
      return;
    }

    final buf = StringBuffer()
      ..writeln('${_time()}  ❌ $statusCode  $m ${_shortPath(url)}  $ms')
      ..writeln(_prettyJson(body));
    dev.log(buf.toString().trimRight(), name: 'API');
  }

  /// Network / unexpected HTTP error
  static void logError({
    required String method,
    required Uri url,
    required Object error,
  }) {
    if (!_enabled) return;
    dev.log(
      '${_time()}  💥 ERR  ${method.padRight(6)} ${_shortPath(url)}  =>  $error',
      name: 'API',
      error: error,
    );
  }

  // ── Helpers ────────────────────────────────────────────────

  static String _shortPath(Uri url) {
    final p = url.path.startsWith(_apiPrefix)
        ? url.path.substring(_apiPrefix.length)
        : url.path;
    final path = p.isEmpty ? '/' : p;
    return url.hasQuery ? '$path?${url.query}' : path;
  }

  static String _time() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(n.hour)}:${two(n.minute)}:${two(n.second)}';
  }

  static String _summary(Object? input) {
    if (input == null) return '';
    String text;
    try {
      final decoded = input is String ? jsonDecode(input) : input;
      text = jsonEncode(decoded);
    } catch (_) {
      text = input.toString();
    }
    text = text.replaceAll('\n', ' ').trim();
    if (text.length > _maxSummaryChars) {
      return '${text.substring(0, _maxSummaryChars)}…';
    }
    return text;
  }

  static String _prettyJson(String input) {
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(input));
    } catch (_) {
      return input;
    }
  }
}
