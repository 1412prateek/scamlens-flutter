import 'dart:io';
import 'dart:isolate';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:scamlens/core/errors/failure.dart';
import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';

/// On-device screenshot picker and ML Kit OCR (Latin + Devanagari).
class OcrDatasource {
  /// Creates an [OcrDatasource].
  OcrDatasource({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Picks an image from gallery (downscaling large screenshots) and runs OCR.
  Future<Result<ScanInput>> pickAndRecognize() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (picked == null) {
        return const FailureResult(ValidationFailure('picker_cancelled'));
      }
      return await recognizeFile(picked.path, source: 'gallery_ocr');
    } on Exception catch (e) {
      return FailureResult(UnexpectedFailure('Image pick failed: $e'));
    }
  }

  /// Runs Latin + Devanagari ML Kit OCR on [imagePath] and post-processes
  /// recognized lines off the UI isolate.
  Future<Result<ScanInput>> recognizeFile(
    String imagePath, {
    required String source,
  }) async {
    final latinRecognizer = TextRecognizer();
    final devanagariRecognizer = TextRecognizer(
      script: TextRecognitionScript.devanagiri,
    );

    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final latinResult = await latinRecognizer.processImage(inputImage);
      final devanagariResult = await devanagariRecognizer.processImage(
        inputImage,
      );

      final latinLines = _extractLines(latinResult);
      final devanagariLines = _extractLines(devanagariResult);

      final combined = await Isolate.run(
        () => postProcessOcrLines(
          latinLines: latinLines,
          devanagariLines: devanagariLines,
        ),
      );

      if (combined.isEmpty) {
        return const FailureResult(ValidationFailure('ocr_no_text'));
      }

      return Success(
        ScanInput(
          type: ScanInputType.image,
          rawText: combined,
          source: source,
          receivedAt: DateTime.now(),
        ),
      );
    } on Exception catch (e) {
      return FailureResult(UnexpectedFailure('OCR failed: $e'));
    } finally {
      await latinRecognizer.close();
      await devanagariRecognizer.close();
      await _deleteIfTemp(imagePath);
    }
  }

  static List<String> _extractLines(RecognizedText result) {
    return <String>[
      for (final block in result.blocks)
        for (final line in block.lines) line.text,
    ];
  }

  /// Deduplicates and cleans OCR lines off the UI isolate.
  static String postProcessOcrLines({
    required List<String> latinLines,
    required List<String> devanagariLines,
  }) {
    final seen = <String>{};
    final output = <String>[];

    for (final raw in <String>[...devanagariLines, ...latinLines]) {
      final cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (cleaned.isEmpty) continue;
      final key = cleaned.toLowerCase();
      if (seen.add(key)) {
        output.add(cleaned);
      }
    }

    return output.join('\n');
  }

  Future<void> _deleteIfTemp(String path) async {
    try {
      final file = File(path);
      if (file.existsSync() && path.contains('cache')) {
        await file.delete();
      }
    } on Exception {
      // Best-effort temp cache cleanup.
    }
  }
}
