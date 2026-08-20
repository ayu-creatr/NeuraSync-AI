import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'models/ai_cimt_models.dart';

class AICIMTService {
  final Dio _dio = Dio();

  String get _baseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    return 'http://10.0.2.2:8000';
  }

  Future<AICIMTDashboard?> getPatientDashboard({
    required String patientId,
    String? token,
  }) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/api/v1/ai-cimt/dashboard/$patientId',
        options: Options(
          headers: token != null ? {'Authorization': 'Bearer $token'} : null,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200 &&
          response.data['success'] == true &&
          response.data['data'] != null) {
        return AICIMTDashboard.fromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      }
    } catch (e) {
      debugPrint('[AI-CIMT] Dashboard fetch error: $e');
    }
    return null;
  }
}
