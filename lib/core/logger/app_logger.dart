import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

class LogTag {
  LogTag._();

  static const app = 'APP';
  static const auth = 'AUTH';
  static const home = 'HOME';
  static const fcm = 'FCM';
  static const firebase = 'FIREBASE';
  static const network = 'NETWORK';
  static const notification = 'NOTIFICATION';
  static const poll = 'POLL';
  static const profile = 'PROFILE';

  static String fromUrl(Uri url) {
    final p = url.path.toLowerCase();
    if (p.contains('login') || p.contains('signup') || p.contains('mpin') || p.contains('google')) return auth;
    if (p.contains('fcm')) return fcm;
    if (p.contains('notification')) return notification;
    if (p.contains('poll') || p.contains('question') || p.contains('answer')) return poll;
    if (p.contains('profile') || p.contains('address') || p.contains('points') || p.contains('streak') || p.contains('referral')) return profile;
    if (p.contains('categor') || p.contains('banner') || p.contains('reward') || p.contains('game') || p.contains('leader')) return home;
    return network;
  }
}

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
  static void info(String msg, {String tag = LogTag.app}) => _logger.i('[$tag] $msg');
  static void success(String msg, {String tag = LogTag.app}) => _logger.i('[$tag] ✅ $msg');
  static void warning(String msg, {String tag = LogTag.app}) => _logger.w('[$tag] ⚠️ $msg');
  static void error(String msg, {String tag = LogTag.app, Object? error, StackTrace? stackTrace}) =>
      _logger.e('[$tag] ❌ $msg', error: error, stackTrace: stackTrace);

  // ── API Logging ────────────────────────────────────────────
  static void logRequest({
    required String method,
    required Uri url,
    String? tag,
    Map<String, String>? headers,
    Object? body,
    int? durationMs,
  }) {
    if (!kDebugMode) return;
    final m = method.toUpperCase();
    final t = (tag ?? LogTag.fromUrl(url)).toUpperCase();
    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$t] [$m] API REQUEST')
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
    String? tag,
    Map<String, String>? headers,
    Map<String, String>? fields,
    List<http.MultipartFile>? files,
  }) {
    if (!kDebugMode) return;
    final m = method.toUpperCase();
    final t = (tag ?? LogTag.fromUrl(url)).toUpperCase();
    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$t] [$m] MULTIPART REQUEST')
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
    String? tag,
    int? durationMs,
  }) {
    if (!kDebugMode) return;
    final ok = statusCode >= 200 && statusCode < 300;
    final t = (tag ?? LogTag.fromUrl(url)).toUpperCase();
    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$t] [${method.toUpperCase()}] ${ok ? "API RESPONSE" : "API ERROR RESPONSE"}')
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
    String? tag,
    int? statusCode,
    String? responseBody,
  }) {
    if (!kDebugMode) return;
    final t = (tag ?? LogTag.fromUrl(url)).toUpperCase();
    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$t] [${method.toUpperCase()}] API ERROR')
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
