

class PreVisitMetricSummary {
  final String metricName;
  final String displayName;
  final double previousValue;
  final double currentValue;
  final double absoluteChange;
  final double percentageChange;
  final String unit;
  final String trendDirection; // IMPROVING, STABLE, DECLINING, PLATEAU
  final String interpretation;
  final List<String> dataSources;

  PreVisitMetricSummary({
    required this.metricName,
    required this.displayName,
    required this.previousValue,
    required this.currentValue,
    required this.absoluteChange,
    required this.percentageChange,
    required this.unit,
    required this.trendDirection,
    required this.interpretation,
    required this.dataSources,
  });

  factory PreVisitMetricSummary.fromJson(Map<String, dynamic> json) {
    return PreVisitMetricSummary(
      metricName: json['metric_name'] ?? '',
      displayName: json['display_name'] ?? '',
      previousValue: (json['previous_value'] ?? 0.0).toDouble(),
      currentValue: (json['current_value'] ?? 0.0).toDouble(),
      absoluteChange: (json['absolute_change'] ?? 0.0).toDouble(),
      percentageChange: (json['percentage_change'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? '',
      trendDirection: json['trend_direction'] ?? 'STABLE',
      interpretation: json['interpretation'] ?? '',
      dataSources: List<String>.from(json['data_sources'] ?? []),
    );
  }
}

class DiscrepancyAlert {
  final String metricName;
  final String displayName;
  final double clinicalValue;
  final double aiValue;
  final double differencePercentage;
  final String alertMessage;
  final String severity;

  DiscrepancyAlert({
    required this.metricName,
    required this.displayName,
    required this.clinicalValue,
    required this.aiValue,
    required this.differencePercentage,
    required this.alertMessage,
    required this.severity,
  });

  factory DiscrepancyAlert.fromJson(Map<String, dynamic> json) {
    return DiscrepancyAlert(
      metricName: json['metric_name'] ?? '',
      displayName: json['display_name'] ?? '',
      clinicalValue: (json['clinical_value'] ?? 0.0).toDouble(),
      aiValue: (json['ai_value'] ?? 0.0).toDouble(),
      differencePercentage: (json['difference_percentage'] ?? 0.0).toDouble(),
      alertMessage: json['alert_message'] ?? '',
      severity: json['severity'] ?? 'MODERATE',
    );
  }
}

class AttentionFlag {
  final String flagId;
  final String category;
  final String title;
  final String description;
  final String severity;

  AttentionFlag({
    required this.flagId,
    required this.category,
    required this.title,
    required this.description,
    required this.severity,
  });

  factory AttentionFlag.fromJson(Map<String, dynamic> json) {
    return AttentionFlag(
      flagId: json['flag_id'] ?? '',
      category: json['category'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      severity: json['severity'] ?? 'MODERATE',
    );
  }
}

class TrendPoint {
  final String dateStr;
  final String metricName;
  final double value;
  final String source;
  final String displaySource;

  TrendPoint({
    required this.dateStr,
    required this.metricName,
    required this.value,
    required this.source,
    required this.displaySource,
  });

  factory TrendPoint.fromJson(Map<String, dynamic> json) {
    return TrendPoint(
      dateStr: json['date_str'] ?? '',
      metricName: json['metric_name'] ?? '',
      value: (json['value'] ?? 0.0).toDouble(),
      source: json['source'] ?? '',
      displaySource: json['display_source'] ?? '',
    );
  }
}

class ReportVaultEntry {
  final String reportId;
  final String patientId;
  final String fileName;
  final String fileType;
  final int fileSize;
  final String reportType;
  final String reportDate;
  final String uploadedAt;
  final String summarySnippet;
  final int extractedMetricsCount;

  ReportVaultEntry({
    required this.reportId,
    required this.patientId,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.reportType,
    required this.reportDate,
    required this.uploadedAt,
    required this.summarySnippet,
    required this.extractedMetricsCount,
  });

  factory ReportVaultEntry.fromJson(Map<String, dynamic> json) {
    return ReportVaultEntry(
      reportId: json['report_id'] ?? '',
      patientId: json['patient_id'] ?? '',
      fileName: json['file_name'] ?? '',
      fileType: json['file_type'] ?? '',
      fileSize: json['file_size'] ?? 0,
      reportType: json['report_type'] ?? 'clinical_summary',
      reportDate: json['report_date'] ?? '',
      uploadedAt: json['uploaded_at'] ?? '',
      summarySnippet: json['summary_snippet'] ?? '',
      extractedMetricsCount: json['extracted_metrics_count'] ?? 0,
    );
  }
}

class LongitudinalIntelligenceResponse {
  final String patientId;
  final String patientName;
  final int evaluationWindowWeeks;
  final String lastVisitDate;
  final String currentEvaluationDate;
  final List<PreVisitMetricSummary> sinceLastVisitSummary;
  final List<String> whatChanged;
  final List<AttentionFlag> whatNeedsAttention;
  final List<DiscrepancyAlert> discrepancies;
  final Map<String, List<TrendPoint>> recoveryTrajectoryPoints;
  final Map<String, dynamic> dataCoverage;

  LongitudinalIntelligenceResponse({
    required this.patientId,
    required this.patientName,
    required this.evaluationWindowWeeks,
    required this.lastVisitDate,
    required this.currentEvaluationDate,
    required this.sinceLastVisitSummary,
    required this.whatChanged,
    required this.whatNeedsAttention,
    required this.discrepancies,
    required this.recoveryTrajectoryPoints,
    required this.dataCoverage,
  });

  factory LongitudinalIntelligenceResponse.fromJson(Map<String, dynamic> json) {
    var rawTrajectory = json['recovery_trajectory_points'] as Map<String, dynamic>? ?? {};
    Map<String, List<TrendPoint>> trajectoryMap = {};
    rawTrajectory.forEach((key, val) {
      if (val is List) {
        trajectoryMap[key] = val.map((e) => TrendPoint.fromJson(e)).toList();
      }
    });

    return LongitudinalIntelligenceResponse(
      patientId: json['patient_id'] ?? '',
      patientName: json['patient_name'] ?? '',
      evaluationWindowWeeks: json['evaluation_window_weeks'] ?? 8,
      lastVisitDate: json['last_visit_date'] ?? '',
      currentEvaluationDate: json['current_evaluation_date'] ?? '',
      sinceLastVisitSummary: (json['since_last_visit_summary'] as List? ?? [])
          .map((e) => PreVisitMetricSummary.fromJson(e))
          .toList(),
      whatChanged: List<String>.from(json['what_changed'] ?? []),
      whatNeedsAttention: (json['what_needs_attention'] as List? ?? [])
          .map((e) => AttentionFlag.fromJson(e))
          .toList(),
      discrepancies: (json['discrepancies'] as List? ?? [])
          .map((e) => DiscrepancyAlert.fromJson(e))
          .toList(),
      recoveryTrajectoryPoints: trajectoryMap,
      dataCoverage: json['data_coverage'] as Map<String, dynamic>? ?? {},
    );
  }
}
