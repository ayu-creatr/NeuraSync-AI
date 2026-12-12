import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class TherapistAnalyticsScreen extends StatefulWidget {
  const TherapistAnalyticsScreen({super.key});

  @override
  State<TherapistAnalyticsScreen> createState() => _TherapistAnalyticsScreenState();
}

class _TherapistAnalyticsScreenState extends State<TherapistAnalyticsScreen> {
  String _timeframe = 'This Month';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Filter Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Clinic Population Health',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '12 Assigned Neuro-rehabilitation Patients',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _timeframe,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                        items: ['This Week', 'This Month', 'Last 90 Days']
                            .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _timeframe = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // KPI Cards Grid
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      title: 'Avg Compliance',
                      value: '88.4%',
                      trend: '+4.2% vs last mo',
                      isPositive: true,
                      icon: Icons.check_circle_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildKpiCard(
                      title: 'Bimanual Ratio',
                      value: '1 : 1.34',
                      trend: '+12% affected hand',
                      isPositive: true,
                      icon: Icons.front_hand_rounded,
                      color: AppColors.indigo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      title: 'Active Sessions',
                      value: '264',
                      trend: '22 sessions / day',
                      isPositive: true,
                      icon: Icons.bolt_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildKpiCard(
                      title: 'At-Risk Flags',
                      value: '2',
                      trend: 'Requires review',
                      isPositive: false,
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.rose,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Recovery Velocity Distribution
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Cohort Progress Distribution',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                        ),
                        Text('12 Patients', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildDistributionBar('Accelerated Recovery (>90% target)', 0.42, AppColors.primary, '5 pts'),
                    const SizedBox(height: 12),
                    _buildDistributionBar('On Track (70% - 90% target)', 0.42, AppColors.indigo, '5 pts'),
                    const SizedBox(height: 12),
                    _buildDistributionBar('Needs Intervention (<70% target)', 0.16, AppColors.rose, '2 pts'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // High Priority Patients
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.priority_high_rounded, size: 18, color: AppColors.rose),
                        SizedBox(width: 6),
                        Text(
                          'Patients Requiring Protocol Review',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildPatientActionTile(
                      name: 'Robert Davis',
                      issue: 'Sub-threshold affected hand usage (31%) over last 4 sessions',
                      avatar: 'RD',
                      accent: AppColors.rose,
                    ),
                    const Divider(height: 18),
                    _buildPatientActionTile(
                      name: 'Clara Oswald',
                      issue: 'Trunk compensation pattern detected during bimanual reach',
                      avatar: 'CO',
                      accent: AppColors.accent,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String trend,
    required bool isPositive,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              Text(
                value,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          Text(
            trend,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isPositive ? AppColors.primary : AppColors.rose,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionBar(String label, double ratio, Color color, String count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
            Text(count, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildPatientActionTile({
    required String name,
    required String issue,
    required String avatar,
    required Color accent,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: accent.withValues(alpha: 0.15),
          child: Text(avatar, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accent)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
              const SizedBox(height: 2),
              Text(issue, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }
}
