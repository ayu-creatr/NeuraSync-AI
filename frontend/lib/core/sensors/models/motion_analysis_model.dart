class IMUSampleData {
  final double timestampMs;
  final double ax, ay, az;
  final double gx, gy, gz;

  const IMUSampleData({
    required this.timestampMs,
    required this.ax,
    required this.ay,
    required this.az,
    required this.gx,
    required this.gy,
    required this.gz,
  });

  Map<String, dynamic> toJson() => {
        'timestamp_ms': timestampMs,
        'ax': ax,
        'ay': ay,
        'az': az,
        'gx': gx,
        'gy': gy,
        'gz': gz,
      };

  factory IMUSampleData.fromJson(Map<String, dynamic> j) => IMUSampleData(
        timestampMs: (j['timestamp_ms'] as num).toDouble(),
        ax: (j['ax'] as num).toDouble(),
        ay: (j['ay'] as num).toDouble(),
        az: (j['az'] as num).toDouble(),
        gx: (j['gx'] as num).toDouble(),
        gy: (j['gy'] as num).toDouble(),
        gz: (j['gz'] as num).toDouble(),
      );
}

class MotionAnalysisResult {
  final double activeDurationSec;
  final double maxAcceleration;
  final double meanVelocity;
  final double peakVelocity;
  final double smoothnessScore;
  final int repetitionCount;
  final double? symmetryIndex;
  final double movementQualityScore;

  const MotionAnalysisResult({
    required this.activeDurationSec,
    required this.maxAcceleration,
    required this.meanVelocity,
    required this.peakVelocity,
    required this.smoothnessScore,
    required this.repetitionCount,
    this.symmetryIndex,
    required this.movementQualityScore,
  });

  factory MotionAnalysisResult.fromJson(Map<String, dynamic> j) =>
      MotionAnalysisResult(
        activeDurationSec: (j['active_duration_sec'] as num).toDouble(),
        maxAcceleration: (j['max_acceleration'] as num).toDouble(),
        meanVelocity: (j['mean_velocity'] as num).toDouble(),
        peakVelocity: (j['peak_velocity'] as num).toDouble(),
        smoothnessScore: (j['smoothness_score'] as num).toDouble(),
        repetitionCount: (j['repetition_count'] as num).toInt(),
        symmetryIndex: j['symmetry_index'] != null
            ? (j['symmetry_index'] as num).toDouble()
            : null,
        movementQualityScore: (j['movement_quality_score'] as num).toDouble(),
      );
}
