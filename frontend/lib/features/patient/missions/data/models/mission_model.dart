class MissionSessionModel {
  final String id;
  final String missionId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final double? score;
  final String status;

  const MissionSessionModel({
    required this.id,
    required this.missionId,
    required this.startedAt,
    this.completedAt,
    this.score,
    required this.status,
  });

  factory MissionSessionModel.fromJson(Map<String, dynamic> json) {
    return MissionSessionModel(
      id: json['id'] as String,
      missionId: json['mission_id'] as String,
      startedAt: DateTime.parse(json['started_at'] as String),
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at'] as String) : null,
      score: json['score'] != null ? (json['score'] as num).toDouble() : null,
      status: json['status'] as String,
    );
  }
}

class MissionModel {
  final String id;
  final String patientId;
  final String activityId;
  final DateTime assignedDate;
  final String status;
  final String difficulty;
  final List<MissionSessionModel> sessions;
  
  // Display details mapped from Phase 4 activities
  final String title;
  final String category;
  final String requiredObject;
  final String estimatedMinutes;

  const MissionModel({
    required this.id,
    required this.patientId,
    required this.activityId,
    required this.assignedDate,
    required this.status,
    required this.difficulty,
    required this.sessions,
    required this.title,
    required this.category,
    required this.requiredObject,
    required this.estimatedMinutes,
  });

  MissionModel copyWith({
    String? id,
    String? patientId,
    String? activityId,
    DateTime? assignedDate,
    String? status,
    String? difficulty,
    List<MissionSessionModel>? sessions,
    String? title,
    String? category,
    String? requiredObject,
    String? estimatedMinutes,
  }) {
    return MissionModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      activityId: activityId ?? this.activityId,
      assignedDate: assignedDate ?? this.assignedDate,
      status: status ?? this.status,
      difficulty: difficulty ?? this.difficulty,
      sessions: sessions ?? this.sessions,
      title: title ?? this.title,
      category: category ?? this.category,
      requiredObject: requiredObject ?? this.requiredObject,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
    );
  }

  factory MissionModel.fromJson(Map<String, dynamic> json) {
    // Determine title and details based on activityId
    String title = "Rehab Exercise";
    String category = "Coordination";
    String requiredObject = "No items";
    String estMin = "10 min";

    final actId = json['activity_id'] as String;
    if (actId.contains('a1111111')) {
      title = "Fold Towel Exercise";
      category = "Bimanual Coordination";
      requiredObject = "Small Hand Towel";
      estMin = "10 min";
    } else if (actId.contains('a2222222')) {
      title = "Open Bottle & Pour";
      category = "Fine Motor Skills";
      requiredObject = "Water Bottle & Cup";
      estMin = "15 min";
    } else if (actId.contains('a3333333')) {
      title = "Pour Water from Cup";
      category = "Gross Motor Skills";
      requiredObject = "Two Cups";
      estMin = "12 min";
    }

    return MissionModel(
      id: json['id'] as String,
      patientId: json['patient_id'] as String,
      activityId: actId,
      assignedDate: DateTime.parse(json['assigned_date'] as String),
      status: json['status'] as String,
      difficulty: json['difficulty'] as String,
      sessions: (json['sessions'] as List<dynamic>?)
              ?.map((s) => MissionSessionModel.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      title: title,
      category: category,
      requiredObject: requiredObject,
      estimatedMinutes: estMin,
    );
  }
}
