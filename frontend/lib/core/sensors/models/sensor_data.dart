class SensorData {
  final double x;
  final double y;
  final double z;
  final int timestamp; // Milliseconds epoch

  const SensorData({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'z': z,
      'timestamp': timestamp,
    };
  }

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      z: (json['z'] as num).toDouble(),
      timestamp: json['timestamp'] as int,
    );
  }
}
