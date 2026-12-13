import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:scamlens/core/errors/failure.dart';
import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/data/datasources/clipboard_datasource.dart';
import 'package:scamlens/features/input/data/datasources/ocr_datasource.dart';
import 'package:scamlens/features/input/data/datasources/share_intake_channel.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';

/// Concrete [InputRepository] backed by platform channels, clipboard, ML Kit,
/// and `mobile_scanner`.
class InputRepositoryImpl implements InputRepository {
  /// Creates an [InputRepositoryImpl].
  InputRepositoryImpl({
    required ShareIntakeChannel shareChannel,
    required ClipboardDatasource clipboard,
    required OcrDatasource ocr,
    ImagePicker? picker,
  }) : _shareChannel = shareChannel,
       _clipboard = clipboard,
       _ocr = ocr,
       _picker = picker ?? ImagePicker();

  final ShareIntakeChannel _shareChannel;
  final ClipboardDatasource _clipboard;
  final OcrDatasource _ocr;
  final ImagePicker _picker;

  @override
  Future<Result<ScanInput>> pasteFromClipboard() => _clipboard.readText();

  @override
  Future<Result<ScanInput>> pickAndOcrScreenshot() => _ocr.pickAndRecognize();

  @override
  Future<Result<ScanInput>> ocrImageFile(
    String imagePath, {
    String source = 'share_sheet',
  }) => _ocr.recognizeFile(imagePath, source: source);

  @override
  Future<Result<ScanInput>> decodeQrFromGallery() async {
    final controller = MobileScannerController();
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) {
        return const FailureResult(ValidationFailure('picker_cancelled'));
      }
      final capture = await controller.analyzeImage(picked.path);
      final raw = capture?.barcodes.firstOrNull?.rawValue?.trim() ?? '';
      if (raw.isEmpty) {
        return const FailureResult(ValidationFailure('qr_not_found'));
      }
      return buildQrInput(raw, source: 'qr_gallery');
    } on Exception catch (e) {
      return FailureResult(UnexpectedFailure('QR gallery decode failed: $e'));
    } finally {
      await controller.dispose();
    }
  }

  @override
  Result<ScanInput> buildQrInput(
    String rawPayload, {
    String source = 'qr_camera',
  }) {
    final trimmed = rawPayload.trim();
    if (trimmed.isEmpty) {
      return const FailureResult(ValidationFailure('qr_empty'));
    }
    return Success(
      ScanInput(
        type: ScanInputType.qr,
        rawText: trimmed,
        source: source,
        receivedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<Result<ScanInput?>> getInitialSharedInput() async {
    try {
      final input = await _shareChannel.getInitialShare();
      return Success(input);
    } on Exception catch (e) {
      return FailureResult(UnexpectedFailure('Share intake failed: $e'));
    }
  }

  @override
  Stream<ScanInput> watchSharedInputs() => _shareChannel.watchShares();

  @override
  Future<void> clearShareCache() => _shareChannel.clearShareCache();
}
