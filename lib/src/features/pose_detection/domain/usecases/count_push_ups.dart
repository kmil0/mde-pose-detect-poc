import 'dart:math' as math;

import '../entities/pose_detection_result.dart';
import '../entities/push_up_progress.dart';

class CountPushUps {
  CountPushUps({
    this.downAngleThreshold = 95,
    this.upAngleThreshold = 155,
    this.minimumBodyAngle = 145,
    this.minimumConfidence = 0.55,
    this.stableFramesRequired = 3,
  }) : assert(downAngleThreshold < upAngleThreshold),
       assert(stableFramesRequired > 0);

  final double downAngleThreshold;
  final double upAngleThreshold;
  final double minimumBodyAngle;
  final double minimumConfidence;
  final int stableFramesRequired;

  int _repetitions = 0;
  PushUpPhase _phase = PushUpPhase.searching;
  PushUpPhase? _candidatePhase;
  int _candidateFrames = 0;

  PushUpProgress call(PoseDetectionResult? pose) {
    final metrics = pose == null ? null : _bestSideMetrics(pose);
    if (metrics == null) {
      _clearCandidate();
      return _progress(
        feedback: PushUpFeedback.findBody,
        hasReliablePose: false,
      );
    }

    if (metrics.bodyAngle < minimumBodyAngle) {
      _clearCandidate();
      return _progress(
        feedback: PushUpFeedback.straightenBody,
        hasReliablePose: false,
        metrics: metrics,
      );
    }

    final PushUpPhase? observedPhase;
    if (metrics.elbowAngle <= downAngleThreshold) {
      observedPhase = PushUpPhase.down;
    } else if (metrics.elbowAngle >= upAngleThreshold) {
      observedPhase = PushUpPhase.up;
    } else {
      observedPhase = null;
    }

    if (observedPhase == null) {
      _clearCandidate();
    } else {
      _observeStablePhase(observedPhase);
    }

    return _progress(
      feedback: _phase == PushUpPhase.down
          ? PushUpFeedback.pushUp
          : PushUpFeedback.lowerBody,
      hasReliablePose: true,
      metrics: metrics,
    );
  }

  PushUpProgress reset() {
    _repetitions = 0;
    _phase = PushUpPhase.searching;
    _clearCandidate();
    return const PushUpProgress.initial();
  }

  void _observeStablePhase(PushUpPhase observed) {
    if (observed == _phase) {
      _clearCandidate();
      return;
    }

    if (_candidatePhase != observed) {
      _candidatePhase = observed;
      _candidateFrames = 1;
      return;
    }

    _candidateFrames++;
    if (_candidateFrames < stableFramesRequired) return;

    if (_phase == PushUpPhase.down && observed == PushUpPhase.up) {
      _repetitions++;
    }
    _phase = observed;
    _clearCandidate();
  }

  _SideMetrics? _bestSideMetrics(PoseDetectionResult pose) {
    final left = _sideMetrics(
      pose,
      shoulder: PoseJoint.leftShoulder,
      elbow: PoseJoint.leftElbow,
      wrist: PoseJoint.leftWrist,
      hip: PoseJoint.leftHip,
      ankle: PoseJoint.leftAnkle,
    );
    final right = _sideMetrics(
      pose,
      shoulder: PoseJoint.rightShoulder,
      elbow: PoseJoint.rightElbow,
      wrist: PoseJoint.rightWrist,
      hip: PoseJoint.rightHip,
      ankle: PoseJoint.rightAnkle,
    );

    if (left == null) return right;
    if (right == null) return left;
    return left.confidence >= right.confidence ? left : right;
  }

  _SideMetrics? _sideMetrics(
    PoseDetectionResult pose, {
    required PoseJoint shoulder,
    required PoseJoint elbow,
    required PoseJoint wrist,
    required PoseJoint hip,
    required PoseJoint ankle,
  }) {
    final points = [
      pose[shoulder],
      pose[elbow],
      pose[wrist],
      pose[hip],
      pose[ankle],
    ];
    if (points.any((point) => point == null)) return null;

    final visiblePoints = points.cast<PosePoint>();
    final confidence = visiblePoints
        .map((point) => point.confidence)
        .reduce(math.min);
    if (confidence < minimumConfidence) return null;

    return _SideMetrics(
      elbowAngle: _angle(visiblePoints[0], visiblePoints[1], visiblePoints[2]),
      bodyAngle: _angle(visiblePoints[0], visiblePoints[3], visiblePoints[4]),
      confidence: confidence,
    );
  }

  double _angle(PosePoint first, PosePoint vertex, PosePoint third) {
    final firstAngle = math.atan2(first.y - vertex.y, first.x - vertex.x);
    final thirdAngle = math.atan2(third.y - vertex.y, third.x - vertex.x);
    var degrees = (thirdAngle - firstAngle).abs() * 180 / math.pi;
    if (degrees > 180) degrees = 360 - degrees;
    return degrees;
  }

  PushUpProgress _progress({
    required PushUpFeedback feedback,
    required bool hasReliablePose,
    _SideMetrics? metrics,
  }) {
    return PushUpProgress(
      repetitions: _repetitions,
      phase: _phase,
      feedback: feedback,
      hasReliablePose: hasReliablePose,
      elbowAngle: metrics?.elbowAngle,
      bodyAngle: metrics?.bodyAngle,
    );
  }

  void _clearCandidate() {
    _candidatePhase = null;
    _candidateFrames = 0;
  }
}

class _SideMetrics {
  const _SideMetrics({
    required this.elbowAngle,
    required this.bodyAngle,
    required this.confidence,
  });

  final double elbowAngle;
  final double bodyAngle;
  final double confidence;
}
