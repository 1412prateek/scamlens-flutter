import 'package:flutter/services.dart';
import 'package:scamlens/core/errors/failure.dart';
import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';

/// Reads clipboard text only on explicit user tap.
class ClipboardDatasource {
  /// Creates a [ClipboardDatasource].
  const ClipboardDatasource();

  /// Maximum character count accepted from clipboard paste.
  static const int maxInputLength = 5000;

  /// Reads plain text from the system clipboard.
  Future<Result<ScanInput>> readText() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final raw = data?.text?.trim() ?? '';
      if (raw.isEmpty) {
        return const FailureResult(ValidationFailure('clipboard_empty'));
      }

      final wasTruncated = raw.length > maxInputLength;
      final text = wasTruncated ? raw.substring(0, maxInputLength) : raw;
      final isUrl =
          !text.contains(RegExp(r'\s')) &&
          (text.toLowerCase().startsWith('http://') ||
              text.toLowerCase().startsWith('https://') ||
              text.toLowerCase().startsWith('upi://'));

      return Success(
        ScanInput(
          type: isUrl ? ScanInputType.url : ScanInputType.text,
          rawText: text,
          source: 'paste',
          receivedAt: DateTime.now(),
          wasTruncated: wasTruncated,
        ),
      );
    } on PlatformException catch (e) {
      return FailureResult(
        UnexpectedFailure('Clipboard read failed: ${e.message}'),
      );
    }
  }
}
