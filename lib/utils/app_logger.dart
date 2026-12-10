import 'dart:convert';
import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warn, error }

/// Structured application logger emitting JSON-formatted diagnostic events.
class AppLogger {
  AppLogger._();

  static void Function(String formattedLine)? sink;

  static void debug(
    String logger,
    String message, {
    Map<String, Object?>? context,
  }) => _log(LogLevel.debug, logger, message, context: context);

  static void info(
    String logger,
    String message, {
    Map<String, Object?>? context,
  }) => _log(LogLevel.info, logger, message, context: context);

  static void warn(
    String logger,
    String message, {
    Map<String, Object?>? context,
    Object? error,
  }) => _log(LogLevel.warn, logger, message, context: context, error: error);

  static void error(
    String logger,
    String message, {
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  }) => _log(
    LogLevel.error,
    logger,
    message,
    context: context,
    error: error,
    stackTrace: stackTrace,
  );

  static void _log(
    LogLevel level,
    String logger,
    String message, {
    Map<String, Object?>? context,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final payload = <String, Object?>{
      'ts': DateTime.now().toUtc().toIso8601String(),
      'level': level.name,
      'logger': logger,
      'message': _redactSecrets(message),
      if (context != null && context.isNotEmpty) 'context': context,
      if (error != null) 'error': _redactSecrets(error.toString()),
      if (stackTrace != null)
        'stack': stackTrace.toString().split('\n').take(4).join(' | '),
    };

    final encoded = jsonEncode(payload);
    final customSink = sink;
    if (customSink != null) {
      customSink(encoded);
      return;
    }
    debugPrint(encoded);
  }

  static String _redactSecrets(String input) {
    return input
        .replaceAll(RegExp(r'key=[^&\s]+'), 'key=[REDACTED]')
        .replaceAll(RegExp(r'AIza[0-9A-Za-z\-_]{20,}'), '[REDACTED_KEY]');
  }
}
