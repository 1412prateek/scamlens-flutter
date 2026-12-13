import 'package:meta/meta.dart';

/// Result of normalizing text along with evasion metadata.
@immutable
class NormalizedText {
  /// Creates a [NormalizedText].
  const NormalizedText({
    required this.normalized,
    required this.hadZeroWidth,
    required this.hadConfusables,
  });

  /// Normalized, lowercased, whitespace-collapsed text.
  final String normalized;

  /// Whether zero-width or directional control characters were stripped.
  final bool hadZeroWidth;

  /// Whether Cyrillic/Greek confusable characters were folded.
  final bool hadConfusables;
}

/// Pure-Dart text normalizer for scam-evasion resistance.
///
/// Handles zero-width stripping, fullwidth ASCII folding, Cyrillic/Greek
/// confusable folding, Devanagari preservation, and whitespace collapsing.
class TextNormalizer {
  /// Creates a [TextNormalizer].
  const TextNormalizer();

  static final RegExp _zeroWidthRegex = RegExp(
    r'[\u00AD\u200B-\u200F\u202A-\u202E\u2060-\u206F\uFEFF]',
  );

  static final RegExp _compatSpaceRegex = RegExp(
    r'[\u00A0\u1680\u2000-\u200A\u202F\u205F\u3000\s]+',
  );

  static const Map<int, String> _confusableMap = <int, String>{
    // Cyrillic lowercase & uppercase
    0x0430: 'a', 0x0410: 'a', // а, А
    0x0432: 'b', 0x0412: 'b', // в, В
    0x0435: 'e', 0x0415: 'e', // е, Е
    0x0451: 'e', 0x0401: 'e', // ё, Ё
    0x043A: 'k', 0x041A: 'k', // к, К
    0x043C: 'm', 0x041C: 'm', // м, М
    0x043D: 'h', 0x041D: 'h', // н, Н
    0x043E: 'o', 0x041E: 'o', // о, О
    0x0440: 'p', 0x0420: 'p', // р, Р
    0x0441: 'c', 0x0421: 'c', // с, С
    0x0442: 't', 0x0422: 't', // т, Т
    0x0443: 'y', 0x0423: 'y', // у, У
    0x0445: 'x', 0x0425: 'x', // х, Х
    0x0456: 'i', 0x0406: 'i', // і, І
    0x0458: 'j', 0x0408: 'j', // ј, Ј
    0x0455: 's', 0x0405: 's', // ѕ, Ѕ
    0x04BB: 'h', 0x04BA: 'h', // һ, Һ
    0x0475: 'v', 0x0474: 'v', // ѵ, Ѵ
    0x0501: 'd', 0x0500: 'd', // ԁ, Ԁ
    // Greek lowercase & uppercase
    0x03B1: 'a', 0x0391: 'a', // α, Α
    0x03B2: 'b', 0x0392: 'b', // β, Β
    0x03B5: 'e', 0x0395: 'e', // ε, Ε
    0x03B6: 'z', 0x0396: 'z', // ζ, Ζ
    0x03B7: 'n', 0x0397: 'h', // η, Η
    0x03B9: 'i', 0x0399: 'i', // ι, Ι
    0x03BA: 'k', 0x039A: 'k', // κ, Κ
    0x03BC: 'm', 0x039C: 'm', // μ, Μ
    0x03BD: 'n', 0x039D: 'n', // ν, Ν
    0x03BF: 'o', 0x039F: 'o', // ο, Ο
    0x03C1: 'p', 0x03A1: 'p', // ρ, Ρ
    0x03C4: 't', 0x03A4: 't', // τ, Τ
    0x03C5: 'u', 0x03A5: 'y', // υ, Υ
    0x03C7: 'x', 0x03A7: 'x', // χ, Χ
  };

  /// Normalizes [input] and returns only the normalized string.
  String normalize(String input) => normalizeWithMeta(input).normalized;

  /// Normalizes [input] and records whether evasion characters were found.
  NormalizedText normalizeWithMeta(String input) {
    if (input.isEmpty) {
      return const NormalizedText(
        normalized: '',
        hadZeroWidth: false,
        hadConfusables: false,
      );
    }

    var hadZeroWidth = false;
    final withoutZeroWidth = input.replaceAllMapped(_zeroWidthRegex, (_) {
      hadZeroWidth = true;
      return '';
    });

    var hadConfusables = false;
    final buffer = StringBuffer();

    for (final rune in withoutZeroWidth.runes) {
      // Fold fullwidth ASCII (U+FF01..U+FF5E -> U+0021..U+007E).
      if (rune >= 0xFF01 && rune <= 0xFF5E) {
        buffer.writeCharCode(rune - 0xFEE0);
        continue;
      }

      // Fold smart quotes and dashes.
      switch (rune) {
        case 0x2018:
        case 0x2019:
          buffer.write("'");
          continue;
        case 0x201C:
        case 0x201D:
          buffer.write('"');
          continue;
        case 0x2013:
        case 0x2014:
          buffer.write('-');
          continue;
      }

      final mapped = _confusableMap[rune];
      if (mapped != null) {
        hadConfusables = true;
        buffer.write(mapped);
        continue;
      }

      buffer.writeCharCode(rune);
    }

    final collapsed =
        buffer
            .toString()
            .toLowerCase()
            .replaceAll(_compatSpaceRegex, ' ')
            .trim();

    return NormalizedText(
      normalized: collapsed,
      hadZeroWidth: hadZeroWidth,
      hadConfusables: hadConfusables,
    );
  }

  /// Returns `true` if [token] mixes Latin with Cyrillic or Greek characters.
  bool hasMixedScript(String token) {
    var hasLatin = false;
    var hasCyrillicOrGreek = false;

    for (final rune in token.runes) {
      if ((rune >= 0x0041 && rune <= 0x005A) ||
          (rune >= 0x0061 && rune <= 0x007A)) {
        hasLatin = true;
      } else if ((rune >= 0x0400 && rune <= 0x04FF) ||
          (rune >= 0x0370 && rune <= 0x03FF)) {
        hasCyrillicOrGreek = true;
      }
      if (hasLatin && hasCyrillicOrGreek) {
        return true;
      }
    }
    return false;
  }

  /// Folds common visual lookalikes in a domain host (`0/o`, `1/l/i`, `rn/m`,
  /// `vv/w`) for U11 edit-distance matching.
  String foldHostConfusables(String host) {
    return host
        .toLowerCase()
        .replaceAll('0', 'o')
        .replaceAll('1', 'i')
        .replaceAll('l', 'i')
        .replaceAll('rn', 'm')
        .replaceAll('vv', 'w');
  }
}
