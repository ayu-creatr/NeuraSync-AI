import 'dart:ui';
import 'package:flutter/material.dart';

/// Data classes matching backend VisionResult schema

class VisionLandmark {
  final double x, y, z, visibility;
  const VisionLandmark({
    required this.x,
    required this.y,
    this.z = 0.0,
    this.visibility = 1.0,
  });

  factory VisionLandmark.fromJson(Map<String, dynamic> j) => VisionLandmark(
        x: (j['x'] as num).toDouble(),
        y: (j['y'] as num).toDouble(),
        z: (j['z'] as num?)?.toDouble() ?? 0.0,
        visibility: (j['visibility'] as num?)?.toDouble() ?? 1.0,
      );
}

class HandVisionData {
  final String handedness;
  final List<VisionLandmark> landmarks;
  const HandVisionData({required this.handedness, required this.landmarks});

  factory HandVisionData.fromJson(Map<String, dynamic> j) => HandVisionData(
        handedness: j['handedness'] as String? ?? 'Unknown',
        landmarks: (j['landmarks'] as List<dynamic>? ?? [])
            .map((e) => VisionLandmark.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class PoseVisionLandmark {
  final int index;
  final String name;
  final double x, y, visibility;
  const PoseVisionLandmark({
    required this.index,
    required this.name,
    required this.x,
    required this.y,
    this.visibility = 1.0,
  });

  factory PoseVisionLandmark.fromJson(Map<String, dynamic> j) =>
      PoseVisionLandmark(
        index: j['index'] as int? ?? 0,
        name: j['name'] as String? ?? '',
        x: (j['x'] as num).toDouble(),
        y: (j['y'] as num).toDouble(),
        visibility: (j['visibility'] as num?)?.toDouble() ?? 1.0,
      );
}

class DetectedObject {
  final String label;
  final double confidence;
  final List<double> bbox; // [x1, y1, x2, y2] normalized 0–1
  const DetectedObject({
    required this.label,
    required this.confidence,
    required this.bbox,
  });

  factory DetectedObject.fromJson(Map<String, dynamic> j) => DetectedObject(
        label: j['label'] as String? ?? '',
        confidence: (j['confidence'] as num?)?.toDouble() ?? 0.0,
        bbox: (j['bbox'] as List<dynamic>? ?? [])
            .map((e) => (e as num).toDouble())
            .toList(),
      );
}

class VisionResult {
  final List<HandVisionData> hands;
  final List<PoseVisionLandmark> poseLandmarks;
  final List<DetectedObject> detectedObjects;

  const VisionResult({
    this.hands = const [],
    this.poseLandmarks = const [],
    this.detectedObjects = const [],
  });

  factory VisionResult.fromJson(Map<String, dynamic> j) => VisionResult(
        hands: (j['hands'] as List<dynamic>? ?? [])
            .map((e) => HandVisionData.fromJson(e as Map<String, dynamic>))
            .toList(),
        poseLandmarks: (j['pose_landmarks'] as List<dynamic>? ?? [])
            .map((e) => PoseVisionLandmark.fromJson(e as Map<String, dynamic>))
            .toList(),
        detectedObjects: (j['detected_objects'] as List<dynamic>? ?? [])
            .map((e) => DetectedObject.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

// ── Hand Skeleton Connections (MediaPipe 21-point model) ────────────────────
const List<List<int>> _handConnections = [
  [0, 1], [1, 2], [2, 3], [3, 4],       // thumb
  [0, 5], [5, 6], [6, 7], [7, 8],       // index finger
  [0, 9], [9, 10], [10, 11], [11, 12],  // middle finger
  [0, 13], [13, 14], [14, 15], [15, 16],// ring finger
  [0, 17], [17, 18], [18, 19], [19, 20],// pinky
  [5, 9], [9, 13], [13, 17],            // palm connections
];

// ── Pose Bone Connections (using our subset of key landmarks) ────────────────
const List<List<int>> _poseConnections = [
  [11, 13], [13, 15], // left arm
  [12, 14], [14, 16], // right arm
  [11, 12],           // shoulders
  [11, 23], [12, 24], // torso sides
];

/// CustomPainter that overlays hand landmarks, pose joints, and object bboxes
/// on top of the camera preview.
class VisionOverlayPainter extends CustomPainter {
  final VisionResult? result;

  const VisionOverlayPainter(this.result);

  @override
  void paint(Canvas canvas, Size size) {
    if (result == null) return;

    _drawHands(canvas, size, result!.hands);
    _drawPose(canvas, size, result!.poseLandmarks);
    _drawObjects(canvas, size, result!.detectedObjects);
  }

  void _drawHands(Canvas canvas, Size size, List<HandVisionData> hands) {
    final linePaint = Paint()
      ..color = const Color(0xFF00E676)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.fill;

    for (final hand in hands) {
      final pts = hand.landmarks;
      if (pts.isEmpty) continue;

      // Draw connections
      for (final conn in _handConnections) {
        if (conn[0] < pts.length && conn[1] < pts.length) {
          final a = pts[conn[0]];
          final b = pts[conn[1]];
          canvas.drawLine(
            Offset(a.x * size.width, a.y * size.height),
            Offset(b.x * size.width, b.y * size.height),
            linePaint,
          );
        }
      }

      // Draw landmark dots
      for (final lm in pts) {
        canvas.drawCircle(
          Offset(lm.x * size.width, lm.y * size.height),
          4.0,
          dotPaint,
        );
      }
    }
  }

  void _drawPose(Canvas canvas, Size size, List<PoseVisionLandmark> pose) {
    if (pose.isEmpty) return;

    final linePaint = Paint()
      ..color = const Color(0xFF00BCD4)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.fill;

    // Build index lookup
    final Map<int, PoseVisionLandmark> indexedPose = {
      for (final lm in pose) lm.index: lm
    };

    // Draw connections
    for (final conn in _poseConnections) {
      final a = indexedPose[conn[0]];
      final b = indexedPose[conn[1]];
      if (a != null && b != null && a.visibility > 0.3 && b.visibility > 0.3) {
        canvas.drawLine(
          Offset(a.x * size.width, a.y * size.height),
          Offset(b.x * size.width, b.y * size.height),
          linePaint,
        );
      }
    }

    // Draw dots
    for (final lm in pose) {
      if (lm.visibility > 0.3) {
        canvas.drawCircle(
          Offset(lm.x * size.width, lm.y * size.height),
          5.0,
          dotPaint,
        );
      }
    }
  }

  void _drawObjects(Canvas canvas, Size size, List<DetectedObject> objects) {
    final boxPaint = Paint()
      ..color = Colors.orangeAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    const labelStyle = TextStyle(
      color: Colors.white,
      fontSize: 12,
      fontWeight: FontWeight.bold,
      backgroundColor: Color(0xBBFF6F00),
    );

    for (final obj in objects) {
      if (obj.bbox.length < 4) continue;

      final x1 = obj.bbox[0] * size.width;
      final y1 = obj.bbox[1] * size.height;
      final x2 = obj.bbox[2] * size.width;
      final y2 = obj.bbox[3] * size.height;

      canvas.drawRect(Rect.fromLTRB(x1, y1, x2, y2), boxPaint);

      // Draw label
      final label = '${obj.label} ${(obj.confidence * 100).toStringAsFixed(0)}%';
      final tp = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(x1 + 2, y1 + 2));
    }
  }

  @override
  bool shouldRepaint(VisionOverlayPainter oldDelegate) =>
      oldDelegate.result != result;
}
