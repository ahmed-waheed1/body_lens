import 'dart:ui' as ui;

import 'package:body_lens/core/result/result.dart';
import 'package:body_lens/features/background_image/domain/usecases/pick_image_use_case.dart';
import 'package:body_lens/features/background_image/presentation/providers/image_providers.dart';
import 'package:body_lens/features/pose_detection/presentation/notifiers/image_pose_notifier.dart';
import 'package:body_lens/features/pose_detection/presentation/widgets/measurements_panel.dart';
import 'package:body_lens/features/pose_detection/presentation/widgets/pose_overlay_painter.dart';
import 'package:body_lens/features/progress/presentation/screens/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class ImageAnalysisScreen extends ConsumerStatefulWidget {
  const ImageAnalysisScreen({super.key});

  @override
  ConsumerState<ImageAnalysisScreen> createState() =>
      _ImageAnalysisScreenState();
}

class _ImageAnalysisScreenState extends ConsumerState<ImageAnalysisScreen> {
  final _repaintKey = GlobalKey();
  final _imageKey = GlobalKey();
  final _transform = TransformationController();
  OverlayEntry? _tooltipEntry;

  @override
  void dispose() {
    _transform.dispose();
    _tooltipEntry?.remove();
    _tooltipEntry = null;
    super.dispose();
  }

  Future<void> _export() async {
    final boundary =
        _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    try {
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      await Gal.putImageBytes(bytes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved to gallery'),
            backgroundColor: Color(0xFF1B5E20),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red.shade900,
          ),
        );
      }
    }
  }

  void _onTapUp(TapUpDetails details) {
    final state = ref.read(imagePoseNotifierProvider);
    if (state.poseResult == null) return;

    final box = _imageKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    // globalToLocal accounts for the InteractiveViewer's transform,
    // mapping to the Stack's unscaled local coordinate space.
    final contentPos = box.globalToLocal(details.globalPosition);

    final poseResult = state.poseResult!;
    final imageSize = Size(poseResult.imageWidth, poseResult.imageHeight);
    final widgetSize = box.size;

    PoseLandmarkType? closest;
    double minDist = double.infinity;

    for (final entry in poseResult.landmarks.entries) {
      final lm = entry.value;
      if (lm.likelihood < 0.5) continue;
      final offset = PoseOverlayPainter.landmarkToCanvas(
        x: lm.x,
        y: lm.y,
        imageSize: imageSize,
        canvasSize: widgetSize,
      );
      final dist = (offset - contentPos).distance;
      if (dist < minDist) {
        minDist = dist;
        closest = entry.key;
      }
    }

    if (closest == null || minDist > 40) return;
    final lm = poseResult.get(closest)!;
    _showTooltip(details.globalPosition, closest.name, lm.likelihood);
  }

  void _showTooltip(Offset globalPos, String name, double likelihood) {
    _tooltipEntry?.remove();
    _tooltipEntry = null;

    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (ctx) => Positioned(
        left: (globalPos.dx - 70).clamp(8.0, double.infinity),
        top: (globalPos.dy - 72).clamp(8.0, double.infinity),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF00E5FF)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.replaceAll('_', ' ').toLowerCase(),
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  '${(likelihood * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Color(0xFF00E5FF),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    _tooltipEntry = entry;
    overlay.insert(entry);

    Future.delayed(const Duration(seconds: 2), () {
      _tooltipEntry?.remove();
      _tooltipEntry = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(imagePoseNotifierProvider);
    final notifier = ref.read(imagePoseNotifierProvider.notifier);
    final pickUseCase = ref.read(pickImageUseCaseProvider);

    Future<void> pick(ImageSourceType source) async {
      final result = await pickUseCase(source);
      if (result case Ok(:final value)) {
        await notifier.analyze(value);
      }
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Pose Analysis'),
        elevation: 0,
        actions: [
          if (state.hasResult) ...[
            IconButton(
              icon: Icon(
                state.showOverlay
                    ? Icons.visibility
                    : Icons.visibility_off,
                color: Colors.white70,
              ),
              tooltip: 'Toggle overlay',
              onPressed: notifier.toggleOverlay,
            ),
            IconButton(
              icon: const Icon(Icons.save_alt, color: Colors.white70),
              tooltip: 'Save to gallery',
              onPressed: _export,
            ),
          ],
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white70),
            tooltip: 'History',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildImageArea(state)),
          if (state.measurements != null)
            MeasurementsPanel(
              measurements: state.measurements!,
              symmetry: state.symmetry,
              posture: state.posture,
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          child: Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  enabled: !state.isProcessing,
                  onTap: () => pick(ImageSourceType.gallery),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.camera_alt_outlined,
                  label: 'Camera',
                  enabled: !state.isProcessing,
                  onTap: () => pick(ImageSourceType.camera),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageArea(ImagePoseState state) {
    if (state.isProcessing) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF00E5FF)),
            SizedBox(height: 16),
            Text('Analysing pose…',
                style: TextStyle(color: Colors.white60)),
          ],
        ),
      );
    }

    if (state.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            state.errorMessage!,
            style: const TextStyle(color: Colors.redAccent),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (state.image == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.accessibility_new, size: 80, color: Colors.white12),
            SizedBox(height: 16),
            Text(
              'Pick a photo to analyse your pose',
              style: TextStyle(color: Colors.white38),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTapUp: state.poseResult != null ? _onTapUp : null,
      child: InteractiveViewer(
        transformationController: _transform,
        minScale: 0.8,
        maxScale: 4.0,
        child: RepaintBoundary(
          key: _repaintKey,
          child: Stack(
            key: _imageKey,
            fit: StackFit.expand,
            children: [
              Image.file(state.image!, fit: BoxFit.fill),
              if (state.poseResult != null)
                CustomPaint(
                  painter: PoseOverlayPainter(
                    poseResult: state.poseResult!,
                    imageSize: Size(
                      state.poseResult!.imageWidth,
                      state.poseResult!.imageHeight,
                    ),
                    showOverlay: state.showOverlay,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.4,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF00E5FF).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF00E5FF)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF00E5FF), size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
