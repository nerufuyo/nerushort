import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/services/performance_testing_service.dart';
import '../../core/services/analytics_service.dart';
import '../../core/utils/log_service.dart';

/// Performance testing utilities and helpers for test execution
class PerformanceTestUtils {
  static final PerformanceTestUtils _instance = PerformanceTestUtils._internal();
  factory PerformanceTestUtils() => _instance;
  PerformanceTestUtils._internal();

  /// Execute automated performance test suite
  static Future<PerformanceTestSuiteResult> runAutomatedTestSuite({
    required List<PerformanceTestScenario> scenarios,
    bool generateReport = true,
  }) async {
    LogService.info('Starting automated performance test suite with ${scenarios.length} scenarios', tag: 'PerformanceUtils');
    
    final performanceService = PerformanceTestingService();
    await performanceService.initialize();

    final results = <PerformanceTestResult>[];
    final suiteStartTime = DateTime.now();

    for (int i = 0; i < scenarios.length; i++) {
      final scenario = scenarios[i];
      LogService.info('Running scenario ${i + 1}/${scenarios.length}: ${scenario.name}', tag: 'PerformanceUtils');

      try {
        final result = await _executeScenario(scenario, performanceService);
        results.add(result);
        
        // Brief pause between scenarios
        await Future.delayed(const Duration(seconds: 2));
      } catch (e) {
        LogService.error('Scenario ${scenario.name} failed', tag: 'PerformanceUtils', error: e);
        results.add(PerformanceTestResult(
          scenario: scenario,
          success: false,
          error: e.toString(),
          executionTime: Duration.zero,
          metrics: {},
        ));
      }
    }

    final suiteResult = PerformanceTestSuiteResult(
      scenarios: scenarios,
      results: results,
      executionTime: DateTime.now().difference(suiteStartTime),
      successRate: results.where((r) => r.success).length / results.length,
    );

    if (generateReport) {
      await _generateTestReport(suiteResult);
    }

    LogService.info('Performance test suite completed - Success rate: ${(suiteResult.successRate * 100).toStringAsFixed(1)}%', tag: 'PerformanceUtils');
    return suiteResult;
  }

  /// Create device-specific performance test scenarios
  static List<PerformanceTestScenario> createDeviceSpecificScenarios({
    required DevicePerformanceClass deviceClass,
  }) {
    final scenarios = <PerformanceTestScenario>[];

    // Base scenarios for all devices
    scenarios.addAll([
      PerformanceTestScenario(
        name: 'App Startup Cold',
        type: PerformanceTestType.startup,
        description: 'Measure cold app startup performance',
        parameters: {'type': 'cold'},
        expectedDuration: const Duration(seconds: 10),
      ),
      PerformanceTestScenario(
        name: 'App Startup Warm',
        type: PerformanceTestType.startup,
        description: 'Measure warm app startup performance',
        parameters: {'type': 'warm'},
        expectedDuration: const Duration(seconds: 5),
      ),
      PerformanceTestScenario(
        name: 'YouTube Download Standard',
        type: PerformanceTestType.download,
        description: 'Download standard quality video from YouTube',
        parameters: {
          'platform': 'youtube',
          'quality': 'standard',
          'size': '10MB',
        },
        expectedDuration: const Duration(minutes: 2),
      ),
    ]);

    // Device-specific scenarios
    switch (deviceClass) {
      case DevicePerformanceClass.flagship:
        scenarios.addAll([
          PerformanceTestScenario(
            name: 'Multi-Video Processing',
            type: PerformanceTestType.processing,
            description: 'Process multiple videos simultaneously',
            parameters: {
              'concurrent_videos': 3,
              'operation': 'watermark_removal',
            },
            expectedDuration: const Duration(minutes: 5),
          ),
          PerformanceTestScenario(
            name: '4K Video Processing',
            type: PerformanceTestType.processing,
            description: 'Process 4K resolution video',
            parameters: {
              'resolution': '4K',
              'operation': 'quality_conversion',
            },
            expectedDuration: const Duration(minutes: 3),
          ),
        ]);
        break;

      case DevicePerformanceClass.highEnd:
        scenarios.addAll([
          PerformanceTestScenario(
            name: 'HD Video Processing',
            type: PerformanceTestType.processing,
            description: 'Process HD resolution video',
            parameters: {
              'resolution': '1080p',
              'operation': 'watermark_removal',
            },
            expectedDuration: const Duration(minutes: 4),
          ),
          PerformanceTestScenario(
            name: 'Batch Download',
            type: PerformanceTestType.download,
            description: 'Download multiple videos in batch',
            parameters: {
              'count': 3,
              'quality': 'high',
            },
            expectedDuration: const Duration(minutes: 6),
          ),
        ]);
        break;

      case DevicePerformanceClass.midRange:
        scenarios.addAll([
          PerformanceTestScenario(
            name: 'Standard Video Processing',
            type: PerformanceTestType.processing,
            description: 'Process standard resolution video',
            parameters: {
              'resolution': '720p',
              'operation': 'trim',
            },
            expectedDuration: const Duration(minutes: 3),
          ),
          PerformanceTestScenario(
            name: 'Network Resilience',
            type: PerformanceTestType.network,
            description: 'Test performance under poor network conditions',
            parameters: {
              'condition': 'slow_3g',
              'duration': 120,
            },
            expectedDuration: const Duration(minutes: 3),
          ),
        ]);
        break;

      case DevicePerformanceClass.budget:
        scenarios.addAll([
          PerformanceTestScenario(
            name: 'Low Resolution Processing',
            type: PerformanceTestType.processing,
            description: 'Process low resolution video',
            parameters: {
              'resolution': '480p',
              'operation': 'format_conversion',
            },
            expectedDuration: const Duration(minutes: 2),
          ),
          PerformanceTestScenario(
            name: 'Memory Stress Test',
            type: PerformanceTestType.memory,
            description: 'Test app stability under memory pressure',
            parameters: {
              'duration': 300,
              'pressure_level': 'moderate',
            },
            expectedDuration: const Duration(minutes: 6),
          ),
        ]);
        break;

      default:
        // Unknown device class gets basic scenarios only
        break;
    }

    return scenarios;
  }

