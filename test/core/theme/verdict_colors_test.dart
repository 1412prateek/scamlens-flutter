import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_risk_engine/scam_risk_engine.dart';
import 'package:scamlens/core/theme/app_theme.dart';
import 'package:scamlens/core/theme/verdict_colors.dart';

void main() {
  group('VerdictColors', () {
    test('light and dark themes register VerdictColors extension', () {
      expect(AppTheme.light().extension<VerdictColors>(), VerdictColors.light);
      expect(AppTheme.dark().extension<VerdictColors>(), VerdictColors.dark);
    });

    test('styleFor resolves every RiskVerdict with an icon', () {
      for (final verdict in RiskVerdict.values) {
        final lightStyle = VerdictColors.light.styleFor(verdict);
        final darkStyle = VerdictColors.dark.styleFor(verdict);

        expect(lightStyle.icon, isA<IconData>());
        expect(darkStyle.icon, isA<IconData>());
      }
    });

    test('lerp interpolates colors between light and dark', () {
      final mid = VerdictColors.light.lerp(VerdictColors.dark, 0.5);

      expect(
        mid.confirmedThreat.color,
        Color.lerp(
          VerdictColors.light.confirmedThreat.color,
          VerdictColors.dark.confirmedThreat.color,
          0.5,
        ),
      );
    });
  });
}
