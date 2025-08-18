import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Performance monitoring widget for development and debugging
/// Displays real-time performance metrics and memory usage
class PerformanceMonitorWidget extends StatefulWidget {
  final Widget child;
  final bool showInProduction;
  final Duration updateInterval;

  const PerformanceMonitorWidget({
    super.key,
    required this.child,
    this.showInProduction = false,
    this.updateInterval = const Duration(seconds: 1),
  });

  @override
  State<PerformanceMonitorWidget> createState() =>
      _PerformanceMonitorWidgetState();
}

class _PerformanceMonitorWidgetState extends State<PerformanceMonitorWidget> {
  Timer? _timer;
  final PerformanceMetrics _metrics = PerformanceMetrics();
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();

    // Only show in debug mode unless explicitly enabled for production
    if (kDebugMode || widget.showInProduction) {
      _startMonitoring();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startMonitoring() {
    _timer = Timer.periodic(widget.updateInterval, (timer) {
      if (mounted) {
        _updateMetrics();
      }
    });
  }

  void _updateMetrics() async {
    await _metrics.update();
    if (mounted) {
      setState(() {});
    }
  }

  void _toggleVisibility() {
    setState(() {
      _isVisible = !_isVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode && !widget.showInProduction) {
      return widget.child;
    }

    return Stack(
      children: [
        widget.child,

        // Performance overlay
        if (_isVisible)
          Positioned(top: 50, right: 10, child: _buildPerformanceOverlay()),

        // Toggle button
        Positioned(top: 50, left: 10, child: _buildToggleButton()),
      ],
    );
  }

  Widget _buildToggleButton() {
    return GestureDetector(
      onTap: _toggleVisibility,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white30),
        ),
        child: Icon(
          _isVisible ? Icons.visibility_off : Icons.visibility,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildPerformanceOverlay() {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Performance Monitor',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          _buildMetricRow(
            'FPS',
            '${_metrics.fps.toStringAsFixed(1)}',
            _getFpsColor(),
          ),
          _buildMetricRow('Memory', _metrics.memoryUsage, _getMemoryColor()),
          _buildMetricRow(
            'CPU',
            '${_metrics.cpuUsage.toStringAsFixed(1)}%',
            _getCpuColor(),
          ),
          _buildMetricRow(
            'Build Time',
            '${_metrics.buildTime.toStringAsFixed(1)}ms',
            _getBuildTimeColor(),
          ),
          _buildMetricRow(
            'Frame Time',
            '${_metrics.frameTime.toStringAsFixed(1)}ms',
            _getFrameTimeColor(),
          ),

          const SizedBox(height: 4),
          _buildNetworkSection(),

          const SizedBox(height: 4),
          _buildStorageSection(),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNetworkSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Network',
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildMetricRow(
          'Downloads',
          '${_metrics.activeDownloads}',
          Colors.blue,
        ),
        _buildMetricRow('Speed', _metrics.downloadSpeed, Colors.green),
      ],
    );
  }

  Widget _buildStorageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Storage',
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildMetricRow('Used', _metrics.storageUsed, _getStorageColor()),
        _buildMetricRow('Cache', _metrics.cacheSize, Colors.orange),
      ],
    );
  }

  Color _getFpsColor() {
    if (_metrics.fps >= 55) return Colors.green;
    if (_metrics.fps >= 45) return Colors.yellow;
    return Colors.red;
  }

  Color _getMemoryColor() {
    final usage = _metrics.memoryUsagePercentage;
    if (usage < 70) return Colors.green;
    if (usage < 85) return Colors.yellow;
    return Colors.red;
  }

  Color _getCpuColor() {
    if (_metrics.cpuUsage < 50) return Colors.green;
    if (_metrics.cpuUsage < 80) return Colors.yellow;
    return Colors.red;
  }

  Color _getBuildTimeColor() {
    if (_metrics.buildTime < 16) return Colors.green;
    if (_metrics.buildTime < 33) return Colors.yellow;
    return Colors.red;
  }

  Color _getFrameTimeColor() {
    if (_metrics.frameTime < 16) return Colors.green;
    if (_metrics.frameTime < 33) return Colors.yellow;
    return Colors.red;
  }

  Color _getStorageColor() {
    final usage = _metrics.storageUsagePercentage;
    if (usage < 70) return Colors.green;
    if (usage < 85) return Colors.yellow;
    return Colors.red;
  }
}

