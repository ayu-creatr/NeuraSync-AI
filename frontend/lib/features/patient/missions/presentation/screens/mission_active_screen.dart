import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/sensors/providers/phyphox_provider.dart';
import '../../../../../core/sensors/models/sensor_data.dart';
import '../../data/models/mission_model.dart';
import '../providers/mission_provider.dart';

// ─── Hand descriptor ────────────────────────────────────────────────────────

enum HandSide { affected, healthy }

// ─── Single-hand IMU panel widget ───────────────────────────────────────────

class _HandSensorPanel extends StatefulWidget {
  const _HandSensorPanel({
    super.key,
    required this.side,
    required this.sideName,
    required this.host,
    this.isSimulated = false,
    this.onStateChanged,
  });

  final HandSide side;
  final String sideName;
  final String host;
  final bool isSimulated;
  final void Function(bool isLive, double signalValue, SensorData? accel)?
      onStateChanged;

  @override
  State<_HandSensorPanel> createState() => _HandSensorPanelState();
}

class _HandSensorPanelState extends State<_HandSensorPanel> {
  PhyphoxProvider? _provider;
  Timer? _simTimer;
  StreamSubscription<SensorData>? _accelSub;
  StreamSubscription<SensorData>? _gyroSub;
  StreamSubscription<PhyphoxStatus>? _statusSub;

  SensorData? _accel;
  SensorData? _gyro;
  PhyphoxStatus _status = PhyphoxStatus.connecting;
  double _signalValue = 0.0;
  double _simTime = 0.0;

  bool get _isAffected => widget.side == HandSide.affected;

  @override
  void initState() {
    super.initState();
    _initSensors();
  }

