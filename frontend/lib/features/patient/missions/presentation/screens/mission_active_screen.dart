import 'dart:async';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/constants/api_config.dart';
import '../../../../../core/services/camera_service.dart';
import '../../../../../core/sensors/providers/phyphox_provider.dart';
import '../../../../../core/sensors/models/motion_analysis_model.dart';
import '../../../../../shared/widgets/vision_overlay_painter.dart';
import '../../data/models/mission_model.dart';
import '../../../ai_habit/data/models/ai_habit_models.dart';
import '../providers/mission_provider.dart';
import 'task_complete_screen.dart';

class MissionActiveScreen extends ConsumerStatefulWidget {
  final MissionModel mission;
  final MissionSessionModel session;

  const MissionActiveScreen({
    super.key,
    required this.mission,
    required this.session,
  });

  @override
  ConsumerState<MissionActiveScreen> createState() => _MissionActiveScreenState();
}

class _MissionActiveScreenState extends ConsumerState<MissionActiveScreen> {
  // ── Timer ──────────────────────────────────────────────────────────────────
  late Timer _sessionTimer;
  int _secondsElapsed = 0;

  // ── Camera ─────────────────────────────────────────────────────────────────
  final CameraService _cameraService = CameraService();
  final Dio _dio = Dio();
  bool _cameraReady = false;
  bool _cameraError = false;
  bool _isVisionEnabled = false;
  bool _isAnalyzing = false;
  bool _isRecording = false;
  VisionResult? _visionResult;
  // Vision polling loop control
  bool _visionLoopActive = false;

  // ── IMU (Phyphox / Simulated) ───────────────────────────────────────────────
  late PhyphoxProvider _phyphoxProvider;
  StreamSubscription? _imuSubscription;

  // Collected IMU samples for final AI-HABIT evaluation
  final List<IMUSampleData> _imuSamples = [];

  // Derived real-time metrics from IMU
  double _movementQuality = 0.0;
  double _affectedHandUsage = 0.0;
  int _repetitions = 0;

  // IMU movement peak detection for rep counting
  bool _inPeak = false;
  static const double _repThreshold = 2.5; // m/s² above gravity triggers rep

  // ── Real-time hand usage tracking (from vision frames) ─────────────────────
  int _leftHandFrames = 0;
  int _rightHandFrames = 0;
  int _totalVisionFrames = 0;

  // Computed percentages (0.0–1.0)
  double get _leftHandPct =>
      _totalVisionFrames == 0 ? 0.0 : _leftHandFrames / _totalVisionFrames;
  double get _rightHandPct =>
      _totalVisionFrames == 0 ? 0.0 : _rightHandFrames / _totalVisionFrames;

  // ── AI-HABIT evaluation on finish ──────────────────────────────────────────
  bool _isEvaluating = false;

