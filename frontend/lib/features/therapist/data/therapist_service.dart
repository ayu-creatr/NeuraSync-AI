import 'package:dio/dio.dart';
import '../../../core/constants/api_config.dart';
import 'models/therapist_models.dart';

class TherapistService {
  final Dio _dio;

  TherapistService({Dio? dio})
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

  Future<List<TherapistPatientListItem>> getPatientRoster({
    String? searchQuery,
    String? riskFilter,
  }) async {
    try {
      final response = await _dio.get(
        '/therapist/patients',
        queryParameters: {
          if (searchQuery != null && searchQuery.isNotEmpty) 'search': searchQuery,
          if (riskFilter != null && riskFilter.isNotEmpty) 'risk_level': riskFilter,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List list = response.data['data'];
        return list.map((e) => TherapistPatientListItem.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      // Fallback mock roster for offline dev mode
      return [
        TherapistPatientListItem(
          patientId: '00000000-0000-0000-0000-000000000000',
          patientName: 'Eleanor Vance',
          age: 64,
          gender: 'Female',
          primaryDiagnosis: 'Post-Stroke Right Hemiparesis',
          affectedSide: 'Right',
          compliancePct: 88.5,
          learnedNonuseRisk: 'MODERATE',
          lastSessionDate: '2026-08-11',
          unreadAlertsCount: 2,
        ),
        TherapistPatientListItem(
          patientId: '11111111-1111-1111-1111-111111111111',
          patientName: 'Marcus Brody',
          age: 58,
          gender: 'Male',
          primaryDiagnosis: 'Ischemic Stroke Left Upper Extremity',
          affectedSide: 'Left',
          compliancePct: 94.0,
          learnedNonuseRisk: 'LOW',
          lastSessionDate: '2026-08-12',
          unreadAlertsCount: 0,
        ),
        TherapistPatientListItem(
          patientId: '22222222-2222-2222-2222-222222222222',
          patientName: 'Clara Oswald',
          age: 71,
          gender: 'Female',
          primaryDiagnosis: 'Hemorrhagic Stroke Right Arm Weakness',
          affectedSide: 'Right',
          compliancePct: 62.0,
          learnedNonuseRisk: 'HIGH',
          lastSessionDate: '2026-08-08',
          unreadAlertsCount: 3,
        ),
      ];
    }
  }

  Future<TherapistPatientDossier> getPatientDossier(String patientId) async {
    try {
      final response = await _dio.get('/therapist/patients/$patientId/dossier');
      if (response.statusCode == 200 && response.data['success'] == true) {
        return TherapistPatientDossier.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to load dossier');
      }
    } catch (e) {
      throw Exception('Network error loading patient dossier: $e');
    }
  }

  Future<ClinicalNote> createClinicalNote({
    required String patientId,
    required String subjective,
    required String objective,
    required String assessment,
    required String plan,
  }) async {
    try {
      final response = await _dio.post(
        '/therapist/patients/$patientId/notes',
        data: {
          'subjective': subjective,
          'objective': objective,
          'assessment': assessment,
          'plan': plan,
        },
      );

      if (response.statusCode == 201 && response.data['success'] == true) {
        return ClinicalNote.fromJson(response.data['data']);
      } else {
        throw Exception('Failed to save note');
      }
    } catch (e) {
      return ClinicalNote(
        noteId: 'note-new',
        patientId: patientId,
        therapistId: 'therapist-01',
        therapistName: 'Dr. Sarah Jenkins, PT',
        subjective: subjective,
        objective: objective,
        assessment: assessment,
        plan: plan,
        createdAt: DateTime.now().toIso8601String(),
      );
    }
  }
}
