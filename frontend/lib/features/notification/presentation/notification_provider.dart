import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/notification_model.dart';

final notificationListProvider = StateNotifierProvider<NotificationNotifier, AsyncValue<List<NotificationItem>>>((ref) {
  return NotificationNotifier();
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final state = ref.watch(notificationListProvider);
  return state.maybeWhen(
    data: (list) => list.where((n) => !n.isRead).length,
    orElse: () => 0,
  );
});

class NotificationNotifier extends StateNotifier<AsyncValue<List<NotificationItem>>> {
  NotificationNotifier() : super(const AsyncValue.loading()) {
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      state = const AsyncValue.loading();
      await Future.delayed(const Duration(milliseconds: 300));
      state = AsyncValue.data([
        NotificationItem(
          id: '1',
          title: '5-Day Streak Achieved!',
          body: 'Fantastic dedication! You earned +50 bonus XP and the Consistency Champion badge.',
          type: NotificationType.achievement,
          priority: NotificationPriority.normal,
          isRead: false,
          data: {'route': '/gamification'},
          createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
        ),
        NotificationItem(
          id: '2',
          title: 'Daily Mission Reminder',
          body: 'You still have 2 afternoon exercises remaining. Complete them to maintain your streak!',
          type: NotificationType.missionReminder,
          priority: NotificationPriority.high,
          isRead: false,
          data: {'route': '/missions'},
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        NotificationItem(
          id: '3',
          title: 'Weekly Recovery Summary Ready',
          body: 'Your affected arm movement quality improved by 14.2% this week.',
          type: NotificationType.weeklySummary,
          priority: NotificationPriority.normal,
          isRead: true,
          data: {'route': '/progress'},
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        NotificationItem(
          id: '4',
          title: 'Clinical Tele-Visit Tomorrow',
          body: 'Upcoming check-in with Dr. Sarah Jenkins, PT tomorrow at 10:00 AM.',
          type: NotificationType.appointmentReminder,
          priority: NotificationPriority.high,
          isRead: true,
          data: {'route': '/appointments'},
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsRead(String id) async {
    state.whenData((list) {
      final updated = list.map((item) => item.id == id ? item.copyWith(isRead: true) : item).toList();
      state = AsyncValue.data(updated);
    });
  }

  Future<void> markAllAsRead() async {
    state.whenData((list) {
      final updated = list.map((item) => item.copyWith(isRead: true)).toList();
      state = AsyncValue.data(updated);
    });
  }
}