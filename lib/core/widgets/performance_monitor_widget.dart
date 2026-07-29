import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:test_app/core/theme/app_theme.dart';

/// Overlay widget that monitors FPS, frame rendering duration, and widget rebuilds for Developer Mode.
class PerformanceMonitorWidget extends StatefulWidget {
  const PerformanceMonitorWidget({
    required this.child,
    super.key,
    this.enabled = true,
  });
  final Widget child;
  final bool enabled;

  @override
  State<PerformanceMonitorWidget> createState() =>
      _PerformanceMonitorWidgetState();
}

class _PerformanceMonitorWidgetState extends State<PerformanceMonitorWidget> {
  int _fps = 60;
  double _frameTimeMs = 16.6;
  int _rebuildCount = 0;
  Timer? _timer;
  int _frameCountInPeriod = 0;
  bool _isMonitoring = false;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _startMonitoring();
    }
  }

  @override
  void didUpdateWidget(PerformanceMonitorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_isMonitoring) {
      _startMonitoring();
    } else if (!widget.enabled && _isMonitoring) {
      _stopMonitoring();
    }
  }

  void _startMonitoring() {
    if (_isMonitoring) return;
    _isMonitoring = true;
    SchedulerBinding.instance.addTimingsCallback(_onReportTimings);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _fps = _frameCountInPeriod.clamp(0, 120);
          _frameCountInPeriod = 0;
        });
      }
    });
  }

  void _stopMonitoring() {
    if (!_isMonitoring) return;
    _isMonitoring = false;
    _timer?.cancel();
    _timer = null;
    try {
      SchedulerBinding.instance.removeTimingsCallback(_onReportTimings);
    } catch (_) {}
  }

  void _onReportTimings(List<FrameTiming> timings) {
    if (!mounted || !_isMonitoring) return;
    for (final timing in timings) {
      _frameCountInPeriod++;
      _frameTimeMs = timing.totalSpan.inMicroseconds / 1000.0;
    }
  }

  @override
  void dispose() {
    _stopMonitoring();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _rebuildCount++;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        widget.child,
        if (widget.enabled)
          Positioned(
            top: 40,
            right: 12,
            child: IgnorePointer(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.success),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black45,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _fps >= 55
                                  ? AppColors.success
                                  : (_fps >= 30
                                        ? AppColors.warning
                                        : AppColors.error),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'FPS: $_fps',
                            style: TextStyle(
                              color: _fps >= 55
                                  ? AppColors.success
                                  : (_fps >= 30
                                        ? AppColors.warning
                                        : AppColors.error),
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Render: ${_frameTimeMs.toStringAsFixed(1)}ms',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Rebuilds: $_rebuildCount',
                        style: TextStyle(
                          color: isDark ? AppColors.info : AppColors.primary,
                          fontSize: 9,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
