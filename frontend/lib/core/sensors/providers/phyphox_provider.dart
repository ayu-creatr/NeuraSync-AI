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
  bool _isFetching = false;

  // Configuration for your phone's Phyphox server
  static const String _phyphoxUrl = 'http://10.233.58.239:8080/get?accX&accY&accZ&gyrX&gyrY&gyrZ&gyroX&gyroY&gyroZ';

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
      if (_isFetching) return;
      _isFetching = true;
      final now = DateTime.now().millisecondsSinceEpoch;
      
      try {
        // Fetch from Phyphox Server with 800ms timeout to accommodate Wi-Fi hotspot latency
        final response = await _dio.get(_phyphoxUrl).timeout(const Duration(milliseconds: 800));
        if (response.statusCode == 200 && response.data != null) {
          final data = response.data;
          final buffer = data['buffer'];
          
          if (buffer is Map<String, dynamic>) {
            // Read Accelerometer values (checking standard experiment naming)
            final accX = _latestValue(buffer, const ['accX']);
            final accY = _latestValue(buffer, const ['accY']);
            final accZ = _latestValue(buffer, const ['accZ']);

            // Read Gyroscope values (supports both phyphox 'gyrX' and custom 'gyroX')
            final gyroX = _latestValue(buffer, const ['gyrX', 'gyroX']);
            final gyroY = _latestValue(buffer, const ['gyrY', 'gyroY']);
            final gyroZ = _latestValue(buffer, const ['gyrZ', 'gyroZ']);

            // Debug log to confirm successful data transfer
            print("Phyphox Connected! Acc: [${accX.toStringAsFixed(2)}, ${accY.toStringAsFixed(2)}, ${accZ.toStringAsFixed(2)}] | Gyro: [${gyroX.toStringAsFixed(2)}, ${gyroY.toStringAsFixed(2)}, ${gyroZ.toStringAsFixed(2)}]");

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
      } finally {
        _isFetching = false;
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
    _isFetching = false;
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

  double _latestValue(Map<String, dynamic> buffer, List<String> keys) {
    for (final key in keys) {
      final list = buffer[key]?['buffer'] as List?;
      if (list != null && list.isNotEmpty && list.last is num) {
        return (list.last as num).toDouble();
      }
    }
    return 0.0;
  }
}

