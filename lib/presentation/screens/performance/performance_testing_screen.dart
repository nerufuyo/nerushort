import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/performance_testing_service.dart';
import '../../../core/utils/performance_test_utils.dart';
import '../../../core/utils/log_service.dart';

/// Performance testing screen for beta testers and developers
class PerformanceTestingScreen extends ConsumerStatefulWidget {
  const PerformanceTestingScreen({super.key});

  @override
  ConsumerState<PerformanceTestingScreen> createState() => _PerformanceTestingScreenState();
}

class _PerformanceTestingScreenState extends ConsumerState<PerformanceTestingScreen> {
  final _performanceService = PerformanceTestingService();
  bool _isTestRunning = false;
  bool _isInitialized = false;
  
  DevicePerformanceProfile? _deviceProfile;
  PerformanceTestSuiteResult? _lastTestResult;
  DeviceBenchmarkResult? _benchmarkResult;
  
  final _monitorData = ValueNotifier<PerformanceMonitorData>(
    PerformanceMonitorData(
      cpuUsage: 0,
      memoryUsage: 0,
      batteryLevel: 100,
      networkSpeed: 0,
      isTestRunning: false,
    ),
  );

  @override
  void initState() {
    super.initState();
    _initializePerformanceTesting();
  }

  @override
  void dispose() {
    _monitorData.dispose();
    super.dispose();
  }

