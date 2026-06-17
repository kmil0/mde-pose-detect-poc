import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class RepetitionProgressRing extends StatelessWidget {
  const RepetitionProgressRing({
    required this.repetitions,
    required this.goal,
    required this.progress,
    super.key,
  });

  final int repetitions;
  final int goal;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$repetitions flexiones de una meta de $goal',
      child: SizedBox.square(
        dimension: 188,
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          tween: Tween(end: progress),
          builder: (context, value, child) {
            return Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: value,
                  strokeWidth: 13,
                  strokeCap: StrokeCap.round,
                  color: AppColors.secondary,
                  backgroundColor: AppColors.neutral.withValues(alpha: 0.28),
                ),
                child!,
              ],
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$repetitions',
                style: const TextStyle(
                  color: AppColors.onDark,
                  fontSize: 72,
                  height: 0.9,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'META $goal',
                style: TextStyle(
                  color: AppColors.onDark.withValues(alpha: 0.72),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
