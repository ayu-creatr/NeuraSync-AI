import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/gamification_model.dart';

class GamificationState {
  final int xp;
  final int level;
  final int streakDays;
  final List<BadgeModel> badges;
  final List<LeaderboardEntryModel> leaderboard;

  const GamificationState({
    required this.xp,
    required this.level,
    required this.streakDays,
    required this.badges,
    required this.leaderboard,
  });

  factory GamificationState.initial() {
    return const GamificationState(
      xp: 350,
      level: 3,
      streakDays: 5,
      badges: [
        BadgeModel(id: 'b1', name: 'First Mission', description: 'Completed your first exercise session', isEarned: true),
        BadgeModel(id: 'b2', name: '5 Day Streak', description: 'Maintained active therapy for 5 days', isEarned: true),
        BadgeModel(id: 'b3', name: 'Bilateral Hero', description: 'Achieved high bilateral arm coordination', isEarned: false),
        BadgeModel(id: 'b4', name: 'Consistency Master', description: 'Completed 30 overall missions', isEarned: false),
      ],
      leaderboard: [
        LeaderboardEntryModel(rank: 1, name: 'Alex J.', xp: 850, streakDays: 14),
        LeaderboardEntryModel(rank: 2, name: 'Maria R.', xp: 720, streakDays: 10),
        LeaderboardEntryModel(rank: 3, name: 'David K.', xp: 580, streakDays: 8),
        LeaderboardEntryModel(rank: 4, name: 'You', xp: 350, streakDays: 5),
        LeaderboardEntryModel(rank: 5, name: 'Emma W.', xp: 310, streakDays: 4),
      ],
    );
  }

  GamificationState copyWith({
    int? xp,
    int? level,
    int? streakDays,
    List<BadgeModel>? badges,
    List<LeaderboardEntryModel>? leaderboard,
  }) {
    return GamificationState(
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      badges: badges ?? this.badges,
      leaderboard: leaderboard ?? this.leaderboard,
    );
  }
}

final gamificationProvider = StateNotifierProvider<GamificationNotifier, GamificationState>((ref) {
  return GamificationNotifier();
});

class GamificationNotifier extends StateNotifier<GamificationState> {
  GamificationNotifier() : super(GamificationState.initial());

  void awardXP(int amount) {
    final newXP = state.xp + amount;
    final newLevel = (newXP / 100).floor() + 1;
    state = state.copyWith(xp: newXP, level: newLevel);
  }
}
