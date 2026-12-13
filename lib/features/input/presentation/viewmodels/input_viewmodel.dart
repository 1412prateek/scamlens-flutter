import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:scamlens/core/errors/failure.dart';
import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/presentation/providers/input_providers.dart';

part 'input_viewmodel.g.dart';

/// UI state for Phase 3 input acquisition.
sealed class InputState {
  const InputState();
}

/// Waiting for user action.
final class InputIdle extends InputState {
  /// Creates [InputIdle].
  const InputIdle();
}

/// Reading clipboard, running OCR, or decoding QR.
final class InputLoading extends InputState {
  /// Creates [InputLoading].
  const InputLoading();
}

/// Input captured and ready for inspection/analysis.
final class InputReady extends InputState {
  /// Creates [InputReady].
  const InputReady(this.input);

  /// Captured [ScanInput].
  final ScanInput input;
}

/// Non-fatal input error (empty clipboard, cancelled, no OCR text, etc.).
final class InputError extends InputState {
  /// Creates [InputError] with a localized error [code].
  const InputError(this.code);

  /// Error code mapped to ARB copy in the UI.
  final String code;
}

/// Coordinates all four input channels and share-sheet stream.
@riverpod
class InputViewModel extends _$InputViewModel {
  StreamSubscription<Result<ScanInput>>? _shareSub;

  @override
  InputState build() {
    final receiver = ref.watch(receiveSharedContentProvider);
    _shareSub = receiver.watch().listen(_applyResult);
    ref.onDispose(() => _shareSub?.cancel());
    unawaited(_checkInitialShare());
    return const InputIdle();
  }

  Future<void> _checkInitialShare() async {
    final receiver = ref.read(receiveSharedContentProvider);
    final result = await receiver();
    switch (result) {
      case Success<ScanInput?>(value: final input?):
        state = InputReady(input);
      case FailureResult<ScanInput?>(:final failure):
        state = InputError(failure.message);
      case Success<ScanInput?>(value: null):
        break;
    }
  }

  /// Explicitly reads clipboard text on user tap.
  Future<void> pasteFromClipboard() async {
    state = const InputLoading();
    final result = await ref.read(pasteTextProvider)();
    _applyResult(result);
  }

  /// Picks a screenshot from gallery and runs OCR.
  Future<void> pickScreenshot() async {
    state = const InputLoading();
    final result = await ref.read(pickScreenshotProvider)();
    _applyResult(result);
  }

  /// Handles a live-scanned QR payload.
  Future<void> acceptQrPayload(String rawPayload) async {
    state = const InputLoading();
    final result = await ref.read(scanQrProvider)(rawPayload: rawPayload);
    _applyResult(result);
  }

  /// Decodes a QR code from a gallery image.
  Future<void> pickQrFromGallery() async {
    state = const InputLoading();
    final result = await ref.read(scanQrProvider)(fromGallery: true);
    _applyResult(result);
  }

  /// Resets state back to idle.
  void reset() {
    state = const InputIdle();
  }

  void _applyResult(Result<ScanInput> result) {
    switch (result) {
      case Success<ScanInput>(:final value):
        state = InputReady(value);
      case FailureResult<ScanInput>(:final failure):
        if (failure is ValidationFailure &&
            failure.message == 'picker_cancelled') {
          state = const InputIdle();
        } else {
          state = InputError(failure.message);
        }
    }
  }
}
