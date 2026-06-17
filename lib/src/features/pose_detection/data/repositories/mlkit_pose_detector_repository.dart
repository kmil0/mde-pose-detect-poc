import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../../domain/entities/camera_frame.dart';
import '../../domain/entities/pose_detection_result.dart';
import '../../domain/repositories/pose_detector_repository.dart';
import '../services/mlkit_pose_detection_service.dart';

class MlKitPoseDetectorRepository implements PoseDetectorRepository {
  const MlKitPoseDetectorRepository({required this.service});

  final MlKitPoseDetectionService service;

  @override
  Future<PoseDetectionResult?> detect(CameraFrame frame) async {
    final poses = await service.detect(frame);
    if (poses.isEmpty) return null;

    final landmarks = <PoseJoint, PosePoint>{};
    for (final mapping in _landmarkMappings.entries) {
      final landmark = poses.first.landmarks[mapping.value];
      if (landmark == null) continue;
      landmarks[mapping.key] = PosePoint(
        x: landmark.x,
        y: landmark.y,
        confidence: landmark.likelihood,
      );
    }

    return PoseDetectionResult(
      landmarks: landmarks,
      imageWidth: frame.width,
      imageHeight: frame.height,
      rotationDegrees: frame.rotationDegrees,
      isFrontFacing: frame.isFrontFacing,
    );
  }

  @override
  Future<void> close() => service.close();
}

const _landmarkMappings = <PoseJoint, PoseLandmarkType>{
  PoseJoint.leftShoulder: PoseLandmarkType.leftShoulder,
  PoseJoint.leftElbow: PoseLandmarkType.leftElbow,
  PoseJoint.leftWrist: PoseLandmarkType.leftWrist,
  PoseJoint.leftHip: PoseLandmarkType.leftHip,
  PoseJoint.leftKnee: PoseLandmarkType.leftKnee,
  PoseJoint.leftAnkle: PoseLandmarkType.leftAnkle,
  PoseJoint.rightShoulder: PoseLandmarkType.rightShoulder,
  PoseJoint.rightElbow: PoseLandmarkType.rightElbow,
  PoseJoint.rightWrist: PoseLandmarkType.rightWrist,
  PoseJoint.rightHip: PoseLandmarkType.rightHip,
  PoseJoint.rightKnee: PoseLandmarkType.rightKnee,
  PoseJoint.rightAnkle: PoseLandmarkType.rightAnkle,
};
