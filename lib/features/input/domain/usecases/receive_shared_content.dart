import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';

/// Receives cold-start or live shared content from the Android share sheet.
final class ReceiveSharedContent {
  /// Creates a [ReceiveSharedContent] use case.
  const ReceiveSharedContent(this._repository);

  final InputRepository _repository;

  /// Fetches any cold-start shared payload (running OCR if image-only).
  Future<Result<ScanInput?>> call() async {
    final initial = await _repository.getInitialSharedInput();
    return switch (initial) {
      FailureResult<ScanInput?>(:final failure) => FailureResult(failure),
      Success<ScanInput?>(value: null) => const Success(null),
      Success<ScanInput?>(value: final input!) => await _resolveIfImage(input),
    };
  }

  /// Watches live shared payloads while the app is running.
  Stream<Result<ScanInput>> watch() {
    return _repository.watchSharedInputs().asyncMap(_resolveIfImage);
  }

  Future<Result<ScanInput>> _resolveIfImage(ScanInput input) async {
    if (input.type == ScanInputType.image &&
        input.imagePath != null &&
        input.rawText.isEmpty) {
      final ocrResult = await _repository.ocrImageFile(
        input.imagePath!,
        source: input.source,
      );
      await _repository.clearShareCache();
      return ocrResult;
    }
    if (input.imagePath != null) {
      await _repository.clearShareCache();
    }
    return Success(input);
  }
}
