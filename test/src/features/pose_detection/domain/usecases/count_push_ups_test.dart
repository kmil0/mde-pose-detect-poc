import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:poc_detection/src/features/pose_detection/domain/entities/pose_detection_result.dart';
import 'package:poc_detection/src/features/pose_detection/domain/entities/push_up_progress.dart';
import 'package:poc_detection/src/features/pose_detection/domain/usecases/count_push_ups.dart';

void main() {
  group('CountPushUps', () {
    late CountPushUps countPushUps;

    setUp(() {
      countPushUps = CountPushUps(stableFramesRequired: 2);
    });

    test('counts only after a stable down-to-up movement', () {
      countPushUps(_pose(elbowAngle: 170));
      var progress = countPushUps(_pose(elbowAngle: 170));
      expect(progress.phase, PushUpPhase.up);
      expect(progress.repetitions, 0);

      countPushUps(_pose(elbowAngle: 85));
      progress = countPushUps(_pose(elbowAngle: 85));
      expect(progress.phase, PushUpPhase.down);
      expect(progress.repetitions, 0);

      countPushUps(_pose(elbowAngle: 165));
      progress = countPushUps(_pose(elbowAngle: 165));
      expect(progress.phase, PushUpPhase.up);
      expect(progress.repetitions, 1);
    });

    test('does not count repeatedly while arms remain extended', () {
      countPushUps(_pose(elbowAngle: 80));
      countPushUps(_pose(elbowAngle: 80));
      countPushUps(_pose(elbowAngle: 170));
      countPushUps(_pose(elbowAngle: 170));

      for (var index = 0; index < 8; index++) {
        countPushUps(_pose(elbowAngle: 170));
      }

      expect(countPushUps(_pose(elbowAngle: 170)).repetitions, 1);
    });

    test('ignores low-confidence landmarks', () {
      final progress = countPushUps(_pose(elbowAngle: 85, confidence: 0.3));

      expect(progress.hasReliablePose, isFalse);
      expect(progress.feedback, PushUpFeedback.findBody);
      expect(progress.repetitions, 0);
    });

    test('requires a straight shoulder-hip-ankle line', () {
      final progress = countPushUps(_pose(elbowAngle: 85, straightBody: false));

      expect(progress.hasReliablePose, isFalse);
      expect(progress.feedback, PushUpFeedback.straightenBody);
      expect(progress.repetitions, 0);
    });

    test('reset clears count and movement phase', () {
      countPushUps(_pose(elbowAngle: 80));
      countPushUps(_pose(elbowAngle: 80));
      countPushUps(_pose(elbowAngle: 170));
      countPushUps(_pose(elbowAngle: 170));

      final progress = countPushUps.reset();

      expect(progress.repetitions, 0);
      expect(progress.phase, PushUpPhase.searching);
    });
  });
}

PoseDetectionResult _pose({
  required double elbowAngle,
  double confidence = 0.95,
  bool straightBody = true,
}) {
  final radians = elbowAngle * math.pi / 180;
  return PoseDetectionResult(
    imageWidth: 640,
    imageHeight: 480,
    rotationDegrees: 90,
    isFrontFacing: false,
    landmarks: {
      PoseJoint.leftElbow: PosePoint(x: 0, y: 0, confidence: confidence),
      PoseJoint.leftShoulder: PosePoint(x: 1, y: 0, confidence: confidence),
      PoseJoint.leftWrist: PosePoint(
        x: math.cos(radians),
        y: math.sin(radians),
        confidence: confidence,
      ),
      PoseJoint.leftHip: PosePoint(x: 2, y: 0, confidence: confidence),
      PoseJoint.leftAnkle: PosePoint(
        x: straightBody ? 3 : 2,
        y: straightBody ? 0 : 1,
        confidence: confidence,
      ),
    },
  );
}
