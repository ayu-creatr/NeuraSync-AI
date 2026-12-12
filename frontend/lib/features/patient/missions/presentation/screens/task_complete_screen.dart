import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class TaskCompleteScreen extends StatelessWidget {
  final String missionTitle;
  final int durationSeconds;
  final int repetitions;
  final double score;
  final int movementQuality;
  final int affectedHandUsage;
  final List<String> clinicalFeedback;
  final bool objectDetected;
  final bool compensationDetected;
  // Hand usage breakdown from vision analysis
  final double leftHandPct;
  final double rightHandPct;
  final int totalVisionFrames;

  const TaskCompleteScreen({
    super.key,
    required this.missionTitle,
    required this.durationSeconds,
    required this.repetitions,
    required this.score,
    required this.movementQuality,
    required this.affectedHandUsage,
    this.clinicalFeedback = const [],
    this.objectDetected = false,
    this.compensationDetected = false,
    this.leftHandPct = 0.0,
    this.rightHandPct = 0.0,
    this.totalVisionFrames = 0,
  });

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final scoreColor = score >= 75
        ? AppColors.primary
        : score >= 50
            ? AppColors.accent
            : AppColors.rose;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // Trophy / Success icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(child: Text(score >= 70 ? '🎉' : '💪', style: const TextStyle(fontSize: 48))),
              ),

              const SizedBox(height: 20),

              Text(
                score >= 70 ? 'Task Completed!' : 'Session Recorded',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),

              const SizedBox(height: 6),

              Text(
                missionTitle,
                style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Main Results Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: Offset(0, 3))],
                ),
                child: Column(
                  children: [
                    // Score circle
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${score.toInt()}',
                            style: TextStyle(fontSize: 52, fontWeight: FontWeight.bold, color: scoreColor),
                          ),
                          Text(
                            '/100',
                            style: TextStyle(fontSize: 20, color: scoreColor.withValues(alpha: 0.6), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'AI-HABIT Fusion Score',
                      style: TextStyle(fontSize: 13, color: scoreColor, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 14),
                    _buildRow('Movement Quality', '$movementQuality%', AppColors.primary),
                    const Divider(height: 16),
                    _buildRow('Affected Hand Usage', '$affectedHandUsage%', AppColors.indigo),
                    const Divider(height: 16),
                    _buildRow('Repetitions Detected', '$repetitions', AppColors.textPrimary),
                    const Divider(height: 16),
                    _buildRow('Total Duration', _formatDuration(durationSeconds), AppColors.textPrimary),
                    const Divider(height: 16),
                    _buildRow('Object Interaction', objectDetected ? 'Detected ✓' : 'Not Detected', objectDetected ? AppColors.primary : AppColors.rose),
                    const Divider(height: 16),
                    _buildRow('Compensation Pattern', compensationDetected ? 'Detected ⚠' : 'None Detected ✓', compensationDetected ? AppColors.accent : AppColors.primary),
                  ],
                ),
              ),

              // Hand Usage Breakdown Card
              if (totalVisionFrames > 0) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.pan_tool_alt_rounded, size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          const Text('Hand Usage Analysis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
                          const Spacer(),
                          Text('$totalVisionFrames frames', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildHandBar('✋ Left Hand', leftHandPct, AppColors.indigo),
                      const SizedBox(height: 10),
                      _buildHandBar('🤚 Right Hand', rightHandPct, AppColors.primary),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      _buildDominantHandRow(),
                    ],
                  ),
                ),
              ],

              // Clinical Feedback from AI
              if (clinicalFeedback.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.psychology_rounded, size: 18, color: AppColors.primary),
                        SizedBox(width: 6),
                        Text('AI Clinical Feedback', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
                      ]),
                      const SizedBox(height: 10),
                      ...clinicalFeedback.map((fb) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Expanded(child: Text(fb, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.4))),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // XP Reward Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF15803D), Color(0xFF16A34A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    const Row(children: [
                      Text('⭐', style: TextStyle(fontSize: 24)),
                      SizedBox(width: 8),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('+50 XP Earned', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Rehab session bonus', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ]),
                    ]),
                    const Row(children: [
                      Text('🔥', style: TextStyle(fontSize: 24)),
                      SizedBox(width: 8),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Streak +1', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        Text('Keep going!', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ]),
                    ]),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Back to Home', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildHandBar(String hand, double pct, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(hand, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text('${(pct * 100).toInt()}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 10,
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildDominantHandRow() {
    String label;
    Color color;
    IconData icon;

    if (leftHandPct > rightHandPct + 0.1) {
      label = 'Left hand was dominant this session';
      color = AppColors.indigo;
      icon = Icons.back_hand_rounded;
    } else if (rightHandPct > leftHandPct + 0.1) {
      label = 'Right hand was dominant this session';
      color = AppColors.primary;
      icon = Icons.front_hand_rounded;
    } else {
      label = 'Both hands used equally';
      color = AppColors.accent;
      icon = Icons.swap_horiz_rounded;
    }

    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ),
      ],
    );
  }
}
