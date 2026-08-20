import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

class CameraService {
  CameraController? _controller;
  bool _isInitialized = false;

  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;

  // Initialize camera controller selecting the first camera (typically front camera on laptops/phones)
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('NoCameras', 'No cameras available on this device.');
      }

      // Default to front camera if available, otherwise first camera
      CameraDescription selectedCamera = cameras.first;
      for (var camera in cameras) {
        if (camera.lensDirection == CameraLensDirection.front) {
          selectedCamera = camera;
          break;
        }
      }

      _controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      _isInitialized = true;
    } catch (e) {
      debugPrint("Camera initialization failed: $e");
      rethrow;
    }
  }

  // Capture a single frame/photo
  Future<XFile?> captureFrame() async {
    if (_controller == null || !_isInitialized) {
      debugPrint("Camera not initialized");
      return null;
    }
    try {
      final file = await _controller!.takePicture();
      return file;
    } catch (e) {
      debugPrint("Error capturing frame: $e");
      return null;
    }
  }

  // Start video recording
  Future<void> startRecording() async {
    if (_controller == null || !_isInitialized) return;
    if (_controller!.value.isRecordingVideo) return;
    try {
      await _controller!.startVideoRecording();
    } catch (e) {
      debugPrint("Error starting video recording: $e");
    }
  }

  // Stop video recording and return the recorded video file
  Future<XFile?> stopRecording() async {
    if (_controller == null || !_isInitialized) return null;
    if (!_controller!.value.isRecordingVideo) return null;
    try {
      final file = await _controller!.stopVideoRecording();
      return file;
    } catch (e) {
      debugPrint("Error stopping video recording: $e");
      return null;
    }
  }

  // Dispose camera resources
  void dispose() {
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }
}
