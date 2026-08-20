import 'dart:async';
import '../models/sensor_data.dart';
import '../models/motion_analysis_model.dart';
import '../sensor_provider.dart';

class ESP32Provider implements SensorProvider {
  final _accelController = StreamController<SensorData>.broadcast();
  final _gyroController = StreamController<SensorData>.broadcast();

  final List<IMUSampleData> _sampleBuffer = [];
  bool _isRecordingBuffer = false;

  @override
  Stream<SensorData> get accelerometerStream => _accelController.stream;

  @override
  Stream<SensorData> get gyroscopeStream => _gyroController.stream;

  List<IMUSampleData> get currentBuffer => List.unmodifiable(_sampleBuffer);

  void startBufferRecording() {
    _sampleBuffer.clear();
    _isRecordingBuffer = true;
  }

  List<IMUSampleData> stopBufferRecording() {
    _isRecordingBuffer = false;
    final copy = List<IMUSampleData>.from(_sampleBuffer);
    _sampleBuffer.clear();
    return copy;
  }

  void addRawSample({
    required double timestampMs,
    required double ax,
    required double ay,
    required double az,
    required double gx,
    required double gy,
    required double gz,
  }) {
    final now = timestampMs;
    _accelController.add(SensorData(x: ax, y: ay, z: az, timestamp: now.toInt()));
    _gyroController.add(SensorData(x: gx, y: gy, z: gz, timestamp: now.toInt()));

    if (_isRecordingBuffer) {
      _sampleBuffer.add(IMUSampleData(
        timestampMs: now,
        ax: ax, ay: ay, az: az,
        gx: gx, gy: gy, gz: gz,
      ));
    }
  }

  @override
  Future<void> init() async {
    // Placeholder connection init
  }

  @override
  Future<void> startListening() async {
    // Placeholder start listening
  }

  @override
  Future<void> stopListening() async {
    _isRecordingBuffer = false;
  }

  @override
  Future<void> calibrate() async {
    // Placeholder calibration
  }

  @override
  void dispose() {
    _accelController.close();
    _gyroController.close();
  }
}
