import 'package:flutter/foundation.dart';

enum IssueSeverity { mild, moderate }

@immutable
class PostureIssue {
  const PostureIssue({
    required this.name,
    required this.description,
    required this.severity,
  });

  final String name;
  final String description;
  final IssueSeverity severity;

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'severity': severity.name,
      };

  factory PostureIssue.fromJson(Map<String, dynamic> json) => PostureIssue(
        name: json['name'] as String,
        description: json['description'] as String,
        severity: IssueSeverity.values.byName(json['severity'] as String),
      );
}

@immutable
class PostureAnalysis {
  const PostureAnalysis({required this.issues, required this.score});

  final List<PostureIssue> issues;

  /// 0–100; higher is better posture.
  final double score;

  bool get isGood => score >= 80;

  Map<String, dynamic> toJson() => {
        'issues': issues.map((i) => i.toJson()).toList(),
        'score': score,
      };

  factory PostureAnalysis.fromJson(Map<String, dynamic> json) =>
      PostureAnalysis(
        issues: (json['issues'] as List)
            .map((e) => PostureIssue.fromJson(e as Map<String, dynamic>))
            .toList(),
        score: (json['score'] as num).toDouble(),
      );
}
