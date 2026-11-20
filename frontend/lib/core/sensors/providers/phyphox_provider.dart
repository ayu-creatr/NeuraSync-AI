import 'dart:async';
import 'package:dio/dio.dart';
import '../models/sensor_data.dart';
import '../sensor_provider.dart';

enum PhyphoxStatus { connecting, live, unavailable }

class PhyphoxProvider implements SensorProvider {
  PhyphoxProvider({this.host = '10.188.7.97:8080'});

  final String host;
  final _accelController = StreamController<SensorData>.broadcast();
  final _gyroController = StreamController<SensorData>.broadcast();
  final _statusController = StreamController<PhyphoxStatus>.broadcast();
  final _dio = Dio();
  Timer? _timer;
  bool _isListening = false;
  bool _requestInFlight = false;
  double _offX = 0, _offY = 0, _offZ = 0;

  Stream<PhyphoxStatus> get statusStream => _statusController.stream;
  @override
  Stream<SensorData> get accelerometerStream => _accelController.stream;
  @override
  Stream<SensorData> get gyroscopeStream => _gyroController.stream;
  @override
  Future<void> init() async {}

  @override
  Future<void> startListening() async {
    if (_isListening) return;
    _isListening = true;
    _statusController.add(PhyphoxStatus.connecting);
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => _poll());
  }

  Future<void> _poll() async {
    if (!_isListening || _requestInFlight) return;
    _requestInFlight = true;
    try {
      final response = await _dio
          .get(
            'http://$host/get?accX&accY&accZ&gyroX&gyroY&gyroZ',
            options: Options(
                receiveTimeout: const Duration(seconds: 2),
                sendTimeout: const Duration(seconds: 2)),
          )
          .timeout(const Duration(seconds: 3));
      final data = response.data;
      if (data is! Map || data['buffer'] is! Map) {
        throw const FormatException('Invalid Phyphox response');
      }
      final buffer = data['buffer'] as Map;
      double read(String key) {
        final entry = buffer[key];
        final values = entry is Map ? entry['buffer'] : null;
        if (values is! List || values.isEmpty) {
          throw FormatException('Missing sensor buffer: $key');
        }
        // Append-mode buffers: scan from last to find most recent non-null value
        for (int i = values.length - 1; i >= 0; i--) {
          if (values[i] is num) {
            final v = (values[i] as num).toDouble();
            if (v.isFinite) return v;
          }
        }
        throw FormatException('No finite value in buffer: $key');
      }

      final ax = read('accX'), ay = read('accY'), az = read('accZ');
      // Gyro may return null while the sensor warms up — default to zero
      double readOrZero(String key) {
        try { return read(key); } catch (_) { return 0.0; }
      }
      final gx = readOrZero('gyroX'), gy = readOrZero('gyroY'), gz = readOrZero('gyroZ');
      if (!_isListening) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      _accelController.add(SensorData(
          x: ax - _offX, y: ay - _offY, z: az - _offZ, timestamp: now));
      _gyroController.add(SensorData(x: gx, y: gy, z: gz, timestamp: now));
      _statusController.add(PhyphoxStatus.live);
    } catch (e) {
      // ignore: avoid_print
      print('[PhyphoxProvider] poll error: $e');
      if (_isListening) _statusController.add(PhyphoxStatus.unavailable);
    } finally {
      _requestInFlight = false;
    }
  }

  @override
  Future<void> stopListening() async {
    _isListening = false;
    _timer?.cancel();
  }

  @override
  Future<void> calibrate() async {
    // Calibration requires a measured reference; leave readings unchanged.
    _offX = 0;
    _offY = 0;
    _offZ = 0;
  }

  @override
  void dispose() {
    stopListening();
    _dio.close(force: true);
    _accelController.close();
    _gyroController.close();
    _statusController.close();
  }
}