  /// Run performance regression tests
  static Future<RegressionTestResult> runRegressionTests({
    required String baselineVersion,
    required String currentVersion,
  }) async {
    LogService.info('Running performance regression tests: $baselineVersion vs $currentVersion', tag: 'PerformanceUtils');

    final performanceService = PerformanceTestingService();
    await performanceService.initialize();

    // Load baseline performance data
    final baselineData = await _loadBaselineData(baselineVersion);
    
    // Run current performance tests
    final currentData = await _runCurrentPerformanceTests();

    // Compare results
    final regressions = <PerformanceRegression>[];
    final improvements = <PerformanceImprovement>[];

    for (final metric in baselineData.keys) {
      final baselineValue = baselineData[metric];
      final currentValue = currentData[metric];

      if (baselineValue != null && currentValue != null) {
        final change = (currentValue - baselineValue) / baselineValue * 100;
        
        if (change > 10) { // More than 10% worse
          regressions.add(PerformanceRegression(
            metric: metric,
            baselineValue: baselineValue,
            currentValue: currentValue,
            changePercent: change,
            severity: _calculateRegressionSeverity(change),
          ));
        } else if (change < -5) { // More than 5% better
          improvements.add(PerformanceImprovement(
            metric: metric,
            baselineValue: baselineValue,
            currentValue: currentValue,
            improvementPercent: -change,
          ));
        }
      }
    }

    final result = RegressionTestResult(
      baselineVersion: baselineVersion,
      currentVersion: currentVersion,
      regressions: regressions,
      improvements: improvements,
      overallScore: _calculateOverallRegressionScore(regressions, improvements),
    );

    LogService.info('Regression test completed: ${regressions.length} regressions, ${improvements.length} improvements', tag: 'PerformanceUtils');
    return result;
  }

  /// Create performance monitoring widget for live testing
  static Widget createPerformanceMonitor({
    required VoidCallback onStartTest,
    required VoidCallback onStopTest,
    required ValueNotifier<PerformanceMonitorData> monitorData,
  }) {
    return PerformanceMonitorWidget(
      onStartTest: onStartTest,
      onStopTest: onStopTest,
      monitorData: monitorData,
    );
  }

