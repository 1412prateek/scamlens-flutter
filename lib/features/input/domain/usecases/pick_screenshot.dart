import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';

/// Picks a gallery screenshot and extracts text via on-device OCR.
final class PickScreenshot {
  /// Creates a [PickScreenshot] use case.
  const PickScreenshot(this._repository);

  final InputRepository _repository;

  /// Picks an image and runs OCR.
  Future<Result<ScanInput>> call() => _repository.pickAndOcrScreenshot();
}
