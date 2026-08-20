import 'package:flutter/material.dart';
import 'package:neuralink_frontend/core/theme/app_colors.dart';

class RewardCelebrationDialog extends StatelessWidget {
  final int earnedXP;
  final String missionTitle;

  const RewardCelebrationDialog({
    super.key,
    required this.earnedXP,
    required this.missionTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.secondary,
              child: Icon(Icons.stars_rounded, size: 44, color: Colors.white),
            ),
            const SizedBox(height: 16),
            const Text(
              'Mission Complete!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              missionTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_circle, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    '+$earnedXP XP Earned',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Awesome!'),
            ),
          ],
        ),
      ),
    );
  }
}
