import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../../constants/api_config.dart';
import '../models/motion_analysis_model.dart';

class IMUAnalysisService {
  final Dio _dio = Dio();

  String get _baseUrl => ApiConfig.baseUrl;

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
          headers: {
            ...ApiConfig.tunnelHeaders,
            if (token != null) 'Authorization': 'Bearer $token',
          },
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
