import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'models/ai_habit_models.dart';

class AIHABITService {
  final Dio _dio = Dio();

  String get _baseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    return 'http://10.0.2.2:8000';
  }

  Future<AIHABITEvaluationResult?> evaluateSession({
    required AIHABITEvaluationRequest request,
    String? token,
  }) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/api/v1/ai-habit/evaluate',
        data: request.toJson(),
        options: Options(
          headers: token != null ? {'Authorization': 'Bearer $token'} : null,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200 &&
          response.data['success'] == true &&
          response.data['data'] != null) {
        return AIHABITEvaluationResult.fromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      }
    } catch (e) {
      debugPrint('[AI-HABIT] Evaluation request error: $e');
    }
    return null;
  }
}
