import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';

class AiCimtScreen extends ConsumerStatefulWidget {
  const AiCimtScreen({super.key});

  @override
  ConsumerState<AiCimtScreen> createState() => _AiCimtScreenState();
}

class _AiCimtScreenState extends ConsumerState<AiCimtScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock data matching ai_cimt.png
  final bool _bothConnected = true;
  final double _wearTimeHours = 6;
  final double _wearTimeMinutes = 42;
  final double _wearGoalHours = 12;
  final double _affectedPct = 0.38;
  final double _healthyPct = 0.62;
  final String _affectedHand = 'Left';
  final String _healthyHand = 'Right';

  // Timeline data
  final List<Map<String, dynamic>> _timelineData = [
    {'hour': '6 AM', 'affected': 0.10, 'healthy': 0.20},
    {'hour': '8 AM', 'affected': 0.25, 'healthy': 0.55},
    {'hour': '10 AM', 'affected': 0.40, 'healthy': 0.80},
    {'hour': '12 PM', 'affected': 0.20, 'healthy': 0.45},
    {'hour': '2 PM', 'affected': 0.45, 'healthy': 0.75},
    {'hour': '4 PM', 'affected': 0.35, 'healthy': 0.65},
    {'hour': '6 PM', 'affected': 0.50, 'healthy': 0.85},
    {'hour': '8 PM', 'affected': 0.60, 'healthy': 0.90},
  ];

  // Weekly progress data
  final List<Map<String, dynamic>> _weeklyData = [
    {'week': 'Wk 1', 'value': 0.31},
    {'week': 'Wk 2', 'value': 0.34},
    {'week': 'Wk 3', 'value': 0.38},
    {'week': 'Wk 4', 'value': 0.41},
    {'week': 'Now', 'value': 0.47},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTodayTab(),
                  _buildProgressTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI-CIMT',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Hand-use monitoring with AI',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined, size: 22, color: AppColors.textPrimary),
                      onPressed: () {},
                      padding: const EdgeInsets.all(8),
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    ),
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.rose,
                          shape: BoxShape.circle,
                        ),
                        child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primaryLight,
                child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Tab bar
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: Offset(0, 1)),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              tabs: const [
                Tab(text: 'TODAY'),
                Tab(text: 'PROGRESS'),
              ],
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  // ── TODAY Tab ────────────────────────────────────────────────────────────────
  Widget _buildTodayTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMonitoringStatusBanner(),
          const SizedBox(height: 16),
          _buildTodayMonitoringCard(),
          const SizedBox(height: 16),
          _buildHandUsageCard(),
          const SizedBox(height: 16),
          _buildTimelineChart(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMonitoringStatusBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _bothConnected
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.rose.withValues(alpha: 0.3),
        ),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _bothConnected ? AppColors.primaryLight : AppColors.roseLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _bothConnected ? Icons.verified_rounded : Icons.warning_rounded,
              color: _bothConnected ? AppColors.primary : AppColors.rose,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _bothConnected ? 'Monitoring Active' : 'IMUs Not Connected',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: _bothConnected ? AppColors.primary : AppColors.rose,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _bothConnected ? 'Both IMUs connected' : 'Connect your IMU sensors',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                if (_bothConnected)
                  Row(
                    children: [
                      Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primary)),
                      const SizedBox(width: 6),
                      const Text('Data syncing in real-time', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w500)),
                    ],
                  ),
              ],
            ),
          ),
          // IMU icons
          Column(
            children: [
              _buildImuIcon('L', true),
              const SizedBox(height: 4),
              _buildImuIcon('R', _bothConnected),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImuIcon(String label, bool connected) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: connected ? AppColors.textPrimary : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: connected ? Colors.white : AppColors.textMuted,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTodayMonitoringCard() {
    final wearPct = (_wearTimeHours * 60 + _wearTimeMinutes) / (_wearGoalHours * 60);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "TODAY'S MONITORING",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMonitoringMetric(
                  Icons.watch_outlined,
                  'IMU Wear Time',
                  '${_wearTimeHours.toInt()}h ${_wearTimeMinutes.toInt()}m',
                  'of ${_wearGoalHours.toInt()}h goal',
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMonitoringMetric(
                  Icons.calendar_today_outlined,
                  'Monitoring Period',
                  '7:01 AM – 8:15 PM',
                  'Today',
                  AppColors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: wearPct,
              minHeight: 8,
              backgroundColor: AppColors.primaryLight,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(wearPct * 100).toInt()}% of daily goal reached',
            style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildMonitoringMetric(
    IconData icon,
    String label,
    String value,
    String sub,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          Text(sub, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildHandUsageCard() {
    final difference = ((_healthyPct - _affectedPct) * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'HAND USAGE TODAY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.textMuted),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Text('Affected Hand: ', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text(
                      _affectedHand,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const Icon(Icons.expand_more_rounded, size: 14, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              // Affected hand
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'AFFECTED HAND',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      '($_affectedHand)',
                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(_affectedPct * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _affectedPct,
                        minHeight: 8,
                        backgroundColor: AppColors.primaryLight,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(_affectedPct * 6.7).toStringAsFixed(0)}h ${((_affectedPct * 6.7 % 1) * 60).toInt()}m',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),

              // Hand graphic
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: _affectedPct,
                        strokeWidth: 6,
                        backgroundColor: AppColors.secondaryLight,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.back_hand_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(width: 4),
                          Icon(Icons.back_hand_rounded, color: AppColors.secondary, size: 20),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Healthy hand
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'OTHER HAND',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      '($_healthyHand)',
                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(_healthyPct * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _healthyPct,
                        minHeight: 8,
                        backgroundColor: AppColors.secondaryLight,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(_healthyPct * 6.7).toStringAsFixed(0)}h ${((_healthyPct * 6.7 % 1) * 60).toInt()}m',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.trending_up_rounded, color: AppColors.accent, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Hand-use difference: $difference%',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Keep it up! Aim to increase ${_affectedHand.toLowerCase()} hand use.',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineChart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'HAND USAGE THROUGHOUT THE DAY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              Row(
                children: [
                  _buildLegendDot(AppColors.primary, 'Left Hand'),
                  const SizedBox(width: 10),
                  _buildLegendDot(AppColors.secondary, 'Right Hand'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: CustomPaint(
              painter: _TimelineChartPainter(data: _timelineData),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          // Time labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _timelineData
                .map((d) => Text(
                      d['hour'] as String,
                      style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
                    ))
                .toList(),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildInsightChip(
                  Icons.access_time_rounded,
                  'Most Active',
                  '10 AM – 2 PM',
                  'Great job staying active!',
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInsightChip(
                  Icons.local_fire_department_rounded,
                  'Daily Activity',
                  'High',
                  'You were consistent today.',
                  AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildInsightChip(
    IconData icon,
    String label,
    String value,
    String sub,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
                Text(sub, style: const TextStyle(fontSize: 9, color: AppColors.textMuted), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── PROGRESS Tab ─────────────────────────────────────────────────────────────
  Widget _buildProgressTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProgressSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'YOUR PROGRESS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              // Period selector
              Row(
                children: ['Week', 'Month', '3 Months'].map((p) {
                  final isActive = p == 'Week';
                  return GestureDetector(
                    onTap: () {},
                    child: Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isActive ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        p,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isActive ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Affected Hand Usage Trend',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.arrow_upward_rounded, color: AppColors.primary, size: 12),
                    SizedBox(width: 2),
                    Text('16% improvement', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Weekly trend chart
          SizedBox(
            height: 150,
            child: CustomPaint(
              painter: _WeeklyTrendPainter(data: _weeklyData),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 8),
          // Week labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _weeklyData
                .map((d) => Text(
                      d['week'] as String,
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          // Weekly comparison list
          const Text(
            'Weekly Comparison',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          ..._weeklyData.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: Text(d['week'] as String,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: d['value'] as double,
                          minHeight: 8,
                          backgroundColor: AppColors.primaryLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${((d['value'] as double) * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ── Custom Chart Painters ────────────────────────────────────────────────────
class _TimelineChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  _TimelineChartPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final affectedPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final healthyPaint = Paint()
      ..color = AppColors.secondary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaintA = Paint()..color = AppColors.primary;
    final dotPaintH = Paint()..color = AppColors.secondary;

    final affectedPath = Path();
    final healthyPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final ay = size.height - (data[i]['affected'] as double) * size.height;
      final hy = size.height - (data[i]['healthy'] as double) * size.height;

      if (i == 0) {
        affectedPath.moveTo(x, ay);
        healthyPath.moveTo(x, hy);
      } else {
        affectedPath.lineTo(x, ay);
        healthyPath.lineTo(x, hy);
      }

      // Dots
      canvas.drawCircle(Offset(x, ay), 4, dotPaintA);
      canvas.drawCircle(Offset(x, hy), 4, dotPaintH);
    }

    canvas.drawPath(affectedPath, affectedPaint);
    canvas.drawPath(healthyPath, healthyPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WeeklyTrendPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  _WeeklyTrendPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    final whiteDotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final linePath = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - (data[i]['value'] as double) / 0.6 * size.height;

      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(linePath, linePaint);

    // Draw dots + percentage labels
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - (data[i]['value'] as double) / 0.6 * size.height;
      final pct = '${((data[i]['value'] as double) * 100).toInt()}%';

      canvas.drawCircle(Offset(x, y), 6, dotPaint);
      canvas.drawCircle(Offset(x, y), 3, whiteDotPaint);

      // Label above dot
      final tp = TextPainter(
        text: TextSpan(
          text: pct,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, y - 18));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
