class PatientMissionMock {
  final String id;
  final String title;
  final String category;
  final String difficulty;
  final String estimatedMinutes;
  final String requiredObject;
  final bool isCompleted;

  const PatientMissionMock({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.requiredObject,
    required this.isCompleted,
  });
}

class PatientNotificationMock {
  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final bool isRead;

  const PatientNotificationMock({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.isRead,
  });
}

class PatientMockData {
  static const List<PatientMissionMock> todayMissions = [
    PatientMissionMock(
      id: 'm1',
      title: 'Fold Towel Exercise',
      category: 'Bilateral Coordination',
      difficulty: 'Easy',
      estimatedMinutes: '10 min',
      requiredObject: 'Small Hand Towel',
      isCompleted: true,
    ),
    PatientMissionMock(
      id: 'm2',
      title: 'Open Bottle & Pour',
      category: 'Grip & Rotation',
      difficulty: 'Medium',
      estimatedMinutes: '15 min',
      requiredObject: 'Water Bottle & Cup',
      isCompleted: false,
    ),
    PatientMissionMock(
      id: 'm3',
      title: 'Stacking Cups',
      category: 'Fine Motor Skills',
      difficulty: 'Hard',
      estimatedMinutes: '12 min',
      requiredObject: '3 Plastic Cups',
      isCompleted: false,
    ),
  ];

  static const List<PatientNotificationMock> notifications = [
    PatientNotificationMock(
      id: 'n1',
      title: 'Mission Reminder',
      body: 'Don\'t forget to complete your Open Bottle exercise today!',
      timeAgo: '1 hour ago',
      isRead: false,
    ),
    PatientNotificationMock(
      id: 'n2',
      title: 'Streak Achievement!',
      body: 'You reached a 5-day rehabilitation streak! 🎉',
      timeAgo: 'Yesterday',
      isRead: true,
    ),
    PatientNotificationMock(
      id: 'n3',
      title: 'Therapist Note',
      body: 'Dr. Sarah updated your weekly recommendation.',
      timeAgo: '2 days ago',
      isRead: true,
    ),
  ];
}
