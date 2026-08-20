class AICIMTMetrics {
  final String patientId;
  final String dateStr;
  final double affectedArmUsageMins;
  final double healthyArmUsageMins;
  final double armContributionRatio;
  final double symmetryIndex;
  final bool learnedNonuseDetected;
  final String learnedNonuseRiskLevel; // LOW, MODERATE, HIGH
  final String trendDirection; // IMPROVING, STABLE, DECLINING
  final double dailyActiveHours;

  const AICIMTMetrics({
    required this.patientId,
    required this.dateStr,
    required this.affectedArmUsageMins,
    required this.healthyArmUsageMins,
    required this.armContributionRatio,
    required this.symmetryIndex,
    required this.learnedNonuseDetected,
    required this.learnedNonuseRiskLevel,
    required this.trendDirection,
    required this.dailyActiveHours,
  });

  factory AICIMTMetrics.fromJson(Map<String, dynamic> j) => AICIMTMetrics(
        patientId: j['patient_id'] as String? ?? '',
        dateStr: j['date_str'] as String? ?? '',
        affectedArmUsageMins: (j['affected_arm_usage_mins'] as num).toDouble(),
        healthyArmUsageMins: (j['healthy_arm_usage_mins'] as num).toDouble(),
        armContributionRatio: (j['arm_contribution_ratio'] as num).toDouble(),
        symmetryIndex: (j['symmetry_index'] as num).toDouble(),
        learnedNonuseDetected: j['learned_nonuse_detected'] as bool? ?? false,
        learnedNonuseRiskLevel: j['learned_nonuse_risk_level'] as String? ?? 'LOW',
        trendDirection: j['trend_direction'] as String? ?? 'STABLE',
        dailyActiveHours: (j['daily_active_hours'] as num).toDouble(),
      );
}

class AICIMTDashboard {
  final AICIMTMetrics today;
  final List<AICIMTMetrics> weeklySummary;
  final List<AICIMTMetrics> monthlySummary;

  const AICIMTDashboard({
    required this.today,
    required this.weeklySummary,
    required this.monthlySummary,
  });

  factory AICIMTDashboard.fromJson(Map<String, dynamic> j) => AICIMTDashboard(
        today: AICIMTMetrics.fromJson(j['today'] as Map<String, dynamic>),
        weeklySummary: (j['weekly_summary'] as List<dynamic>? ?? [])
            .map((e) => AICIMTMetrics.fromJson(e as Map<String, dynamic>))
            .toList(),
        monthlySummary: (j['monthly_summary'] as List<dynamic>? ?? [])
            .map((e) => AICIMTMetrics.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
