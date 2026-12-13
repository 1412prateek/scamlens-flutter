import 'package:flutter/material.dart';
import 'package:scam_risk_engine/scam_risk_engine.dart';

/// Visual styling pair for a single [RiskVerdict].
@immutable
class VerdictStyle {
  /// Creates a [VerdictStyle].
  const VerdictStyle({
    required this.color,
    required this.onColor,
    required this.containerColor,
    required this.icon,
  });

  /// Linearly interpolates between two [VerdictStyle] instances.
  factory VerdictStyle.lerp(VerdictStyle a, VerdictStyle b, double t) {
    return VerdictStyle(
      color: Color.lerp(a.color, b.color, t) ?? a.color,
      onColor: Color.lerp(a.onColor, b.onColor, t) ?? a.onColor,
      containerColor:
          Color.lerp(a.containerColor, b.containerColor, t) ?? a.containerColor,
      icon: t < 0.5 ? a.icon : b.icon,
    );
  }

  /// Primary semantic accent color for this verdict.
  final Color color;

  /// Foreground color on [color].
  final Color onColor;

  /// Tinted surface color for verdict banners and badges.
  final Color containerColor;

  /// Icon paired with the verdict label (never color alone).
  final IconData icon;
}

/// Fixed semantic verdict tokens (never overridden by dynamic color).
@immutable
class VerdictColors extends ThemeExtension<VerdictColors> {
  /// Creates a [VerdictColors] extension.
  const VerdictColors({
    required this.confirmedThreat,
    required this.highRisk,
    required this.suspicious,
    required this.lowSignals,
    required this.unknown,
  });

  /// Light-mode semantic verdict tokens.
  static const VerdictColors light = VerdictColors(
    confirmedThreat: VerdictStyle(
      color: Color(0xFFB3261E),
      onColor: Color(0xFFFFFFFF),
      containerColor: Color(0xFFF9DEDC),
      icon: Icons.gpp_bad_rounded,
    ),
    highRisk: VerdictStyle(
      color: Color(0xFFC2410C),
      onColor: Color(0xFFFFFFFF),
      containerColor: Color(0xFFFFEDD5),
      icon: Icons.warning_amber_rounded,
    ),
    suspicious: VerdictStyle(
      color: Color(0xFFB45309),
      onColor: Color(0xFFFFFFFF),
      containerColor: Color(0xFFFEF3C7),
      icon: Icons.report_problem_outlined,
    ),
    lowSignals: VerdictStyle(
      color: Color(0xFF0F766E),
      onColor: Color(0xFFFFFFFF),
      containerColor: Color(0xFFCCFBF1),
      icon: Icons.verified_user_outlined,
    ),
    unknown: VerdictStyle(
      color: Color(0xFF475569),
      onColor: Color(0xFFFFFFFF),
      containerColor: Color(0xFFE2E8F0),
      icon: Icons.help_outline_rounded,
    ),
  );

  /// Dark-mode semantic verdict tokens.
  static const VerdictColors dark = VerdictColors(
    confirmedThreat: VerdictStyle(
      color: Color(0xFFF2B8B5),
      onColor: Color(0xFF601410),
      containerColor: Color(0xFF8C1D18),
      icon: Icons.gpp_bad_rounded,
    ),
    highRisk: VerdictStyle(
      color: Color(0xFFFDBA74),
      onColor: Color(0xFF431407),
      containerColor: Color(0xFF9A3412),
      icon: Icons.warning_amber_rounded,
    ),
    suspicious: VerdictStyle(
      color: Color(0xFFFCD34D),
      onColor: Color(0xFF451A03),
      containerColor: Color(0xFF92400E),
      icon: Icons.report_problem_outlined,
    ),
    lowSignals: VerdictStyle(
      color: Color(0xFF5EEAD4),
      onColor: Color(0xFF042F2E),
      containerColor: Color(0xFF115E59),
      icon: Icons.verified_user_outlined,
    ),
    unknown: VerdictStyle(
      color: Color(0xFFCBD5E1),
      onColor: Color(0xFF0F172A),
      containerColor: Color(0xFF334155),
      icon: Icons.help_outline_rounded,
    ),
  );

  /// Style for [RiskVerdict.confirmedThreat].
  final VerdictStyle confirmedThreat;

  /// Style for [RiskVerdict.highRisk].
  final VerdictStyle highRisk;

  /// Style for [RiskVerdict.suspicious].
  final VerdictStyle suspicious;

  /// Style for [RiskVerdict.lowSignals].
  final VerdictStyle lowSignals;

  /// Style for [RiskVerdict.unknown].
  final VerdictStyle unknown;

  /// Resolves the [VerdictStyle] for a given [RiskVerdict].
  VerdictStyle styleFor(RiskVerdict verdict) => switch (verdict) {
    RiskVerdict.confirmedThreat => confirmedThreat,
    RiskVerdict.highRisk => highRisk,
    RiskVerdict.suspicious => suspicious,
    RiskVerdict.lowSignals => lowSignals,
    RiskVerdict.unknown => unknown,
  };

  @override
  VerdictColors copyWith({
    VerdictStyle? confirmedThreat,
    VerdictStyle? highRisk,
    VerdictStyle? suspicious,
    VerdictStyle? lowSignals,
    VerdictStyle? unknown,
  }) {
    return VerdictColors(
      confirmedThreat: confirmedThreat ?? this.confirmedThreat,
      highRisk: highRisk ?? this.highRisk,
      suspicious: suspicious ?? this.suspicious,
      lowSignals: lowSignals ?? this.lowSignals,
      unknown: unknown ?? this.unknown,
    );
  }

  @override
  VerdictColors lerp(covariant VerdictColors? other, double t) {
    if (other == null) return this;
    return VerdictColors(
      confirmedThreat: VerdictStyle.lerp(
        confirmedThreat,
        other.confirmedThreat,
        t,
      ),
      highRisk: VerdictStyle.lerp(highRisk, other.highRisk, t),
      suspicious: VerdictStyle.lerp(suspicious, other.suspicious, t),
      lowSignals: VerdictStyle.lerp(lowSignals, other.lowSignals, t),
      unknown: VerdictStyle.lerp(unknown, other.unknown, t),
    );
  }
}
