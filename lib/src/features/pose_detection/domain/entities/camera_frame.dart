import 'dart:typed_data';

class CameraPlaneData {
  const CameraPlaneData({
    required this.bytes,
    required this.bytesPerRow,
    required this.bytesPerPixel,
  });

  final Uint8List bytes;
  final int bytesPerRow;
  final int bytesPerPixel;
}

class CameraFrame {
  const CameraFrame({
    required this.planes,
    required this.width,
    required this.height,
    required this.rotationDegrees,
    required this.isFrontFacing,
  });

  final List<CameraPlaneData> planes;
  final int width;
  final int height;
  final int rotationDegrees;
  final bool isFrontFacing;
}
