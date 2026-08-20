import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/therapist_models.dart';
import '../../data/therapist_service.dart';
import 'therapist_patient_detail_screen.dart';

class PatientRosterScreen extends StatefulWidget {
  const PatientRosterScreen({super.key});

  @override
  State<PatientRosterScreen> createState() => _PatientRosterScreenState();
}

class _PatientRosterScreenState extends State<PatientRosterScreen> {
  final TherapistService _therapistService = TherapistService();
  final TextEditingController _searchController = TextEditingController();

  List<TherapistPatientListItem> _roster = [];
  bool _isLoading = true;
  String _selectedRiskFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _fetchRoster();
  }

  Future<void> _fetchRoster() async {
    setState(() => _isLoading = true);
    try {
      final items = await _therapistService.getPatientRoster(
        searchQuery: _searchController.text,
        riskFilter: _selectedRiskFilter == 'ALL' ? null : _selectedRiskFilter,
      );
      setState(() {
        _roster = items;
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Input & Filter Chips Header
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => _fetchRoster(),
                    decoration: InputDecoration(
                      hintText: 'Search patient name or diagnosis...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                      fillColor: Colors.white,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppColors.primary),
                  onPressed: _fetchRoster,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Risk Level Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All Patients',
                    isSelected: _selectedRiskFilter == 'ALL',
                    onSelected: () {
                      setState(() => _selectedRiskFilter = 'ALL');
                      _fetchRoster();
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'High Non-Use Risk',
                    isSelected: _selectedRiskFilter == 'HIGH',
                    color: Colors.red.shade700,
                    onSelected: () {
                      setState(() => _selectedRiskFilter = 'HIGH');
                      _fetchRoster();
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Moderate Risk',
                    isSelected: _selectedRiskFilter == 'MODERATE',
                    color: Colors.orange.shade700,
                    onSelected: () {
                      setState(() => _selectedRiskFilter = 'MODERATE');
                      _fetchRoster();
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Low Risk',
                    isSelected: _selectedRiskFilter == 'LOW',
                    color: Colors.green.shade700,
                    onSelected: () {
                      setState(() => _selectedRiskFilter = 'LOW');
                      _fetchRoster();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Roster List View
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _roster.isEmpty
                      ? const Center(child: Text('No patient records found.'))
                      : ListView.builder(
                          itemCount: _roster.length,
                          itemBuilder: (context, index) {
                            final patient = _roster[index];
                            return _PatientTile(
                              patient: patient,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TherapistPatientDetailScreen(patientId: patient.patientId),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onSelected,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? activeColor : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _PatientTile extends StatelessWidget {
  final TherapistPatientListItem patient;
  final VoidCallback onTap;

  const _PatientTile({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color riskColor = Colors.green;
    if (patient.learnedNonuseRisk == 'HIGH') {
      riskColor = Colors.red;
    } else if (patient.learnedNonuseRisk == 'MODERATE') {
      riskColor = Colors.orange;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          child: Text(
            patient.patientName.substring(0, 1),
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
        ),
        title: Row(
          children: [
            Text(
              patient.patientName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(width: 8),
            Text(
              '(${patient.age}y, ${patient.gender})',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${patient.primaryDiagnosis} â€¢ ${patient.affectedSide} Arm',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: riskColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'NON-USE RISK: ${patient.learnedNonuseRisk}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: riskColor.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Adherence: ${patient.compliancePct}%',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
      ),
    );
  }
}

extension ColorShade on Color {
  Color get shade700 => this;
}
