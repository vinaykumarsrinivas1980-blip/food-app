import 'package:flutter/foundation.dart';

import 'app_logger.dart';

/// Captures unhandled Flutter framework and platform errors via [AppLogger].
class ErrorReporter {
  ErrorReporter._();

  static int _capturedErrorCount = 0;

  static int get capturedErrorCount => _capturedErrorCount;

  static void resetForTesting() {
    _capturedErrorCount = 0;
  }

  static void install() {
    FlutterError.onError = (FlutterErrorDetails details) {
      reportFlutterError(details);
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      return reportPlatformError(error, stack);
    };
  }

  static void reportFlutterError(
    FlutterErrorDetails details, {
    bool forwardToPresent = true,
  }) {
    _capturedErrorCount += 1;
    AppLogger.error(
      'FlutterError',
      details.exceptionAsString(),
      context: {
        if (details.library != null) 'library': details.library,
        if (details.context != null) 'context': details.context.toString(),
      },
      error: details.exception,
      stackTrace: details.stack,
    );
    if (forwardToPresent) {
      FlutterError.presentError(details);
    }
  }

  static bool reportPlatformError(Object error, StackTrace stackTrace) {
    _capturedErrorCount += 1;
    AppLogger.error(
      'PlatformDispatcher',
      'Unhandled asynchronous error',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  }
}
