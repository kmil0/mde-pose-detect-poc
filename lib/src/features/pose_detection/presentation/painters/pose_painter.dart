import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/pose_detection_result.dart';

class PosePainter extends CustomPainter {
  const PosePainter(this.result);

  final PoseDetectionResult result;

  static const _connections = <(PoseJoint, PoseJoint)>[
    (PoseJoint.leftShoulder, PoseJoint.leftElbow),
    (PoseJoint.leftElbow, PoseJoint.leftWrist),
    (PoseJoint.rightShoulder, PoseJoint.rightElbow),
    (PoseJoint.rightElbow, PoseJoint.rightWrist),
    (PoseJoint.leftShoulder, PoseJoint.rightShoulder),
    (PoseJoint.leftShoulder, PoseJoint.leftHip),
    (PoseJoint.rightShoulder, PoseJoint.rightHip),
    (PoseJoint.leftHip, PoseJoint.rightHip),
    (PoseJoint.leftHip, PoseJoint.leftKnee),
    (PoseJoint.leftKnee, PoseJoint.leftAnkle),
    (PoseJoint.rightHip, PoseJoint.rightKnee),
    (PoseJoint.rightKnee, PoseJoint.rightAnkle),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.9)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final pointPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    for (final connection in _connections) {
      final start = result[connection.$1];
      final end = result[connection.$2];
      if (start == null || end == null) continue;
      if (start.confidence < 0.5 || end.confidence < 0.5) continue;
      canvas.drawLine(
        _translate(start, size),
        _translate(end, size),
        linePaint,
      );
    }

    for (final point in result.landmarks.values) {
      if (point.confidence < 0.5) continue;
      canvas.drawCircle(_translate(point, size), 5, pointPaint);
    }
  }

  Offset _translate(PosePoint point, Size canvasSize) {
    final isSideways =
        result.rotationDegrees == 90 || result.rotationDegrees == 270;
    final sourceSize = isSideways
        ? Size(result.imageHeight, result.imageWidth)
        : Size(result.imageWidth, result.imageHeight);
    final scale = math.max(
      canvasSize.width / sourceSize.width,
      canvasSize.height / sourceSize.height,
    );
    final offset = Offset(
      (canvasSize.width - sourceSize.width * scale) / 2,
      (canvasSize.height - sourceSize.height * scale) / 2,
    );

    var x = point.x;
    final y = point.y;
    if (result.rotationDegrees == 270 ||
        (!isSideways && result.isFrontFacing)) {
      x = sourceSize.width - x;
    }
    return Offset(x * scale + offset.dx, y * scale + offset.dy);
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) =>
      oldDelegate.result != result;
}
