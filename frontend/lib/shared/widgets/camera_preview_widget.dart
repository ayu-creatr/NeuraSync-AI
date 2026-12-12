import 'dart:async';
import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/constants/api_config.dart';
import '../../core/services/camera_service.dart';
import 'vision_overlay_painter.dart';

class CameraPreviewWidget extends StatefulWidget {
  final String sessionId;
  final String patientId;

  const CameraPreviewWidget({
    Key? key,
    required this.sessionId,
    required this.patientId,
  }) : super(key: key);

  @override
  State<CameraPreviewWidget> createState() => _CameraPreviewWidgetState();
}

class _CameraPreviewWidgetState extends State<CameraPreviewWidget> {
  final CameraService _cameraService = CameraService();
  final Dio _dio = Dio();
  bool _isLoading = true;
  bool _isRecording = false;
  String? _statusMessage;
  bool _isSuccessStatus = true;

  // Vision overlay state
  VisionResult? _visionResult;
  Timer? _visionTimer;
  bool _isVisionEnabled = false;
  bool _isAnalyzing = false;

  String get _backendUrl => ApiConfig.baseUrl;

  @override
  void initState() {
    super.initState();
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    try {
      await _cameraService.initialize();
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Could not access camera.';
        _isSuccessStatus = false;
      });
    }
  }

  void _startVisionPolling() {
    _visionTimer?.cancel();
    _startVisionLoop();
  }

  Future<void> _startVisionLoop() async {
    while (_isVisionEnabled && mounted) {
      final sw = Stopwatch()..start();
      await _analyzeCurrentFrame();
      sw.stop();
      final elapsed = sw.elapsedMilliseconds;
      if (elapsed < 30) {
        await Future.delayed(Duration(milliseconds: 30 - elapsed));
      } else {
        await Future.delayed(Duration.zero);
      }
    }
  }

  void _stopVisionPolling() {
    _visionTimer?.cancel();
    _visionTimer = null;
    setState(() {
      _visionResult = null;
    });
  }

  void _toggleVision() {
    setState(() {
      _isVisionEnabled = !_isVisionEnabled;
    });
    if (_isVisionEnabled) {
      _startVisionPolling();
    } else {
      _stopVisionPolling();
    }
  }

  Future<void> _analyzeCurrentFrame() async {
    if (_isAnalyzing) return;
    final controller = _cameraService.controller;
    if (controller == null || !controller.value.isInitialized) return;

    _isAnalyzing = true;
    try {
      final file = await _cameraService.captureFrame();
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: file.name),
      });

      final response = await _dio.post(
        '$_backendUrl/api/v1/vision/analyze-frame',
        data: formData,
        options: Options(
          headers: {...ApiConfig.tunnelHeaders},
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200 &&
          response.data['success'] == true &&
          response.data['data'] != null) {
        if (mounted) {
          setState(() {
            _visionResult = VisionResult.fromJson(
              response.data['data'] as Map<String, dynamic>,
            );
          });
        }
      }
    } catch (e) {
      debugPrint('[Vision] Error analyzing frame: $e');
    } finally {
      _isAnalyzing = false;
    }
  }

  Future<void> _captureFrame() async {
    setState(() {
      _statusMessage = 'Capturing frame...';
      _isSuccessStatus = true;
    });

    final file = await _cameraService.captureFrame();
    if (file == null) {
      setState(() {
        _statusMessage = 'Capture failed.';
        _isSuccessStatus = false;
      });
      return;
    }

    try {
      final bytes = await file.readAsBytes();
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: file.name),
        'session_id': widget.sessionId,
        'patient_id': widget.patientId,
      });

      final response = await _dio.post(
        '$_backendUrl/api/v1/camera/upload-frame',
        data: formData,
        options: Options(headers: {...ApiConfig.tunnelHeaders}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        setState(() {
          _statusMessage = 'Frame uploaded successfully!';
          _isSuccessStatus = true;
        });
      } else {
        setState(() {
          _statusMessage = 'Upload failed: ${response.data['message']}';
          _isSuccessStatus = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Network error: $e';
        _isSuccessStatus = false;
      });
    }
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      // Stop recording
      setState(() {
        _statusMessage = 'Saving video...';
        _isSuccessStatus = true;
      });

      final file = await _cameraService.stopRecording();
      setState(() {
        _isRecording = false;
      });

      if (file == null) {
        setState(() {
          _statusMessage = 'Recording failed.';
          _isSuccessStatus = false;
        });
        return;
      }

      try {
        final bytes = await file.readAsBytes();
        final formData = FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: file.name),
          'session_id': widget.sessionId,
          'patient_id': widget.patientId,
        });

        final response = await _dio.post(
          '$_backendUrl/api/v1/camera/upload-video',
          data: formData,
          options: Options(headers: {...ApiConfig.tunnelHeaders}),
        );

        if (response.statusCode == 200 && response.data['success'] == true) {
          setState(() {
            _statusMessage = 'Video uploaded successfully!';
            _isSuccessStatus = true;
          });
        } else {
          setState(() {
            _statusMessage = 'Video upload failed: ${response.data['message']}';
            _isSuccessStatus = false;
          });
        }
      } catch (e) {
        setState(() {
          _statusMessage = 'Network error during video upload: $e';
          _isSuccessStatus = false;
        });
      }
    } else {
      // Start recording
      await _cameraService.startRecording();
      setState(() {
        _isRecording = true;
        _statusMessage = 'Recording video...';
        _isSuccessStatus = true;
      });
    }
  }

  @override
  void dispose() {
    _visionTimer?.cancel();
    _cameraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return SizedBox(
        height: 340,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(color: Colors.blueAccent),
              SizedBox(height: 12),
              Text('Initializing camera...', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      );
    }

    final controller = _cameraService.controller;
    if (controller == null || !controller.value.isInitialized) {
      return Container(
        height: 240,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off, color: Colors.white54, size: 48),
              const SizedBox(height: 12),
              Text(
                _statusMessage ?? 'Camera not available',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    // LayoutBuilder ensures the Card and all children receive bounded constraints
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine preview width — use full available width
        final previewWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;

        return Container(
          width: previewWidth,
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              )
            ],
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Camera preview with bounded dimensions
              SizedBox(
                width: previewWidth - 24, // subtract padding
                height: 300,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CameraPreview(controller),
                      // Vision AI Overlay
                      if (_isVisionEnabled)
                        CustomPaint(
                          painter: VisionOverlayPainter(_visionResult),
                          child: const SizedBox.expand(),
                        ),
                      // REC badge
                      if (_isRecording)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'REC',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 4,
                                      color: Colors.black87,
                                      offset: Offset(1, 1),
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      // AI Vision status chip
                      if (_isVisionEnabled)
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.greenAccent.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'AI VISION ON',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // AI Vision Toggle button (full width)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isVisionEnabled
                        ? Colors.greenAccent
                        : Colors.grey[800],
                    foregroundColor: _isVisionEnabled ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _toggleVision,
                  icon: Icon(
                    _isVisionEnabled ? Icons.visibility : Icons.visibility_off,
                    size: 18,
                  ),
                  label: Text(
                    _isVisionEnabled ? 'AI Vision ON — Tap to Disable' : 'Enable AI Vision Overlay',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Action buttons — use IntrinsicWidth to avoid unconstrained row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _captureFrame,
                        icon: const Icon(Icons.camera_alt, size: 18),
                        label: const Text('Capture Frame'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isRecording ? Colors.redAccent : Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _toggleRecording,
                        icon: Icon(_isRecording ? Icons.stop : Icons.videocam, size: 18),
                        label: Text(_isRecording ? 'Stop Rec' : 'Record Video'),
                      ),
                    ),
                  ),
                ],
              ),

              // Status message banner
              if (_statusMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: _isSuccessStatus
                        ? Colors.green[900]!.withOpacity(0.3)
                        : Colors.red[900]!.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _isSuccessStatus ? Colors.green : Colors.red,
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    _statusMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _isSuccessStatus ? Colors.green[100] : Colors.red[100],
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

