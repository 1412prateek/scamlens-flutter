import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:scamlens/core/errors/failure.dart';
import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';
import 'package:scamlens/features/input/domain/usecases/paste_text.dart';
import 'package:scamlens/features/input/domain/usecases/pick_screenshot.dart';
import 'package:scamlens/features/input/domain/usecases/receive_shared_content.dart';
import 'package:scamlens/features/input/domain/usecases/scan_qr.dart';

class _MockInputRepository extends Mock implements InputRepository {}

void main() {
  late _MockInputRepository repo;

  setUp(() {
    repo = _MockInputRepository();
  });

  test('PasteText delegates to repository', () async {
    final expected = ScanInput(
      type: ScanInputType.text,
      rawText: 'Pay Rs 5',
      source: 'paste',
      receivedAt: DateTime(2026),
    );
    when(
      () => repo.pasteFromClipboard(),
    ).thenAnswer((_) async => Success(expected));

    final result = await PasteText(repo)();
    expect(result, isA<Success<ScanInput>>());
    verify(() => repo.pasteFromClipboard()).called(1);
  });

  test('PickScreenshot returns FailureResult when OCR finds no text', () async {
    when(() => repo.pickAndOcrScreenshot()).thenAnswer(
      (_) async => const FailureResult(ValidationFailure('ocr_no_text')),
    );

    final result = await PickScreenshot(repo)();
    expect(result, isA<FailureResult<ScanInput>>());
  });

  test('ScanQr delegates camera payload vs gallery decode', () async {
    final qrInput = ScanInput(
      type: ScanInputType.qr,
      rawText: 'upi://pay?pa=test@ybl',
      source: 'qr_camera',
      receivedAt: DateTime(2026),
    );
    when(
      () => repo.buildQrInput('upi://pay?pa=test@ybl'),
    ).thenReturn(Success(qrInput));
    when(
      () => repo.decodeQrFromGallery(),
    ).thenAnswer((_) async => Success(qrInput));

    final camResult = await ScanQr(repo)(rawPayload: 'upi://pay?pa=test@ybl');
    expect(camResult, isA<Success<ScanInput>>());

    final galResult = await ScanQr(repo)(fromGallery: true);
    expect(galResult, isA<Success<ScanInput>>());
    verify(() => repo.decodeQrFromGallery()).called(1);
  });

  test(
    'ReceiveSharedContent runs OCR on shared image and clears cache',
    () async {
      final sharedImage = ScanInput(
        type: ScanInputType.image,
        rawText: '',
        imagePath: '/cache/share_intake/img.jpg',
        source: 'share_sheet',
        receivedAt: DateTime(2026),
      );
      final ocrResult = ScanInput(
        type: ScanInputType.image,
        rawText: 'Extracted KYC text',
        source: 'share_sheet',
        receivedAt: DateTime(2026),
      );

      when(
        () => repo.getInitialSharedInput(),
      ).thenAnswer((_) async => Success(sharedImage));
      when(
        () => repo.ocrImageFile('/cache/share_intake/img.jpg'),
      ).thenAnswer((_) async => Success(ocrResult));
      when(() => repo.clearShareCache()).thenAnswer((_) async {});

      final result = await ReceiveSharedContent(repo)();
      expect(result, isA<Success<ScanInput?>>());
      expect(
        (result as Success<ScanInput?>).value?.rawText,
        'Extracted KYC text',
      );
      verify(() => repo.clearShareCache()).called(1);
    },
  );
}
