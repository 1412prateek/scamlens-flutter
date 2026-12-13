import 'package:flutter/foundation.dart';
import 'package:scamlens/core/errors/failure.dart';

/// Discriminated union representing either [Success] or [FailureResult].
@immutable
sealed class Result<T> {
  const Result();

  /// Returns `true` when this result is a [Success].
  bool get isSuccess => this is Success<T>;

  /// Returns `true` when this result is a [FailureResult].
  bool get isFailure => this is FailureResult<T>;

  /// Pattern-matches on [Success] and [FailureResult].
  R when<R>({
    required R Function(T value) success,
    required R Function(Failure failure) failure,
  }) => switch (this) {
    Success<T>(:final value) => success(value),
    FailureResult<T>(failure: final err) => failure(err),
  };

  /// Transforms the success value while preserving failures.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Success<T>(:final value) => Success<R>(transform(value)),
    FailureResult<T>(:final failure) => FailureResult<R>(failure),
  };
}

/// Successful [Result] holding [value].
final class Success<T> extends Result<T> {
  /// Creates a [Success] wrapping [value].
  const Success(this.value);

  /// The wrapped success value.
  final T value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T> &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => Object.hash(runtimeType, value);

  @override
  String toString() => 'Success($value)';
}

/// Failed [Result] holding a typed [Failure].
final class FailureResult<T> extends Result<T> {
  /// Creates a [FailureResult] wrapping [failure].
  const FailureResult(this.failure);

  /// The typed failure describing what went wrong.
  final Failure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FailureResult<T> &&
          runtimeType == other.runtimeType &&
          failure == other.failure;

  @override
  int get hashCode => Object.hash(runtimeType, failure);

  @override
  String toString() => 'FailureResult($failure)';
}
