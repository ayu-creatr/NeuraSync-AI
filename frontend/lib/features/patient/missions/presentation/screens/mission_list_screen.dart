import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../data/models/mission_model.dart';
import '../providers/mission_provider.dart';
import 'task_pre_session_screen.dart';

class MissionListScreen extends ConsumerStatefulWidget {
  const MissionListScreen({super.key});

  @override
  ConsumerState<MissionListScreen> createState() => _MissionListScreenState();
}

class _MissionListScreenState extends ConsumerState<MissionListScreen> {
  // Track which mission button is being pressed to show per-card loading
  String? _startingMissionId;

  @override
  void initState() {
    super.initState();
    // Refresh missions list when we arrive at this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(missionNotifierProvider.notifier).fetchMissions();
    });
  }

  Future<void> _handleStartTask(MissionModel mission) async {
    if (_startingMissionId != null) return; // already starting one

    setState(() => _startingMissionId = mission.id);

    try {
      final notifier = ref.read(missionNotifierProvider.notifier);
      final session = await notifier.startSession(mission.id);

      if (!mounted) return;

      if (session != null) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TaskPreSessionScreen(
              mission: mission,
              session: session,
            ),
          ),
        );
        // After returning from session, refresh the mission list
        if (mounted) {
          notifier.refreshMissions();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not start task. Please try again.'),
              backgroundColor: AppColors.rose,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _startingMissionId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(missionNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Today's Tasks",
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: state.isLoading && state.missions.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : state.missions.isEmpty
              ? const Center(
                  child: Text(
                    'No tasks assigned for today.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                  itemCount: state.missions.length,
                  itemBuilder: (context, index) {
                    final mission = state.missions[index];
                    final isCompleted = mission.status == 'completed';
                    final isStarting = _startingMissionId == mission.id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isCompleted
                              ? AppColors.primary.withValues(alpha: 0.3)
                              : AppColors.border,
                        ),
                        boxShadow: const [
                          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Title Row ──
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    color: isCompleted ? AppColors.primaryLight : AppColors.surfaceLight,
                                    child: Icon(
                                      _getTaskIcon(mission.title),
                                      color: isCompleted ? AppColors.primary : AppColors.textSecondary,
                                      size: 26,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        mission.title,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isCompleted ? AppColors.textSecondary : AppColors.textPrimary,
                                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(Icons.category_outlined, size: 12, color: AppColors.textMuted),
                                          const SizedBox(width: 4),
                                          Text(
                                            mission.category,
                                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Status badge
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isCompleted ? AppColors.primaryLight : AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isCompleted ? Icons.check_circle_rounded : Icons.pending_rounded,
                                        size: 13,
                                        color: isCompleted ? AppColors.primary : AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isCompleted ? 'Done' : 'Pending',
                                        style: TextStyle(
                                          color: isCompleted ? AppColors.primary : AppColors.textSecondary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // ── Description ──
                            Text(
                              'Prescribed rehabilitation exercise focusing on ${mission.category.toLowerCase()}.',
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.3),
                            ),
                            const SizedBox(height: 12),

                            // ── Badges row ──
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _buildBadge(Icons.timer_outlined, '${mission.estimatedMinutes}', AppColors.primary),
                                _buildBadge(Icons.bar_chart_rounded, mission.difficulty, _getDiffColor(mission.difficulty)),
                                _buildBadge(Icons.pan_tool_outlined, mission.requiredObject, AppColors.indigo),
                              ],
                            ),

                            // ── Start Task Button (only for pending) ──
                            if (!isCompleted) ...[
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: isStarting ? null : () => _handleStartTask(mission),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
                                    padding: const EdgeInsets.symmetric(vertical: 13),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    elevation: 0,
                                  ),
                                  icon: isStarting
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.play_arrow_rounded, size: 20),
                                  label: Text(
                                    isStarting ? 'Starting...' : 'Start Task',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ),
                              ),
                            ],

                            // ── Completed info ──
                            if (isCompleted && mission.sessions.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              const Divider(height: 1, color: AppColors.borderLight),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Score: ${mission.sessions.last.score?.toInt() ?? '—'}%',
                                    style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.check_circle_outline_rounded, size: 14, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  const Text('Completed', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Color _getDiffColor(String diff) {
    switch (diff.toLowerCase()) {
      case 'easy':
        return AppColors.primary;
      case 'medium':
        return AppColors.accent;
      case 'hard':
        return AppColors.rose;
      default:
        return AppColors.primary;
    }
  }

  IconData _getTaskIcon(String title) {
    final t = title.toLowerCase();
    if (t.contains('bottle')) return Icons.water_drop_outlined;
    if (t.contains('towel') || t.contains('fold')) return Icons.dry_cleaning_outlined;
    if (t.contains('cup') || t.contains('stack')) return Icons.coffee_outlined;
    return Icons.fitness_center_outlined;
  }
}