  Future<void> _initializePerformanceTesting() async {
    try {
      await _performanceService.initialize();
      
      // Generate device performance profile
      final profile = await PerformanceTestUtils.generateDeviceProfile();
      
      setState(() {
        _deviceProfile = profile;
        _isInitialized = true;
      });
      
      LogService.info('Performance testing initialized', tag: 'PerformanceScreen');
    } catch (e) {
      LogService.error('Failed to initialize performance testing', tag: 'PerformanceScreen', error: e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to initialize performance testing: $e')),
        );
      }
    }
  }

  Future<void> _runQuickTest() async {
    if (_isTestRunning || !_isInitialized) return;

    setState(() => _isTestRunning = true);
    
    try {
      LogService.info('Starting quick performance test', tag: 'PerformanceScreen');
      
      // Update monitor data
      _monitorData.value = _monitorData.value.copyWith(isTestRunning: true);
      
      // Run startup test
      final startupResult = await _performanceService.testAppStartup();
      
      // Run a simple download test
      final downloadResult = await _performanceService.testDownloadPerformance(
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4',
        platform: 'youtube',
      );
      
      if (mounted) {
        _showTestResults(startupResult, downloadResult);
      }
    } catch (e) {
      LogService.error('Quick test failed', tag: 'PerformanceScreen', error: e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Test failed: $e')),
        );
      }
    } finally {
      setState(() => _isTestRunning = false);
      _monitorData.value = _monitorData.value.copyWith(isTestRunning: false);
    }
  }

  Future<void> _runFullBenchmark() async {
    if (_isTestRunning || !_isInitialized) return;

    setState(() => _isTestRunning = true);
    
    try {
      LogService.info('Starting full device benchmark', tag: 'PerformanceScreen');
      
      _monitorData.value = _monitorData.value.copyWith(isTestRunning: true);
      
      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Running comprehensive benchmark...'),
            ],
          ),
        ),
      );
      
      final benchmark = await _performanceService.runDeviceBenchmark();
      
      if (mounted) {
        Navigator.of(context).pop(); // Close progress dialog
        setState(() => _benchmarkResult = benchmark);
        _showBenchmarkResults(benchmark);
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop(); // Close progress dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Benchmark failed: $e')),
        );
      }
      LogService.error('Benchmark failed', tag: 'PerformanceScreen', error: e);
    } finally {
      setState(() => _isTestRunning = false);
      _monitorData.value = _monitorData.value.copyWith(isTestRunning: false);
    }
  }

  Future<void> _runAutomatedSuite() async {
    if (_isTestRunning || !_isInitialized || _deviceProfile == null) return;

    setState(() => _isTestRunning = true);
    
    try {
      LogService.info('Starting automated test suite', tag: 'PerformanceScreen');
      
      _monitorData.value = _monitorData.value.copyWith(isTestRunning: true);
      
      final scenarios = _deviceProfile!.recommendedScenarios;
      final result = await PerformanceTestUtils.runAutomatedTestSuite(
        scenarios: scenarios,
        generateReport: true,
      );
      
      setState(() => _lastTestResult = result);
      
      if (mounted) {
        _showSuiteResults(result);
      }
    } catch (e) {
      LogService.error('Automated suite failed', tag: 'PerformanceScreen', error: e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Test suite failed: $e')),
        );
      }
    } finally {
      setState(() => _isTestRunning = false);
      _monitorData.value = _monitorData.value.copyWith(isTestRunning: false);
    }
  }

  void _showTestResults(StartupPerformanceResult startup, DownloadPerformanceResult download) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quick Test Results'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildResultSection('Startup Performance', [
                'Total Time: ${startup.totalStartupTime.inMilliseconds}ms',
                'UI Ready: ${startup.uiReadyTime.inMilliseconds}ms',
                'Memory Usage: ${startup.memoryUsage.toStringAsFixed(1)} MB',
                'Score: ${startup.score.toStringAsFixed(1)}/100',
              ]),
              const SizedBox(height: 16),
              _buildResultSection('Download Performance', [
                'Initiation: ${download.initiationTime.inMilliseconds}ms',
                'Speed: ${download.downloadSpeed.toStringAsFixed(1)} MB/s',
                'Peak Memory: ${download.peakMemoryUsage.toStringAsFixed(1)} MB',
                'Success: ${download.downloadSuccess ? 'Yes' : 'No'}',
                'Score: ${download.score.toStringAsFixed(1)}/100',
              ]),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBenchmarkResults(DeviceBenchmarkResult benchmark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Device Benchmark Results'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Overall Score: ${benchmark.overallScore.toStringAsFixed(1)}/100',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              _buildResultSection('Startup', [
                'Score: ${benchmark.startupPerformance.score.toStringAsFixed(1)}/100',
                'Time: ${benchmark.startupPerformance.totalStartupTime.inMilliseconds}ms',
              ]),
              _buildResultSection('Download', [
                'Score: ${benchmark.downloadPerformance.score.toStringAsFixed(1)}/100',
                'Speed: ${benchmark.downloadPerformance.downloadSpeed.toStringAsFixed(1)} MB/s',
              ]),
              _buildResultSection('Processing', [
                'Score: ${benchmark.processingPerformance.score.toStringAsFixed(1)}/100',
                'Speed: ${benchmark.processingPerformance.processingSpeed.toStringAsFixed(1)}x',
              ]),
              _buildResultSection('Memory', [
                'Score: ${benchmark.memoryPerformance.score.toStringAsFixed(1)}/100',
                'Peak Usage: ${benchmark.memoryPerformance.peakUsage.toStringAsFixed(1)} MB',
              ]),
              _buildResultSection('Battery', [
                'Score: ${benchmark.batteryPerformance.score.toStringAsFixed(1)}/100',
                'Drain Rate: ${benchmark.batteryPerformance.drainRate.toStringAsFixed(1)}%/h',
              ]),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSuiteResults(PerformanceTestSuiteResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Suite Results'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Success Rate: ${(result.successRate * 100).toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('Execution Time: ${result.executionTime.inMinutes} minutes'),
              const SizedBox(height: 16),
              ...result.results.map((testResult) => Card(
                child: ListTile(
                  title: Text(testResult.scenario.name),
                  subtitle: Text(testResult.scenario.description),
                  trailing: Icon(
                    testResult.success ? Icons.check_circle : Icons.error,
                    color: testResult.success ? Colors.green : Colors.red,
                  ),
                  onTap: () => _showDetailedTestResult(testResult),
                ),
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDetailedTestResult(PerformanceTestResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(result.scenario.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Status: ${result.success ? 'PASS' : 'FAIL'}'),
              Text('Execution Time: ${result.executionTime.inSeconds}s'),
              if (result.error != null) ...[
                const SizedBox(height: 8),
                Text('Error: ${result.error}'),
              ],
              if (result.metrics.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Metrics:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...result.metrics.entries.map((entry) => 
                  Text('${entry.key}: ${entry.value.toStringAsFixed(2)}')),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 2),
          child: Text('• $item'),
        )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Testing'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Device Info Card
            if (_deviceProfile != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Device Information',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text('Performance Class: ${_deviceProfile!.deviceClass.name}'),
                      if (_benchmarkResult != null)
                        Text('Overall Score: ${_benchmarkResult!.overallScore.toStringAsFixed(1)}/100'),
                      const SizedBox(height: 8),
                      Text(
                        'Recommended Settings:',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ..._deviceProfile!.optimalSettings.entries.map((entry) =>
                        Text('• ${entry.key}: ${entry.value}')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Performance Monitor
            PerformanceTestUtils.createPerformanceMonitor(
              onStartTest: _runQuickTest,
              onStopTest: () {
                // Stop any running test
                setState(() => _isTestRunning = false);
                _monitorData.value = _monitorData.value.copyWith(isTestRunning: false);
              },
              monitorData: _monitorData,
            ),

            const SizedBox(height: 16),

            // Test Actions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Performance Tests',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    
                    // Quick Test
                    ListTile(
                      leading: const Icon(Icons.speed),
                      title: const Text('Quick Test'),
                      subtitle: const Text('Basic startup and download performance'),
                      trailing: _isTestRunning
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.arrow_forward_ios),
                      onTap: _isInitialized && !_isTestRunning ? _runQuickTest : null,
                    ),
                    
                    const Divider(),
                    
                    // Full Benchmark
                    ListTile(
                      leading: const Icon(Icons.assessment),
                      title: const Text('Full Benchmark'),
                      subtitle: const Text('Comprehensive device performance test'),
                      trailing: _isTestRunning
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.arrow_forward_ios),
                      onTap: _isInitialized && !_isTestRunning ? _runFullBenchmark : null,
                    ),
                    
                    const Divider(),
                    
                    // Automated Suite
                    ListTile(
                      leading: const Icon(Icons.auto_awesome),
                      title: const Text('Automated Suite'),
                      subtitle: const Text('Device-specific test scenarios'),
                      trailing: _isTestRunning
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.arrow_forward_ios),
                      onTap: _isInitialized && !_isTestRunning && _deviceProfile != null
                          ? _runAutomatedSuite : null,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Test History
            if (_lastTestResult != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Last Test Results',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text('Success Rate: ${(_lastTestResult!.successRate * 100).toStringAsFixed(1)}%'),
                      Text('Scenarios: ${_lastTestResult!.scenarios.length}'),
                      Text('Duration: ${_lastTestResult!.executionTime.inMinutes} minutes'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => _showSuiteResults(_lastTestResult!),
                        child: const Text('View Details'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Instructions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Testing Instructions',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text('1. Run Quick Test for basic performance check'),
                    const Text('2. Run Full Benchmark for comprehensive analysis'),
                    const Text('3. Use Automated Suite for device-specific testing'),
                    const Text('4. Close other apps for accurate results'),
                    const Text('5. Ensure stable network connection'),
                    const SizedBox(height: 8),
                    if (_deviceProfile?.testingRecommendations.isNotEmpty == true) ...[
                      const Text(
                        'Device-Specific Recommendations:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ..._deviceProfile!.testingRecommendations.map((rec) =>
                        Text('• $rec')),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Extension for copying PerformanceMonitorData
extension PerformanceMonitorDataExtension on PerformanceMonitorData {
  PerformanceMonitorData copyWith({
    double? cpuUsage,
    double? memoryUsage,
    double? batteryLevel,
    double? networkSpeed,
    bool? isTestRunning,
  }) {
    return PerformanceMonitorData(
      cpuUsage: cpuUsage ?? this.cpuUsage,
      memoryUsage: memoryUsage ?? this.memoryUsage,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      networkSpeed: networkSpeed ?? this.networkSpeed,
      isTestRunning: isTestRunning ?? this.isTestRunning,
    );
  }
}
