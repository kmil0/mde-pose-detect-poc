import 'dart:ui';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../../domain/entities/camera_frame.dart';

class MlKitPoseDetectionService {
  MlKitPoseDetectionService({PoseDetector? detector})
    : _detector =
          detector ??
          PoseDetector(
            options: PoseDetectorOptions(
              model: PoseDetectionModel.base,
              mode: PoseDetectionMode.stream,
            ),
          );

  final PoseDetector _detector;

  Future<List<Pose>> detect(CameraFrame frame) async {
    final rotation = InputImageRotationValue.fromRawValue(
      frame.rotationDegrees,
    );
    if (rotation == null) return const [];

    final inputImage = InputImage.fromBytes(
      bytes: frame.bytes,
      metadata: InputImageMetadata(
        size: Size(frame.width, frame.height),
        rotation: rotation,
        format: switch (frame.pixelFormat) {
          CameraPixelFormat.nv21 => InputImageFormat.nv21,
          CameraPixelFormat.bgra8888 => InputImageFormat.bgra8888,
        },
        bytesPerRow: frame.bytesPerRow,
      ),
    );
    return _detector.processImage(inputImage);
  }

  Future<void> close() => _detector.close();
}
