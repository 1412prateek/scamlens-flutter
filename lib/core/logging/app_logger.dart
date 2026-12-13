import 'package:logger/logger.dart';

/// Function signature for redacting sensitive text before logging.
typedef LogRedactor = String Function(String message);

/// Application logger with a PII redaction hook and release-level filtering.
final class AppLogger {
  /// Creates an [AppLogger].
  ///
  /// In release builds ([isRelease] = `true`), only warnings and above are
  /// emitted.
  AppLogger({required bool isRelease, LogRedactor? redactor})
    : _redactor = redactor ?? _defaultRedactor,
      _logger = Logger(
        level: isRelease ? Level.warning : Level.debug,
        printer: PrettyPrinter(
          methodCount: 0,
          errorMethodCount: 5,
          lineLength: 80,
          noBoxingByDefault: true,
        ),
      );

  final Logger _logger;
  final LogRedactor _redactor;

  static String _defaultRedactor(String message) => message;

  /// Logs a debug message after passing it through the redaction hook.
  void debug(String message) {
    _logger.d(_redactor(message));
  }

  /// Logs an informational message after passing it through the redaction hook.
  void info(String message) {
    _logger.i(_redactor(message));
  }

  /// Logs a warning message after passing it through the redaction hook.
  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.w(_redactor(message), error: error, stackTrace: stackTrace);
  }

  /// Logs an error message after passing it through the redaction hook.
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.e(_redactor(message), error: error, stackTrace: stackTrace);
  }
}
