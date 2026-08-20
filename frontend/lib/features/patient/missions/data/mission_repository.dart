import 'models/mission_model.dart';

abstract class MissionRepository {
  Future<List<MissionModel>> getTodayMissions();
  Future<MissionSessionModel> startSession(String missionId);
  Future<MissionSessionModel> completeSession(String sessionId, double score);
}

class FakeMissionRepository implements MissionRepository {
  final List<MissionModel> _mockMissions = [
    MissionModel(
      id: 'd1111111-1111-1111-1111-111111111111',
      patientId: '00000000-0000-0000-0000-000000000000',
      activityId: 'a1111111-1111-1111-1111-111111111111',
      assignedDate: DateTime.now(),
      status: 'completed',
      difficulty: 'Easy',
      sessions: [
        MissionSessionModel(
          id: 's1111111-1111-1111-1111-111111111111',
          missionId: 'd1111111-1111-1111-1111-111111111111',
          startedAt: DateTime.now().subtract(const Duration(minutes: 15)),
          completedAt: DateTime.now().subtract(const Duration(minutes: 5)),
          score: 92.0,
          status: 'completed',
        )
      ],
      title: 'Fold Towel Exercise',
      category: 'Bimanual Coordination',
      requiredObject: 'Small Hand Towel',
      estimatedMinutes: '10 min',
    ),
    MissionModel(
      id: 'd2222222-2222-2222-2222-222222222222',
      patientId: '00000000-0000-0000-0000-000000000000',
      activityId: 'a2222222-2222-2222-2222-222222222222',
      assignedDate: DateTime.now(),
      status: 'pending',
      difficulty: 'Medium',
      sessions: const [],
      title: 'Open Bottle & Pour',
      category: 'Fine Motor Skills',
      requiredObject: 'Water Bottle & Cup',
      estimatedMinutes: '15 min',
    ),
    MissionModel(
      id: 'd3333333-3333-3333-3333-333333333333',
      patientId: '00000000-0000-0000-0000-000000000000',
      activityId: 'a3333333-3333-3333-3333-333333333333',
      assignedDate: DateTime.now(),
      status: 'pending',
      difficulty: 'Hard',
      sessions: const [],
      title: 'Pour Water from Cup',
      category: 'Gross Motor Skills',
      requiredObject: 'Two Cups',
      estimatedMinutes: '12 min',
    )
  ];

  @override
  Future<List<MissionModel>> getTodayMissions() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List<MissionModel>.from(_mockMissions);
  }

  @override
  Future<MissionSessionModel> startSession(String missionId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _mockMissions.indexWhere((m) => m.id == missionId);
    if (index == -1) throw Exception('Mission not found');

    final updatedMission = _mockMissions[index].copyWith(status: 'in_progress');
    
    final newSession = MissionSessionModel(
      id: 'session-${DateTime.now().millisecondsSinceEpoch}',
      missionId: missionId,
      startedAt: DateTime.now(),
      status: 'active',
    );

    // Save back to list
    final List<MissionSessionModel> newSessions = List.from(_mockMissions[index].sessions)..add(newSession);
    _mockMissions[index] = updatedMission.copyWith(sessions: newSessions);

    return newSession;
  }

  @override
  Future<MissionSessionModel> completeSession(String sessionId, double score) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    for (var i = 0; i < _mockMissions.length; i++) {
      final sessions = _mockMissions[i].sessions;
      final sessionIndex = sessions.indexWhere((s) => s.id == sessionId);
      if (sessionIndex != -1) {
        final completedSession = MissionSessionModel(
          id: sessionId,
          missionId: _mockMissions[i].id,
          startedAt: sessions[sessionIndex].startedAt,
          completedAt: DateTime.now(),
          score: score,
          status: 'completed',
        );

        final List<MissionSessionModel> updatedSessions = List.from(sessions);
        updatedSessions[sessionIndex] = completedSession;

        _mockMissions[i] = _mockMissions[i].copyWith(
          status: 'completed',
          sessions: updatedSessions,
        );

        return completedSession;
      }
    }
    throw Exception('Session not found');
  }
}
