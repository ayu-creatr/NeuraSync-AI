import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../providers/gamification_provider.dart';

class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(gamificationProvider); // watch for future real data binding

    // Mock extended data
    const totalPoints = 2450;
    const todayPoints = 120;
    const weekPoints = 820;
    const monthPoints = 2450;
    const streakDays = 7;
    const currentLevel = 5;
    const levelName = 'Improver';
    const currentXP = 2450;
    const nextLevelXP = 3000;
    const levelProgress = currentXP / nextLevelXP;

    final badges = [
      {'emoji': '✅', 'name': 'First Step', 'sub': 'Joined the journey', 'earned': true, 'color': AppColors.primary},
      {'emoji': '📅', 'name': 'Week Warrior', 'sub': '7 days streak', 'earned': true, 'color': AppColors.indigo},
      {'emoji': '🎯', 'name': 'Goal Getter', 'sub': 'Achieved daily goal', 'earned': true, 'color': AppColors.secondary},
      {'emoji': '⭐', 'name': 'Consistent', 'sub': '14 days streak', 'earned': true, 'color': AppColors.accent},
      {'emoji': '📊', 'name': 'Report Star', 'sub': 'Upload 5 reports\n2/5', 'earned': false, 'color': AppColors.textMuted},
    ];

    final leaderboard = [
      {'name': 'You (Eleanor)', 'pts': 2450, 'rank': 1},
      {'name': 'Oliver Johnson', 'pts': 2120, 'rank': 2},
      {'name': 'Sophia Lee', 'pts': 1890, 'rank': 3},
    ];

    final earnWays = [
      {'icon': Icons.monitor_heart_rounded, 'label': 'AI-CIMT\nUsage', 'pts': '10 pts/30 min', 'max': 'Max 120 pts/day', 'color': AppColors.secondary},
      {'icon': Icons.assignment_turned_in_rounded, 'label': 'Complete\nTasks', 'pts': '20 pts/task', 'max': 'Max 100 pts/day', 'color': AppColors.indigo},
      {'icon': Icons.upload_file_rounded, 'label': 'Upload\nReports', 'pts': '50 pts/report', 'max': 'Max 100 pts/day', 'color': AppColors.primary},
      {'icon': Icons.gps_fixed_rounded, 'label': 'Daily\nGoals', 'pts': '30 pts/goal', 'max': 'Max 60 pts/day', 'color': AppColors.accent},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(child: _buildHeader()),

            // ── Trophy Hero Card ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _buildTrophyCard(totalPoints),
              ),
            ),

            // ── Points Stats Row ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _buildPointsStatsRow(todayPoints, weekPoints, monthPoints, streakDays),
              ),
            ),

            // ── Level Progress ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _buildLevelCard(currentLevel, levelName, currentXP, nextLevelXP, levelProgress),
              ),
            ),

            // ── How to Earn ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _buildHowToEarnSection(earnWays),
              ),
            ),

            // ── Badges ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _buildBadgesSection(badges),
              ),
            ),

            // ── Leaderboard ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _buildLeaderboardSection(leaderboard),
              ),
            ),

            // ── Motivational Banner ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: _buildMotivationalBanner(nextLevelXP - currentXP),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: IconButton(
              icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary, size: 20),
              onPressed: () {},
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rewards',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  'Celebrate your progress, stay motivated!',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: IconButton(
                  icon: const Icon(Icons.notifications_outlined, size: 22, color: AppColors.textPrimary),
                  onPressed: () {},
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                ),
              ),
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: AppColors.rose, shape: BoxShape.circle),
                  child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryLight,
            child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildTrophyCard(int totalPoints) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A3C26), Color(0xFF16A34A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Trophy
          const Text('🏆', style: TextStyle(fontSize: 56)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "You're doing amazing,",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const Text(
                  'Eleanor! ⭐',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Every step counts. Keep going!',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Total Points',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
              Row(
                children: [
                  Text(
                    '$totalPoints',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('⭐', style: TextStyle(fontSize: 18)),
                ],
              ),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white54),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  minimumSize: Size.zero,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('View History', style: TextStyle(color: Colors.white, fontSize: 11)),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right_rounded, color: Colors.white, size: 14),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPointsStatsRow(int today, int week, int month, int streak) {
    return Row(
      children: [
        Expanded(child: _buildStatCard('⭐', 'Today', '$today pts', 'Great effort!', AppColors.primary)),
        const SizedBox(width: 10),
        Expanded(child: _buildStatCard('🔥', 'This Week', '$week pts', '+15% ↑', AppColors.indigo)),
        const SizedBox(width: 10),
        Expanded(child: _buildStatCard('📅', 'This Month', '$month pts', '+18% ↑', AppColors.secondary)),
        const SizedBox(width: 10),
        Expanded(child: _buildStatCard('🏅', 'Streak', '$streak days', 'In a row! 🔥', AppColors.accent)),
      ],
    );
  }

  Widget _buildStatCard(String emoji, String label, String value, String sub, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color), textAlign: TextAlign.center),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(sub, style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildLevelCard(
    int level,
    String levelName,
    int currentXP,
    int nextXP,
    double progress,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          // Level badge
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Level',
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
                Text(
                  '$level',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  levelName,
                  style: const TextStyle(color: Colors.white70, fontSize: 8),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level $level: $levelName',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                const Text(
                  "You're building a strong habit!",
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: AppColors.primaryLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$currentXP / $nextXP XP',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('Next Level ${6}', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Text('🎁', style: TextStyle(fontSize: 32)),
        ],
      ),
    );
  }

  Widget _buildHowToEarnSection(List<Map<String, dynamic>> ways) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HOW TO EARN POINTS',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5),
        ),
        const SizedBox(height: 12),
        Row(
          children: ways.map((w) {
            final color = w['color'] as Color;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: w == ways.last ? 0 : 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(w['icon'] as IconData, color: color, size: 22),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      w['label'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                    ),
                    const SizedBox(height: 4),
                    Text(w['pts'] as String, style: const TextStyle(fontSize: 10, color: AppColors.textPrimary, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                    Text(w['max'] as String, style: const TextStyle(fontSize: 9, color: AppColors.textMuted), textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildBadgesSection(List<Map<String, dynamic>> badges) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'YOUR BADGES',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5),
            ),
            TextButton(
              onPressed: () {},
              child: const Row(
                children: [
                  Text('View All', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                  Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: badges.map((b) {
            final earned = b['earned'] as bool;
            final color = b['color'] as Color;
            return Column(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: earned ? color.withValues(alpha: 0.12) : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: earned ? color.withValues(alpha: 0.4) : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      b['emoji'] as String,
                      style: TextStyle(
                        fontSize: 24,
                        color: earned ? null : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  b['name'] as String,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: earned ? color : AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  (b['sub'] as String).split('\n')[0],
                  style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLeaderboardSection(List<Map<String, dynamic>> leaderboard) {
    final rankEmojis = ['🥇', '🥈', '🥉'];
    final rankColors = [AppColors.accent, AppColors.textSecondary, const Color(0xFFCD7F32)];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'LEADERBOARD',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5),
              ),
              Row(
                children: [
                  Text('This Week', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                  const Icon(Icons.expand_more_rounded, color: AppColors.primary, size: 16),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...leaderboard.asMap().entries.map((entry) {
            final i = entry.key;
            final l = entry.value;
            final isMe = (l['name'] as String).contains('Eleanor') || (l['name'] as String).contains('You');

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primaryLight : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: isMe ? Border.all(color: AppColors.primary.withValues(alpha: 0.3)) : null,
              ),
              child: Row(
                children: [
                  Text(rankEmojis[i], style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: isMe ? AppColors.primary : rankColors[i].withValues(alpha: 0.2),
                    child: Icon(Icons.person_rounded, color: isMe ? Colors.white : rankColors[i], size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l['name'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isMe ? FontWeight.bold : FontWeight.w500,
                        color: isMe ? AppColors.primary : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${l['pts']} pts',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isMe ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(rankEmojis[i], style: const TextStyle(fontSize: 16)),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          const Text(
            'Compete with yourself and others. Climb the leaderboard!',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(double.infinity, 42),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('View Full Leaderboard', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalBanner(int xpNeeded) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Keep it up!',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Text(
                  "You're $xpNeeded XP away from reaching Level 6.",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.indigo,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
              minimumSize: Size.zero,
            ),
            child: const Row(
              children: [
                Text('Keep Going', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
