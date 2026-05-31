import 'package:body_lens/features/pose_detection/presentation/notifiers/live_pose_notifier.dart';
import 'package:body_lens/features/pose_detection/presentation/widgets/measurements_panel.dart';
import 'package:body_lens/features/pose_detection/presentation/widgets/pose_overlay_painter.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LiveCameraScreen extends ConsumerStatefulWidget {
  const LiveCameraScreen({super.key});

  @override
  ConsumerState<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends ConsumerState<LiveCameraScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(livePoseNotifierProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(livePoseNotifierProvider);
    final notifier = ref.read(livePoseNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Live Detection'),
        elevation: 0,
        actions: [
          if (state.isInitialized)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF00E5FF)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF00E5FF),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _CameraView(state: state, notifier: notifier),
          ),
          if (state.measurements != null)
            MeasurementsPanel(measurements: state.measurements!),
        ],
      ),
    );
  }
}

class _CameraView extends StatelessWidget {
  const _CameraView({required this.state, required this.notifier});

  final LivePoseState state;
  final LivePoseNotifier notifier;

  @override
  Widget build(BuildContext context) {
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

    final controller = notifier.controller;
    if (!state.isInitialized || controller == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF00E5FF)),
            SizedBox(height: 16),
            Text(
              'Initialising camera…',
              style: TextStyle(color: Colors.white60),
            ),
          ],
        ),
      );
    }

    final previewSize = controller.value.previewSize ?? const Size(480, 640);
    // ML Kit returns coordinates in native camera space (landscape);
    // swap dimensions to match portrait display orientation.
    final imageSize = Size(previewSize.height, previewSize.width);
    final isFront =
        controller.description.lensDirection == CameraLensDirection.front;

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(controller),
        if (state.poseResult != null)
          CustomPaint(
            painter: PoseOverlayPainter(
              poseResult: state.poseResult!,
              imageSize: imageSize,
              isMirrored: isFront,
            ),
          ),
        if (state.poseResult == null && state.isInitialized)
          const Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Point the camera at a person',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
