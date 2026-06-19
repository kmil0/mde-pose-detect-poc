import 'data/camera/camera_image_converter.dart';
import 'data/repositories/tflite_pose_detector_repository.dart';
import 'data/services/tflite_pose_detection_service.dart';
import 'domain/usecases/count_push_ups.dart';
import 'domain/usecases/detect_pose.dart';
import 'presentation/controllers/pose_detection_controller.dart';

class PoseDetectionDependencies {
  const PoseDetectionDependencies();

  PoseDetectionController createController() {
    final repository = TflitePoseDetectorRepository(
      service: TflitePoseDetectionService(),
    );
    return PoseDetectionController(
      detectPose: DetectPose(repository),
      countPushUps: CountPushUps(),
      cameraFrameConverter: const CameraImageConverter(),
    );
  }
}
