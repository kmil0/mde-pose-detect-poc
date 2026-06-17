import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'features/pose_detection/pose_detection_dependencies.dart';
import 'features/pose_detection/presentation/controllers/pose_detection_controller.dart';
import 'features/pose_detection/presentation/pages/pose_detection_page.dart';

class App extends StatefulWidget {
  const App({required this.poseDetectionDependencies, super.key});

  final PoseDetectionDependencies poseDetectionDependencies;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final PoseDetectionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.poseDetectionDependencies.createController();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pose detection',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          tertiary: AppColors.tertiary,
          surface: AppColors.surface,
        ),
        useMaterial3: true,
      ),
      home: PoseDetectionPage(controller: _controller),
    );
  }
}
