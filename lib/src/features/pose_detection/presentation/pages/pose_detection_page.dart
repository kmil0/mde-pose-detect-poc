import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../controllers/pose_detection_controller.dart';
import '../painters/pose_painter.dart';
import '../widgets/message_state.dart';
import '../widgets/movement_instruction_card.dart';
import '../widgets/repetition_progress_ring.dart';
import '../widgets/top_status_bar.dart';

class PoseDetectionPage extends StatefulWidget {
  const PoseDetectionPage({required this.controller, super.key});

  final PoseDetectionController controller;

  @override
  State<PoseDetectionPage> createState() => _PoseDetectionPageState();
}

class _PoseDetectionPageState extends State<PoseDetectionPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.controller.initialize());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(widget.controller.handleLifecycle(state));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              _CameraLayer(controller: widget.controller),
              const _ReadabilityGradient(),
              SafeArea(
                minimum: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  children: [
                    TopStatusBar(controller: widget.controller),
                    const Spacer(),
                    MessageState(controller: widget.controller),
                    const SizedBox(height: 18),
                    RepetitionProgressRing(
                      repetitions: widget.controller.progress.repetitions,
                      goal: widget.controller.goal,
                      progress: widget.controller.goalProgress,
                    ),
                    const SizedBox(height: 18),
                    MovementInstructionCard(
                      progress: widget.controller.progress,
                      onReset: widget.controller.reset,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CameraLayer extends StatelessWidget {
  const _CameraLayer({required this.controller});

  final PoseDetectionController controller;

  @override
  Widget build(BuildContext context) {
    final cameraController = controller.cameraController;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return const ColoredBox(color: AppColors.background);
    }

    final previewSize = cameraController.value.previewSize;
    if (previewSize == null) return const SizedBox.shrink();
    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: previewSize.height,
                height: previewSize.width,
                child: CameraPreview(cameraController),
              ),
            ),
          ),
          if (controller.poseResult case final result?)
            CustomPaint(painter: PosePainter(result)),
        ],
      ),
    );
  }
}

class _ReadabilityGradient extends StatelessWidget {
  const _ReadabilityGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xC9000000),
            Color(0x18000000),
            Color(0x33000000),
            Color(0xE6000000),
          ],
          stops: [0, 0.28, 0.58, 1],
        ),
      ),
    );
  }
}
