import 'package:flutter/foundation.dart';

/// Base sealed failure type across all ScamLens domain and data layers.
@immutable
sealed class Failure {
  /// Creates a [Failure] with a developer-readable [message].
  const Failure(this.message);

  /// Developer-readable diagnostic message (never shown raw to users).
  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message;

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() => 'Failure($message)';
}

/// Network connectivity or timeout failure.
final class NetworkFailure extends Failure {
  /// Creates a [NetworkFailure].
  const NetworkFailure([super.message = 'Network request failed']);
}

/// Server or Edge Function failure (e.g., 4xx/5xx).
final class ServerFailure extends Failure {
  /// Creates a [ServerFailure] with an optional HTTP [statusCode].
  const ServerFailure(super.message, {this.statusCode});

  /// Optional HTTP status code returned by the server.
  final int? statusCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      super == other &&
          other is ServerFailure &&
          statusCode == other.statusCode;

  @override
  int get hashCode => Object.hash(super.hashCode, statusCode);
}

/// Local encrypted storage failure.
final class StorageFailure extends Failure {
  /// Creates a [StorageFailure].
  const StorageFailure([super.message = 'Local storage operation failed']);
}

/// Input validation or parsing failure.
final class ValidationFailure extends Failure {
  /// Creates a [ValidationFailure].
  const ValidationFailure([super.message = 'Invalid input']);
}

/// Fallback for unexpected errors caught at repository boundaries.
final class UnexpectedFailure extends Failure {
  /// Creates an [UnexpectedFailure].
  const UnexpectedFailure([super.message = 'Unexpected error']);
}
