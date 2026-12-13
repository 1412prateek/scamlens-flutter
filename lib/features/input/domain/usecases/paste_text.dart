import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';

/// Reads clipboard text on explicit user action.
final class PasteText {
  /// Creates a [PasteText] use case.
  const PasteText(this._repository);

  final InputRepository _repository;

  /// Reads clipboard content and returns a [ScanInput] or [FailureResult].
  Future<Result<ScanInput>> call() => _repository.pasteFromClipboard();
}
