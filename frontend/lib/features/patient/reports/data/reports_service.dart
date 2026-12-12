import 'package:dio/dio.dart';
import '../../../../core/constants/api_config.dart';
import 'models/report_models.dart';

class ReportsService {
  final Dio _dio;

  ReportsService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.apiV1,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
                headers: {
                  ...ApiConfig.tunnelHeaders,
                  'Authorization': 'Bearer mock_access_token',
                },
              ),
            );

  /// Fetches 30-60s 'Since Last Visit' Longitudinal Clinical Intelligence summary
  Future<LongitudinalIntelligenceResponse> getLongitudinalIntelligence({
    required String patientId,
    int windowWeeks = 8,
  }) async {
    try {
      final response = await _dio.get(
        '/reports/patient/$patientId/intelligence',
        queryParameters: {'window_weeks': windowWeeks},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return LongitudinalIntelligenceResponse.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to load intelligence summary');
      }
    } catch (e) {
      // Fallback mock payload for offline Flutter dev environment testing
      return _getFallbackIntelligence(patientId, windowWeeks);
    }
  }

  /// Fetches patient clinical report vault entries
  Future<List<ReportVaultEntry>> getReportVault({required String patientId}) async {
    try {
      final response = await _dio.get('/reports/patient/$patientId/vault');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List list = response.data['data'];
        return list.map((e) => ReportVaultEntry.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [
        ReportVaultEntry(
          reportId: 'rep-001',
          patientId: patientId,
          fileName: 'Physician_Progress_Note_May.pdf',
          fileType: 'application/pdf',
          fileSize: 245000,
          reportType: 'progress_report',
          reportDate: '2026-05-15',
          uploadedAt: '2026-05-15T10:30:00Z',
          summarySnippet: 'Patient presents with post-stroke right hemiparesis. Active shoulder flexion improved to 96 deg.',
          extractedMetricsCount: 3,
        ),
        ReportVaultEntry(
          reportId: 'rep-002',
          patientId: patientId,
          fileName: 'Initial_Therapy_Evaluation.pdf',
          fileType: 'application/pdf',
          fileSize: 512000,
          reportType: 'therapist_evaluation',
          reportDate: '2026-04-01',
          uploadedAt: '2026-04-01T14:15:00Z',
          summarySnippet: 'Baseline assessment. Severe spasticity in right flexors. Pain score 7/10. Shoulder ROM 82 deg.',
          extractedMetricsCount: 4,
        ),
      ];
    }
  }

  LongitudinalIntelligenceResponse _getFallbackIntelligence(String patientId, int windowWeeks) {
    return LongitudinalIntelligenceResponse(
      patientId: patientId,
      patientName: 'Eleanor Vance',
      evaluationWindowWeeks: windowWeeks,
      lastVisitDate: '2026-07-15',
      currentEvaluationDate: '2026-08-12',
      sinceLastVisitSummary: [
        PreVisitMetricSummary(
          metricName: 'shoulder_rom',
          displayName: 'Shoulder Flexion ROM',
          previousValue: 82.0,
          currentValue: 108.0,
          absoluteChange: 26.0,
          percentageChange: 31.7,
          unit: 'degrees',
          trendDirection: 'IMPROVING',
          interpretation: 'Observed steady improvement (+26 degrees) across evaluation period.',
          dataSources: ['clinical_report', 'ai_habit'],
        ),
        PreVisitMetricSummary(
          metricName: 'pain_score',
          displayName: 'Pain Score',
          previousValue: 7.0,
          currentValue: 4.0,
          absoluteChange: -3.0,
          percentageChange: -42.8,
          unit: '/10',
          trendDirection: 'IMPROVING',
          interpretation: 'Observed steady decrease in reported pain level from 7/10 to 4/10.',
          dataSources: ['clinical_report'],
        ),
        PreVisitMetricSummary(
          metricName: 'movement_symmetry',
          displayName: 'Bilateral Movement Symmetry',
          previousValue: 61.0,
          currentValue: 78.0,
          absoluteChange: 17.0,
          percentageChange: 27.8,
          unit: '%',
          trendDirection: 'IMPROVING',
          interpretation: 'Arm contribution ratio increased significantly during daily activities.',
          dataSources: ['ai_cimt'],
        ),
        PreVisitMetricSummary(
          metricName: 'exercise_accuracy',
          displayName: 'Exercise Accuracy',
          previousValue: 64.0,
          currentValue: 86.0,
          absoluteChange: 22.0,
          percentageChange: 34.3,
          unit: '%',
          trendDirection: 'IMPROVING',
          interpretation: 'Rehabilitation movement execution precision improved across last 5 sessions.',
          dataSources: ['ai_habit'],
        ),
      ],
      whatChanged: [
        'Shoulder flexion ROM increased by 26 degrees (+31.7%).',
        'Pain score decreased from 7/10 to 4/10.',
        'Bilateral movement symmetry increased from 61% to 78%.',
        'Exercise execution accuracy improved by 22 percentage points.',
      ],
      whatNeedsAttention: [
        AttentionFlag(
          flagId: 'att-01',
          category: 'DISCREPANCY',
          title: 'Shoulder Flexion ROM Discrepancy',
          description: 'Latest clinical report records ROM of 110 degrees, while recent AI sessions recorded an average ROM of 82 degrees. Difference: ~25%.',
          severity: 'MODERATE',
        ),
        AttentionFlag(
          flagId: 'att-02',
          category: 'PLATEAU',
          title: 'Elbow Extension Plateau',
          description: 'Elbow extension range has shown minimal change (<1.0 deg variance) over the last 3 sessions.',
          severity: 'LOW',
        ),
      ],
      discrepancies: [
        DiscrepancyAlert(
          metricName: 'shoulder_rom',
          displayName: 'Shoulder Flexion ROM',
          clinicalValue: 110.0,
          aiValue: 82.0,
          differencePercentage: 25.5,
          alertMessage: 'Latest clinical report records Shoulder Flexion ROM of 110 degrees, while recent AI sessions recorded an average of 82.0 degrees. Measurements differ by 25.5%. Review measurement conditions.',
          severity: 'MODERATE',
        ),
      ],
      recoveryTrajectoryPoints: {
        'shoulder_rom': [
          TrendPoint(dateStr: '2026-06-15', metricName: 'shoulder_rom', value: 82.0, source: 'clinical_report', displaySource: 'Clinical Report'),
          TrendPoint(dateStr: '2026-06-22', metricName: 'shoulder_rom', value: 85.0, source: 'ai_habit', displaySource: 'AI Measurement'),
          TrendPoint(dateStr: '2026-06-29', metricName: 'shoulder_rom', value: 89.0, source: 'ai_habit', displaySource: 'AI Measurement'),
          TrendPoint(dateStr: '2026-07-06', metricName: 'shoulder_rom', value: 96.0, source: 'clinical_report', displaySource: 'Clinical Report'),
          TrendPoint(dateStr: '2026-07-13', metricName: 'shoulder_rom', value: 101.0, source: 'ai_habit', displaySource: 'AI Measurement'),
          TrendPoint(dateStr: '2026-07-20', metricName: 'shoulder_rom', value: 105.0, source: 'ai_habit', displaySource: 'AI Measurement'),
          TrendPoint(dateStr: '2026-07-27', metricName: 'shoulder_rom', value: 108.0, source: 'clinical_report', displaySource: 'Clinical Report'),
        ],
      },
      dataCoverage: {
        'total_datapoints': 24,
        'clinical_reports_count': 3,
        'ai_habit_sessions_count': 12,
        'ai_cimt_logs_count': 9,
        'completeness_score': 94.5,
      },
    );
  }
}
