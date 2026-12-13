import 'package:scam_risk_engine/src/models/signal.dart';
import 'package:scam_risk_engine/src/risk_engine.dart';

/// Pure, deterministic risk-scoring rule interface.
abstract interface class RiskRule {
  /// Stable signal ID emitted by this rule (e.g. `U08`, `C04`).
  String get id;

  /// Category of signals emitted by this rule.
  SignalCategory get category;

  /// Evaluates [ctx] without I/O or randomness and returns emitted [Signal]s.
  List<Signal> evaluate(ScanContext ctx);
}
