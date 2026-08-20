import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../ai_habit/data/models/ai_habit_models.dart';

class GamificationAwardResult {
  final int xpEarned;
  final int totalXp;
  final int oldLevel;
  final int newLevel;
  final bool levelUpOccurred;
  final int currentStreakDays;
  final int longestStreakDays;
  final List<dynamic> unlockedBadges;

  const GamificationAwardResult({
    required this.xpEarned,
    required this.totalXp,
    required this.oldLevel,
    required this.newLevel,
    required this.levelUpOccurred,
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.unlockedBadges,
  });

  factory GamificationAwardResult.fromJson(Map<String, dynamic> j) =>
      GamificationAwardResult(
        xpEarned: (j['xp_earned'] as num).toInt(),
        totalXp: (j['total_xp'] as num).toInt(),
        oldLevel: (j['old_level'] as num).toInt(),
        newLevel: (j['new_level'] as num).toInt(),
        levelUpOccurred: j['level_up_occurred'] as bool? ?? false,
        currentStreakDays: (j['current_streak_days'] as num).toInt(),
        longestStreakDays: (j['longest_streak_days'] as num).toInt(),
        unlockedBadges: j['unlocked_badges'] as List<dynamic>? ?? [],
      );
}

class GamificationService {
  final Dio _dio = Dio();

  String get _baseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    return 'http://10.0.2.2:8000';
  }

  Future<GamificationAwardResult?> awardSessionRewards({
    required String patientId,
    required String activityId,
    required AIHABITEvaluationResult aiHabitResult,
    String? sessionId,
    String? token,
  }) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/api/v1/gamification/award',
        data: {
          'patient_id': patientId,
          'session_id': sessionId,
          'activity_id': activityId,
          'ai_habit_result': {
            'overall_score': aiHabitResult.overallScore,
            'completion_status': aiHabitResult.completionStatus,
            'object_interaction_detected': aiHabitResult.objectInteractionDetected,
            'affected_arm_participation_pct': aiHabitResult.affectedArmParticipationPct,
            'compensation_detected': aiHabitResult.compensationDetected,
            'symmetry_score': aiHabitResult.symmetryScore,
            'movement_quality_score': aiHabitResult.movementQualityScore,
            'repetition_count': aiHabitResult.repetitionCount,
            'min_hand_object_distance': aiHabitResult.minHandObjectDistance,
            'clinical_feedback': aiHabitResult.clinicalFeedback,
          },
        },
        options: Options(
          headers: token != null ? {'Authorization': 'Bearer $token'} : null,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200 &&
          response.data['success'] == true &&
          response.data['data'] != null) {
        return GamificationAwardResult.fromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      }
    } catch (e) {
      debugPrint('[Gamification] Error awarding rewards: $e');
    }
    return null;
  }
}
