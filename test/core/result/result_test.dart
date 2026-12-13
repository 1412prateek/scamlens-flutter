import 'package:flutter_test/flutter_test.dart';
import 'package:scamlens/core/errors/failure.dart';
import 'package:scamlens/core/result/result.dart';

void main() {
  group('Result', () {
    test('Success exposes value and maps cleanly', () {
      const result = Success<int>(21);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.map((v) => v * 2), const Success<int>(42));
      expect(
        result.when(success: (v) => 'ok:$v', failure: (_) => 'err'),
        'ok:21',
      );
    });

    test('FailureResult preserves Failure across map and when', () {
      const failure = ServerFailure('gateway down', statusCode: 503);
      const result = FailureResult<int>(failure);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.map((v) => v * 2), const FailureResult<int>(failure));
      expect(
        result.when(success: (v) => 'ok:$v', failure: (f) => f.message),
        'gateway down',
      );
    });
  });

  group('Failure', () {
    test('equality compares runtimeType and fields', () {
      expect(const NetworkFailure(), const NetworkFailure());
      expect(
        const ServerFailure('err', statusCode: 429),
        isNot(const ServerFailure('err', statusCode: 503)),
      );
      expect(
        const ValidationFailure('bad'),
        isNot(const StorageFailure('bad')),
      );
    });
  });
}
