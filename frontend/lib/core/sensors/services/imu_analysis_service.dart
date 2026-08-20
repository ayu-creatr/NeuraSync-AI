import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/motion_analysis_model.dart';

class IMUAnalysisService {
  final Dio _dio = Dio();

  String get _baseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    return 'http://10.0.2.2:8000';
  }

  Future<MotionAnalysisResult?> analyzeMotion({
    required List<IMUSampleData> affectedArmSamples,
    List<IMUSampleData>? healthyArmSamples,
    double samplingRateHz = 50.0,
    String? token,
  }) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/api/v1/imu/analyze',
        data: {
          'affected_arm_samples':
              affectedArmSamples.map((s) => s.toJson()).toList(),
          'healthy_arm_samples':
              healthyArmSamples?.map((s) => s.toJson()).toList(),
          'sampling_rate_hz': samplingRateHz,
        },
        options: Options(
          headers: token != null ? {'Authorization': 'Bearer $token'} : null,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200 &&
          response.data['success'] == true &&
          response.data['data'] != null) {
        return MotionAnalysisResult.fromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      }
    } catch (e) {
      debugPrint('[IMU] Error analyzing motion stream: $e');
    }
    return null;
  }
}
