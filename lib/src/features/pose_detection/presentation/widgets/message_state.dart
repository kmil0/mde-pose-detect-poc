import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../controllers/pose_detection_controller.dart';

class MessageState extends StatelessWidget {
  const MessageState({required this.controller, super.key});

  final PoseDetectionController controller;

  @override
  Widget build(BuildContext context) {
    final (message, color, showSpinner) = switch (controller.status) {
      PoseDetectionViewStatus.initializing => (
        'Preparando cámara…',
        AppColors.primary,
        true,
      ),
      PoseDetectionViewStatus.permissionDenied => (
        controller.errorMessage ?? 'Se requiere acceso a la cámara',
        AppColors.tertiary,
        false,
      ),
      PoseDetectionViewStatus.noCamera => (
        'No se encontró una cámara disponible',
        AppColors.tertiary,
        false,
      ),
      PoseDetectionViewStatus.error => (
        controller.errorMessage ?? 'Ocurrió un error inesperado',
        AppColors.tertiary,
        false,
      ),
      PoseDetectionViewStatus.ready => ('', AppColors.secondary, false),
    };

    if (message.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showSpinner) ...[
            SizedBox.square(
              dimension: 15,
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            ),
            const SizedBox(width: 9),
          ],
          Flexible(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
