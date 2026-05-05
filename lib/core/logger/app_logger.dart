/// Structured logger for the application.
///
/// Use this instead of `print()` everywhere. The `pre_tool_guard` hook
/// blocks `print()` in `lib/`.
///
/// Levels:
///  - [AppLogger.debug] — verbose dev info, stripped in prod
///  - [AppLogger.info]  — significant lifecycle events
///  - [AppLogger.warn]  — recoverable issues
///  - [AppLogger.error] — failures that may impact UX (auto-reported in prod)
///
/// Initialize once in `main_<flavor>.dart` after [AppConfig] is built.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_starter/core/config/app_config.dart';
import 'package:logger/logger.dart';

/// Global logger facade.
///
/// The underlying [Logger] is configured once via [AppLogger.init].
class AppLogger {
  AppLogger._();

  static Logger? _logger;
  static AppConfig? _config;

  /// Initialize the logger.
  ///
  /// Call once from `main_<flavor>.dart` after [AppConfig] is built.
  static void init(AppConfig config) {
    _config = config;
    _logger = Logger(
      level: switch (config.flavor) {
        AppFlavor.dev => Level.trace,
        AppFlavor.staging => Level.debug,
        AppFlavor.prod => Level.warning,
      },
      printer: PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 8,
        lineLength: 100,
        colors: !kReleaseMode,
        printEmojis: !kReleaseMode,
      ),
      output: _AppLogOutput(),
    );
  }

  /// Verbose info, hidden in prod.
  static void debug(String message, {Object? data}) =>
      _logger?.d(_format(message, data));

  /// General info — lifecycle, navigation, key user actions.
  static void info(String message, {Object? data}) =>
      _logger?.i(_format(message, data));

  /// Recoverable issue worth attention.
  static void warn(String message, {Object? data, Object? error, StackTrace? stackTrace}) =>
      _logger?.w(_format(message, data), error: error, stackTrace: stackTrace);

  /// Failure that affects the user; auto-reported to crash reporter in prod.
  static void error(
    String message, {
    Object? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _logger?.e(_format(message, data), error: error, stackTrace: stackTrace);
    final cfg = _config;
    if (cfg != null && cfg.enableCrashReporting && error != null) {
      _reportToCrashService(message, error, stackTrace);
    }
  }

  static String _format(String message, Object? data) =>
      data == null ? message : '$message | data=$data';

  static void _reportToCrashService(
    String message,
    Object error,
    StackTrace? stackTrace,
  ) {
    // Implementation note: wire Crashlytics / Sentry here.
    // Keep this isolated so swapping reporters is one place to change.
  }
}

class _AppLogOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    for (final line in event.lines) {
      // ignore: avoid_print -- intentional sink for the logger only
      debugPrint(line);
    }
  }
}
