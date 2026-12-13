import 'dart:convert';
import 'dart:io';

import 'package:scam_risk_engine/scam_risk_engine.dart';

void main() {
  final file = File('test/corpus/samples.json');
  final rawList = jsonDecode(file.readAsStringSync()) as List<dynamic>;
  const engine = ScamRiskEngine();

  var tp = 0;
  var fp = 0;
  var tn = 0;
  var fn = 0;

  for (final item in rawList) {
    final map = item as Map<String, dynamic>;
    final label = map['label'] as String;
    final text = map['text'] as String;
    final assessment = engine.assess(ScanContext.fromText(text));
    final predictedPositive =
        assessment.verdict == RiskVerdict.suspicious ||
        assessment.verdict == RiskVerdict.highRisk ||
        assessment.verdict == RiskVerdict.confirmedThreat;

    if (label == 'malicious' && predictedPositive) tp++;
    if (label == 'benign' && predictedPositive) fp++;
    if (label == 'benign' && !predictedPositive) tn++;
    if (label == 'malicious' && !predictedPositive) fn++;
  }

  final precision = tp + fp == 0 ? 0.0 : tp / (tp + fp);
  final recall = tp + fn == 0 ? 0.0 : tp / (tp + fn);

  stdout
    ..writeln('Samples   : ${rawList.length}')
    ..writeln('TP=$tp FP=$fp TN=$tn FN=$fn')
    ..writeln('Precision : ${(precision * 100).toStringAsFixed(1)}%')
    ..writeln('Recall    : ${(recall * 100).toStringAsFixed(1)}%');
}
