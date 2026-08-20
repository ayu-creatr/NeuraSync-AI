import 'package:flutter/material.dart';
import 'package:neuralink_frontend/core/theme/app_colors.dart';
import '../../data/models/report_models.dart';
import '../../data/reports_service.dart';
import '../widgets/since_last_visit_card.dart';
import '../widgets/metric_summary_table.dart';
import '../widgets/discrepancy_alert.dart';
import '../widgets/what_changed_card.dart';
import '../widgets/trend_chart.dart';
import '../widgets/report_vault_card.dart';

class PatientProgressScreen extends StatefulWidget {
  const PatientProgressScreen({super.key});

  @override
  State<PatientProgressScreen> createState() => _PatientProgressScreenState();
}

class _PatientProgressScreenState extends State<PatientProgressScreen> {
  final ReportsService _reportsService = ReportsService();
  final String _demoPatientId = '00000000-0000-0000-0000-000000000000';

  int _selectedWindowWeeks = 8;
  bool _isLoading = true;

  LongitudinalIntelligenceResponse? _intelligence;
  List<ReportVaultEntry> _vaultReports = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final intel = await _reportsService.getLongitudinalIntelligence(
        patientId: _demoPatientId,
        windowWeeks: _selectedWindowWeeks,
      );
      final vault = await _reportsService.getReportVault(patientId: _demoPatientId);

      setState(() {
        _intelligence = intel;
        _vaultReports = vault;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Longitudinal Clinical Intelligence'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        actions: [
          PopupMenuButton<int>(
            initialValue: _selectedWindowWeeks,
            icon: const Icon(Icons.date_range_rounded, color: AppColors.primary),
            onSelected: (weeks) {
              setState(() => _selectedWindowWeeks = weeks);
              _loadDashboardData();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 4, child: Text('Past 4 Weeks')),
              const PopupMenuItem(value: 8, child: Text('Past 8 Weeks')),
              const PopupMenuItem(value: 12, child: Text('Past 12 Weeks')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _intelligence == null
              ? const Center(child: Text('Failed to load clinical intelligence summary.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Hero "Since Last Visit" 30-60s Dashboard Card
                      SinceLastVisitCard(intelligence: _intelligence!),
                      const SizedBox(height: 16),

                      // 2. Discrepancy Alerts (if any)
                      ..._intelligence!.discrepancies.map((d) => DiscrepancyAlertCard(alert: d)),

                      // 3. What Changed Card
                      WhatChangedCard(changes: _intelligence!.whatChanged),
                      const SizedBox(height: 16),

                      // 4. What Needs Attention Card
                      if (_intelligence!.whatNeedsAttention.isNotEmpty) ...[
                        AttentionCard(flags: _intelligence!.whatNeedsAttention),
                        const SizedBox(height: 16),
                      ],

                      // 5. Previous vs Current Metric Comparison Table
                      MetricSummaryTableWidget(metrics: _intelligence!.sinceLastVisitSummary),
                      const SizedBox(height: 16),

                      // 6. Recovery Trajectory Timeline Graph
                      TrendChartWidget(trajectoryData: _intelligence!.recoveryTrajectoryPoints),
                      const SizedBox(height: 16),

                      // 7. Clinical Document Vault
                      ReportVaultCard(reports: _vaultReports),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }
}
