import '../entities/camera_frame.dart';

abstract interface class CameraFrameConverter<TImage, TController, TCamera> {
  CameraFrame? convert({
    required TImage image,
    required TController controller,
    required TCamera camera,
  });
}
