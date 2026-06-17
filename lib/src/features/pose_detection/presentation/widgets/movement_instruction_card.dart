import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/push_up_progress.dart';

class MovementInstructionCard extends StatelessWidget {
  const MovementInstructionCard({
    required this.progress,
    required this.onReset,
    super.key,
  });

  final PushUpProgress progress;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final (icon, title, detail, color) = switch (progress.feedback) {
      PushUpFeedback.findBody => (
        Icons.accessibility_new_rounded,
        'Ubícate de lado',
        'Deben verse hombros, cadera y tobillos.',
        AppColors.tertiary,
      ),
      PushUpFeedback.straightenBody => (
        Icons.straighten_rounded,
        'Alinea tu cuerpo',
        'Mantén hombros, cadera y tobillos en línea.',
        AppColors.tertiary,
      ),
      PushUpFeedback.lowerBody => (
        Icons.south_rounded,
        'Baja',
        'Flexiona los codos hasta acercarte a 90°.',
        AppColors.secondary,
      ),
      PushUpFeedback.pushUp => (
        Icons.north_rounded,
        'Sube',
        'Extiende los brazos para completar la repetición.',
        AppColors.secondary,
      ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: TextStyle(
                    color: AppColors.onDark.withValues(alpha: 0.64),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Reiniciar contador',
            onPressed: onReset,
            color: AppColors.neutral,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
    );
  }
}
