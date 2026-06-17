import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../controllers/pose_detection_controller.dart';

class TopStatusBar extends StatelessWidget {
  const TopStatusBar({required this.controller, super.key});

  final PoseDetectionController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
          child: const Icon(Icons.fitness_center_rounded, size: 22),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'POSE DETECTION',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'Mantén todo el cuerpo en cámara',
                style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Cambiar cámara',
          onPressed: controller.canSwitchCamera
              ? () => unawaited(controller.switchCamera())
              : null,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary.withValues(alpha: 0.25),
            foregroundColor: AppColors.onDark,
            disabledBackgroundColor: AppColors.neutral.withValues(alpha: 0.16),
          ),
          icon: controller.isChangingCamera
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.cameraswitch_rounded),
        ),
      ],
    );
  }
}
