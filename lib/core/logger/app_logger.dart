import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

/// Standard uppercase module tags used across the app.
class LogTag {
  LogTag._();

  static const String app = 'APP';
  static const String auth = 'AUTH';
  static const String home = 'HOME';
  static const String fcm = 'FCM';
  static const String firebase = 'FIREBASE';
  static const String network = 'NETWORK';
  static const String notification = 'NOTIFICATION';
  static const String poll = 'POLL';
  static const String profile = 'PROFILE';

  /// Infer a module tag from an API URL path when none is passed explicitly.
  static String fromUrl(Uri url) {
    final p = url.path.toLowerCase();
    if (p.contains('login') ||
        p.contains('signup') ||
        p.contains('register') ||
        p.contains('logout') ||
        p.contains('mpin') ||
        p.contains('google-') ||
        p.contains('auth')) {
      return auth;
    }
    if (p.contains('fcm')) return fcm;
    if (p.contains('notification')) return notification;
    if (p.contains('flash-poll') ||
        p.contains('question') ||
        p.contains('answer') ||
        p.contains('poll')) {
      return poll;
    }
    if (p.contains('profile') ||
        p.contains('address') ||
        p.contains('bank') ||
        p.contains('referral') ||
        p.contains('points') ||
        p.contains('streak')) {
      return profile;
    }
    if (p.contains('categor') ||
        p.contains('banner') ||
        p.contains('reward') ||
        p.contains('game') ||
        p.contains('leader')) {
      return home;
    }
    return network;
  }
}

enum LogType { info, success, warning, error }

class _CleanBoxPrinter extends LogPrinter {
  @override
  List<String> log(LogEvent event) {
    final lines = event.message.toString().split('\n');
    if (event.error != null) {
      lines.add('│ Error: ${event.error}');
    }
    return lines;
  }
}

class _DeveloperLogOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    if (!kDebugMode) return;
    dev.log(event.lines.join('\n'), name: 'APP');
  }
}

/// Centralized, debug-only, redacting API & application logger.
class AppLogger {
  AppLogger._();

  static const bool _enabled = kDebugMode;
  static const String _redacted = '***REDACTED***';
  static const String _apiPrefix = '/api/customer';
  static const String _border = '────────────────────────────────────────';

  static final Logger _logger = Logger(
    level: _enabled ? Level.debug : Level.off,
    filter: _DebugOnlyFilter(),
    printer: _CleanBoxPrinter(),
    output: _DeveloperLogOutput(),
  );

  // Keys whose values are always masked (case-insensitive substring match).
  static const Set<String> _sensitiveHeaderKeys = {
    'authorization',
    'proxy-authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'x-auth-token',
    'x-access-token',
    'x-refresh-token',
  };

  static const Set<String> _sensitiveBodyKeys = {
    'password',
    'current_password',
    'new_password',
    'confirm_password',
    'mpin',
    'current_mpin',
    'new_mpin',
    'otp',
    'token',
    'access_token',
    'refresh_token',
    'id_token',
    'fcm_token',
    'device_token',
    'secret',
    'api_key',
    'account_no',
    'ifsc',
    'upi_id',
    'aadhaar',
    'pan',
    'dob',
  };

  // ── General Logging Shortcuts ──────────────────────────────

  static void showLog(String text) => info(text);

  static void info(String message, {String tag = LogTag.app}) {
    if (!_enabled) return;
    _logger.i('[${tag.toUpperCase()}] $message');
  }

  static void success(String message, {String tag = LogTag.app}) {
    if (!_enabled) return;
    _logger.i('[${tag.toUpperCase()}] ✅ $message');
  }

  static void warning(String message, {String tag = LogTag.app}) {
    if (!_enabled) return;
    _logger.w('[${tag.toUpperCase()}] ⚠️ $message');
  }

