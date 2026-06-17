enum PoseJoint {
  leftShoulder,
  leftElbow,
  leftWrist,
  leftHip,
  leftKnee,
  leftAnkle,
  rightShoulder,
  rightElbow,
  rightWrist,
  rightHip,
  rightKnee,
  rightAnkle,
}

class PosePoint {
  const PosePoint({required this.x, required this.y, required this.confidence});

  final double x;
  final double y;
  final double confidence;
}

class PoseDetectionResult {
  PoseDetectionResult({
    required Map<PoseJoint, PosePoint> landmarks,
    required this.imageWidth,
    required this.imageHeight,
    required this.rotationDegrees,
    required this.isFrontFacing,
  }) : landmarks = Map.unmodifiable(landmarks);

  final Map<PoseJoint, PosePoint> landmarks;
  final double imageWidth;
  final double imageHeight;
  final int rotationDegrees;
  final bool isFrontFacing;

  PosePoint? operator [](PoseJoint joint) => landmarks[joint];
}
