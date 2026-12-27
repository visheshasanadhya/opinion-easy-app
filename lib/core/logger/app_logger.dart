import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

class AppLogger {
  AppLogger._();

  static const _redacted = '***REDACTED***';
  static const _border = '────────────────────────────────────────';
  static final _logger = Logger(
    level: kDebugMode ? Level.debug : Level.off,
    printer: _SimplePrinter(),
    output: _DevOutput(),
  );

  // ── Shortcuts ──────────────────────────────────────────────
  static void showLog(String msg) => info(msg);
  static void info(String msg) => _logger.i('ℹ️ $msg');
  static void success(String msg) => _logger.i('✅ $msg');
  static void warning(String msg) => _logger.w('⚠️ $msg');
  static void error(String msg, {Object? error, StackTrace? stackTrace}) =>
      _logger.e('❌ $msg', error: error, stackTrace: stackTrace);

  // ── API Logging ────────────────────────────────────────────
  static void logRequest({
    required String method,
    required Uri url,
    String? apiName,
    Map<String, String>? headers,
    Object? body,
  }) {
    if (!kDebugMode) return;
    final m = method.toUpperCase();
    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$m] ${apiName ?? "API REQUEST"}')
      ..writeln('├$_border')
      ..writeln('│ Endpoint: ${_endpoint(url)}');

    if (headers != null && headers.isNotEmpty) {
      buf..writeln('│')..writeln('│ Headers:');
      _writeBlock(buf, _pretty(_redact(headers)));
    }
    if (body != null && m != 'GET') {
      buf..writeln('│')..writeln('│ Request Body:');
      _writeBlock(buf, _pretty(_redact(body)));
    }

    buf.write('└$_border');
    _logger.i(buf.toString());
  }

  static void logMultipartRequest({
    required String method,
    required Uri url,
    String? apiName,
    Map<String, String>? headers,
    Map<String, String>? fields,
    List<http.MultipartFile>? files,
  }) {
    if (!kDebugMode) return;
    final m = method.toUpperCase();
    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$m] ${apiName ?? "MULTIPART REQUEST"}')
      ..writeln('├$_border')
      ..writeln('│ Endpoint: ${_endpoint(url)}');

    if (fields != null && fields.isNotEmpty) {
      buf..writeln('│')..writeln('│ Form Fields:');
      (_redact(fields) as Map).forEach((k, v) => buf.writeln('│   $k: $v'));
    }
    if (files != null && files.isNotEmpty) {
      buf..writeln('│')..writeln('│ Multipart Files:');
      for (final f in files) {
        buf
          ..writeln('│   Field: ${f.field}')
          ..writeln('│   Filename: ${f.filename ?? "unknown"}')
          ..writeln('│   Content Type: ${f.contentType}')
          ..writeln('│   Size: ${(f.length / 1024).toStringAsFixed(1)} KB');
      }
    }

    buf.write('└$_border');
    _logger.i(buf.toString());
  }

  static void logResponse({
    required String method,
    required Uri url,
    required int statusCode,
    required String body,
    String? apiName,
  }) {
    if (!kDebugMode) return;
    final ok = statusCode >= 200 && statusCode < 300;
    final title = apiName != null
        ? '$apiName ${ok ? "RESPONSE" : "ERROR"}'
        : (ok ? 'API RESPONSE' : 'API ERROR RESPONSE');
    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [${method.toUpperCase()}] $title')
      ..writeln('├$_border')
      ..writeln('│ Status Code: $statusCode')
      ..writeln('│ Endpoint: ${_endpoint(url)}')
      ..writeln('│')
      ..writeln('│ Response Body:');
    _writeBlock(buf, _pretty(_redact(body)));
    buf.write('└$_border');
    ok ? _logger.i(buf.toString()) : _logger.e(buf.toString());
  }

  static void logError({
    required String method,
    required Uri url,
    required Object error,
    String? apiName,
    int? statusCode,
    String? responseBody,
  }) {
    if (!kDebugMode) return;
    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [${method.toUpperCase()}] ${apiName != null ? "$apiName ERROR" : "API ERROR"}')
      ..writeln('├$_border');
    if (statusCode != null) buf.writeln('│ Status Code: $statusCode');
    buf..writeln('│ Endpoint: ${_endpoint(url)}')..writeln('│ Error: $error');
    if (responseBody != null && responseBody.isNotEmpty) {
      buf..writeln('│')..writeln('│ Error Body:');
      _writeBlock(buf, _pretty(_redact(responseBody)));
    }
    buf.write('└$_border');
    _logger.e(buf.toString());
  }

  // ── Internal ───────────────────────────────────────────────
  static String _endpoint(Uri url) {
    final p = url.path.replaceFirst('/api/customer', '');
    return '${p.isEmpty ? "/" : p}${url.hasQuery ? "?${url.query}" : ""}';
  }

  static bool _isSensitive(String key) {
    final k = key.toLowerCase();
    return k.contains('auth') ||
        k.contains('password') ||
        k.contains('mpin') ||
        k.contains('otp') ||
        k.contains('token') ||
        k.contains('secret');
  }

  static Object? _redact(Object? data) {
    if (data is Map) {
      return data.map((k, v) => MapEntry(k, _isSensitive('$k') ? _redacted : _redact(v)));
    }
    if (data is List) return data.map(_redact).toList();
    if (data is String && (data.trimLeft().startsWith('{') || data.trimLeft().startsWith('['))) {
      try {
        return _redact(jsonDecode(data));
      } catch (_) {}
    }
    return data;
  }

  static String _pretty(Object? data) {
    try {
      final obj = data is String ? jsonDecode(data) : data;
      return const JsonEncoder.withIndent('  ').convert(obj);
    } catch (_) {
      return '$data';
    }
  }

  static void _writeBlock(StringBuffer buf, String text) {
    for (final line in text.split('\n')) {
      buf.writeln('│ $line');
    }
  }
}

class _SimplePrinter extends LogPrinter {
  @override
  List<String> log(LogEvent event) => event.message.toString().split('\n');
}

class _DevOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    if (kDebugMode) dev.log(event.lines.join('\n'), name: 'APP');
  }
}