  String get _backendUrl => ApiConfig.baseUrl;

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _startTimer();
    _initCamera();
    _initIMU();
  }

  void _startTimer() {
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _secondsElapsed++);
    });
  }

  Future<void> _initCamera() async {
    try {
      await _cameraService.initialize();
      if (mounted) setState(() => _cameraReady = true);
      // Auto-start recording when camera is ready
      await _startRecording();
      // Auto-enable AI vision
      _toggleVision(enable: true);
    } catch (e) {
      debugPrint('[MissionActive] Camera init failed: $e');
      if (mounted) setState(() => _cameraError = true);
    }
  }

  Future<void> _startRecording() async {
    await _cameraService.startRecording();
    if (mounted) setState(() => _isRecording = true);
  }

  void _initIMU() {
    _phyphoxProvider = PhyphoxProvider();
    _phyphoxProvider.init();
    _phyphoxProvider.startListening();

    _imuSubscription = _phyphoxProvider.accelerometerStream.listen((data) {
      if (!mounted) return;

      // Collect raw sample
      _imuSamples.add(IMUSampleData(
        timestampMs: DateTime.now().millisecondsSinceEpoch.toDouble(),
        ax: data.x, ay: data.y, az: data.z,
        gx: 0, gy: 0, gz: 0, // gyro not wired yet
      ));

      // Compute magnitude relative to gravity
      final mag = sqrt(data.x * data.x + data.y * data.y + data.z * data.z);
      final dynamicMag = (mag - 9.8).abs(); // remove gravity

      // Simple rep detection: rising edge > threshold
      if (dynamicMag > _repThreshold && !_inPeak) {
        _inPeak = true;
        setState(() => _repetitions++);
      } else if (dynamicMag < _repThreshold * 0.5) {
        _inPeak = false;
      }


      // Real-time quality metrics (0.0–1.0)
      final quality = (0.5 + (dynamicMag / 8.0)).clamp(0.0, 1.0);
      setState(() {
        _movementQuality = quality;
        _affectedHandUsage = (0.55 + (dynamicMag / 12.0)).clamp(0.4, 0.95);
      });
    });
  }

  // ── Vision Polling ─────────────────────────────────────────────────────────
  void _toggleVision({bool? enable}) {
    final next = enable ?? !_isVisionEnabled;
    setState(() => _isVisionEnabled = next);
    if (next) {
      _visionLoopActive = true;
      _runVisionLoop();
    } else {
      _visionLoopActive = false;
      setState(() => _visionResult = null);
    }
  }

  Future<void> _runVisionLoop() async {
    while (_visionLoopActive && mounted) {
      final sw = Stopwatch()..start();
      await _analyzeFrame();
      sw.stop();
      final wait = 200 - sw.elapsedMilliseconds; // ~5 fps is enough
      if (wait > 0) await Future.delayed(Duration(milliseconds: wait));
    }
  }

  Future<void> _analyzeFrame() async {
    if (_isAnalyzing) return;
    final ctrl = _cameraService.controller;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    _isAnalyzing = true;
    try {
      final file = await _cameraService.captureFrame();
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: file.name),
      });
      final resp = await _dio.post(
        '$_backendUrl/api/v1/vision/analyze-frame',
        data: formData,
        options: Options(
          headers: {...ApiConfig.tunnelHeaders},
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );
      if (resp.statusCode == 200 &&
          resp.data['success'] == true &&
          resp.data['data'] != null) {
        if (mounted) {
          final result = VisionResult.fromJson(
            resp.data['data'] as Map<String, dynamic>,
          );
          _updateHandUsage(result);
          setState(() => _visionResult = result);
        }
      }
    } catch (e) {
      // Silent fail — vision is best-effort
    } finally {
      _isAnalyzing = false;
    }
  }

  /// Called on every successful vision frame — updates per-hand frame counts.
  void _updateHandUsage(VisionResult result) {
    if (result.hands.isEmpty) return;
    _totalVisionFrames++;
    for (final hand in result.hands) {
      final h = hand.handedness.toLowerCase();
      if (h.contains('left')) _leftHandFrames++;
      if (h.contains('right')) _rightHandFrames++;
    }
  }

  // ── Finish Task ────────────────────────────────────────────────────────────
  Future<void> _finishTask() async {
    if (_isEvaluating) return;
    setState(() => _isEvaluating = true);

    // Stop everything
    _sessionTimer.cancel();
    _visionLoopActive = false;
    _imuSubscription?.cancel();
    _phyphoxProvider.stopListening();

    // Stop recording and upload
    XFile? videoFile;
    try {
      videoFile = await _cameraService.stopRecording();
      if (videoFile != null) {
        _uploadVideo(videoFile);
      }
    } catch (_) {}

    // Build IMU analysis from collected samples
    final imuAnalysis = _computeLocalIMUAnalysis();

    // Call AI-HABIT evaluation API
    AIHABITEvaluationResult? habitResult;
    try {
      habitResult = await _callAIHABIT(imuAnalysis);
    } catch (e) {
      debugPrint('[MissionActive] AI-HABIT eval failed: $e');
    }

    // Save session to provider
    final finalScore = habitResult?.overallScore ?? _fallbackScore();
    final notifier = ref.read(missionNotifierProvider.notifier);
    await notifier.completeSession(widget.session.id, finalScore);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TaskCompleteScreen(
          missionTitle: widget.mission.title,
          durationSeconds: _secondsElapsed,
          repetitions: habitResult?.repetitionCount ?? _repetitions,
          score: finalScore,
          movementQuality: ((habitResult?.movementQualityScore ?? _movementQuality) * 100).toInt(),
          affectedHandUsage: ((habitResult?.affectedArmParticipationPct ?? _affectedHandUsage) * 100).toInt(),
          clinicalFeedback: habitResult?.clinicalFeedback ?? [],
          objectDetected: habitResult?.objectInteractionDetected ?? false,
          compensationDetected: habitResult?.compensationDetected ?? false,
          leftHandPct: _leftHandPct,
          rightHandPct: _rightHandPct,
          totalVisionFrames: _totalVisionFrames,
        ),
      ),
    );
  }

  Future<AIHABITEvaluationResult?> _callAIHABIT(MotionAnalysisResult imu) async {
    final request = AIHABITEvaluationRequest(
      sessionId: widget.session.id,
      activityId: widget.mission.activityId,
      targetObject: widget.mission.requiredObject,
      affectedArm: 'right',
      visionData: _visionResult ?? const VisionResult(),
      imuAnalysis: imu,
    );

    final resp = await _dio.post(
      '$_backendUrl/api/v1/ai-habit/evaluate',
      data: request.toJson(),
      options: Options(
        headers: {...ApiConfig.tunnelHeaders},
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    );

    if (resp.statusCode == 200 &&
        resp.data['success'] == true &&
        resp.data['data'] != null) {
      return AIHABITEvaluationResult.fromJson(
        resp.data['data'] as Map<String, dynamic>,
      );
    }
    return null;
  }

  MotionAnalysisResult _computeLocalIMUAnalysis() {
    if (_imuSamples.isEmpty) {
      return MotionAnalysisResult(
        activeDurationSec: _secondsElapsed.toDouble(),
        maxAcceleration: 0,
        meanVelocity: 0,
        peakVelocity: 0,
        smoothnessScore: 0.5,
        repetitionCount: _repetitions,
        movementQualityScore: _movementQuality,
      );
    }

    double maxAcc = 0;
    double sumMag = 0;
    for (final s in _imuSamples) {
      final mag = sqrt(s.ax * s.ax + s.ay * s.ay + s.az * s.az);
      if (mag > maxAcc) maxAcc = mag;
      sumMag += mag;
    }
    final meanMag = sumMag / _imuSamples.length;

    return MotionAnalysisResult(
      activeDurationSec: _secondsElapsed.toDouble(),
      maxAcceleration: maxAcc,
      meanVelocity: meanMag * 0.05,
      peakVelocity: maxAcc * 0.08,
      smoothnessScore: _movementQuality,
      repetitionCount: _repetitions,
      symmetryIndex: _affectedHandUsage,
      movementQualityScore: _movementQuality,
    );
  }

  double _fallbackScore() {
    final timeBonus = (_secondsElapsed / 60.0).clamp(0.0, 1.0) * 20;
    final repBonus = (_repetitions / 15.0).clamp(0.0, 1.0) * 40;
    final qualityBonus = _movementQuality * 40;
    return (timeBonus + repBonus + qualityBonus).clamp(0.0, 100.0);
  }

  Future<void> _uploadVideo(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      await _dio.post(
        '$_backendUrl/api/v1/camera/upload-video',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: file.name),
          'session_id': widget.session.id,
          'patient_id': widget.mission.patientId,
        }),
        options: Options(
          headers: {...ApiConfig.tunnelHeaders},
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
        ),
      );
      debugPrint('[MissionActive] Video uploaded successfully');
    } catch (e) {
      debugPrint('[MissionActive] Video upload error: $e');
    }
  }

  // ── Dispose ────────────────────────────────────────────────────────────────
  @override
  void dispose() {
    _sessionTimer.cancel();
    _visionLoopActive = false;
    _imuSubscription?.cancel();
    _phyphoxProvider.stopListening();
    _cameraService.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  children: [
                    _buildTimerCard(),
                    const SizedBox(height: 14),
                    _buildCameraCard(),
                    const SizedBox(height: 14),
                    _buildMetricsCard(),
                    const SizedBox(height: 14),
                    _buildRepsCard(),
                    const SizedBox(height: 14),
                    _buildHandUsageCard(),
                    const SizedBox(height: 24),
                    _buildFinishButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => _confirmExit(context),
          ),
          Expanded(
            child: Text(
              widget.mission.title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          OutlinedButton(
            onPressed: () => _confirmExit(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.rose),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              minimumSize: Size.zero,
            ),
            child: const Text('End Task', style: TextStyle(color: AppColors.rose, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  // ── Timer card ─────────────────────────────────────────────────────────────
  Widget _buildTimerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          Text(
            _formatDuration(_secondsElapsed),
            style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.textPrimary, letterSpacing: 2),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.rose)),
              const SizedBox(width: 6),
              const Text('Recording & AI Analysis Active', style: TextStyle(color: AppColors.rose, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusChip(Icons.videocam_rounded, 'Camera', _cameraReady && !_cameraError),
              _buildStatusChip(Icons.watch_rounded, 'IMU Sensor', true), // Phyphox has fallback
              _buildStatusChip(Icons.psychology_rounded, 'AI Vision', _isVisionEnabled),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(IconData icon, String label, bool active) {
    final color = active ? AppColors.primary : AppColors.textSecondary;
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(fontSize: 10, color: color)),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(active ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 10, color: color),
          const SizedBox(width: 2),
          Text(active ? 'Active' : 'Off', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color)),
        ]),
      ],
    );
  }

  // ── Camera card ────────────────────────────────────────────────────────────
  Widget _buildCameraCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35), width: 1.5),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          // Camera viewport
          SizedBox(
            height: 280,
            width: double.infinity,
            child: _buildCameraViewport(),
          ),
          // AI Vision toggle strip
          Container(
            color: const Color(0xFF1E293B),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _isVisionEnabled
                        ? '🟢 AI Pose & Object Detection: ON'
                        : '⚫ AI Vision: OFF',
                    style: TextStyle(
                      color: _isVisionEnabled ? const Color(0xFF4ADE80) : Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _toggleVision(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isVisionEnabled ? const Color(0xFF166534) : const Color(0xFF334155),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isVisionEnabled ? 'Disable' : 'Enable',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraViewport() {
    if (_cameraError) {
      return _buildCameraPlaceholder(
        icon: Icons.videocam_off_rounded,
        label: 'Camera unavailable — check permissions',
        subLabel: 'IMU sensors still active',
      );
    }

    if (!_cameraReady) {
      return _buildCameraPlaceholder(
        icon: Icons.hourglass_top_rounded,
        label: 'Initializing camera...',
        isLoading: true,
      );
    }

    final ctrl = _cameraService.controller;
    if (ctrl == null || !ctrl.value.isInitialized) {
      return _buildCameraPlaceholder(
        icon: Icons.videocam_off_rounded,
        label: 'Camera not ready',
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Live camera preview
        CameraPreview(ctrl),

        // AI Vision overlay
        if (_isVisionEnabled)
          CustomPaint(
            painter: VisionOverlayPainter(_visionResult),
            child: const SizedBox.expand(),
          ),

        // REC badge
        if (_isRecording)
          Positioned(
            top: 10,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(children: [
                Icon(Icons.circle, color: AppColors.rose, size: 9),
                SizedBox(width: 4),
                Text('REC', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ]),
            ),
          ),

        // Objects detected badge
        if (_isVisionEnabled && (_visionResult?.detectedObjects.isNotEmpty ?? false))
          Positioned(
            top: 10,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_visionResult!.detectedObjects.length} obj detected',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),

        // Hands detected
        if (_isVisionEnabled && (_visionResult?.hands.isNotEmpty ?? false))
          Positioned(
            bottom: 10,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_visionResult!.hands.map((h) => h.handedness).join(' & ')} hand visible',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),

        // Analyzing spinner
        if (_isAnalyzing)
          Positioned(
            bottom: 10,
            right: 12,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCameraPlaceholder({
    required IconData icon,
    required String label,
    String? subLabel,
    bool isLoading = false,
  }) {
    return Container(
      color: const Color(0xFF0F172A),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const CircularProgressIndicator(color: AppColors.primary)
            else
              Icon(icon, color: Colors.white38, size: 48),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13), textAlign: TextAlign.center),
            if (subLabel != null) ...[
              const SizedBox(height: 4),
              Text(subLabel, style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }

  // ── Metrics card ───────────────────────────────────────────────────────────
  Widget _buildMetricsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Real-time AI Metrics', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          _buildMetricBar('Movement Quality', _movementQuality, AppColors.primary),
          const SizedBox(height: 14),
          _buildMetricBar('Affected Hand Participation', _affectedHandUsage, AppColors.indigo),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.sensors, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                '${_imuSamples.length} IMU samples collected',
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBar(String title, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text('${(value * 100).toInt()}%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 10,
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  // ── Reps card ──────────────────────────────────────────────────────────────
  Widget _buildRepsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildRepStat('$_repetitions', 'Reps Detected', AppColors.primary),
          Container(width: 1, height: 40, color: AppColors.border),
          _buildRepStat(_formatDuration(_secondsElapsed), 'Elapsed', AppColors.indigo),
          Container(width: 1, height: 40, color: AppColors.border),
          _buildRepStat(
            _visionResult != null ? '${_visionResult!.hands.length}' : '—',
            'Hands Visible',
            AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildRepStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  // ── Hand Usage card (live, from vision frames) ─────────────────────────────
  Widget _buildHandUsageCard() {
    final leftPct = _leftHandPct;
    final rightPct = _rightHandPct;
    final frames = _totalVisionFrames;

    // Determine dominant hand
    String dominantLabel = '—';
    Color dominantColor = AppColors.textSecondary;
    if (frames > 0) {
      if (leftPct > rightPct + 0.1) {
        dominantLabel = 'Left hand dominant';
        dominantColor = AppColors.indigo;
      } else if (rightPct > leftPct + 0.1) {
        dominantLabel = 'Right hand dominant';
        dominantColor = AppColors.primary;
      } else {
        dominantLabel = 'Both hands balanced';
        dominantColor = AppColors.accent;
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.pan_tool_alt_rounded, size: 16, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text('Hand Usage (Live)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                ],
              ),
              if (frames > 0)
                Text(
                  '$frames frames',
                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Left hand bar
          _buildHandBar(
            hand: '✋ Left Hand',
            pct: leftPct,
            color: AppColors.indigo,
            framesCount: _leftHandFrames,
          ),
          const SizedBox(height: 12),

          // Right hand bar
          _buildHandBar(
            hand: '🤚 Right Hand',
            pct: rightPct,
            color: AppColors.primary,
            framesCount: _rightHandFrames,
          ),

          if (frames == 0) ...[  
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Waiting for AI vision to detect hands...',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
          ] else ...[  
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.insights_rounded, size: 14, color: dominantColor),
                const SizedBox(width: 6),
                Text(
                  dominantLabel,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: dominantColor),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHandBar({
    required String hand,
    required double pct,
    required Color color,
    required int framesCount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(hand, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text(
              framesCount > 0 ? '${(pct * 100).toInt()}%  ($framesCount fr.)' : '0%',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 10,
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  // ── Finish button ──────────────────────────────────────────────────────────
  Widget _buildFinishButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isEvaluating ? null : _finishTask,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
        ),
        child: _isEvaluating
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                  SizedBox(width: 10),
                  Text('AI Evaluating Session...', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ],
              )
            : const Text('Finish Task', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ── Exit confirmation ──────────────────────────────────────────────────────
  void _confirmExit(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End Task Early?'),
        content: const Text('Your recording will be discarded and progress will not be saved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Continue Task')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('End Task', style: TextStyle(color: AppColors.rose)),
          ),
        ],
      ),
    );
  }
}
