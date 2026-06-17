import '../entities/camera_frame.dart';
import '../entities/pose_detection_result.dart';

abstract interface class PoseDetectorRepository {
  Future<PoseDetectionResult?> detect(CameraFrame frame);

  Future<void> close();
}
