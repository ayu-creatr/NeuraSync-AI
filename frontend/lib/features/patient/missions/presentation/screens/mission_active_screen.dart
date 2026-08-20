import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/sensors/providers/phyphox_provider.dart';
import '../../data/models/mission_model.dart';
import '../providers/mission_provider.dart';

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
  late Timer _timer;
  int _secondsElapsed = 0;
  double _sensorSignalValue = 0.0;
  
  late PhyphoxProvider _phyphoxProvider;
  StreamSubscription? _sensorSubscription;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _secondsElapsed++;
      });
    });

    _phyphoxProvider = PhyphoxProvider();
    _phyphoxProvider.init();
    _phyphoxProvider.startListening();

    _sensorSubscription = _phyphoxProvider.accelerometerStream.listen((data) {
      if (mounted) {
        setState(() {
          // Calculate movement magnitude from X, Y, Z coordinates
          final magnitude = sqrt(data.x * data.x + data.y * data.y + data.z * data.z);
          // Scale it to a 0.0 to 1.0 indicator (assume 10.0 m/s^2 is maximum active movement)
          _sensorSignalValue = (magnitude / 10.0).clamp(0.0, 1.0);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _sensorSubscription?.cancel();
    _phyphoxProvider.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Active Therapy Session'),
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () {
              ref.read(missionNotifierProvider.notifier).cancelActiveSession();
              Navigator.pop(context);
            },
            child: const Text('Cancel', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              // Activity Title
              Text(
                widget.mission.title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.mission.category,
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 30),

              // Timer Display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.timer_outlined, color: AppColors.primary, size: 36),
                    const SizedBox(height: 8),
                    Text(
                      _formatTime(_secondsElapsed),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Session Duration',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Simulated IMU Sensor Stream visualizer
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.sensors_rounded, color: AppColors.secondary, size: 28),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'IMU Motion Sensor Status',
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: _sensorSignalValue,
                              backgroundColor: AppColors.background,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Steps visualizer (simulated checklist)
              const Text(
                'Complete the prescribed reps with steady movements.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),

              // Finish Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    // Completes the session with a simulated score
                    await ref.read(missionNotifierProvider.notifier).completeSession(
                          widget.session.id,
                          88.5,
                        );
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Mission Completed Successfully! Score: 88.5 XP +50'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  child: const Text(
                    'Complete Mission',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
