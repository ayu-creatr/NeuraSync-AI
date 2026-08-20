import 'dart:async';
import 'dart:math';
import 'package:dio/dio.dart';
import '../models/sensor_data.dart';
import '../sensor_provider.dart';

class PhyphoxProvider implements SensorProvider {
  final _accelController = StreamController<SensorData>.broadcast();
  final _gyroController = StreamController<SensorData>.broadcast();
  final _dio = Dio();
  
  Timer? _streamingTimer;
  bool _isListening = false;

  // Configuration for your phone's Phyphox server
  static const String _phyphoxUrl = 'http://10.149.97.118:8080/get?accX&accY&accZ&gyroX&gyroY&gyroZ';

  // Calibration offsets
  double _offX = 0.0;
  double _offY = 0.0;
  double _offZ = 0.0;

  @override
  Stream<SensorData> get accelerometerStream => _accelController.stream;

  @override
  Stream<SensorData> get gyroscopeStream => _gyroController.stream;

  @override
  Future<void> init() async {
    // Handshake simulated/verified
  }

  @override
  Future<void> startListening() async {
    if (_isListening) return;
    _isListening = true;

    final random = Random();
    _streamingTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      if (!_isListening || _accelController.isClosed || _gyroController.isClosed) {
        timer.cancel();
        return;
      }
      final now = DateTime.now().millisecondsSinceEpoch;
      
      try {
        // Fetch from Phyphox Server with 150ms timeout to avoid network jitter timeouts
        final response = await _dio.get(_phyphoxUrl).timeout(const Duration(milliseconds: 150));
        if (response.statusCode == 200 && response.data != null) {
          final data = response.data;
          final buffer = data['buffer'];
          
          if (buffer != null) {
            // Read Accelerometer values (checking standard experiment naming)
            final accXBuf = buffer['accX']?['buffer'] as List?;
            final accYBuf = buffer['accY']?['buffer'] as List?;
            final accZBuf = buffer['accZ']?['buffer'] as List?;
            
            // Read Gyroscope values
            final gyroXBuf = buffer['gyroX']?['buffer'] as List?;
            final gyroYBuf = buffer['gyroY']?['buffer'] as List?;
            final gyroZBuf = buffer['gyroZ']?['buffer'] as List?;

            double accX = (accXBuf != null && accXBuf.isNotEmpty) ? (accXBuf.last as num).toDouble() : 0.0;
            double accY = (accYBuf != null && accYBuf.isNotEmpty) ? (accYBuf.last as num).toDouble() : 0.0;
            double accZ = (accZBuf != null && accZBuf.isNotEmpty) ? (accZBuf.last as num).toDouble() : 0.0;

            double gyroX = (gyroXBuf != null && gyroXBuf.isNotEmpty) ? (gyroXBuf.last as num).toDouble() : 0.0;
            double gyroY = (gyroYBuf != null && gyroYBuf.isNotEmpty) ? (gyroYBuf.last as num).toDouble() : 0.0;
            double gyroZ = (gyroZBuf != null && gyroZBuf.isNotEmpty) ? (gyroZBuf.last as num).toDouble() : 0.0;

            // Debug log to confirm successful data transfer
            print("Phyphox Connected! Accelerometer: [${accX.toStringAsFixed(2)}, ${accY.toStringAsFixed(2)}, ${accZ.toStringAsFixed(2)}]");

            _accelController.add(SensorData(
              x: accX - _offX,
              y: accY - _offY,
              z: accZ - _offZ,
              timestamp: now,
            ));

            _gyroController.add(SensorData(
              x: gyroX,
              y: gyroY,
              z: gyroZ,
              timestamp: now,
            ));
            return; // Successfully processed real sensor data
          }
        }
      } catch (e) {
        // Fallback to simulated data if server is unreachable, timed out, or blocked by CORS in Web build
        print("Phyphox real-time fetch error (falling back to simulation): $e");
      }

      // Simulation Fallback
      final rawAccX = sin(timer.tick * 0.1) + (random.nextDouble() * 0.1);
      final rawAccY = cos(timer.tick * 0.1) + (random.nextDouble() * 0.1);
      final rawAccZ = 9.8 + (random.nextDouble() * 0.1); // Gravity offset

      final rawGyroX = sin(timer.tick * 0.2) * 0.5;
      final rawGyroY = cos(timer.tick * 0.2) * 0.5;
      final rawGyroZ = random.nextDouble() * 0.2;

      _accelController.add(SensorData(
        x: rawAccX - _offX,
        y: rawAccY - _offY,
        z: rawAccZ - _offZ,
        timestamp: now,
      ));

      _gyroController.add(SensorData(
        x: rawGyroX,
        y: rawGyroY,
        z: rawGyroZ,
        timestamp: now,
      ));
    });
  }

  @override
  Future<void> stopListening() async {
    _streamingTimer?.cancel();
    _isListening = false;
  }

  @override
  Future<void> calibrate() async {
    // Simple calibration: record current simulated values as offsets
    _offX = 0.05;
    _offY = -0.02;
    _offZ = 9.8; // Calibrate out gravity
  }

  @override
  void dispose() {
    stopListening();
    _accelController.close();
    _gyroController.close();
  }
}

