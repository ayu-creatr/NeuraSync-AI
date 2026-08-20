import 'package:flutter/material.dart';
import 'package:neuralink_frontend/core/theme/app_colors.dart';
import '../../data/models/gamification_model.dart';

class LeaderboardWidget extends StatelessWidget {
  final List<LeaderboardEntryModel> leaderboard;

  const LeaderboardWidget({super.key, required this.leaderboard});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: leaderboard.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final entry = leaderboard[index];
          final isCurrentUser = entry.name == 'You';

          return ListTile(
            tileColor: isCurrentUser ? AppColors.primary.withValues(alpha: 0.08) : null,
            leading: CircleAvatar(
              radius: 14,
              backgroundColor: _getRankColor(entry.rank),
              child: Text(
                '${entry.rank}',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              entry.name,
              style: TextStyle(
                fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.normal,
                color: isCurrentUser ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
            trailing: Text(
              '${entry.xp} XP',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        },
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return AppColors.textSecondary;
    }
  }
}
