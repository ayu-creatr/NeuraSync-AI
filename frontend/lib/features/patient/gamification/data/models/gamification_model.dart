class BadgeModel {
  final String id;
  final String name;
  final String description;
  final bool isEarned;

  const BadgeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.isEarned,
  });
}

class LeaderboardEntryModel {
  final int rank;
  final String name;
  final int xp;
  final int streakDays;

  const LeaderboardEntryModel({
    required this.rank,
    required this.name,
    required this.xp,
    required this.streakDays,
  });
}