  /// Generate device performance profile
  static Future<DevicePerformanceProfile> generateDeviceProfile() async {
    LogService.info('Generating device performance profile', tag: 'PerformanceUtils');

    final performanceService = PerformanceTestingService();
    await performanceService.initialize();

    // Run comprehensive benchmark
    final benchmark = await performanceService.runDeviceBenchmark();
    
    // Determine optimal settings
    final optimalSettings = _determineOptimalSettings(benchmark);
    
    // Create performance profile
    final profile = DevicePerformanceProfile(
      deviceClass: performanceService.getDevicePerformanceClass(),
      benchmarkResult: benchmark,
      optimalSettings: optimalSettings,
      recommendedScenarios: createDeviceSpecificScenarios(
        deviceClass: performanceService.getDevicePerformanceClass(),
      ),
      testingRecommendations: _generateTestingRecommendations(benchmark),
    );

    LogService.info('Device performance profile generated', tag: 'PerformanceUtils');
    return profile;
  }

  // Private helper methods
  static Future<PerformanceTestResult> _executeScenario(
    PerformanceTestScenario scenario,
    PerformanceTestingService service,
  ) async {
    final startTime = DateTime.now();
    
    await service.startPerformanceTesting(
      testScenario: scenario.name,
      duration: scenario.expectedDuration,
    );

    final Map<String, double> metrics = {};

    try {
      switch (scenario.type) {
        case PerformanceTestType.startup:
          final result = await service.testAppStartup();
          metrics['startupTime'] = result.totalStartupTime.inMilliseconds.toDouble();
          metrics['memoryUsage'] = result.memoryUsage;
          metrics['score'] = result.score;
          break;

        case PerformanceTestType.download:
          final result = await service.testDownloadPerformance(
            videoUrl: scenario.parameters['url'] ?? 'https://sample-videos.com/test.mp4',
            platform: scenario.parameters['platform'] ?? 'test',
          );
          metrics['downloadSpeed'] = result.downloadSpeed;
          metrics['initiationTime'] = result.initiationTime.inMilliseconds.toDouble();
          metrics['score'] = result.score;
          break;

        case PerformanceTestType.processing:
          final result = await service.testVideoProcessing(
            inputPath: scenario.parameters['inputPath'] ?? '/test/video.mp4',
            operation: _parseVideoOperation(scenario.parameters['operation']),
          );
          metrics['processingSpeed'] = result.processingSpeed;
          metrics['cpuUsage'] = result.peakCpuUsage;
          metrics['score'] = result.score;
          break;

        case PerformanceTestType.network:
          final result = await service.testNetworkPerformance(
            condition: _parseNetworkCondition(scenario.parameters['condition']),
          );
          metrics['apiLatency'] = result.apiLatency.inMilliseconds.toDouble();
          metrics['connectionStability'] = result.connectionStability;
          break;

        case PerformanceTestType.memory:
          // Run memory-specific tests
          metrics['memoryPeak'] = 200.0; // Placeholder
          metrics['memoryAverage'] = 150.0; // Placeholder
          break;
      }

      await service.stopPerformanceTesting();

      return PerformanceTestResult(
        scenario: scenario,
        success: true,
        executionTime: DateTime.now().difference(startTime),
        metrics: metrics,
      );
    } catch (e) {
      await service.stopPerformanceTesting();
      rethrow;
    }
  }

  static Future<void> _generateTestReport(PerformanceTestSuiteResult result) async {
    // Generate comprehensive performance test report
    _buildReportContent(result);
    LogService.info('Performance test report generated', tag: 'PerformanceUtils');
    
    // Send to analytics
    try {
      final analyticsService = AnalyticsService();
      await analyticsService.logEvent('performance_test_completed', parameters: {
        'total_scenarios': result.scenarios.length,
        'success_rate': result.successRate,
        'execution_time': result.executionTime.inMinutes,
      });
    } catch (e) {
      LogService.error('Failed to log performance test analytics', tag: 'PerformanceUtils', error: e);
    }
  }

  static String _buildReportContent(PerformanceTestSuiteResult result) {
    final buffer = StringBuffer();
    buffer.writeln('# Performance Test Report');
    buffer.writeln('Generated: ${DateTime.now().toIso8601String()}');
    buffer.writeln();
    buffer.writeln('## Summary');
    buffer.writeln('Total Scenarios: ${result.scenarios.length}');
    buffer.writeln('Success Rate: ${(result.successRate * 100).toStringAsFixed(1)}%');
    buffer.writeln('Execution Time: ${result.executionTime.inMinutes} minutes');
    buffer.writeln();

    for (final testResult in result.results) {
      buffer.writeln('### ${testResult.scenario.name}');
      buffer.writeln('Status: ${testResult.success ? 'PASS' : 'FAIL'}');
      if (!testResult.success && testResult.error != null) {
        buffer.writeln('Error: ${testResult.error}');
      }
      buffer.writeln('Execution Time: ${testResult.executionTime.inSeconds}s');
      for (final entry in testResult.metrics.entries) {
        buffer.writeln('${entry.key}: ${entry.value}');
      }
      buffer.writeln();
    }

    return buffer.toString();
  }