  static void error(
    String message, {
    String tag = LogTag.app,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;
    _logger.e(
      '[${tag.toUpperCase()}] ❌ $message',
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void log(
    String message, {
    LogType type = LogType.info,
    String name = LogTag.app,
    Object? error,
    StackTrace? stackTrace,
  }) {
    switch (type) {
      case LogType.success:
        success(message, tag: name);
      case LogType.warning:
        warning(message, tag: name);
      case LogType.error:
        AppLogger.error(message,
            tag: name, error: error, stackTrace: stackTrace);
      case LogType.info:
        info(message, tag: name);
    }
  }

  // ── API Request Logging ────────────────────────────────────

  /// Log an outgoing HTTP request (GET, POST, PUT, PATCH, DELETE).
  static void logRequest({
    required String method,
    required Uri url,
    String? tag,
    Map<String, String>? headers,
    Object? body,
    int? durationMs, // kept optional for caller compatibility; intentionally unused
  }) {
    if (!_enabled) return;

    final upperMethod = method.toUpperCase();
    final moduleTag = (tag ?? LogTag.fromUrl(url)).toUpperCase();
    final endpoint = _endpoint(url);
    final showBody = body != null &&
        (upperMethod.contains('POST') ||
            upperMethod.contains('PUT') ||
            upperMethod.contains('PATCH') ||
            upperMethod.contains('DELETE'));

    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$moduleTag] [$upperMethod] API REQUEST')
      ..writeln('├$_border')
      ..writeln('│ Endpoint: $endpoint');

    if (headers != null && headers.isNotEmpty) {
      buf
        ..writeln('│')
        ..writeln('│ Headers:');
      _writeIndentedLines(buf, _prettyJson(_redactHeaders(headers)));
    }

    if (showBody) {
      buf
        ..writeln('│')
        ..writeln('│ Request Body:');
      _writeIndentedLines(buf, _prettyJson(_redactBody(body)));
    }

    buf.write('└$_border');
    _logger.i(buf.toString());
  }

  /// Log an outgoing multipart/form-data HTTP request with field & file metadata.
  static void logMultipartRequest({
    required String method,
    required Uri url,
    String? tag,
    Map<String, String>? headers,
    Map<String, String>? fields,
    List<http.MultipartFile>? files,
  }) {
    if (!_enabled) return;

    final upperMethod = method.toUpperCase();
    final moduleTag = (tag ?? LogTag.fromUrl(url)).toUpperCase();
    final endpoint = _endpoint(url);

    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$moduleTag] [$upperMethod] MULTIPART REQUEST')
      ..writeln('├$_border')
      ..writeln('│ Endpoint: $endpoint');

    if (headers != null && headers.isNotEmpty) {
      buf
        ..writeln('│')
        ..writeln('│ Headers:');
      _writeIndentedLines(buf, _prettyJson(_redactHeaders(headers)));
    }

    if (fields != null && fields.isNotEmpty) {
      buf
        ..writeln('│')
        ..writeln('│ Form Fields:');
      final safeFields = _redactMap(fields);
      safeFields.forEach((key, value) {
        buf.writeln('│   $key: $value');
      });
    }

    if (files != null && files.isNotEmpty) {
      buf
        ..writeln('│')
        ..writeln('│ Multipart Files:');
      for (var i = 0; i < files.length; i++) {
        final f = files[i];
        buf
          ..writeln('│   Field: ${f.field}')
          ..writeln('│   Filename: ${f.filename ?? "unknown"}')
          ..writeln('│   Content Type: ${f.contentType}')
          ..writeln('│   Size: ${_formatBytes(f.length)}');
        if (i < files.length - 1) buf.writeln('│');
      }
    }

    buf.write('└$_border');
    _logger.i(buf.toString());
  }

  // ── API Response Logging ───────────────────────────────────

  /// Log an incoming HTTP response with full, pretty-printed body (no duration).
  static void logResponse({
    required String method,
    required Uri url,
    required int statusCode,
    required String body,
    String? tag,
    int? durationMs, // kept optional for caller compatibility; intentionally unused
  }) {
    if (!_enabled) return;

    final upperMethod = method.toUpperCase();
    final moduleTag = (tag ?? LogTag.fromUrl(url)).toUpperCase();
    final endpoint = _endpoint(url);
    final isSuccess = statusCode >= 200 && statusCode < 300;
    final label = isSuccess ? 'API RESPONSE' : 'API ERROR RESPONSE';

    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$moduleTag] [$upperMethod] $label')
      ..writeln('├$_border')
      ..writeln('│ Status Code: $statusCode')
      ..writeln('│ Endpoint: $endpoint')
      ..writeln('│')
      ..writeln('│ Response Body:');
    _writeIndentedLines(buf, _prettyJson(_redactBody(body)));
    buf.write('└$_border');

    if (isSuccess) {
      _logger.i(buf.toString());
    } else {
      _logger.e(buf.toString());
    }
  }

