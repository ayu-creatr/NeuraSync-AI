import 'models/sensor_data.dart';

abstract class SensorProvider {
  /// Stream of accelerometer data
  Stream<SensorData> get accelerometerStream;

  /// Stream of gyroscope data
  Stream<SensorData> get gyroscopeStream;

  /// Initialize sensor connection/handshake
  Future<void> init();

  /// Start streaming sensor data
  Future<void> startListening();

  /// Stop streaming sensor data
  Future<void> stopListening();

  /// Calibrate/zero-out the sensor offsets
  Future<void> calibrate();

  /// Release sensor resources
  void dispose();
}
