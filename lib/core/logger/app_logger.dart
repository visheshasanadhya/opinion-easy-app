import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';

enum LogType { info, success, warning, error }

class AppLogger {
  AppLogger._();

  static const bool _enabled = kDebugMode;
  static const int _maxPrettyLines = 20;
  static const int _compactThreshold = 120;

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
      '$icon ${_time()}  $message',
      name: name,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Outgoing HTTP request
  static void logRequest({
    required String method,
    required Uri url,
    Map<String, String>? headers,
    Object? body,
  }) {
    if (!_enabled) return;

    final header = _topBar('→ $method  ${_shortPath(url)}  ${_time()}');
    final buf = StringBuffer()..writeln(header);
    if (body != null && body.toString().isNotEmpty) {
      for (final line in _formatBody(body, isError: false)) {
        buf.writeln('│ $line');
      }
    }
    buf.write('└${'─' * 52}');

    dev.log(buf.toString(), name: 'API');
  }

  /// Incoming HTTP response
  static void logResponse({
    required String method,
    required Uri url,
    required int statusCode,
    required String body,
    int? durationMs,
  }) {
    if (!_enabled) return;

    final isOk = statusCode >= 200 && statusCode < 300;
    final icon = isOk ? '✅' : '❌';
    final time = durationMs != null ? '  ${durationMs}ms' : '';

    final buf = StringBuffer()
      ..writeln(_topBar('$icon $statusCode  $method ${_shortPath(url)}$time'));

    for (final line in _formatBody(body, isError: !isOk)) {
      buf.writeln('│ $line');
    }
    buf.write('└${'─' * 52}');

    dev.log(buf.toString(), name: 'API');
  }

  /// Network / unexpected HTTP error
  static void logError({
    required String method,
    required Uri url,
    required Object error,
  }) {
    if (!_enabled) return;

    final buf = StringBuffer()
      ..writeln(_topBar('💥 $method  ${_shortPath(url)}  ${_time()}'))
      ..writeln('│ $error')
      ..write('└${'─' * 52}');

    dev.log(buf.toString(), name: 'API', error: error);
  }

  // ── Formatting Helpers ─────────────────────────────────────

  static String _topBar(String title) {
    final total = 53;
    final prefix = '┌─ $title ';
    final fill = total > prefix.length ? total - prefix.length : 3;
    return '$prefix${'─' * fill}';
  }

  static String _shortPath(Uri url) {
    final query = url.hasQuery ? '?${url.query}' : '';
    return '${url.path}$query';
  }

  static String _time() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    String three(int n) => n.toString().padLeft(3, '0');
    return '${two(now.hour)}:${two(now.minute)}:${two(now.second)}.${three(now.millisecond)}';
  }

  static List<String> _formatBody(Object? input, {required bool isError}) {
    if (input == null) return const ['null'];

    dynamic decoded;
    String raw;
    try {
      decoded = input is String ? jsonDecode(input) : input;
      raw = jsonEncode(decoded);
    } catch (_) {
      raw = input.toString();
      return raw.split('\n');
    }

    if (!isError && raw.length <= _compactThreshold) {
      return [raw];
    }

    final pretty = const JsonEncoder.withIndent('  ').convert(decoded);
    final lines = pretty.split('\n');
    if (isError || lines.length <= _maxPrettyLines) {
      return lines;
    }

    final hidden = lines.length - _maxPrettyLines;
    return [
      ...lines.take(_maxPrettyLines),
      '… (+$hidden more lines)',
    ];
  }
}
