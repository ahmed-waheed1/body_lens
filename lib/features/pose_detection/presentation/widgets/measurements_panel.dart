import 'package:body_lens/features/pose_detection/domain/entities/body_measurements.dart';
import 'package:body_lens/features/pose_detection/domain/entities/posture_analysis.dart';
import 'package:body_lens/features/pose_detection/domain/entities/symmetry_analysis.dart';
import 'package:flutter/material.dart';

class MeasurementsPanel extends StatelessWidget {
  const MeasurementsPanel({
    super.key,
    required this.measurements,
    this.symmetry,
    this.posture,
  });

  final BodyMeasurements measurements;
  final SymmetryAnalysis? symmetry;
  final PostureAnalysis? posture;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 320),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.85),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _handle(),
            _section('Measurements', _measurementChips()),
            if (symmetry != null) ...[
              const SizedBox(height: 12),
              _section('Symmetry', _symmetrySection(symmetry!)),
            ],
            if (posture != null) ...[
              const SizedBox(height: 12),
              _section('Posture', _postureSection(posture!)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _handle() => Center(
        child: Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );

  Widget _section(String title, Widget content) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          content,
        ],
      );

  Widget _measurementChips() => Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          _Chip('Shoulder', _pct(measurements.shoulderWidth)),
          _Chip('Hip', _pct(measurements.hipWidth)),
          _Chip('S/H', measurements.shoulderToHipRatio.toStringAsFixed(2)),
          _Chip('Torso', _pct(measurements.torsoLength)),
          _Chip('L Arm', _pct(measurements.leftArmLength)),
          _Chip('R Arm', _pct(measurements.rightArmLength)),
          _Chip('L Leg', _pct(measurements.leftLegLength)),
          _Chip('R Leg', _pct(measurements.rightLegLength)),
          if (measurements.leftKneeAngle != null)
            _Chip('L Knee', _deg(measurements.leftKneeAngle!), isAngle: true),
          if (measurements.rightKneeAngle != null)
            _Chip('R Knee', _deg(measurements.rightKneeAngle!), isAngle: true),
          if (measurements.leftElbowAngle != null)
            _Chip('L Elbow', _deg(measurements.leftElbowAngle!), isAngle: true),
          if (measurements.rightElbowAngle != null)
            _Chip('R Elbow', _deg(measurements.rightElbowAngle!), isAngle: true),
        ],
      );

  Widget _symmetrySection(SymmetryAnalysis s) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ScoreBar(score: s.overallScore, color: const Color(0xFF64B5F6)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Chip('Arm Diff', '${s.armLengthDiffPct.toStringAsFixed(1)}%'),
              _Chip('Leg Diff', '${s.legLengthDiffPct.toStringAsFixed(1)}%'),
              _Chip('Shoulder', '${s.shoulderBalance.toStringAsFixed(0)}/100'),
              _Chip('Hip', '${s.hipBalance.toStringAsFixed(0)}/100'),
            ],
          ),
        ],
      );

  Widget _postureSection(PostureAnalysis p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ScoreBar(score: p.score, color: const Color(0xFF81C784)),
          const SizedBox(height: 6),
          if (p.isGood)
            const Row(
              children: [
                Icon(Icons.check_circle_outline,
                    color: Color(0xFF81C784), size: 16),
                SizedBox(width: 6),
                Text('Good posture detected',
                    style: TextStyle(color: Color(0xFF81C784), fontSize: 12)),
              ],
            )
          else
            Column(
              children: p.issues
                  .map((issue) => _IssueRow(issue: issue))
                  .toList(),
            ),
        ],
      );

  String _pct(double v) => '${(v * 100).toStringAsFixed(1)}%';
  String _deg(double v) => '${v.toStringAsFixed(1)}°';
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({required this.score, required this.color});
  final double score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: score / 100,
              backgroundColor: Colors.white12,
              color: color,
              minHeight: 6,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${score.toStringAsFixed(0)}/100',
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _IssueRow extends StatelessWidget {
  const _IssueRow({required this.issue});
  final PostureIssue issue;

  @override
  Widget build(BuildContext context) {
    final color = issue.severity == IssueSeverity.moderate
        ? const Color(0xFFEF5350)
        : const Color(0xFFFFB74D);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: color, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              issue.name,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.value, {this.isAngle = false});
  final String label;
  final String value;
  final bool isAngle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 10)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: isAngle ? const Color(0xFF00E5FF) : Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