/// Performance metrics collection and calculation
class PerformanceMetrics {
  double fps = 0.0;
  String memoryUsage = '0 MB';
  double memoryUsagePercentage = 0.0;
  double cpuUsage = 0.0;
  double buildTime = 0.0;
  double frameTime = 0.0;
  int activeDownloads = 0;
  String downloadSpeed = '0 KB/s';
  String storageUsed = '0 MB';
  double storageUsagePercentage = 0.0;
  String cacheSize = '0 MB';

  DateTime _lastUpdate = DateTime.now();
  final List<double> _frameTimes = [];
  final List<double> _buildTimes = [];

  /// Update all performance metrics
  Future<void> update() async {
    await _updateFps();
    await _updateMemoryUsage();
    await _updateCpuUsage();
    await _updateStorageUsage();
    _updateFrameMetrics();
  }

  /// Update FPS calculation
  Future<void> _updateFps() async {
    final now = DateTime.now();
    final deltaTime = now.difference(_lastUpdate).inMilliseconds;

    if (deltaTime > 0) {
      fps = 1000.0 / deltaTime;
      _lastUpdate = now;
    }
  }

  /// Update memory usage metrics
  Future<void> _updateMemoryUsage() async {
    try {
      // Get memory info from system (simplified approach)
      final info = await ProcessInfo.currentRss;
      final memoryMB = info / (1024 * 1024);
      memoryUsage = '${memoryMB.toStringAsFixed(1)} MB';

      // Estimate percentage (assuming 1GB available for app)
      memoryUsagePercentage = (memoryMB / 1024 * 100).clamp(0, 100);
    } catch (e) {
      memoryUsage = 'N/A';
      memoryUsagePercentage = 0;
    }
  }

  /// Update CPU usage (simplified estimation)
  Future<void> _updateCpuUsage() async {
    try {
      // Simplified CPU usage estimation based on frame processing time
      final avgFrameTime = _frameTimes.isNotEmpty
          ? _frameTimes.reduce((a, b) => a + b) / _frameTimes.length
          : 0.0;

      // Estimate CPU usage based on frame processing efficiency
      cpuUsage = (avgFrameTime / 16.67 * 100).clamp(
        0,
        100,
      ); // 16.67ms = 60fps target
    } catch (e) {
      cpuUsage = 0.0;
    }
  }

  /// Update storage usage metrics
  Future<void> _updateStorageUsage() async {
    try {
      // This would integrate with OptimizedStorageService
      // For now, using placeholder values
      storageUsed = '125.5 MB';
      storageUsagePercentage = 25.0;
      cacheSize = '45.2 MB';
    } catch (e) {
      storageUsed = 'N/A';
      storageUsagePercentage = 0;
      cacheSize = 'N/A';
    }
  }

  /// Update frame processing metrics
  void _updateFrameMetrics() {
    final now = DateTime.now().microsecondsSinceEpoch / 1000.0;

    // Track frame times (keep last 60 frames)
    _frameTimes.add(now);
    if (_frameTimes.length > 60) {
      _frameTimes.removeAt(0);
    }

    // Calculate average frame time
    if (_frameTimes.length > 1) {
      final deltas = <double>[];
      for (int i = 1; i < _frameTimes.length; i++) {
        deltas.add(_frameTimes[i] - _frameTimes[i - 1]);
      }
      frameTime = deltas.reduce((a, b) => a + b) / deltas.length;
    }

    // Build time estimation (simplified)
    buildTime = frameTime * 0.6; // Assume 60% of frame time is build
  }

  /// Record build time for a widget
  void recordBuildTime(double timeMs) {
    _buildTimes.add(timeMs);
    if (_buildTimes.length > 60) {
      _buildTimes.removeAt(0);
    }

    if (_buildTimes.isNotEmpty) {
      buildTime = _buildTimes.reduce((a, b) => a + b) / _buildTimes.length;
    }
  }

  /// Update network metrics
  void updateNetworkMetrics(int downloads, String speed) {
    activeDownloads = downloads;
    downloadSpeed = speed;
  }

