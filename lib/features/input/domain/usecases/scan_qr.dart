import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';

/// Wraps a live QR payload or decodes a QR code from a gallery image.
final class ScanQr {
  /// Creates a [ScanQr] use case.
  const ScanQr(this._repository);

  final InputRepository _repository;

  /// Validates and wraps a [rawPayload] from the live QR scanner, or picks a
  /// gallery image when [fromGallery] is `true`.
  Future<Result<ScanInput>> call({
    String? rawPayload,
    bool fromGallery = false,
  }) async {
    if (fromGallery) {
      return await _repository.decodeQrFromGallery();
    }
    return _repository.buildQrInput(rawPayload ?? '');
  }
}
