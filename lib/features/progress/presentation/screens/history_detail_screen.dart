import 'dart:io';

import 'package:body_lens/features/pose_detection/presentation/widgets/measurements_panel.dart';
import 'package:body_lens/features/progress/domain/entities/analysis_record.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HistoryDetailScreen extends StatelessWidget {
  const HistoryDetailScreen({super.key, required this.record});

  final AnalysisRecord record;

  @override
  Widget build(BuildContext context) {
    final file = File(record.imagePath);
    final dateStr =
        DateFormat('MMM d, yyyy • h:mm a').format(record.createdAt);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(dateStr,
            style: const TextStyle(fontSize: 14, color: Colors.white70)),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: file.existsSync()
                ? Image.file(file, fit: BoxFit.contain, width: double.infinity)
                : const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image_outlined,
                            color: Colors.white24, size: 64),
                        SizedBox(height: 8),
                        Text('Image no longer available',
                            style: TextStyle(color: Colors.white38)),
                      ],
                    ),
                  ),
          ),
          MeasurementsPanel(
            measurements: record.measurements,
            symmetry: record.symmetry,
            posture: record.posture,
          ),
        ],
      ),
    );
  }
}