  // ── API Error Logging ──────────────────────────────────────

  /// Log a network, timeout, or unexpected API error.
  static void logError({
    required String method,
    required Uri url,
    required Object error,
    String? tag,
    int? statusCode,
    String? responseBody,
  }) {
    if (!_enabled) return;

    final upperMethod = method.toUpperCase();
    final moduleTag = (tag ?? LogTag.fromUrl(url)).toUpperCase();
    final endpoint = _endpoint(url);

    final buf = StringBuffer()
      ..writeln('┌$_border')
      ..writeln('│ [$moduleTag] [$upperMethod] API ERROR')
      ..writeln('├$_border');

    if (statusCode != null) {
      buf.writeln('│ Status Code: $statusCode');
    }
    buf
      ..writeln('│ Endpoint: $endpoint')
      ..writeln('│ Error: $error');

    if (responseBody != null && responseBody.isNotEmpty) {
      buf
        ..writeln('│')
        ..writeln('│ Error Body:');
      _writeIndentedLines(buf, _prettyJson(_redactBody(responseBody)));
    }

    buf.write('└$_border');
    _logger.e(buf.toString());
  }

  // ── Security Redaction ─────────────────────────────────────

  static Map<String, String> _redactHeaders(Map<String, String> headers) {
    final result = <String, String>{};
    headers.forEach((key, value) {
      final lower = key.toLowerCase();
      if (_sensitiveHeaderKeys.contains(lower) ||
          lower.contains('token') ||
          lower.contains('secret') ||
          lower.contains('auth')) {
        result[key] = _redacted;
      } else {
        result[key] = value;
      }
    });
    return result;
  }

  static Object? _redactBody(Object? input) {
    if (input == null) return null;
    if (input is Map) return _redactMap(input);
    if (input is List) return input.map(_redactBody).toList();
    if (input is String) {
      final trimmed = input.trim();
      if (trimmed.isEmpty) return '';
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          return _redactBody(jsonDecode(trimmed));
        } catch (_) {
          return input;
        }
      }
      return input;
    }
    return input;
  }

  static Map<String, dynamic> _redactMap(Map input) {
    final result = <String, dynamic>{};
    input.forEach((rawKey, value) {
      final key = rawKey.toString();
      final lower = key.toLowerCase();
      if (_isSensitiveKey(lower)) {
        result[key] = _redacted;
      } else {
        result[key] = _redactBody(value);
      }
    });
    return result;
  }

  static bool _isSensitiveKey(String lowerKey) {
    if (_sensitiveBodyKeys.contains(lowerKey)) return true;
    return lowerKey.contains('password') ||
        lowerKey.contains('mpin') ||
        lowerKey.contains('otp') ||
        lowerKey.contains('token') ||
        lowerKey.contains('secret') ||
        lowerKey.contains('api_key') ||
        lowerKey.contains('authorization');
  }

  // ── Formatting Helpers ─────────────────────────────────────

  static String _endpoint(Uri url) {
    final p = url.path.startsWith(_apiPrefix)
        ? url.path.substring(_apiPrefix.length)
        : url.path;
    final path = p.isEmpty ? '/' : p;
    return url.hasQuery ? '$path?${url.query}' : path;
  }

  static String _prettyJson(Object? input) {
    if (input == null) return 'null';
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

  static void _writeIndentedLines(StringBuffer buf, String text) {
    for (final line in text.split('\n')) {
      buf.writeln('│ $line');
    }
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

class _DebugOnlyFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) => kDebugMode;
}