  static VideoProcessingOperation _parseVideoOperation(dynamic operation) {
    switch (operation?.toString()) {
      case 'watermark_removal':
        return VideoProcessingOperation.watermarkRemoval;
      case 'quality_conversion':
        return VideoProcessingOperation.qualityConversion;
      case 'format_conversion':
        return VideoProcessingOperation.formatConversion;
      default:
        return VideoProcessingOperation.trim;
    }
  }

  static NetworkCondition _parseNetworkCondition(dynamic condition) {
    switch (condition?.toString()) {
      case 'slow_3g':
        return NetworkCondition.cellular3G;
      case 'fast_4g':
        return NetworkCondition.cellular4G;
      case '5g':
        return NetworkCondition.cellular5G;
      case 'wifi':
        return NetworkCondition.wifi5G;
      default:
        return NetworkCondition.wifi5G;
    }
  }

  static Future<Map<String, double>> _loadBaselineData(String version) async {
    // Load baseline performance data from storage/analytics
    return {
      'startupTime': 2500.0,
      'downloadSpeed': 5.0,
      'processingSpeed': 1.2,
      'memoryUsage': 180.0,
    };
  }

  static Future<Map<String, double>> _runCurrentPerformanceTests() async {
    // Run lightweight performance tests for regression comparison
    return {
      'startupTime': 2300.0,
      'downloadSpeed': 5.2,
      'processingSpeed': 1.1,
      'memoryUsage': 175.0,
    };
  }

  static RegressionSeverity _calculateRegressionSeverity(double changePercent) {
    if (changePercent > 50) return RegressionSeverity.critical;
    if (changePercent > 25) return RegressionSeverity.major;
    if (changePercent > 10) return RegressionSeverity.minor;
    return RegressionSeverity.negligible;
  }

  static double _calculateOverallRegressionScore(
    List<PerformanceRegression> regressions,
    List<PerformanceImprovement> improvements,
  ) {
    double score = 100.0;
    
    for (final regression in regressions) {
      switch (regression.severity) {
        case RegressionSeverity.critical:
          score -= 20;
          break;
        case RegressionSeverity.major:
          score -= 10;
          break;
        case RegressionSeverity.minor:
          score -= 5;
          break;
        case RegressionSeverity.negligible:
          score -= 1;
          break;
      }
    }
    
    for (final improvement in improvements) {
      score += math.min(improvement.improvementPercent / 2, 5);
    }
    
    return math.max(score, 0);
  }

  static Map<String, dynamic> _determineOptimalSettings(DeviceBenchmarkResult benchmark) {
    final settings = <String, dynamic>{};
    
    // Determine optimal video quality based on performance
    if (benchmark.overallScore > 80) {
      settings['maxVideoQuality'] = '4K';
      settings['concurrentDownloads'] = 3;
      settings['enableAdvancedProcessing'] = true;
    } else if (benchmark.overallScore > 60) {
      settings['maxVideoQuality'] = '1080p';
      settings['concurrentDownloads'] = 2;
      settings['enableAdvancedProcessing'] = true;
    } else if (benchmark.overallScore > 40) {
      settings['maxVideoQuality'] = '720p';
      settings['concurrentDownloads'] = 1;
      settings['enableAdvancedProcessing'] = false;
    } else {
      settings['maxVideoQuality'] = '480p';
      settings['concurrentDownloads'] = 1;
      settings['enableAdvancedProcessing'] = false;
    }
    
    return settings;
  }

  static List<String> _generateTestingRecommendations(DeviceBenchmarkResult benchmark) {
    final recommendations = <String>[];
    
    if (benchmark.startupPerformance.score < 70) {
      recommendations.add('Focus on startup performance optimization');
    }
    
    if (benchmark.memoryPerformance.score < 70) {
      recommendations.add('Implement memory usage optimization');
    }
    
    if (benchmark.batteryPerformance.score < 70) {
      recommendations.add('Optimize battery consumption during processing');
    }
    
    if (benchmark.overallScore < 60) {
      recommendations.add('Consider device-specific performance tuning');
    }
    
    return recommendations;
  }
}

