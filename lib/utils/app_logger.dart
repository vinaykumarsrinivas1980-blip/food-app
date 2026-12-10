import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

enum LogLevel { debug, info, warn, error }

/// Structured application logger backed by `package:logging` with secret redaction.
class AppLogger {
  AppLogger._();

  static final Logger _rootLogger = Logger('ARTIHealth');
  static bool _listenerInitialized = false;
  static void Function(String formattedLine)? sink;

  static void _ensureListener() {
    if (_listenerInitialized) return;
    _listenerInitialized = true;
    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen((record) {
      final line = record.message;
      final customSink = sink;
      if (customSink != null) {
        customSink(line);
      } else {
        debugPrint(line);
      }
    });
  }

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
    _ensureListener();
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
    final packageLevel = switch (level) {
      LogLevel.debug => Level.FINE,
      LogLevel.info => Level.INFO,
      LogLevel.warn => Level.WARNING,
      LogLevel.error => Level.SEVERE,
    };

    if (sink != null) {
      sink!(encoded);
      return;
    }
    _rootLogger.log(packageLevel, encoded);
  }

  static String _redactSecrets(String input) {
    return input
        .replaceAll(RegExp(r'key=[^&\s]+'), 'key=[REDACTED]')
        .replaceAll(RegExp(r'AIza[0-9A-Za-z\-_]{20,}'), '[REDACTED_KEY]');
  }
}
