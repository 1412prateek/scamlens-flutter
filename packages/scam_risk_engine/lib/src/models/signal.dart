import 'package:meta/meta.dart';

/// Signal category codes defined in `docs/risk-engine-spec.md`.
enum SignalCategory {
  /// URL structure / host / path signals (`U01`–`U14`).
  url,

  /// Domain age and threat-feed reputation signals (`D01`–`D05`).
  domain,

  /// Message content / social-engineering signals (`C01`–`C10`).
  content,

  /// Payment / UPI / token-fee signals (`P01`–`P03`).
  payment,

  /// Cross-category combination bonus (`X01`).
  combination,

  /// Informational signals with weight 0 (`I01`–`I03`).
  info,
}

/// Deterministic warning or info signal emitted by a risk rule.
@immutable
class Signal {
  /// Creates a [Signal].
  const Signal({
    required this.id,
    required this.category,
    required this.weight,
    required this.evidence,
    required this.explanationKey,
  });

  /// Stable rule/signal identifier (e.g. `U08`, `C04`, `P01`).
  final String id;

  /// Category of this signal.
  final SignalCategory category;

  /// Integer risk weight (`0` for info signals, `1..40` for risk signals).
  final int weight;

  /// Short, PII-free evidence string (never full message or query strings).
  final String evidence;

  /// ARB localization key for offline explanation templates.
  final String explanationKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Signal &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          category == other.category &&
          weight == other.weight &&
          evidence == other.evidence &&
          explanationKey == other.explanationKey;

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, category, weight, evidence, explanationKey);
}
