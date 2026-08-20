import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:neuralink_frontend/core/theme/app_colors.dart';
import '../providers/gamification_provider.dart';
import '../widgets/leaderboard_widget.dart';

class GamificationScreen extends ConsumerWidget {
  const GamificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gamificationProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Rewards & Achievements')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Level & XP Progress Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 70,
                          height: 70,
                          child: CircularProgressIndicator(
                            value: (state.xp % 100) / 100,
                            strokeWidth: 8,
                            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                            color: AppColors.secondary,
                          ),
                        ),
                        Text('Lvl ${state.level}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${state.xp} Total XP', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 22)),
                          const SizedBox(height: 4),
                          Text('${100 - (state.xp % 100)} XP to Level ${state.level + 1}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Badges Section
            Text('Earned Badges', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemCount: state.badges.length,
              itemBuilder: (context, index) {
                final badge = state.badges[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: badge.isEarned ? AppColors.secondary.withValues(alpha: 0.2) : AppColors.border,
                          child: Icon(
                            badge.isEarned ? Icons.emoji_events_rounded : Icons.lock_outline,
                            color: badge.isEarned ? AppColors.secondary : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(badge.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(
                          badge.description,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Motivational Leaderboard Section
            Text('Weekly Leaderboard', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            LeaderboardWidget(leaderboard: state.leaderboard),
          ],
        ),
      ),
    );
  }
}
