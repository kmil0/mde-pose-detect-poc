import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/features/pose_detection/pose_detection_dependencies.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(App(poseDetectionDependencies: const PoseDetectionDependencies()));
}
