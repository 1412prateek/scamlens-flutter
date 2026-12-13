import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:scamlens/features/input/data/datasources/clipboard_datasource.dart';
import 'package:scamlens/features/input/data/datasources/ocr_datasource.dart';
import 'package:scamlens/features/input/data/datasources/share_intake_channel.dart';
import 'package:scamlens/features/input/data/repositories/input_repository_impl.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';
import 'package:scamlens/features/input/domain/usecases/paste_text.dart';
import 'package:scamlens/features/input/domain/usecases/pick_screenshot.dart';
import 'package:scamlens/features/input/domain/usecases/receive_shared_content.dart';
import 'package:scamlens/features/input/domain/usecases/scan_qr.dart';

part 'input_providers.g.dart';

/// Provides the [InputRepository] implementation.
@riverpod
InputRepository inputRepository(Ref ref) {
  return InputRepositoryImpl(
    shareChannel: const ShareIntakeChannel(),
    clipboard: const ClipboardDatasource(),
    ocr: OcrDatasource(),
  );
}

/// Provides the [PasteText] use case.
@riverpod
PasteText pasteText(Ref ref) => PasteText(ref.watch(inputRepositoryProvider));

/// Provides the [PickScreenshot] use case.
@riverpod
PickScreenshot pickScreenshot(Ref ref) =>
    PickScreenshot(ref.watch(inputRepositoryProvider));

/// Provides the [ScanQr] use case.
@riverpod
ScanQr scanQr(Ref ref) => ScanQr(ref.watch(inputRepositoryProvider));

/// Provides the [ReceiveSharedContent] use case.
@riverpod
ReceiveSharedContent receiveSharedContent(Ref ref) =>
    ReceiveSharedContent(ref.watch(inputRepositoryProvider));
