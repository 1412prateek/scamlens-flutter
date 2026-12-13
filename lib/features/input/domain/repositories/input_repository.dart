import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';

/// Repository contract for all user-initiated input channels.
abstract interface class InputRepository {
  /// Reads clipboard text on explicit user tap.
  Future<Result<ScanInput>> pasteFromClipboard();

  /// Picks an image from the gallery and extracts text via on-device OCR.
  Future<Result<ScanInput>> pickAndOcrScreenshot();

  /// Runs on-device OCR on an already-provided image path (e.g. share sheet).
  Future<Result<ScanInput>> ocrImageFile(
    String imagePath, {
    String source = 'share_sheet',
  });

  /// Decodes a QR payload from a gallery image.
  Future<Result<ScanInput>> decodeQrFromGallery();

  /// Wraps a live-scanned QR payload into a [ScanInput].
  Result<ScanInput> buildQrInput(
    String rawPayload, {
    String source = 'qr_camera',
  });

  /// Returns any cold-start shared payload, or `null` if none.
  Future<Result<ScanInput?>> getInitialSharedInput();

  /// Stream of incoming share-sheet payloads while the app is running.
  Stream<ScanInput> watchSharedInputs();

  /// Deletes temporary cached share-sheet files.
  Future<void> clearShareCache();
}