  /// Get performance summary
  Map<String, dynamic> getSummary() {
    return {
      'fps': fps,
      'memory_usage_mb': double.tryParse(memoryUsage.split(' ')[0]) ?? 0,
      'memory_usage_percentage': memoryUsagePercentage,
      'cpu_usage': cpuUsage,
      'build_time_ms': buildTime,
      'frame_time_ms': frameTime,
      'active_downloads': activeDownloads,
      'storage_usage_percentage': storageUsagePercentage,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  /// Check if performance is healthy
  bool get isHealthy {
    return fps >= 50 &&
        memoryUsagePercentage < 80 &&
        cpuUsage < 70 &&
        frameTime < 20;
  }

  /// Get performance grade (A-F)
  String get performanceGrade {
    final score = _calculatePerformanceScore();
    if (score >= 90) return 'A';
    if (score >= 80) return 'B';
    if (score >= 70) return 'C';
    if (score >= 60) return 'D';
    return 'F';
  }

  double _calculatePerformanceScore() {
    double score = 100.0;

    // FPS score (30% weight)
    if (fps < 30)
      score -= 30;
    else if (fps < 45)
      score -= 15;
    else if (fps < 55)
      score -= 5;

    // Memory score (25% weight)
    if (memoryUsagePercentage > 90)
      score -= 25;
    else if (memoryUsagePercentage > 80)
      score -= 15;
    else if (memoryUsagePercentage > 70)
      score -= 10;

    // CPU score (25% weight)
    if (cpuUsage > 90)
      score -= 25;
    else if (cpuUsage > 80)
      score -= 15;
    else if (cpuUsage > 70)
      score -= 10;

    // Frame time score (20% weight)
    if (frameTime > 33)
      score -= 20;
    else if (frameTime > 20)
      score -= 10;
    else if (frameTime > 16)
      score -= 5;

    return score.clamp(0, 100);
  }
}

/// Enhanced performance widget with build time tracking
class PerformanceTrackedWidget extends StatelessWidget {
  final Widget child;
  final String widgetName;
  final PerformanceMetrics? metrics;

  const PerformanceTrackedWidget({
    super.key,
    required this.child,
    required this.widgetName,
    this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return child;

    final stopwatch = Stopwatch()..start();

    return Builder(
      builder: (context) {
        // Schedule build time recording after frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          stopwatch.stop();
          metrics?.recordBuildTime(stopwatch.elapsedMicroseconds / 1000.0);

          if (kDebugMode && stopwatch.elapsedMilliseconds > 50) {
            debugPrint(
              'PERFORMANCE WARNING: $widgetName took ${stopwatch.elapsedMilliseconds}ms to build',
            );
          }
        });

        return child;
      },
    );
  }
}

/// Performance utilities
class PerformanceUtils {
  /// Measure function execution time
  static Future<T> measureAsync<T>(
    String operation,
    Future<T> Function() function,
  ) async {
    final stopwatch = Stopwatch()..start();

    try {
      final result = await function();
      stopwatch.stop();

      if (kDebugMode) {
        debugPrint(
          'PERFORMANCE: $operation took ${stopwatch.elapsedMilliseconds}ms',
        );

        if (stopwatch.elapsedMilliseconds > 1000) {
          debugPrint(
            'PERFORMANCE WARNING: $operation is slow (${stopwatch.elapsedMilliseconds}ms)',
          );
        }
      }

      return result;
    } catch (e) {
      stopwatch.stop();
      if (kDebugMode) {
        debugPrint(
          'PERFORMANCE ERROR: $operation failed after ${stopwatch.elapsedMilliseconds}ms - $e',
        );
      }
      rethrow;
    }
  }

  /// Measure synchronous function execution time
  static T measureSync<T>(String operation, T Function() function) {
    final stopwatch = Stopwatch()..start();

    try {
      final result = function();
      stopwatch.stop();

      if (kDebugMode) {
        debugPrint(
          'PERFORMANCE: $operation took ${stopwatch.elapsedMicroseconds / 1000}ms',
        );

        if (stopwatch.elapsedMilliseconds > 100) {
          debugPrint(
            'PERFORMANCE WARNING: $operation is slow (${stopwatch.elapsedMilliseconds}ms)',
          );
        }
      }

      return result;
    } catch (e) {
      stopwatch.stop();
      if (kDebugMode) {
        debugPrint(
          'PERFORMANCE ERROR: $operation failed after ${stopwatch.elapsedMilliseconds}ms - $e',
        );
      }
      rethrow;
    }
  }
}

/// System process information helper
class ProcessInfo {
  /// Get current RSS (Resident Set Size) memory usage
  static Future<int> get currentRss async {
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        // Use platform channel to get memory info from native side
        const platform = MethodChannel('performance_monitor');
        final memory = await platform.invokeMethod<int>('getMemoryUsage');
        return memory ?? 0;
      } else {
        // For other platforms, use Process.current (if available)
        return 100 * 1024 * 1024; // Placeholder: 100MB
      }
    } catch (e) {
      return 0;
    }
  }
}
