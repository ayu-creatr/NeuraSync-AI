import 'package:neuralink_frontend/shared/widgets/vision_overlay_painter.dart';
import 'package:neuralink_frontend/core/sensors/models/motion_analysis_model.dart';

class AIHABITEvaluationRequest {
  final String? sessionId;
  final String activityId;
  final String? targetObject;
  final String affectedArm;
  final VisionResult visionData;
  final MotionAnalysisResult imuAnalysis;

  const AIHABITEvaluationRequest({
    this.sessionId,
    required this.activityId,
    this.targetObject,
    this.affectedArm = 'right',
    required this.visionData,
    required this.imuAnalysis,
  });

  Map<String, dynamic> toJson() => {
        'session_id': sessionId,
        'activity_id': activityId,
        'target_object': targetObject,
        'affected_arm': affectedArm,
        'vision_data': {
          'hands': visionData.hands
              .map((h) => {
                    'handedness': h.handedness,
                    'landmarks': h.landmarks
                        .map((l) => {
                              'x': l.x,
                              'y': l.y,
                              'z': l.z,
                              'visibility': l.visibility,
                            })
                        .toList(),
                  })
              .toList(),
          'pose_landmarks': visionData.poseLandmarks
              .map((p) => {
                    'index': p.index,
                    'name': p.name,
                    'x': p.x,
                    'y': p.y,
                    'visibility': p.visibility,
                  })
              .toList(),
          'detected_objects': visionData.detectedObjects
              .map((o) => {
                    'label': o.label,
                    'confidence': o.confidence,
                    'bbox': o.bbox,
                  })
              .toList(),
        },
        'imu_analysis': {
          'active_duration_sec': imuAnalysis.activeDurationSec,
          'max_acceleration': imuAnalysis.maxAcceleration,
          'mean_velocity': imuAnalysis.meanVelocity,
          'peak_velocity': imuAnalysis.peakVelocity,
          'smoothness_score': imuAnalysis.smoothnessScore,
          'repetition_count': imuAnalysis.repetitionCount,
          'symmetry_index': imuAnalysis.symmetryIndex,
          'movement_quality_score': imuAnalysis.movementQualityScore,
        },
      };
}

class AIHABITEvaluationResult {
  final double overallScore;
  final String completionStatus; // COMPLETED, PARTIAL, INCOMPLETE
  final bool objectInteractionDetected;
  final double affectedArmParticipationPct;
  final bool compensationDetected;
  final double symmetryScore;
  final double movementQualityScore;
  final int repetitionCount;
  final double? minHandObjectDistance;
  final List<String> clinicalFeedback;

  const AIHABITEvaluationResult({
    required this.overallScore,
    required this.completionStatus,
    required this.objectInteractionDetected,
    required this.affectedArmParticipationPct,
    required this.compensationDetected,
    required this.symmetryScore,
    required this.movementQualityScore,
    required this.repetitionCount,
    this.minHandObjectDistance,
    this.clinicalFeedback = const [],
  });

  factory AIHABITEvaluationResult.fromJson(Map<String, dynamic> j) =>
      AIHABITEvaluationResult(
        overallScore: (j['overall_score'] as num).toDouble(),
        completionStatus: j['completion_status'] as String? ?? 'INCOMPLETE',
        objectInteractionDetected: j['object_interaction_detected'] as bool? ?? false,
        affectedArmParticipationPct: (j['affected_arm_participation_pct'] as num).toDouble(),
        compensationDetected: j['compensation_detected'] as bool? ?? false,
        symmetryScore: (j['symmetry_score'] as num).toDouble(),
        movementQualityScore: (j['movement_quality_score'] as num).toDouble(),
        repetitionCount: (j['repetition_count'] as num).toInt(),
        minHandObjectDistance: j['min_hand_object_distance'] != null
            ? (j['min_hand_object_distance'] as num).toDouble()
            : null,
        clinicalFeedback: (j['clinical_feedback'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
      );
}
