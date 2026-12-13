import 'dart:io';

import 'package:scam_risk_engine/scam_risk_engine.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run bin/scan.dart "<message or URL>"');
    exitCode = 64;
    return;
  }

  final input = args.join(' ');
  const engine = ScamRiskEngine();
  final ctx = ScanContext.fromText(input);
  final assessment = engine.assess(ctx);

  stdout
    ..writeln('Verdict : ${assessment.verdict.name}')
    ..writeln('Score   : ${assessment.score}/100')
    ..writeln('Engine  : ${assessment.engineVersion}')
    ..writeln('Signals :');

  for (final signal in assessment.signals) {
    stdout.writeln(
      '  - [${signal.id}] (${signal.category.name}, +${signal.weight}) '
      '${signal.evidence}',
    );
  }
}
