import '../../../patient/reports/data/models/report_models.dart';

class TherapistPatientListItem {
  final String patientId;
  final String patientName;
  final int age;
  final String gender;
  final String primaryDiagnosis;
  final String affectedSide;
  final double compliancePct;
  final String learnedNonuseRisk; // LOW, MODERATE, HIGH
  final String lastSessionDate;
  final int unreadAlertsCount;

  TherapistPatientListItem({
    required this.patientId,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.primaryDiagnosis,
    required this.affectedSide,
    required this.compliancePct,
    required this.learnedNonuseRisk,
    required this.lastSessionDate,
    required this.unreadAlertsCount,
  });

  factory TherapistPatientListItem.fromJson(Map<String, dynamic> json) {
    return TherapistPatientListItem(
      patientId: json['patient_id'] ?? '',
      patientName: json['patient_name'] ?? '',
      age: json['age'] ?? 0,
      gender: json['gender'] ?? '',
      primaryDiagnosis: json['primary_diagnosis'] ?? '',
      affectedSide: json['affected_side'] ?? 'Right',
      compliancePct: (json['compliance_pct'] ?? 0.0).toDouble(),
      learnedNonuseRisk: json['learned_nonuse_risk'] ?? 'LOW',
      lastSessionDate: json['last_session_date'] ?? '',
      unreadAlertsCount: json['unread_alerts_count'] ?? 0,
    );
  }
}

class ClinicalNote {
  final String noteId;
  final String patientId;
  final String therapistId;
  final String therapistName;
  final String subjective;
  final String objective;
  final String assessment;
  final String plan;
  final String createdAt;

  ClinicalNote({
    required this.noteId,
    required this.patientId,
    required this.therapistId,
    required this.therapistName,
    required this.subjective,
    required this.objective,
    required this.assessment,
    required this.plan,
    required this.createdAt,
  });

  factory ClinicalNote.fromJson(Map<String, dynamic> json) {
    return ClinicalNote(
      noteId: json['note_id'] ?? '',
      patientId: json['patient_id'] ?? '',
      therapistId: json['therapist_id'] ?? '',
      therapistName: json['therapist_name'] ?? '',
      subjective: json['subjective'] ?? '',
      objective: json['objective'] ?? '',
      assessment: json['assessment'] ?? '',
      plan: json['plan'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class TherapistPatientDossier {
  final String patientId;
  final String patientName;
  final int age;
  final String gender;
  final String primaryDiagnosis;
  final String affectedSide;
  final String assignedTherapistName;
  final double adherencePct;
  final String learnedNonuseRisk;
  final LongitudinalIntelligenceResponse longitudinalIntelligence;
  final double avgHabitScore30d;
  final double avgCimtDailyActiveHours;
  final List<ClinicalNote> recentNotes;

  TherapistPatientDossier({
    required this.patientId,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.primaryDiagnosis,
    required this.affectedSide,
    required this.assignedTherapistName,
    required this.adherencePct,
    required this.learnedNonuseRisk,
    required this.longitudinalIntelligence,
    required this.avgHabitScore30d,
    required this.avgCimtDailyActiveHours,
    required this.recentNotes,
  });

  factory TherapistPatientDossier.fromJson(Map<String, dynamic> json) {
    return TherapistPatientDossier(
      patientId: json['patient_id'] ?? '',
      patientName: json['patient_name'] ?? '',
      age: json['age'] ?? 0,
      gender: json['gender'] ?? '',
      primaryDiagnosis: json['primary_diagnosis'] ?? '',
      affectedSide: json['affected_side'] ?? '',
      assignedTherapistName: json['assigned_therapist_name'] ?? '',
      adherencePct: (json['adherence_pct'] ?? 0.0).toDouble(),
      learnedNonuseRisk: json['learned_nonuse_risk'] ?? 'LOW',
      longitudinalIntelligence: LongitudinalIntelligenceResponse.fromJson(
        json['longitudinal_intelligence'] ?? {},
      ),
      avgHabitScore30d: (json['avg_habit_score_30d'] ?? 0.0).toDouble(),
      avgCimtDailyActiveHours: (json['avg_cimt_daily_active_hours'] ?? 0.0).toDouble(),
      recentNotes: (json['recent_notes'] as List? ?? [])
          .map((e) => ClinicalNote.fromJson(e))
          .toList(),
    );
  }
}
