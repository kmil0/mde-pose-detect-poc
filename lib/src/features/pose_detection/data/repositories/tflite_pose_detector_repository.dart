import 'package:pose_detection/pose_detection.dart' as tflite;

import '../../domain/entities/camera_frame.dart';
import '../../domain/entities/pose_detection_result.dart';
import '../../domain/repositories/pose_detector_repository.dart';
import '../services/tflite_pose_detection_service.dart';

class TflitePoseDetectorRepository implements PoseDetectorRepository {
  const TflitePoseDetectorRepository({required this.service});

  final TflitePoseDetectionService service;

  @override
  Future<PoseDetectionResult?> detect(CameraFrame frame) async {
    final poses = await service.detect(frame);
    if (poses.isEmpty) return null;

    final pose = poses.reduce(
      (current, candidate) =>
          _area(candidate) > _area(current) ? candidate : current,
    );
    final landmarks = <PoseJoint, PosePoint>{};
    for (final mapping in _landmarkMappings.entries) {
      final landmark = pose.getLandmark(mapping.value);
      if (landmark == null) continue;
      landmarks[mapping.key] = PosePoint(
        x: landmark.x,
        y: landmark.y,
        confidence: landmark.visibility,
      );
    }

    return PoseDetectionResult(
      landmarks: landmarks,
      imageWidth: pose.imageWidth.toDouble(),
      imageHeight: pose.imageHeight.toDouble(),
      rotationDegrees: 0,
      isFrontFacing: frame.isFrontFacing,
    );
  }

  double _area(tflite.Pose pose) =>
      pose.boundingBox.width * pose.boundingBox.height;

  @override
  Future<void> close() => service.close();
}

const _landmarkMappings = <PoseJoint, tflite.PoseLandmarkType>{
  PoseJoint.leftShoulder: tflite.PoseLandmarkType.leftShoulder,
  PoseJoint.leftElbow: tflite.PoseLandmarkType.leftElbow,
  PoseJoint.leftWrist: tflite.PoseLandmarkType.leftWrist,
  PoseJoint.leftHip: tflite.PoseLandmarkType.leftHip,
  PoseJoint.leftKnee: tflite.PoseLandmarkType.leftKnee,
  PoseJoint.leftAnkle: tflite.PoseLandmarkType.leftAnkle,
  PoseJoint.rightShoulder: tflite.PoseLandmarkType.rightShoulder,
  PoseJoint.rightElbow: tflite.PoseLandmarkType.rightElbow,
  PoseJoint.rightWrist: tflite.PoseLandmarkType.rightWrist,
  PoseJoint.rightHip: tflite.PoseLandmarkType.rightHip,
  PoseJoint.rightKnee: tflite.PoseLandmarkType.rightKnee,
  PoseJoint.rightAnkle: tflite.PoseLandmarkType.rightAnkle,
};
