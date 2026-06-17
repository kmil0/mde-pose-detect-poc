import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/pose_detection_result.dart';
import '../../domain/entities/push_up_progress.dart';
import '../../domain/repositories/camera_frame_converter.dart';
import '../../domain/usecases/count_push_ups.dart';
import '../../domain/usecases/detect_pose.dart';

enum PoseDetectionViewStatus {
  initializing,
  ready,
  permissionDenied,
  noCamera,
  error,
}

class PoseDetectionController extends ChangeNotifier {
  factory PoseDetectionController({
    required DetectPose detectPose,
    required CountPushUps countPushUps,
    required CameraFrameConverter<
      CameraImage,
      CameraController,
      CameraDescription
    >
    cameraFrameConverter,
    int goal = 10,
  }) {
    return PoseDetectionController._(
      detectPose,
      countPushUps,
      cameraFrameConverter,
      goal: goal,
    );
  }

  PoseDetectionController._(
    this._detectPose,
    this._countPushUps,
    this._cameraFrameConverter, {
    this.goal = 10,
  }) : assert(goal > 0);

  final DetectPose _detectPose;
  final CountPushUps _countPushUps;
  final CameraFrameConverter<CameraImage, CameraController, CameraDescription>
  _cameraFrameConverter;
  final int goal;

  CameraController? _cameraController;
  CameraDescription? _selectedCamera;
  List<CameraDescription> _cameras = const [];
  PoseDetectionViewStatus _status = PoseDetectionViewStatus.initializing;
  PoseDetectionResult? _poseResult;
  PushUpProgress _progress = const PushUpProgress.initial();
  String? _errorMessage;
  bool _isProcessingFrame = false;
  bool _isChangingCamera = false;
  bool _disposed = false;

  CameraController? get cameraController => _cameraController;
  PoseDetectionViewStatus get status => _status;
  PoseDetectionResult? get poseResult => _poseResult;
  PushUpProgress get progress => _progress;
  String? get errorMessage => _errorMessage;
  bool get isChangingCamera => _isChangingCamera;
  bool get canSwitchCamera => _cameras.length > 1 && !_isChangingCamera;
  double get goalProgress => (_progress.repetitions / goal).clamp(0, 1);

  Future<void> initialize() async {
    if (_disposed) return;
    _setStatus(PoseDetectionViewStatus.initializing);
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _setStatus(PoseDetectionViewStatus.noCamera);
        return;
      }

      _selectedCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );
      await _startCamera(_selectedCamera!);
    } on CameraException catch (error) {
      _handleCameraException(error);
    } catch (error) {
      _setError('No fue posible iniciar la cámara: $error');
    }
  }

  Future<void> switchCamera() async {
    if (!canSwitchCamera || _selectedCamera == null) return;
    _isChangingCamera = true;
    _notify();

    final currentIndex = _cameras.indexOf(_selectedCamera!);
    final nextCamera = _cameras[(currentIndex + 1) % _cameras.length];
    try {
      await _disposeCamera();
      _selectedCamera = nextCamera;
      _poseResult = null;
      await _startCamera(nextCamera);
    } on CameraException catch (error) {
      _handleCameraException(error);
    } catch (error) {
      _setError('No fue posible cambiar la cámara: $error');
    } finally {
      _isChangingCamera = false;
      _notify();
    }
  }

  Future<void> handleLifecycle(AppLifecycleState state) async {
    if (_disposed || _selectedCamera == null) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      await _disposeCamera();
      return;
    }
    if (state == AppLifecycleState.resumed && _cameraController == null) {
      try {
        await _startCamera(_selectedCamera!);
      } on CameraException catch (error) {
        _handleCameraException(error);
      }
    }
  }

  void reset() {
    _progress = _countPushUps.reset();
    _notify();
  }

  Future<void> _startCamera(CameraDescription camera) async {
    if (_disposed) return;
    _setStatus(PoseDetectionViewStatus.initializing);

    final controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    _cameraController = controller;
    await controller.initialize();
    if (_disposed) {
      await controller.dispose();
      return;
    }
    await controller.startImageStream(_processCameraImage);
    _setStatus(PoseDetectionViewStatus.ready);
  }

  Future<void> _processCameraImage(CameraImage image) async {
    final controller = _cameraController;
    final camera = _selectedCamera;
    if (_disposed ||
        _isProcessingFrame ||
        controller == null ||
        camera == null) {
      return;
    }

    final frame = _cameraFrameConverter.convert(
      image: image,
      controller: controller,
      camera: camera,
    );
    if (frame == null) return;

    _isProcessingFrame = true;
    try {
      _poseResult = await _detectPose(frame);
      if (_disposed) return;
      _progress = _countPushUps(_poseResult);
      _notify();
    } catch (error) {
      // A malformed frame should not terminate an active workout session.
      debugPrint('Pose detection failed for a frame: $error');
    } finally {
      _isProcessingFrame = false;
    }
  }

  void _handleCameraException(CameraException error) {
    if (error.code == 'CameraAccessDenied' ||
        error.code == 'CameraAccessDeniedWithoutPrompt' ||
        error.code == 'CameraAccessRestricted') {
      _errorMessage = 'Activa el permiso de cámara para contar flexiones.';
      _setStatus(PoseDetectionViewStatus.permissionDenied);
      return;
    }
    _setError('Error de cámara (${error.code}): ${error.description}');
  }

  void _setError(String message) {
    _errorMessage = message;
    _setStatus(PoseDetectionViewStatus.error);
  }

  void _setStatus(PoseDetectionViewStatus value) {
    _status = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _disposeCamera() async {
    final controller = _cameraController;
    _cameraController = null;
    if (controller == null) return;
    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
    await controller.dispose();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_disposeResources());
    super.dispose();
  }

  Future<void> _disposeResources() async {
    await _disposeCamera();
    await _detectPose.close();
  }
}
