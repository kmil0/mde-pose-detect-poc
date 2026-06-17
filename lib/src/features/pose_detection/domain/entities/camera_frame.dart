import 'dart:typed_data';

enum CameraPixelFormat { nv21, bgra8888 }

class CameraFrame {
  const CameraFrame({
    required this.bytes,
    required this.width,
    required this.height,
    required this.rotationDegrees,
    required this.pixelFormat,
    required this.bytesPerRow,
    required this.isFrontFacing,
  });

  final Uint8List bytes;
  final double width;
  final double height;
  final int rotationDegrees;
  final CameraPixelFormat pixelFormat;
  final int bytesPerRow;
  final bool isFrontFacing;
}
