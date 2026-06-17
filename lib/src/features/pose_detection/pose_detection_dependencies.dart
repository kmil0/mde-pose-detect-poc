import 'data/camera/camera_image_converter.dart';
import 'data/repositories/mlkit_pose_detector_repository.dart';
import 'data/services/mlkit_pose_detection_service.dart';
import 'domain/usecases/count_push_ups.dart';
import 'domain/usecases/detect_pose.dart';
import 'presentation/controllers/pose_detection_controller.dart';

class PoseDetectionDependencies {
  const PoseDetectionDependencies();

  PoseDetectionController createController() {
    final repository = MlKitPoseDetectorRepository(
      service: MlKitPoseDetectionService(),
    );
    return PoseDetectionController(
      detectPose: DetectPose(repository),
      countPushUps: CountPushUps(),
      cameraFrameConverter: const CameraImageConverter(),
    );
  }
}
