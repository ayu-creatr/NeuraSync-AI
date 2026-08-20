import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../patient/reports/presentation/widgets/since_last_visit_card.dart';
import '../../../patient/reports/presentation/widgets/metric_summary_table.dart';
import '../../../patient/reports/presentation/widgets/discrepancy_alert.dart';
import '../../../patient/reports/presentation/widgets/what_changed_card.dart';
import '../../../patient/reports/presentation/widgets/trend_chart.dart';
import '../../data/models/therapist_models.dart';
import '../../data/therapist_service.dart';
import 'add_clinical_note_dialog.dart';

class TherapistPatientDetailScreen extends StatefulWidget {
  final String patientId;

  const TherapistPatientDetailScreen({super.key, required this.patientId});

  @override
  State<TherapistPatientDetailScreen> createState() => _TherapistPatientDetailScreenState();
}

class _TherapistPatientDetailScreenState extends State<TherapistPatientDetailScreen> with SingleTickerProviderStateMixin {
  final TherapistService _therapistService = TherapistService();
  late TabController _tabController;

  TherapistPatientDossier? _dossier;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDossier();
  }

  Future<void> _loadDossier() async {
    setState(() => _isLoading = true);
    try {
      final dossier = await _therapistService.getPatientDossier(widget.patientId);
      setState(() {
        _dossier = dossier;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _openAddNoteDialog() {
    showDialog(
      context: context,
      builder: (_) => AddClinicalNoteDialog(
        patientId: widget.patientId,
        onNoteSaved: (newNote) {
          setState(() {
            _dossier?.recentNotes.insert(0, newNote);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Clinical visit note saved.')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_dossier != null ? '${_dossier!.patientName} Dossier' : 'Patient Dossier'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add_outlined, color: AppColors.primary),
            onPressed: _openAddNoteDialog,
            tooltip: 'Record Visit Note',
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            onPressed: _loadDossier,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Longitudinal Intelligence'),
            Tab(text: 'AI Telemetry'),
            Tab(text: 'SOAP Visit Notes'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _dossier == null
              ? const Center(child: Text('Failed to load patient dossier.'))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: Longitudinal Clinical Intelligence
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SinceLastVisitCard(intelligence: _dossier!.longitudinalIntelligence),
                          const SizedBox(height: 16),
                          ..._dossier!.longitudinalIntelligence.discrepancies.map((d) => DiscrepancyAlertCard(alert: d)),
                          WhatChangedCard(changes: _dossier!.longitudinalIntelligence.whatChanged),
                          const SizedBox(height: 16),
                          if (_dossier!.longitudinalIntelligence.whatNeedsAttention.isNotEmpty) ...[
                            AttentionCard(flags: _dossier!.longitudinalIntelligence.whatNeedsAttention),
                            const SizedBox(height: 16),
                          ],
                          MetricSummaryTableWidget(metrics: _dossier!.longitudinalIntelligence.sinceLastVisitSummary),
                          const SizedBox(height: 16),
                          TrendChartWidget(trajectoryData: _dossier!.longitudinalIntelligence.recoveryTrajectoryPoints),
                        ],
                      ),
                    ),

                    // Tab 2: AI Rehabilitation Telemetry
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _TelemetryMetricCard(
                            title: 'AI-HABIT Mission Execution Score (30-Day Avg)',
                            value: '${_dossier!.avgHabitScore30d}%',
                            icon: Icons.fitness_center_rounded,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 12),
                          _TelemetryMetricCard(
                            title: 'AI-CIMT Daily Active Arm Hours',
                            value: '${_dossier!.avgCimtDailyActiveHours} hrs/day',
                            icon: Icons.watch_rounded,
                            color: Colors.purple,
                          ),
                          const SizedBox(height: 12),
                          _TelemetryMetricCard(
                            title: 'Learned Non-Use Risk Level',
                            value: _dossier!.learnedNonuseRisk,
                            icon: Icons.warning_amber_rounded,
                            color: _dossier!.learnedNonuseRisk == 'HIGH' ? Colors.red : Colors.orange,
                          ),
                        ],
                      ),
                    ),

                    // Tab 3: Clinical SOAP Notes
                    SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Clinical SOAP Notes History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                onPressed: _openAddNoteDialog,
                                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                                label: const Text('Add Note', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_dossier!.recentNotes.isEmpty)
                            const Text('No recorded clinical notes yet.')
                          else
                            ..._dossier!.recentNotes.map((note) => Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(note.therapistName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                      Text(
                                        note.createdAt.length >= 10 ? note.createdAt.substring(0, 10) : note.createdAt,
                                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  _SoapSection(label: 'Subjective (S):', content: note.subjective),
                                  _SoapSection(label: 'Objective (O):', content: note.objective),
                                  _SoapSection(label: 'Assessment (A):', content: note.assessment),
                                  _SoapSection(label: 'Plan (P):', content: note.plan),
                                ],
                              ),
                            )),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _SoapSection extends StatelessWidget {
  final String label;
  final String content;

  const _SoapSection({required this.label, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(text: '$label ', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 12)),
            TextSpan(text: content, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _TelemetryMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _TelemetryMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
