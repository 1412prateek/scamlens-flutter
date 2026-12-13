import 'package:scam_risk_engine/src/normalizer/text_normalizer.dart';
import 'package:test/test.dart';

void main() {
  const normalizer = TextNormalizer();

  group('TextNormalizer', () {
    test('strips zero-width and RTL override characters', () {
      const input = 'b\u200Bi\u200Ct.ly/\u202Epay\uFEFF';
      expect(normalizer.normalize(input), 'bit.ly/pay');
    });

    test('folds fullwidth ASCII and compatibility spaces', () {
      const input = 'ＨＴＴＰＳ：\u3000／／ＳＢＩ．ＣＯＭ\u00A0\u2003login';
      expect(normalizer.normalize(input), 'https: //sbi.com login');
    });

    test('folds Cyrillic and Greek homoglyphs to Latin', () {
      // Cyrillic 'а' (U+0430), 'о' (U+043E), 'е' (U+0435), Greek 'α' (U+03B1)
      const input = '\u0430mazon-\u043Effer.t\u043Ep \u03B1xis';
      final result = normalizer.normalizeWithMeta(input);

      expect(result.normalized, 'amazon-offer.top axis');
      expect(result.hadConfusables, isTrue);
    });

    test('preserves Devanagari Hindi text and collapses whitespace', () {
      const input = '  आपका   खाता  बंद हो   जाएगा  ';
      expect(normalizer.normalize(input), 'आपका खाता बंद हो जाएगा');
    });

    test('detects mixed-script tokens for IDN/evasion checks', () {
      // Cyrillic 'а' mixed with Latin 'mazon'
      expect(normalizer.hasMixedScript('\u0430mazon'), isTrue);
      expect(normalizer.hasMixedScript('amazon'), isFalse);
      expect(normalizer.hasMixedScript('खाता'), isFalse);
    });

    test('folds host confusables for lookalike matching (U11)', () {
      expect(normalizer.foldHostConfusables('sb1-0nline'), 'sbi-oniine');
      expect(normalizer.foldHostConfusables('arnazon'), 'amazon');
      expect(normalizer.foldHostConfusables('vvhatsapp'), 'whatsapp');
    });
  });
}
