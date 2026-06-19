import 'package:pose_detection/pose_detection.dart' as tflite;

import '../../domain/entities/camera_frame.dart';

class TflitePoseDetectionService {
  TflitePoseDetectionService({tflite.PoseDetector? detector})
    : _detector = detector ?? tflite.PoseDetector();

  static const maxDetectionDimension = 640;

  final tflite.PoseDetector _detector;
  Future<void>? _initialization;
  bool _isClosed = false;

  Future<List<tflite.Pose>> detect(CameraFrame frame) async {
    if (_isClosed) return const [];
    await _ensureInitialized();

    final preparedFrame = tflite.prepareCameraFrame(
      width: frame.width,
      height: frame.height,
      planes: [
        for (final plane in frame.planes)
          (
            bytes: plane.bytes,
            rowStride: plane.bytesPerRow,
            pixelStride: plane.bytesPerPixel,
          ),
      ],
      rotation: _rotationFromDegrees(frame.rotationDegrees),
    );
    if (preparedFrame == null) return const [];

    return _detector.detectFromCameraFrame(
      preparedFrame,
      maxDim: maxDetectionDimension,
    );
  }

  Future<void> _ensureInitialized() {
    return _initialization ??= _detector.initialize(
      mode: tflite.PoseMode.boxesAndLandmarks,
      landmarkModel: tflite.PoseLandmarkModel.lite,
    );
  }

  tflite.CameraFrameRotation? _rotationFromDegrees(int degrees) {
    return switch (degrees) {
      90 => tflite.CameraFrameRotation.cw90,
      180 => tflite.CameraFrameRotation.cw180,
      270 => tflite.CameraFrameRotation.cw270,
      _ => null,
    };
  }

  Future<void> close() async {
    if (_isClosed) return;
    _isClosed = true;
    final initialization = _initialization;
    if (initialization != null) {
      await initialization;
    }
    await _detector.dispose();
  }
}
