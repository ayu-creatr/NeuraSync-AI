enum NotificationType {
  missionReminder,
  medicationReminder,
  appointmentReminder,
  achievement,
  weeklySummary,
  systemAlert,
}

enum NotificationPriority {
  low,
  normal,
  high,
  urgent,
}

class NotificationItem {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final NotificationPriority priority;
  final bool isRead;
  final Map<String, dynamic> data;
  final DateTime createdAt;

  NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.priority,
    required this.isRead,
    required this.data,
    required this.createdAt,
  });

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      body: body,
      type: type,
      priority: priority,
      isRead: isRead ?? this.isRead,
      data: data,
      createdAt: createdAt,
    );
  }

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    NotificationType parseType(String? t) {
      switch (t) {
        case 'MISSION_REMINDER':
          return NotificationType.missionReminder;
        case 'MEDICATION_REMINDER':
          return NotificationType.medicationReminder;
        case 'APPOINTMENT_REMINDER':
          return NotificationType.appointmentReminder;
        case 'ACHIEVEMENT':
          return NotificationType.achievement;
        case 'WEEKLY_SUMMARY':
          return NotificationType.weeklySummary;
        default:
          return NotificationType.systemAlert;
      }
    }

    NotificationPriority parsePriority(String? p) {
      switch (p) {
        case 'LOW':
          return NotificationPriority.low;
        case 'HIGH':
          return NotificationPriority.high;
        case 'URGENT':
          return NotificationPriority.urgent;
        default:
          return NotificationPriority.normal;
      }
    }

    return NotificationItem(
      id: json['notification_id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: parseType(json['type']),
      priority: parsePriority(json['priority']),
      isRead: json['is_read'] ?? false,
      data: json['data'] != null ? Map<String, dynamic>.from(json['data']) : {},
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}