/// Input channel that produced a [ScanInput].
enum ScanInputType {
  /// Plain text message.
  text,

  /// URL or link.
  url,

  /// Screenshot or image OCR text.
  image,

  /// Decoded QR code payload.
  qr,
}

/// Normalized user-initiated input ready for analysis.
final class ScanInput {
  /// Creates a [ScanInput].
  const ScanInput({
    required this.type,
    required this.rawText,
    required this.source,
    required this.receivedAt,
    this.imagePath,
    this.wasTruncated = false,
  });

  /// Input category.
  final ScanInputType type;

  /// Extracted text, URL, or QR payload.
  final String rawText;

  /// Optional local image path (cleaned up after OCR).
  final String? imagePath;

  /// Origin label (e.g. `paste`, `share_sheet`, `gallery_ocr`, `qr_camera`).
  final String source;

  /// Timestamp when input was received.
  final DateTime receivedAt;

  /// Whether [rawText] was truncated to the input length limit.
  final bool wasTruncated;
}