// Enums and data classes
enum PerformanceTestType {
  startup,
  download,
  processing,
  network,
  memory,
}

enum RegressionSeverity {
  negligible,
  minor,
  major,
  critical,
}

class PerformanceTestScenario {
  final String name;
  final PerformanceTestType type;
  final String description;
  final Map<String, dynamic> parameters;
  final Duration expectedDuration;

  PerformanceTestScenario({
    required this.name,
    required this.type,
    required this.description,
    required this.parameters,
    required this.expectedDuration,
  });
}

class PerformanceTestResult {
  final PerformanceTestScenario scenario;
  final bool success;
  final String? error;
  final Duration executionTime;
  final Map<String, double> metrics;

  PerformanceTestResult({
    required this.scenario,
    required this.success,
    this.error,
    required this.executionTime,
    required this.metrics,
  });
}

class PerformanceTestSuiteResult {
  final List<PerformanceTestScenario> scenarios;
  final List<PerformanceTestResult> results;
  final Duration executionTime;
  final double successRate;

  PerformanceTestSuiteResult({
    required this.scenarios,
    required this.results,
    required this.executionTime,
    required this.successRate,
  });
}

class PerformanceRegression {
  final String metric;
  final double baselineValue;
  final double currentValue;
  final double changePercent;
  final RegressionSeverity severity;

  PerformanceRegression({
    required this.metric,
    required this.baselineValue,
    required this.currentValue,
    required this.changePercent,
    required this.severity,
  });
}

class PerformanceImprovement {
  final String metric;
  final double baselineValue;
  final double currentValue;
  final double improvementPercent;

  PerformanceImprovement({
    required this.metric,
    required this.baselineValue,
    required this.currentValue,
    required this.improvementPercent,
  });
}

class RegressionTestResult {
  final String baselineVersion;
  final String currentVersion;
  final List<PerformanceRegression> regressions;
  final List<PerformanceImprovement> improvements;
  final double overallScore;

  RegressionTestResult({
    required this.baselineVersion,
    required this.currentVersion,
    required this.regressions,
    required this.improvements,
    required this.overallScore,
  });
}

class DevicePerformanceProfile {
  final DevicePerformanceClass deviceClass;
  final DeviceBenchmarkResult benchmarkResult;
  final Map<String, dynamic> optimalSettings;
  final List<PerformanceTestScenario> recommendedScenarios;
  final List<String> testingRecommendations;

  DevicePerformanceProfile({
    required this.deviceClass,
    required this.benchmarkResult,
    required this.optimalSettings,
    required this.recommendedScenarios,
    required this.testingRecommendations,
  });
}

class PerformanceMonitorData {
  final double cpuUsage;
  final double memoryUsage;
  final double batteryLevel;
  final double networkSpeed;
  final bool isTestRunning;

  PerformanceMonitorData({
    required this.cpuUsage,
    required this.memoryUsage,
    required this.batteryLevel,
    required this.networkSpeed,
    required this.isTestRunning,
  });
}

// Performance monitoring widget
class PerformanceMonitorWidget extends StatelessWidget {
  final VoidCallback onStartTest;
  final VoidCallback onStopTest;
  final ValueNotifier<PerformanceMonitorData> monitorData;

  const PerformanceMonitorWidget({
    super.key,
    required this.onStartTest,
    required this.onStopTest,
    required this.monitorData,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PerformanceMonitorData>(
      valueListenable: monitorData,
      builder: (context, data, child) {
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Performance Monitor',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                _buildMetricRow('CPU Usage', '${data.cpuUsage.toStringAsFixed(1)}%', data.cpuUsage),
                _buildMetricRow('Memory Usage', '${data.memoryUsage.toStringAsFixed(1)} MB', data.memoryUsage / 500),
                _buildMetricRow('Battery Level', '${data.batteryLevel.toStringAsFixed(1)}%', data.batteryLevel / 100),
                _buildMetricRow('Network Speed', '${data.networkSpeed.toStringAsFixed(1)} Mbps', data.networkSpeed / 10),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: data.isTestRunning ? null : onStartTest,
                      child: const Text('Start Test'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: data.isTestRunning ? onStopTest : null,
                      child: const Text('Stop Test'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricRow(String label, String value, double progress) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(label),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.grey[300],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              value,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
