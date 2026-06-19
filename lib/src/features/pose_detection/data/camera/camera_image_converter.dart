import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/camera_frame.dart';
import '../../domain/repositories/camera_frame_converter.dart';

class CameraImageConverter
    implements
        CameraFrameConverter<CameraImage, CameraController, CameraDescription> {
  const CameraImageConverter();

  static const _orientations = <DeviceOrientation, int>{
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  @override
  CameraFrame? convert({
    required CameraImage image,
    required CameraController controller,
    required CameraDescription camera,
  }) {
    final rotation = _rotationFor(camera, controller.value.deviceOrientation);
    if (rotation == null || image.planes.isEmpty) return null;

    return CameraFrame(
      planes: [
        for (final plane in image.planes)
          CameraPlaneData(
            bytes: plane.bytes,
            bytesPerRow: plane.bytesPerRow,
            bytesPerPixel: plane.bytesPerPixel ?? 1,
          ),
      ],
      width: image.width,
      height: image.height,
      rotationDegrees: rotation,
      isFrontFacing: camera.lensDirection == CameraLensDirection.front,
    );
  }

  int? _rotationFor(
    CameraDescription camera,
    DeviceOrientation deviceOrientation,
  ) {
    if (Platform.isIOS) return camera.sensorOrientation;
    if (!Platform.isAndroid) return null;

    final deviceRotation = _orientations[deviceOrientation];
    if (deviceRotation == null) return null;
    if (camera.lensDirection == CameraLensDirection.front) {
      return (camera.sensorOrientation + deviceRotation) % 360;
    }
    return (camera.sensorOrientation - deviceRotation + 360) % 360;
  }
}
