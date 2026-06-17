enum PushUpPhase { searching, up, down }

enum PushUpFeedback { findBody, straightenBody, lowerBody, pushUp }

class PushUpProgress {
  const PushUpProgress({
    required this.repetitions,
    required this.phase,
    required this.feedback,
    required this.hasReliablePose,
    this.elbowAngle,
    this.bodyAngle,
  });

  const PushUpProgress.initial()
    : repetitions = 0,
      phase = PushUpPhase.searching,
      feedback = PushUpFeedback.findBody,
      hasReliablePose = false,
      elbowAngle = null,
      bodyAngle = null;

  final int repetitions;
  final PushUpPhase phase;
  final PushUpFeedback feedback;
  final bool hasReliablePose;
  final double? elbowAngle;
  final double? bodyAngle;
}
