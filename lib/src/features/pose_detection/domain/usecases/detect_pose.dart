import '../entities/camera_frame.dart';
import '../entities/pose_detection_result.dart';
import '../repositories/pose_detector_repository.dart';

class DetectPose {
  const DetectPose(this._repository);

  final PoseDetectorRepository _repository;

  Future<PoseDetectionResult?> call(CameraFrame frame) =>
      _repository.detect(frame);

  Future<void> close() => _repository.close();
}
