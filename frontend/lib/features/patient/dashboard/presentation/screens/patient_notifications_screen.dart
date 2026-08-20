import 'package:flutter/material.dart';
import 'package:neuralink_frontend/core/theme/app_colors.dart';
import '../../data/patient_mock_data.dart';

class PatientNotificationsScreen extends StatelessWidget {
  const PatientNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.builder(
        padding: const EdgeInsets.all(20.0),
        itemCount: PatientMockData.notifications.length,
        itemBuilder: (context, index) {
          final item = PatientMockData.notifications[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: item.isRead ? AppColors.border : AppColors.primary.withValues(alpha: 0.1),
                child: Icon(
                  Icons.notifications_active_outlined,
                  color: item.isRead ? AppColors.textSecondary : AppColors.primary,
                ),
              ),
              title: Text(
                item.title,
                style: TextStyle(fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(item.body),
                  const SizedBox(height: 6),
                  Text(item.timeAgo, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
