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
    if (rotation == null || image.planes.length != 1) return null;

    final pixelFormat = switch (image.format.group) {
      ImageFormatGroup.nv21 when Platform.isAndroid => CameraPixelFormat.nv21,
      ImageFormatGroup.bgra8888 when Platform.isIOS =>
        CameraPixelFormat.bgra8888,
      _ => null,
    };
    if (pixelFormat == null) return null;

    final plane = image.planes.first;
    return CameraFrame(
      bytes: plane.bytes,
      width: image.width.toDouble(),
      height: image.height.toDouble(),
      rotationDegrees: rotation,
      pixelFormat: pixelFormat,
      bytesPerRow: plane.bytesPerRow,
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
