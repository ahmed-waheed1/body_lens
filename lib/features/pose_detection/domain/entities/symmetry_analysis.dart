import 'package:flutter/foundation.dart';

@immutable
class SymmetryAnalysis {
  const SymmetryAnalysis({
    required this.armLengthDiffPct,
    required this.legLengthDiffPct,
    required this.shoulderBalance,
    required this.hipBalance,
    required this.overallScore,
  });

  /// Percentage difference between left and right (0 = perfect symmetry).
  final double armLengthDiffPct;
  final double legLengthDiffPct;

  /// 0–100, 100 = perfectly level.
  final double shoulderBalance;
  final double hipBalance;

  /// 0–100 composite score; higher is more symmetric.
  final double overallScore;

  Map<String, dynamic> toJson() => {
        'armLengthDiffPct': armLengthDiffPct,
        'legLengthDiffPct': legLengthDiffPct,
        'shoulderBalance': shoulderBalance,
        'hipBalance': hipBalance,
        'overallScore': overallScore,
      };

  factory SymmetryAnalysis.fromJson(Map<String, dynamic> json) =>
      SymmetryAnalysis(
        armLengthDiffPct: (json['armLengthDiffPct'] as num).toDouble(),
        legLengthDiffPct: (json['legLengthDiffPct'] as num).toDouble(),
        shoulderBalance: (json['shoulderBalance'] as num).toDouble(),
        hipBalance: (json['hipBalance'] as num).toDouble(),
        overallScore: (json['overallScore'] as num).toDouble(),
      );
}