  @override
  void didUpdateWidget(covariant _HandSensorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSimulated != widget.isSimulated ||
        oldWidget.host != widget.host) {
      _cleanup();
      _initSensors();
    }
  }

  void _initSensors() {
    if (widget.isSimulated) {
      _status = PhyphoxStatus.live;
      _simTimer =
          Timer.periodic(const Duration(milliseconds: 200), (_) => _tickSim());
      return;
    }

    _provider = PhyphoxProvider(host: widget.host);
    _provider!.startListening();

    _accelSub = _provider!.accelerometerStream.listen((d) {
      if (!mounted) return;
      final mag = sqrt(d.x * d.x + d.y * d.y + d.z * d.z);
      setState(() {
        _accel = d;
        _signalValue = (mag / 10.0).clamp(0.0, 1.0);
      });
      widget.onStateChanged
          ?.call(_status == PhyphoxStatus.live, _signalValue, _accel);
    });

    _gyroSub = _provider!.gyroscopeStream.listen((d) {
      if (mounted) setState(() => _gyro = d);
    });

    _statusSub = _provider!.statusStream.listen((s) {
      if (!mounted) return;
      setState(() {
        _status = s;
        if (s != PhyphoxStatus.live) {
          _accel = null;
          _gyro = null;
          _signalValue = 0;
        }
      });
      widget.onStateChanged?.call(s == PhyphoxStatus.live, _signalValue, _accel);
    });
  }

  void _tickSim() {
    if (!mounted) return;
    _simTime += 0.2;
    // Natural physiological arm movement simulation (baseline healthy control)
    final ax = sin(_simTime * 1.8) * 0.9;
    final ay = cos(_simTime * 1.8) * 0.7 + 0.4;
    final az = 9.806 + sin(_simTime * 3.6) * 0.4;
    final gx = cos(_simTime * 1.8) * 0.04;
    final gy = sin(_simTime * 1.8) * 0.03;
    final gz = sin(_simTime * 0.9) * 0.01;

    final now = DateTime.now().millisecondsSinceEpoch;
    final accel = SensorData(x: ax, y: ay, z: az, timestamp: now);
    final gyro = SensorData(x: gx, y: gy, z: gz, timestamp: now);
    final mag = sqrt(ax * ax + ay * ay + az * az);
    final sig = (mag / 10.0).clamp(0.0, 1.0);

    setState(() {
      _accel = accel;
      _gyro = gyro;
      _status = PhyphoxStatus.live;
      _signalValue = sig;
    });
    widget.onStateChanged?.call(true, sig, accel);
  }

  void _cleanup() {
    _simTimer?.cancel();
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _statusSub?.cancel();
    _provider?.dispose();
    _provider = null;
  }

  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }

  String _fmt(double? v) => v == null ? '--' : v.toStringAsFixed(2);
  String _row(SensorData? d) => d == null
      ? 'Waiting…'
      : 'X: ${_fmt(d.x)}  Y: ${_fmt(d.y)}  Z: ${_fmt(d.z)}';

  @override
  Widget build(BuildContext context) {
    final Color accent = _isAffected ? AppColors.error : AppColors.secondary;
    final Color accentBg = accent.withValues(alpha: 0.08);
    final String label = _isAffected
        ? '🔴 ${widget.sideName} (Affected)'
        : '🟢 ${widget.sideName} (Healthy)';

    final String statusText = switch (_status) {
      PhyphoxStatus.live => widget.isSimulated
          ? 'Live (Reference Baseline)'
          : 'Live sensor streaming',
      PhyphoxStatus.connecting => 'Connecting to PhyPhox…',
      PhyphoxStatus.unavailable => 'Unavailable — check device',
    };
    final Color statusColor = _status == PhyphoxStatus.live
        ? AppColors.success
        : _status == PhyphoxStatus.connecting
            ? AppColors.accent
            : AppColors.error;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: accentBg,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Icon(
                  _isAffected
                      ? Icons.back_hand_rounded
                      : Icons.front_hand_rounded,
                  color: accent,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),

          // ── Body ────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      '${(_signalValue * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Signal bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _signalValue,
                    backgroundColor: AppColors.background,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 10),

                // Accelerometer row
                _DataRow(
                  icon: Icons.speed_rounded,
                  label: 'Accelerometer (m/s²)',
                  value: _row(_accel),
                  color: accent,
                ),
                const SizedBox(height: 6),

                // Gyroscope row
                _DataRow(
                  icon: Icons.rotate_right_rounded,
                  label: 'Gyroscope (rad/s)',
                  value: _row(_gyro),
                  color: accent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Small data row ─────────────────────────────────────────────────────────

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textPrimary,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Main Mission Active Screen ──────────────────────────────────────────────

class MissionActiveScreen extends ConsumerStatefulWidget {
  final MissionModel mission;
  final MissionSessionModel session;

  // PhyPhox hosts — override for two-phone setups
  final String affectedArmHost;
  final String healthyArmHost;

  const MissionActiveScreen({
    super.key,
    required this.mission,
    required this.session,
    this.affectedArmHost = '10.188.7.97:8080',
    this.healthyArmHost = '10.188.7.97:8081',
  });

  @override
  ConsumerState<MissionActiveScreen> createState() =>
      _MissionActiveScreenState();
}

class _MissionActiveScreenState extends ConsumerState<MissionActiveScreen> {
  late Timer _timer;
  int _secondsElapsed = 0;

  // Symmetry state driven by callbacks from each panel
  bool _affectedLive = false;
  double _affectedSignal = 0.0;
  bool _healthyLive = false;
  double _healthySignal = 0.0;

  // Configuration for presentation demo
  bool _healthySimulated = true;
  bool _affectedIsRight = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _secondsElapsed++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTime(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  /// Bilateral Symmetry Index: 100% = perfect mirror movement, lower = asymmetry
  String _symmetryLabel() {
    if (!_affectedLive || !_healthyLive) return '--';
    final diff = (_affectedSignal - _healthySignal).abs();
    final sym = ((1.0 - diff) * 100).clamp(0, 100);
    return '${sym.toStringAsFixed(1)}%';
  }

  Color _symmetryColor() {
    if (!_affectedLive || !_healthyLive) return AppColors.textSecondary;
    final diff = (_affectedSignal - _healthySignal).abs();
    if (diff < 0.12) return AppColors.success;
    if (diff < 0.28) return AppColors.accent;
    return AppColors.error;
  }

  String _symmetryAssessment() {
    if (!_affectedLive || !_healthyLive) return 'Waiting for both sensors…';
    final diff = (_affectedSignal - _healthySignal).abs();
    if (diff < 0.12) return 'Excellent Bilateral Coordination (Within 12%)';
    if (diff < 0.28) return 'Moderate Asymmetry — Compensatory Pattern Detected';
    return 'Significant Asymmetry — Focus on Affected Arm Extension';
  }

  @override
  Widget build(BuildContext context) {
    final affectedArmName = _affectedIsRight ? 'Right Arm' : 'Left Arm';
    final healthyArmName = _affectedIsRight ? 'Left Arm' : 'Right Arm';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bilateral IMU Therapy Session'),
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        automaticallyImplyLeading: false,
        actions: [
          // Swap arms button (Left/Right)
          IconButton(
            tooltip: 'Swap Left/Right Arms',
            icon: const Icon(Icons.swap_horiz_rounded,
                color: AppColors.textSecondary),
            onPressed: () =>
                setState(() => _affectedIsRight = !_affectedIsRight),
          ),
          TextButton(
            onPressed: () {
              ref.read(missionNotifierProvider.notifier).cancelActiveSession();
              Navigator.pop(context);
            },
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              // ── Activity Header ──────────────────────────────────────────
              Text(
                widget.mission.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.mission.category} · Bilateral IMU Tracking',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),

              // ── Duration Timer ───────────────────────────────────────────
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined,
                        color: AppColors.primary, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      _formatTime(_secondsElapsed),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Session Active',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Dual Hand IMU Panels (Left & Right) ──────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _HandSensorPanel(
                      key: ValueKey('affected_$affectedArmName'),
                      side: HandSide.affected,
                      sideName: affectedArmName,
                      host: widget.affectedArmHost,
                      isSimulated: false,
                      onStateChanged: (live, sig, _) => setState(() {
                        _affectedLive = live;
                        _affectedSignal = sig;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HandSensorPanel(
                      key: ValueKey(
                          'healthy_${healthyArmName}_$_healthySimulated'),
                      side: HandSide.healthy,
                      sideName: healthyArmName,
                      host: widget.healthyArmHost,
                      isSimulated: _healthySimulated,
                      onStateChanged: (live, sig, _) => setState(() {
                        _healthyLive = live;
                        _healthySignal = sig;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ── Bilateral Symmetry Index Card ────────────────────────────
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _symmetryColor().withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _symmetryColor().withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.balance_rounded,
                              color: _symmetryColor(), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Bilateral Movement Symmetry Index',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _symmetryAssessment(),
                                style: TextStyle(
                                  color: _symmetryColor(),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _symmetryLabel(),
                          style: TextStyle(
                            color: _symmetryColor(),
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── Dual Sensor Mode Toggle Bar ──────────────────────────────
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.tune_rounded,
                        color: AppColors.textSecondary, size: 16),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Healthy Arm Mode:',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    ChoiceChip(
                      label: const Text('Baseline Control'),
                      selected: _healthySimulated,
                      selectedColor:
                          AppColors.secondary.withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _healthySimulated
                            ? AppColors.secondary
                            : AppColors.textSecondary,
                      ),
                      onSelected: (val) =>
                          setState(() => _healthySimulated = true),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: const Text('Physical Phone 2'),
                      selected: !_healthySimulated,
                      selectedColor: AppColors.primary.withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: !_healthySimulated
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      onSelected: (val) =>
                          setState(() => _healthySimulated = false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Finish Button ────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle_outline_rounded,
                      color: Colors.white, size: 20),
                  label: const Text(
                    'Complete Mission',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    await ref
                        .read(missionNotifierProvider.notifier)
                        .completeSession(widget.session.id, 88.5);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Mission Completed! Bilateral Score: 88.5 XP +50'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
